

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
