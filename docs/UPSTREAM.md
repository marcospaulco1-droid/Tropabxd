# UPSTREAM: o que existe nos repositorios e falta na nossa arvore

Gerado por `upstream.ps1` em 30/11/2026 19:46:49. Nao editar a mao.
Fetch incompleto. A contagem abaixo usa as referencias disponiveis no repositorio local.
Branches remotos: 2494 | alterados desde 30/11 14:00: 2 | novos: 2037.
Backlog: 5147 commits fora de `local/nvidia-rt11@5633a9e806a0` (um por assunto), 1566 em categorias nossas, 2565 NOVOS.

- **aplica**: cherry-pick a seco sobre a nossa arvore. LIMPO = entra sozinho; CONFLITO = depende de outros commits do mesmo fork.
- **T**: o mesmo assunto ja esta em `r4tedx/integration/testers` (arvore candidata `-Tree testers` do pipeline).
- Adotar algo daqui = uma hipotese em `docs\HIPOTESES.md` + uma run do `pipeline.ps1`. Nunca merge direto.

## Nossos draws descartados por motivo (run 20261130-194047) x commits que citam o motivo

(sem run analisada)

## FPS (copias de memoria na CPU) (711; LIMPO: 95; NOVOS: 409)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `5c0495331c19` | 12-01 05:10 | LIMPO |  | nvidia-fork/pr/4489 | gpu: add opt-in single-source GetWriteWatch collector thread (VICTORY_SUBMIT_PIPE=1) |
| **NOVO** `9599936aa411` | 12-01 02:16 | LIMPO |  | nvidia-fork/pr/2647 | perf(gpu): speed up submission write-watch, card_steps planning, range batch invalidation, and async landing |
| **NOVO** `85a28b7e77ee` | 12-01 01:26 | LIMPO |  | nvidia-fork/pr/4526 | gpu: add lazy GPU_OWNED coherency with PAGE_NOACCESS trap and dedicated COPY readback (VICTORY_GPU_OWNED) |
| **NOVO** `b26e4e7cf564` | 12-01 00:23 | LIMPO |  | nvidia-fork/pr/4123 | host: remember a shadow a flush found to copy nothing for the rest of the batch |
| **NOVO** `792dcf93f527` | 11-30 23:31 | LIMPO |  | nvidia-fork/pr/4395 | gpu: ask GetWriteWatch per reservation in ask_once, ask_ahead, and ask_rest |
| **NOVO** `87aae32ce629` | 11-30 22:59 | LIMPO |  | nvidia-fork/pr/4527 | gpu(shadow): add VICTORY_WC_BAR=3 (smart) for small read-only WC buffers |
| **NOVO** `359ef8bd1ad7` | 11-30 22:41 | LIMPO |  | nvidia-fork/pr/4514 | Add an ignored measurement of snapshot commit per declared range |
| **NOVO** `308e8984c10a` | 11-30 22:10 | LIMPO |  | nvidia-fork/pr/4532 | perf(gpu): cache watch::ahead snapshot by generation across flushes and flush_one |
| **NOVO** `c9e662d5c1e7` | 11-30 22:06 | LIMPO |  | nvidia-fork/pr/4488 | perf(gpu): support nested wide_each_scoped fan-out for Shadow::take_all |
| **NOVO** `8f0795e395b0` | 11-30 21:31 | LIMPO |  | nvidia-fork/pr/4454 | Avoid full texture pool scans on first-upload admission |
| **NOVO** `e8010cb1a204` | 11-30 21:22 | LIMPO |  | nvidia-fork/pr/4444 | perf(gpu): snapshot small descriptor copy ranges on the stack |
| **NOVO** `b06272480da6` | 11-30 21:10 | LIMPO |  | nvidia-fork/pr/4422 | perf(gpu): reuse packed sift bitset and batch scratch in refresh flushes |
| **NOVO** `a167efe9732c` | 11-30 21:10 | LIMPO |  | nvidia-fork/pr/4340 | Copies whose shader writes stay on the card: a range taken again with no title write since sends only what changed; VICTORY_CLOBBER_WATCH=1 logs what puts older bytes over card writes (#1387) |
| **NOVO** `e38b98de00ae` | 11-30 20:51 | LIMPO |  | nvidia-fork/pr/3626 | gpu: batch landing jobs per copy and coalesce guard opens per run |
| **NOVO** `32deb929d22e` | 11-30 20:34 | LIMPO |  | nvidia-fork/pr/4227 | Textures: VICTORY_SMALL_ROOM_PERCENT, the share of the budget under which small copies are still made |
| **NOVO** `c4bff1d7b56d` | 11-30 19:43 | LIMPO |  | nvidia-fork/pr/4394 | Index declared-buffer membership for large copy plans |
| **NOVO** `6a9dcecb3657` | 11-30 19:40 | LIMPO |  | nvidia-fork/pr/4206 | Texture pass: a new upload's staging buffer filled beside the recording (VICTORY_FILL_AHEAD=1, off by default) |
| **NOVO** `e03424b3d16b` | 11-30 19:40 | LIMPO |  | nvidia-fork/pr/4294 | Refreshes: a range with no journal writes whose pages are all taken skips the stale-page walk |
| **NOVO** `08638be8929f` | 11-30 19:31 | LIMPO |  | nvidia-fork/pr/4244 | Remove unused Shadow::ranged method |
| **NOVO** `e0d298433a94` | 11-30 19:02 | LIMPO |  | nvidia-fork/pr/4202 | Profile in release: unwind_copy built in release builds too (#3785 gated it to diagnostics builds) |
| **NOVO** `9b391e6eb9c2` | 11-30 19:01 | LIMPO |  | nvidia-fork/pr/4199 | First uploads over the line: the widest free range is what fits in either texture pool |
| **NOVO** `ba9054ef872a` | 11-30 19:01 | LIMPO |  | nvidia-fork/pr/4173 | Write marks: a test of who leaves a copy to its marks |
| **NOVO** `bb096e37163b` | 11-30 18:59 | LIMPO |  | nvidia-fork/pr/4271 | Measure refresh sifting without a kept write watch |
| **NOVO** `d4880bfeceed` | 11-30 18:44 | LIMPO |  | nvidia-fork/pr/4146 | perf(cores,shadow): offload background workers to hybrid E-cores and prevent P-core oversubscription |
| **NOVO** `9d50534be670` | 11-30 18:38 | LIMPO |  | nvidia-fork/pr/4500 | Descriptors: a view heap's strides table stays in upload memory unless VICTORY_STRIDES_WB=1 |
| **NOVO** `c767c33bf77e` | 11-30 18:24 | LIMPO |  | nvidia-fork/pr/4210 | The in-place tests can run on the card, and what an RTX 5080 answers them (docs/copy-bridges.md, section 11) |
| **NOVO** `fe9cc1cfdd2e` | 11-30 18:20 | LIMPO |  | nvidia-fork/pr/4297 | FG snapshots: a host list gives its kept input snapshots back on reset |
| **NOVO** `017d17c06e2c` | 11-30 18:01 | LIMPO |  | nvidia-fork/pr/4242 | Card copies stop at the texture queue's line; twins and second sides counted where they lie (#3597) |
| **NOVO** `44b58d5c03ad` | 11-30 17:32 | LIMPO |  | nvidia-fork/pr/4221 | Add bounded diagnostics-only refresh work census |
| **NOVO** `67f61338409c` | 11-30 17:16 | LIMPO |  | nvidia-fork/pr/4004 | report texture upload holdbacks in frame log summaries |
| **NOVO** `7ff0d15f12be` | 11-30 17:10 | LIMPO |  | nvidia-fork/pr/4480 | Local: DirectStorage cache (dcache) and refresh by copy (VICTORY_REFRESH_TOP) on 30.01 |
| **NOVO** `a2db88afc451` | 11-30 15:00 | LIMPO |  | nvidia-fork/pr/3904 | Report ordinary texture upload room correctly |
| **NOVO** `5d4c1bce41dd` | 11-30 15:00 | LIMPO |  | nvidia-fork/pr/3785 | Loader: compile unwind_copy only with the diagnostics feature |
| **NOVO** `2cd808f402eb` | 11-30 14:40 | LIMPO |  | nvidia-fork/pr/4247 | [pr-performance] Guard refresh spans once per flush, not once per span |
| **NOVO** `e5cefb5f3ddb` | 11-30 14:29 | LIMPO |  | nvidia-fork/pr/4027 | Copies beside the guards open a full block without the guards' lock, as a fault does (VICTORY_COPY_OPEN_UNLOCKED, on) |
| **NOVO** `ea8ded45cb35` | 11-30 14:17 | LIMPO |  | nvidia-fork/pr/4441 | Textures: refuse only layouts without addresses, so render-target XOR textures can upload |
| **NOVO** `4e9993673a10` | 11-30 14:09 | LIMPO |  | nvidia-fork/pr/4457 | Card copies: turned-down title buffers a frame on the card copies line, by reason |
| **NOVO** `50906cb9da8c` | 11-30 13:40 | LIMPO |  | nvidia-fork/pr/1944 | Residency: VICTORY_FIRST_UPLOAD_GUARD=1 stops first uploads that keep an 8 GB card past its budget (off by default) |
| **NOVO** `572b56dac7f1` | 11-30 13:27 | LIMPO |  | nvidia-fork/pr/3939 | GPU menu: expose the placed-copy narrow barrier mode |
| **NOVO** `fba292256ae1` | 11-30 13:11 | LIMPO |  | nvidia-fork/pr/4377 | Refreshed bytes by backing (VICTORY_BACKING_STATS=1, diagnostics) |
| **NOVO** `c5ff8395114f` | 11-30 09:58 | LIMPO |  | nvidia-fork/pr/4040 | Twin copies: a whole copy into a held twin goes subresource by subresource |
| **NOVO** `49e50fe3d874` | 11-30 05:54 | LIMPO |  | nvidia-fork/pr/3726 | Diagnostics: where refreshes copy from and what it costs (VICTORY_REFRESH_KINDS), and the sends to copies in the card's memory (VICTORY_SEND_RUNS) |
| **NOVO** `d75ed49b328f` | 11-30 02:45 | LIMPO |  | nvidia-fork/pr/730 | Room kept for card copies of title buffers given up once they settle |
| **NOVO** `92458a4fa572` | 11-30 02:30 | LIMPO |  | nvidia-fork/pr/3126 | XMem: title-placed reservations are write-watched only when asked for |
| **NOVO** `ed139627ec3d` | 11-30 02:01 | LIMPO |  | nvidia-fork/pr/3074 | Memory line: card copies of title buffers may lie in shared memory |

(+666 nao listados; todos em `runs\state\upstream-backlog.json`)

## SHADERS QUE NAO TRADUZEM (311; LIMPO: 40; NOVOS: 117)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `e3e360872f2d` | 11-30 21:11 | LIMPO |  | nvidia-fork/pr/4352 | Cross builds with clang 18: let mimalloc's C++ past the MSVC headers' Clang 19 check |
| **NOVO** `8c98ca404e5a` | 11-30 20:59 | LIMPO |  | nvidia-fork/pr/4320 | Shader tests: the split-LDS UAV-load negative reads its load |
| **NOVO** `34486162f2d3` | 11-30 20:31 | LIMPO |  | nvidia-fork/pr/4225 | bench.ps1 -Run: builds without `victory play` are measured too, started as their launcher starts them |
| **NOVO** `d1ec3dd32abb` | 11-30 20:17 | LIMPO |  | nvidia-fork/pr/2358 | shader: accept purely commutative non-returning 32-bit integer LDS atomics in Wave32 regions |
| **NOVO** `528fa39bcbe6` | 11-30 19:39 | LIMPO |  | nvidia-fork/pr/3787 | XMem: a reservation we place in the title's window is asked of Windows only where a free run holds it |
| **NOVO** `9cd9219f3f51` | 11-30 19:37 | LIMPO |  | nvidia-fork/pr/3788 | Pipelines: a pass over the screen holds frames for its 10 s once in all, not every frame |
| **NOVO** `2a8ed4f660a7` | 11-30 19:37 | LIMPO |  | nvidia-fork/pr/3402 | Shaders: a lane mask written a dword at a time keeps its high dword |
| **NOVO** `450a84784489` | 11-30 19:37 | LIMPO |  | nvidia-fork/pr/3701 | Release builds keep the faulting address of a lost device; VICTORY_D3D12_DRED=light gives them the breadcrumbs |
| **NOVO** `cbcfdef8a4a0` | 11-30 19:37 | LIMPO |  | nvidia-fork/pr/3440 | Shaders: a folded program takes every branch on a lane mask wave-wide |
| **NOVO** `e3169a07cf3f` | 11-30 19:37 | LIMPO |  | nvidia-fork/pr/3440 | Shader cache: KEYED holds 48 names with VICTORY_WAVE_FOLDED_LANES |
| **NOVO** `e0d298433a94` | 11-30 19:02 | LIMPO |  | nvidia-fork/pr/4202 | Profile in release: unwind_copy built in release builds too (#3785 gated it to diagnostics builds) |
| **NOVO** `40168c126fe1` | 11-30 19:02 | LIMPO |  | nvidia-fork/pr/4202 | VICTORY_PROFILE in release builds too (the sampler and its stacks were diagnostics-only; nothing runs without the variable) |
| **NOVO** `76c582cfe3bd` | 11-30 16:09 | LIMPO |  | nvidia-fork/pr/3967 | perf(shader): specialize wave32 ballots and guarded float selects in DXIL lowering |
| **NOVO** `71e1f4ed23f0` | 11-30 07:16 | LIMPO |  | nvidia-fork/pr/3630 | fix(dlssg): skip interpolation when camera constants are rejected |
| **NOVO** `076160898bb3` | 11-30 04:25 | LIMPO |  | nvidia-fork/pr/3670 | Build shader interpolation indices only when needed |
| **NOVO** `04d914401a24` | 11-30 02:42 | LIMPO |  | nvidia-fork/pr/3501 | victory-shader: optimize Wave32 DXIL codegen (gate meet tallies, waveIsFirstLane LDS stores, strided zero_meet_slots, fused exchange_halves_two, Wave32 ballots) |
| **NOVO** `1de110318cf2` | 11-29 23:57 | LIMPO |  | nvidia-fork/pr/3751 | Card accounting: weigh only the levels a host copy holds |
| **NOVO** `204d61cb7f01` | 11-29 19:39 | LIMPO |  | nvidia-fork/pr/3590 | F1 GRAPHICS CARD: a card's size is the next whole GB, as the VRAM page shows it |
| **NOVO** `39eb406216f8` | 11-29 18:27 | LIMPO |  | nvidia-fork/pr/3643 | xmem tests: the range lock's "never waits" check holds the change itself, so the module's other tests are not counted |
| **NOVO** `3ae50c82daf0` | 11-29 18:20 | LIMPO |  | nvidia-fork/pr/1981 | Settings: the typed Choice core and stock Graphics labels from #1382 |
| **NOVO** `95e0ed2ed19f` | 11-29 18:20 | LIMPO |  | nvidia-fork/pr/1981 | Settings: typed choices for the launcher's and the graphics settings, from #1382 |
| **NOVO** `af1b5cd70ffd` | 11-29 17:49 | LIMPO |  | nvidia-fork/pr/2138 | gpu: bound interpolation across aligned diffuse probe seams |
| **NOVO** `7e7baa59c447` | 11-29 17:45 | LIMPO |  | nvidia-fork/pr/2744 | Diagnostics builds compile again |
| **NOVO** `82331b984546` | 11-29 16:52 | LIMPO |  | nvidia-fork/pr/3080 | Make command-list GPU timestamps opt-in in production builds |
| **NOVO** `1091a75bb1ca` | 11-29 16:14 | LIMPO |  | nvidia-fork/pr/2632 | Test display-plane view selection in default builds |
| **NOVO** `af87c5040fbe` | 11-29 14:15 | LIMPO |  | nvidia-fork/pr/3474 | Compile gate: one compile at a time under the commit floor, and the procmem line says what holds the host private |
| **NOVO** `3bf176c1428a` | 11-29 12:34 | LIMPO |  | nvidia-fork/pr/2179 | README: where the cache folder is and what it holds (#810) |
| **NOVO** `043bfcd0be7a` | 11-29 11:10 | LIMPO |  | nvidia-fork/pr/2369 | Diagnostics builds compile again (the timeline and GPU timing runs) |
| **NOVO** `e6be3673e7c4` | 11-29 03:12 | LIMPO |  | nvidia-fork/pr/1756 | Windows: the late window's card is not an arena's, so the Card it builds has every field |
| **NOVO** `2becab94a22b` | 11-29 03:11 | LIMPO |  | nvidia-fork/pr/1847 | Shaders: the test record builder takes its eight fields as the other record helpers do, with clippy told so |
| **NOVO** `cc8d533d7b26` | 11-28 21:02 | LIMPO |  | nvidia-fork/pr/1928 | Test: LDS bytes and halves keep their neighbours and extend |
| **NOVO** `0a368d631457` | 11-28 14:05 | LIMPO |  | nvidia-fork/pr/1135 | CI: clippy clean again in both builds |
| **NOVO** `b6899009fd3f` | 11-28 04:45 | LIMPO |  | nvidia-fork/pr/1135 | CI: clippy clean again on Rust 1.98.1, in both builds |
| **NOVO** `48f5596435dd` | 11-30 20:50 | CONFLITO (lower.rs) |  | nvidia-fork/pr/4399 | Shaders: SCC of a lane mask operation counts the console's bits outside a partial group |
| **NOVO** `eccfe32c51d4` | 11-30 19:37 | CONFLITO (lds.rs) |  | nvidia-fork/pr/3441 | LDS analysis: a region one thread runs, and per-thread footprints over the threads that run it |
| **NOVO** `0889bdd1fc8c` | 11-30 19:02 | CONFLITO (list.rs) |  | nvidia-fork/pr/4202 | gpu: VICTORY_CARD_TIME (card time by kind of command, release builds, 1 frame in 60) and VICTORY_ALIAS_DIRECT (R32_UINT to R9G9B9E5 alias copies straight, no buffer) |
| **NOVO** `e3f79b0241f9` | 11-30 16:19 | CONFLITO (resource.rs,8gb-cards.md) |  | nvidia-fork/pr/1944 | victory-gpu: the first-upload guard's switch reader is Windows-only, with an off stand-in for other test builds |
| **NOVO** `afd1b565ede1` | 11-30 15:39 | CONFLITO (host.rs) |  | nvidia-fork/pr/3929 | perf(host): set executor for the submission steps - equivalent in play to the stretch approach, keeps dependency-aware ordering for what builds on it |
| **NOVO** `f83f1cf2a8ba` | 11-30 15:39 | CONFLITO (shader_cache.rs) |  | nvidia-fork/pr/4068 | Shaders: the console's two nested waterfalls over a per-lane texture and sampler offset are proven by their shape (VICTORY_WATERFALL_NESTED, on) |
| **NOVO** `9bab225c0681` | 11-30 12:32 | CONFLITO (resource.rs) |  | nvidia-fork/pr/3918 | Textures keep the card's room that frame generation already holds |
| **NOVO** `52f5bc6eeb6e` | 11-30 12:29 | CONFLITO (menu.rs) |  | nvidia-fork/pr/1382 | Split typed graphics foundation from native hooks |
| **NOVO** `df9a64db60b1` | 11-30 12:23 | CONFLITO (shader_cache.rs,mod.rs) |  | nvidia-fork/pr/4076 | fix(shader): fail-closed LDS meeting, write-only switch, hazard proof, wave range in cache key |
| **NOVO** `7161b62ca9d3` | 11-30 12:19 | CONFLITO (folded_tests.rs,lower.rs) |  | nvidia-fork/pr/3917 | Shaders: a lane mask read as a number keeps the console's bits for the lanes outside a partial group |
| **NOVO** `ed1f3f072fb7` | 11-30 10:27 | CONFLITO (native.rs) |  | nvidia-fork/pr/3852 | Fix loader and shader Clippy failures in default builds |
| **NOVO** `57fc0b630c97` | 11-30 09:50 | CONFLITO (host.rs) |  | nvidia-fork/pr/3590 | SUBMIT_SPLIT default: A/B decides alone; yields to late fills, fills beside, residency later and GPU change detection (review) |

(+266 nao listados; todos em `runs\state\upstream-backlog.json`)

## MATERIAIS / ILUMINACAO (77; LIMPO: 11; NOVOS: 23)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `ece492876f12` | 12-01 00:52 | LIMPO |  | nvidia-fork/pr/4535 | Reapply "Merge PR #2336 (yumaste): GPU: reuse weighted terms in ambient light gather" |
| **NOVO** `53820791c43d` | 11-30 21:02 | LIMPO |  | nvidia-fork/pr/4338 | Hardware ray tracing: large compute programs are made aside (VICTORY_RT_BIG_ASIDE=<bytes>, off) |
| **NOVO** `913ba4a4b1bc` | 11-30 20:25 | LIMPO |  | nvidia-fork/pr/4382 | sRGB views of typed textures keep their format where the host casts fully typed formats |
| **NOVO** `cd5fa414d4e8` | 11-30 00:22 | LIMPO |  | nvidia-fork/pr/3830 | Local ports: README summary, two test presets with a picker, and the ray tracing plan |
| **NOVO** `48fd9e523aad` | 11-29 22:47 | LIMPO |  | nvidia-fork/pr/2787 | Aryan's PC: A/B test kit (settings backed up and restored), log report, test plan, and the investigation notes (black objects, ray tracing, copy cost) |
| **NOVO** `6e2e3a5637b3` | 11-29 22:09 | LIMPO |  | nvidia-fork/pr/3265 | Ray tracing: the builder's geometry buffers are made ready before it reads them |
| **NOVO** `dbf69a2fc22b` | 11-29 17:10 | LIMPO |  | nvidia-fork/pr/3354 | Docs and a page-file script: RTX 30 at 60+ fps shown, and ray tracing that runs |
| **NOVO** `7d78d439dada` | 11-29 16:10 | LIMPO |  | nvidia-fork/pr/2646 | Compose test: an sRGB BGRX plane gets the plain UNORM view, as every sRGB plane does since 95f6ef0f |
| **NOVO** `685c4a8b0597` | 11-29 12:47 | LIMPO |  | nvidia-fork/pr/2334 | docs: part E, the ray-tracing builder's dropped dispatches, what is missing without it, the binding failures |
| **NOVO** `575280313166` | 11-29 10:57 | LIMPO |  | nvidia-fork/pr/2148 | Retry deferred ray-tracing builder pipelines |
| **NOVO** `52931f7eec9d` | 12-01 02:29 | CONFLITO (ja-JP.toml,ko-KR.toml,zh-CN.toml) |  | nvidia-fork/pr/2244 | fix(i18n): localize hardware and software ray tracing labels |
| **NOVO** `144c951adfc1` | 11-30 21:12 | CONFLITO (host.rs,resource.rs) |  | nvidia-fork/pr/4382 | Block sRGB pairs in a table of their own: SRGB's unordered access paths stay as they were |
| **NOVO** `8717169ae2e1` | 11-30 20:56 | CONFLITO (hwrt.rs) |  | nvidia-fork/pr/4337 | Hardware ray tracing: top levels name bottom structures whose build was submitted before them |
| **NOVO** `21befa439d67` | 11-29 20:28 | CONFLITO (play-foxhound.ps1) |  | nvidia-fork/pr/3073 | play-foxhound: -PreloadAll warms every pipeline the title declared, -SkipRayWork leaves out ray-tracing feeds |
| **NOVO** `10c2ea41dc28` | 11-29 20:24 | CONFLITO (play-foxhound.ps1) |  | nvidia-fork/pr/3258 | Keep tiled texture mips opt-in to avoid upload churn |
| **NOVO** `70702bcd071b` | 11-29 12:09 | CONFLITO (pipeline.rs,make.rs) |  | nvidia-fork/pr/2148 | Keep deferred ray-tracing stages off until restart |
| **NOVO** `360f7702ec4a` | 11-28 12:00 | CONFLITO (pipeline.rs,make.rs,fork-ray-tracing.md) |  | nvidia-fork/pr/1046 | Ray-tracing builder: its programs are made by the workers within a budget, not on the title's thread |
| **NOVO** `d5788d507f9c` | 11-28 09:59 | CONFLITO (ambient.rs) |  | nvidia-fork/pr/1135 | perf(gpu): leaner passes for the stand-in of the indirect light (VICTORY_AMBIENT_LEAN) |
| **NOVO** `3f11895faff3` | 11-28 00:02 | CONFLITO (pool.rs,resource.rs,streamline.rs) |  | nvidia-fork/pr/473 | Stream texture mips under the D3D12 memory budget |
| **NOVO** `45772fe26577` | 11-27 22:48 | CONFLITO (memory.rs) |  | nvidia-fork/pr/401 | memory: recycle a 512 MB budget of ray-tracing fault pages |
| **NOVO** `c715583de787` | 11-27 11:40 | CONFLITO (texture.rs) |  | tropabxd | gpu: measure texture mip loss and deferred partial refreshes |
| **NOVO** `c12a77f446a3` | 11-27 01:50 | CONFLITO (play-foxhound.ps1) |  | nvidia-fork/pr/1577 | Launcher -Fast: graphics pipelines from pieces (refusing what does not translate) and the parallel submit switches; ray tracing stays off |
| **NOVO** `685f4c08b175` | 11-26 22:40 | CONFLITO (AGENTS.md,native_1440p.rs,run.rs) |  | nvidia-fork/pr/1577 | Ray tracing through the title's builder calls, wide display mode, frame rate fix |
| `de7ea8ed69a3` | 11-24 23:45 | LIMPO |  | vitoriabr | gpu: make Pending::shaders visible to the ray-tracing builder log |
| `c884d3a6378c` | 11-29 04:10 | CONFLITO (lower.rs,mod.rs) |  | sixmoon/main | Translate the underwater volumetrics and the hair shadow masks on 32-lane GPUs |
| `afdf243767cb` | 11-28 16:20 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: wide merge did not speed ray tracing; the GPU stays idle |
| `daf6372fc57c` | 11-28 16:15 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: close the PSO-priority ray-tracing run at 1.7 fps |
| `287d18f429c5` | 11-28 16:13 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: hand off the open ray-tracing cutscene run |
| `7b6b7674ae38` | 11-28 16:02 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: texture slowness with ray tracing is residency and PSO, not the upload pass |
| `a1752c5e2e7e` | 11-28 16:00 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: note the isolated ray-tracing run is in progress |
| `368967f8fea2` | 11-28 08:25 | CONFLITO (README.md,play.rs,capture.rs) |  | fxceless | The run-403 build with the water fixed: VIctory-NVIDIA 959dcaf, ray tracing on by default, the water's own light on |
| `de57b010d8f3` | 11-27 22:50 | CONFLITO (README.md,host.rs,draw.rs) |  | fxceless | Ray guide: the card's ray-tracing hardware finds candidates for the title's walkers (VICTORY_RAY_GUIDE, off unless set) |
| `3e573d2556ad` | 11-27 11:01 | CONFLITO (README.md,memory.rs) |  | fxceless | Ray tracing: pages for the ray programs are a recycled budget, not a limit for the run |
| `9195780019bc` | 11-27 10:48 | CONFLITO (README.md) |  | fxceless | Ray tracing on by default |
| `a07677654e24` | 11-27 10:43 | CONFLITO (play.rs) |  | fxceless | Ray-tracing branch: the lock stall fix is on by default here (VICTORY_DYNAMIC_WAIT=1) |
| `52dfd12ea1f2` | 11-27 10:42 | CONFLITO (README.md,host.rs,draw.rs) |  | fxceless | Ray-tracing fixes and a lock stall fix; README says where ray tracing is |
| `bd6fbce42601` | 11-27 10:07 | CONFLITO (memory.rs,make.rs) |  | fxceless | Ray-tracing build (work in progress): the title's own ray tracing on by default |
| `9a9091d180f0` | 11-27 00:28 | CONFLITO (README.md,draw.rs,memory.rs) |  | fxceless | Ray tracing runs: the structure builder no longer stalls the title; rays see the structures |
| `4966cd671b99` | 11-26 22:39 | CONFLITO (pipeline.rs,intersect.rs) |  | fxceless | The ray-tracing structure builder runs by default (VICTORY_BVH_BUILDER=0 off); ray node tests answer no hit only while it is off |
| `f6a09d3ba4ca` | 11-26 03:31 | CONFLITO (README.md,host.rs,draw.rs) |  | fxceless | The texture pass on its own thread measured (+40 % world frames at the boat); legacy multiply-add as RDNA 2 runs it; 32-bit integer typed views move bits; removal and world-frame instruments; placed-slot census; skin-bake sources and reaper off by default |
| `39031cb400fb` | 11-26 01:19 | CONFLITO (README.md) |  | belobug/a-publier | README: the goal (30 fps or more without ray tracing, then higher; porting, not emulating), where it stands, the renderer patches |
| `cda127f8ef96` | 11-25 23:53 | CONFLITO (README.md) |  | fqy | README: the ray-tracing shader layer is already in this tree; the gate, not the code, is what is left |
| `c6e5edcf5133` | 11-25 23:21 | CONFLITO (lower.rs) |  | fqy | Pick 06019553: a helper lane's v_readfirstlane reads its own value |
| `545ebe9692ea` | 11-25 20:12 | CONFLITO (ambient.rs,host.rs,pipeline.rs) |  | vitoriabr | gpu: follow the sky dome for ambient light |
| `f2b8c8523c22` | 11-25 19:27 | CONFLITO (lower.rs) |  | fqy | Quad reads in pixel shaders reach helper lanes (ported from Belobug 03629f3): lines along triangle edges on car paint, glass and skin |

(+32 nao listados; todos em `runs\state\upstream-backlog.json`)

## TRAVA DA GPU (submissao que nao termina) (155; LIMPO: 18; NOVOS: 79)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `720abfd28016` | 12-01 02:30 | LIMPO |  | nvidia-fork/pr/4001 | Fix shader cache invalidation for translator changes |
| **NOVO** `dc2d7fdb98a6` | 11-30 22:10 | LIMPO |  | nvidia-fork/pr/4470 | victory-simd: shared AVX2 kernels for changed_runs and DSP convolution |
| **NOVO** `a167efe9732c` | 11-30 21:10 | LIMPO |  | nvidia-fork/pr/4340 | Copies whose shader writes stay on the card: a range taken again with no title write since sends only what changed; VICTORY_CLOBBER_WATCH=1 logs what puts older bytes over card writes (#1387) |
| **NOVO** `283809803596` | 11-30 19:24 | LIMPO |  | nvidia-fork/pr/2500 | F1 menu tests: the variables they change come back, also on a failed assertion |
| **NOVO** `8fe7322c7dc6` | 11-30 13:36 | LIMPO |  | nvidia-fork/pr/2825 | Tools: victory-probe-mod, an F4 mod menu and unattended test plans (outside the workspace, the layer unchanged) |
| **NOVO** `b40c092ffb7a` | 11-30 12:50 | LIMPO |  | nvidia-fork/pr/3971 | XNetworking: change registrations send their initial notification |
| **NOVO** `8a1abb0af71e` | 11-30 10:33 | LIMPO |  | nvidia-fork/pr/2015 | victory-gpu: reclaim idle ahead buffers by default under pressure, back off on sustained OOM/device removal, and report buffer OOMs |
| **NOVO** `43eb77ffb3bb` | 11-30 04:09 | LIMPO |  | nvidia-fork/pr/3696 | Linux notes: Wine 11.23 has the view-tree server change, preparing 48 to 34 ms on an RTX 4090 |
| **NOVO** `04d914401a24` | 11-30 02:42 | LIMPO |  | nvidia-fork/pr/3501 | victory-shader: optimize Wave32 DXIL codegen (gate meet tallies, waveIsFirstLane LDS stores, strided zero_meet_slots, fused exchange_halves_two, Wave32 ballots) |
| **NOVO** `d6c631e45e4b` | 11-30 02:21 | LIMPO |  | nvidia-fork/pr/3235 | gpu(panel): retire old Buffers on format/scale change instead of mem::forget |
| **NOVO** `dd1fa13a492d` | 11-29 23:38 | LIMPO |  | nvidia-fork/pr/3723 | Windows outside buffers: with the PC's memory short, a window asked for in 8 of the last 44 s waits 10 s before it is let go, and one made again within 30 s of its last let-go waits 20, 40, then 60 s, where the PC's idle time alone gave 2-5 s and windows in use were let go and made again seconds later; with memory to spare nothing changes |
| **NOVO** `d8a0486833af` | 11-29 19:57 | LIMPO |  | nvidia-fork/pr/3631 | Integrate texture queue and residency changes from PR #2870 |
| **NOVO** `39eb406216f8` | 11-29 18:27 | LIMPO |  | nvidia-fork/pr/3643 | xmem tests: the range lock's "never waits" check holds the change itself, so the module's other tests are not counted |
| **NOVO** `7c8ae01bcf89` | 11-29 16:29 | LIMPO |  | nvidia-fork/pr/3590 | GPU change detection for copies in the PC's memory: VICTORY_GPU_DIRTY=1, F1 GPU CHANGE DETECTION |
| **NOVO** `c0550fd64803` | 11-29 16:23 | LIMPO |  | nvidia-fork/pr/2450 | docs: correct the watchdog's thread start and the +0x3e42541 cause |
| **NOVO** `6c054456266f` | 11-29 01:23 | LIMPO |  | nvidia-fork/pr/3393 | docs: 8 GB cards: why the budget decides the frame rate, the change, settings that help, what is open |
| **NOVO** `ee7beae302dc` | 11-28 03:20 | LIMPO |  | nvidia-fork/pr/1135 | HLE/xnetworking: change registrations send their initial notification |
| **NOVO** `e36232dfae22` | 11-30 16:25 | CONFLITO (host.rs) |  | nvidia-fork/pr/3929 | fix(host): the level executor's copies and Run barriers note their writes for the batched clamp (BATCH=3 stays off: the title hides waits in its video path - hangs there) |
| **NOVO** `57fc0b630c97` | 11-30 09:50 | CONFLITO (host.rs) |  | nvidia-fork/pr/3590 | SUBMIT_SPLIT default: A/B decides alone; yields to late fills, fills beside, residency later and GPU change detection (review) |
| **NOVO** `6a39f5c6cd6a` | 11-30 09:08 | CONFLITO (play.rs,make.rs) |  | nvidia-fork/pr/3929 | fix(pipeline,play): eliminate 215s inline compute-compile 0-FPS hang and restore shader cache key |
| **NOVO** `ea9c822d62f3` | 11-30 02:59 | CONFLITO (watch.rs) |  | nvidia-fork/pr/3105 | perf(gpu): dense watch::Tracked with lock-free clean skip, guard/sync_heaps trims, and 4x unrolled safe_changed |
| **NOVO** `f7b2a75578dd` | 11-30 02:41 | CONFLITO (host.rs) |  | nvidia-fork/pr/3612 | The cuts' test stands apart from where other changes add theirs |
| **NOVO** `1e02966d5a8d` | 11-30 02:09 | CONFLITO (list.rs) |  | nvidia-fork/pr/3062 | List: copies left out change nothing, both sides grow first, read backs return what was written, shapes compare in blocks |
| **NOVO** `6c43eb501e5f` | 11-30 01:55 | CONFLITO (host.rs) |  | nvidia-fork/pr/3590 | Timeline detail switches for the 250 ms hangs at a present (diagnostics builds) |
| **NOVO** `8bd0f8a86382` | 11-30 01:24 | CONFLITO (host.rs) |  | nvidia-fork/pr/3476 | Texture queue: a test that reads the news while posted changes are made |
| **NOVO** `d0bbfb6119b8` | 11-30 01:19 | CONFLITO (host.rs) |  | nvidia-fork/pr/3476 | Texture queue: the posted count stays up until the posted changes are made |
| **NOVO** `7089ce3cea16` | 11-29 23:00 | CONFLITO (draw.rs,host.rs) |  | nvidia-fork/pr/3446 | Diagnostics: which shaders' declared writes the compare hashes, and how much of it changed (VICTORY_DECLARED_BY) |
| **NOVO** `075c0a938868` | 11-29 22:04 | CONFLITO (unified-memory-audit.md) |  | nvidia-fork/pr/3268 | Audit: a PC of 16 GB with a card of 8 GB, steady-state figures for the refresh bench, and one change tried and not kept |
| **NOVO** `0ad981f849c1` | 11-29 21:33 | CONFLITO (host.rs) |  | nvidia-fork/pr/2888 | GPU: retry a mesh pipeline refused with E_OUTOFMEMORY after making room |
| **NOVO** `767ba3cf78be` | 11-29 20:54 | CONFLITO (copystat.rs,host.rs,lib.rs) |  | nvidia-fork/pr/3509 | Preserve Series X graphics changes and add opt-in memory diagnostics |
| **NOVO** `619f80f01338` | 11-29 19:57 | CONFLITO (draw.rs,resource.rs) |  | nvidia-fork/pr/3631 | Integrate texture queue and residency changes from PR #3406 |
| **NOVO** `087b93d85d5c` | 11-29 19:57 | CONFLITO (sampled.rs) |  | nvidia-fork/pr/3631 | Integrate texture queue and residency changes from PR #2608 |
| **NOVO** `fad4eee53808` | 11-29 19:17 | CONFLITO (pc_settings.rs,run.rs,lib.rs) |  | nvidia-fork/pr/1981 | PC settings: stock Graphics changes are kept and applied at every start; live resets only with VICTORY_LIVE_RESETS=1 |
| **NOVO** `ae6b3965ae0c` | 11-29 18:55 | CONFLITO (draw.rs) |  | nvidia-fork/pr/3102 | CBV_ROOT: the snapshot is filled where it lies (defer_fill), not by defer_fill_buffer, which with VICTORY_CARD_STEPS fills a buffer from its start: the constants went over the chunk's first bytes and the device hung |
| **NOVO** `5c5fe2e82f8d` | 11-29 18:52 | CONFLITO (host.rs,watch.rs) |  | nvidia-fork/pr/3102 | Write watch: VICTORY_PAGE_STAMPS=1 tells copies that nothing changed from a table by page, not a walk of the journal's tree |
| **NOVO** `3e0f508f8cff` | 11-29 18:20 | CONFLITO (native_1440p.rs,pc_settings.rs,run.rs) |  | nvidia-fork/pr/1981 | PC settings: every Resolution size starts, and Resolution changes the output live |
| **NOVO** `31c278dfeaed` | 11-29 18:20 | CONFLITO (pc_settings.rs,pc-settings.md) |  | nvidia-fork/pr/1981 | PC settings: Accept names what it changes; stock Graphics rows are not applied at 3840x2160 output; render scaling stays within the render-target heap |
| **NOVO** `52cbe2ee0317` | 11-29 18:20 | CONFLITO (play.rs,host.rs,menu.rs) |  | nvidia-fork/pr/1981 | Frame generation turned on, changed and off while playing; --framegen-ready makes it ready and dormant |
| **NOVO** `041e66a00e22` | 11-29 18:20 | CONFLITO (native_1440p.rs,pc_settings.rs) |  | nvidia-fork/pr/1981 | PC settings: the live scene's literals are written as a patch site is, and leaving the menu unchanged writes no scene |
| **NOVO** `aca8f64e99ac` | 11-29 18:03 | CONFLITO (host.rs,fetchmem.rs,host.rs) |  | nvidia-fork/pr/2772 | Clippy: main's victory-gpu and victory-hle findings, with no behaviour change |
| **NOVO** `2421b8d8eec2` | 11-29 17:16 | CONFLITO (host.rs,gpu_dirty.rs) |  | nvidia-fork/pr/3590 | GPU change detection: owed blocks per copy, cleaned up; second pass in its own queue call |
| **NOVO** `27590d77a010` | 11-29 17:00 | CONFLITO (host.rs,gpu_dirty.rs) |  | nvidia-fork/pr/3590 | GPU change detection: first pass in its own queue call, owed pieces, fail-safe bits |
| **NOVO** `faa1d7cf54fc` | 11-29 15:27 | CONFLITO (ram-prive-2026-11-29.md,refresh-cost-h.md,test-plan-2026-11-28.md) |  | nvidia-fork/pr/2334 | Keep performance changes and move benchmarking to its own PR |
| **NOVO** `26ccbd4437f5` | 11-29 12:53 | CONFLITO (texture.rs) |  | nvidia-fork/pr/2334 | gpu: texture::unchanged answered by the write watch while the memory is unwritten |
| **NOVO** `e2b46664eb1a` | 11-29 12:47 | CONFLITO (rt-partie-e.md) |  | nvidia-fork/pr/2334 | docs: part E, what v2026.11.29.01 changes (the builder translates on NVIDIA, compacted sizes answered) |

(+110 nao listados; todos em `runs\state\upstream-backlog.json`)

## TELA PRETA (imagem nao chega ao present) (170; LIMPO: 30; NOVOS: 100)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `913ba4a4b1bc` | 11-30 20:25 | LIMPO |  | nvidia-fork/pr/4382 | sRGB views of typed textures keep their format where the host casts fully typed formats |
| **NOVO** `231077df6995` | 11-30 20:04 | LIMPO |  | nvidia-fork/pr/4330 | native_1440p: VICTORY_NATIVE_WIDE's comment says what broke wide outputs and that it follows now |
| **NOVO** `bfd158f20a73` | 11-30 20:03 | LIMPO |  | nvidia-fork/pr/4330 | Native output: 21:9 and 32:9 keep their shape (window, UI targets and upscaler at the output's size) |
| **NOVO** `ba7f1a9a217b` | 11-30 19:24 | LIMPO |  | nvidia-fork/pr/2482 | docs: README-nvidia links resolve from docs/ |
| **NOVO** `6f64d61bb562` | 11-30 18:45 | LIMPO |  | nvidia-fork/pr/3011 | get-fsr: AMD's PC upscaler is fetched too |
| **NOVO** `2d8be14087e4` | 11-30 17:56 | LIMPO |  | nvidia-fork/pr/4178 | Document native 1440p buffer window measurements |
| **NOVO** `670b784c9550` | 11-30 16:49 | LIMPO |  | nvidia-fork/pr/3851 | Frame pacing: VICTORY_FRAME_PACE=auto or <ms> spaces the presents in the world evenly, no sooner than the one before plus a target; VICTORY_PACE_AT_PRESENT=1 takes the wait at our present to the host (off unless set) |
| **NOVO** `85f97518a0cb` | 11-30 16:48 | LIMPO |  | nvidia-fork/pr/3857 | AMD FSR on the PC FidelityFX path: the newest upscaler asked for, FSR 3 frame generation on it, FSR 4's falls back to FSR 3's |
| **NOVO** `5ba50124373a` | 11-30 16:48 | LIMPO |  | nvidia-fork/pr/3857 | Fetch script: AMD's FSR upscaler DLL too, with its pinned hash (the fetch-script part of #1236) |
| **NOVO** `517504b238e8` | 11-30 15:56 | LIMPO |  | nvidia-fork/pr/4033 | Route DLSS app presents through Streamline automatically |
| **NOVO** `7b35bc138a87` | 11-30 12:20 | LIMPO |  | nvidia-fork/pr/3913 | Diagnostics: sample the native FSR 3 present cadence |
| **NOVO** `89569b8251e3` | 11-30 08:17 | LIMPO |  | nvidia-fork/pr/1988 | Present queue: asked for where frame generation owns the swap chain, presents are called as without it |
| **NOVO** `29cdc4af46ac` | 11-30 05:45 | LIMPO |  | nvidia-fork/pr/3743 | Streamline: upscaling's constants logged now and then (jitter, sizes, motion scale, reset, planes) |
| **NOVO** `43419becd17d` | 11-30 04:07 | LIMPO |  | nvidia-fork/pr/3718 | Streamline: the frame generation watch counts about 2 s of presents, not 90 |
| **NOVO** `3d57b92b3acd` | 11-30 01:57 | LIMPO |  | nvidia-fork/pr/3602 | 8 GB cards: the targets' reserve settles, and textures made level by level never draw black |
| **NOVO** `444820919ba5` | 11-30 00:19 | LIMPO |  | nvidia-fork/pr/3436 | Bench: count FSR frame generation presents in run summaries |
| **NOVO** `b439c05a190a` | 11-30 00:19 | LIMPO |  | nvidia-fork/pr/3830 | Barriers: the console's present state, copies within one texture and split UAV barriers made fit for the PC runtime, and every barrier checked against its rules before it is recorded (VICTORY_BARRIER_FIT=0: as before) |
| **NOVO** `9d916d298c20` | 11-30 00:11 | LIMPO |  | nvidia-fork/pr/3728 | fsr: make the swap chain with FidelityFX SDK 2.3.0's DLLs too (API 3.1.7) |
| **NOVO** `48fd9e523aad` | 11-29 22:47 | LIMPO |  | nvidia-fork/pr/2787 | Aryan's PC: A/B test kit (settings backed up and restored), log report, test plan, and the investigation notes (black objects, ray tracing, copy cost) |
| **NOVO** `1752deaf277d` | 11-29 22:07 | LIMPO |  | nvidia-fork/pr/2461 | Resolve large physical pools in the checked cache directory |
| **NOVO** `036e92041c20` | 11-29 21:47 | LIMPO |  | nvidia-fork/pr/3225 | XG: every tail mip names its position, 3D tail mips are placed by it, element offsets count from the plane |
| **NOVO** `ad0f10488505` | 11-29 17:29 | LIMPO |  | nvidia-fork/pr/1727 | Frame generation without interface tags in HDR, where the game's planes fit none |
| **NOVO** `1091a75bb1ca` | 11-29 16:14 | LIMPO |  | nvidia-fork/pr/2632 | Test display-plane view selection in default builds |
| **NOVO** `7d78d439dada` | 11-29 16:10 | LIMPO |  | nvidia-fork/pr/2646 | Compose test: an sRGB BGRX plane gets the plain UNORM view, as every sRGB plane does since 95f6ef0f |
| **NOVO** `0bfab089fa89` | 11-29 14:25 | LIMPO |  | nvidia-fork/pr/2371 | FSR 3 frame generation: the presenter sleeps and waits for its fence instead of spinning (VICTORY_FSR_PACING) |
| **NOVO** `2b1fe786d666` | 11-29 12:41 | LIMPO |  | nvidia-fork/pr/2309 | native_1440p: size UI pool for 2560x1440 and query physical monitor size |
| **NOVO** `9c1375437783` | 11-28 16:58 | LIMPO |  | nvidia-fork/pr/1177 | fix: resolve clippy warnings, add Streamline dir discovery, and fix check mode |
| **NOVO** `559847a8572a` | 12-01 02:29 | CONFLITO (zh-CN.toml,menu.rs) |  | nvidia-fork/pr/2244 | feat(ui): expose Streamline presents in F1 |
| **NOVO** `d45c8a690373` | 12-01 02:29 | CONFLITO (font.rs) |  | nvidia-fork/pr/2244 | fix(ui): draw supplementary-plane characters as UTF-16 pairs |
| **NOVO** `61adeee44d31` | 12-01 00:31 | CONFLITO (host.rs) |  | nvidia-fork/pr/3978 | GPU: opt-in per-present drain on stage 3 (VICTORY_PRESENT_DRAIN=1) |
| **NOVO** `144c951adfc1` | 11-30 21:12 | CONFLITO (host.rs,resource.rs) |  | nvidia-fork/pr/4382 | Block sRGB pairs in a table of their own: SRGB's unordered access paths stay as they were |
| **NOVO** `46fe6f813305` | 11-30 20:07 | CONFLITO (host.rs,host.rs,card_steps.rs) |  | nvidia-fork/pr/3966 | Own cached textures, bound CPU reads and fence presentation teardown |
| **NOVO** `876e55cdd49f` | 11-30 20:03 | CONFLITO (native_1440p.rs) |  | nvidia-fork/pr/4330 | native_1440p: display_mode doc wording |
| **NOVO** `e7085682554b` | 11-30 19:55 | CONFLITO (fidelityfx.rs) |  | nvidia-fork/pr/4409 | FidelityFX: a stand-in context where the title's own could not be made (DLSS on), no divide by zero at the first upscaling (#3885, #170) |
| **NOVO** `52852f7d571a` | 11-30 19:29 | CONFLITO (draw.rs) |  | nvidia-fork/pr/4347 | Ambient: hold the resolved reflections to the light around (glowing eyes and floors indoors) |
| **NOVO** `0889bdd1fc8c` | 11-30 19:02 | CONFLITO (list.rs) |  | nvidia-fork/pr/4202 | gpu: VICTORY_CARD_TIME (card time by kind of command, release builds, 1 frame in 60) and VICTORY_ALIAS_DIRECT (R32_UINT to R9G9B9E5 alias copies straight, no buffer) |
| **NOVO** `86b33f17db57` | 11-30 18:45 | CONFLITO (play.rs) |  | nvidia-fork/pr/3011 | FSR 4 files: the launcher's folder has the upscaler, a failed upscaler names itself |
| **NOVO** `8cd9df340df7` | 11-30 16:48 | CONFLITO (streamline.rs,fsr.rs) |  | nvidia-fork/pr/3857 | Launcher: --fg-type fsr with frame generation and no DLSS is AMD's PC FSR upscaling with FSR 3 frame generation |
| **NOVO** `22406f7d1755` | 11-30 15:14 | CONFLITO (HIPOTESES.md,STATE.md,UPSTREAM-LOG.md) |  | tropabxd/workspace-docs | Workspace 30/11 15:30: a C12 (nvidiafork10) registrada no pipeline - main do fork de 30/11 (84bd61e2c) + hotfix + PRs + nossos consertos por cherry-pick + lado do tradutor do 3102; ambiente = perfil do play-nvidia.ps1 + conjunto de benchmark do victory play, explicito; H40-H43 na fila (arvores eram os leave-outs; a 2a quebra e' o jogo tirando de lista vazia; a C12 entra no mundo sem congelar, biblioteca fria); ferramentas: conflicts.py/resolve.py (ler e resolver conflitos de merge), set_c12_env.py, screenrec.py acha o victory.exe com a janela do jogo |
| **NOVO** `a289ab189e11` | 11-30 10:36 | CONFLITO (host.rs,host.rs,recycle.rs) |  | nvidia-fork/pr/3852 | Resolve GPU and HLE workspace Clippy failures |
| **NOVO** `8bc335582853` | 11-30 07:55 | CONFLITO (compilemem.rs,copystat.rs,draw.rs) |  | nvidia-fork/pr/3617 | Route HUD and diagnostics through locale-aware presentation |
| **NOVO** `609169b7f19b` | 11-30 06:03 | CONFLITO (streamline.rs) |  | nvidia-fork/pr/3690 | Frame generation: depth and motion copied at the upscaling (grain with the minimap) |
| **NOVO** `a48d4df05811` | 11-30 05:52 | CONFLITO (streamline.rs) |  | nvidia-fork/pr/3743 | DLSS: upscaling's constants name the nearer plane as the near one, as frame generation's do |
| **NOVO** `a48cebcccd4d` | 11-30 02:58 | CONFLITO (host.rs,resource.rs,shadow.rs) |  | nvidia-fork/pr/3385 | chore(ci): resolve 35 workspace clippy -D warnings and diagnostics build errors on f72cec77 |
| **NOVO** `6c43eb501e5f` | 11-30 01:55 | CONFLITO (host.rs) |  | nvidia-fork/pr/3590 | Timeline detail switches for the 250 ms hangs at a present (diagnostics builds) |

(+125 nao listados; todos em `runs\state\upstream-backlog.json`)

## CACHE / PIPELINES (aquecimento, PSO) (124; LIMPO: 18; NOVOS: 62)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `36e67edecd36` | 11-30 22:57 | LIMPO |  | nvidia-fork/pr/4410 | warm: name pipeline library worker threads for compilemem admission |
| **NOVO** `3810cdd8d856` | 11-30 20:17 | LIMPO |  | nvidia-fork/pr/2359 | gpu: deduplicate per-list ambient gather, scope UAV barriers, and widen mean/gather warps |
| **NOVO** `189c5eb2f67e` | 11-30 20:06 | LIMPO |  | nvidia-fork/pr/4256 | victory warm --waited: the book's compute pipelines and screen passes no run drew with, made ahead (VICTORY_WARM_WAITED=1) |
| **NOVO** `910fe2dfadb6` | 11-30 19:37 | LIMPO |  | nvidia-fork/pr/3702 | Pipeline library: a cold run saves it early (200 new pipelines, 30 s in the world), not first after 180 s |
| **NOVO** `abf4d90f8cd0` | 11-30 19:34 | LIMPO |  | nvidia-fork/pr/4360 | gpu/pipeline: handle PSO subobjects 25..=29 & 100..=102 and add FourCC::ACGS |
| **NOVO** `b679c37cabe1` | 11-30 19:03 | LIMPO |  | nvidia-fork/pr/4202 | VICTORY_NATIVE_DUMP is not a translation switch (shader cache key test) |
| **NOVO** `b89d5741ba19` | 11-30 18:21 | LIMPO |  | nvidia-fork/pr/4198 | Warm --used fills the host pipeline library by default, and its library marks leave out the exe path (#1483) |
| **NOVO** `2cf688253204` | 11-30 16:36 | LIMPO |  | nvidia-fork/pr/4192 | Reuse shared warm marks for the selected adapter library |
| **NOVO** `03a7d121529d` | 11-30 14:30 | LIMPO |  | nvidia-fork/pr/3524 | shader, host: cap early wave64 folding at 65 VGPRs, scope Batch::title_written_at, deduplicate texbacks, and forward put_off in split send |
| **NOVO** `1892a33dffdf` | 11-30 13:59 | LIMPO |  | nvidia-fork/pr/3501 | victory-shader: do not hoist FDivArcp in LICM (fixes NVIDIA PSO 0x8007000E) |
| **NOVO** `02478dc31b2f` | 11-30 11:33 | LIMPO |  | nvidia-fork/pr/4134 | Linux notes: pipelines remade every start on vkd3d-proton's descriptor heaps; one process for warm-ups |
| **NOVO** `1b4efb96e1cf` | 11-30 09:24 | LIMPO |  | nvidia-fork/pr/3588 | Surface pipeline journal read errors during warm and preload |
| **NOVO** `47410e472609` | 11-30 02:33 | LIMPO |  | nvidia-fork/pr/3599 | Fix in-flight faults after instruction patching |
| **NOVO** `203afea684f8` | 11-29 05:08 | LIMPO |  | nvidia-fork/pr/3393 | Pipeline library: no rebuild at the end of a run shorter than 10 minutes |
| **NOVO** `5188f104d810` | 11-29 03:13 | LIMPO |  | nvidia-fork/pr/1749 | Pipeline library: is_multiple_of for the progress line, for clippy |
| **NOVO** `06df5c26934c` | 11-28 22:02 | LIMPO |  | nvidia-fork/pr/1449 | gpu: measure the compare's passes warm, cold, and with the results in PC memory |
| **NOVO** `c90fd0e59501` | 11-26 13:24 | LIMPO |  | tropabxd | Diagnostics: retain shader hash and error for each warm-up failure |
| **NOVO** `1205383319d7` | 11-30 21:59 | CONFLITO (main.rs) |  | nvidia-fork/pr/3347 | Compile memory admission by the process: on in warm, preload and shaders, off in a run (VICTORY_COMPILE_MEMORY=1/0 for every process) |
| **NOVO** `59c132243436` | 11-30 20:10 | CONFLITO (library.rs) |  | nvidia-fork/pr/4255 | Pipeline library: a save its interval held back follows when the interval is over (VICTORY_LIBRARY_SAVE_FOLLOW) |
| **NOVO** `e51d57a29a02` | 11-30 19:37 | CONFLITO (library.rs) |  | nvidia-fork/pr/3702 | Pipeline library: the trail tells a pipeline new to the library as new, not as a load that failed |
| **NOVO** `33377ca87962` | 11-30 19:27 | CONFLITO (host.rs) |  | nvidia-fork/pr/3943 | perf(gpu): lock-free warm fast path, off-lock sweep, and batched land in memory::ready |
| **NOVO** `abef2875affb` | 11-30 18:48 | CONFLITO (HIPOTESES.md,STATE.md,pipeline.ps1) |  | tropabxd/workspace-docs | Docs 30/11 18:50: C13 (nvidiafork11 = C12 + PRs #4148 #4138 #4144 #4161) registrada no pipeline - H55 17,6 (sem ganho; padroes do #4138 ligados por conta propria), H56 19,1 e H57 19,6 com SWEEP_AHEAD=0;REAPER=0;ASYNC_SWEEP=0 (os quatro PRs nao dao fps aqui; nao ligar os fios de fundo numa maquina de 6 nucleos da); cache de driver e' por caminho do exe (semeado, fila de PSOs pico 1); quem gasta o CPU: por processo (procs.py) e por fio (threads.py - 7,7 fios no jogo, 2,0 em traducao de listas, 0,7 em D3D Background); Chrome do jogador em 45% do PC com o jogo fechado; perframe.py/lastlines.py/cardpipes.py (censo da placa por pipeline) |
| **NOVO** `da93f56f2e76` | 11-30 18:24 | CONFLITO (warm.rs) |  | nvidia-fork/pr/4198 | warm: say the shared switch is off only when it is, and reword its helper (#1483) |
| **NOVO** `4228850d9bf0` | 11-30 14:19 | CONFLITO (known.rs) |  | nvidia-fork/pr/3974 | Masked pixel twins are booked: warm --used and the prefetch can make them |
| **NOVO** `df9a64db60b1` | 11-30 12:23 | CONFLITO (shader_cache.rs,mod.rs) |  | nvidia-fork/pr/4076 | fix(shader): fail-closed LDS meeting, write-only switch, hazard proof, wave range in cache key |
| **NOVO** `fa6e17991eca` | 11-30 09:42 | CONFLITO (host.rs) |  | nvidia-fork/pr/3958 | Reduce redundant submit refreshes and reuse in-flight write ranges |
| **NOVO** `57b250a69cc2` | 11-30 09:15 | CONFLITO (menu_warm.rs,warm.rs,host.rs) |  | nvidia-fork/pr/3744 | Warm: idle under Wine, kept by pipeline name; menu frame cap; warm progress in the title |
| **NOVO** `f1e0b8e8b5fe` | 11-30 09:15 | CONFLITO (warm.rs,frame.rs) |  | nvidia-fork/pr/3744 | Warm: one loop holds every warm process's threads at nice 19 and idle I/O; menu cap under its own name (VICTORY_MENU_CAP_FPS), not the frame rate setting's |
| **NOVO** `6a39f5c6cd6a` | 11-30 09:08 | CONFLITO (play.rs,make.rs) |  | nvidia-fork/pr/3929 | fix(pipeline,play): eliminate 215s inline compute-compile 0-FPS hang and restore shader cache key |
| **NOVO** `be1778597814` | 11-30 07:43 | CONFLITO (warm.rs,known.rs) |  | nvidia-fork/pr/1923 | victory warm: each pipeline without a host pipeline is told, with why |
| **NOVO** `0571cede3caa` | 11-30 05:53 | CONFLITO (library.rs) |  | nvidia-fork/pr/3747 | Pipeline library: the one saved last takes the old one's place even while the run before ends |
| **NOVO** `a56871b57d31` | 11-30 05:45 | CONFLITO (play.rs,lib.rs) |  | nvidia-fork/pr/3744 | Menu warm-up: victory play makes host pipelines beside the title at its menus |
| **NOVO** `4ba9a4462d53` | 11-30 02:48 | CONFLITO (library.rs) |  | nvidia-fork/pr/3895 | Pipeline library: a run's end keeps a preload's library for the same translations (#3883) |
| **NOVO** `e070503fbdd5` | 11-30 02:45 | CONFLITO (library.rs) |  | nvidia-fork/pr/3502 | victory-gpu: use AddressHash for HostList states/twins, wire fetch_buffer, RwLock SHADERS, dedup LIVE PSOs |
| **NOVO** `2d1135175544` | 11-30 02:42 | CONFLITO (lower.rs,tests.rs) |  | nvidia-fork/pr/3501 | victory-shader: deduplicate SLOT_SAMPLED marks across dominating IR blocks and preserve handle reuse |
| **NOVO** `7821069b6c0e` | 11-30 00:18 | CONFLITO (budget.rs,heat.rs,lib.rs) |  | nvidia-fork/pr/3723 | Tiers: a use noted with a plain store, not a read-modify-write, on the line every thread of a hot copy writes; the policy module and IdleRule's floor described as they work; tests for a reader behind the newest note, notes from the past ignored, many threads on the same seconds, the cut keeping warm spares and freeing a tied group, limits not known, and block_covering in the crate itself |
| **NOVO** `a73a90e9c54c` | 11-29 23:42 | CONFLITO (host.rs,library.rs,make.rs) |  | nvidia-fork/pr/3648 | GPU: keep PSO compile deferrals local to each attempt |
| **NOVO** `21befa439d67` | 11-29 20:28 | CONFLITO (play-foxhound.ps1) |  | nvidia-fork/pr/3073 | play-foxhound: -PreloadAll warms every pipeline the title declared, -SkipRayWork leaves out ray-tracing feeds |
| **NOVO** `0646e843748f` | 11-29 19:41 | CONFLITO (main.rs,host.rs,watch.rs) |  | nvidia-fork/pr/3929 | perf(v1129,rtx3060): fix <128GiB XMem warm-boot crash, async bury/recycle, Win10 narrow barriers, lock-free sift, split submit |
| **NOVO** `5cf20a6d5aa0` | 11-29 03:09 | CONFLITO (library.rs) |  | nvidia-fork/pr/1583 | Pipeline library: the writer lock is an open with no sharing, as File::try_lock needs Rust 1.89 and the floor is 1.88 |
| **NOVO** `fa55d86a4285` | 11-29 01:54 | CONFLITO (.gitignore,run.rs,ryzen-9900x-rtx-3070ti.md) |  | nvidia-fork/pr/730 | Precaching for VILauncher: PRECACHE.cmd, and shaders, warm and preload keep to VICTORY_SHADER_CACHE_DIR |
| **NOVO** `c9ddc6cef895` | 11-29 01:52 | CONFLITO (README.md,main.rs,play.rs) |  | nvidia-fork/pr/1356 | Native 1:1 mouse aiming, vehicle controls, pre-launch DLSS warm-up, and portable launcher |
| **NOVO** `558941b4c677` | 11-28 23:11 | CONFLITO (play.rs) |  | nvidia-fork/pr/1897 | Warm-up restart: name its mark, or every start warms up again |
| **NOVO** `a124c6a2d41e` | 11-28 22:07 | CONFLITO (device.rs,draw.rs,host.rs) |  | nvidia-fork/pr/1967 | perf(gpu): deduplicate IASetVertexBuffers/IASetIndexBuffer & host SetRootArg calls, separate intentional RT builder skips from real DROPPED (now 0/frame), and label GDKX Deserialize*PipelineStateX |
| **NOVO** `388c430d5f0e` | 11-28 20:32 | CONFLITO (known.rs) |  | nvidia-fork/pr/1921 | victory warm: a number the pipelines' file does not hold is told as not made |

(+79 nao listados; todos em `runs\state\upstream-backlog.json`)

## WAVE64 / LANES (285; LIMPO: 25; NOVOS: 89)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `d1ec3dd32abb` | 11-30 20:17 | LIMPO |  | nvidia-fork/pr/2358 | shader: accept purely commutative non-returning 32-bit integer LDS atomics in Wave32 regions |
| **NOVO** `2a8ed4f660a7` | 11-30 19:37 | LIMPO |  | nvidia-fork/pr/3402 | Shaders: a lane mask written a dword at a time keeps its high dword |
| **NOVO** `e3169a07cf3f` | 11-30 19:37 | LIMPO |  | nvidia-fork/pr/3440 | Shader cache: KEYED holds 48 names with VICTORY_WAVE_FOLDED_LANES |
| **NOVO** `cbcfdef8a4a0` | 11-30 19:37 | LIMPO |  | nvidia-fork/pr/3440 | Shaders: a folded program takes every branch on a lane mask wave-wide |
| **NOVO** `b75ce26c1210` | 11-30 19:02 | LIMPO |  | nvidia-fork/pr/4202 | VICTORY_NATIVE_DUMP: console code of wave64 programs on the form ladder as text, by offset |
| **NOVO** `6923eb78921e` | 11-30 17:57 | LIMPO |  | nvidia-fork/pr/4170 | shader(rayquery): lift wave64 bvh64 and deep-cascade/merged bvh32 loops to RayQuery |
| **NOVO** `7b1b1cf1f8b4` | 11-30 17:53 | LIMPO |  | nvidia-fork/pr/4357 | Shaders: use one select for the first lane of a split wave |
| **NOVO** `76c582cfe3bd` | 11-30 16:09 | LIMPO |  | nvidia-fork/pr/3967 | perf(shader): specialize wave32 ballots and guarded float selects in DXIL lowering |
| **NOVO** `03a7d121529d` | 11-30 14:30 | LIMPO |  | nvidia-fork/pr/3524 | shader, host: cap early wave64 folding at 65 VGPRs, scope Batch::title_written_at, deduplicate texbacks, and forward put_off in split send |
| **NOVO** `7f6f4e47d3d1` | 11-30 14:21 | LIMPO |  | nvidia-fork/pr/4483 | View heaps compact without a resizable BAR (VICTORY_VIEW_HEAPS=wide/compact); VICTORY_HOST_WAVE=32 translates for 32-lane waves on RDNA; VICTORY_TITLE_DLL_DENY hides named title DLLs |
| **NOVO** `29cdc4af46ac` | 11-30 05:45 | LIMPO |  | nvidia-fork/pr/3743 | Streamline: upscaling's constants logged now and then (jitter, sizes, motion scale, reset, planes) |
| **NOVO** `04d914401a24` | 11-30 02:42 | LIMPO |  | nvidia-fork/pr/3501 | victory-shader: optimize Wave32 DXIL codegen (gate meet tallies, waveIsFirstLane LDS stores, strided zero_meet_slots, fused exchange_halves_two, Wave32 ballots) |
| **NOVO** `177d121d025a` | 11-29 23:18 | LIMPO |  | nvidia-fork/pr/3446 | Timing run: each pipeline's threads a call and time a thread, and whether its console program is wave64 |
| **NOVO** `036e92041c20` | 11-29 21:47 | LIMPO |  | nvidia-fork/pr/3225 | XG: every tail mip names its position, 3D tail mips are placed by it, element offsets count from the plane |
| **NOVO** `f6e4db64ad79` | 11-29 21:12 | LIMPO |  | nvidia-fork/pr/1674 | tests: add inactive-lane POPS wait regression |
| **NOVO** `41f241a876e8` | 11-29 20:07 | LIMPO |  | nvidia-fork/pr/2076 | Shaders: the divergent quad-read test checks broadcasts in full-lane blocks too |
| **NOVO** `ad0f10488505` | 11-29 17:29 | LIMPO |  | nvidia-fork/pr/1727 | Frame generation without interface tags in HDR, where the game's planes fit none |
| **NOVO** `1091a75bb1ca` | 11-29 16:14 | LIMPO |  | nvidia-fork/pr/2632 | Test display-plane view selection in default builds |
| **NOVO** `7d78d439dada` | 11-29 16:10 | LIMPO |  | nvidia-fork/pr/2646 | Compose test: an sRGB BGRX plane gets the plain UNORM view, as every sRGB plane does since 95f6ef0f |
| **NOVO** `15aa188b1b32` | 11-28 21:02 | LIMPO |  | nvidia-fork/pr/1929 | Test: "some lane is left" as a number on a host of 32-lane waves |
| **NOVO** `d45c8a690373` | 12-01 02:29 | CONFLITO (font.rs) |  | nvidia-fork/pr/2244 | fix(ui): draw supplementary-plane characters as UTF-16 pairs |
| **NOVO** `628f25ded634` | 11-30 21:47 | CONFLITO (lower.rs) |  | nvidia-fork/pr/3917 | Shaders: a wave32 console's mask operations keep their bits outside a partial group too |
| **NOVO** `48f5596435dd` | 11-30 20:50 | CONFLITO (lower.rs) |  | nvidia-fork/pr/4399 | Shaders: SCC of a lane mask operation counts the console's bits outside a partial group |
| **NOVO** `dc99f73adcb4` | 11-30 16:05 | CONFLITO (AGENTS.md,HIPOTESES.md,STATE.md) |  | tropabxd/workspace-docs | Workspace 30/11 16:10: METODOLOGIA (pedido do jogador) - remote nvidia-fork configurado no repo VIctory (o fetch --all do passo 1 agora busca o main do fork e as cabecas de todos os PRs; os 12 branches locais antigos nvidia-fork/* renomeados para fork-snap-2911/*), tools/defaults_audit.py (padrao que virou no codigo, o ponto cego do diff de variaveis), regras 28-30 no AGENTS.md (cherry-picks em vez de merge; auditoria de padroes; arvore nova so mede quente); O MAR: VICTORY_WATER_LIGHT=1 no ambiente da C12 (o main deixa a luz da agua de fora por padrao em 32 lanes; RT estava ligado - provado no log); H44-H47 na fila com o mapa termo a termo (a regressao C12 x C11 e' a copia de volta: 3,9 -> 11,9 -> 28,8 ms) |
| **NOVO** `f83f1cf2a8ba` | 11-30 15:39 | CONFLITO (shader_cache.rs) |  | nvidia-fork/pr/4068 | Shaders: the console's two nested waterfalls over a per-lane texture and sampler offset are proven by their shape (VICTORY_WATERFALL_NESTED, on) |
| **NOVO** `7ee7e0f33e64` | 11-30 15:32 | CONFLITO (mod.rs) |  | nvidia-fork/pr/2261 | shader: skip pre-widen wave64 folding for curated wide_by_default kernels |
| **NOVO** `7161b62ca9d3` | 11-30 12:19 | CONFLITO (folded_tests.rs,lower.rs) |  | nvidia-fork/pr/3917 | Shaders: a lane mask read as a number keeps the console's bits for the lanes outside a partial group |
| **NOVO** `9794135bae88` | 11-30 11:28 | CONFLITO (wave64_tests.rs) |  | nvidia-fork/pr/3852 | Probe Wave32 support before shader readback tests |
| **NOVO** `b6427b380996` | 11-30 10:21 | CONFLITO (pipeline.rs,host.rs,host.rs) |  | nvidia-fork/pr/3852 | Translate voxelization geometry shaders and recover Wave32 masks |
| **NOVO** `a48d4df05811` | 11-30 05:52 | CONFLITO (streamline.rs) |  | nvidia-fork/pr/3743 | DLSS: upscaling's constants name the nearer plane as the near one, as frame generation's do |
| **NOVO** `f5031e25b1bf` | 11-30 02:25 | CONFLITO (bcpack.rs) |  | nvidia-fork/pr/3798 | BCPack: lanes_strip rounds with AVX-512 |
| **NOVO** `5821118cfdad` | 11-30 02:22 | CONFLITO (folded_tests.rs,fold.rs) |  | nvidia-fork/pr/2261 | shader: cap pre-widen wave64 folding at 255 host VGPRs and respect wide_fallback_skipped |
| **NOVO** `d2d0ac1a5588` | 11-29 22:55 | CONFLITO (translate.rs) |  | nvidia-fork/pr/3336 | Shaders: VICTORY_WAVE_VERIFY=check, a report-only checker for wave64 group barriers |
| **NOVO** `d3fba81ebc70` | 11-29 20:54 | CONFLITO (lower.rs,mod.rs) |  | nvidia-fork/pr/3509 | Translate BVH compute shaders for wave32 |
| **NOVO** `901ef475f755` | 11-29 19:38 | CONFLITO (findings.md,play-foxhound.ps1) |  | nvidia-fork/pr/3411 | Launcher: wave64 folding first, BVH_MISS and NAN_SCRUB as victory play |
| **NOVO** `802edaca40c1` | 11-29 19:13 | CONFLITO (shadow.rs) |  | nvidia-fork/pr/3508 | Stress harness for preparing on more than one thread: two lanes refresh overlapping copies while title threads write |
| **NOVO** `b2b09b56ed75` | 11-29 17:15 | CONFLITO (lower.rs,analysis.rs,mod.rs) |  | nvidia-fork/pr/2001 | Adapt paired Wave64 to the upstream analysis refactor |
| **NOVO** `36014e1c75a2` | 11-29 16:48 | CONFLITO (paired.rs) |  | nvidia-fork/pr/2001 | Fix paired console-lane caching across Wave64 halves |
| **NOVO** `072edf6f2fbe` | 11-29 16:48 | CONFLITO (shader_cache.rs,lower.rs,tests.rs) |  | nvidia-fork/pr/2001 | Add rebased paired Wave64 fallback for 32-lane hosts |
| **NOVO** `83b43258637f` | 11-29 16:42 | CONFLITO (lower.rs,mod.rs) |  | nvidia-fork/pr/479 | Shaders: a wave64 program a first-lane read would leave untranslated reads it per host wave |
| **NOVO** `a910692da3a5` | 11-29 16:41 | CONFLITO (lower.rs) |  | nvidia-fork/pr/479 | Revert "Shaders: a first-lane read does not size the wave again (main lowers it in halves)" |
| **NOVO** `acb18301a51a` | 11-29 16:33 | CONFLITO (lower.rs) |  | nvidia-fork/pr/479 | Shaders: a first-lane read does not size the wave again (main lowers it in halves) |
| **NOVO** `97e71097fe81` | 11-29 13:36 | CONFLITO (lower.rs,wave64_tests.rs) |  | nvidia-fork/pr/3081 | Verify tight-LDS wave allocation and retain console lane numbering |
| **NOVO** `8586bbfd28ee` | 11-29 13:29 | CONFLITO (lower.rs) |  | nvidia-fork/pr/3081 | Shaders: CS_CollectTriangles(_Meshlets) on 32-lane hosts (local waves with LDS atomics, no room past a full LDS) |
| **NOVO** `5055c4014996` | 11-29 12:40 | CONFLITO (list.rs) |  | nvidia-fork/pr/2049 | fix(gpu): mirror UAV barriers onto depth-plane twin resource |

(+240 nao listados; todos em `runs\state\upstream-backlog.json`)

## Issues e PRs atualizados desde 30/11 14:00 (Marvisak/VIctory)

Atualizados: 21 (limite de 100 por chamada). Relevantes para os nossos sintomas: 2.

| # | tipo | estado | atualizado (UTC) | titulo |
|---|---|---|---|---|
| [#3912](https://github.com/Marvisak/VIctory/issues/3912) | issue | open | 30/11 20:04 | Game crashes to black screen after audio starts – GPU device removed (0x887A0006) |
| [#3910](https://github.com/Marvisak/VIctory/pull/3910) | PR | open | 30/11 19:41 | Fix GPU resource views and NVIDIA shader tests |

