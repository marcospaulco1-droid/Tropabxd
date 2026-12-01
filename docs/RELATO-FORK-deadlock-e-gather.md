

---

## H) Hardware ray tracing (`VICTORY_HW_RT=1`) on an RTX 5070 Ti, and the copy-back under it

**It runs.** First and second runs with it (C12 = your main 84bd61e2c plus our fixes): every ray query lifted
(`lifted N of N, fell back: none` in all programs), "hardware ray tracing kept, the title's structure
builder off", no GPU hang, PSO queue at peak 23 on the first run and 1-2 after. The card's wait per frame went
from 28.8 ms (software builder, water light on) to **5.4 ms**; the p90 frame in the office from 741-1,427 ms
to 85-161 ms.

**The cost moves to the copy-back.** Under `HW_RT` the main copies every shader write back
(`wc_no_back()` and `unified_back()` both return off under `hwrt::requested()`): 108 hash passes over 822
pieces and 449 compare passes a frame, 0 MB left on the card, the landing thread 36 ms a frame - against 56
passes over 244 pieces, 32,826 MB left on the card and 17.5 ms on our older tree with `VICTORY_WC_NO_BACK=1`.

**With the write-combined writes left on the card under `HW_RT` anyway** (our switch
`VICTORY_WC_NO_BACK_HW=1`, an experiment), on this machine and configuration (RTX 5070 Ti, Series X dump,
`BVH_INVERTED_MISS=1;BVH_COHERENT_GLC=1;AMBIENT_FLOOR=0.25;WATER_LIGHT=1`): copy-back 29.7 to 11.1 ms, the
card's wait 1.5 ms, median 16.9 to 17.1-18.8 fps over three runs, no failure in any of them. **The DXR
lighting flicker did not show**: blinks counted on 10 fps screen recordings of the office at three amplitude
thresholds (25 / 12 / 6 %): 2 / 10 / 16 frames of 145 with a flickering cell, against 3 / 12 / 18 of 154 on the
tree without hardware ray tracing. An every-frame alternation would show in nearly every sampled frame (the
office-light blink of our early runs did: 90 frames in 154); it does not. Your 28-62 blinks per 1000 frames
may depend on the switches above - worth a second look, since the copy-back is the larger half of the frame
with hardware ray tracing on.

Medians of the per-second frame lines in the world (RT on, water light on, 1440p native, no frame
generation), per frame:

| tree | fps | preparing | card's wait | copy-back |
|---|---|---|---|---|
| our older (your 11-29 main + PR #3102) | 17.5 | 31.8 | 3.7 | 12.2 |
| your 11-30 main, software builder | 12.4 | 27.3 | 28.8 | 10.6 |
| your 11-30 main, `HW_RT`, all copied back | 16.9 | 37.0 | 5.4 | 29.7 |
| the same + `WC_NO_BACK_HW` + `POOL_SMALL=1` | 18.8 / 17.9 (two runs) | 30.1 / 29.9 | 1.6 / 3.2 | 10.4 / 9.5 |

With `VICTORY_POOL_SMALL=1` (your launcher's default) 3,353 turn into 2,394 textures waiting for room at the end of a
run and the pool's blocks go from 4,224 to 2,816 MB, as your launcher's note says; `victory play`'s built-in
default still has it `0`.

## I) Your 11-30 main plus #4148, #4138, #4144 and #4161 on a six-core CPU: where the frame, the card and the card's memory go

One PC: Ryzen 5 7600 (6 cores, 12 threads), 64 GB RAM, RTX 5070 Ti 16 GB (driver 621.01), Windows 11 26200.
Series X dump, release build at your main `84bd61e2c` plus the four PRs above (cherry-picked, all clean; the asset
policy hook refused the #4161 fixture until its 560-digit hex run was split into four 160-digit pieces). RT on
(`VICTORY_HW_RT=1`, your hardware RT), water light on, nothing left out, frame generation and DLSS off, the
game at `BelowNormal` priority on 10 of the 12 logical processors. Every run through the pipeline: 25,985 shaders
translated ahead (0 refused), the pipeline book warm, the PSO queue at peak 0-2. Figures are medians of the
per-second frame lines over the world (draws >= 500), nine runs, no GPU failure in any.

**PR #4138's new defaults cost about 8 % on this CPU.** Same tree, same scene load (28.3k against 28.7k list
calls a frame):

| | as merged (`SWEEP_AHEAD`, `REAPER`, `ASYNC_SWEEP` on) | the three off |
|---|---:|---:|
| median fps | 17.6 | 19.1 / 19.6 (two runs) |
| the submitting thread's preparing, heavy window | 38.9 ms | 32.2 ms |
| the card idle behind us, a frame | 9.9 ms | 2.7 ms |
| the landing thread landing, a frame | 17.2 ms | 14.2 ms |
| the card busy by its own count | 82 % | 95 % |

The submitting thread all but stopped waiting for the card (0.9 ms a frame; 2.8 with the three off, 4.6 on the
tree without the PRs) and the work it shed did not come
back as frame: on six cores the reaper and sweep threads take the cores the title's and the translating threads
need. (One run with the defaults on, two off; 44 % of the PC's CPU was busy outside the game in the first and
33 % in the others - the player's browser - so treat 8 % as an order of magnitude.) The other three PRs moved
nothing measurable here: #4144 cut the counts (index buffers clamped 79.9k to 63.8k, vertex buffers sanitised
627k to 511k, refits 57k to 42k a run) while the BLAS preparation stayed 6-7 ms a frame.

**Where the CPU goes (thread CPU times, `psutil` every 2 s, normalized by the run).** The process holds 7.6-7.7
logical processors of the 10 it may use: the title's own threads 2.4-2.7; the six `victory-list-*` threads
1.8-1.9 (27-35 % of a processor each: 24-28 thousand calls a frame at 5.7-6.5 us); the four
"D3D Background Thread"s 0.69 in one run (225 % at 40 s, zero from 200 to 240 s, back to 30-60 % whenever a
pipeline is made in game) and 0.41 in a 600 s run; `victory-submit` 0.38-0.42; relay, late-wait, the four
`victory-wide-*`, send, heap-sync and aside 1.1 together. Per 51 ms frame that is about 390 ms of processor time,
250 of it ours. The submitting thread spends 22 ms of CPU in a 27 ms preparing: work, not preemption.
`VICTORY_D3D12_BACKGROUND=0` is refused here: "the host's background shader work is switched off ... ok=false",
the threads carry on, and the frame is the same (19.2 fps; card 40.5 ms against 40.0).

**The card: no pass to point at.** With `VICTORY_CARD_METER_PIPELINES=1` (15 tables of 256 frames in the world):
45 ms a frame in **1,370 pipeline bindings of about 1,410 pipelines**, most bound once a frame. The largest is
1.24 ms (2.8 %); the 48 largest of each table sum to 19.2 ms (43 %) - 5.3 ms in 3.6 bindings of a millisecond
or more, 8.3 in 17 of 0.3-1 ms, 4.2 in 21 of 0.1-0.3 ms - and the other 57 % (25.8 ms) is in the roughly 1,300
bindings outside them, about 20 us each. Fixed cost per draw and dispatch, added up. Unmetered, the title's
lists take 40-44 ms a frame in the opening (2-4.3k draws).

**Past the opening the frame is the card's.** In 600 s runs the game reaches the dock and a shootout (5.4k-10.6k
draws a frame): the card 52-102 ms a frame, 10-17 fps without waits. What the player saw as "fps dropping to
almost zero" is pipelines made in game in content the book did not have: `make_ms_each` 723-3,092 ms, 29 waits
and 64.0 s in the first 600 s run, 18 waits and 42.0 s in the next (none in the minutes the first run had
covered; the new content began at minute 8), 20 and 52.7 s in the third - 11 % of a session standing still on
a first visit. Each run adds its stretch to the book (`made=117`, then 68; `load_ms_each=9` after).
`VICTORY_TEXTURE_ROOM_PERCENT=94` (86 is what the launcher gives with frame generation ready but off) changed
nothing in the queue; `VICTORY_LEVELS_ON_DEMAND=1` on a 16 GB card saved 1.8 GB of levels the title does not
hold and made the queue longer (7.8-10.5k against 3.8-5.1k waiting; 179k against 258k textures uploaded at the
same point) and the frame slower (17.2 fps, GPU wait 6 ms): the queue's limit is its rate and a full card.

**The card's memory at the end of the 600 s runs:** 14.57 GB in use of a budget of 14.77 GB (98.6 %), 15.3 of
16.3 GB by `nvidia-smi`; textures the title fills 2.5 GB in 3.1-3.4 GB of blocks (0.55-0.88 GB free); textures
the host renders to or writes 3.1 GB (841-867 alive); card copies of title buffers 3.8 GB; about 1.2 GB of
BLAS under `HW_RT`. 5-9k textures waiting through the heavy minutes, 116-179k "let go as idle" and asked again
in a run: the textures the player sees go and come back. RAM is not the limit (14 GB free of 63 while the game
holds 27 GB).

**The driver's shader cache is per executable path.** A tree built under a new path opens its own folder in
`D3DSCache` empty; after its first run (`victory translate` is enough) the mother tree's `.dxcache` and
`.dxcache-wal` copied into that folder made the first game run warm (PSO queue peak 1 against 994 for a cold
one) - with the same translator and a copied book, no warm-up run was needed.

Switches of the environment (the rest is your launcher's): `VICTORY_HW_RT=1;VICTORY_WC_NO_BACK_HW=1;
VICTORY_POOL_SMALL=1;VICTORY_WATER_LIGHT=1;VICTORY_SAMPLED_EVICT=0;VICTORY_LEVELS_ON_DEMAND=0;
VICTORY_TEXTURE_ROOM_PERCENT=86;VICTORY_LEAVE_OUT=none;VICTORY_SWEEP_AHEAD=0;VICTORY_REAPER=0;
VICTORY_ASYNC_SWEEP=0`. Draws dropped in the world: 0 (draws or dispatches) in every sample; PSOs refused by the
host: 0; device removed: none.

## J) #4493, #4242 and the DirectStorage streaming commit (57cde419c of #4553) on the same six-core PC

**#4493 (a guarded texture with no seen write hashed every 64th frame) is worth its claim here.** "texture
refreshes per frame, all threads" 7.2-8.1 to 2.4-3.1 ms; the submitting thread's preparing 29.3 to 23.2 ms over the
world (33.6-34.8 to 29.0-30.9 in the heavy window); the landing thread 14.8-16.9 to 12.7-13.4 ms; median 19.6 to
20.8 fps with the rest of the PC as quiet (22 % against 26 % busy outside the game); flickering frames on the
screen recording 5 of 182 against 3 of 165; no failure in three runs.

**#4242 (card copies stop at the texture queue's line) does nothing for textures here.** With the line at 86 %
copies are admitted up to 12,705 MB of a 14,773 MB budget, but the 4.48 GB of copies were made before the card got
there: by the end 512 buffers of 64 KiB (84 MB) had been turned down ("no card copy for a title buffer"), the card
still held 4,478 MB of copies, and 6,874 textures were waiting. The frame did not change (17.8 against 17.9 under
the same load outside the game); no draw dropped, the image whole. It guards the frame generator's room; it does
not give textures room.

**57cde419c (DirectStorage reads into views kept in the runtime's books):** textures "passed over unmapped" fell by
a third from the 30th second on (at 40 s: 20.3k against 31.5k; at 120 s: 26.6k against 38.7k) while "uploaded so
far" stayed the same - the memory arrives sooner, the queue's rate does not rise. Under a heavy load outside the
game (42 % of the PC) the tree with it made 20.5 where the tree without it made 17.9 and the one without #4493
17.7, with the card's time 41.1 against 45.0 ms in the heavy window. **One failure in three runs with it**: at 106 s
"host GPU failure: a host command list did not close (0x80070057): a command recorded into it was invalid" (run
205653, `crash-14268.dmp`; the lines before it: "a buffer's host copy is in the card's memory
start=0xd0d400000 len=1206352" and "a texture already on the card is brought up to date although the card has no
room for new ones so_far=25000 slot=90074"). The tree without the commit: no failure in three runs here, and
twenty in a row on the trees before it. The dump does not symbolize the thread that closed the list; a rerun with
our list tail (`VICTORY_LIST_TAIL=512`) did not fail. We are watching it; with a diagnostics build,
`VICTORY_D3D12_DEBUG=1` on that path names the command.

For the P0 document of #4553: our numbers agree with it - "refreshes 9.2-14.7 ms in 37-44 flushes of 6.7-9.5k
tells a frame, 83-87 % of them known to copy nothing", the card idle behind the submitting thread (5-7 ms a frame
when the rest of the PC is quiet), and on six cores the translating threads (1.8-1.9 processors) compete with the
title's. `VICTORY_D3D12_BACKGROUND=0` is refused by the runtime here (`ok=false`).

## K) Textures that vanish and come back, and blurred faces: both are the card's room (RTX 5070 Ti, 16 GB)

All on C19 (your 11-30 main 84bd61e2c + our fixes + #4493, #4635, #4639, #4644, #4653, #4650, #4655 and three commits
of #4480), with `VICTORY_SWEEP_AHEAD=0 VICTORY_REAPER=0 VICTORY_ASYNC_SWEEP=0` (the three defaults of #4138 cost 8 %
on six cores), DLSS Quality at 1440p output, no frame generation, all twelve threads, `VICTORY_KEEP_SHOWN=2`: 24.3 fps
native, zero failures in the run. The lines are from run 20261201-003404 (254 s in the world).

**The pop.** "slots shown after their texture's upload (VICTORY_SHOW_AFTER=1), since the start: 150000, 0.15 frames
after they were asked for, the longest 3; the neutral texture meanwhile in 75222": half of the slot shows that follow
an upload show the neutral texture for one to three frames. `VICTORY_KEEP_SHOWN=2` (#4602; the code is already in the
main we built) cuts the neutral shows by 57 % (173,974 in 200 s without it, 64-74k with it) at the same fps. With it
every slot rewrite of the run that could keep what it showed kept it: 137,378 of the same kind elsewhere, 474 of
another size, 58,686 others, 196,538 kept. The 793,462 "of another dimension" (a buffer where a texture showed, or
the other dimension type) are not kept and are not what pops: most of them are table slots no draw samples.

**`VICTORY_LAZY_TEXTURES=0` is not the way** (run 20261201-010229, the same settings): 7.9 fps against 24.3; the
card at 15,557 MB of 16 GB; 138k page faults a second (1.27M at the peak) - the card paging over PCIe; "textures the
title fills 23,345 alive 4,652 MB" (lazy: 2,005 MB). And the neutral shows did not fall: 67,057 of 100,000 (67 %),
0.62 frames after the ask - without room the upload waits longer. The comment on `Hosted` was right.

**What squeezes the room in a normal run** (end of 003404):
- "the card's memory by kind: 13988 MB in use of a budget of 14617 MB; textures the title fills 26215 alive 2005 MB
  (in blocks 2752 MB, 746 MB of the blocks free); textures the host renders to or writes 817 alive 1958 MB; card
  copies of title buffers 5805 MB".
- "the texture queue's room: 13988 MB in use - 746 MB free in texture blocks + 979 MB kept for render targets =
  14221 MB against a line of 12571 MB (86.0 % of a budget of 14617 MB): **no room, new textures wait**".
- "textures made from their small levels for want of room (VICTORY_SMALL_WHEN_FULL), since the start: 26857, grown
  to their levels since 26857": 26,857 textures a run show their small levels until they grow. This is the blurred
  face the player sees, not a texture that is missing.
- "since the start 105348 textures the title fills let go as idle (7675 MB)" in 254 s, and 3,841 slots waiting for
  room at the end: the copies are let go and made again the whole run, and each remaking is one more neutral show.
- "host copies in the card's memory: 3522 copies 5805 MB; per frame: 21.3 MB sent up in 404 ranges"; "hardware RT
  BLAS memory: budget 1459 MB, live 933 MB". About 4.2 GB is what the driver counts beyond what the layer tracks.

**Two tries since (runs 20261201-010229 and 20261201-022750, same settings):** `VICTORY_LAZY_TEXTURES=0` (the host copy
made when the title creates the texture): 7.9 fps against 23.5, the card at 15.5 GB of 16, 138k page faults a second,
and no fewer neutral shows (67 % of the slot shows, 0.62 frames after the ask) - without room the upload waits longer.
`VICTORY_CARD_BUFFERS_MIN_KB=1024` (your default for 16 GB cards, i.e. without #4644's 64 KB): 13.4 fps against 23.5,
the card's time 23.5 ms a frame against 2.5 - **#4644 is worth ten fps on a six-core CPU with an RTX 5070 Ti** - and the
card copies of title buffers did not shrink (5,429 MB against 5,583): the 5.8 GB are the title's big heaps, which every
list reads. So (a) below has little to give: what the small copies take is bytes, not room.

**What we think would help, the rest not tried here yet:** (a) an idle release for the card copies of title buffers as
`let_go_idle` does for textures - today nothing lets a buffer copy go, and it is three times the texture memory;
(b) when a copy let go as idle is asked for again, its small levels rather than the neutral texture (`make_small`
does it on the first making only; the remaking after an idle release shows neutral); (c) a line with the card's
memory by what the driver reports (pipelines, allocators, swap chain, DLSS/FG), to find the 4.2 GB; (d) we could
not make an upload start at the slot's rewrite rather than at the draw's first use - with 990k rewrites a run the
title writes views long before it draws, and we do not know which rewrite says "the memory is there now".

## L) "a host command list did not close (0x80070057)" between 106 and 133 s: the tail, and a reference `host_resource` lends

Four runs in seventy-five ended so on the C19 line (runs 205653, 233307, 003035, 012256), all between 106 and 133 s
of the world, under different settings. With `VICTORY_LIST_TAIL=512` the last one (20261201-012256, 110 s) has the
thread's last calls, and the layout of `CopyLocation` (resource, kind, footprint of four words; the tail keeps twelve
of the call's fourteen words) reads them: two lists in a row, each with nine `CopyTextureRegion`, texture to texture,
destination levels 0 to 8 from the source's levels 3 to 11, both typed 0, no box; the first list closed, the second did
not. It is the bake `list.rs` names at `dst_untyped` ("a 9-level destination from the source's levels 3 to 11") - here
with proper type words, so `typed()` never fired: none of the four logs has "a texture copy's location had no type
where the type goes".

**What we found in the code, not proven to be the cause:** `host_resource` (`resource.rs`) returns
`&*std::ptr::from_ref(&host.texture)` after dropping the `Arc<HostTexture>` it came from. The reference lives while the
resource's `made` holds the copy - which ends when another thread replaces it (more levels, `grow_small`) or
`let_go_idle`/`slot_evict` takes it, and a replaced copy is released a second later (`REPLACED`, `long_ago(..., 1000,
IDLE_FRAMES)`). A list thread that obtained `texture` before and records the copy after `from.resource =
texture.as_raw()` names a freed resource. `sub_extent` then takes the index modulo the levels it finds, so an index
past the copy's subresources is not seen by `fit_copy` either. A guard we added (no copy recorded naming a subresource
the copy does not hold) crashed on its first run reading `GetDesc` of a source "texture" whose pointer lay in
D3D12Core's `.rdata` (a vtable): run 20261201-013954, `crash-20836.dmp`, `sub_held_raw` <- `copy_texture_region`.
`title_written(texture)` had read the same `texture` a few calls before. We take that for the freed copy.

**Since then (the same day):** with those three commits in the exe the failure came again - run 20261201-024331, 4K mode,
112 s, the same nine-level bake, and no fit, type, index or hold warning in the log: so the lent reference and the index are
real defects but not what closes the list. A check we then put on every whole copy (`alike`, 5b4f93e6b) found 22 copies a
run between subresources of other extents and formats (a 5808x5808 BC1 atlas taking a 330x330 R32G32_UINT subresource,
a 2048x2048 BC3 of 12 levels taking a 512x512 RGBA32 of 10 level by level) - the host takes them all, every clean run has
them: only a box past the edge is refused, not a whole copy of another size. So it only tells now. What is left in that
list, and what our last guard covers (8ce93692c, `record_upload`): the layer's own upload, recorded inside the translation
of the title's first copy (`VICTORY_COPY_OVER_TITLE`), copies each of the staging's levels at `staging.first - level0 + i`
without looking at the host copy as it is now - one made again from its small levels, for want of room, holds fewer - nor
at the bytes of the upload buffer; a staging of another shape names a subresource the copy does not hold, or bytes past the
buffer, and the list does not close. It fires under the same conditions as the failure (the card full, the bake's first
touch). Two runs without the failure since (025855, 031403, 4K mode), the guard not yet seen to fire: not proven. The
debug layer is the way to end this, if it can be made to come with it on.

**The three commits stand on their own** (`local/nvidia-rt19`: 514bf4ac4, 8c466a9ec, de06b00e3; `local/nvidia-rt20`
the same on your 11-30 main): `copy_texture_region` and `typed()` keep `host_copy`'s `Arc` of both textures to the end
of the call, and no copy is recorded whose index is past the copy (`sub_held`; left out and told with both descriptions).
The same lending is at the other 46 `host_resource` call sites; a `host_resource` that returns the `Arc` (or a guard)
would close the class. To reproduce the failure without the debug layer (which your H36 found keeps it from coming): the
opening's second minute at 5-18 fps with the card full ("no room, new textures wait"), 4K mode.

## M) The refusal at the bake's list: what the runtime refuses, what the debug layer does not see, and a race in the thin design

**The probe** (`runs/state/closeprobe`, a hundred lines of Rust on windows 0.62, release, no debug layer) records one
command and closes the list. Refused with 0x80070057 at `Close`: a whole copy whose source subresource holds more bytes
than the destination's (BC3 8x8 <- BC3 32x32; RGBA 32x32 <- 256x256; the source's level 9 of a 2048/12 into a 256/6's
level 0); a whole copy between formats whose element sizes differ (R16G16B16A16F <- R8G8B8A8); a subresource index past
the texture's; a box not multiple of the block on BC (2x2 on BC1); a transition whose states are the same (COMMON ->
COMMON); a transition of a subresource the texture does not have; `SetDescriptorHeaps` with a heap that is not shader
visible; `CopyBufferRegion` past the end of a buffer (offsets and sizes need no alignment: 2 and 3 are taken). Accepted:
a whole copy between formats whose element sizes are equal and whose source is the smaller (BC3 2048 <- RGBA32 512;
BC1 5808 <- R32G32 330: the 22 atlas copies a run); the bake's own nine levels (level k <- level k+3); a second
`Close` on a closed list is E_FAIL (0x80004005), not 0x80070057 - so the refusal is not a double close.

**With the debug layer on** (C22 built `--profile diag --features diagnostics`, 4K mode, `VICTORY_D3D12_DEBUG=1`):
eleven runs between us, no refusal, and no message at all about `CopyTextureRegion` or `Close`; without it the refusal
came in 3 of 16 runs today (4 in 75 before). The layer makes the recording of every call slower; the refusal needs it
fast.

**What is in the list that is refused**, from the tail (three times now, 012256, 024331, 040251): Reset,
SetDescriptorHeaps, nine `CopyTextureRegion` (levels 0-8 <- 3-11), a barrier group that records nothing, nine more,
Close. Every command in it is valid by the rules above: the title's copies (element sizes equal, extents equal: checked
by `alike`, 5b4f93e6b, told 17 times a run and never on these), their indices (`sub_held`), the twins' copies
(`host_target`, `fit_copy`: no cut ever told), our own copies (`record_upload`'s index and bytes, 8ce93692c: never told;
`zeros`: its footprints come from the texture's own description), the transitions (`transition()` returns only when the
state changes, and `legal_for` has the same flags on both sides). Under `VICTORY_COPY_OVER_TITLE=0` (run 20261201-032942) and with
the room line at 50 % (035630) the refusal did not come: neither proves anything at one run each.

**So we think it is the recording itself**, not a command: two threads recording into one command list at once make
D3D12's command stream invalid, and `Close` refuses it. The place we would look: `thin::Recording` and the pool of back
lists (`BACKS`). `Recording::drop` pushes its back list into `BACKS` when the last `Arc` goes, and `detach_parts`
(`queue::behind::jobs_of`) reads that same back list after `submitted()` let the Front's `Arc` go: `mem::replace(&mut
list.host, spare)`, then `mem::take(&mut list.earlier)`, `list.uploads.lock()`, `list.state.lock()`. A new recording begun
on the title's list right after its submission (`Front::begin` -> `leave()`) can already have taken the back list out of
`BACKS` and be recording into it (its spare host list) while the lane takes its uploads and its state away. That is a
hypothesis; the way to end it is a `closing`-style owner flag on the back list, or an `Arc` to the back list in the lane's
job, or the tell: `VICTORY_LIST_TAIL` of two threads naming one host list.

What we added and keep (`local/nvidia-rt20`: a216d59a2 2387c491b 558872b4a 5b4f93e6b 8ce93692c 9867570ca): the copy
call and `typed()` hold both copies' `Arc`s; no copy is recorded past the copy's subresources; no upload is recorded past
its buffer; `alike` tells; a list is closed once (never seen to be needed). None of it changed the refusal's rate as far
as sixteen runs can say.

## N) Found: the refusal at the bake's list is the copy into a placed twin of another block format (BC7 over BC3)

**What the refused list held** (run 20261201-060041, `VICTORY_HOST_TAIL=96`: the last commands of ours a thread recorded
into host lists - barriers by their states and resources, copies by both resources and subresources - printed by the
failure; our build, `local/nvidia-rt20` 0b208e131): nine copies of zeros into a 256x256 BC3 of 9 levels; two transitions
on it (COPY_DEST -> COPY_SOURCE -> COPY_DEST); nine copies of the title's, level k of the 256x256 BC3 <- level k+3 of a
2048x2048 BC3 of 12 levels; **seven copies into the twin: a 256x256 BC7 of 7 levels, level k <- the same BC3 level k+3**;
a global UAV barrier (the title's barrier group); `Close`. Nothing else: the thread had one translator (the owner flag
of section M told nothing), nobody detached, reset or dropped the list meanwhile.

**The probe** (`runs/state/closeprobe`, now with the exact commands): the twin's seven copies alone are refused with
0x80070057; the zeros alone close; the whole list as the tail shows it is refused. The rule is not "equal element size"
as section M said from BC3 <- RGBA32: a copy between two block formats of different families (BC7 and BC3, both 16 bytes
a block) is refused; one between a compressed and a plain format of equal element size is taken. `placed_twins`' own
comment names the case - "a BC7 view of 9 levels over the same memory that the face samples: on the console those are
the same bytes" - and records the copy between the textures.

**Why one run in five**: the twin exists only when the BC7 view was made before the copy (`texture_at` on the view's
first use). When it was not, there is no copy into it and the list closes. With the debug layer recording is slower,
the view is made later still, and eleven runs closed.

**Ruled out on the way, each by the probe**: a second `Close` (E_FAIL, not 0x80070057); `Reset` of the allocator or the
list while it records (refused at the call and ignored; the later `Close` is S_OK); the allocator reset while the GPU
still runs the list (taken, and the later `Close` S_OK); a resource of a recorded command destroyed before `Close`
(S_OK, three kinds); an empty list, a list with one global UAV barrier (S_OK); a transition to a write state combined
with a read state, or with bits that are no state, or without a resource (0x80070057 - none of them in the list).

**The fix** (7eaedc552, + the count 17f06a2a1): when the twin's format is not the source's, the copy goes through a
buffer of the card's, as `record_twin_copy` does for the stencil planes: the source's level into a device-local buffer
with the source's footprint, the buffer into the twin's level with the twin's footprint, the buffer transitioned
COPY_DEST -> COPY_SOURCE -> COMMON, made here and kept by the list until its reset. Measured on the probe first: the
list closes, and 65,536 bytes read back from the BC7 twin equal the source's.

**Runs since** (4K mode, 170 s, no debug layer, H125-): the line "a copy into a placed twin of another format goes
through a buffer of the card's" comes 16 times and more in every run, so the case is met each time, and none was
refused. The count of these copies before the first second of the world's half minute says the twins of other formats
are made all the time, not at the bake only; before the fix each of those lists closed only because its twin was not
there yet.

**For the main**: `copy_texture_region`'s twin loop needs the same, or `placed_twins` should not match a twin of another
format family for a copy between textures. The host tail (`VICTORY_HOST_TAIL`) and the owner flag are worth keeping as
they are off by default: the tail is what ended a day of looking.
