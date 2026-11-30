# UPSTREAM: o que existe nos repositorios e falta na nossa arvore

Gerado por `upstream.ps1` em 30/11/2026 14:00:47. Nao editar a mao.
Fetch incompleto. A contagem abaixo usa as referencias disponiveis no repositorio local.
Branches remotos: 466 | alterados desde 30/11 12:02: 0 | novos: 0.
Backlog: 3239 commits fora de `local/coolfox-water-transmission@d49968289e79` (um por assunto), 1012 em categorias nossas, 0 NOVOS.

- **aplica**: cherry-pick a seco sobre a nossa arvore. LIMPO = entra sozinho; CONFLITO = depende de outros commits do mesmo fork.
- **T**: o mesmo assunto ja esta em `r4tedx/integration/testers` (arvore candidata `-Tree testers` do pipeline).
- Adotar algo daqui = uma hipotese em `docs\HIPOTESES.md` + uma run do `pipeline.ps1`. Nunca merge direto.

## Nossos draws descartados por motivo (run 20261130-135303) x commits que citam o motivo

(sem run analisada)

## FPS (copias de memoria na CPU) (401; LIMPO: 50; NOVOS: 0)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| `9780f5c46568` | 11-29 20:08 | LIMPO |  | tropabxd/nvidia-rt7 | GPU: coalesce written page parts into copy runs |
| `897b0f9240f8` | 11-29 11:53 | LIMPO |  | tropabxd/nvidia-rt7 | Write watch: a range the kernel refused is not asked again for 64 frames, or until the title is given memory over it (VICTORY_REFUSED_KEEP=0: every asking goes to the kernel) |
| `4531545f5c28` | 11-29 10:40 | LIMPO |  | tropabxd/coolfox-cpu-ports | copystat: register the counting allocator only in diagnostics builds |
| `2a6ceaa927a0` | 11-29 10:40 | LIMPO |  | tropabxd/coolfox-cpu-ports | shadow: the same AVX2 compare for the copy-back runs |
| `36c23d49dbdf` | 11-29 03:57 | LIMPO |  | tropabxd/nvidia-rt7 | Safe copy: copies under 1 KiB by SSE2 moves inside the fault range (VICTORY_SMALL_COPY, 1024; 0: rep movsb as before) |
| `462cd10d3b9f` | 11-29 01:41 | LIMPO |  | nvidia-fork/pr-2764 | formats(xma): table-drive VLC decoding, bulk frame copy, and cache quant powers |
| `aa4ab86db908` | 11-29 01:03 | LIMPO |  | nvidia-fork/pr-2764 | Stream pipeline recipe scans instead of allocating a private file copy per worker |
| `59dd62e7d750` | 11-28 22:57 | LIMPO |  | nvidia-fork/pr-2764 | perf(gpu): avoid single-range descriptor copy allocations |
| `14d13b7e4316` | 11-28 22:38 | LIMPO |  | nvidia-fork/pr-2764 | diag: say which memory copies find not write-watched, and XMemVirtualAlloc calls without write watching |
| `99b285525b4c` | 11-28 20:06 | LIMPO |  | nvidia-fork/pr-2764 | Textures: skip unchanged linear plane uploads and lockless-first plane reads (VICTORY_PLANE_SAME, VICTORY_PLANE_PIN, from FoxHound v0.8) |
| `8faef60ce8c9` | 11-28 19:34 | LIMPO |  | nvidia-fork/pr-2764 | Shadow: windows by use on the memory line, VICTORY_CARD_WINDOWS_IDLE_MS lets idle windows on the card go sooner, off by default |
| `3e047fef00ed` | 11-28 19:34 | LIMPO |  | nvidia-fork/pr-2764 | Texture alias: test that a direct R32 to R9G9B9E5 copy reads back the same bits as the copy through a buffer |
| `d8972483339b` | 11-28 19:34 | LIMPO |  | nvidia-fork/pr-2764 | Card copies: the compare is made on a thread of ours with VICTORY_MADE_ASIDE=1; a buffer made before the compare keeps its copy in the PC's memory, and no title or list thread makes it in the driver |
| `1ef976c324b1` | 11-28 19:33 | LIMPO |  | nvidia-fork/pr-2764 | Alias copies: VICTORY_ALIAS_DIRECT=1 copies R32_UINT/SINT and R9G9B9E5 texture to texture, without the buffer |
| `4be2809b3688` | 11-28 19:32 | LIMPO |  | nvidia-fork/pr-2764 | Copystat: the title's heaps split by maker in the memory map, write-watched against the rest, with the others' sizes and what came since the last map |
| `0e5b799ac40d` | 11-28 19:32 | LIMPO |  | nvidia-fork/pr-2764 | Shadow: VICTORY_DUP_CENSUS logs once how much of the host copies holds the same bytes as another, the overlap, and the 64 KiB lines of small buffers |
| `b0d0ea2eabac` | 11-28 19:32 | LIMPO |  | nvidia-fork/pr-2764 | Copystat: the counted-block test keeps its block alive (black_box), so an optimised build cannot drop the allocation |
| `9db8c4effd98` | 11-28 19:32 | LIMPO |  | nvidia-fork/pr-2764 | Recording: copy_texture_region timed by step, calls of 4 ms or more logged with their steps (diagnostics) |
| `e7c23bb94806` | 11-28 19:32 | LIMPO |  | nvidia-fork/pr-2764 | Face watch: log the face programs' buffers a frame, the copies that read them and whether they match title memory (diagnostics, VICTORY_FACE_WATCH=1) |
| `5b66a1d0e03b` | 11-28 19:31 | LIMPO |  | nvidia-fork/pr-2764 | Shadows: title buffer copies of 1 MiB and up go to the card's memory on 16 GB cards, the CPU compared 82-100 MB of 1-4 MiB copies a frame |
| `311be1360c14` | 11-28 19:31 | LIMPO |  | nvidia-fork/pr-2764 | Async calls: VICTORY_ASYNC_LOG=1 logs each call's begin, completion and routine with its queue and port modes, and any still waiting after VICTORY_ASYNC_LOG_MS |
| `a36df7d2a1d8` | 11-28 19:31 | LIMPO |  | nvidia-fork/pr-2764 | Textures: zeros for a texture's first contents and new levels come from one shared buffer in card memory, not an upload buffer per copy (VICTORY_SHARED_ZEROS) |
| `9dc0a60af75d` | 11-28 19:31 | LIMPO |  | nvidia-fork/pr-2764 | Send: VICTORY_SEND_PASS_AWAY=1 makes the pass for changed words off the submitting thread, copies meanwhile |
| `0b06b99bcf5f` | 11-28 19:14 | LIMPO |  | nvidia-fork/pr-2764 | copystat: COUNTERS 80 -> 128, as the counters of #1722, #1723 and #1756 took enum C to 81 (an index past the bank panics in a diagnostics build) |
| `d46e9473d4a6` | 11-28 18:28 | LIMPO |  | nvidia-fork/pr-2764 | copystat: COUNTERS 80 -> 128, as the counters #1774, #1775, #1776 and #1783 added took enum C past 80 |
| `56b03c8f3010` | 11-28 18:18 | LIMPO |  | nvidia-fork/pr-2764 | Fix source offsets in upcopy readback |
| `211eacc3497b` | 11-28 13:55 | LIMPO |  | nvidia-fork/pr-2764 | fix(xasync): serve task-queue waiters |
| `655611b6c9c0` | 11-28 13:07 | LIMPO |  | nvidia-fork/pr-2764 | fix(gpu): builder compacted sizes reach the title's copies (VICTORY_BVH_SIZE_COPY=1, off by default) |
| `9871d6e6dd57` | 11-28 03:46 | LIMPO |  | trustno1/pr-923-upload-pool | Lists' upload buffers are kept and used again, not made for each copy |
| `2cffd2dfbae9` | 11-27 17:51 | LIMPO |  | trustno1/pr-923-upload-pool | fix(gpu): fence asynchronous timestamp slot reuse |
| `8e9f11d61853` | 11-27 17:29 | LIMPO |  | trustno1/pr-923-upload-pool | Up-copy check: what is known of copies that are gone is let go |
| `91df493ead7e` | 11-27 01:08 | LIMPO |  | trustno1/pr-923-upload-pool | VICTORY_PRELUDE_UPLOADS=1: title textures uploaded on the list's prelude, decided at submission after the check (off) |
| `fa88dc7c8438` | 11-26 20:00 | LIMPO |  | trustno1/pr-923-upload-pool | Two host queues: a plan for the title's compute queues (VICTORY_ASYNC_QUEUE=plan, off by default) |
| `50c15a145a52` | 11-26 19:14 | LIMPO |  | trustno1/pr-923-upload-pool | Write-combined title memory: no write-back of shader writes, one mapped copy (switches) |
| `9cb55c71fe51` | 11-26 19:11 | LIMPO |  | trustno1/pr-923-upload-pool | Page-mapping copies: count them once, measure runs, map runs in one view (switch) |
| `441446d47fc7` | 11-26 16:51 | LIMPO |  | trustno1/pr-923-upload-pool | Card copies: take the touched ones from a list, not by walking all |
| `3cb7b8f1d09b` | 11-26 16:44 | LIMPO |  | trustno1/pr-923-upload-pool | Exact texture refreshes read through the kernel before waiting |
| `2f0fbe147a55` | 11-26 14:57 | LIMPO |  | trustno1/pr-923-upload-pool | Frame interval and refresh overrides, live key input for test drives |
| `f6469ab5e0a6` | 11-26 13:10 | LIMPO |  | r4tedx/cool/play-2 | GPU: VICTORY_TEXTURE_MIP_DROP=0..3 starts host copies of placed textures that many levels down (off by default) |
| `50c1adb242f8` | 11-26 11:46 | LIMPO |  | r4tedx/cool/play-1 | GPU: a test that a list's upload memory stays bounded across recordings |
| `773d902f16d5` | 11-26 01:17 | LIMPO |  | belobug/a-publier | coolfox 641835a4: one barrier per card buffer after its copies, however many copies lie in it |
| `fa116500ef2e` | 11-26 00:20 | LIMPO |  | belobug/a-publier | copies: a guard page fails the copy and stays a guard page |
| `b2fbdf1823d6` | 11-25 23:18 | LIMPO |  | fqy | Pick 4e60ea3a: a call with no host pipeline is dropped before the refresh and the clamp |
| `30a5202f0916` | 11-25 22:35 | LIMPO |  | alfycs/feat/wave64-compute-emulation | XAsync: run a failed call's cleanup without the completion lock (#114) |
| `3bb5980a0808` | 11-25 18:10 | LIMPO |  | belobug/a-publier | replay: defer clamp scratch copy until split transition completes |

(+356 nao listados; todos em `runs\state\upstream-backlog.json`)

## SHADERS QUE NAO TRADUZEM (226; LIMPO: 27; NOVOS: 0)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| `282f5f93c7ad` | 11-29 17:52 | LIMPO |  | tropabxd/nvidia-rt5 | GPU memory: every 5 s, what of ours holds the card's memory, by kind |
| `4531545f5c28` | 11-29 10:40 | LIMPO |  | tropabxd/coolfox-cpu-ports | copystat: register the counting allocator only in diagnostics builds |
| `63a2864b4444` | 11-29 08:55 | LIMPO |  | tropabxd/coolfox-class-blocks | GPU: the memory line says what the card holds by use; idle host lists are fewer while the card is tight; only a texture cut from a block takes an aliasing barrier |
| `ac9a31910f6c` | 11-29 08:55 | LIMPO |  | tropabxd/coolfox-class-blocks | GPU: a block of the texture pool holds pieces of one size class, so that it goes back to the card whole when they go |
| `c19b2232d0fe` | 11-29 00:28 | LIMPO |  | tropabxd/coolfox-texture-room | GPU: a texture picked by index is cut from a free range of a block the pool holds while the card has no room for another |
| `1f8d20e6cf2c` | 11-28 19:33 | LIMPO |  | nvidia-fork/pr-2764 | Pipelines: VICTORY_LIBRARY_LOADS=N caps library loads in the driver, VICTORY_LIBRARY_LOAD_HOLD=1 holds loads while a save serialises, VICTORY_LIBRARY_SAVE_QUIET=ms delays clock saves until loads go quiet (all off by default); loads of 2 s or more are logged |
| `d89b89f9f61d` | 11-28 19:33 | LIMPO |  | nvidia-fork/pr-2764 | Title threads: VICTORY_STARTUP_PRIORITIES=<seconds> raises idle and lowest threads for the run's first seconds and holds every title thread at normal at most (off by default); each priority the title asks for is logged once |
| `0e5b799ac40d` | 11-28 19:32 | LIMPO |  | nvidia-fork/pr-2764 | Shadow: VICTORY_DUP_CENSUS logs once how much of the host copies holds the same bytes as another, the overlap, and the 64 KiB lines of small buffers |
| `46967004934b` | 11-28 19:31 | LIMPO |  | nvidia-fork/pr-2764 | Run: a plain build says when VICTORY_CAPTURE is set, since only diagnostics builds capture |
| `6d3ac7087364` | 11-27 17:29 | LIMPO |  | trustno1/pr-923-upload-pool | Docs: propose native Graphics controls alongside F1 |
| `ed252ec96202` | 11-27 01:11 | LIMPO |  | trustno1/pr-923-upload-pool | The submitting thread's time split on the frame line in release builds too |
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
| `2ae935e5157e` | 11-29 17:52 | CONFLITO (shader_cache.rs,lower.rs,wave64_tests.rs) |  | tropabxd/nvidia-rt5 | Shaders: VICTORY_WAVE_ZERO_MASK=1 lowers an identically empty lane mask without a half-wave exchange |
| `981eaff36946` | 11-29 17:51 | CONFLITO (lower.rs,mod.rs) |  | tropabxd/nvidia-rt5 | Shaders: an LDS atomic add of a negated value is lowered so NVIDIA cannot fold it into a subtract |
| `9a1ab4ef44ca` | 11-29 09:27 | CONFLITO (pool.rs,residency.rs,resource.rs) |  | nvidia-fork/pr-2764 | CI: clippy clean in both builds, beside #1517 and #1459 |
| `63202babe915` | 11-29 08:19 | CONFLITO (resource.rs) |  | tropabxd/coolfox-texture-room | GPU: a block of texture memory is made only while the card's memory in use leaves the margin, asked as it is made; and the memory line says what the card holds by use |
| `3ca3baf3bb24` | 11-29 08:00 | CONFLITO (pool.rs) |  | tropabxd/coolfox-texture-room | GPU: an ask not allowed a block holds the pool back for nobody, and only a texture cut from a block takes an aliasing barrier |
| `62312dfda9bf` | 11-29 00:22 | CONFLITO (draw.rs,host.rs,lib.rs) |  | nvidia-fork/pr-2764 | Clip GPU-read-only PAGE_GRAPHICS_* sub-ranges from shader UAV writes |
| `9f0d29c01b69` | 11-28 20:36 | CONFLITO (shadow.rs) |  | nvidia-fork/pr-2764 | shadow: #1705's census runs in diagnostics builds only, as its functions are (memory() is also built for tests) |
| `e31fda9b4450` | 11-28 19:52 | CONFLITO (shader_cache.rs,lower.rs,mod.rs) |  | nvidia-fork/pr-2764 | Shaders: VICTORY_LDS_BOUNDS_EXEMPT=all lifts the LDS bounds in every program, and diagnostics builds log each program translated with bounds kept, how many accesses, and whether it is a mesh program |
| `94ed6d212b81` | 11-28 19:51 | CONFLITO (shader_cache.rs,lower.rs) |  | nvidia-fork/pr-2764 | Shaders: VICTORY_LDS_MESH_FREE=1 takes every LDS dword as inside in mesh programs, so outputs passed through the rings past the header read back and peds animate |
| `fb772b5a8c02` | 11-28 19:34 | CONFLITO (copystat.rs) |  | nvidia-fork/pr-2764 | Host: read-back buffers are kept and given again once nobody holds them, behind VICTORY_READ_BACK_POOL=1 |
| `7c07627f5731` | 11-28 19:34 | CONFLITO (make.rs) |  | nvidia-fork/pr-2764 | Pipelines: VICTORY_COMPUTE_FIRST puts requested compute pipelines ahead of graphics ones, quickest first, VICTORY_COMPUTE_AHEAD caps how many (off by default) |
| `c298e898066c` | 11-28 19:33 | CONFLITO (dstorage.rs) |  | nvidia-fork/pr-2764 | Streaming: VICTORY_DSTORAGE_STUCK_MS=N names each command older than N ms once, by stage (not submitted, not started and what holds it, running, status held behind earlier reads, enqueue waiting on a full queue), and again with its whole age when it moves on (off by default; for the 30 s load stalls) |
| `838ca5d25444` | 11-28 19:33 | CONFLITO (host.rs) |  | nvidia-fork/pr-2764 | Flights: VICTORY_FILL_WAIT_CHECK=1 reads the fills a waiting submission holds under flights' writes before and after the wait, and counts how often they were the same (off) |
| `62ddb99d9cc5` | 11-28 19:31 | CONFLITO (pipeline.rs) |  | nvidia-fork/pr-2764 | Pipelines: VICTORY_HELD_FRAME_MS=<ms> stops pipeline waits once a frame has gone that long without a present, so a cold library never holds it to the title's 30 s watchdog |
| `02f68f121965` | 11-28 19:31 | CONFLITO (run.rs) |  | nvidia-fork/pr-2764 | Timers: VICTORY_TIMER_LOG lines in release builds too, so they can be timed on the game clock |
| `930f25ce5584` | 11-28 19:31 | CONFLITO (behind.rs) |  | nvidia-fork/pr-2764 | Submit line: VICTORY_FOLD_FORCE_MS=n lets a present go past a submission whose lists are not translated after n ms, so a long driver create never holds the frame past the title's 30 s watchdog |
| `0f35dfe67a53` | 11-28 18:51 | CONFLITO (README.md) |  | sixmoon/main | README: the second preload, the recommended console, and what holds the frame rate back (measured) |
| `e0e10ae494ac` | 11-28 18:47 | CONFLITO (lower.rs) |  | nvidia-fork/pr-2764 | Shaders: the host LDS wait cap uses checked_div, so clippy's manual_checked_ops no longer stops the check |

(+181 nao listados; todos em `runs\state\upstream-backlog.json`)

## MATERIAIS / ILUMINACAO (63; LIMPO: 4; NOVOS: 0)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| `3e047fef00ed` | 11-28 19:34 | LIMPO |  | nvidia-fork/pr-2764 | Texture alias: test that a direct R32 to R9G9B9E5 copy reads back the same bits as the copy through a buffer |
| `95f6ef0f08de` | 11-28 19:31 | LIMPO |  | nvidia-fork/pr-2764 | Two planes: read sRGB planes as plain UNORM so the scene's bytes reach the screen unchanged |
| `f2b8c8523c22` | 11-25 19:27 | LIMPO |  | fqy | Quad reads in pixel shaders reach helper lanes (ported from Belobug 03629f3): lines along triangle edges on car paint, glass and skin |
| `de7ea8ed69a3` | 11-24 23:45 | LIMPO |  | vitoriabr | gpu: make Pending::shaders visible to the ray-tracing builder log |
| `10016f4f1eed` | 11-29 17:52 | CONFLITO (play-foxhound.ps1) |  | tropabxd/nvidia-rt5 | play-foxhound: -PreloadAll warms every pipeline the title declared, -SkipRayWork leaves out ray-tracing feeds |
| `c884d3a6378c` | 11-29 04:10 | CONFLITO (lower.rs,mod.rs) |  | sixmoon/main | Translate the underwater volumetrics and the hair shadow masks on 32-lane GPUs |
| `920e4eef8349` | 11-29 01:05 | CONFLITO (host.rs,lower.rs,mod.rs) |  | nvidia-fork/pr-2764 | Translate bindless buffer address reads in ray-tracing shaders |
| `b4e8a757173d` | 11-28 23:27 | CONFLITO (lower.rs,mod.rs) |  | nvidia-fork/pr-2764 | Shaders: the ray-tracing structure builder's three wave64 programs on 32-lane hosts |
| `8622dc37af57` | 11-28 19:33 | CONFLITO (make.rs) |  | nvidia-fork/pr-2764 | Pipelines: VICTORY_CHARACTER_WAIT=1 makes skinned meshes (skin, hair, and body) wait as passes over the screen instead of being dropped (off by default) |
| `afdf243767cb` | 11-28 16:20 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: wide merge did not speed ray tracing; the GPU stays idle |
| `daf6372fc57c` | 11-28 16:15 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: close the PSO-priority ray-tracing run at 1.7 fps |
| `287d18f429c5` | 11-28 16:13 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: hand off the open ray-tracing cutscene run |
| `7b6b7674ae38` | 11-28 16:02 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: texture slowness with ray tracing is residency and PSO, not the upload pass |
| `a1752c5e2e7e` | 11-28 16:00 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: note the isolated ray-tracing run is in progress |
| `368967f8fea2` | 11-28 08:25 | CONFLITO (README.md,play.rs,texture.rs) |  | fxceless | The run-403 build with the water fixed: VIctory-NVIDIA 959dcaf, ray tracing on by default, the water's own light on |
| `de57b010d8f3` | 11-27 22:50 | CONFLITO (README.md,draw.rs,lib.rs) |  | fxceless | Ray guide: the card's ray-tracing hardware finds candidates for the title's walkers (VICTORY_RAY_GUIDE, off unless set) |
| `800dada3370c` | 11-27 17:51 | CONFLITO (findings.md) |  | trustno1/pr-923-upload-pool | docs: what was learned on an RTX 5080, with and without the title's ray tracing |
| `3e573d2556ad` | 11-27 11:01 | CONFLITO (README.md,memory.rs) |  | fxceless | Ray tracing: pages for the ray programs are a recycled budget, not a limit for the run |
| `9195780019bc` | 11-27 10:48 | CONFLITO (README.md) |  | fxceless | Ray tracing on by default |
| `a07677654e24` | 11-27 10:43 | CONFLITO (play.rs) |  | fxceless | Ray-tracing branch: the lock stall fix is on by default here (VICTORY_DYNAMIC_WAIT=1) |
| `52dfd12ea1f2` | 11-27 10:42 | CONFLITO (README.md,host.rs,host.rs) |  | fxceless | Ray-tracing fixes and a lock stall fix; README says where ray tracing is |
| `bd6fbce42601` | 11-27 10:07 | CONFLITO (play.rs,memory.rs) |  | fxceless | Ray-tracing build (work in progress): the title's own ray tracing on by default |
| `9a9091d180f0` | 11-27 00:28 | CONFLITO (README.md,draw.rs,memory.rs) |  | fxceless | Ray tracing runs: the structure builder no longer stalls the title; rays see the structures |
| `4966cd671b99` | 11-26 22:39 | CONFLITO (pipeline.rs,intersect.rs) |  | fxceless | The ray-tracing structure builder runs by default (VICTORY_BVH_BUILDER=0 off); ray node tests answer no hit only while it is off |
| `63957271cdd1` | 11-26 17:56 | CONFLITO (README.md,host.rs,draw.rs) |  | trustno1/pr-923-upload-pool | CGBJ's renderer, DLSS, an F1 settings menu, frame generation, ray tracing switch |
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
| `cd9f78ce010d` | 11-25 08:56 | CONFLITO (ambient.rs,draw.rs) |  | belobug | Ambient light: shaded in creases and under objects from the scene's depth (VICTORY_AMBIENT_SHADE), tuned live from the ambient file |
| `f870d806888f` | 11-25 08:56 | CONFLITO (README.md) |  | belobug | README: pull requests #45 and #18 merged, the ambient light's shading and tuning, what the hours of the day need, the ray passes' state |

(+18 nao listados; todos em `runs\state\upstream-backlog.json`)

## TRAVA DA GPU (submissao que nao termina) (95; LIMPO: 10; NOVOS: 0)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| `99b285525b4c` | 11-28 20:06 | LIMPO |  | nvidia-fork/pr-2764 | Textures: skip unchanged linear plane uploads and lockless-first plane reads (VICTORY_PLANE_SAME, VICTORY_PLANE_PIN, from FoxHound v0.8) |
| `6fa48d974c6c` | 11-28 19:34 | LIMPO |  | nvidia-fork/pr-2764 | Present: log the planes the title passes when their number changes (diagnostics) |
| `95f6ef0f08de` | 11-28 19:31 | LIMPO |  | nvidia-fork/pr-2764 | Two planes: read sRGB planes as plain UNORM so the scene's bytes reach the screen unchanged |
| `c6d5c4d7c270` | 11-28 19:31 | LIMPO |  | nvidia-fork/pr-2764 | Crash: VICTORY_STACKS_AT_KILL=1 prints every thread's stack when the title writes to address 0, its GPU watchdog's kill |
| `9dc0a60af75d` | 11-28 19:31 | LIMPO |  | nvidia-fork/pr-2764 | Send: VICTORY_SEND_PASS_AWAY=1 makes the pass for changed words off the submitting thread, copies meanwhile |
| `6d48a4322668` | 11-25 18:09 | LIMPO |  | wasler/fxceless-test | Loader: port watchdog and resolution hooks from vitutu1 |
| `afd84de12f08` | 11-25 15:43 | LIMPO |  | trustno1/pr-923-upload-pool | Loader: render scale, own upscaler and watchdog title patches |
| `5c659bdcc05b` | 11-24 23:15 | LIMPO |  | fqy | GPU: a refused graphics or mesh pipeline logs its state |
| `e9f68f8e41a4` | 11-24 22:39 | LIMPO |  | bittertea/try/wave64 | Shaders: wave64 mesh code counts lanes the host's way on 32-lane hosts |
| `d2c93fac49c2` | 11-24 11:36 | LIMPO | T | r4tedx/diag/depth-bounds-log | Loader: opt-in VICTORY_NO_WATCHDOG hook for the title's watchdog (build 1.0.2.1) |
| `f21eb5ccc437` | 11-30 07:42 | CONFLITO (windows-memory.md) |  | tropabxd/nvidia-rt9 | docs: 8 GB cards: why the budget decides the frame rate, the change, settings that help, what is open |
| `af69f6f7555c` | 11-29 19:39 | CONFLITO (shader_cache.rs,lower.rs,mod.rs) |  | nvidia-fork/pr-3063 | Shaders: VICTORY_SHADER_LOOP_LIMIT_OF gives named programs a loop limit |
| `2ae935e5157e` | 11-29 17:52 | CONFLITO (shader_cache.rs,lower.rs,wave64_tests.rs) |  | tropabxd/nvidia-rt5 | Shaders: VICTORY_WAVE_ZERO_MASK=1 lowers an identically empty lane mask without a half-wave exchange |
| `6bbb6bcaa86e` | 11-29 02:06 | CONFLITO (lower.rs) |  | nvidia-fork/pr-2764 | Shaders: mesh groups in whole console waves, mesh loop limits through the loop's exit, 16-bit writes over registers the host lacks |
| `aee4c45ae470` | 11-29 00:16 | CONFLITO (run.rs) |  | nvidia-fork/pr-2764 | Title watchdog: told to quit, so a 30 s stall is not ended as a crash at +0x23cf683 |
| `53af86053a24` | 11-28 22:39 | CONFLITO (host.rs,lib.rs,texture.rs) |  | nvidia-fork/pr-2764 | Scene changes: title memory locked by range, per-recording buffers reused (VICTORY_RANGE_LOCK, VICTORY_BUFFER_POOL, off by default) |
| `64c074186e5d` | 11-28 22:08 | CONFLITO (host.rs,shader_cache.rs,native.rs) |  | nvidia-fork/pr-2764 | GPU: preserve pixel masks when linking oversized mesh shaders |
| `09aa4dc40b05` | 11-28 21:24 | CONFLITO (menu.rs) |  | sixmoon/main | F1, ACTIONS: QUIT THE GAME (Enter twice): saves what changed, then closes the window as its close button does |
| `f1e81b431123` | 11-28 21:12 | CONFLITO (lower.rs,valu_tests.rs) |  | nvidia-fork/pr-2764 | Shaders: ds_sub_u32 and ds_sub_rtn_u32 as a compare-exchange loop, which the card takes |
| `c27a20ab2d55` | 11-28 19:49 | CONFLITO (shader_cache.rs,lower.rs) |  | nvidia-fork/pr-2764 | Shaders: VICTORY_UNIFORM_LOADS, a first-lane read of a buffer load from a uniform address and a slot nothing writes skips the two-wave exchange |
| `930f25ce5584` | 11-28 19:31 | CONFLITO (behind.rs) |  | nvidia-fork/pr-2764 | Submit line: VICTORY_FOLD_FORCE_MS=n lets a present go past a submission whose lists are not translated after n ms, so a long driver create never holds the frame past the title's 30 s watchdog |
| `62ddb99d9cc5` | 11-28 19:31 | CONFLITO (pipeline.rs) |  | nvidia-fork/pr-2764 | Pipelines: VICTORY_HELD_FRAME_MS=<ms> stops pipeline waits once a frame has gone that long without a present, so a cold library never holds it to the title's 30 s watchdog |
| `1a7c3120546d` | 11-27 20:24 | CONFLITO (README.md,250-2611272013.zip",216.txt") |  | fqy | package: add Φ«╛τ╜«µ╕╕µêÅΦ╖»σ╛ä.cmd + _game-path.cmd (single place to change game dir), README how-to |
| `0837b47ed071` | 11-27 01:04 | CONFLITO (draw.rs,host.rs,shadow.rs) |  | origin/pr-3312 | GPU: track host_changed in merge_writeback, hold RING/submitted across VRAM copy sync, and coordinate test bitmap lock |
| `2ad55e65b383` | 11-27 01:03 | CONFLITO (host.rs) |  | trustno1/pr-923-upload-pool | Texture queue: notes that change nothing leave its lock alone (marks of what it holds) |
| `317ea6fbf0f1` | 11-26 23:51 | CONFLITO (host.rs,shadow.rs) |  | origin/pr-3312 | GPU: queue VRAM upload after merge_writeback, serialize test copy/bitmap sync, and check device removal before readback |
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

(+50 nao listados; todos em `runs\state\upstream-backlog.json`)

## TELA PRETA (imagem nao chega ao present) (114; LIMPO: 19; NOVOS: 0)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| `99b285525b4c` | 11-28 20:06 | LIMPO |  | nvidia-fork/pr-2764 | Textures: skip unchanged linear plane uploads and lockless-first plane reads (VICTORY_PLANE_SAME, VICTORY_PLANE_PIN, from FoxHound v0.8) |
| `5dde88285e0d` | 11-28 19:34 | LIMPO |  | nvidia-fork/pr-2764 | Two-plane presents: VICTORY_COMPOSER_ASIDE=1 makes the composer on a thread of ours and shows the first plane alone until it is, so the present thread never makes a pipeline in the driver |
| `6fa48d974c6c` | 11-28 19:34 | LIMPO |  | nvidia-fork/pr-2764 | Present: log the planes the title passes when their number changes (diagnostics) |
| `3e047fef00ed` | 11-28 19:34 | LIMPO |  | nvidia-fork/pr-2764 | Texture alias: test that a direct R32 to R9G9B9E5 copy reads back the same bits as the copy through a buffer |
| `1ef976c324b1` | 11-28 19:33 | LIMPO |  | nvidia-fork/pr-2764 | Alias copies: VICTORY_ALIAS_DIRECT=1 copies R32_UINT/SINT and R9G9B9E5 texture to texture, without the buffer |
| `b0d0ea2eabac` | 11-28 19:32 | LIMPO |  | nvidia-fork/pr-2764 | Copystat: the counted-block test keeps its block alive (black_box), so an optimised build cannot drop the allocation |
| `2a4aafc37389` | 11-28 19:31 | LIMPO |  | nvidia-fork/pr-2764 | Timeline: VICTORY_TIMELINE writes what it has when no present comes for 10 s (VICTORY_TIMELINE_STALL, 0 off) |
| `95f6ef0f08de` | 11-28 19:31 | LIMPO |  | nvidia-fork/pr-2764 | Two planes: read sRGB planes as plain UNORM so the scene's bytes reach the screen unchanged |
| `f985ed158e91` | 11-28 19:31 | LIMPO |  | nvidia-fork/pr-2764 | Host: log the time from process start to the first presented frame |
| `3040c4899cff` | 11-28 19:31 | LIMPO |  | nvidia-fork/pr-2764 | Capture: saved frames go ahead with their present and a thread writes the PNG (VICTORY_CAPTURE_AHEAD=1) |
| `3f054e46778d` | 11-27 17:51 | LIMPO |  | trustno1/pr-923-upload-pool | fix(gpu): present to the title's window, not a pseudoconsole's 0x0 window |
| `5105949d0a8b` | 11-26 19:33 | LIMPO |  | wasler/v6-fast | perf(gpu): port flamingo mirror_unmarked and fxceless page_writes black-face fix |
| `9a791323ba32` | 11-26 15:46 | LIMPO |  | trustno1/pr-923-upload-pool | 1440p output for the Series X retail image (from DexNom's fork) |
| `8699d96a2371` | 11-25 23:31 | LIMPO |  | belobug/a-publier | GPU: count a frame after the swap chain accepts the present |
| `afd84de12f08` | 11-25 15:43 | LIMPO |  | trustno1/pr-923-upload-pool | Loader: render scale, own upscaler and watchdog title patches |
| `39185a22d722` | 11-25 05:28 | LIMPO |  | fqy | gfx10: resolve the opcode name once, at decode time (ported from upstream 9e5c130, translation -4..-8%) |
| `d214807a3a34` | 11-24 22:22 | LIMPO |  | fqy | GPU: 16-bit float RGBA stands in for R9G9B9E5 render targets |
| `97c8783f4a26` | 11-24 17:26 | LIMPO |  | wbkepler | GPU: keep A8_UNORM out of the R8 typeless family |
| `7ecc6209b8b3` | 11-23 21:01 | LIMPO |  | muhammed/pr-integration | README: the first screen stays black for a while when the game is on a hard drive |
| `4e5906404fd0` | 11-29 17:52 | CONFLITO (fidelityfx.rs) |  | tropabxd/nvidia-rt5 | FidelityFX: VICTORY_FSR_RESET=1 runs the title's own upscaling with its history reset |
| `49f52c6cd842` | 11-29 17:52 | CONFLITO (ambient.rs) |  | tropabxd/nvidia-rt5 | Ambient: VICTORY_AMBIENT_FLOOR=<level> keeps bounce-lit interiors from going pitch black |
| `dac3ee7723d6` | 11-29 17:51 | CONFLITO (ambient.rs) |  | tropabxd/nvidia-rt5 | Ambient: only the resolve pass binds the depth table |
| `0ba02ea2efa4` | 11-29 14:50 | CONFLITO (native_1440p.rs) |  | tropabxd/nvidia-rt7 | Native size: monitors below 1440 lines or taller than 16:9 get 2560x1440 (start crash at +0x247af2d) |
| `33e9fed29322` | 11-29 06:38 | CONFLITO (native_1440p.rs) |  | nvidia-fork/pr-2993 | Native output: size the UI pool for 2560x1440 UI targets at every output size (#2055) |
| `33a9ee7460f9` | 11-29 00:22 | CONFLITO (shadow.rs,watch.rs,xmem.rs) |  | nvidia-fork/pr-2764 | Resolve zero-length release extents and page-align GPU-RO tracking |
| `a4335ec75c7b` | 11-28 23:52 | CONFLITO (host.rs) |  | nvidia-fork/pr-2764 | Present: the two-plane fallbacks release the presenter mutex first |
| `16576c03d050` | 11-28 23:43 | CONFLITO (native_1440p.rs) |  | nvidia-fork/pr-2764 | The output size follows the main monitor's shape by default: 2560x1440 on 16:9 as before, the same height and the monitor's shape otherwise (3440x1440 on 21:9, 5120x1440 on 32:9) |
| `8e81b84c55fe` | 11-28 23:33 | CONFLITO (native_1440p.rs,run.rs) |  | nvidia-fork/pr-2764 | Output size VICTORY_NATIVE_SIZE=WxH (default 2560x1440): a 3440x1440 picture for a 21:9 monitor; patched images cached by size |
| `941e6c60901d` | 11-28 23:16 | CONFLITO (fg_rect.rs) |  | nvidia-fork/pr-2764 | fg_rect: read depth with a stencil plane (R32G8X24 / D32_FLOAT_S8X24 views); say which format is unsupported |
| `e8e47e677c2c` | 11-28 23:16 | CONFLITO (README.md,host.rs,lifecycle.rs) |  | nvidia-fork/pr-2764 | Take Alt+Enter from DXGI on every swap chain; toggle borderless full screen instead |
| `5e014441e45a` | 11-28 23:15 | CONFLITO (translate.rs) |  | nvidia-fork/pr-2764 | perf: resolve shader dump directory once |
| `d4b73ec90c2b` | 11-28 22:19 | CONFLITO (draw.rs,host.rs) |  | nvidia-fork/pr-2764 | GPU: publish written depth planes before later draws in the same list |
| `de411dd3bec3` | 11-28 22:02 | CONFLITO (streamline.rs,fsr.rs) |  | nvidia-fork/pr-2764 | fix(gpu): route FSR display presents through Streamline |
| `d46475bfe874` | 11-28 19:32 | CONFLITO (queue.rs) |  | nvidia-fork/pr-2764 | Present: a frame that dropped draws after a whole one is held, the last whole one stays on screen, at most 2 s, behind VICTORY_HOLD_DROPPED=1 (off by default) |
| `dc5668e8d6e8` | 11-28 19:32 | CONFLITO (compose.rs) |  | nvidia-fork/pr-2764 | Present: two planes are put together in the scene's own format, not 8-bit |
| `62ddb99d9cc5` | 11-28 19:31 | CONFLITO (pipeline.rs) |  | nvidia-fork/pr-2764 | Pipelines: VICTORY_HELD_FRAME_MS=<ms> stops pipeline waits once a frame has gone that long without a present, so a cold library never holds it to the title's 30 s watchdog |
| `930f25ce5584` | 11-28 19:31 | CONFLITO (behind.rs) |  | nvidia-fork/pr-2764 | Submit line: VICTORY_FOLD_FORCE_MS=n lets a present go past a submission whose lists are not translated after n ms, so a long driver create never holds the frame past the title's 30 s watchdog |
| `95e65e6f7426` | 11-28 19:09 | CONFLITO (queue.rs) |  | nvidia-fork/pr-2764 | queue: release_at_present reads the (address, line) pairs of #1597's WAITING |
| `8212e47ed715` | 11-28 18:52 | CONFLITO (host.rs,pool.rs,residency.rs) |  | nvidia-fork/pr-2764 | victory-gpu: clippy clean, and present_planes lets the presentation lock go before it calls itself again |
| `605502e39068` | 11-28 18:43 | CONFLITO (host.rs,shadow.rs) |  | nvidia-fork/pr-2764 | Add opt-in Ryzen submission fast paths and per-present CSV capture |
| `d1185a4f1f92` | 11-28 18:34 | CONFLITO (host.rs) |  | nvidia-fork/pr-2764 | victory-gpu: test that packed-float single planes are presented (fails on main) |
| `1836413d424b` | 11-28 18:34 | CONFLITO (compose.rs,host.rs) |  | nvidia-fork/pr-2764 | victory-gpu: present a single R11G11B10_FLOAT or R9G9B9E5 plane through the compositor |
| `1732bb2be693` | 11-28 16:09 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: RT black gap is in-process PSO priority, not a missing catalog |
| `9e61270f5756` | 11-28 16:03 | CONFLITO (streamline.rs) |  | nvidia-fork/pr-2764 | Frame generation: an upscaled 3D scene opens the movie gate (#1579) |
| `ce221d192d92` | 11-27 21:28 | CONFLITO (README.md,250-2611272120.zip") |  | fqy | picture fixes: add VICTORY_PROBE_RAYS=1 and VICTORY_PLANE_NOW=1 (violet vegetation / purple patches) |

(+69 nao listados; todos em `runs\state\upstream-backlog.json`)

## CACHE / PIPELINES (aquecimento, PSO) (79; LIMPO: 12; NOVOS: 0)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| `8d1bd1de7082` | 11-29 17:52 | LIMPO |  | tropabxd/nvidia-rt5 | Pipelines: VICTORY_PSO_BUDGET_WATCH=1 logs a VRAM budget drop right after a pipeline is made |
| `543482c9f097` | 11-29 03:57 | LIMPO |  | nvidia-fork/pr-2764 | Distinguish an explicitly empty shader policy from its unset default in cache keys |
| `63be24fbfb23` | 11-28 19:31 | LIMPO |  | nvidia-fork/pr-2764 | Pipeline library: a save the host has no memory for waits for a later one instead of aborting the process |
| `5ed66db74f6d` | 11-27 17:29 | LIMPO |  | trustno1/pr-923-upload-pool | victory warm: pipelines left out or refused are not written down as done |
| `fce28693dce3` | 11-26 21:32 | LIMPO |  | belobug/a-publier | Translate: --warm uses every logical core by default, as --jobs says |
| `7fa0e958e894` | 11-26 18:19 | LIMPO |  | trustno1/pr-923-upload-pool | Pipelines with static samplers are not loaded from the pipeline library |
| `9b7dc77d9a59` | 11-26 14:56 | LIMPO |  | belobug/a-publier | Honor both host wave override names in translate and translate --warm |
| `c6ff045f2f52` | 11-26 14:00 | LIMPO |  | belobug/a-publier | Report warm worker startup failures without marking pipelines as bad |
| `49e9f56b4709` | 11-25 17:21 | LIMPO |  | klbf/beta | Stop scanning shader inputs when the warm-up time budget expires (#7) |
| `4539fd116536` | 11-25 15:06 | LIMPO |  | anyxboxx/main | GPU: a host pipeline library under Wine, and the early pipeline list kept without one |
| `06161b91f26c` | 11-25 07:07 | LIMPO |  | vitoriabr | hle: remove duplicate warm_shader definition after PR #6 merge |
| `adacc9ca66d7` | 11-24 14:18 | LIMPO |  | bittertea/fix/agility-win10-wip | Log every refused graphics PSO's description fields |
| `10016f4f1eed` | 11-29 17:52 | CONFLITO (play-foxhound.ps1) |  | tropabxd/nvidia-rt5 | play-foxhound: -PreloadAll warms every pipeline the title declared, -SkipRayWork leaves out ray-tracing feeds |
| `30a368947c4b` | 11-29 17:06 | CONFLITO (pipeline.ps1) |  | tropabxd/workspace-docs | Workspace 29/11 17:08: arvore nvidiafork3 (C3: hotfix + PRs #3067 #3063 #3058 #2993 + NAN_SCRUB, com INVERTED_MISS/COHERENT_GLC/LOOP_LIMIT ligados) registrada por tools/register_fork_tree.py (regra 26); warm_fork.ps1 aceita -Exe e -Cache |
| `32b386699ed2` | 11-29 14:50 | CONFLITO (main.rs,warm.rs) |  | tropabxd/nvidia-rt7 | Preload: a short used-pipeline list no longer skips the full warm-up (#3156) |
| `815f58ced530` | 11-29 10:03 | CONFLITO (draw.rs,sampler.rs) |  | nvidia-fork/pr-2764 | perf(gpu): deduplicate host ID3D12RootSignatures and cache OPTIONS19 |
| `5c99a71634f5` | 11-29 09:10 | CONFLITO (play-foxhound.ps1) |  | nvidia-fork/pr-2764 | Launcher: warm used pipelines with the active play profile |
| `2c73ed9e451c` | 11-29 02:54 | CONFLITO (translate.rs) |  | nvidia-fork/pr-2764 | Run singleton shader warm-up jobs inline; retain parallel packed-container translation |
| `9232da792bfc` | 11-28 23:16 | CONFLITO (warm.rs,findings.md) |  | nvidia-fork/pr-2764 | Store warm --used pipelines in the library; exe-free warm mark (VICTORY_WARM_SHARED) |
| `a41ea132b323` | 11-28 19:47 | CONFLITO (library.rs) |  | nvidia-fork/pr-2764 | Pipeline library: shared folder (VICTORY_LIBRARY_DIR) with a writer lock |
| `b6212c333a25` | 11-28 19:39 | CONFLITO (device.rs,list.rs,shader_cache.rs) |  | nvidia-fork/pr-2764 | wave-4: shader cache keys the translator switches #1504/#1537/#1538 added; #1510's slot tests follow the code |
| `4178f289ab72` | 11-28 19:31 | CONFLITO (library.rs) |  | nvidia-fork/pr-2764 | Pipeline library: VICTORY_LIBRARY_SAVE_MADE=N saves a library under 64 MB at launch in a burst too once N pipelines were added, so a cold run that dies keeps what it made (off by default) |
| `daf6372fc57c` | 11-28 16:15 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: close the PSO-priority ray-tracing run at 1.7 fps |
| `e0eb858c3680` | 11-28 16:14 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: heavy frames stay slow after PSO compile drains |
| `1732bb2be693` | 11-28 16:09 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: RT black gap is in-process PSO priority, not a missing catalog |
| `7b6b7674ae38` | 11-28 16:02 | CONFLITO (ESTADO-20261128.md) |  | tropabxd | docs: texture slowness with ray tracing is residency and PSO, not the upload pass |
| `aabccbbb5ba4` | 11-28 15:10 | CONFLITO (COOLFOX-NOTES.md) |  | tropabxd | docs: reject MinLOD experiment by warm metrics |
| `35f045cbd16e` | 11-27 20:47 | CONFLITO (README.md,250-2611272045.zip",216.txt") |  | fqy | package scarlett-fox-ΘÇÜτö¿-2611272045: 5-step numbering (path/check/first/prewarm/play), docs synced |
| `8fc22547c81a` | 11-27 18:44 | CONFLITO (play.rs,host.rs,menu.rs) |  | trustno1/pr-923-upload-pool | Frames shown as soon as presented, underwater shader back, warm-up restart only with frame generation |
| `aa7dd7025033` | 11-27 17:29 | CONFLITO (menu.rs) |  | trustno1/pr-923-upload-pool | warm-up: no restart unless the mark went down |
| `10862a6d87b0` | 11-27 10:43 | CONFLITO (.gitignore,README.md,main.rs) |  | trustno1/pr-923-upload-pool | Windows 10 runtime, F1 preload fix, AMD FSR download, warm-up restart, MFG Unlocker notice |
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

(+34 nao listados; todos em `runs\state\upstream-backlog.json`)

## WAVE64 / LANES (231; LIMPO: 18; NOVOS: 0)

| commit | quando | aplica | T | branch | assunto |
|---|---|---|---|---|---|
| `99b285525b4c` | 11-28 20:06 | LIMPO |  | nvidia-fork/pr-2764 | Textures: skip unchanged linear plane uploads and lockless-first plane reads (VICTORY_PLANE_SAME, VICTORY_PLANE_PIN, from FoxHound v0.8) |
| `5dde88285e0d` | 11-28 19:34 | LIMPO |  | nvidia-fork/pr-2764 | Two-plane presents: VICTORY_COMPOSER_ASIDE=1 makes the composer on a thread of ours and shows the first plane alone until it is, so the present thread never makes a pipeline in the driver |
| `6fa48d974c6c` | 11-28 19:34 | LIMPO |  | nvidia-fork/pr-2764 | Present: log the planes the title passes when their number changes (diagnostics) |
| `95f6ef0f08de` | 11-28 19:31 | LIMPO |  | nvidia-fork/pr-2764 | Two planes: read sRGB planes as plain UNORM so the scene's bytes reach the screen unchanged |
| `c4cc5453d68c` | 11-28 15:11 | LIMPO |  | nvidia-fork/pr-2764 | Shaders: a quad read in divergent flow takes its own value where the lane it reads is not running |
| `eeb17cca7024` | 11-26 15:46 | LIMPO |  | trustno1/pr-923-upload-pool | Volumetric light on 32-lane hosts: widen its two tiled programs |
| `9cc531592906` | 11-26 11:46 | LIMPO |  | r4tedx/cool/play-1 | GPU: the BVH builder stays held back on hosts without 64-lane waves |
| `f110b5775b49` | 11-26 10:17 | LIMPO |  | trustno1/pr-923-upload-pool | feat(diagnostics): load matching paired Wave32 shaders |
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
| `e8d41e800ea1` | 11-30 06:39 | CONFLITO (HIPOTESES.md,STATE.md,history.csv) |  | tropabxd/workspace-docs | Docs 30/11 06:45: H19/H19b - o custo da imagem completa concentra na coleta de sondas de luz (irradiance gather 62->283 com GS no BVH); sem switch; candidatos Wave32 e pergunta ao fork |
| `2ae935e5157e` | 11-29 17:52 | CONFLITO (shader_cache.rs,lower.rs,wave64_tests.rs) |  | tropabxd/nvidia-rt5 | Shaders: VICTORY_WAVE_ZERO_MASK=1 lowers an identically empty lane mask without a half-wave exchange |
| `a4ec4f0d7c49` | 11-29 17:51 | CONFLITO (mod.rs,fold.rs) |  | tropabxd/nvidia-rt5 | Shaders: a wave64 compute program is folded before the wave-wide and approximate forms (foliage flickered from an empty shader cache) |
| `788fe236f716` | 11-29 10:01 | CONFLITO (lower.rs,wave64_tests.rs) |  | nvidia-fork/pr-2764 | fix(shader): guard divergent wave64 loop latches and fence flat UAV barriers |
| `5c262d7b296c` | 11-29 06:38 | CONFLITO (fold.rs) |  | nvidia-fork/pr-2993 | Shaders: wave64 folding is off unless VICTORY_WAVE_FOLDED=1 |
| `5c8063ed20db` | 11-29 04:38 | CONFLITO (mod.rs) |  | sixmoon/main | Translate the GPU particle emitters and the projected decal trails on 32-lane GPUs |
| `c884d3a6378c` | 11-29 04:10 | CONFLITO (lower.rs,mod.rs) |  | sixmoon/main | Translate the underwater volumetrics and the hair shadow masks on 32-lane GPUs |
| `16648ce65860` | 11-29 03:55 | CONFLITO (mod.rs) |  | sixmoon/main | Water: its volumetric light without tiles and for volume portals alone translate on 32-lane hosts |
| `a4335ec75c7b` | 11-28 23:52 | CONFLITO (host.rs) |  | nvidia-fork/pr-2764 | Present: the two-plane fallbacks release the presenter mutex first |
| `b4e8a757173d` | 11-28 23:27 | CONFLITO (lower.rs,mod.rs) |  | nvidia-fork/pr-2764 | Shaders: the ray-tracing structure builder's three wave64 programs on 32-lane hosts |
| `941e6c60901d` | 11-28 23:16 | CONFLITO (fg_rect.rs) |  | nvidia-fork/pr-2764 | fg_rect: read depth with a stencil plane (R32G8X24 / D32_FLOAT_S8X24 views); say which format is unsupported |
| `c2caea834845` | 11-28 22:52 | CONFLITO (mod.rs) |  | nvidia-fork/pr-2764 | shader: SafeSingleWave widening for 64-lane compute shaders and IC SH integration |
| `8f0a0c2480d2` | 11-28 22:39 | CONFLITO (shader_cache.rs,intersect.rs,lds.rs) |  | nvidia-fork/pr-2764 | Shaders: wave64 programs folded exactly onto 32-lane hosts (VICTORY_WAVE_FOLDED, on) |
| `5ed4465ba629` | 11-28 22:25 | CONFLITO (lower.rs) |  | nvidia-fork/pr-2764 | Shaders: fix ds_bpermute_b32 lane selection on Wave32 hosts |
| `d4b73ec90c2b` | 11-28 22:19 | CONFLITO (draw.rs,host.rs) |  | nvidia-fork/pr-2764 | GPU: publish written depth planes before later draws in the same list |
| `6bb83a7f95c0` | 11-28 21:26 | CONFLITO (wave64_tests.rs) |  | nvidia-fork/pr-2764 | Shaders: preserve symbolic lane provenance in whole-wave sections |
| `c27a20ab2d55` | 11-28 19:49 | CONFLITO (shader_cache.rs,lower.rs) |  | nvidia-fork/pr-2764 | Shaders: VICTORY_UNIFORM_LOADS, a first-lane read of a buffer load from a uniform address and a slot nothing writes skips the two-wave exchange |
| `dc5668e8d6e8` | 11-28 19:32 | CONFLITO (compose.rs) |  | nvidia-fork/pr-2764 | Present: two planes are put together in the scene's own format, not 8-bit |
| `6b2b723d00b6` | 11-28 18:53 | CONFLITO (wave64_tests.rs) |  | nvidia-fork/pr-2764 | wave-4: close the test that #1537's merge left open in wave64_tests.rs |
| `8212e47ed715` | 11-28 18:52 | CONFLITO (host.rs,pool.rs,residency.rs) |  | nvidia-fork/pr-2764 | victory-gpu: clippy clean, and present_planes lets the presentation lock go before it calls itself again |
| `1836413d424b` | 11-28 18:34 | CONFLITO (compose.rs,host.rs) |  | nvidia-fork/pr-2764 | victory-gpu: present a single R11G11B10_FLOAT or R9G9B9E5 plane through the compositor |
| `d1185a4f1f92` | 11-28 18:34 | CONFLITO (host.rs) |  | nvidia-fork/pr-2764 | victory-gpu: test that packed-float single planes are presented (fails on main) |
| `31a46c486fbc` | 11-28 17:24 | CONFLITO (shader_cache.rs,lower.rs) |  | nvidia-fork/pr-2764 | Revert "Shaders: a quad read in divergent flow is a wave read of its lane" |
| `4c1642207443` | 11-28 17:19 | CONFLITO (shader_cache.rs,lower.rs) |  | nvidia-fork/pr-2764 | Shaders: a quad read in divergent flow is a wave read of its lane |
| `9bba2a208fce` | 11-28 16:56 | CONFLITO (shader_cache.rs,lower.rs,mod.rs) |  | nvidia-fork/pr-2764 | Shaders: a wave64 program no other form lowers on a 32-lane host takes the wave-wide form |
| `330273548139` | 11-28 13:44 | CONFLITO (shader_cache.rs,lds.rs,mod.rs) |  | nvidia-fork/pr-2764 | Shaders: a wave64 program the LDS analysis refuses falls back to the write-only shortcut (#1435) |
| `ce221d192d92` | 11-27 21:28 | CONFLITO (README.md,250-2611272120.zip") |  | fqy | picture fixes: add VICTORY_PROBE_RAYS=1 and VICTORY_PLANE_NOW=1 (violet vegetation / purple patches) |

(+186 nao listados; todos em `runs\state\upstream-backlog.json`)

## Issues e PRs atualizados desde 30/11 12:02 (Marvisak/VIctory)

Atualizados: 16 (limite de 100 por chamada). Relevantes para os nossos sintomas: 6.

| # | tipo | estado | atualizado (UTC) | titulo |
|---|---|---|---|---|
| [#3853](https://github.com/Marvisak/VIctory/pull/3853) | PR | open | 30/11 16:38 | Pipeline: deduplicate concurrent cache conversions with per-path gates |
| [#3901](https://github.com/Marvisak/VIctory/issues/3901) | issue | open | 30/11 16:07 | Series S on 6 GB GPUs: render scale is fixed at 2/3 (pool 2 OOM above it), LOD scale floored at 1.0, present backpressur... |
| [#3838](https://github.com/Marvisak/VIctory/issues/3838) | issue | open | 30/11 15:52 | RX 6750 GRE 12GB (RDNA2): world load ends in 0x887A0007 "no host list for a state prelude" or 0x887A0004 within ~70 s; p... |
| [#2220](https://github.com/Marvisak/VIctory/issues/2220) | issue | open | 30/11 15:45 | Compute pipelines with WaveSize(64) are refused on NVIDIA (wave32 only) → GPU hang |
| [#314](https://github.com/Marvisak/VIctory/issues/314) | issue | open | 30/11 15:38 | Host GPU device removed when entering the world on NVIDIA (RTX 4050 Laptop) |
| [#3897](https://github.com/Marvisak/VIctory/pull/3897) | PR | open | 30/11 15:08 | Shaders: per-thread LDS accesses need no fence in split wave64 |

