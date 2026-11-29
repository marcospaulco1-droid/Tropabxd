# UPSTREAM: o que existe nos repositorios e falta na nossa arvore

Gerado por `upstream.ps1` em 29/11/2026 00:03:46. Nao editar a mao.
Fetch incompleto. A contagem abaixo usa as referencias disponiveis no repositorio local.
Branches remotos: 438 | alterados desde 28/11 19:09: 0 | novos: 4.
Backlog: 2899 commits fora de `local/coolfox-water-transmission@d49968289e79` (um por assunto), 901 em categorias nossas, 240 NOVOS.

- **aplica**: cherry-pick a seco sobre a nossa arvore. LIMPO = entra sozinho; CONFLITO = depende de outros commits do mesmo fork.
- **T**: o mesmo assunto ja esta em `r4tedx/integration/testers` (arvore candidata `-Tree testers` do pipeline).
- Adotar algo daqui = uma hipotese em `docs\HIPOTESES.md` + uma run do `pipeline.ps1`. Nunca merge direto.

## Nossos draws descartados por motivo (run 20261128-235259) x commits que citam o motivo

(sem run analisada)

## FPS (copias de memoria na CPU) (338; LIMPO: 36; NOVOS: 39)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `225cba4e6b4c` | 11-28 21:59 | LIMPO |  | nvidia-fork/main | perf(shadow): batch card.dirty in merge_under_writes and binary-search skip in land_card |
| **NOVO** `3cf71f5b41c2` | 11-28 16:21 | LIMPO |  | nvidia-fork/main | BVH trace: a summary every 600 frames of copies made from stale sizes and copies landing on others |
| **NOVO** `cfa18bfbbe97` | 11-28 15:59 | LIMPO |  | nvidia-fork/main | GPU: small unordered-access textures get their host copies with their views (the terrain's page table) |
| **NOVO** `2396eda77992` | 11-28 15:50 | LIMPO |  | nvidia-fork/main | perf(gpu): lock-free has_pending fast path in Shadow::nothing_new and writes_pending |
| **NOVO** `9b1cb4585f27` | 11-28 14:59 | LIMPO |  | nvidia-fork/main | Shaders: recover a wave64 mask restored from split scalar copies |
| **NOVO** `1788f1117cd7` | 11-28 06:32 | LIMPO |  | nvidia-fork/main | fix(gpu): builder compacted sizes reach the title's copies (VICTORY_BVH_SIZE_COPY=1, off by default) |
| **NOVO** `c73b6c843183` | 11-28 05:13 | LIMPO |  | nvidia-fork/main | Add files via upload |
| **NOVO** `7ab985d04700` | 11-28 01:30 | LIMPO |  | nvidia-fork/main | A submission's refreshes go to the kept threads several at a time (VICTORY_WIDE_CHUNK=<n>, 1 by default: as before) |
| **NOVO** `afa134394d2c` | 11-27 23:36 | LIMPO |  | nvidia-fork/main | Add optional scene-only gray shadow lift before interface composition |
| **NOVO** `3055afdc7240` | 11-27 22:38 | LIMPO |  | nvidia-fork/main | Write watch: a submission's askings hold only the pages they ask about |
| **NOVO** `260e4461621a` | 11-27 19:48 | LIMPO |  | nvidia-fork/main | shadow: the same AVX2 compare for the copy-back runs |
| **NOVO** `a296b0560cea` | 11-27 19:48 | LIMPO |  | nvidia-fork/main | shadow: compare the refresh's pages with the AVX2 routine that already existed |
| **NOVO** `c7651d1ce2e4` | 11-27 19:17 | LIMPO |  | nvidia-fork/main | queue: VICTORY_REMAP_SYNC=1 runs the queues' line before a page-mapping copy (off) |
| **NOVO** `6beaf03a56ce` | 11-27 16:22 | LIMPO |  | nvidia-fork/main | perf(gpu): pool and recycle shadow::exact() buffers with GPU quarantine |
| **NOVO** `0174844ad906` | 11-28 21:21 | CONFLITO (shadow.rs) |  | nvidia-fork/main | perf(gpu): share the shadow copy state lock |
| **NOVO** `041d0ee6b84a` | 11-28 19:42 | CONFLITO (host.rs) |  | nvidia-fork/main | gpu: parallelize send::take copies with scatter, lock-free Card::before OnceLock, and prelude/make_waiting fast paths |
| **NOVO** `a38716d97ee5` | 11-28 18:27 | CONFLITO (resource.rs) |  | nvidia-fork/main | victory-gpu: over budget, admit a first upload only into a free range that exists now |
| **NOVO** `f2a6aacc92e1` | 11-28 17:20 | CONFLITO (resource.rs) |  | nvidia-fork/main | Memory line: tell dead render-target copies from held ones (#791) |
| **NOVO** `924911fbaf49` | 11-28 16:18 | CONFLITO (host.rs) |  | nvidia-fork/main | Host lists: copy sources come from a pool; under pressure with memory to spare, keep 128 MiB of spares |
| **NOVO** `bbf92575d541` | 11-28 14:49 | CONFLITO (host.rs,panel.rs,resource.rs) |  | nvidia-fork/main | gpu: F8 and F7 let host texture copies go by hand |
| **NOVO** `6da6be57ba4d` | 11-28 11:50 | CONFLITO (host.rs) |  | nvidia-fork/main | gpu: opt in to fenced copy-queue uploads of submission snapshots |
| **NOVO** `ef87380ac02b` | 11-28 11:50 | CONFLITO (host.rs,upq.rs) |  | nvidia-fork/main | gpu: gate the upload copy queue by size |
| **NOVO** `34672adc6f16` | 11-28 11:44 | CONFLITO (host.rs,lower.rs) |  | nvidia-fork/main | Host lists: the upload pool takes and makes chunks as #1392 now keeps them |
| **NOVO** `0b8b6a1961dc` | 11-28 11:15 | CONFLITO (host.rs) |  | nvidia-fork/main | Host lists: a pooled upload chunk made fresh carries its GPU address |
| **NOVO** `fb798971fede` | 11-28 11:11 | CONFLITO (pool.rs) |  | nvidia-fork/main | Pool: the upload and shared buffers of #991 taken with #816's take_from |
| **NOVO** `0925efdf037d` | 11-28 10:05 | CONFLITO (upload.rs) |  | nvidia-fork/main | Keep ray-tracing scans inside their upload allocation |
| **NOVO** `0dd6ed89f70c` | 11-28 09:56 | CONFLITO (upload.rs) |  | nvidia-fork/main | Handle upload allocation failures without losing reservations |
| **NOVO** `44fc465c7205` | 11-28 05:40 | CONFLITO (card_steps.rs,menu.rs) |  | nvidia-fork/main | Card steps: serve constant fills behind placed copies from destination shadow (VICTORY_PLACED_FILLS) |
| **NOVO** `95509b9ae266` | 11-28 05:34 | CONFLITO (host.rs,pool.rs) |  | nvidia-fork/main | Upload and shared buffers cut from blocks, not each an allocation of its own |
| **NOVO** `e80187fd004c` | 11-27 20:03 | CONFLITO (queue.rs) |  | nvidia-fork/main | queue: flights that may write pages land before a page-mapping copy remaps them (VICTORY_LAND_BEFORE_REMAP=0 turns it off) |
| **NOVO** `c291db8006bf` | 11-27 19:02 | CONFLITO (texture.rs) |  | nvidia-fork/main | fix(gpu): skip copy-queue texture::ahead for GPU-detiled stagings |
| **NOVO** `3f6ba0116fd1` | 11-27 14:21 | CONFLITO (texture.rs) |  | nvidia-fork/main | Textures: a prelude upload checks again at submission that the host has not written the texture (confetti faces) |
| **NOVO** `af242dab13ee` | 11-27 13:55 | CONFLITO (host.rs) |  | nvidia-fork/main | perf(gpu): snapshot placed-copy constants on GPU and enable VICTORY_PLACED_ORDER by default |
| **NOVO** `4b40d5c6bc7b` | 11-27 03:27 | CONFLITO (host.rs) |  | origin/pr-3312 | GPU: copies in video memory go up and back in the submission itself |
| **NOVO** `576188a19138` | 11-27 03:27 | CONFLITO (host.rs) |  | origin/pr-3312 | GPU: marked ranges of copies in video memory are not read back whole |
| **NOVO** `0837b47ed071` | 11-27 01:04 | CONFLITO (draw.rs,host.rs,shadow.rs) |  | origin/pr-3312 | GPU: track host_changed in merge_writeback, hold RING/submitted across VRAM copy sync, and coordinate test bitmap lock |
| **NOVO** `317ea6fbf0f1` | 11-26 23:51 | CONFLITO (host.rs,shadow.rs) |  | origin/pr-3312 | GPU: queue VRAM upload after merge_writeback, serialize test copy/bitmap sync, and check device removal before readback |
| **NOVO** `7e6ee9b66b2e` | 11-26 22:12 | CONFLITO (host.rs,memory.rs,shadow.rs) |  | origin/pr-3312 | GPU: fix VRAM shadow/bitmap sync, per-list bitmaps, and copy fence reuse |
| **NOVO** `89f040a48fcf` | 11-26 18:02 | CONFLITO (host.rs,memory.rs,shadow.rs) |  | origin/pr-3312 | gpu: back shadow buffers, page tables, and dirty bitmaps in VRAM on discrete GPUs |
| `9871d6e6dd57` | 11-28 03:46 | LIMPO |  | trustno1/pr-923-upload-pool | Lists' upload buffers are kept and used again, not made for each copy |
| `2cffd2dfbae9` | 11-27 17:51 | LIMPO |  | nvidia-fork/main | fix(gpu): fence asynchronous timestamp slot reuse |
| `8e9f11d61853` | 11-27 17:29 | LIMPO |  | nvidia-fork/main | Up-copy check: what is known of copies that are gone is let go |
| `91df493ead7e` | 11-27 01:08 | LIMPO |  | nvidia-fork/main | VICTORY_PRELUDE_UPLOADS=1: title textures uploaded on the list's prelude, decided at submission after the check (off) |
| `fa88dc7c8438` | 11-26 20:00 | LIMPO |  | nvidia-fork/main | Two host queues: a plan for the title's compute queues (VICTORY_ASYNC_QUEUE=plan, off by default) |
| `50c15a145a52` | 11-26 19:14 | LIMPO |  | nvidia-fork/main | Write-combined title memory: no write-back of shader writes, one mapped copy (switches) |

(+293 nao listados; todos em `runs\state\upstream-backlog.json`)

## SHADERS QUE NAO TRADUZEM (210; LIMPO: 22; NOVOS: 15)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `43687439f220` | 11-28 14:38 | LIMPO |  | nvidia-fork/main | shader: seed POPS collision wave_id, decode f16 inline floats, and exclude root constants as bases |
| **NOVO** `dad477dba62a` | 11-27 17:47 | LIMPO |  | nvidia-fork/main | Shaders: the console's waterfall over a first-lane table offset is proven by its shape where the per-lane form cannot follow it |
| **NOVO** `e399f154c639` | 11-27 16:56 | LIMPO |  | nvidia-fork/main | Shaders: a select on a lane mask held as a number keeps the console's lanes |
| **NOVO** `00d5623c1a2e` | 11-27 05:20 | LIMPO |  | nvidia-fork/main | perf(shader): add DXIL folds, pure LICM, local/shared reuse, and barrier dedup |
| **NOVO** `6b6fa34bb0f4` | 11-29 06:27 | CONFLITO (mod.rs) |  | nvidia-fork/main | Shaders: a test of an LDS exchange inside a loop, through emit() |
| **NOVO** `9f628a0ed1ca` | 11-28 15:53 | CONFLITO (panel.rs,lds.rs) |  | nvidia-fork/main | LDS last resort off by default; WHAT LIMITS FPS says the limit and what to try |
| **NOVO** `437aa655e00d` | 11-28 15:18 | CONFLITO (host.rs,menu.rs,lds.rs) |  | nvidia-fork/main | F1: WHAT LIMITS FPS, a box at the top saying what holds the frame rate back and what helps |
| **NOVO** `5ed7ae5c846e` | 11-28 14:59 | CONFLITO (shader.rs) |  | nvidia-fork/main | Shaders: one interpolation mode per signature row |
| **NOVO** `8ed452dba4ed` | 11-28 14:42 | CONFLITO (shader_cache.rs) |  | nvidia-fork/main | Shader cache: key translations by VICTORY_LOOPS_WAVE and VICTORY_LDS_FIRST_INIT |
| **NOVO** `330273548139` | 11-28 13:44 | CONFLITO (shader_cache.rs,lds.rs,mod.rs) |  | nvidia-fork/main | Shaders: a wave64 program the LDS analysis refuses falls back to the write-only shortcut (#1435) |
| **NOVO** `3870d51b5f82` | 11-28 13:20 | CONFLITO (descriptor.rs,shadow.rs,gameinput.rs) |  | nvidia-fork/main | Fix Clippy warnings in Windows builds |
| **NOVO** `a6b511e1e632` | 11-28 12:57 | CONFLITO (make.rs) |  | nvidia-fork/main | Pipeline tests: give the shader fixtures #1407's masked fields |
| **NOVO** `2b028eadb854` | 11-27 19:08 | CONFLITO (mod.rs) |  | nvidia-fork/main | Shaders: four more 64-thread LDS programs taken wave-wide on 32-lane hosts |
| **NOVO** `759f05c1e6e4` | 11-27 12:57 | CONFLITO (lower.rs) |  | nvidia-fork/main | Shaders: hoist constant LDS accumulator initialisations behind an entry barrier |
| **NOVO** `075785eba1b5` | 11-27 08:18 | CONFLITO (shader_cache.rs,lower.rs) |  | nvidia-fork/main | shader: static Wave32 LDS alias and lane-private hazard analysis |
| `6d3ac7087364` | 11-27 17:29 | LIMPO |  | nvidia-fork/main | Docs: propose native Graphics controls alongside F1 |
| `ed252ec96202` | 11-27 01:11 | LIMPO |  | nvidia-fork/main | The submitting thread's time split on the frame line in release builds too |
| `4119d8cc203b` | 11-26 04:32 | LIMPO |  | r4tedx/play/main-781e846 | Docs: PLAY-MAIN-781E846.md, what play/main-781e846 holds, where each part comes from, what was left out and why, and its tests |
| `b68e65e08c42` | 11-26 01:36 | LIMPO |  | belobug/a-publier | Keep structured buffer slots raw on hosts without descriptor twins |
| `86dc10972a40` | 11-25 23:33 | LIMPO |  | belobug/a-publier | Renderer port 1: the title's 32-bit graphics heap used in place (VICTORY_PORT_CONSTANTS=1, off by default) |
| `7cf95bc61861` | 11-25 22:40 | LIMPO |  | r4tedx/play/main | Docs: PLAY-MAIN.md, what play/main holds, where each part comes from, its switch and its evidence |
| `c278f0d51334` | 11-25 20:50 | LIMPO |  | belobug/a-publier | Pooled textures at 64 KiB multiples unless VICTORY_POOL_SMALL=1; diagnostics: a pooled texture whose first level the card reads past its piece is said loudly; test: a placed texture holds its heap |
| `7cd3c21b5ea9` | 11-25 09:37 | LIMPO |  | klbf/beta | Input: scripted keys (VICTORY_KEYS) work in release builds too, for unattended runs |
| `5c659bdcc05b` | 11-24 23:15 | LIMPO |  | fqy | GPU: a refused graphics or mesh pipeline logs its state |
| `6f36cdf98252` | 11-24 15:06 | LIMPO |  | wbkepler | GPU: interpolate normalized rectangle vertex attributes |
| `adacc9ca66d7` | 11-24 14:18 | LIMPO |  | bittertea/fix/agility-win10-wip | Log every refused graphics PSO's description fields |
| `6aa1452a15f7` | 11-24 12:07 | LIMPO |  | r4tedx/testers/indirect-wave-dispatch | Shaders: LDS byte and half accesses |
| `ffd6d40f1d13` | 11-24 12:07 | LIMPO |  | r4tedx/testers/indirect-wave-dispatch | Shaders: halfword LDS accesses that straddle dwords |
| `8d67fa5b00eb` | 11-24 11:49 | LIMPO |  | alfycs/feat/wave64-compute-emulation | Shaders: keep the v_cvt_f16_u16/i16 test to integers f16 holds exactly |
| `ca8067df8829` | 11-24 06:14 | LIMPO | T | r4tedx/integration/testers | INTEGRATION.md: what this tester branch is, holds and leaves out |
| `0284037e045c` | 11-24 03:29 | LIMPO |  | muhammed/pr-integration-refresh | Build: thin LTO for release and diag builds |
| `c78ccf7101a9` | 11-24 01:31 | LIMPO |  | belobug | Shaders: lower sub-dword LDS reads and writes |
| `808e9217f224` | 11-23 21:22 | LIMPO | T | belobug | Shaders: a native program's root parameters must sit in its SGPRs |
| `9b712a6ab2f4` | 11-27 17:51 | CONFLITO (main.rs,play.rs,texture.rs) |  | nvidia-fork/main | CI green again: clippy clean in both builds, budget tests follow VICTORY_INDIRECT_REST |
| `4e533e79ee1a` | 11-27 17:29 | CONFLITO (lower.rs) |  | nvidia-fork/main | Shaders: VICTORY_WAVE_WHY=1 tells a translation's LDS past the host's 32 KiB |
| `ea7f1fe34dc1` | 11-27 11:27 | CONFLITO (mod.rs,sampler.rs,resource.rs) |  | lakshya/feature/policy-resolve-trailing-dotdot | Shaders, GPU: clamp static sampler LOD bias, protect CS system SGPRs, and reject unmodeled packed16 modifiers (#3043, #3038, #3032) |
| `2ad55e65b383` | 11-27 01:03 | CONFLITO (host.rs) |  | nvidia-fork/main | Texture queue: notes that change nothing leave its lock alone (marks of what it holds) |
| `fee2c23cc441` | 11-26 23:33 | CONFLITO (compose.rs) |  | wasler/v6-fast | GPU: revert 17b1c9a compose/read_backs startup hang; keep verified 09274ab RCAS + tuned shadow thresholds |
| `17b1c9aac39a` | 11-26 22:53 | CONFLITO (compose.rs,shadow.rs) |  | wasler/v6-fast | GPU: parallelize disjoint texback::land in read_backs, add FXAA-lite before RCAS in compose pass, tune shadow copy thresholds |
| `a918163849d5` | 11-26 22:39 | CONFLITO (lds_regions.rs,lower.rs,wave64_after_loop.rs) |  | fxceless | Shared-memory slots that every write sets to one constant and every atomic treats as its identity are set by every thread at the start, behind a group barrier (gfx48; the water tiles' min/max start values the corner thread skipped when it returned early; VICTORY_LDS_INIT_HOIST=0 off) |
| `e3307c7727a6` | 11-26 22:39 | CONFLITO (bitcode.rs,paired.rs,paired_fp32.rs) |  | fxceless | Water programs in paired form: their wave64 sums replayed exactly (gfx48: unseen partial sums, exact FP64 constant sums as count x term), paired FP32 programs written without fast-math flags; MODE gate: only the 64/16-bit fields (bits 2-3, 6-7) pass |
| `89cfae291b39` | 11-26 19:24 | CONFLITO (lower.rs) |  | nvidia-fork/main | Console waves' meetings: cheaper, fewer, and none where LDS order does not count |
| `c005a245f073` | 11-26 18:07 | CONFLITO (lower.rs) |  | fxceless | A lane-branch region that only raises an LDS flag runs as two host waves (after DrTardis1963 1b5c3a1e; VICTORY_LDS_FLAGS=0: off) |
| `bf8e8473a311` | 11-26 10:25 | CONFLITO (media.rs,lower.rs,valu_tests.rs) |  | lakshya/feature/policy-resolve-trailing-dotdot | Shaders, HLE: fold waterfall loop SCC after loop and translate \??\ NT paths in media (#3016, #3030) |
| `e2d3cfd50715` | 11-26 09:40 | CONFLITO (lower.rs,split_tests.rs) |  | r4tedx/shader/console-flow-lds | Shaders: keep LDS and sections in halves out of programs reaching title memory |

(+165 nao listados; todos em `runs\state\upstream-backlog.json`)

## MATERIAIS / ILUMINACAO (61; LIMPO: 3; NOVOS: 5)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `e0e6f6e265b6` | 11-28 06:36 | LIMPO |  | nvidia-fork/main | Indirect light stand-in: VICTORY_AMBIENT_ASIDE=1 makes its passes on a thread of ours and leaves them out until made, so a list thread never waits in the driver cache with the frame behind it |
| **NOVO** `a642251fe335` | 11-28 12:35 | CONFLITO (menu.rs) |  | nvidia-fork/main | F1 menu: the ray tracing item is called RAY TRACING |
| **NOVO** `76a0bb336410` | 11-28 12:03 | CONFLITO (panel.rs,streamline.rs) |  | nvidia-fork/main | F3 panel: FPS first, then console, build, picture sizes, DLSS, frame gen, ray tracing |
| **NOVO** `bc34ae72a901` | 11-28 11:20 | CONFLITO (shadow.rs) |  | nvidia-fork/main | victory-gpu: ray-tracing arenas on the card count against their own most, not the windows' 1024 MB |
| **NOVO** `0925efdf037d` | 11-28 10:05 | CONFLITO (upload.rs) |  | nvidia-fork/main | Keep ray-tracing scans inside their upload allocation |
| `f2b8c8523c22` | 11-25 19:27 | LIMPO |  | fqy | Quad reads in pixel shaders reach helper lanes (ported from Belobug 03629f3): lines along triangle edges on car paint, glass and skin |
| `de7ea8ed69a3` | 11-24 23:45 | LIMPO |  | vitoriabr | gpu: make Pending::shaders visible to the ray-tracing builder log |
| `afdf243767cb` | 11-28 16:20 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: wide merge did not speed ray tracing; the GPU stays idle |
| `daf6372fc57c` | 11-28 16:15 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: close the PSO-priority ray-tracing run at 1.7 fps |
| `287d18f429c5` | 11-28 16:13 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: hand off the open ray-tracing cutscene run |
| `7b6b7674ae38` | 11-28 16:02 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: texture slowness with ray tracing is residency and PSO, not the upload pass |
| `a1752c5e2e7e` | 11-28 16:00 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: note the isolated ray-tracing run is in progress |
| `368967f8fea2` | 11-28 08:25 | CONFLITO (README.md,play.rs,texture.rs) |  | fxceless | The run-403 build with the water fixed: VIctory-NVIDIA 959dcaf, ray tracing on by default, the water's own light on |
| `de57b010d8f3` | 11-27 22:50 | CONFLITO (README.md,draw.rs,lib.rs) |  | fxceless | Ray guide: the card's ray-tracing hardware finds candidates for the title's walkers (VICTORY_RAY_GUIDE, off unless set) |
| `800dada3370c` | 11-27 17:51 | CONFLITO (findings.md) |  | nvidia-fork/main | docs: what was learned on an RTX 5080, with and without the title's ray tracing |
| `3e573d2556ad` | 11-27 11:01 | CONFLITO (README.md,memory.rs) |  | fxceless | Ray tracing: pages for the ray programs are a recycled budget, not a limit for the run |
| `9195780019bc` | 11-27 10:48 | CONFLITO (README.md) |  | fxceless | Ray tracing on by default |
| `a07677654e24` | 11-27 10:43 | CONFLITO (play.rs) |  | fxceless | Ray-tracing branch: the lock stall fix is on by default here (VICTORY_DYNAMIC_WAIT=1) |
| `52dfd12ea1f2` | 11-27 10:42 | CONFLITO (README.md,host.rs,host.rs) |  | fxceless | Ray-tracing fixes and a lock stall fix; README says where ray tracing is |
| `bd6fbce42601` | 11-27 10:07 | CONFLITO (play.rs,memory.rs) |  | fxceless | Ray-tracing build (work in progress): the title's own ray tracing on by default |
| `9a9091d180f0` | 11-27 00:28 | CONFLITO (README.md,draw.rs,memory.rs) |  | fxceless | Ray tracing runs: the structure builder no longer stalls the title; rays see the structures |
| `4966cd671b99` | 11-26 22:39 | CONFLITO (pipeline.rs,intersect.rs) |  | fxceless | The ray-tracing structure builder runs by default (VICTORY_BVH_BUILDER=0 off); ray node tests answer no hit only while it is off |
| `63957271cdd1` | 11-26 17:56 | CONFLITO (README.md,host.rs,draw.rs) |  | nvidia-fork/main | CGBJ's renderer, DLSS, an F1 settings menu, frame generation, ray tracing switch |
| `f6a09d3ba4ca` | 11-26 03:31 | CONFLITO (README.md,host.rs,draw.rs) |  | fxceless | The texture pass on its own thread measured (+40 % world frames at the boat); legacy multiply-add as RDNA 2 runs it; 32-bit integer typed views move bits; removal and world-frame instruments; placed-slot census; skin-bake sources and reaper off by default |
| `39031cb400fb` | 11-26 01:19 | CONFLITO (README.md) |  | belobug/a-publier | README: the goal (30 fps or more without ray tracing, then higher; porting, not emulating), where it stands, the renderer patches |
| `cda127f8ef96` | 11-25 23:53 | CONFLITO (README.md) |  | fqy | README: the ray-tracing shader layer is already in this tree; the gate, not the code, is what is left |
| `c6e5edcf5133` | 11-25 23:21 | CONFLITO (lower.rs) |  | fqy | Pick 06019553: a helper lane's v_readfirstlane reads its own value |
| `545ebe9692ea` | 11-25 20:12 | CONFLITO (ambient.rs,host.rs,pipeline.rs) |  | vitoriabr | gpu: follow the sky dome for ambient light |
| `77e13a974aed` | 11-25 19:13 | CONFLITO (README.md,host.rs,draw.rs) |  | trustno1/pr-923-upload-pool | Faces move, ray tracing mostly off, intro video fix, picture fixes |
| `780fc968c717` | 11-25 17:58 | CONFLITO (library.rs,shader_cache.rs,lower.rs) |  | r4tedx/play/main | Shaders: VICTORY_IMPLICIT_SAMPLE_COMPUTE=1 lets compute samples with implicit derivatives through in halves |
| `4f62c2a5e27e` | 11-25 15:56 | CONFLITO (README.md,ambient.rs) |  | belobug | The ambient light follows the sky by default |
| `0dbaf9fd4b91` | 11-25 15:06 | CONFLITO (make.rs) |  | anyxboxx/main | GPU: compute pipelines get their own waiting time while a world loads; ray-tracing resolves left out |
| `e48eb83eb63f` | 11-25 14:23 | CONFLITO (ambient.rs,host.rs) |  | belobug | The ambient light follows the sky dome only, and holds it |
| `705a2d094da0` | 11-25 13:37 | CONFLITO (ambient.rs,host.rs,xgamesave.rs) |  | belobug | The ambient light follows the sky; a write alone does not rebuild the plan |
| `360b8557f0ca` | 11-25 13:13 | CONFLITO (lower.rs) |  | r4tedx/diag/depth-bounds-log | Shaders: a pixel's quad reads reach helper lanes everywhere, not only after a discard |
| `d0af132b6a1b` | 11-25 12:10 | CONFLITO (ambient.rs,draw.rs,lib.rs) |  | vitoriabr | gpu: port depth-shaded ambient light fallback from Belobug (GPL-3.0) |
| `ed40ef560dce` | 11-25 11:27 | CONFLITO (draw.rs,pipeline.rs) |  | r4tedx/diag/depth-bounds-log | Revert "GPU: drop the ray-tracing structure builder's dispatches unless VICTORY_BVH_BUILDER=1" |
| `4297bb9877ab` | 11-25 11:07 | CONFLITO (host.rs,texture.rs) |  | origin/pr-2341 | GPU: refresh a texture alias after its source is written again |
| `62aec626e198` | 11-25 10:59 | CONFLITO (pipeline.rs) |  | r4tedx/diag/depth-bounds-log | GPU: drop the ray-tracing structure builder's dispatches unless VICTORY_BVH_BUILDER=1 |
| `44dcd4371cc4` | 11-25 10:13 | CONFLITO (ambient.rs,draw.rs,host.rs) |  | belobug | Reflections held to the ambient light; copies and retired objects outlive the lists that name them |
| `015af288f363` | 11-25 09:38 | CONFLITO (draw.rs,indirect.rs,mod.rs) |  | klbf/beta | Dispatches: one of more than 65,535 groups in x runs in two parts (from myokex/victory-amd 4436f8f and 892d259): the console runs any number of groups in one dimension (the title's final gather of indirect light: 115,200, 8 for each 16x16 tile of 2560x1440), the host at most 65,535, and clamped to that the tiles at the bottom of the screen kept what they showed before. A compute program that reads its group number in x alone (and has room among its user data) adds a dword the host sets, the number of its first group (USER_GROUP_BASE, 0 but between parts); a direct dispatch of such a program runs in parts of 65,535 groups with the base set before each, and an indirect one has the clamp write two records of at most 65,535 groups each, run one after the other. The GPU test of glc heap UAVs gives the base 0 |
| `f870d806888f` | 11-25 08:56 | CONFLITO (README.md) |  | belobug | README: pull requests #45 and #18 merged, the ambient light's shading and tuning, what the hours of the day need, the ray passes' state |
| `cd9f78ce010d` | 11-25 08:56 | CONFLITO (ambient.rs,draw.rs) |  | belobug | Ambient light: shaded in creases and under objects from the scene's depth (VICTORY_AMBIENT_SHADE), tuned live from the ambient file |
| `d71f197957da` | 11-25 08:51 | CONFLITO (Setup-DexNomRuntime.ps1,play_launcher.rs) |  | dexnom | Add an opt-in Windows shortcut for experimental ray tracing |
| `1aade1fe2a63` | 11-25 07:40 | CONFLITO (mod.rs) |  | origin/pr-439 | Shaders: a compute sample with implicit derivatives stops the console flow in halves |

(+16 nao listados; todos em `runs\state\upstream-backlog.json`)

## TRAVA DA GPU (submissao que nao termina) (83; LIMPO: 5; NOVOS: 7)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `6b6fa34bb0f4` | 11-29 06:27 | CONFLITO (mod.rs) |  | nvidia-fork/main | Shaders: a test of an LDS exchange inside a loop, through emit() |
| **NOVO** `aec5c860536a` | 11-28 15:15 | CONFLITO (host.rs) |  | nvidia-fork/main | Discard whole-texture fingerprints when residency changes |
| **NOVO** `1a81b7225631` | 11-28 11:28 | CONFLITO (lower.rs) |  | nvidia-fork/main | Shaders: preserve FP16 rounding changes in whole-wave sections |
| **NOVO** `63d8873c27b4` | 11-27 21:33 | CONFLITO (host.rs,list.rs) |  | nvidia-fork/main | Arc: a rest pipeline in place of a mesh pipeline before other work |
| **NOVO** `e29d2c03b44d` | 11-27 18:48 | CONFLITO (play-foxhound.ps1) |  | nvidia-fork/main | fix(scripts): resolve -Exe and DLSS folders before the launcher changes folder |
| **NOVO** `0837b47ed071` | 11-27 01:04 | CONFLITO (draw.rs,host.rs,shadow.rs) |  | origin/pr-3312 | GPU: track host_changed in merge_writeback, hold RING/submitted across VRAM copy sync, and coordinate test bitmap lock |
| **NOVO** `317ea6fbf0f1` | 11-26 23:51 | CONFLITO (host.rs,shadow.rs) |  | origin/pr-3312 | GPU: queue VRAM upload after merge_writeback, serialize test copy/bitmap sync, and check device removal before readback |
| `6d48a4322668` | 11-25 18:09 | LIMPO |  | wasler/fxceless-test | Loader: port watchdog and resolution hooks from vitutu1 |
| `afd84de12f08` | 11-25 15:43 | LIMPO |  | trustno1/pr-923-upload-pool | Loader: render scale, own upscaler and watchdog title patches |
| `5c659bdcc05b` | 11-24 23:15 | LIMPO |  | fqy | GPU: a refused graphics or mesh pipeline logs its state |
| `e9f68f8e41a4` | 11-24 22:39 | LIMPO |  | bittertea/try/wave64 | Shaders: wave64 mesh code counts lanes the host's way on 32-lane hosts |
| `d2c93fac49c2` | 11-24 11:36 | LIMPO | T | r4tedx/diag/depth-bounds-log | Loader: opt-in VICTORY_NO_WATCHDOG hook for the title's watchdog (build 1.0.2.1) |
| `1a7c3120546d` | 11-27 20:24 | CONFLITO (README.md,250-2611272013.zip",216.txt") |  | fqy | package: add Φ«╛τ╜«µ╕╕µêÅΦ╖»σ╛ä.cmd + _game-path.cmd (single place to change game dir), README how-to |
| `2ad55e65b383` | 11-27 01:03 | CONFLITO (host.rs) |  | nvidia-fork/main | Texture queue: notes that change nothing leave its lock alone (marks of what it holds) |
| `fee2c23cc441` | 11-26 23:33 | CONFLITO (compose.rs) |  | wasler/v6-fast | GPU: revert 17b1c9a compose/read_backs startup hang; keep verified 09274ab RCAS + tuned shadow thresholds |
| `3221ac428967` | 11-26 20:11 | CONFLITO (host.rs,shadow.rs) |  | fxceless | VICTORY_MASKED_PATCH (off, alt; fps47): a page with more changed runs than the merge cap is patched on the card by byte masks after the flights instead of settling |
| `04f1f2f548fe` | 11-26 12:11 | CONFLITO (pipeline.rs) |  | r4tedx/cool/play-1 | GPU: on hosts without 64-lane waves VICTORY_BVH_BUILDER=1 changes nothing |
| `9d723e88a6bf` | 11-26 04:33 | CONFLITO (host.rs,watch.rs) |  | belobug/a-publier | Renderer port 6 (VICTORY_PORT_GUARD=1, off by default): the guards' lock shared by faults and refreshes, a block's claim held while its state changes; view memory not asked of the kernel |
| `7cf7924a1d3e` | 11-26 03:49 | CONFLITO (README.md,draw.rs,host.rs) |  | r4tedx/diag/loop-cuts-breadcrumbs | Shaders, GPU: VICTORY_LOOP_CUTS=1 counts the lanes translated loops leave at the loop limit |
| `bc0685f8b3b1` | 11-26 03:33 | CONFLITO (watch.rs) |  | r4tedx/play/main-13f91ca | GPU: a page whose other mapping is being written unseen stays changed; marks come before opening |
| `3c40fbf66698` | 11-26 00:34 | CONFLITO (host.rs,lower.rs,wave64_tests.rs) |  | alfycs/feat/wave64-compute-emulation | Shaders: exclude whole-wave sections from Wave32 LDS exchange scratch and verify 64-thread float reduction |
| `bba19981021b` | 11-25 23:58 | CONFLITO (host.rs,memory.rs,shadow.rs) |  | r4tedx/mem/stale-check | GPU diagnostics: sample pages the watch calls unchanged against title memory |
| `08f8a1b7e509` | 11-25 23:32 | CONFLITO (shadow.rs) |  | anyxboxx/main | perf: VICTORY_COPY_COALESCE=<bytes> joins changed runs a few bytes apart before upload |
| `136e39d09a14` | 11-25 22:57 | CONFLITO (watch.rs) |  | alfycs/feat/wave64-compute-emulation | GPU: a page whose alias cannot be guarded stays changed (#2455) |
| `6aed07804d0f` | 11-25 22:50 | CONFLITO (host.rs) |  | fxceless | Card copies: the send-and-hash list can record its copies, one state change and its hash passes in three steps (VICTORY_CARD_SYNC_BATCH=1/alt, off by default) |
| `bc6ee68ea170` | 11-25 21:52 | CONFLITO (shadow.rs) |  | fxceless | Lookup cache: each table change is counted on the right side of the change (fork pull request #1245, by hand) |
| `f6720d9ffd36` | 11-25 20:57 | CONFLITO (README.md) |  | fqy | README: where every part of the code lives, and what the change of runs joining paid |
| `3e723eac9b6c` | 11-25 20:51 | CONFLITO (shadow.rs,lower.rs,lib.rs) |  | fqy | Categorise: the lowering pass's helpers, its packing and its tests leave the one file; runs of change join over small gaps |
| `f9fdf19a6bd3` | 11-25 19:47 | CONFLITO (host.rs) |  | fxceless | The removal report says the runtime's own class of the removal: hung, fault, page fault or unknown (fork PR #1214, the host.rs hunk) |
| `08261fdcb0e1` | 11-25 19:36 | CONFLITO (pinned.rs) |  | r4tedx/repro/3102-findings | GPU: a pin is held until its release returns, and a change elsewhere waits for it |
| `41503673b030` | 11-25 19:20 | CONFLITO (bindless.rs,texture.rs) |  | r4tedx/play/layer4-texture-prep | GPU: a texture re-detiles only the subresources whose pages changed (port of upstream cc5f9612) |
| `8ca7c6d2f9bd` | 11-25 19:09 | CONFLITO (lib.rs,xmem.rs) |  | r4tedx/repro/3102-findings | HLE, GPU: title memory held in place is let go before the title or the runtime changes it |
| `dc4c0fcd71bd` | 11-25 18:51 | CONFLITO (README.md) |  | fxceless | README: the changes of this round (constant view cap, fills in place, step index, light refresh, instruments) and what was ruled out for the card loss |
| `b9011c921ce4` | 11-25 18:50 | CONFLITO (host.rs) |  | fxceless | At a device removal: the process's, the PC's and the card's memory at that moment; a line a second with the card's peak use; what Present answers |
| `6d20eed6ae8a` | 11-25 18:02 | CONFLITO (host.rs,lib.rs,shadow.rs) |  | fxceless | The 64-thread hash of pull request #1014 made opt-in (VICTORY_CARD_HASH_WIDE=1); changed card copies from a list (VICTORY_CARD_CHANGED_LIST); notes about unmapped blocks kept until told (VICTORY_ABSENT_MS=told) |
| `15ab94edb006` | 11-25 18:02 | CONFLITO (descriptor.rs) |  | belobug/a-publier | Heap records copied as bytes: a changed page's records read where they are, each once, and compared as read with AVX2 (VICTORY_SYNC_IN_PLACE, safecopy::changed) |
| `f0be93207c53` | 11-25 17:08 | CONFLITO (copystat.rs,shadow.rs) |  | r4tedx/perf/copy-back-spans | GPU: copy-backs write exactly the runs the shaders changed |
| `9ceb7e723349` | 11-25 16:56 | CONFLITO (host.rs,indirect.rs,shadow.rs) |  | vitoriabr | gpu: merge title bytes changed under in-flight shader writes on the card (no settle for them, frame ~10 % shorter) (#37) |
| `934da01b6169` | 11-25 16:42 | CONFLITO (frame_bench.rs) |  | r4tedx/gpu/prepare-bench | GPU tests: the preparing benchmark also merges a few changed bytes on copy-back |
| `c36971b21377` | 11-25 16:09 | CONFLITO (README.md,host.rs,shadow.rs) |  | fxceless | Small buffers' copies in the card's memory (VICTORY_CARD_BUFFERS_MIN_KB), changed_runs by masks, scalar buffer loads four dwords a call (VICTORY_SHADER_OPT bit 64), a measuring step for the copy-back (VICTORY_BACK_READS) |
| `10e87106c2ad` | 11-25 15:48 | CONFLITO (README.md) |  | trustno1/pr-923-upload-pool | README: what this fork changes and how it gets its frame rate, at the top |
| `595f77c9ba8d` | 11-25 15:36 | CONFLITO (shader.rs) |  | r4tedx/diag/depth-bounds-log | Shaders: vertex, geometry and mesh shaders that mark heap use declare UAVs at every stage |
| `0f62998d4ade` | 11-25 15:06 | CONFLITO (l8ww.rs,watch.rs) |  | anyxboxx/main | GPU: guards change protections a run of blocks at a time, cut at view edges |
| `b6e75cf03d83` | 11-25 14:06 | CONFLITO (shadow.rs) |  | wbkepler | GPU: marked-page copy-backs skip work that changes nothing |
| `33649b6cea50` | 11-25 12:06 | CONFLITO (INTEGRATION.md) |  | r4tedx/integration/testers-main | INTEGRATION.md: #1763 in; boot device removal on NVIDIA gone in game, 0 programs lost |

(+38 nao listados; todos em `runs\state\upstream-backlog.json`)

## TELA PRETA (imagem nao chega ao present) (91; LIMPO: 11; NOVOS: 11)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `3826f89f3304` | 11-28 10:08 | LIMPO |  | nvidia-fork/main | GPU: retain immutable SRVs for each depth-plane twin |
| **NOVO** `ba360f5f292d` | 11-27 10:12 | LIMPO |  | nvidia-fork/main | Series S without DLSS: the title keeps its own upscaler, not FSR 4 (28.5 -> 30.9 fps in the prologue's cell) |
| **NOVO** `374806cadfb8` | 11-28 18:50 | CONFLITO (streamline.rs,dlss.md) |  | nvidia-fork/main | DLSS: an upscaling recorded past the card's memory budget is not a failure (#788) |
| **NOVO** `9e61270f5756` | 11-28 16:03 | CONFLITO (streamline.rs) |  | nvidia-fork/main | Frame generation: an upscaled 3D scene opens the movie gate (#1579) |
| **NOVO** `c9c53541c2d0` | 11-28 11:56 | CONFLITO (host.rs,resource.rs) |  | nvidia-fork/main | Fix green/black textures on 8 GB GPUs (target reserve settle, slot eviction, neutral stand-in) |
| **NOVO** `0c0d466238f5` | 11-28 01:16 | CONFLITO (native_1440p.rs,run.rs) |  | nvidia-fork/main | 1440p output: Series S's output settings in the title's own settings (map icons 1.5x out) |
| **NOVO** `3f4c5bc86994` | 11-28 00:53 | CONFLITO (streamline.rs) |  | nvidia-fork/main | DLSS: keep upscaling when a driver override shrinks the optimal render size |
| **NOVO** `fca62ba6d0eb` | 11-28 00:10 | CONFLITO (windows-memory.md) |  | nvidia-fork/main | The render-target reserve on a 4 GB card, and the two causes of a black cutscene |
| **NOVO** `94d902803e6a` | 11-27 20:37 | CONFLITO (dlss.md) |  | nvidia-fork/main | Document DLSS black-screen troubleshooting |
| **NOVO** `01e35e4850ca` | 11-27 19:40 | CONFLITO (native_1440p.rs) |  | nvidia-fork/main | 1440p output: scale the UI like Series S does (menus and HUD 1.5x too large) |
| **NOVO** `e29d2c03b44d` | 11-27 18:48 | CONFLITO (play-foxhound.ps1) |  | nvidia-fork/main | fix(scripts): resolve -Exe and DLSS folders before the launcher changes folder |
| `3f054e46778d` | 11-27 17:51 | LIMPO |  | nvidia-fork/main | fix(gpu): present to the title's window, not a pseudoconsole's 0x0 window |
| `5105949d0a8b` | 11-26 19:33 | LIMPO |  | wasler/v6-fast | perf(gpu): port flamingo mirror_unmarked and fxceless page_writes black-face fix |
| `9a791323ba32` | 11-26 15:46 | LIMPO |  | trustno1/pr-923-upload-pool | 1440p output for the Series X retail image (from DexNom's fork) |
| `8699d96a2371` | 11-25 23:31 | LIMPO |  | belobug/a-publier | GPU: count a frame after the swap chain accepts the present |
| `afd84de12f08` | 11-25 15:43 | LIMPO |  | trustno1/pr-923-upload-pool | Loader: render scale, own upscaler and watchdog title patches |
| `39185a22d722` | 11-25 05:28 | LIMPO |  | fqy | gfx10: resolve the opcode name once, at decode time (ported from upstream 9e5c130, translation -4..-8%) |
| `d214807a3a34` | 11-24 22:22 | LIMPO |  | fqy | GPU: 16-bit float RGBA stands in for R9G9B9E5 render targets |
| `97c8783f4a26` | 11-24 17:26 | LIMPO |  | wbkepler | GPU: keep A8_UNORM out of the R8 typeless family |
| `7ecc6209b8b3` | 11-23 21:01 | LIMPO |  | muhammed/pr-integration | README: the first screen stays black for a while when the game is on a hard drive |
| `1732bb2be693` | 11-28 16:09 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: RT black gap is in-process PSO priority, not a missing catalog |
| `ce221d192d92` | 11-27 21:28 | CONFLITO (README.md,250-2611272120.zip") |  | fqy | picture fixes: add VICTORY_PROBE_RAYS=1 and VICTORY_PLANE_NOW=1 (violet vegetation / purple patches) |
| `8fc22547c81a` | 11-27 18:44 | CONFLITO (play.rs,host.rs,menu.rs) |  | nvidia-fork/main | Frames shown as soon as presented, underwater shader back, warm-up restart only with frame generation |
| `bda6e597dabd` | 11-27 02:06 | CONFLITO (draw.rs) |  | nvidia-fork/main | Light stand-ins: placed texture views resolved; the stencil check reads the view's plane, not its levels |
| `d226814d9139` | 11-27 02:00 | CONFLITO (draw.rs) |  | nvidia-fork/main | Light stand-ins: never a stencil plane as the depth; a miss program's tables logged when its image or depth is not found |
| `b8aadfae24e3` | 11-27 01:03 | CONFLITO (fidelityfx.rs) |  | nvidia-fork/main | FidelityFX: said when the title's own upscaler is not made (frame generation without DLSS at 1440p) |
| `701a10487773` | 11-26 23:00 | CONFLITO (host.rs,resource.rs) |  | xvania7/fix/issue-850-typeless-view | GPU: map typeless texture views to concrete formats (fixes #850) |
| `4fcaebdb5aaa` | 11-26 22:01 | CONFLITO (streamline.rs,fidelityfx.rs) |  | nvidia-fork/main | DLSS on Series X at 1440p: the title's FSR4 context made at the shipping sizes |
| `0c64cc0b105c` | 11-26 20:37 | CONFLITO (host.rs) |  | wasler/v6-fast | fix(input): subclass actual presentation HWND in CreateSwapChainForHwnd for mouse capture |
| `24d6bbb876f9` | 11-26 20:25 | CONFLITO (run.rs,dlss.md) |  | nvidia-fork/main | VICTORY_FSR_PATH=1: the title's FidelityFX path with its own upscaling, for comparing with DLSS |
| `db0a546d05d9` | 11-26 20:03 | CONFLITO (pipeline.rs) |  | xvania7/perf/dependency-aware-pipeline-scheduler | gpu: treat pre-translated shaders as immediately resolved in DAG scheduler |
| `d154dcb15b1d` | 11-26 19:36 | CONFLITO (README.md) |  | fxceless | README: status of 2026-11-27 01:00; the CS_RaytracingResolve hash list for VICTORY_DENY_PIPELINES_FILE |
| `f9e0371a6d03` | 11-26 19:35 | CONFLITO (make.rs) |  | fxceless | VICTORY_DENY_PIPELINES_FILE: hashes from a file too (a set); for the 1,000 CS_RaytracingResolve programs, built 30-80 ms before card losses in runs 281, 318 and 359, refused by the pipeline library each time |
| `e4245f3c1b04` | 11-26 11:18 | CONFLITO (copystat.rs,descriptor.rs,host.rs) |  | fxceless | Card hashing a group of threads a piece (measured: card -10 ms a frame), 4 KiB dirty tracking, gather segments, the black-face texture fixes, shadow and translator fixes from pull requests |
| `31c91d707a20` | 11-26 09:48 | CONFLITO (capture.rs,draw.rs,host.rs) |  | lakshya/feature/policy-resolve-trailing-dotdot | GPU: live 1440p present fallback and null UAV for packed 16-bit formats (#2441, #1946) |
| `3c9cbae88317` | 11-26 09:40 | CONFLITO (draw.rs,host.rs,queue.rs) |  | xvania7/feat/present-1440p-fallback-841 | GPU: live 1440p present fallback when 4K primaries stay unwritten (#841) |
| `611184eedc4c` | 11-26 07:35 | CONFLITO (lower.rs,split_tests.rs,architecture.md) |  | r4tedx/shader/console-flow-lds | Shaders: reduce across the halves present in a partial Wave64 group |
| `ba872ae2306c` | 11-26 04:41 | CONFLITO (query.rs) |  | r4tedx/gpu/host-queries | GPU tests: a query resolve after the indirect clamp, as the clamp now works |
| `4d7185edf735` | 11-26 04:00 | CONFLITO (resolution.rs) |  | belobug/a-publier | Render scale: VICTORY_RENDER_SCALE for the title's own upscaler only; FidelityFX's as VICTORY_FFX_SCALE (not safe) |
| `e151e71fa09f` | 11-26 03:31 | CONFLITO (run.rs) |  | belobug/a-publier | Output size and render scale switches (VICTORY_OUTPUT, VICTORY_RENDER_SCALE, VICTORY_UPSCALER; off by default), byte-checked |
| `0ce46d5a30d6` | 11-26 02:06 | CONFLITO (compose.rs) |  | belobug/a-publier | Two-plane compose on by default (VICTORY_PLANES=0 turns it off): it acts only when a second plane is presented |
| `85a663d3f727` | 11-26 01:05 | CONFLITO (compose.rs,host.rs,queue.rs) |  | belobug/a-publier | coolfox 641835a4+581b0cb9: compose a second presented plane over the first (VICTORY_PLANES=1) |
| `de7229f3ecd3` | 11-26 00:24 | CONFLITO (README.md,make.rs) |  | fqy | VICTORY_BVH_RESOLVE=0, and what the gate measurement found: 53 builder programs, 3 refuse |
| `a9bb494dada9` | 11-25 23:32 | CONFLITO (resource.rs) |  | anyxboxx/main | feat(victory): VICTORY_HDR_STANDIN switch for the R9G9B9E5 stand-in |
| `0736f8b375c3` | 11-25 22:52 | CONFLITO (host.rs,queue.rs) |  | alfycs/feat/wave64-compute-emulation | GPU: composite multiple PresentX planes (Series S UI) (#1997) |

(+46 nao listados; todos em `runs\state\upstream-backlog.json`)

## CACHE / PIPELINES (aquecimento, PSO) (69; LIMPO: 11; NOVOS: 3)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `5d25d67119b7` | 11-28 03:45 | LIMPO |  | nvidia-fork/main | Pipeline library saves no longer hold up new pipelines, and come less often |
| **NOVO** `00d5623c1a2e` | 11-27 05:20 | LIMPO |  | nvidia-fork/main | perf(shader): add DXIL folds, pure LICM, local/shared reuse, and barrier dedup |
| **NOVO** `34ebdcaffd96` | 11-28 03:45 | CONFLITO (library.rs) |  | nvidia-fork/main | Pipeline library rebuilt with the pipelines a run used once it passes 1 GB |
| `5ed66db74f6d` | 11-27 17:29 | LIMPO |  | nvidia-fork/main | victory warm: pipelines left out or refused are not written down as done |
| `fce28693dce3` | 11-26 21:32 | LIMPO |  | belobug/a-publier | Translate: --warm uses every logical core by default, as --jobs says |
| `7fa0e958e894` | 11-26 18:19 | LIMPO |  | nvidia-fork/main | Pipelines with static samplers are not loaded from the pipeline library |
| `9b7dc77d9a59` | 11-26 14:56 | LIMPO |  | belobug/a-publier | Honor both host wave override names in translate and translate --warm |
| `c6ff045f2f52` | 11-26 14:00 | LIMPO |  | belobug/a-publier | Report warm worker startup failures without marking pipelines as bad |
| `49e9f56b4709` | 11-25 17:21 | LIMPO |  | klbf/beta | Stop scanning shader inputs when the warm-up time budget expires (#7) |
| `4539fd116536` | 11-25 15:06 | LIMPO |  | anyxboxx/main | GPU: a host pipeline library under Wine, and the early pipeline list kept without one |
| `06161b91f26c` | 11-25 07:07 | LIMPO |  | vitoriabr | hle: remove duplicate warm_shader definition after PR #6 merge |
| `adacc9ca66d7` | 11-24 14:18 | LIMPO |  | bittertea/fix/agility-win10-wip | Log every refused graphics PSO's description fields |
| `daf6372fc57c` | 11-28 16:15 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: close the PSO-priority ray-tracing run at 1.7 fps |
| `e0eb858c3680` | 11-28 16:14 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: heavy frames stay slow after PSO compile drains |
| `1732bb2be693` | 11-28 16:09 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: RT black gap is in-process PSO priority, not a missing catalog |
| `7b6b7674ae38` | 11-28 16:02 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: texture slowness with ray tracing is residency and PSO, not the upload pass |
| `aabccbbb5ba4` | 11-28 15:10 | CONFLITO (COOLFOX-NOTES.md) |  | tropabxd | docs: reject MinLOD experiment by warm metrics |
| `35f045cbd16e` | 11-27 20:47 | CONFLITO (README.md,250-2611272045.zip",216.txt") |  | fqy | package scarlett-fox-ΘÇÜτö¿-2611272045: 5-step numbering (path/check/first/prewarm/play), docs synced |
| `8fc22547c81a` | 11-27 18:44 | CONFLITO (play.rs,host.rs,menu.rs) |  | nvidia-fork/main | Frames shown as soon as presented, underwater shader back, warm-up restart only with frame generation |
| `aa7dd7025033` | 11-27 17:29 | CONFLITO (menu.rs) |  | nvidia-fork/main | warm-up: no restart unless the mark went down |
| `10862a6d87b0` | 11-27 10:43 | CONFLITO (.gitignore,README.md,main.rs) |  | nvidia-fork/main | Windows 10 runtime, F1 preload fix, AMD FSR download, warm-up restart, MFG Unlocker notice |
| `295623b26778` | 11-26 23:06 | CONFLITO (compose.rs) |  | wasler/v6-fast | test(gpu): verify compose::make PSO creation on real host D3D12 device |
| `e7585d506a7a` | 11-26 22:22 | CONFLITO (warm.rs,known.rs,make.rs) |  | belobug/a-publier | warm: keep pipeline key in column 1 of warm-bad.txt, update help, add CLI test |
| `90e3770f4a6e` | 11-26 20:10 | CONFLITO (warm.rs,make.rs) |  | belobug/a-publier | warm: scope warm-bad.txt by fingerprint, honor VICTORY_WARM_BAD=0 and --again |
| `f9e0371a6d03` | 11-26 19:35 | CONFLITO (make.rs) |  | fxceless | VICTORY_DENY_PIPELINES_FILE: hashes from a file too (a set); for the 1,000 CS_RaytracingResolve programs, built 30-80 ms before card losses in runs 281, 318 and 359, refused by the pipeline library each time |
| `e29bfe273470` | 11-26 01:47 | CONFLITO (shader_cache.rs) |  | belobug/a-publier | Include the LDS flag switch in shader and pipeline cache keys |
| `2d243f893fd2` | 11-26 00:44 | CONFLITO (library.rs) |  | r4tedx/play/main-13f91ca | GPU: a run's pipeline library saves wait for 256 new pipelines or a minute (fork play/layer4-library-saves 9baeb2de, as play/main's merge 83a7b32a) |
| `555c112e05d0` | 11-25 22:55 | CONFLITO (library.rs) |  | alfycs/feat/wave64-compute-emulation | GPU: pipeline library loads do not wait for a save (#2179) |
| `321a4bc1d7cf` | 11-25 22:53 | CONFLITO (library.rs) |  | alfycs/feat/wave64-compute-emulation | GPU: a pipeline library save the host has no memory for waits, not aborts (#2007) |
| `8ce0c6e5bb9b` | 11-25 21:49 | CONFLITO (test_lanceur_victory.py,lancer_victory.ps1) |  | anyxboxx/main | feat: launcher uses Neptune's Series X switch set, -Warm on the game's .rpf files |
| `45546f9363ff` | 11-25 17:21 | CONFLITO (main.rs) |  | klbf/beta | Reject simultaneous shader warm-up and full pipeline pre-build (#8) |
| `9ceb7e723349` | 11-25 16:56 | CONFLITO (host.rs,indirect.rs,shadow.rs) |  | vitoriabr | gpu: merge title bytes changed under in-flight shader writes on the card (no settle for them, frame ~10 % shorter) (#37) |
| `9baeb2de47d4` | 11-25 16:54 | CONFLITO (library.rs) |  | r4tedx/diag/depth-bounds-log | GPU: a run's pipeline library saves wait for 256 new pipelines or a minute |
| `07f570672c90` | 11-25 15:28 | CONFLITO (host.rs,make.rs,lower.rs) |  | vitutu | feat(shader,gpu): port DexNom static sampler branch, integer blend bypass, voxel mask, cubemap LOD, quadOp fast paths, and depth PSO priority |
| `ac5f2499c755` | 11-25 15:06 | CONFLITO (host.rs,texture.rs) |  | anyxboxx/main | GPU: wait before overwriting an in-flight texture staging buffer under late waits |
| `a393a191f59d` | 11-25 13:28 | CONFLITO (precompilacao-shaders.md) |  | vitoriabr | docs: clarify victory warm cache identity and log verification (#21) |
| `d8b281a0e787` | 11-25 13:28 | CONFLITO (main.rs) |  | vitoriabr | CLI: apply VICTORY_HOST_WAVE and VICTORY_VIEW_LIMIT to victory warm (#24) |
| `a7b2fb804b71` | 11-25 12:10 | CONFLITO (draw.rs,host.rs) |  | vitutu | perf(gpu): gap-coalesce card rehash dispatches, progressive heap_buffers warmup, and tighter texture upload pacing |
| `cd269a29e393` | 11-25 11:40 | CONFLITO (prebuild.rs) |  | klbf/beta | Pre-build: create the pipelines folder first, so on a fresh cache the in-flight and crashed lists are written and a crashed pre-build resumes (reported in PastiiJay/klbf-lab-beta#6) |
| `ffed22db45d4` | 11-25 10:31 | CONFLITO (host.rs,resource.rs,shadow.rs) |  | vitutu | perf(gpu): back out VRAM policy changes, keep scoped clamp barrier dedup behind VICTORY_CLAMP_DEDUP |
| `0a9408dc1e4e` | 11-25 10:31 | CONFLITO (host.rs,indirect.rs,resource.rs) |  | vitutu | perf(gpu): keep 1MiB+ buffers in VRAM and deduplicate scoped clamp UAV barriers |
| `e1bf6701e443` | 11-25 10:19 | CONFLITO (library.rs,resource.rs) |  | r4tedx/diag/depth-bounds-log | GPU: strip unsupported UAV/RT format flags and skip redundant pipeline library writes |
| `aca288199eb4` | 11-25 09:41 | CONFLITO (indirect.rs) |  | klbf/beta | GPU tests: the in-flight fetch test dispatches the card compare one group per piece |
| `cba625a86a06` | 11-25 09:36 | CONFLITO (main.rs,pipeline.rs,make.rs) |  | klbf/beta | translate --cache --pipelines: pre-builds every pipeline of the title's shader pack into the shader cache and pipeline library a run reads (upstream 9c58a1c, onto this tree's library); resumable, honours VICTORY_SKIP_PIPELINES, prints each pipeline before the driver compiles it |
| `7ed9f8c5598b` | 11-25 07:10 | CONFLITO (Cargo.toml,library.rs) |  | r4tedx/gpu/pipeline-library-mapped | GPU: the pipeline library is mapped, not read into memory |

(+24 nao listados; todos em `runs\state\upstream-backlog.json`)

## WAVE64 / LANES (220; LIMPO: 20; NOVOS: 23)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| **NOVO** `92906a74d302` | 11-28 16:47 | LIMPO |  | nvidia-fork/main | Evaluate shader lane-mask selects iteratively |
| **NOVO** `9d247769ec4b` | 11-28 15:20 | LIMPO |  | nvidia-fork/main | Test: the water's GenerateTiles tile split on a host of 32-lane waves (ignored, on the card) |
| **NOVO** `c4cc5453d68c` | 11-28 15:11 | LIMPO |  | nvidia-fork/main | Shaders: a quad read in divergent flow takes its own value where the lane it reads is not running |
| **NOVO** `9b1cb4585f27` | 11-28 14:59 | LIMPO |  | nvidia-fork/main | Shaders: recover a wave64 mask restored from split scalar copies |
| **NOVO** `3826f89f3304` | 11-28 10:08 | LIMPO |  | nvidia-fork/main | GPU: retain immutable SRVs for each depth-plane twin |
| **NOVO** `dad477dba62a` | 11-27 17:47 | LIMPO |  | nvidia-fork/main | Shaders: the console's waterfall over a first-lane table offset is proven by its shape where the per-lane form cannot follow it |
| **NOVO** `e399f154c639` | 11-27 16:56 | LIMPO |  | nvidia-fork/main | Shaders: a select on a lane mask held as a number keeps the console's lanes |
| **NOVO** `103f136718fe` | 11-29 06:27 | CONFLITO (mod.rs) |  | nvidia-fork/main | Shaders: a loop retry that still needs 64 lanes leaves widen its blocks |
| **NOVO** `16d9c75c8424` | 11-28 15:37 | CONFLITO (lower.rs) |  | nvidia-fork/main | Shaders: enforce inactive-lane EXEC rules for DPP16, DPP8 and ds_swizzle_b32 (port of Marvisak#1582) |
| **NOVO** `330273548139` | 11-28 13:44 | CONFLITO (shader_cache.rs,lds.rs,mod.rs) |  | nvidia-fork/main | Shaders: a wave64 program the LDS analysis refuses falls back to the write-only shortcut (#1435) |
| **NOVO** `abc6bbaa9d46` | 11-28 12:18 | CONFLITO (lower.rs) |  | nvidia-fork/main | Shaders: #403's lane field in Lower, and #328's near lookup keeps its base |
| **NOVO** `7c81ea6d146f` | 11-28 11:18 | CONFLITO (wave64_tests.rs) |  | nvidia-fork/main | Tests: the wave64 test of #560 kept whole after main's |
| **NOVO** `32ecacfae73f` | 11-28 10:56 | CONFLITO (wave64_tests.rs) |  | nvidia-fork/main | Tests: the wave64 tests of #35 and #52 kept whole beside #43's |
| **NOVO** `e99e1e1f247a` | 11-28 08:06 | CONFLITO (lower.rs) |  | nvidia-fork/main | Shaders: emit waveGetLaneIndex in the entry block for console_lane and thread_id |
| **NOVO** `d4d71935e389` | 11-28 05:36 | CONFLITO (play.rs,draw.rs,menu.rs) |  | nvidia-fork/main | Port face-relocation Wave32 meets |
| **NOVO** `90826c94d0f8` | 11-28 02:48 | CONFLITO (mod.rs) |  | nvidia-fork/main | Gate preferred water portal shader on NVIDIA wave32 |
| **NOVO** `a26579867068` | 11-27 22:48 | CONFLITO (bvh.rs,intersect.rs,lower.rs) |  | nvidia-fork/main | shader, gpu: port 32-lane BVH builder lowering, structure views, and GPURT node answer |
| **NOVO** `69e7e009eae0` | 11-27 21:43 | CONFLITO (mod.rs) |  | nvidia-fork/main | Fix transmission tile allocation on wave32 hosts |
| **NOVO** `2b028eadb854` | 11-27 19:08 | CONFLITO (mod.rs) |  | nvidia-fork/main | Shaders: four more 64-thread LDS programs taken wave-wide on 32-lane hosts |
| **NOVO** `075785eba1b5` | 11-27 08:18 | CONFLITO (shader_cache.rs,lower.rs) |  | nvidia-fork/main | shader: static Wave32 LDS alias and lane-private hazard analysis |
| **NOVO** `4f99be41583c` | 11-27 06:35 | CONFLITO (host.rs,marks.rs,memory_tests.rs) |  | origin/pr-2958 | Tests: compare wave-coalesced view marks with per-lane marks |
| **NOVO** `1f9c4b3771ce` | 11-26 08:26 | CONFLITO (marks.rs) |  | origin/pr-2958 | Shaders: an all-helper wave reads its mark lead at a lane that exists |
| **NOVO** `2b48889ae367` | 11-26 05:49 | CONFLITO (lower.rs) |  | origin/pr-2958 | Shaders: one lane of a wave sets a mark its wave shares |
| `eeb17cca7024` | 11-26 15:46 | LIMPO |  | trustno1/pr-923-upload-pool | Volumetric light on 32-lane hosts: widen its two tiled programs |
| `9cc531592906` | 11-26 11:46 | LIMPO |  | r4tedx/cool/play-1 | GPU: the BVH builder stays held back on hosts without 64-lane waves |
| `f110b5775b49` | 11-26 10:17 | LIMPO |  | nvidia-fork/main | feat(diagnostics): load matching paired Wave32 shaders |
| `f2b8c8523c22` | 11-25 19:27 | LIMPO |  | fqy | Quad reads in pixel shaders reach helper lanes (ported from Belobug 03629f3): lines along triangle edges on car paint, glass and skin |
| `d61dceed5550` | 11-25 15:06 | LIMPO |  | anyxboxx/main | Shaders: an f16 wave sum where not every lane runs, on one host wave of 64 |
| `a51c1ea9ee47` | 11-25 12:10 | LIMPO |  | vitoriabr | shader: recover a wave64 mask restored from split scalar copies |
| `691ff2025ef0` | 11-25 12:03 | LIMPO |  | origin/pr-439 | Docs: summarize wave64 translation in the architecture guide |
| `f666e2517f84` | 11-25 11:19 | LIMPO |  | anyxboxx/main | docs: note de conception wave64 sur des GPU ├á waves de 32 lignes (#70) |
| `212a81e8e120` | 11-25 04:44 | LIMPO |  | fqy | shader: lower v_permlanex16_b32 (ported from JMAN 39979ac) |
| `e9f68f8e41a4` | 11-24 22:39 | LIMPO |  | bittertea/try/wave64 | Shaders: wave64 mesh code counts lanes the host's way on 32-lane hosts |
| `194c736435cc` | 11-24 22:29 | LIMPO |  | fqy | Keep empty-EXEC branches that can reactivate lanes |
| `f43117c42169` | 11-24 03:38 | LIMPO | T | belobug | Docs: plan for console wave64 compute on 32-lane hosts |
| `a7f34b72ffe1` | 11-24 03:35 | LIMPO |  | r4tedx/repro/loop-lane-read | Shaders: failing test for lane reads in a loop lanes leave at different times |
| `ce221d192d92` | 11-27 21:28 | CONFLITO (README.md,250-2611272120.zip") |  | fqy | picture fixes: add VICTORY_PROBE_RAYS=1 and VICTORY_PLANE_NOW=1 (violet vegetation / purple patches) |
| `c1d81790a3a2` | 11-27 17:51 | CONFLITO (lower.rs) |  | nvidia-fork/main | Shaders: take a mask's lane bit by console lane in halves mode |
| `cd9355206de3` | 11-27 14:06 | CONFLITO (README.md,translate.rs) |  | fxceless | Open water without dark patches: the water light's tile lists take a slot a lane |
| `f299fba1a02b` | 11-27 12:52 | CONFLITO (README.md,play.rs,host.rs) |  | fxceless | Water light on 32-lane cards, cheaper ray walkers, no dropped draws; README updated |
| `854f57ff7a85` | 11-27 11:22 | CONFLITO (lower.rs) |  | nvidia-fork/main | Shaders: console lanes in groups of several host waves take their threads from a group counter (port of Vice-Tay c125c0c, fxceless #1243) |
| `bda6e597dabd` | 11-27 02:06 | CONFLITO (draw.rs) |  | nvidia-fork/main | Light stand-ins: placed texture views resolved; the stencil check reads the view's plane, not its levels |
| `d226814d9139` | 11-27 02:00 | CONFLITO (draw.rs) |  | nvidia-fork/main | Light stand-ins: never a stencil plane as the depth; a miss program's tables logged when its image or depth is not found |
| `17533c5c6d5f` | 11-26 22:39 | CONFLITO (mod.rs) |  | fxceless | VICTORY_WAVE_PAIRS_SPILLED=1: the paired form is tried on spilled DispatchX programs too (off; the structure builder's three wave64 programs) |
| `1320dfd74365` | 11-26 22:39 | CONFLITO (lower_tests.rs) |  | fxceless | Structure builder's prefix sums translate (bvh51): a shared-memory read at a uniform address is lane-uniform (PR #36 recut); the first-lane read takes the first lane within the DispatchX count |

(+175 nao listados; todos em `runs\state\upstream-backlog.json`)

## Issues e PRs atualizados desde 28/11 19:09 (Marvisak/VIctory)

Atualizados: 77 (limite de 100 por chamada). Relevantes para os nossos sintomas: 19.

| # | tipo | estado | atualizado (UTC) | titulo |
|---|---|---|---|---|
| [#1010](https://github.com/Marvisak/VIctory/pull/1010) | PR | open | 29/11 03:03 | GPU: copy title memory into host memory without a system call |
| [#3748](https://github.com/Marvisak/VIctory/issues/3748) | issue | open | 29/11 02:15 | Wine on NVIDIA RTX 5080: title quits itself (rc=3) at t+11 min of world load, with prepass + #189/#1849/#3714; per-frame... |
| [#3454](https://github.com/Marvisak/VIctory/pull/3454) | PR | open | 29/11 01:47 | GPU: release unused depth-twin scratch buffers via Weak cache and keep 1 spare placement heap |
| [#3619](https://github.com/Marvisak/VIctory/pull/3619) | PR | open | 29/11 01:36 | Shaders: an atomic subtraction on group memory is a compare-exchange loop on NVIDIA |
| [#3809](https://github.com/Marvisak/VIctory/issues/3809) | issue | open | 29/11 01:12 | [Polaris / RX 580 Success Report] Reaching Stefanie Gates' Office (4–5 FPS Peak, Zero TDR) + Low-Spec Repro Guide |
| [#3795](https://github.com/Marvisak/VIctory/issues/3795) | issue | open | 29/11 00:44 | AMD RX 6600: device removed (0x887A0001) on an R9G9B9E5_SHAREDEXP SRV of an R32_UINT texture during world load |
| [#3603](https://github.com/Marvisak/VIctory/issues/3603) | issue | open | 29/11 00:34 | Deterministic crash at +0x23cf683 on RTX 4060 8 GB / DDR4-2667 (Series X profile) |
| [#3486](https://github.com/Marvisak/VIctory/issues/3486) | issue | open | 29/11 00:26 | GPU: once the BVH builder runs, its title-memory accesses miss host copies every frame, and 5552dac6a2b7a1fd writes 4 Gi... |
| [#3265](https://github.com/Marvisak/VIctory/pull/3265) | PR | open | 29/11 00:22 | GPU: batch host mirroring for contiguous descriptor copies |
| [#3785](https://github.com/Marvisak/VIctory/pull/3785) | PR | open | 29/11 00:08 | GPU: report failed DXGI presents before updating frame stats |
| [#3431](https://github.com/Marvisak/VIctory/pull/3431) | PR | open | 29/11 00:07 | perf(gpu): add opt-in submission flights, late waits, and async submit/present |
| [#3441](https://github.com/Marvisak/VIctory/pull/3441) | PR | open | 29/11 00:05 | perf(gpu): add opt-in copy-queue lanes, ReBAR placement, and GPU mesh launch |
| [#3789](https://github.com/Marvisak/VIctory/pull/3789) | PR | open | 28/11 23:39 | CLI: report incomplete shader-cache warm-up scans |
| [#3798](https://github.com/Marvisak/VIctory/pull/3798) | PR | open | 28/11 23:25 | CLI: group shader cache refusals by reason |
| [#1612](https://github.com/Marvisak/VIctory/issues/1612) | issue | open | 28/11 22:54 | Guide: Windows 10 and GPUs without mesh shaders, where things stand (24 Nov) |
| [#3801](https://github.com/Marvisak/VIctory/pull/3801) | PR | open | 28/11 22:36 | CLI: avoid per-file path allocation when measuring shader cache size |
| [#2792](https://github.com/Marvisak/VIctory/pull/2792) | PR | open | 28/11 22:34 | fix(shader): allow untracked scalar lane masks in v_cndmask_b32 |
| [#3616](https://github.com/Marvisak/VIctory/pull/3616) | PR | open | 28/11 22:20 | CLI: report cached shader refusals during warm-up |
| [#3502](https://github.com/Marvisak/VIctory/issues/3502) | issue | open | 28/11 22:12 | Shader refusals in the world, one row per program: what each needs on a 64-lane and on a 32-lane host |

