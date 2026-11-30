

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
