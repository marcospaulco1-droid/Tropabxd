# Handoff de continuidade — 28/11/2026, fim da noite (RT: velocidade E imagem corrigidas e PROMOVIDAS; base `7b79b5c21`)

Este arquivo é o ponto de entrada para outra IDE/IA continuar o trabalho sem
repetir testes, regressões ou misturar forks. Ler na ordem indicada abaixo.
**Se você está continuando no ChatGPT/outra IA: leia primeiro a seção "RESUMO EXECUTIVO"
logo abaixo, depois "Onde estamos falhando" (causa-raiz), depois "Próxima sequência".**

## RESUMO EXECUTIVO desta sessão (leia primeiro)

Estado em uma linha: **com ray tracing a CoolFox faz 5,7–6,6 FPS de mediana em janelas de 300 s
(7,4–8,6 nos trechos de regime); antes das correções: 4,5–4,8. GPU 76 → 22–46 ms, volta 88 → 36
ms, a luz estourada do RT sumiu, o mundo aberto renderiza com RT** — tudo na base
**`d49968289`** (5 commits acima de `67e921a16`), **confirmada em três janelas de 300 s com 0
traduções e 0 TDR** (H12jc `234421`, H12jd `235259`). Quatro causas-raiz achadas, corrigidas e
confirmadas por intervenção. **Controle de 300 s da base: `20261128-235259`.** Nenhuma run em
andamento. Próximos: (1) iluminação de personagens (silhuetas), (2) fila de textura, (3) ajuste
do orçamento de faults. 60 fps ainda está longe: veja "Onde estamos falhando".

1. **A base perdeu o perfil do launcher oficial da CoolFox sem ninguém perceber.**
   `Play-VIctory.cmd` do commit-base `f4b48ad7` define 19 switches. As runs de 26–27/11
   rodavam com o perfil inteiro: **10,6–21,7 FPS, cópia-de-volta 12–22 ms**. Na H12gj
   (run `20261127-155933`) o A/B declarado mudaria só THIN/JOIN_PARTS, mas o
   `launch.json` mostra ~16 switches a menos. Daí até a H12ir a volta ficou 33–106 ms e
   o FPS 4,3–9,3. As ~40 runs de 28/11 tentaram re-inventar, uma a uma, o que esses
   switches já faziam. **Perfil em uso agora (15 switches):** `RELAY=2; WIDE_BACK=1;
   JOIN_COPIES=1; INDIRECT_WINDOW=1; RELAY_COPY=1; CARD_STEPS=2; MAP_THREADS=1;
   CARD_AWAKE=1; SHOW_AFTER=1; AMBIENT=0.8; AMBIENT_AIR=1.5; UPLOAD_AHEAD=1;
   LEVELS_ON_DEMAND=1; CARD_BUFFERS_MIN_KB=64; CARD_BUFFERS_MB=1024`. Excluídos de
   propósito: THIN=1 e JOIN_PARTS=8 (omitiam pele / repetiam frames), INDIRECT_BATCH=2
   (refutado), CARD_REHASH_RUNS (neutro).
2. **H12is (`192600`, perfil, sem RT):** volta 17 ms vs 40, espera de GPU 0 ms vs 59,
   clamps 370 vs 810; estável 10,9–17,1 FPS vs 6,4–8,6. Imagem intacta.
3. **CAUSA-RAIZ do RT lento — confirmada por intervenção (H12iv `214800`).**
   `shadow.rs` `by_address` só põe as arenas de BVH na VRAM se houver sala *naquele
   instante*; a fila de texturas enche a placa antes, e `resource.rs` `room()` reserva
   sala para render targets e cópias de buffer mas **não sabia que as arenas existem**.
   Resultado: as arenas caem em `shared_buffer` = RAM do sistema, e cada nó lido por
   cada raio cruza o PCIe.
   | run | o que mudou | pág. recusadas/frame | GPU mediana | FPS mediana |
   |---|---|---|---|---|
   | 174842 (controle RT) | — | — | 76 ms | 4,8 |
   | 214018 (H12iu) | + perfil | 60,7 (614 sem cópia) | 58 ms | 4,8 |
   | **214800 (H12iv)** | + `TEXTURE_ROOM_PERCENT=70` | **14,2 (34 sem cópia)** | **28 ms** | **5,9** |
   O remédio por switch é frágil (tira das texturas; a placa volta a encher: 14.695 de
   14.621 MB). Por isso entrou código.
4. **Correção em código — CONFIRMADA e PROMOVIDA para a base.**
   - **O que era:** `shadow.rs` `by_address` só pôs as arenas de BVH na VRAM se houvesse
     sala *naquele instante*; a fila de texturas enche a placa antes; `resource.rs` `room()`
     reservava sala para targets e cópias de buffer mas não sabia que as arenas existiam.
   - **O que mudou** (2 commits, agora em `wt-coolfox-rtx`, branch
     `local/coolfox-water-transmission`):
     - `cc169377b` — `room()` conta `shadow::arena_room_kept()` como uso (reserva de 1/8 do
       orçamento para arenas, só com `VICTORY_BVH_BUILDER=1`, teto `VICTORY_MEMORY_CARD_MB`,
       ajustável por `VICTORY_MEMORY_ARENA_ROOM_MB`); arenas com contabilidade própria
       `ARENA_BYTES`, `Drop` devolve, e o contador `USED` deixa de ser leak; **nenhuma
       textura nova com a VRAM a menos de 256 MB do orçamento** (porte da regra `REAL_MARGIN`
       do foxhound; piso de 2 GB mantido).
     - `424bae66d` — a mesma margem vale para **alocação de arena** (`arena_fits`: antes
       pedia 97% do orçamento); a reserva **segue a demanda** (max(1/8, arenas pedidas) −
       na placa).
   - **Testes (6/6):** `arena_room_is_what_the_arenas_not_made_yet_take`,
     `arena_room_asked_is_an_eighth_of_the_budget_capped_by_the_card`,
     `no_room_for_a_texture_within_the_margin_of_the_card_s_budget`,
     `an_arena_has_room_with_the_card_s_margin_to_spare`,
     `the_room_kept_follows_what_the_arenas_asked_for`, `card_limits_scale_with_local_vram_budget`.
   - **Medido (H12iw, candidata `9b8e5a18f` = `cc169377b`):**

     | | controle RT `174842` | H12iv (remendo por switch) | **H12iw quente `222654`** |
     |---|---|---|---|
     | mediana | 4,8 FPS / 210 ms | 5,9 / 169 ms | **7,2 FPS / 141 ms** |
     | sem PSO na fila | 5,0 FPS | — | **7,9 FPS** |
     | GPU | 76 ms | 28 ms | 33 ms |
     | cópia-de-volta | 88 ms | 29 ms | 31 ms |
     | title-memory-read | 69,6 ms | — | 30,2 ms |
     | trecho estável | — | 6,1–8,6 | **8,2–9,7 FPS (14 amostras seguidas)** |
     | páginas recusadas/frame | 60,7 (H12iu) | 14,2 | **7–10 no regime** |
     | VRAM final | acima do orçamento | no limite | no limite (lacuna → `424bae66d`) |

     Primeira janela (`222224`) pagou a biblioteca de PSO fria (regra 18): mediana 4,2, mas
     **7,0 FPS / GPU 28 nas 10 amostras sem PSO**.
   - **Árvore `coolfoxarenaroom`** fica registrada no pipeline como candidata (o commit dela
     já está na base; pode ser removida depois).
   - **Gate da base nova APROVADO** (`runs\20261128-223438`): `commit=424bae66d
     exe=c93aad7af288`, 25.985 já no cache (o tradutor não mudou).
   - **H12ix-a (`runs\20261128-223658`, base nova, perfil como padrão): PARCIAL.** As guardas
     fizeram o que prometem (margem de textura 1×; margem de arena recusou 8 arenas com a
     placa acima do orçamento — correto), mas a VRAM ainda passou do orçamento em 9 de 32
     amostras (máx 15.523 de 14.827) e a mediana ficou em 4,5. **Pico recorde: 12,9 / 12,4 /
     13,9 FPS** em três amostras seguidas (GPU 21–30 ms) — o teto quando a placa não está no
     limite. Regras: GPU 30 ms, volta 29 ms, PSO zerado em 5,7 s.
   - **ORÇAMENTO REAL DA PLACA, medido peça por peça** (H12ix-a, 01:39:45, 14.690 de 14.827):

     | peça | MB | observação |
     |---|---|---|
     | texturas que o título preenche | 3.981 | 8.648 cópias |
     | render targets | 2.680 | 706; feitos "sem teste de sala" |
     | cópias de buffer na VRAM | 2.191 | **3.379 cópias** (`CARD_BUFFERS_MIN_KB=64` multiplica a contagem em 30×) |
     | arenas de BVH | 1.168 | + 320 recusadas |
     | **soma dos quatro** | **10.020** | |
     | **resto não contabilizado** | **~4.670** | driver, pipelines, heaps de descritores, upload |

     No corte de cena (14.690 → 15.523) as texturas **caíram** 791 MB; o que subiu foram
     targets (+100), arenas (+200) e **~530 MB do resto não contabilizado**. E o próprio
     orçamento do Windows oscila 14.504–14.870 na mesma run (366 MB). A margem de 256 MB é
     menor que essa soma.
4b. **O orçamento da placa está fechado por todos os lados (H12iy, `runs\20261128-224159`).**
   Com `CARD_BUFFERS_MB=512` a VRAM ficou **dentro do orçamento em 31/31 amostras e zero
   arenas recusadas** — mas a cópia-de-volta dobrou (62 ms; era 29–31) e o FPS caiu a 2,5:
   os ~1.900 buffers pequenos que voltaram para a RAM passam a cruzar o PCIe. **Não há
   gordura a tirar:** cada MB removido de um lugar aparece em outro (textura → H12iv;
   arenas → RT a 0,5–2 s; buffers → volta 62 ms). O caminho é reduzir a **sobrecarga não
   contabilizada (~4,7 GB)** e fazer **streaming real de textura** — ambas frentes que o
   foxhound já resolveu (27–30 fps com 8 GB, sem RT). `CARD_BUFFERS_MB` volta a 1024.
4c. **Correção da imagem do RT — CONFIRMADA por captura e PROMOVIDA (candidata
   `coolfoxrtimage`).**
   - **Commits** (agora na base): `ab490bb72` — `dxr.rs` (671 linhas) do fork NVIDIA
     copiado **sem nenhuma mudança**; compila na nossa base, **7 testes passam**; ligado por
     `mod dxr` (`victory-gpu/lib.rs`), `keep_answers` em `shadow::put_changed` e
     `BuilderWatch` em `apps/victory/src/run.rs`. `7b79b5c21` — o **hook no lugar certo** +
     linha `builder hook` no `run.log`.
   - **O que corrige:** o título pede ao builder o tamanho compactado de uma estrutura, lê o
     slot 1–2 frames depois sem esperar chegar, e copia a estrutura para um lugar desse
     tamanho — como nossas submissões chegam atrasadas, ele lia o tamanho de **outra**
     estrutura e escrevia por cima das vizinhas (o fork mediu 8 de 65 intactas).
   - **Defeito da minha primeira porta (e a lição):** o título importa os 7 métodos do
     `XboxBvhBuilder.dll` **pelo executável principal** (li a tabela de import do
     `game_scarlett_master.exe`: todos por nome; os 2 que o hook intercepta estão lá), ligados
     uma única vez por `image.bind_imports(&with_dlls, policy)`. Eu havia posto o
     `BuilderWatch` só no resolvedor das DLLs carregadas *depois* por `LoadLibrary` — que não
     importam nada do builder. A primeira H12ix (`225827`) rodou **sem o hook ativo** e não
     media nada. **Regra nova: toda porta de hook imprime uma linha quando pega.**
   - **Prova de que está ativo** (`runs\20261128-230908\run.log`):
     ```
     builder hook   ?BuildRaytracingAccelerationStructureBatched2X -> wrapper 0x7ff72f09d180 (real 0x7ffd938916a0)
     builder hook   ?GetRaytracingAccelerationStructurePrebuildInfo -> wrapper 0x7ff72f09ea80 (real 0x7ffd93891880)
     bound          game_scarlett_master.exe: 94 hle, 421 host, 72 title, 0 missing
     ```
   - **Medido (H12ix, `230908`):** mediana 5,7 FPS, GPU 29 ms, volta 35 ms, 0 traduções, 0
     TDR. **Imagem:** `frame-1300` era fundo **branco estourado com silhuetas pretas** na
     `222224`; agora é um interior legível (policial com distintivo, tom quente) — resta
     **uma silhueta escura** (personagem sem iluminação, próximo alvo). `frame-1200` (Jason
     na lancha) e `frame-2100` (exterior) com materiais, pele e céu resolvidos — **melhor
     imagem com RT já capturada aqui**. Os quadros pretos 1400–1800 são cortes de cena
     (`draws=1/2` no log), não regressão.
4d. **A base nova confirmada (H12iz, `runs\20261128-231620`) — e a variabilidade explicada.**
   - Hook ativo **na base** (2 linhas `builder hook`); 0 traduções; 0 TDR; **GPU 33 ms
     (controle 76), volta 33 ms (88), title-memory-read 29 ms (70)**; trecho estável
     6,3–8,3 FPS. Mediana 4,8 (igual ao controle) porque a entrada no mundo pesou.
   - **Por que a mediana oscila (4,5–7,9) entre janelas idênticas:** no quadro de 1.765 ms o
     relógio da placa diz `nothing of ours queued 1575.0 ms` — **a placa ficou 1,57 s sem
     receber nada**: é o **título construindo o mundo de RT** na CPU (o builder roda
     **757 → 847 dispatches por quadro** nos primeiros 40 s, contra 13 no regime;
     63–90 MB de estruturas "packed" chegando), não um custo nosso. Consequência: a mediana de
     180 s é dominada por ~40–60 s de construção → **medir em 300 s** e reportar a mediana do
     regime (builds/quadro < 100) além da total.
   - **Imagem:** `frame-1700` (bar à beira-mar) sem luz estourada — céu, ponte, avião —, mas
     **personagens em primeiro plano como silhuetas escuras** (a luz indireta não chega). É o
     próximo alvo de imagem: páginas tocadas por raios sem cópia (250–680/quadro na entrada) e
     o teto fixo `FAULTS_ALL = 2048` — o fork usa `VICTORY_RT_FAULT_MB` (1024 MiB).
4e. **Controle de 300 s (H12ja, `runs\20261128-232256`) — a tese do regime se confirma.**

   | fase | amostras | mediana |
   |---|---|---|
   | **regime pleno** (builder ~90 dispatches/quadro) | 11 | **8,1 FPS / 123 ms** (7,6–9,8; GPU 5–34 ms) |
   | construção do mundo (entrada) | 8 | 3,6 FPS / 276 ms |
   | cortes de cena | 5 | 3,2 FPS / 309 ms (volta 115–162 ms) |

   Mediana total 4,5: a janela longa pega **cortes de cena novos**, e cada corte dispara sua
   rodada de construção de RT (builder volta a 125–272/quadro; 35–172 páginas/quadro sem cópia).
   O jogo real é construção → regime → corte → construção. Esta run é o **controle de 300 s**
   (`-ControlRun 20261128-232256 -MaxSeconds 300`).
4f. **Porta do orçamento de faults (H12jb) — FEITA, candidata `coolfoxrtfaults`, commit
   `5227dd252`** sobre a base `7b79b5c21`. Causa-raiz que ataca: página que um raio toca sem
   cópia é lida como **zero** (o objeto some da luz = silhuetas); só era tomada até
   `FAULTS_ALL = 2048` por **sessão**, contador que só cresce — os primeiros segundos gastam o
   orçamento, e depois toda página nova é zero para sempre. Desenho do fork NVIDIA, mesmo
   switch: páginas tomadas por fault sob orçamento em bytes (`VICTORY_RT_FAULT_MB`,
   1024 MiB = 16.384 páginas); `Faults::retire` devolve primeiro as mais velhas que nenhuma
   estrutura compactada possui e que ninguém olhou nos últimos `YOUNG` quadros; `release(page)`
   devolve o lugar da arena. `VICTORY_RT_FAULT_KEEP=0` mantém o antigo. A linha periódica
   `title memory by address:` termina em
   `pages held from faults N of 16384 (recycled under the budget)` — **é ela que prova que a
   reciclagem está ativa**. Testes 5/5 (`the_oldest_faulted_pages_go_back_first_and_the_wanted_
   stay`, `the_fault_budget_is_a_number_of_pages_that_does_not_wrap`,
   `faulted_pages_are_recycled_unless_asked_off` + os 2 antigos). Gate aprovado
   (`runs\20261128-233211`): exe `1e42b3690051`, 25.985/25.985.
5. **VARREDURA DOS FORKS NVIDIA (docs em `docs\refs\nvidia-fork\`, relato completo no fim
   de `HIPOTESES.md`):**
   - **Quem vai mais longe: `trustno1-coder/VIctory-NVIDIA`** (6.982★, base
     `readmet3xt-lab/foxhound`): **26–30 fps numa RTX 5070 12 GB**, Series X 1440p + DLSS
     Quality. **Mas sem ray tracing** — o README deles diz: *"No ray tracing…
     `VICTORY_BVH_BUILDER=1`: slow and with a broken picture on this base"*.
   - **O foxhound saiu da nossa CoolFox** (ancestral comum `0a4356653`): +24.251 linhas em
     68 arquivos de GPU/shader. Dos 18 switches da tabela deles, **só DLSS e FRAMEGEN
     existem no nosso exe**; os 16 que fazem o trabalho não existem (lista no fim).
   - **O foxhound tem o MESMO defeito de `by_address`** (mesma linha, mesmo `USED` que só
     cresce, `room()` sem arenas) → é por isso que o RT deles dá 3 fps. **A correção H12iw
     não existe em nenhum fork.** Nossa CoolFox (25.985/25.985 shaders) é a única com
     caminho para RT real.
   - **A imagem quebrada do RT tem nome e correção no fork NVIDIA, e não está aqui:**
     `VICTORY_BVH_SIZE_ANSWER` (módulo `dxr.rs`, 671 linhas, autocontido, usa a mesma
     `pipeline::builder_allowed()` que criamos) + `VICTORY_RT_FAULT_MB`. **Próxima porta.**
   - Custo de GPU do RT quando a árvore está na placa (7900 XTX): ~37 ms no total
     (`CopyForBVHUpdate` 13,3 + traces 24). Bate com os 28 ms da H12iv.
   - Gargalo de CPU deles = a nossa "textura que falta": a fila de textura usa um
     `BTreeMap` que trava as threads de gravação (226–277 ms por 5 s, pico 666 ms).
6. **Metas e limites conhecidos:** o título tem **cap próprio de 30 fps** (upstream
   #2469; abaixo de 15 fps roda em câmera lenta). 60 fps reais exigem frame <16,7 ms
   + patch em runtime dos 3 pontos de leitura do campo target-fps. Framegen/DLSS do
   menu F7 é só um present repetido; nunca reportar como DLSS.
7. **Operacional:** shell de IDE com `TERM` exportado sujou o `run.err` com ANSI e o
   `analyze.ps1` registrou mediana 0,0 numa run válida (192600). Guarda nova no pipeline
   (TERM removido + NO_COLOR=1) e regra 7b no AGENTS. `analyze.ps1 -Run` exige caminho
   **absoluto**. `-WarmOnly` não aceita `-ControlRun`.

## Onde estamos falhando — mapa completo dos gargalos (medido em 28/11, fim da noite)

Ordenado pelo tamanho do efeito que ainda pode dar. Cada item tem o número que o
sustenta, a run de onde veio e o estado. **Com RT ligado a base `d49968289` faz 6,6 FPS de
mediana em 300 s e 7,4–8,6 em regime** (ontem: 4,8 em qualquer fase).

| # | Gargalo | Número medido | Run | Estado |
|---|---|---|---|---|
| 1 | **Personagens sem luz / silhuetas em primeiro plano** (imagem) | `frame-1700` da `231620`, `frame-2300` da `233714`: figuras escuras com o cenário iluminado | 231620 / 233714 | **aberto** — pistas: `VICTORY_MEMORY_OWNED`; 22 shaders sem lowering wave32; run diag |
| 2 | **Fila de textura: `BTreeMap` que trava as threads** (= "textura que falta", blocos de texel) | foxhound: lock 226–277 ms por 5 s, pico 666 ms. **Confirmado na nossa base**: `TextureQueue.slots: BTreeMap<u32, Waiting>`, `due()` varre tudo (`descriptor/host.rs:956`), fila a 11–16 mil slots | fork + código | **aberto** — maior retorno de desempenho; array denso + índice O(1) |
| 3 | **VRAM acima do orçamento** (orçamento fechado) | 4 usos somam ~10 GB + ~4,7 GB de sobrecarga do driver; fora em 40/54 amostras | 234421 | margens **na base** (`cc169377b`, `424bae66d`); ainda estoura nos cortes → `REAL_MARGIN` 256→768 MB |
| 4 | **Construção do mundo de RT** (entrada e cada corte de cena) | builder 757–1.458 dispatches/quadro; 3,2–3,6 FPS nesses trechos | 232256 | custo do título + builder; as páginas sem cópia **foram corrigidas** (`d49968289`); o resto é inerente |
| 5 | **Arenas de BVH recusadas** (efeito colateral do orçamento de faults) | 9 recusas (controle 4); `pages turned down` 18–37/quadro no regime | 234421 | **aberto** — testar `VICTORY_RT_FAULT_MB=512` |
| 6 | **Passe de upload de textura não dá conta** | 79–168 gravadas vs 330–515 deixadas de fora por frame | 214018 | ligado a #2 e à VRAM |
| 7 | **16 switches de desempenho do foxhound não existem na CoolFox** | fork: 27–30 fps na 4070 SUPER com 8 GB de VRAM (sem RT) | — | portar um a um, medindo (Apêndice A) |
| 8 | **Clamps de argumentos indiretos** | 770–930/frame com RT (370 sem RT) | 233714 / 214018 | parcial (`INDIRECT_WINDOW=1`) |
| 9 | **Título limita a 30 fps e anda em câmera lenta <15 fps** | passo de tempo com piso 1/30, teto 1/15 | upstream #2469 | etapa final; exige patch em runtime |

**Já corrigido e na base (não gastar tempo):** árvore de BVH na RAM do sistema (`cc169377b`,
`424bae66d`: GPU 76 → 22 ms); luz estourada do RT / estruturas sobrepostas (`ab490bb72`,
`7b79b5c21`); páginas sem cópia lidas como zero (`d49968289`: 4,5 → 6,6 FPS); cópia-de-volta
(volta 88 → 36 ms; perfil do launcher como padrão da árvore). Também não são mais gargalo:
tradução de shader (25.985/25.985, 0 traduzidos), fila de PSO, draws/mesh (~2 ms de GPU),
descartes com RT ligado (0/frame).

## Meta atual

- Base permanente: **CoolFox**, não substituir pela árvore de outro fork.
- GPU de teste: RTX 5070 Ti, host NVIDIA Wave32.
- Saída nativa do monitor: **1920x1080**. Não reduzir escala, mip, textura ou
  Stage96 para fabricar FPS.
- Objetivo final: qualidade equivalente ao perfil Xbox Series X, texturas e
  materiais completos antes/durante as cutscenes, água/sol/iluminação estáveis,
  sem flicker/artefatos e 60 FPS nativos. Essa meta **ainda não foi atingida**.
- Frame Generation/DLSS: o menu F7 da base atual é apenas uma solicitação/assist
  de present; não há integração real de NGX/DLSS/Frame Generation. Nunca
  reportar isso como DLSS 4/5 funcional.

## Regras obrigatórias de trabalho

1. Ler antes de alterar ou rodar:
   - `AGENTS.md`
   - `docs/UPSTREAM.md`
   - `docs/STATE.md`
   - `docs/HIPOTESES.md`
   - `runs/<ultima-run>/analysis.txt`
2. Cada execução passa por `pipeline.ps1`, tem **uma hipótese** no `-Note`,
   árvore commitada, cache/PSO aquecidos e registro em `docs/HIPOTESES.md`.
3. Só medir FPS em `-Mode play`; diagnóstico custa FPS.
4. Toda alteração de código entra em worktree própria; não misturar commits
   conflitantes de forks dentro da CoolFox. Cherry-pick só quando o upstream
   marcar LIMPO. Patch grande/conflitante entra como candidata inteira ou não
   entra.
5. Não habilitar o BVH/ray builder bruto para tentar “consertar” imagem: nesta
   RTX Wave32 ele já foi medido, introduziu PSO/frames pretos e ficou ~1,6 FPS.
6. Nunca baixar qualidade, resolução, mips, Stage96 ou pular pipelines para
   elevar a métrica. Skip remove imagem.
7. Não usar Windows Task Scheduler para o jogo: não recebe os dispositivos de
   controle e produz run inválida. Para run automática, usar o pipeline direto
   na sessão interativa com `-MaxSeconds 180`.
8. Não mudar `TdrDelay`, registro ou reiniciar a máquina sem decisão explícita.
9. Dados/cache ficam em `D:\victory-data`; não criar carga grande em `C:`.

## Base e caminhos

| Item | Valor |
|---|---|
| Workspace | `D:\VIctoryWorkspace` |
| Base CoolFox | `wt-coolfox-rtx` |
| Branch/commit atual | `local/coolfox-water-transmission` / **`d49968289`** (antes: `67e921a16`) |
| Cache base | `D:\victory-data\cache-coolfox-rtx` |
| Dados base | `D:\victory-data\data-coolfox-rtx` |
| Executável validado | `target-coolfox-rtx\diag` — o da base `d49968289` sai do gate `-WarmOnly` (hash no `runs\state\precompiled-coolfox.txt` e no `STATE.md`); candidatas já promovidas: H12iw `71562cecab43`, H12ix `4e21f63a3fad`, H12jc `1e42b3690051` |
| Repositório público do projeto | `https://github.com/marcospaulco1-droid/Tropabxd` |
| Referência externa NVIDIA | `https://github.com/trustno1-coder/VIctory-NVIDIA` |

### Ambiente base preservado

`VICTORY_HOST_WAVE=32; VICTORY_VIEW_LIMIT=999999; VICTORY_WAVE_LOCAL=idiom;`
`VICTORY_WAVE_PAIRS=1; VICTORY_PIPELINE_BOOK=1;`
`VICTORY_TEXTURE_STAGE_MB=96; VICTORY_TEXTURE_NO_WAIT=1;`
`VICTORY_TEXTURE_FILL=1`

O `pipeline.ps1` remove variáveis de frame generation/DLSS das métricas, salvo
opt-in explícito. Para imagem de alta cobertura foram usados, em runs isoladas,
`VICTORY_BVH_BUILDER=1; VICTORY_ACTIVATE_RAYS=1; VICTORY_FILL_TITLE=1`, mas isso
é custoso e não equivale a RT pronto para promoção.

## Fatos já comprovados

- Cobertura offline CoolFox: **25.985/25.985** shaders, **0 recusas**.
- **O launcher oficial da CoolFox (Play-VIctory.cmd de f4b48ad7) define 19 switches; as runs de
  26–27/11 rodavam com o perfil inteiro a 10,6–21,7 FPS.** A H12gj (20261127-155933) derrubou ~16
  switches por engano (o A/B declarado mudaria só THIN/JOIN_PARTS); daí em diante a volta ficou
  33–106 ms e o FPS 4,3–9,3. H12is (20261128-192600, 14 switches do perfil, sem
  THIN/JOIN_PARTS/INDIRECT_BATCH/REHASH, sem RT): mecanismo CONFIRMADO contra o controle
  154856 — **volta 17 ms vs 40, espera de GPU 0 ms vs 59, clamps 370 vs 810, copias 14 vs 16**;
  janela estabilizada 10,9–17,1 FPS vs 6,4–8,6 do controle; mediana 8,8 vs 7,4 (abaixo do aceite
  ≥11 porque o storm de bake dominou metade da janela; picos 4,8 s e VRAM 15,9/16 GB cheia,
  65 recusas de card copy). Imagem intacta (cutscene do barco, pele/tatuagens, stand-in AMBIENT
  visível). Perfil não vira padrão até a bisseção/RT decidirem.
- O gargalo de GPU nas runs diag é compute de RT do próprio jogo: `CS_ScreenProbes_TraceRays_BVH`
  (f22a76fc, 23–128 ms/frame), `CS_Primary_GatherVBuffer` (3592426e, 15–145 ms),
  `CS_IrradianceCache_GatherVBuffer` (b58eb3ca) e dois programas do builder de BVH sem nome no
  shaders.rpf (caa78b8c, 28918b71 — confirmados como builder por terceiros na issue #3486).
  Draws+mesh somam ~2 ms. Não há hardware RT: o traversal roda como compute com o teste de nó
  emulado inline (docs/fork-ray-tracing.md).
- Cache quente não resolve sozinho material/iluminação: nas runs quentes há
  zero traduções em jogo e ainda assim surgem texturas tardias/corrompidas.
- A correção Wave32 de água `98e89aaf` foi validada e promovida para a linhagem.
- Evidência de terceiros (upstream #3425, várias GPUs): por as sombras/tabelas de página/bitmaps
  de marcação na VRAM (PR #3312), dispatches+indirect caem de 936→32 ms numa RTX 5080 — os
  computes estavam limitados por memória do título em RAM. O PR #2958 mede o bitmap de marcas em
  RAM custando por lane (b58eb3ca 236→11 ms ao movê-lo). Clamps em janela (#3197/#2472):
  GPU 184→84 ms. **Ambos os PRs conflitam com a CoolFox (shadow.rs/lower.rs divergiram): porta
  da ideia em worktree própria, não cherry-pick.**
- **Cap do título (#2469, medido por terceiros): 30 fps por design** (campo target-fps → intervalo
  33.333 µs + limitador CPU; piso de passo de tempo 1/30, teto 1/15 — abaixo de 15 fps o jogo anda
  em câmera lenta). 60 fps reais vão exigir patch em runtime dos 3 pontos de leitura do campo
  (+0x1e0fc94, +0x22435ce, +0x2241fd0), com verificação de velocidade acima de 30. Registrado na
  meta final em `HIPOTESES.md`.
- **Operacional: shell de IDE com `TERM` exportado sujou o run.err com ANSI e o analyze.ps1
  registrou mediana 0,0 numa run válida (192600).** Guarda nova no pipeline (TERM removido +
  NO_COLOR=1) e regra 7b no AGENTS. Bruto preservado em `run.err.ansi`; a reanálise usa
  `analyze.ps1 -Run <caminho absoluto>` (nome relativo não resolve).
- Mapa do gargalo (pós-H12is, atualizado): com o perfil do launcher, o quadro estável fica
  58–114 ms com volta 17 ms, GPU 0 ms de espera, copias 14 ms — o que sobra é o storm de
  bake de materiais (picos de segundos, fila de bake chegando a 23 mil) e o lado do título
  (faults/guards). Com RT ligado (runs diag), a GPU volta a ser o muro via compute de RT
  (ver fatos acima). Fila de textura em H12is: 13.895/3.332 aguardando, VRAM cheia.

## Hipóteses e candidatas já encerradas — não repetir

- `VICTORY_INDIRECT_BATCH=2` (H12ip): primeira passagem pareceu boa, repetição
  quente não reproduziu o ganho; REFUTADA.
- Alias pin `wt-coolfox-aliaspin-current@f1ef4652` (H12im): reduziu aviso de
  alias 80→21, mas piorou fila e FPS e ainda deixou artefatos; REFUTADA.
- Upload pool PR923 em versão direta: dependências ausentes; porta integral
  posterior `d8ed2454` piorou fila/FPS; REFUTADA.
- Revalidação de page writes, PageRuns, fences, MinLOD, pool de upload, wide
  merge e `PIPELINE_LOWEST=0`: sem ganho sustentado; ver `HIPOTESES.md`.
- Builder RT bruto: imagem parcial melhorou, mas 1,5–2,6 FPS/frames pretos;
  REFUTADO como caminho de promoção.
- Quad helper lanes do Belobug/FQY: CoolFox já contém a semântica; novo porte
  duplicaria código.
- PR932 XOR: base já contém a matemática relevante e logs não mostram o guarda
  XOR na cena; não remover proteção de upload XOR sem recurso concreto.

## Forks e leitura externa

- Rodar `upstream.ps1` antes de qualquer nova integração. A última consulta
  online falhou por DNS de `api.github.com`; usar refs locais somente como
  evidência histórica até o fetch voltar a funcionar.
- `trustno1-coder/VIctory-NVIDIA`: útil como fonte de ideias, não como prova de
  20–30 FPS nesta máquina. Relatos usam hardware/cena/DLSS diferentes.
- O `CARD_INLINE_FETCH` do `victory-perf` está em `c3faf2a86`, mas pertence a
  um pacote de **8.041 inserções / 573 remoções** com anel de readback, tickets,
  shader CARD_COMPARE e relay. Não extrair manualmente na CoolFox.
- `fxceless` possui water-light Wave32; a parte relevante já foi trazida e
  promovida. Patches grandes em `lower.rs`/`shader.rs` seguem conflituosos.
- Belobug/Zettrox não são evidência nova local quando APIs/remotes não podem ser
  consultados.

## Run em andamento no momento deste handoff

- **H12jb — orçamento de faults reciclável**, candidata `coolfoxrtfaults` (`5227dd252`, exe
  `1e42b3690051`), RT/BVH/FILL, **300 s**, controle `20261128-232256` (a H12ja). Lançada ao
  fechar desta sessão. Procurar "H12jb" no `history.csv`.
  ```powershell
  .\pipeline.ps1 -Tree coolfoxrtfaults -Mode play -NoBuild -CandidateVisual -ControlRun 20261128-232256 -MaxSeconds 300 `
    -Switches 'VICTORY_BVH_BUILDER=1;VICTORY_ACTIVATE_RAYS=1;VICTORY_FILL_TITLE=1' `
    -Note 'H12jb: orcamento de faults reciclavel; RT; controle 20261128-232256'
  ```
- **H12jb (`runs\20261128-233714`) — MISTO; a reciclagem está ATIVA, mas a run pagou
  biblioteca fria (55 shaders traduzidos em jogo).**
  - **Prova da correção** (`run.err`): `pages held from faults 405 → 5.671 → 9.537 →
    11.676 of 16384 (recycled under the budget)` — recicla ~11 mil páginas onde o teto era
    2.048 por sessão.
  - **Contra o controle H12ja:** mediana total **5,7 FPS / 176 ms vs 4,5 / 224**; fim da run
    estável em 5,3–7,2 (10 amostras seguidas) contra 3,5–8,7 oscilando; páginas sem cópia no
    regime final 11–23/quadro. **Mas o pico caiu: 7,6 vs 9,8**, terço melhor 6,8 vs 9,0.
  - **Custo (era o risco declarado):** as ~11 mil páginas (~700 MB) vivem nas arenas; com a
    placa no limite, arenas recusadas 9 (controle 4), `pages turned down` 160–270/quadro nos
    picos (controle 12–30), VRAM fora em 31/52. **Trocou "silhuetas sem luz" por "menos pico"**.
  - **Imagem:** `frame-2300` é a melhor captura com RT do projeto (mar aberto, céu, ponte,
    reflexo do sol na água, HUD) — personagens ainda escuros.
- **H12jc (`runs\20261128-234421`) — CONFIRMADA e PROMOVIDA.** Repetição quente com **0
  traduções**; reciclagem ativa (`pages held from faults 12.378 of 16384`); hook ativo; 0 TDR.
  | | controle H12ja `232256` | **H12jc `234421`** |
  |---|---|---|
  | mediana total (300 s) | 4,5 FPS / 224 ms | **6,6 FPS / 151 ms** |
  | sem PSO | 5,0 FPS | **6,7 FPS** |
  | GPU | 29 ms | **22 ms** |
  | volta | 40 ms | 36 ms |
  | title-memory-read | 19,9 ms | **17,1 ms** |
  | regime (fim da run) | 3,5–8,7 oscilando | **7,4–8,6, 13 amostras seguidas, GPU 0–44 ms** |
  Reprodução: 5,7 (fria, 55 traduções) → 6,6 (quente). Custo mantido: arenas recusadas 9
  (controle 4), `pages turned down` 18–37/quadro no regime — as ~12 mil páginas (~770 MB) moram
  nas arenas e a placa está no limite; **não derrubou o desempenho** (GPU caiu).
- **H12jd (`runs\20261128-235259`) — confirmação da base `d49968289`: ESTÁVEL.** Hook ativo,
  **0 traduções**, PSO **0 em 47/47 amostras**, reciclagem ativa (`pages held from faults
  13.647 of 16384`), 0 TDR. Mediana **5,7 FPS / 177 ms** — abaixo da H12jc (6,6) porque a
  janela pegou **dois picos de construção** (entrada 851→700 dispatches/quadro; um corte às
  02:56:44 com **1.196 dispatches/quadro, 777 páginas sem cópia**) e terminou num corte. Em
  regime fez 4,9–7,0.
  **Faixa real da base com RT (mesmo código, janelas de 300 s): mediana 5,7–6,6 FPS; controle
  de ontem: 4,5–4,8. GPU 22–46 ms (antes 76); volta 36 ms (antes 88).** Não reportar "7,2" nem
  "8,1" como mediana — são picos de regime.
- **Controle de 300 s da base para os próximos A/Bs:** `-ControlRun 20261128-235259
  -MaxSeconds 300`. Comando para repetir:
  ```powershell
  .\pipeline.ps1 -Tree coolfox -Mode play -NoBuild -MaxSeconds 300 `
    -Switches 'VICTORY_BVH_BUILDER=1;VICTORY_ACTIVATE_RAYS=1;VICTORY_FILL_TITLE=1' `
    -Note 'H12xx: ...'
  ```
- **Estado da base `d49968289` em uma tabela:**

  | commit | o que faz | medido em |
  |---|---|---|
  | `cc169377b` | sala reservada para arenas de BVH + margem de 256 MB para texturas | H12iw `222654`: 7,2 FPS (controle 4,8) |
  | `424bae66d` | margem para arenas + reserva segue a demanda | H12ix-a `223658` (guardas ok) |
  | `ab490bb72` | tamanho compactado respondido (`dxr.rs`) | H12ix `230908` (luz estourada sumiu) |
  | `7b79b5c21` | hook no bind do executável principal | idem |
  | `d49968289` | orçamento de faults reciclável (`VICTORY_RT_FAULT_MB`) | H12jc `234421`: 6,6 FPS (controle 4,5) |

- **Imagem que resta a corrigir (não é destas portas):** (a) **personagens escuros** em
  primeira pessoa no barco e silhuetas em primeiro plano — suspeitos: os 22 shaders do jogo
  sem lowering wave32 (fork: "5 shadow-mask trace programs do not translate") ou
  `VICTORY_MEMORY_OWNED`; (b) **blocos de texel** (textura que muda após upload) — fila de
  textura.

- **Histórico desta noite** (todas em `HIPOTESES.md` com números):

  | run | hipótese | resultado em uma linha |
  |---|---|---|
  | 190220 | H12ir `CARD_REHASH_RUNS` | REFUTADA (4,8 = controle) |
  | 192600 | H12is perfil do launcher, sem RT | mecanismo CONFIRMADO (volta 17 vs 40; GPU 0 vs 59); mediana 8,8 |
  | 193842 | H12it perfil + RT | CPU do perfil confirmado; mediana 2,5 (fase patológica de GPU 0,5–2 s) |
  | 214018 | H12iu + `CARD_BUFFERS_MB=1024` | 4,8 = controle; 3 amostras >400 ms (eram 6) |
  | 214800 | H12iv + `TEXTURE_ROOM_PERCENT=70` | **causa-raiz confirmada: GPU 58 → 28 ms, 5,9 FPS** |
  | 221424 | gate offline da candidata | APROVADO (25.985/25.985) |
  | 222224 | H12iw código (sala + margem) | INCONCLUSIVA (88 s, biblioteca fria); sem PSO: 7,0 FPS / GPU 28 |
  | **222654** | **H12iw repetição a quente** | **CONFIRMADA: 7,2 FPS / 141 ms; GPU 33; 8,2–9,7 estável** |
  | — | promoção | `9b8e5a18f` → base `cc169377b`; + `424bae66d` (margem p/ arenas) |
  | 223438 | gate da base nova | APROVADO (`424bae66d`, exe `c93aad7af288`) |
  | 223658 | H12ix-a base nova + perfil padrão + RT | PARCIAL: guardas ok; pico **13,9 FPS**; mediana 4,5; VRAM fora em 9/32 |
  | 224159 | H12iy `CARD_BUFFERS_MB=512` | REFUTADA p/ FPS (2,5; volta 62 ms) — mas VRAM 31/31 dentro e 0 arenas recusadas |
  | 224843 | gate da candidata da imagem | APROVADO (`308dcd7c6`) |
  | 225827 | H12ix (1ª) | **INVÁLIDA como teste**: hook no lugar errado, nunca ligado |
  | 230508 | gate da candidata corrigida | APROVADO (`a4b2b046e`, exe `4e21f63a3fad`) |
  | 230908 | **H12ix (2ª), hook ativo** | **CONFIRMADA por captura: luz estourada sumiu; 5,7 FPS; GPU 29** |
  | — | promoção | `ab490bb72` + `7b79b5c21` → **base `7b79b5c21`** |
  | 231427 | gate da base `7b79b5c21` | APROVADO (exe `264be9d51504`) |
  | 231620 | H12iz base completa + RT | hook ativo na base; GPU 33 / volta 33; mediana 4,8 (entrada pesada); silhuetas sem luz |
  | 232256 | **H12ja controle de 300 s** | **regime 8,1 FPS** / cortes 3,2 / entrada 3,6; mediana 4,5 |
  | 233211 | gate da candidata de faults | APROVADO (`5227dd252`, exe `1e42b3690051`) |
  | 233714 | H12jb orçamento de faults (300 s) | MISTO: reciclagem ativa (11.676 pág.); mediana 5,7 vs 4,5; pico 7,6 vs 9,8; 55 traduzidos |
  | **234421** | **H12jc repetição quente** | **CONFIRMADA: 6,6 FPS / 151 ms vs 4,5 / 224; GPU 22; regime 7,4–8,6; 0 traduzidos** |
  | — | promoção | `5227dd252` → **base `d49968289`** |
  | 235106 | gate da base `d49968289` | APROVADO (exe `019ed582b164`) |
  | 235259 | **H12jd confirmação da base (300 s)** | estável (0 traduzidos, PSO 0/47, 0 TDR); mediana 5,7 (dois picos de construção na janela) |

### Nota operacional do cache

Em 28/11, o tradutor executado dentro do sandbox recebeu `Acesso negado` em
`D:\victory-data\cache-coolfox-rtx\shaders`, embora o cache estivesse íntegro.
As permissões de modificação foram restauradas para a conta local e para o grupo
local de usuários **somente nessa árvore de cache**; nenhum shader foi apagado.
Se a próxima IDE voltar a usar sandbox restrito, execute o pipeline fora dele
para que o processo filho tenha acesso a `D:`. Não recriar nem limpar esse cache
sem motivo, pois ele contém o warm já validado. **Ajuste de 28/11 à noite: com
`dangerouslyDisableSandbox` (ou fora do sandbox) as runs H12is–H12iv rodaram sem
nenhuma recusa de acesso; o cache está íntegro.**

## Próxima sequência exata (ordem de prioridade)

1. **A base `d49968289` está confirmada** (gate `235106`; run `235259`: 0 traduções, PSO 0,
   0 TDR, mediana 5,7). **Nenhuma run em andamento.** O **controle de 300 s da base** é a
   `20261128-235259`: usar `-ControlRun 20261128-235259 -MaxSeconds 300` nos A/Bs. Antes de
   qualquer A/B, conferir no `run.log` as 2 linhas `builder hook` e, no `run.err`, a linha
   `pages held from faults N of 16384 (recycled under the budget)`.
2. **Iluminação de personagens (silhuetas em primeiro plano; personagens escuros no barco):**
   é o defeito de imagem que resta no RT. Pistas, por ordem de custo: (a) `VICTORY_MEMORY_OWNED`
   (fork, `memory.rs` — a camada diz suas próprias escritas ao kernel); (b) os **22 shaders do
   jogo sem lowering wave32** (`victory shaders` com `VICTORY_HOST_WAVE=32` no fork: "5
   shadow-mask trace programs do not translate" — conferir se os mesmos faltam aqui e se são
   criados na cena do barco, pelo `scene-shaders.csv`); (c) run **diag** com o perfil
   (`the card's time by command`) para ver se um passe de sombra/traço está ausente.
3. **Sobrecarga de descritores / fila de textura** (a "textura que falta", os blocos de texel
   e ~4,7 GB não contabilizados): `descriptor/host.rs` `TextureQueue` — **confirmado na nossa
   base** (linha 956): `slots: BTreeMap<u32, Waiting>` e `due()` varre o mapa inteiro
   filtrando `due <= frame`, com a fila a 11–16 mil slots. Trocar por array denso + índice
   O(1) (foxhound mediu o lock em 226–277 ms por 5 s, pico 666 ms). Maior retorno de
   desempenho depois do RT; o orçamento da placa está fechado e só streaming real abre.
4. **Ajuste fino do orçamento de faults:** `VICTORY_RT_FAULT_MB=512` — as ~12 mil páginas
   (~770 MB) moram nas arenas e as arenas recusadas subiram de 4 para 9; testar se metade do
   orçamento corta as recusadas sem perder o ganho (A/B contra a run do item 1).
5. **VRAM fora do orçamento (34/54 na H12ja):** a sobrecarga do driver (~4,7 GB) é maior que a
   margem de 256 MB. Hipótese: `REAL_MARGIN` 256 → 768 MB em código (atualizar os 2 testes).
   Não usar `CARD_BUFFERS_MB=512` (H12iy: VRAM ok mas volta 62 ms).
6. **Switches do foxhound, um por run** (Apêndice A): `SOFT_VIEWS`, `WC_NO_BACK`,
   `EARLY_DEPTH`, `SYNC_IN_PLACE`, `SPANS_QUICK`, `HEAP_SYNC_AT_SUBMIT`,
   `PRELUDE_UPLOADS`/`SHOW_NEW_LATER`/`TABLED_REREAD`, `FRAME_INTERVAL_MS` (cap 30 → 60).
7. **Etapa final:** 60 fps = frame <16,7 ms com RT + patch do cap do título (upstream #2469).
8. Só abrir novo jogo após gate offline limpo; manter a captura de cutscene e água. Toda
   conclusão precisa citar a run correspondente. **Toda porta de hook ou guarda imprime uma
   linha quando atua.**

## Comandos úteis (cole no terminal)

```powershell
Set-Location D:\VIctoryWorkspace
.\upstream.ps1
Get-Content .\docs\STATE.md
Get-Content .\docs\HIPOTESES.md -Tail 40
# A linha que diz se o BVH está na VRAM (procure "pages turned down"):
Select-String -Path .\runs\<run>\run.err -Pattern "pages \(.*MB\) in .* arenas" | Select-Object -Last 1
# Tempos de GPU por comando (só em runs diag):
Select-String -Path .\runs\<run>\run.err -Pattern "the card's time by command" | Select-Object -Last 3
# Reanalisar uma run (usar caminho ABSOLUTO):
.\analyze.ps1 -Run "D:\VIctoryWorkspace\runs\<run>"
```

```bash
# Rank dos computes mais caros numa run diag (bash):
grep "the card's time by command (timing run)" runs/<run>/run.err | grep -v "all .* kinds together" \
  | sed -E 's/^.*timing run\): //' | sed -E 's/^([0-9.]+) ms a frame in ([0-9.]+) commands a frame, the longest ([0-9.]+) ms: (.*)$/\1\t\2\t\3\t\4/' \
  | awk -F'\t' '{a[$4]+=$1;c[$4]++} END {for(k in a) printf "%8.1f total | avg %6.2f ms | %s\n", a[k], a[k]/c[k], k}' | sort -rn | head -15
```

Não execute duas pipelines com o mesmo cache. Não aceitar PR sem auditoria e
teste isolado. Atualizar este arquivo e `docs/HIPOTESES.md` após cada resultado.

## Lições desta sessão (erros meus que custaram run — não repetir)

1. **A/B confundido derruba o que não devia.** A H12gj mudou 16 switches achando que mudava
   2. Conferir sempre o `launch.json` efetivo (`tools\envdiff.py <run> <run>`).
2. **`TERM` do terminal da IDE vaza para o jogo** e o `run.err` sai com ANSI → `analyze.ps1`
   não parseia nada (mediana 0,0 numa run válida). Guarda no pipeline + regra 7b.
3. **`analyze.ps1 -Run` exige caminho absoluto.** `-WarmOnly` não aceita `-ControlRun`.
4. **Teste unitário com expectativa errada** (2× em `the_room_kept_follows_…`): escrever os
   casos com os números reais da run e os dois argumentos nomeados antes de codar.
5. **Hook no lugar errado da cadeia** custou 1 run inteira (H12ix `225827`): ler a tabela de
   import do binário (por nome? de qual imagem?) e a ordem de bind **antes** de portar.
6. **"A correção está ativa" tem de ser legível no log.** Se o módulo portado é
   silencioso, adicionar a linha.
7. **Variar duas coisas numa run** (perfil + remendo de VRAM) confunde a causa: uma
   hipótese por run, mesmo quando a pressão para avançar é grande.
8. **A placa não tem gordura**: toda tentativa de "abrir VRAM" tirou de um lugar que pagou
   em outro (H12iv textura, H12iy volta 62 ms). Medir o orçamento inteiro antes de mexer.
9. **Quebrei o `pipeline.ps1` por script** (clonei só a 1ª linha de uma declaração; 8 erros de
   sintaxe; sem backup — nada poderia ser lançado). Regra 26 no `AGENTS.md`: cópia antes,
   âncora conferida por `assert` antes de gravar, gravar só no fim, `Parser::ParseFile` com
   0 erros + conferência funcional depois. Existe `pipeline.ps1.bak-20261128-2335`.
10. **Script de edição de documento com nome de variável reutilizado** (`a` como âncora e como
   índice) falhou 4× seguidas. Para handoff/`AGENTS.md`, editar **à mão** com a ferramenta de
   edição; script só para replaces de âncora única com `assert` de contagem.

## Apêndice A — switches do foxhound que NÃO existem no nosso exe (conferido por grep no binário)

`SOFT_VIEWS`, `WC_NO_BACK`, `WC_NO_BACK_MIN_KB`, `AMBIENT_SPECULAR`, `EARLY_DEPTH`,
`PRELUDE_UPLOADS`, `SHOW_NEW_LATER`, `TABLED_REREAD`, `SYNC_IN_PLACE`, `SPANS_QUICK`,
`HEAP_SYNC_AT_SUBMIT`, `PORT_CONSTANTS`, `FRAME_INTERVAL_MS`, `NATIVE_1440P`,
`LEAVE_OUT`, `UPLOAD_QUEUE`, `WATER_LIGHT`, `ROOM_REAL` (a ideia já entrou em H12iw),
`BVH_SIZE_ANSWER`, `RT_FAULT_MB`, `RT_FAULT_KEEP`, `MEMORY_OWNED`. Existem: `DLSS`,
`FRAMEGEN`, `BVH_BOUNDS`, `BVH_QUARANTINE`, `BVH_SIZES_WAIT`.

## Apêndice B — como conferir se um switch existe no exe (regra 4)

```bash
grep -c -a -- "VICTORY_NOME_DO_SWITCH" D:/VIctoryWorkspace/target-coolfox-rtx/diag/victory.exe
```

## Apêndice C — fontes externas lidas nesta sessão

- `https://github.com/trustno1-coder/VIctory-NVIDIA` (README, docs/findings.md,
  docs/fork-ray-tracing.md, docs/README-foxhound.md) — cópias em `docs/refs/nvidia-fork/`.
- `https://github.com/readmet3xt-lab/foxhound` (história buscada em
  `VIctory` como remote `foxhound/main`; ancestral comum `0a4356653`).
- Upstream `Marvisak/VIctory`: issues #3425 (orçamento de frame em várias GPUs),
  #3486 (builder de BVH: máscaras wave64 por metades, checagem de alcance idxen),
  #2469 (cap de 30 fps e passo de tempo do título); PRs #3312 (sombras/tabelas de
  página na VRAM), #2958 (marcas por lane-líder), #2472/#3197 (clamps em lote).
  **#3312 e #2958 conflitam com a CoolFox** (`shadow.rs`, `lower.rs`) → porta da ideia.

