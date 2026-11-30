# Relato ao fork: trustno1-coder/VIctory-NVIDIA

> Pronto para colar num issue (inglês; os números são nossos, regra 24 — nada de arquivos do jogo,
> dumps ou capturas). Duas partes: (A) o deadlock do merge do PR #3102, com conserto; (B) pergunta
> sobre o custo do irradiance gather com geometry shaders.

---

## A) Deadlock (ABBA) between `let_go_idle`'s sweep and `hand_out_resource` after merging PR #3102

**Machine:** RTX 5070 Ti, driver 621.1.0 (621.40 series), Windows 11 26200, Ryzen 5 7600 (12 threads).
**Base:** our tree = `829188e` lineage (hotfix v2026.11.29.02 + main `f72cec771` + PRs #3061-#3074 as of
11-29) with PR #3102 (`tuning-v3`, 56 commits) merged by hand (144 conflict blocks resolved).
**Both builds release, made locally.**

**What happens:** the process reaches frame ~3 after start and freezes with no log line and no CPU/GPU
activity (the window stays up). Twice reproduced at the same point.

**Diagnosis (full minidump, cdb, all-thread stacks):**

- `victory-submit`: `Host::submit → host::sweep → resource::let_go_idle → Mutex::lock_contended`
  — waiting for the texture table (`TEXTURES`, `textures()`) while running `evict_one` inside
  `let all = textures()` guards (the sweep's per-chunk blocks, the streamed-out block, and the
  whole-scan branch), and `evict_one` itself takes the texture's `made` mutex, `texture::unstage`
  (staging lock) and `watch::title_memory_reading_now()` (read guard) while the table is held.
- `title-main` (and, in the second hang, two more threads): `create_at_address →
  resource::hand_out_resource → Mutex::lock_contended` — the title creating a resource takes the
  same table under the write side of the same guards it holds.
- `victory-wide-0..3` spin forever ("a submission is prepared" never ends because the submit thread
  is blocked). Classic ABBA: sweep holds table → wants `made`/read guard; title holds write guard →
  wants table.

**Fix (in our tree, both deadlocks gone):** every sweep site in `resource.rs::let_go_idle` now
collects its candidate addresses under the table lock and runs `evict_one` **after the guard is
dropped** — the same principle the file already documents for `slot_evict` ("a lock taken twice by
one thread waits for forever; the hang of every run with VICTORY_SLOT_EVICT=1"). Four sites were
affected in the merged shape: the streamed-out block at the top, the by-age/EVICT_CHUNK path, the
PART-scan path, and the whole-scan `else` branch, plus the 5 s dead-render-target sweep.
Diff available on request (our fork: `marcospaulco1-droid/Tropabxd`, branch `nvidia-rt6`,
commits `65259bd1` and the follow-up; base `282f5f93c` = rt5 + the hand-merged #3102).

**Verification:** after the fix the same save runs 257-269 s in-world three times in a row
(runs 001032, 064627, 070815), previously two freezes at frame 2-3.

## B) Question: irradiance-cache gather cost with geometry shaders enabled

With PR #2801 (geometry shaders) merged, the boat scene's per-frame GPU cost rises from ~8 ms to
~71 ms (timing-by-command, `VICTORY_GPU_TIMING=1` in diag mode, both trees, same save/window):

| compute | without GS | with GS |
|---|---|---|
| `indirect_light_probes:CS_IrradianceCache_GatherVBuffer_WithFar` | 62 ms* | 283 ms* |
| `indirect_diffuse:CS_ScreenProbes_TraceRays_RayBinning` | 117 ms* | 127 ms* |
| `indirect_light_probes:CS_Primary_GatherVBuffer_WithFar` | 48 ms* | 44 ms* |
| `sr_tracing:CS_RaytraceVBuffer_RayBinning` | 18 ms* | 38 ms* |

\* timing-run values (inflated by the per-command sync; the ranking is what matters). The GS meshes
themselves sample at 1-2 ms. The jump concentrates on the probe gather — the GS geometry enters the
BVH and the gather walks more. No switch we found changes the gather's cost. Is there a planned way
to keep the probe gather cheap when the BVH grows (Wave32 forms, gather LOD, anything)?

## C) Numbers from this machine, for the record

RTX 5070 Ti, 32-lane host waves, Series X dump 1.0.2.1, driver 621.1.0, our tree as in (A) with the
opt-in CPU set of #3102 + the #1925 ports all ON (`PAGE_STAMPS`, `LAZY_READS`, `FRONT_SIFT`,
`FLUSH_SIFT`, `GUARDS_SHARD`, `SWEEP_ASYNC`, `LIST_VIEWS_KEEP`, `SWEEP_ASIDE`) + RT on
(`BVH_BUILDER=1;ACTIVATE_RAYS=1`) + `AMBIENT_FLOOR=0.25` + `TEXTURES_IN_PC=1`:
office scene 27.3 fps (frame 37 ms; submitting thread 27 ms of it), measured over 300 s windows.
The same set without `SWEEP_ASIDE` etc. measured 24.0. Baseline without the opt-in set: 21.8-23.1.

---

## D) ROOT CAUSE of the intermittent 0x80070057 crashes (debug layer, exact)

With `VICTORY_D3D12_DEBUG=1` (diag build), the layer logs **4,740 warnings, one class**:

```
D3D12: ExecuteCommandLists: Using SetComputeRootShaderResourceView on Command List:
Resource state (0x400: D3D12_RESOURCE_STATE_COPY_DEST) (promoted from COMMON state) of
resource ('title buffer 0x71f31dcd0+0x800 on the card') (subresource: 0) is invalid for
use as a root shader resource. Expected: 0x40 (NON_PIXEL_SHADER_RESOURCE).
```

A 2 KiB title buffer (the constants ring that `VICTORY_CARD_STEPS=2` copies **on the card**) is
left in COPY_DEST by the card-side copy, and the draw that reads it through a root SRV lands in
the same batch **without a COPY_DEST → NON_PIXEL_SHADER_RESOURCE barrier**. When the batch closes
in that state the driver refuses (`0x80070057`, "a command recorded into it was invalid") — our
intermittent crashes at 112-233 s, with the card **inside** its budget (so PR #1944's budget gate
does not cover it). `VICTORY_CARD_STEPS=0` removes both the warnings and the crash but costs
~9 ms of submitting-thread time (the CPU redoes the ring copies) — too much as a default.

**Suggested fix:** emit the barrier when recording a draw whose root SRV names a buffer whose
tracked state is COPY_DEST (or when the card-side copy is followed in the same list by an SRV
bind). Happy to test any candidate on this machine.

---

## E) Debug-layer census and the ROOT CAUSE of the remaining COPY_DEST class (exact)

Two census runs after the fix in (D). The second (`121128`, 960 s window) also had
`VICTORY_SUBMIT_SPLIT=1;VICTORY_OFF_LINE=1` on (the split sends; adopted after the first census).
Splitting the submission into several `ExecuteCommandLists` calls **removed the third class
entirely** (buffers decay to COMMON between the calls) — worth knowing as a mitigation.

| class | 093046 | 121128 (split on) |
|---|---|---|
| root SRV over COPY_DEST | 5,734 | 14,818 |
| copy source over COPY_DEST | 8,202 | 30,926 |
| depth-read over SRV | 79,146 | **0 (the split decays between calls)** |

The leaver of the two COPY_DEST classes, found by reading `place.rs` with the census in hand:
**`place_copy`'s classic path** (`VICTORY_NARROW_BARRIERS` without the place bit) records the
title's own on-card copies into the run lists with **no state transition after them** — the
destination stays in COPY_DEST (promoted from COMMON by the copy) and the read source in
COPY_SOURCE. The title's binds in the same list then read the copy through a root SRV, and the
next placed copies read it as a source — both invalid mid-batch, on the same 11 small buffers
(the constants ring and friends). The `narrow` path (enhanced barriers) already returns both
sides to COMMON, which is why the class only shows without `VICTORY_NARROW_BARRIERS`.

**Our fix** (`place.rs`, our branch `nvidia-rt9`, commit `29456a85e`): the classic path now makes
the same return the narrow path does — destination COPY_DEST→COMMON and source COPY_SOURCE→COMMON
(WAR) after the copy, plus the same-buffer case's COPY_SOURCE→COPY_DEST before the write through
the between buffer, and the same WAR return in `place_source`. A census run validates.
`send.rs`/`upcheck.rs` also return upcheck-held shadows and the pairs' UAV leftovers to COMMON
(`9416caad0`), which matters when `VICTORY_UPCOPY_CHECK=1`.
