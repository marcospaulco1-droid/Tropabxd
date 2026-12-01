# UPSTREAM: o que existe nos repositorios e falta na nossa arvore

Gerado por `upstream.ps1` em 01/12/2026 07:44:27. Nao editar a mao.
Fetch incompleto. A contagem abaixo usa as referencias disponiveis no repositorio local.
Branches remotos: 2643 | alterados desde 30/11 19:46: 164 | novos: 149.
Backlog: 5397 commits fora de `local/nvidia-rt20@34e8827ba5b2` (um por assunto), 1643 em categorias nossas, 485 NOVOS.

- **aplica**: cherry-pick a seco sobre a nossa arvore. LIMPO = entra sozinho; CONFLITO = depende de outros commits do mesmo fork.
- **T**: o mesmo assunto ja esta em `r4tedx/integration/testers` (arvore candidata `-Tree testers` do pipeline).
- Adotar algo daqui = uma hipotese em `docs\HIPOTESES.md` + uma run do `pipeline.ps1`. Nunca merge direto.

## Nossos draws descartados por motivo (run 20261201-073724) x commits que citam o motivo

(sem run analisada)

## FPS (copias de memoria na CPU) (766; LIMPO: 113; NOVOS: 78)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `b92e8188318b` | 12-01 13:38 | LIMPO |  | nvidia-fork/pr/4526 | gpu: add lazy GPU_OWNED coherency with PAGE_NOACCESS trap and dedicated COPY readback (VICTORY_GPU_OWNED) |
| **NOVO** `454be9480cca` | 12-01 11:24 | LIMPO |  | nvidia-fork/pr/4827 | gpu(resource): admit first uploads that reuse free pool ranges at the dynamic reserve |
| **NOVO** `40b35c69bc8e` | 12-01 11:24 | LIMPO |  | nvidia-fork/pr/4488 | perf(gpu): support nested wide_each_scoped fan-out for Shadow::take_all |
| **NOVO** `e6e352a22913` | 12-01 11:04 | LIMPO |  | nvidia-fork/pr/4826 | Ray tracing: a copy out of a builder result page is recorded on the card, behind the builder's dispatches |
| **NOVO** `c36730f3e9c3` | 12-01 10:55 | LIMPO |  | nvidia-fork/pr/4817 | Shadow: build first-touch copies outside write locks and cache buffer misses |
| **NOVO** `10d10bbde8f2` | 12-01 10:25 | LIMPO |  | nvidia-fork/pr/4835 | Diagnostics: the title's upload rings read from its own table at each submission (VICTORY_RINGS=1; build 1.0.2.1 offsets) |
| **NOVO** `e8a17f42b636` | 12-01 10:25 | LIMPO |  | nvidia-fork/pr/4835 | Buffer profile per title buffer (VICTORY_PROFILE=1, diagnostics): refreshes, declared writes, copy-backs, keyed by allocation and offset |
| **NOVO** `8892d6fb30b6` | 12-01 10:25 | LIMPO |  | nvidia-fork/pr/4835 | Port: copies beside the guards open a full block without the guards' lock (VICTORY_COPY_OPEN_UNLOCKED, from 99c12028); upstream's soft-view and publish_range kept in the conflicts |
| **NOVO** `74088d6fae9f` | 12-01 10:01 | LIMPO |  | nvidia-fork/pr/4146 | perf(cores,shadow): offload background workers to hybrid E-cores and prevent P-core oversubscription |
| **NOVO** `a545dc12299e` | 12-01 10:01 | LIMPO |  | nvidia-fork/pr/4813 | perf(texture): enable direct R32_UINT/SINT <-> R9G9B9E5_SHAREDEXP alias copies by default |
| **NOVO** `741cffd8f29f` | 12-01 09:40 | LIMPO |  | nvidia-fork/pr/4768 | Avoid unnecessary first-upload pool scans and report the VRAM reserve |
| **NOVO** `05d4a41f46d9` | 12-01 09:18 | LIMPO |  | nvidia-fork/pr/4802 | Diagnostics: count original copy-stale page walks |
| **NOVO** `5a028f2e594b` | 12-01 09:09 | LIMPO |  | nvidia-fork/pr/2647 | perf(gpu): speed up submission write-watch, card_steps planning, range batch invalidation, and async landing |
| **NOVO** `f13321961417` | 12-01 08:36 | LIMPO |  | nvidia-fork/pr/4532 | perf(gpu): cache watch::ahead snapshot by generation across flushes and flush_one |
| **NOVO** `7bb8b13098f2` | 12-01 07:31 | LIMPO |  | nvidia-fork/pr/4206 | Texture pass: a new upload's staging buffer filled beside the recording (VICTORY_FILL_AHEAD=1, off by default) |
| **NOVO** `653b5b2de891` | 12-01 07:31 | LIMPO |  | nvidia-fork/pr/4294 | Refreshes: a range with no journal writes whose pages are all taken skips the stale-page walk |
| **NOVO** `2e74dffca0ba` | 12-01 04:29 | LIMPO |  | nvidia-fork/pr/4715 | shadow: prune idle unreferenced exact views below EXACT_MANY under pressure |
| **NOVO** `b683c73c499e` | 12-01 04:21 | LIMPO |  | nvidia-fork/pr/4395 | gpu: ask GetWriteWatch per reservation in ask_once, ask_ahead, and ask_rest |
| **NOVO** `7c7d567c0beb` | 12-01 04:19 | LIMPO |  | nvidia-fork/pr/4714 | fileback, shadow: clean up orphaned cpu-mirrors .tmp files on startup |
| **NOVO** `f9271558daad` | 12-01 04:07 | LIMPO |  | nvidia-fork/pr/4394 | Index declared-buffer membership for large copy plans |
| **NOVO** `5b926b0b06ab` | 12-01 02:51 | LIMPO |  | nvidia-fork/pr/4676 | Add hardware regressions for copy helpers and Execute boundaries |
| **NOVO** `0fc96f45ece3` | 12-01 02:49 | LIMPO |  | nvidia-fork/pr/4579 | Snapshot of a private CPU mirror: refused whole for want of memory, it goes in 4 MiB pieces cut from pool blocks before the run ends |
| **NOVO** `8bad0a6ae324` | 12-01 02:40 | LIMPO |  | nvidia-fork/pr/4297 | FG snapshots: a host list gives its kept input snapshots back on reset |
| **NOVO** `5bb09130ec10` | 12-01 01:44 | LIMPO |  | nvidia-fork/pr/4527 | gpu(shadow): add VICTORY_WC_BAR=3 (smart) for small read-only WC buffers |
| **NOVO** `a3c670a8dba8` | 12-01 00:23 | LIMPO |  | nvidia-fork/pr/4674 | texback: copy back render targets of listed kinds; the water's kinds by default (#4533) |
| **NOVO** `6a4de50f871b` | 11-30 23:58 | LIMPO |  | nvidia-fork/pr/4775 | chore(play): turn on the range1k copy-back switches by default |
| **NOVO** `35e4bb21c82b` | 11-30 23:58 | LIMPO |  | nvidia-fork/pr/4757 | chore(play): turn on VICTORY_COPIES_FILLS_FAST and VICTORY_WATCH_FAST_JOURNAL by default |
| **NOVO** `a0048fbf7db3` | 11-30 23:56 | LIMPO |  | nvidia-fork/pr/4775 | perf(gpu): strict alias and history tracking for unified copy-back (VICTORY_UNIFIED_ALIAS_STRICT=1) |
| **NOVO** `4d8899be779c` | 11-30 23:56 | LIMPO |  | nvidia-fork/pr/4602 | play: slots keep the texture they showed until the new one is uploaded (VICTORY_KEEP_SHOWN=2) |
| **NOVO** `5ddd69f5650b` | 11-30 23:54 | LIMPO |  | nvidia-fork/pr/4756 | perf(gpu): prioritize un-uploaded textures, unblock catch-up under non-critical RAM pressure, and fast-fail unchanged() (VICTORY_TEXTURE_FAST_QUEUE=1) |
| **NOVO** `fb628a2c309d` | 11-30 23:52 | LIMPO |  | nvidia-fork/pr/4571 | GPU: bound gaps in per-submission write-watch queries |
| **NOVO** `22e0b79e52e1` | 11-30 23:37 | LIMPO |  | nvidia-fork/pr/4807 | GPU: a submission refreshes a copy's distant ranges apart, not their span |
| **NOVO** `51fc5c6b843a` | 11-30 18:45 | LIMPO |  | nvidia-fork/pr/4666 | Copy counters: the bank size follows the counter enum |
| **NOVO** `23e45ca80a2b` | 11-30 18:44 | LIMPO |  | nvidia-fork/pr/4654 | Submissions: prepare the next one while one is sent, card steps' slots on the sender and first texture uploads on their own copy queue (VICTORY_SUBMIT_SPLIT, VICTORY_OFF_LINE, VICTORY_UPLOAD_AHEAD, on; =0 off) |
| **NOVO** `af21d72af3dd` | 11-30 18:00 | LIMPO |  | nvidia-fork/pr/4576 | Write watch: a submission's askings spread over threads (VICTORY_SUBMIT_PARALLEL=<n>, off by default) |
| **NOVO** `8375de86a54c` | 11-30 17:23 | LIMPO |  | nvidia-fork/pr/4771 | Shadow: lock-free landing bitmap and word-scanned take_landed (VICTORY_LANDED_FAST, upstream PR #3753) |
| **NOVO** `7f55946bd764` | 12-01 16:52 | CONFLITO (host.rs) |  | nvidia-fork/pr/4794 | gpu: opt-in ListPipelineManifest and BatchPrune refresh no-op pruning |
| **NOVO** `1c357ad9aae5` | 12-01 11:46 | CONFLITO (pool.rs,shadow.rs) |  | nvidia-fork/pr/2671 | pool, host, shadow: pool BAR buffers into 64 MiB blocks and rotate idle card shadows |
| **NOVO** `0bab939fb790` | 12-01 11:46 | CONFLITO (host.rs,pool.rs,shadow.rs) |  | nvidia-fork/pr/2671 | residency, host, shadow, pool: guard DXGI shared GPU budget and keep descriptor-buffer residency |
| **NOVO** `0f52f23d9cf0` | 12-01 11:46 | CONFLITO (resource.rs) |  | nvidia-fork/pr/2671 | shadow, resource: cap fragmented heap hole credit and widen BAR headroom on small shared GPUs |
| **NOVO** `fdce4a7b731c` | 12-01 10:25 | CONFLITO (host.rs) |  | nvidia-fork/pr/4835 | VICTORY_PACE: keep time by the clock where the display's refresh wait doesn't wait |
| **NOVO** `d5b770a58155` | 12-01 10:25 | CONFLITO (lib.rs,profile.rs,shadow.rs) |  | nvidia-fork/pr/4835 | Buffer profile: copy-backs counted where every card merge ends, a snapshot kept every 20 s, heap blocks and mapped views named |
| **NOVO** `34610e2c3ac6` | 12-01 10:25 | CONFLITO (profile.rs,shadow.rs) |  | nvidia-fork/pr/4835 | Buffer profile: heat maps of copies of 8 MB and more, by 64 KiB piece (bytes up and back) |
| **NOVO** `99d607729586` | 12-01 10:25 | CONFLITO (profile.rs,shadow.rs) |  | nvidia-fork/pr/4835 | Buffer profile heat maps: declared shader writes too, last-time stamps per piece (sweeps of ring buffers), the card landing path's copy-backs |
| **NOVO** `490cdbc9b375` | 12-01 10:25 | CONFLITO (host.rs,rings.rs,lib.rs) |  | nvidia-fork/pr/4835 | Ring telling v2 (VICTORY_RING_TOLD=1, off): frame flip, writeback job and cache writeback hooked; rings 0-2 only. Correct (0 stale with VICTORY_REFRESH_CHECK) but slower: submitting thread 26.0/27.1 ms against 19.1/22.1, refreshes 9.0/8.4 against 6.2/7.0, blocks guarded again unchanged |

(+721 nao listados; todos em `runs\state\upstream-backlog.json`)

## SHADERS QUE NAO TRADUZEM (317; LIMPO: 43; NOVOS: 18)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `bb356295fa69` | 12-01 13:35 | LIMPO |  | nvidia-fork/pr/4225 | bench.ps1 -Run: builds without `victory play` are measured too, started as their launcher starts them |
| **NOVO** `c95ef843edb8` | 12-01 10:39 | LIMPO |  | nvidia-fork/pr/4567 | Shaders: revert #2357's integer folds (hair scrambled since v2026.11.30.01) |
| **NOVO** `fd81b67c6df6` | 12-01 08:40 | LIMPO |  | nvidia-fork/pr/4777 | Lower proved full-LDS allocations on linear wave32 groups |
| **NOVO** `fa23d88dd6bf` | 12-01 07:31 | LIMPO |  | nvidia-fork/pr/3787 | XMem: a reservation we place in the title's window is asked of Windows only where a free run holds it |
| **NOVO** `334418b93052` | 12-01 07:31 | LIMPO |  | nvidia-fork/pr/3788 | Pipelines: a pass over the screen holds frames for its 10 s once in all, not every frame |
| **NOVO** `8270c5fc1e8c` | 12-01 07:31 | LIMPO |  | nvidia-fork/pr/3701 | Release builds keep the faulting address of a lost device; VICTORY_D3D12_DRED=light gives them the breadcrumbs |
| **NOVO** `9064dd9a944a` | 12-01 07:31 | LIMPO |  | nvidia-fork/pr/3440 | Shaders: a folded program takes every branch on a lane mask wave-wide |
| **NOVO** `e01c659c02bd` | 12-01 07:31 | LIMPO |  | nvidia-fork/pr/3402 | Shaders: a lane mask written a dword at a time keeps its high dword |
| **NOVO** `6b4e52600f4a` | 12-01 07:31 | LIMPO |  | nvidia-fork/pr/3440 | Shader cache: KEYED holds 48 names with VICTORY_WAVE_FOLDED_LANES |
| **NOVO** `b103b428695d` | 12-01 04:02 | LIMPO |  | nvidia-fork/pr/2358 | shader: accept purely commutative non-returning 32-bit integer LDS atomics in Wave32 regions |
| **NOVO** `6060bc479771` | 11-30 20:59 | LIMPO |  | nvidia-fork | Shader tests: the split-LDS UAV-load negative reads its load |
| **NOVO** `e03346cc4e10` | 11-30 20:34 | LIMPO |  | nvidia-fork/pr/4704 | watch: a_late_fault_leaves_the_guard_taken_since holds the guards' lock while its entry is unsettled |
| **NOVO** `ff5898bdbf8f` | 12-01 12:14 | CONFLITO (pool.rs,resource.rs) |  | nvidia-fork/pr/4581 | Texture compaction, whole blocks (VICTORY_COMPACT_WHOLE=1, off by default): a sparse block's textures go only when every one of them can, emptiest block first; a block being emptied is placed in last and the pools keep few spares meanwhile (VICTORY_COMPACT_SPARES=0: as they are); the line says what holds the candidate blocks and how many textures compaction let go were made again |
| **NOVO** `dc33b7bf2baf` | 12-01 06:56 | CONFLITO (arena.rs) |  | nvidia-fork/pr/4750 | arena: the memory line only in builds with diagnostics, where the window census that prints it is |
| **NOVO** `bb731ece8ba9` | 12-01 06:42 | CONFLITO (lds.rs) |  | nvidia-fork/pr/3441 | LDS analysis: a region one thread runs, and per-thread footprints over the threads that run it |
| **NOVO** `beb6bc4c61c3` | 12-01 03:19 | CONFLITO (README.md) |  | fxceless | README: the second session with native ray tracing (20 minutes, no error); what holds the frame rate now |
| **NOVO** `c1bc68b6c03c` | 12-01 01:10 | CONFLITO (README.md) |  | nvidia-fork/pr/4749 | F1: a 15 FPS cap that holds gameplay only, not the opening, menus or loading screens |
| **NOVO** `3f521b79674f` | 12-01 00:52 | CONFLITO (folded_tests.rs,lower.rs) |  | nvidia-fork/pr/4399 | Shaders: SCC of a lane mask operation counts the console's bits outside a partial group |
| `e3e360872f2d` | 11-30 21:11 | LIMPO |  | nvidia-fork/pr/4352 | Cross builds with clang 18: let mimalloc's C++ past the MSVC headers' Clang 19 check |
| `e0d298433a94` | 11-30 19:02 | LIMPO |  | nvidia-fork/pr/4202 | Profile in release: unwind_copy built in release builds too (#3785 gated it to diagnostics builds) |
| `40168c126fe1` | 11-30 19:02 | LIMPO |  | nvidia-fork/pr/4202 | VICTORY_PROFILE in release builds too (the sampler and its stacks were diagnostics-only; nothing runs without the variable) |
| `76c582cfe3bd` | 11-30 16:09 | LIMPO |  | nvidia-fork/pr/3967 | perf(shader): specialize wave32 ballots and guarded float selects in DXIL lowering |
| `71e1f4ed23f0` | 11-30 07:16 | LIMPO |  | nvidia-fork/pr/3630 | fix(dlssg): skip interpolation when camera constants are rejected |
| `076160898bb3` | 11-30 04:25 | LIMPO |  | nvidia-fork/pr/3670 | Build shader interpolation indices only when needed |
| `04d914401a24` | 11-30 02:42 | LIMPO |  | nvidia-fork/pr/3501 | victory-shader: optimize Wave32 DXIL codegen (gate meet tallies, waveIsFirstLane LDS stores, strided zero_meet_slots, fused exchange_halves_two, Wave32 ballots) |
| `1de110318cf2` | 11-29 23:57 | LIMPO |  | nvidia-fork/pr/3751 | Card accounting: weigh only the levels a host copy holds |
| `204d61cb7f01` | 11-29 19:39 | LIMPO |  | nvidia-fork/pr/3590 | F1 GRAPHICS CARD: a card's size is the next whole GB, as the VRAM page shows it |
| `39eb406216f8` | 11-29 18:27 | LIMPO |  | nvidia-fork/pr/3643 | xmem tests: the range lock's "never waits" check holds the change itself, so the module's other tests are not counted |
| `95e0ed2ed19f` | 11-29 18:20 | LIMPO |  | nvidia-fork/pr/1981 | Settings: typed choices for the launcher's and the graphics settings, from #1382 |
| `3ae50c82daf0` | 11-29 18:20 | LIMPO |  | nvidia-fork/pr/1981 | Settings: the typed Choice core and stock Graphics labels from #1382 |
| `af1b5cd70ffd` | 11-29 17:49 | LIMPO |  | nvidia-fork/pr/2138 | gpu: bound interpolation across aligned diffuse probe seams |
| `7e7baa59c447` | 11-29 17:45 | LIMPO |  | nvidia-fork/pr/2744 | Diagnostics builds compile again |
| `82331b984546` | 11-29 16:52 | LIMPO |  | nvidia-fork/pr/3080 | Make command-list GPU timestamps opt-in in production builds |
| `1091a75bb1ca` | 11-29 16:14 | LIMPO |  | nvidia-fork/pr/2632 | Test display-plane view selection in default builds |
| `af87c5040fbe` | 11-29 14:15 | LIMPO |  | nvidia-fork/pr/3474 | Compile gate: one compile at a time under the commit floor, and the procmem line says what holds the host private |
| `3bf176c1428a` | 11-29 12:34 | LIMPO |  | nvidia-fork/pr/2179 | README: where the cache folder is and what it holds (#810) |
| `043bfcd0be7a` | 11-29 11:10 | LIMPO |  | nvidia-fork/pr/2369 | Diagnostics builds compile again (the timeline and GPU timing runs) |
| `e6be3673e7c4` | 11-29 03:12 | LIMPO |  | nvidia-fork/pr/1756 | Windows: the late window's card is not an arena's, so the Card it builds has every field |
| `2becab94a22b` | 11-29 03:11 | LIMPO |  | nvidia-fork/pr/1847 | Shaders: the test record builder takes its eight fields as the other record helpers do, with clippy told so |
| `cc8d533d7b26` | 11-28 21:02 | LIMPO |  | nvidia-fork/pr/1928 | Test: LDS bytes and halves keep their neighbours and extend |
| `0a368d631457` | 11-28 14:05 | LIMPO |  | nvidia-fork/pr/1135 | CI: clippy clean again in both builds |
| `b6899009fd3f` | 11-28 04:45 | LIMPO |  | nvidia-fork/pr/1135 | CI: clippy clean again on Rust 1.98.1, in both builds |
| `4119d8cc203b` | 11-26 04:32 | LIMPO |  | r4tedx/play/main-781e846 | Docs: PLAY-MAIN-781E846.md, what play/main-781e846 holds, where each part comes from, what was left out and why, and its tests |
| `b68e65e08c42` | 11-26 01:36 | LIMPO |  | belobug/a-publier | Keep structured buffer slots raw on hosts without descriptor twins |
| `7cf95bc61861` | 11-25 22:40 | LIMPO |  | r4tedx/play/main | Docs: PLAY-MAIN.md, what play/main holds, where each part comes from, its switch and its evidence |

(+272 nao listados; todos em `runs\state\upstream-backlog.json`)

## MATERIAIS / ILUMINACAO (84; LIMPO: 13; NOVOS: 11)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `e6e352a22913` | 12-01 11:04 | LIMPO |  | nvidia-fork/pr/4826 | Ray tracing: a copy out of a builder result page is recorded on the card, behind the builder's dispatches |
| **NOVO** `b1ac1109083f` | 12-01 06:56 | LIMPO |  | nvidia-fork/pr/4535 | Reapply "Merge PR #2336 (yumaste): GPU: reuse weighted terms in ambient light gather" |
| **NOVO** `cdec7ba00bcc` | 12-01 05:05 | LIMPO |  | nvidia-fork/pr/4693 | Play: RAY TRACING runs on the card's ray tracing cores where it has DXR 1.1 |
| **NOVO** `b765897118b4` | 12-01 00:52 | LIMPO |  | nvidia-fork/pr/4382 | sRGB views of typed textures keep their format where the host casts fully typed formats |
| **NOVO** `90f62a6a3753` | 12-01 03:38 | CONFLITO (rt.rs,rt_native.rs) |  | fxceless | Native ray tracing: a pool with nothing in it for 120 frames goes back to the card |
| **NOVO** `c6061064e1e1` | 12-01 03:19 | CONFLITO (rt.rs,rt_native.rs) |  | fxceless | Native ray tracing: PC bottom levels no top level names are given up, and made again when one is named |
| **NOVO** `beb6bc4c61c3` | 12-01 03:19 | CONFLITO (README.md) |  | fxceless | README: the second session with native ray tracing (20 minutes, no error); what holds the frame rate now |
| **NOVO** `9f5dcdf3c74e` | 12-01 02:46 | CONFLITO (README.md,play.rs) |  | fxceless | The title's ray tracing on the PC's own ray-tracing hardware is on by default (play --set VICTORY_RT_NATIVE=0: the old path) |
| **NOVO** `e609d2076608` | 12-01 02:43 | CONFLITO (README.md) |  | fxceless | README: the first session with native ray tracing ended with the card out of memory after 13.6 minutes |
| **NOVO** `2c53574811e4` | 12-01 02:42 | CONFLITO (README.md,main.rs,play.rs) |  | fxceless | The title's ray tracing on the PC's own ray-tracing hardware (VICTORY_RT_NATIVE=1, off by default); title memory on the card |
| **NOVO** `2f4040899d91` | 12-01 00:52 | CONFLITO (host.rs,resource.rs) |  | nvidia-fork/pr/4382 | Block sRGB pairs in a table of their own: SRGB's unordered access paths stay as they were |
| `53820791c43d` | 11-30 21:02 | LIMPO |  | nvidia-fork/pr/4338 | Hardware ray tracing: large compute programs are made aside (VICTORY_RT_BIG_ASIDE=<bytes>, off) |
| `cd5fa414d4e8` | 11-30 00:22 | LIMPO |  | nvidia-fork/pr/3830 | Local ports: README summary, two test presets with a picker, and the ray tracing plan |
| `48fd9e523aad` | 11-29 22:47 | LIMPO |  | nvidia-fork/pr/2787 | Aryan's PC: A/B test kit (settings backed up and restored), log report, test plan, and the investigation notes (black objects, ray tracing, copy cost) |
| `6e2e3a5637b3` | 11-29 22:09 | LIMPO |  | nvidia-fork/pr/3265 | Ray tracing: the builder's geometry buffers are made ready before it reads them |
| `dbf69a2fc22b` | 11-29 17:10 | LIMPO |  | nvidia-fork/pr/3354 | Docs and a page-file script: RTX 30 at 60+ fps shown, and ray tracing that runs |
| `7d78d439dada` | 11-29 16:10 | LIMPO |  | nvidia-fork/pr/2646 | Compose test: an sRGB BGRX plane gets the plain UNORM view, as every sRGB plane does since 95f6ef0f |
| `685c4a8b0597` | 11-29 12:47 | LIMPO |  | nvidia-fork/pr/2334 | docs: part E, the ray-tracing builder's dropped dispatches, what is missing without it, the binding failures |
| `575280313166` | 11-29 10:57 | LIMPO |  | nvidia-fork/pr/2148 | Retry deferred ray-tracing builder pipelines |
| `de7ea8ed69a3` | 11-24 23:45 | LIMPO |  | vitoriabr | gpu: make Pending::shaders visible to the ray-tracing builder log |
| `8717169ae2e1` | 11-30 20:56 | CONFLITO (hwrt.rs) |  | nvidia-fork/pr/4337 | Hardware ray tracing: top levels name bottom structures whose build was submitted before them |
| `21befa439d67` | 11-29 20:28 | CONFLITO (play-foxhound.ps1) |  | nvidia-fork/pr/3073 | play-foxhound: -PreloadAll warms every pipeline the title declared, -SkipRayWork leaves out ray-tracing feeds |
| `10c2ea41dc28` | 11-29 20:24 | CONFLITO (play-foxhound.ps1) |  | nvidia-fork/pr/3258 | Keep tiled texture mips opt-in to avoid upload churn |
| `70702bcd071b` | 11-29 12:09 | CONFLITO (pipeline.rs,make.rs) |  | nvidia-fork/pr/2148 | Keep deferred ray-tracing stages off until restart |
| `c884d3a6378c` | 11-29 04:10 | CONFLITO (lower.rs,mod.rs) |  | sixmoon/main | Translate the underwater volumetrics and the hair shadow masks on 32-lane GPUs |
| `afdf243767cb` | 11-28 16:20 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: wide merge did not speed ray tracing; the GPU stays idle |
| `daf6372fc57c` | 11-28 16:15 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: close the PSO-priority ray-tracing run at 1.7 fps |
| `287d18f429c5` | 11-28 16:13 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: hand off the open ray-tracing cutscene run |
| `7b6b7674ae38` | 11-28 16:02 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: texture slowness with ray tracing is residency and PSO, not the upload pass |
| `a1752c5e2e7e` | 11-28 16:00 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: note the isolated ray-tracing run is in progress |
| `360f7702ec4a` | 11-28 12:00 | CONFLITO (pipeline.rs,make.rs,fork-ray-tracing.md) |  | nvidia-fork/pr/1046 | Ray-tracing builder: its programs are made by the workers within a budget, not on the title's thread |
| `d5788d507f9c` | 11-28 09:59 | CONFLITO (ambient.rs) |  | nvidia-fork/pr/1135 | perf(gpu): leaner passes for the stand-in of the indirect light (VICTORY_AMBIENT_LEAN) |
| `368967f8fea2` | 11-28 08:25 | CONFLITO (README.md,play.rs,capture.rs) |  | fxceless | The run-403 build with the water fixed: VIctory-NVIDIA 959dcaf, ray tracing on by default, the water's own light on |
| `3f11895faff3` | 11-28 00:02 | CONFLITO (pool.rs,resource.rs,streamline.rs) |  | nvidia-fork/pr/473 | Stream texture mips under the D3D12 memory budget |
| `de57b010d8f3` | 11-27 22:50 | CONFLITO (README.md,host.rs,draw.rs) |  | fxceless | Ray guide: the card's ray-tracing hardware finds candidates for the title's walkers (VICTORY_RAY_GUIDE, off unless set) |
| `45772fe26577` | 11-27 22:48 | CONFLITO (memory.rs) |  | nvidia-fork/pr/401 | memory: recycle a 512 MB budget of ray-tracing fault pages |
| `c715583de787` | 11-27 11:40 | CONFLITO (texture.rs) |  | tropabxd | gpu: measure texture mip loss and deferred partial refreshes |
| `3e573d2556ad` | 11-27 11:01 | CONFLITO (README.md,memory.rs) |  | fxceless | Ray tracing: pages for the ray programs are a recycled budget, not a limit for the run |
| `9195780019bc` | 11-27 10:48 | CONFLITO (README.md) |  | fxceless | Ray tracing on by default |
| `a07677654e24` | 11-27 10:43 | CONFLITO (play.rs) |  | fxceless | Ray-tracing branch: the lock stall fix is on by default here (VICTORY_DYNAMIC_WAIT=1) |
| `52dfd12ea1f2` | 11-27 10:42 | CONFLITO (README.md,host.rs,draw.rs) |  | fxceless | Ray-tracing fixes and a lock stall fix; README says where ray tracing is |
| `bd6fbce42601` | 11-27 10:07 | CONFLITO (memory.rs,make.rs) |  | fxceless | Ray-tracing build (work in progress): the title's own ray tracing on by default |
| `c12a77f446a3` | 11-27 01:50 | CONFLITO (play-foxhound.ps1) |  | nvidia-fork/pr/1577 | Launcher -Fast: graphics pipelines from pieces (refusing what does not translate) and the parallel submit switches; ray tracing stays off |
| `9a9091d180f0` | 11-27 00:28 | CONFLITO (README.md,draw.rs,memory.rs) |  | fxceless | Ray tracing runs: the structure builder no longer stalls the title; rays see the structures |
| `685f4c08b175` | 11-26 22:40 | CONFLITO (AGENTS.md,native_1440p.rs,run.rs) |  | nvidia-fork/pr/1577 | Ray tracing through the title's builder calls, wide display mode, frame rate fix |

(+39 nao listados; todos em `runs\state\upstream-backlog.json`)

## TRAVA DA GPU (submissao que nao termina) (166; LIMPO: 25; NOVOS: 13)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `ca7eec4293f6` | 12-01 18:22 | LIMPO |  | nvidia-fork/pr/4834 | watch-rig: reset the CPU baseline when PIDs change |
| **NOVO** `5993f4fd2113` | 12-01 02:06 | LIMPO |  | nvidia-fork/pr/4778 | Warm: wake the watchdog when its worker finishes |
| **NOVO** `dd7e00a2c94d` | 12-01 00:52 | LIMPO |  | nvidia-fork/pr/4595 | Shaders: an atomic add of a negation on group memory is a compare-exchange loop (re-land of #1939 on main) |
| **NOVO** `e0945309537d` | 12-01 00:42 | LIMPO |  | nvidia-fork/pr/4606 | Skip writeback waits for unchanged page-mapping batches |
| **NOVO** `5ddd69f5650b` | 11-30 23:54 | LIMPO |  | nvidia-fork/pr/4756 | perf(gpu): prioritize un-uploaded textures, unblock catch-up under non-critical RAM pressure, and fast-fail unchanged() (VICTORY_TEXTURE_FAST_QUEUE=1) |
| **NOVO** `304a4219c12a` | 11-30 18:57 | LIMPO |  | nvidia-fork/pr/4680 | Shaders: guarded uniform VALU results skip the wave exchange (VICTORY_GUARDED_UNIFORM, on; =0 off) |
| **NOVO** `5fabb46eaf6e` | 11-30 18:44 | LIMPO |  | nvidia-fork | README: What this fork brings covers every release, fix and project change so far (22 releases, 801 merged PRs) |
| **NOVO** `8d72508ab5d1` | 11-30 18:44 | LIMPO |  | nvidia-fork/pr/4636 | Change directory name in README instructions |
| **NOVO** `dfd67aea552d` | 11-30 18:40 | LIMPO |  | nvidia-fork/pr/4651 | Textures: a slot found unchanged takes its recheck print from the bytes that found it (VICTORY_SAME_PRINT, on; =0 off) |
| **NOVO** `490cdbc9b375` | 12-01 10:25 | CONFLITO (host.rs,rings.rs,lib.rs) |  | nvidia-fork/pr/4835 | Ring telling v2 (VICTORY_RING_TOLD=1, off): frame flip, writeback job and cache writeback hooked; rings 0-2 only. Correct (0 stale with VICTORY_REFRESH_CHECK) but slower: submitting thread 26.0/27.1 ms against 19.1/22.1, refreshes 9.0/8.4 against 6.2/7.0, blocks guarded again unchanged |
| **NOVO** `2e9d1f06b4f9` | 12-01 07:28 | CONFLITO (AGENTS.md,HIPOTESES.md,RELATO-FORK-deadlock-e-gather.md) |  | tropabxd/workspace-docs | Validacao do conserto da queda: H125-H134 (10 runs, zero recusas, passagem por buffer em todas), H132 device removed da outra classe (suspects.txt), H135 exe final 26,3 zero falhas; relato N; AGENTS.md (regra 33, sonda, queda consertada) |
| **NOVO** `44e2dea3ede2` | 12-01 06:44 | CONFLITO (shadow.rs) |  | nvidia-fork/pr/4340 | Copies whose shader writes stay on the card: a range taken again with no title write since sends only what changed; VICTORY_CLOBBER_WATCH=1 logs what puts older bytes over card writes (#1387) |
| **NOVO** `deb4797ac9fd` | 11-30 22:06 | CONFLITO (watch.rs) |  | nvidia-fork/pr/4771 | Watch: a landing opens its guards after the protection changes in flight (VICTORY_WATCH_UNLOCKED_PROTECT) |
| `720abfd28016` | 12-01 02:30 | LIMPO |  | nvidia-fork/pr/4001 | Fix shader cache invalidation for translator changes |
| `dc2d7fdb98a6` | 11-30 22:10 | LIMPO |  | nvidia-fork/pr/4470 | victory-simd: shared AVX2 kernels for changed_runs and DSP convolution |
| `283809803596` | 11-30 19:24 | LIMPO |  | nvidia-fork/pr/2500 | F1 menu tests: the variables they change come back, also on a failed assertion |
| `8fe7322c7dc6` | 11-30 13:36 | LIMPO |  | nvidia-fork/pr/2825 | Tools: victory-probe-mod, an F4 mod menu and unattended test plans (outside the workspace, the layer unchanged) |
| `b40c092ffb7a` | 11-30 12:50 | LIMPO |  | nvidia-fork/pr/3971 | XNetworking: change registrations send their initial notification |
| `43eb77ffb3bb` | 11-30 04:09 | LIMPO |  | nvidia-fork/pr/3696 | Linux notes: Wine 11.23 has the view-tree server change, preparing 48 to 34 ms on an RTX 4090 |
| `04d914401a24` | 11-30 02:42 | LIMPO |  | nvidia-fork/pr/3501 | victory-shader: optimize Wave32 DXIL codegen (gate meet tallies, waveIsFirstLane LDS stores, strided zero_meet_slots, fused exchange_halves_two, Wave32 ballots) |
| `d6c631e45e4b` | 11-30 02:21 | LIMPO |  | nvidia-fork/pr/3235 | gpu(panel): retire old Buffers on format/scale change instead of mem::forget |
| `dd1fa13a492d` | 11-29 23:38 | LIMPO |  | nvidia-fork/pr/3723 | Windows outside buffers: with the PC's memory short, a window asked for in 8 of the last 44 s waits 10 s before it is let go, and one made again within 30 s of its last let-go waits 20, 40, then 60 s, where the PC's idle time alone gave 2-5 s and windows in use were let go and made again seconds later; with memory to spare nothing changes |
| `d8a0486833af` | 11-29 19:57 | LIMPO |  | nvidia-fork/pr/3631 | Integrate texture queue and residency changes from PR #2870 |
| `39eb406216f8` | 11-29 18:27 | LIMPO |  | nvidia-fork/pr/3643 | xmem tests: the range lock's "never waits" check holds the change itself, so the module's other tests are not counted |
| `7c8ae01bcf89` | 11-29 16:29 | LIMPO |  | nvidia-fork/pr/3590 | GPU change detection for copies in the PC's memory: VICTORY_GPU_DIRTY=1, F1 GPU CHANGE DETECTION |
| `c0550fd64803` | 11-29 16:23 | LIMPO |  | nvidia-fork/pr/2450 | docs: correct the watchdog's thread start and the +0x3e42541 cause |
| `6c054456266f` | 11-29 01:23 | LIMPO |  | nvidia-fork/pr/3393 | docs: 8 GB cards: why the budget decides the frame rate, the change, settings that help, what is open |
| `ee7beae302dc` | 11-28 03:20 | LIMPO |  | nvidia-fork/pr/1135 | HLE/xnetworking: change registrations send their initial notification |
| `e9f68f8e41a4` | 11-24 22:39 | LIMPO |  | bittertea/try/wave64 | Shaders: wave64 mesh code counts lanes the host's way on 32-lane hosts |
| `e36232dfae22` | 11-30 16:25 | CONFLITO (host.rs) |  | nvidia-fork/pr/3929 | fix(host): the level executor's copies and Run barriers note their writes for the batched clamp (BATCH=3 stays off: the title hides waits in its video path - hangs there) |
| `8a1abb0af71e` | 11-30 10:33 | CONFLITO (ahead.rs) |  | nvidia-fork/pr/2015 | victory-gpu: reclaim idle ahead buffers by default under pressure, back off on sustained OOM/device removal, and report buffer OOMs |
| `57fc0b630c97` | 11-30 09:50 | CONFLITO (host.rs) |  | nvidia-fork/pr/3590 | SUBMIT_SPLIT default: A/B decides alone; yields to late fills, fills beside, residency later and GPU change detection (review) |
| `6a39f5c6cd6a` | 11-30 09:08 | CONFLITO (play.rs,make.rs) |  | nvidia-fork/pr/3929 | fix(pipeline,play): eliminate 215s inline compute-compile 0-FPS hang and restore shader cache key |
| `ea9c822d62f3` | 11-30 02:59 | CONFLITO (watch.rs) |  | nvidia-fork/pr/3105 | perf(gpu): dense watch::Tracked with lock-free clean skip, guard/sync_heaps trims, and 4x unrolled safe_changed |
| `f7b2a75578dd` | 11-30 02:41 | CONFLITO (host.rs) |  | nvidia-fork/pr/3612 | The cuts' test stands apart from where other changes add theirs |
| `1e02966d5a8d` | 11-30 02:09 | CONFLITO (list.rs) |  | nvidia-fork/pr/3062 | List: copies left out change nothing, both sides grow first, read backs return what was written, shapes compare in blocks |
| `6c43eb501e5f` | 11-30 01:55 | CONFLITO (host.rs) |  | nvidia-fork/pr/3590 | Timeline detail switches for the 250 ms hangs at a present (diagnostics builds) |
| `8bd0f8a86382` | 11-30 01:24 | CONFLITO (host.rs) |  | nvidia-fork/pr/3476 | Texture queue: a test that reads the news while posted changes are made |
| `d0bbfb6119b8` | 11-30 01:19 | CONFLITO (host.rs) |  | nvidia-fork/pr/3476 | Texture queue: the posted count stays up until the posted changes are made |
| `7089ce3cea16` | 11-29 23:00 | CONFLITO (draw.rs,host.rs) |  | nvidia-fork/pr/3446 | Diagnostics: which shaders' declared writes the compare hashes, and how much of it changed (VICTORY_DECLARED_BY) |
| `075c0a938868` | 11-29 22:04 | CONFLITO (unified-memory-audit.md) |  | nvidia-fork/pr/3268 | Audit: a PC of 16 GB with a card of 8 GB, steady-state figures for the refresh bench, and one change tried and not kept |
| `0ad981f849c1` | 11-29 21:33 | CONFLITO (host.rs) |  | nvidia-fork/pr/2888 | GPU: retry a mesh pipeline refused with E_OUTOFMEMORY after making room |
| `767ba3cf78be` | 11-29 20:54 | CONFLITO (copystat.rs,host.rs,lib.rs) |  | nvidia-fork/pr/3509 | Preserve Series X graphics changes and add opt-in memory diagnostics |
| `087b93d85d5c` | 11-29 19:57 | CONFLITO (sampled.rs) |  | nvidia-fork/pr/3631 | Integrate texture queue and residency changes from PR #2608 |
| `619f80f01338` | 11-29 19:57 | CONFLITO (draw.rs,resource.rs) |  | nvidia-fork/pr/3631 | Integrate texture queue and residency changes from PR #3406 |

(+121 nao listados; todos em `runs\state\upstream-backlog.json`)

## TELA PRETA (imagem nao chega ao present) (171; LIMPO: 33; NOVOS: 11)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `a545dc12299e` | 12-01 10:01 | LIMPO |  | nvidia-fork/pr/4813 | perf(texture): enable direct R32_UINT/SINT <-> R9G9B9E5_SHAREDEXP alias copies by default |
| **NOVO** `7b43774a7554` | 12-01 07:55 | LIMPO |  | nvidia-fork/pr/4789 | Frame generation: FSR 3 from the title's own upscaler, no DLSS (VICTORY_FG_OWN=1) |
| **NOVO** `f2fa03bbd1c7` | 12-01 07:31 | LIMPO |  | nvidia-fork/pr/4330 | native_1440p: VICTORY_NATIVE_WIDE's comment says what broke wide outputs and that it follows now |
| **NOVO** `4eba5ecb5515` | 12-01 07:31 | LIMPO |  | nvidia-fork/pr/4330 | Native output: 21:9 and 32:9 keep their shape (window, UI targets and upscaler at the output's size) |
| **NOVO** `2abba8ef801f` | 12-01 05:20 | LIMPO |  | nvidia-fork/pr/3690 | Frame generation: depth and motion copied at the upscaling (grain with the minimap) |
| **NOVO** `34ef259b9764` | 12-01 01:45 | LIMPO |  | nvidia-fork/pr/4700 | VICTORY_PACE brings the presenting thread that keeps it |
| **NOVO** `b765897118b4` | 12-01 00:52 | LIMPO |  | nvidia-fork/pr/4382 | sRGB views of typed textures keep their format where the host casts fully typed formats |
| **NOVO** `d751989078c9` | 11-30 18:45 | LIMPO |  | nvidia-fork/pr/4658 | Present: one 10-bit swap chain format for the whole run (VICTORY_FIXED_SWAP, on; =0 off) |
| **NOVO** `74e8af578f01` | 12-01 12:02 | CONFLITO (draw.rs) |  | nvidia-fork/pr/4347 | Ambient: hold the resolved reflections to the light around (glowing eyes and floors indoors) |
| **NOVO** `43e71d16c6ee` | 12-01 07:31 | CONFLITO (native_1440p.rs) |  | nvidia-fork/pr/4330 | native_1440p: display_mode doc wording |
| **NOVO** `2f4040899d91` | 12-01 00:52 | CONFLITO (host.rs,resource.rs) |  | nvidia-fork/pr/4382 | Block sRGB pairs in a table of their own: SRGB's unordered access paths stay as they were |
| `ba7f1a9a217b` | 11-30 19:24 | LIMPO |  | nvidia-fork/pr/2482 | docs: README-nvidia links resolve from docs/ |
| `6f64d61bb562` | 11-30 18:45 | LIMPO |  | nvidia-fork/pr/3011 | get-fsr: AMD's PC upscaler is fetched too |
| `2d8be14087e4` | 11-30 17:56 | LIMPO |  | nvidia-fork/pr/4178 | Document native 1440p buffer window measurements |
| `5ba50124373a` | 11-30 16:48 | LIMPO |  | nvidia-fork/pr/3857 | Fetch script: AMD's FSR upscaler DLL too, with its pinned hash (the fetch-script part of #1236) |
| `85f97518a0cb` | 11-30 16:48 | LIMPO |  | nvidia-fork/pr/3857 | AMD FSR on the PC FidelityFX path: the newest upscaler asked for, FSR 3 frame generation on it, FSR 4's falls back to FSR 3's |
| `7b35bc138a87` | 11-30 12:20 | LIMPO |  | nvidia-fork/pr/3913 | Diagnostics: sample the native FSR 3 present cadence |
| `89569b8251e3` | 11-30 08:17 | LIMPO |  | nvidia-fork/pr/1988 | Present queue: asked for where frame generation owns the swap chain, presents are called as without it |
| `29cdc4af46ac` | 11-30 05:45 | LIMPO |  | nvidia-fork/pr/3743 | Streamline: upscaling's constants logged now and then (jitter, sizes, motion scale, reset, planes) |
| `43419becd17d` | 11-30 04:07 | LIMPO |  | nvidia-fork/pr/3718 | Streamline: the frame generation watch counts about 2 s of presents, not 90 |
| `3d57b92b3acd` | 11-30 01:57 | LIMPO |  | nvidia-fork/pr/3602 | 8 GB cards: the targets' reserve settles, and textures made level by level never draw black |
| `444820919ba5` | 11-30 00:19 | LIMPO |  | nvidia-fork/pr/3436 | Bench: count FSR frame generation presents in run summaries |
| `b439c05a190a` | 11-30 00:19 | LIMPO |  | nvidia-fork/pr/3830 | Barriers: the console's present state, copies within one texture and split UAV barriers made fit for the PC runtime, and every barrier checked against its rules before it is recorded (VICTORY_BARRIER_FIT=0: as before) |
| `9d916d298c20` | 11-30 00:11 | LIMPO |  | nvidia-fork/pr/3728 | fsr: make the swap chain with FidelityFX SDK 2.3.0's DLLs too (API 3.1.7) |
| `48fd9e523aad` | 11-29 22:47 | LIMPO |  | nvidia-fork/pr/2787 | Aryan's PC: A/B test kit (settings backed up and restored), log report, test plan, and the investigation notes (black objects, ray tracing, copy cost) |
| `1752deaf277d` | 11-29 22:07 | LIMPO |  | nvidia-fork/pr/2461 | Resolve large physical pools in the checked cache directory |
| `036e92041c20` | 11-29 21:47 | LIMPO |  | nvidia-fork/pr/3225 | XG: every tail mip names its position, 3D tail mips are placed by it, element offsets count from the plane |
| `ad0f10488505` | 11-29 17:29 | LIMPO |  | nvidia-fork/pr/1727 | Frame generation without interface tags in HDR, where the game's planes fit none |
| `1091a75bb1ca` | 11-29 16:14 | LIMPO |  | nvidia-fork/pr/2632 | Test display-plane view selection in default builds |
| `7d78d439dada` | 11-29 16:10 | LIMPO |  | nvidia-fork/pr/2646 | Compose test: an sRGB BGRX plane gets the plain UNORM view, as every sRGB plane does since 95f6ef0f |
| `0bfab089fa89` | 11-29 14:25 | LIMPO |  | nvidia-fork/pr/2371 | FSR 3 frame generation: the presenter sleeps and waits for its fence instead of spinning (VICTORY_FSR_PACING) |
| `2b1fe786d666` | 11-29 12:41 | LIMPO |  | nvidia-fork/pr/2309 | native_1440p: size UI pool for 2560x1440 and query physical monitor size |
| `9c1375437783` | 11-28 16:58 | LIMPO |  | nvidia-fork/pr/1177 | fix: resolve clippy warnings, add Streamline dir discovery, and fix check mode |
| `e151e71fa09f` | 11-26 03:31 | LIMPO |  | belobug/a-publier | Output size and render scale switches (VICTORY_OUTPUT, VICTORY_RENDER_SCALE, VICTORY_UPSCALER; off by default), byte-checked |
| `d214807a3a34` | 11-24 22:22 | LIMPO |  | fqy | GPU: 16-bit float RGBA stands in for R9G9B9E5 render targets |
| `7ecc6209b8b3` | 11-23 21:01 | LIMPO |  | muhammed/pr-integration | README: the first screen stays black for a while when the game is on a hard drive |
| `61adeee44d31` | 12-01 00:31 | CONFLITO (host.rs) |  | nvidia-fork/pr/3978 | GPU: opt-in per-present drain on stage 3 (VICTORY_PRESENT_DRAIN=1) |
| `46fe6f813305` | 11-30 20:07 | CONFLITO (host.rs,host.rs,card_steps.rs) |  | nvidia-fork/pr/3966 | Own cached textures, bound CPU reads and fence presentation teardown |
| `e7085682554b` | 11-30 19:55 | CONFLITO (fidelityfx.rs) |  | nvidia-fork/pr/4409 | FidelityFX: a stand-in context where the title's own could not be made (DLSS on), no divide by zero at the first upscaling (#3885, #170) |
| `0889bdd1fc8c` | 11-30 19:02 | CONFLITO (list.rs) |  | nvidia-fork/pr/4202 | gpu: VICTORY_CARD_TIME (card time by kind of command, release builds, 1 frame in 60) and VICTORY_ALIAS_DIRECT (R32_UINT to R9G9B9E5 alias copies straight, no buffer) |
| `86b33f17db57` | 11-30 18:45 | CONFLITO (play.rs) |  | nvidia-fork/pr/3011 | FSR 4 files: the launcher's folder has the upscaler, a failed upscaler names itself |
| `670b784c9550` | 11-30 16:49 | CONFLITO (host.rs) |  | nvidia-fork/pr/3851 | Frame pacing: VICTORY_FRAME_PACE=auto or <ms> spaces the presents in the world evenly, no sooner than the one before plus a target; VICTORY_PACE_AT_PRESENT=1 takes the wait at our present to the host (off unless set) |
| `8cd9df340df7` | 11-30 16:48 | CONFLITO (streamline.rs,fsr.rs) |  | nvidia-fork/pr/3857 | Launcher: --fg-type fsr with frame generation and no DLSS is AMD's PC FSR upscaling with FSR 3 frame generation |
| `517504b238e8` | 11-30 15:56 | CONFLITO (host.rs) |  | nvidia-fork/pr/4033 | Route DLSS app presents through Streamline automatically |
| `22406f7d1755` | 11-30 15:14 | CONFLITO (HIPOTESES.md,STATE.md,UPSTREAM-LOG.md) |  | tropabxd/workspace-docs | Workspace 30/11 15:30: a C12 (nvidiafork10) registrada no pipeline - main do fork de 30/11 (84bd61e2c) + hotfix + PRs + nossos consertos por cherry-pick + lado do tradutor do 3102; ambiente = perfil do play-nvidia.ps1 + conjunto de benchmark do victory play, explicito; H40-H43 na fila (arvores eram os leave-outs; a 2a quebra e' o jogo tirando de lista vazia; a C12 entra no mundo sem congelar, biblioteca fria); ferramentas: conflicts.py/resolve.py (ler e resolver conflitos de merge), set_c12_env.py, screenrec.py acha o victory.exe com a janela do jogo |

(+126 nao listados; todos em `runs\state\upstream-backlog.json`)

## CACHE / PIPELINES (aquecimento, PSO) (124; LIMPO: 24; NOVOS: 18)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `65269e71bb57` | 12-01 10:11 | LIMPO |  | nvidia-fork/pr/4785 | Report a missing shader book before warming pipelines |
| **NOVO** `2575e99c7880` | 12-01 08:36 | LIMPO |  | nvidia-fork/pr/4682 | perf(gpu): deduplicate and parallelize texture readback landing across flight lists |
| **NOVO** `59e8d2c826db` | 12-01 07:31 | LIMPO |  | nvidia-fork/pr/3702 | Pipeline library: a cold run saves it early (200 new pipelines, 30 s in the world), not first after 180 s |
| **NOVO** `e3e5243f9d93` | 12-01 07:31 | LIMPO |  | nvidia-fork/pr/4256 | victory warm --waited: the book's compute pipelines and screen passes no run drew with, made ahead (VICTORY_WARM_WAITED=1) |
| **NOVO** `2dc298e45a97` | 12-01 04:03 | LIMPO |  | nvidia-fork/pr/4410 | warm: name pipeline library worker threads for compilemem admission |
| **NOVO** `cfc241c43747` | 12-01 04:02 | LIMPO |  | nvidia-fork/pr/2359 | gpu: deduplicate per-list ambient gather, scope UAV barriers, and widen mean/gather warps |
| **NOVO** `10e84bba5ba3` | 12-01 02:47 | LIMPO |  | nvidia-fork/pr/3744 | Menu warm-up: victory play makes host pipelines beside the title at its menus |
| **NOVO** `3419ebd048c6` | 12-01 02:47 | LIMPO |  | nvidia-fork/pr/3747 | Pipeline library: the one saved last takes the old one's place even while the run before ends |
| **NOVO** `92097589ba85` | 12-01 02:23 | LIMPO |  | nvidia-fork/pr/4360 | gpu/pipeline: handle PSO subobjects 25..=29 & 100..=102 and add FourCC::ACGS |
| **NOVO** `5993f4fd2113` | 12-01 02:06 | LIMPO |  | nvidia-fork/pr/4778 | Warm: wake the watchdog when its worker finishes |
| **NOVO** `540e126e0e66` | 12-01 01:49 | LIMPO |  | nvidia-fork/pr/4198 | Warm --used fills the host pipeline library by default, and its library marks leave out the exe path (#1483) |
| **NOVO** `cf9b91b6ba1e` | 11-30 22:11 | LIMPO |  | nvidia-fork/pr/3895 | Pipeline library: a run's end keeps a preload's library for the same translations (#3883) |
| **NOVO** `1cf2cbb18b82` | 11-30 18:47 | LIMPO |  | nvidia-fork/pr/3524 | shader, host: cap early wave64 folding at 65 VGPRs, scope Batch::title_written_at, deduplicate texbacks, and forward put_off in split send |
| **NOVO** `c3675fd593c6` | 12-01 07:31 | CONFLITO (library.rs) |  | nvidia-fork/pr/3702 | Pipeline library: the trail tells a pipeline new to the library as new, not as a load that failed |
| **NOVO** `420bdad281c4` | 12-01 07:31 | CONFLITO (library.rs) |  | nvidia-fork/pr/4255 | Pipeline library: a save its interval held back follows when the interval is over (VICTORY_LIBRARY_SAVE_FOLLOW) |
| **NOVO** `821f4a833e12` | 12-01 07:26 | CONFLITO (main.rs) |  | nvidia-fork/pr/3347 | Compile memory admission by the process: on in warm, preload and shaders, off in a run (VICTORY_COMPILE_MEMORY=1/0 for every process) |
| **NOVO** `f46bb8a0a1c7` | 12-01 01:49 | CONFLITO (warm.rs) |  | nvidia-fork/pr/4198 | warm: say the shared switch is off only when it is, and reword its helper (#1483) |
| **NOVO** `492f24084d09` | 12-01 01:48 | CONFLITO (host.rs) |  | nvidia-fork/pr/3943 | perf(gpu): lock-free warm fast path, off-lock sweep, and batched land in memory::ready |
| `b679c37cabe1` | 11-30 19:03 | LIMPO |  | nvidia-fork/pr/4202 | VICTORY_NATIVE_DUMP is not a translation switch (shader cache key test) |
| `2cf688253204` | 11-30 16:36 | LIMPO |  | nvidia-fork/pr/4192 | Reuse shared warm marks for the selected adapter library |
| `1892a33dffdf` | 11-30 13:59 | LIMPO |  | nvidia-fork/pr/3501 | victory-shader: do not hoist FDivArcp in LICM (fixes NVIDIA PSO 0x8007000E) |
| `02478dc31b2f` | 11-30 11:33 | LIMPO |  | nvidia-fork/pr/4134 | Linux notes: pipelines remade every start on vkd3d-proton's descriptor heaps; one process for warm-ups |
| `1b4efb96e1cf` | 11-30 09:24 | LIMPO |  | nvidia-fork/pr/3588 | Surface pipeline journal read errors during warm and preload |
| `47410e472609` | 11-30 02:33 | LIMPO |  | nvidia-fork/pr/3599 | Fix in-flight faults after instruction patching |
| `203afea684f8` | 11-29 05:08 | LIMPO |  | nvidia-fork/pr/3393 | Pipeline library: no rebuild at the end of a run shorter than 10 minutes |
| `5188f104d810` | 11-29 03:13 | LIMPO |  | nvidia-fork/pr/1749 | Pipeline library: is_multiple_of for the progress line, for clippy |
| `06df5c26934c` | 11-28 22:02 | LIMPO |  | nvidia-fork/pr/1449 | gpu: measure the compare's passes warm, cold, and with the results in PC memory |
| `c90fd0e59501` | 11-26 13:24 | LIMPO |  | tropabxd | Diagnostics: retain shader hash and error for each warm-up failure |
| `06161b91f26c` | 11-25 07:07 | LIMPO |  | vitoriabr | hle: remove duplicate warm_shader definition after PR #6 merge |
| `abef2875affb` | 11-30 18:48 | CONFLITO (HIPOTESES.md,STATE.md,pipeline.ps1) |  | tropabxd/workspace-docs | Docs 30/11 18:50: C13 (nvidiafork11 = C12 + PRs #4148 #4138 #4144 #4161) registrada no pipeline - H55 17,6 (sem ganho; padroes do #4138 ligados por conta propria), H56 19,1 e H57 19,6 com SWEEP_AHEAD=0;REAPER=0;ASYNC_SWEEP=0 (os quatro PRs nao dao fps aqui; nao ligar os fios de fundo numa maquina de 6 nucleos da); cache de driver e' por caminho do exe (semeado, fila de PSOs pico 1); quem gasta o CPU: por processo (procs.py) e por fio (threads.py - 7,7 fios no jogo, 2,0 em traducao de listas, 0,7 em D3D Background); Chrome do jogador em 45% do PC com o jogo fechado; perframe.py/lastlines.py/cardpipes.py (censo da placa por pipeline) |
| `4228850d9bf0` | 11-30 14:19 | CONFLITO (known.rs) |  | nvidia-fork/pr/3974 | Masked pixel twins are booked: warm --used and the prefetch can make them |
| `df9a64db60b1` | 11-30 12:23 | CONFLITO (shader_cache.rs,mod.rs) |  | nvidia-fork/pr/4076 | fix(shader): fail-closed LDS meeting, write-only switch, hazard proof, wave range in cache key |
| `fa6e17991eca` | 11-30 09:42 | CONFLITO (host.rs) |  | nvidia-fork/pr/3958 | Reduce redundant submit refreshes and reuse in-flight write ranges |
| `6a39f5c6cd6a` | 11-30 09:08 | CONFLITO (play.rs,make.rs) |  | nvidia-fork/pr/3929 | fix(pipeline,play): eliminate 215s inline compute-compile 0-FPS hang and restore shader cache key |
| `be1778597814` | 11-30 07:43 | CONFLITO (warm.rs,known.rs) |  | nvidia-fork/pr/1923 | victory warm: each pipeline without a host pipeline is told, with why |
| `e070503fbdd5` | 11-30 02:45 | CONFLITO (library.rs) |  | nvidia-fork/pr/3502 | victory-gpu: use AddressHash for HostList states/twins, wire fetch_buffer, RwLock SHADERS, dedup LIVE PSOs |
| `2d1135175544` | 11-30 02:42 | CONFLITO (lower.rs,tests.rs) |  | nvidia-fork/pr/3501 | victory-shader: deduplicate SLOT_SAMPLED marks across dominating IR blocks and preserve handle reuse |
| `7821069b6c0e` | 11-30 00:18 | CONFLITO (budget.rs,heat.rs,lib.rs) |  | nvidia-fork/pr/3723 | Tiers: a use noted with a plain store, not a read-modify-write, on the line every thread of a hot copy writes; the policy module and IdleRule's floor described as they work; tests for a reader behind the newest note, notes from the past ignored, many threads on the same seconds, the cut keeping warm spares and freeing a tied group, limits not known, and block_covering in the crate itself |
| `a73a90e9c54c` | 11-29 23:42 | CONFLITO (host.rs,library.rs,make.rs) |  | nvidia-fork/pr/3648 | GPU: keep PSO compile deferrals local to each attempt |
| `21befa439d67` | 11-29 20:28 | CONFLITO (play-foxhound.ps1) |  | nvidia-fork/pr/3073 | play-foxhound: -PreloadAll warms every pipeline the title declared, -SkipRayWork leaves out ray-tracing feeds |
| `0646e843748f` | 11-29 19:41 | CONFLITO (main.rs,host.rs,watch.rs) |  | nvidia-fork/pr/3929 | perf(v1129,rtx3060): fix <128GiB XMem warm-boot crash, async bury/recycle, Win10 narrow barriers, lock-free sift, split submit |
| `30a368947c4b` | 11-29 17:06 | CONFLITO (pipeline.ps1) |  | tropabxd/workspace-docs | Workspace 29/11 17:08: arvore nvidiafork3 (C3: hotfix + PRs #3067 #3063 #3058 #2993 + NAN_SCRUB, com INVERTED_MISS/COHERENT_GLC/LOOP_LIMIT ligados) registrada por tools/register_fork_tree.py (regra 26); warm_fork.ps1 aceita -Exe e -Cache |
| `5cf20a6d5aa0` | 11-29 03:09 | CONFLITO (library.rs) |  | nvidia-fork/pr/1583 | Pipeline library: the writer lock is an open with no sharing, as File::try_lock needs Rust 1.89 and the floor is 1.88 |
| `fa55d86a4285` | 11-29 01:54 | CONFLITO (.gitignore,run.rs,ryzen-9900x-rtx-3070ti.md) |  | nvidia-fork/pr/730 | Precaching for VILauncher: PRECACHE.cmd, and shaders, warm and preload keep to VICTORY_SHADER_CACHE_DIR |
| `c9ddc6cef895` | 11-29 01:52 | CONFLITO (README.md,main.rs,play.rs) |  | nvidia-fork/pr/1356 | Native 1:1 mouse aiming, vehicle controls, pre-launch DLSS warm-up, and portable launcher |

(+79 nao listados; todos em `runs\state\upstream-backlog.json`)

## WAVE64 / LANES (287; LIMPO: 28; NOVOS: 11)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `427c778a65c9` | 12-01 10:25 | LIMPO |  | nvidia-fork/pr/4835 | BCPack: the payload burst with AVX-512 (#3798 on main's lane rules) |
| **NOVO** `2247b5de7d01` | 12-01 10:25 | LIMPO |  | nvidia-fork/pr/4835 | VICTORY_WAVE_CHEAP=<shader hashes>: named wave64 programs take the approximate per-host-wave form first (cached apart); wave_why example reports a container's wave form offline |
| **NOVO** `fd81b67c6df6` | 12-01 08:40 | LIMPO |  | nvidia-fork/pr/4777 | Lower proved full-LDS allocations on linear wave32 groups |
| **NOVO** `9064dd9a944a` | 12-01 07:31 | LIMPO |  | nvidia-fork/pr/3440 | Shaders: a folded program takes every branch on a lane mask wave-wide |
| **NOVO** `e01c659c02bd` | 12-01 07:31 | LIMPO |  | nvidia-fork/pr/3402 | Shaders: a lane mask written a dword at a time keeps its high dword |
| **NOVO** `6b4e52600f4a` | 12-01 07:31 | LIMPO |  | nvidia-fork/pr/3440 | Shader cache: KEYED holds 48 names with VICTORY_WAVE_FOLDED_LANES |
| **NOVO** `b103b428695d` | 12-01 04:02 | LIMPO |  | nvidia-fork/pr/2358 | shader: accept purely commutative non-returning 32-bit integer LDS atomics in Wave32 regions |
| **NOVO** `5c7be09babc4` | 12-01 01:47 | LIMPO |  | nvidia-fork/pr/4170 | shader(rayquery): lift wave64 bvh64 and deep-cascade/merged bvh32 loops to RayQuery |
| **NOVO** `3615d2c3b94a` | 12-01 00:00 | LIMPO |  | nvidia-fork/pr/4357 | Shaders: use one select for the first lane of a split wave |
| **NOVO** `1cf2cbb18b82` | 11-30 18:47 | LIMPO |  | nvidia-fork/pr/3524 | shader, host: cap early wave64 folding at 65 VGPRs, scope Batch::title_written_at, deduplicate texbacks, and forward put_off in split send |
| **NOVO** `3f521b79674f` | 12-01 00:52 | CONFLITO (folded_tests.rs,lower.rs) |  | nvidia-fork/pr/4399 | Shaders: SCC of a lane mask operation counts the console's bits outside a partial group |
| `b75ce26c1210` | 11-30 19:02 | LIMPO |  | nvidia-fork/pr/4202 | VICTORY_NATIVE_DUMP: console code of wave64 programs on the form ladder as text, by offset |
| `76c582cfe3bd` | 11-30 16:09 | LIMPO |  | nvidia-fork/pr/3967 | perf(shader): specialize wave32 ballots and guarded float selects in DXIL lowering |
| `7f6f4e47d3d1` | 11-30 14:21 | LIMPO |  | nvidia-fork/pr/4483 | View heaps compact without a resizable BAR (VICTORY_VIEW_HEAPS=wide/compact); VICTORY_HOST_WAVE=32 translates for 32-lane waves on RDNA; VICTORY_TITLE_DLL_DENY hides named title DLLs |
| `29cdc4af46ac` | 11-30 05:45 | LIMPO |  | nvidia-fork/pr/3743 | Streamline: upscaling's constants logged now and then (jitter, sizes, motion scale, reset, planes) |
| `04d914401a24` | 11-30 02:42 | LIMPO |  | nvidia-fork/pr/3501 | victory-shader: optimize Wave32 DXIL codegen (gate meet tallies, waveIsFirstLane LDS stores, strided zero_meet_slots, fused exchange_halves_two, Wave32 ballots) |
| `177d121d025a` | 11-29 23:18 | LIMPO |  | nvidia-fork/pr/3446 | Timing run: each pipeline's threads a call and time a thread, and whether its console program is wave64 |
| `036e92041c20` | 11-29 21:47 | LIMPO |  | nvidia-fork/pr/3225 | XG: every tail mip names its position, 3D tail mips are placed by it, element offsets count from the plane |
| `f6e4db64ad79` | 11-29 21:12 | LIMPO |  | nvidia-fork/pr/1674 | tests: add inactive-lane POPS wait regression |
| `41f241a876e8` | 11-29 20:07 | LIMPO |  | nvidia-fork/pr/2076 | Shaders: the divergent quad-read test checks broadcasts in full-lane blocks too |
| `ad0f10488505` | 11-29 17:29 | LIMPO |  | nvidia-fork/pr/1727 | Frame generation without interface tags in HDR, where the game's planes fit none |
| `1091a75bb1ca` | 11-29 16:14 | LIMPO |  | nvidia-fork/pr/2632 | Test display-plane view selection in default builds |
| `7d78d439dada` | 11-29 16:10 | LIMPO |  | nvidia-fork/pr/2646 | Compose test: an sRGB BGRX plane gets the plain UNORM view, as every sRGB plane does since 95f6ef0f |
| `15aa188b1b32` | 11-28 21:02 | LIMPO |  | nvidia-fork/pr/1929 | Test: "some lane is left" as a number on a host of 32-lane waves |
| `a51c1ea9ee47` | 11-25 12:10 | LIMPO |  | vitoriabr | shader: recover a wave64 mask restored from split scalar copies |
| `691ff2025ef0` | 11-25 12:03 | LIMPO |  | origin/pr-439 | Docs: summarize wave64 translation in the architecture guide |
| `f666e2517f84` | 11-25 11:19 | LIMPO |  | anyxboxx/main | docs: note de conception wave64 sur des GPU ├á waves de 32 lignes (#70) |
| `e9f68f8e41a4` | 11-24 22:39 | LIMPO |  | bittertea/try/wave64 | Shaders: wave64 mesh code counts lanes the host's way on 32-lane hosts |
| `f43117c42169` | 11-24 03:38 | LIMPO | T | belobug | Docs: plan for console wave64 compute on 32-lane hosts |
| `628f25ded634` | 11-30 21:47 | CONFLITO (lower.rs) |  | nvidia-fork/pr/3917 | Shaders: a wave32 console's mask operations keep their bits outside a partial group too |
| `dc99f73adcb4` | 11-30 16:05 | CONFLITO (AGENTS.md,HIPOTESES.md,STATE.md) |  | tropabxd/workspace-docs | Workspace 30/11 16:10: METODOLOGIA (pedido do jogador) - remote nvidia-fork configurado no repo VIctory (o fetch --all do passo 1 agora busca o main do fork e as cabecas de todos os PRs; os 12 branches locais antigos nvidia-fork/* renomeados para fork-snap-2911/*), tools/defaults_audit.py (padrao que virou no codigo, o ponto cego do diff de variaveis), regras 28-30 no AGENTS.md (cherry-picks em vez de merge; auditoria de padroes; arvore nova so mede quente); O MAR: VICTORY_WATER_LIGHT=1 no ambiente da C12 (o main deixa a luz da agua de fora por padrao em 32 lanes; RT estava ligado - provado no log); H44-H47 na fila com o mapa termo a termo (a regressao C12 x C11 e' a copia de volta: 3,9 -> 11,9 -> 28,8 ms) |
| `f83f1cf2a8ba` | 11-30 15:39 | CONFLITO (shader_cache.rs) |  | nvidia-fork/pr/4068 | Shaders: the console's two nested waterfalls over a per-lane texture and sampler offset are proven by their shape (VICTORY_WATERFALL_NESTED, on) |
| `7ee7e0f33e64` | 11-30 15:32 | CONFLITO (mod.rs) |  | nvidia-fork/pr/2261 | shader: skip pre-widen wave64 folding for curated wide_by_default kernels |
| `7161b62ca9d3` | 11-30 12:19 | CONFLITO (folded_tests.rs,lower.rs) |  | nvidia-fork/pr/3917 | Shaders: a lane mask read as a number keeps the console's bits for the lanes outside a partial group |
| `9794135bae88` | 11-30 11:28 | CONFLITO (wave64_tests.rs) |  | nvidia-fork/pr/3852 | Probe Wave32 support before shader readback tests |
| `b6427b380996` | 11-30 10:21 | CONFLITO (pipeline.rs,host.rs,host.rs) |  | nvidia-fork/pr/3852 | Translate voxelization geometry shaders and recover Wave32 masks |
| `e8d41e800ea1` | 11-30 06:39 | CONFLITO (HIPOTESES.md,STATE.md,history.csv) |  | tropabxd/workspace-docs | Docs 30/11 06:45: H19/H19b - o custo da imagem completa concentra na coleta de sondas de luz (irradiance gather 62->283 com GS no BVH); sem switch; candidatos Wave32 e pergunta ao fork |
| `a48d4df05811` | 11-30 05:52 | CONFLITO (streamline.rs) |  | nvidia-fork/pr/3743 | DLSS: upscaling's constants name the nearer plane as the near one, as frame generation's do |
| `f5031e25b1bf` | 11-30 02:25 | CONFLITO (bcpack.rs) |  | nvidia-fork/pr/3798 | BCPack: lanes_strip rounds with AVX-512 |
| `5821118cfdad` | 11-30 02:22 | CONFLITO (folded_tests.rs,fold.rs) |  | nvidia-fork/pr/2261 | shader: cap pre-widen wave64 folding at 255 host VGPRs and respect wide_fallback_skipped |
| `d2d0ac1a5588` | 11-29 22:55 | CONFLITO (translate.rs) |  | nvidia-fork/pr/3336 | Shaders: VICTORY_WAVE_VERIFY=check, a report-only checker for wave64 group barriers |
| `d3fba81ebc70` | 11-29 20:54 | CONFLITO (lower.rs,mod.rs) |  | nvidia-fork/pr/3509 | Translate BVH compute shaders for wave32 |
| `901ef475f755` | 11-29 19:38 | CONFLITO (findings.md,play-foxhound.ps1) |  | nvidia-fork/pr/3411 | Launcher: wave64 folding first, BVH_MISS and NAN_SCRUB as victory play |
| `802edaca40c1` | 11-29 19:13 | CONFLITO (shadow.rs) |  | nvidia-fork/pr/3508 | Stress harness for preparing on more than one thread: two lanes refresh overlapping copies while title threads write |
| `b2b09b56ed75` | 11-29 17:15 | CONFLITO (lower.rs,analysis.rs,mod.rs) |  | nvidia-fork/pr/2001 | Adapt paired Wave64 to the upstream analysis refactor |

(+242 nao listados; todos em `runs\state\upstream-backlog.json`)

## Issues e PRs atualizados desde 30/11 19:46 (Marvisak/VIctory)

Atualizados: 54 (limite de 100 por chamada). Relevantes para os nossos sintomas: 17.

| # | tipo | estado | atualizado (UTC) | titulo |
|---|---|---|---|---|
| [#3935](https://github.com/Marvisak/VIctory/pull/3935) | PR | open | 01/12 10:30 | Loader: neutralize the watchdog sentinels, keep its reporting |
| [#3932](https://github.com/Marvisak/VIctory/issues/3932) | issue | open | 01/12 10:28 | 8 GB Intel Arc: world-entry 0x80000003 is not VRAM exhaustion; two memory-ledger defects found while measuring |
| [#1567](https://github.com/Marvisak/VIctory/issues/1567) | issue | open | 01/12 09:50 | Ped skinning on RTX 5070 Ti reads zeros from a populated bindless vertex buffer when the host slot is null |
| [#747](https://github.com/Marvisak/VIctory/issues/747) | issue | open | 01/12 09:50 | NVIDIA capped view heap: 2^16 dynamic slots starve world tables; 2^18 removes the indirect/mesh drops |
| [#3320](https://github.com/Marvisak/VIctory/pull/3320) | PR | open | 01/12 09:33 | GPU: back indirect arguments in VRAM, use RwLock for SHADER_HEAPS, and batch copy_back_marks |
| [#3496](https://github.com/Marvisak/VIctory/pull/3496) | PR | open | 01/12 09:31 | shader: lower compute constant lane masks via flat group index without WaveSize(64) |
| [#3556](https://github.com/Marvisak/VIctory/pull/3556) | PR | open | 01/12 07:26 | Shaders: wave32 lane masks on 64-lane host waves take their half's dword |
| [#961](https://github.com/Marvisak/VIctory/pull/961) | PR | open | 01/12 06:29 | Shaders, GPU: draw mesh pipelines without mesh shaders through a compute fallback (#3) |
| [#3930](https://github.com/Marvisak/VIctory/pull/3930) | PR | open | 01/12 05:56 | GPU: copies of title buffers get bounds, and the system segment's |
| [#2178](https://github.com/Marvisak/VIctory/pull/2178) | PR | open | 01/12 05:27 | GPU+shader: back structured buffer views with raw descriptors for NVIDIA rawBufferLoad |
| [#3929](https://github.com/Marvisak/VIctory/issues/3929) | issue | open | 01/12 04:53 | RTX 3070 on Windows 10: GPU hang (0x887A0006) during world loading |
| [#3928](https://github.com/Marvisak/VIctory/pull/3928) | PR | open | 01/12 04:30 | GPU: loose copies of title memory get LRU bounds and refusal |
| [#3926](https://github.com/Marvisak/VIctory/pull/3926) | PR | open | 01/12 03:27 | Shaders: a lane mask's high dword is the pair's own |
| [#3894](https://github.com/Marvisak/VIctory/issues/3894) | issue | open | 01/12 02:23 | [RX 580 8GB] Performance & Lighting Breakthrough: 1.8 FPS -> 4-7 FPS (VICTORY_DROP_WHOLE + RAGE 9 settings.xml + 4-GFX10... |
| [#3920](https://github.com/Marvisak/VIctory/pull/3920) | PR | open | 01/12 01:23 | Copy counters: the bank size follows the counter enum |
| [#3853](https://github.com/Marvisak/VIctory/pull/3853) | PR | open | 30/11 23:21 | Pipeline: deduplicate concurrent cache conversions with per-path gates |
| [#3916](https://github.com/Marvisak/VIctory/pull/3916) | PR | open | 30/11 22:55 | GPU: buffer-copy refreshes choose how to copy their changed runs from measured costs (adaptive by default) |

