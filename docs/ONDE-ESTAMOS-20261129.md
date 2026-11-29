# ONDE ESTAMOS — 29/11/2026, 15:30

## ATUALIZAÇÃO 15:30 — BASE ATUAL: fork + PR #2764 + faixa (leia primeiro)
**O que mudou e por quê (tudo medido neste PC, RT sempre ligado):**
1. **Verde/vermelho em reflexos — CONSERTADO.** Causa (rastreador do fork, issue #2661, na nossa base exata): o programa
   `CS_RayMiss` dos reflexos é deixado de fora e a saída dele fica com **bytes do quadro anterior**; só aparece onde há
   reflexo (vidro, lataria, água com sol). **PR #2764 do fork** (limpa a saída com zero) entrou por cherry-pick limpo:
   commit **`479c69f3e`** (etiqueta `base-pre-2764` = volta). Validação (run `150737`): pontos rosas **707 → 31**,
   verdes 8.183 → 2.086 (só vegetação); linha de prova no log. Você confirmou: "melhorou as faixas coloridas".
2. **Luz que pisca — remédio aplicado como padrão.** `VICTORY_AMBIENT_RT=1.0,2.0` (faixa da luz indireta) entra agora
   no ambiente padrão das árvores `nvidiafork` e `nvidiaforkdiag` do `pipeline.ps1` (regra 26 cumprida; cópia em
   `pipeline.ps1.bak-20261129-150819`). Medido: quedas de luz na cutscene do escritório **10 → 2**; fps neutro
   (14,3 contra 14,7); 0 paradas. Para desligar numa run: `-Switches "...;VICTORY_AMBIENT_RT=0"` (a faixa só age com o
   builder ligado). Sua observação "luz faltando em algumas cenas" fica como item aberto: comparar os mesmos planos.
3. **Correções minhas:** a "queda sem RT" das runs 133603/141551 era do `VICTORY_ACTIVATE_RAYS=0` do meu teste (tira o
   passe que ativa as sondas); só o builder desligado é estável (run `144735`, 266 s). O tempo de textura por quadro é
   pequeno (1,1–1,6 ms de mediana); a textura demora com RT porque **o título faz streaming por quadro** (com metade
   dos fps, carrega na metade da velocidade): sem builder a fila esvazia em ~70 s, com RT em ~95–100 s.
4. **Memória (run `143556`):** processo 37 GB, **29 GB de commit sobrando**, RAM livre mínima 9,4 GB de 64; VRAM
   dedicada 14,4 de 15,2 GB + 11 GB de memória compartilhada (desenho do fork). Estável: 0 s de GPU presa em todas.
5. **Switches opt-in do fork: NÃO usar.** Pacote A (10 switches de economia): 14,3 → 7,4 fps. Pacote B1
   (`PLACED_READS` + `SEND_FREE_FIRST`): 14,3 → 11,3 fps com 4 paradas. O perfil padrão é o melhor.
6. **Repositórios (14:28–15:20):** fork trustno1 +1 commit de moderação; FoxHound v0.8/v0.8.1 com **RT desligado** e a
   mesma conclusão nossa ("one thread of the layer is the limit"); FoxHound PR #40 (RT nos núcleos de RT) é rascunho.
   Ferramenta nova: `tools\ghsearch.py` (busca issues/PRs dos forks) e `tools\ghfetch.py` (baixa issue/PR).

**Onde estamos falhando / o que falta (resumo honesto para os 60 fps com RT e gráficos no máximo):**
- **CPU:** uma thread (a que submete) gasta 39–50 ms por quadro — é o limite. Precisa de ~10 ms. Caminho: preparo em
  duas threads / duas submissões em voo (item 1 da lista "What is next" do fork, não feito lá também).
- **GPU:** os passes de RT por software do título (ScreenProbes_TraceRays, RaytraceVBuffer) custam 32–109 ms por
  quadro (soma dos comandos na diag); +13 ms da faixa. Caminho: RT nos núcleos de hardware (PR #40, rascunho).
- **Imagem:** causa raiz do piscar = estruturas dinâmicas do RT que se sobrepõem (aberto no fork); faixa é remédio.
- **Textura na cutscene:** consequência do fps (streaming por quadro). Sobe quando o fps subir.

## ONDE ESTAMOS AGORA (resumo de 14:05)
Base de jogo: fork `trustno1-coder/VIctory-NVIDIA`, ramo **`local/nvidia-rt` em `59ab68d80`** (3 commits nossos), exe
RELEASE, RT ligado. Pipeline: `pipeline.ps1 -Tree nvidiafork -Mode play -NoBuild -MaxSeconds 300 -Switches "..."`.
Diagnóstico: `-Tree nvidiaforkdiag` (capturas, tempos de GPU). GitHub: `marcospaulco1-droid/Tropabxd` (ramos
`nvidia-rt`, `workspace-docs`).

**Perfil de jogo recomendado agora** (medido em 4 runs): `VICTORY_BVH_BUILDER=1;VICTORY_ACTIVATE_RAYS=1;VICTORY_AMBIENT_RT=1.0,2.0`

| Run | O que | Resultado |
|---|---|---|
| `125820` | jogo, aquecimento total (H13e) | mediana 14,7 fps (16,0 sem paradas); paradas > 1 s: 4 (22,1 s) → 2 (4,4 s) |
| `130632` | diag, 151 capturas da cutscene (H13d) | **forma do piscar medida**: a luz INDIRETA some (fica só a direta dura) e volta subindo por ~7 capturas; **10 quedas em 153 transições**, no mesmo plano |
| `131549` | diag, `AMBIENT_RT=0.7,1.5` (H13b) | quedas 10 → 2, mas sala 30% mais escura — descartada |
| `133951` | diag, `AMBIENT_RT=1.0,2.0` (H13b2) | **quedas 10 → 2 (as duas são cortes de plano), brilho 88% do original, imagem natural** |
| `134606` | jogo, `AMBIENT_RT=1.0,2.0` | 14,3 fps contra 14,7 (neutra); 0 paradas; custo: +13 ms de GPU (2 passos da estimativa) |
| `132613` | jogo, orçamento de textura 3× (H13c) | **refutada**: 14,7 → 10,1 fps e carrega o mesmo; o limite é a chegada (streaming do título) |
| `133603` | jogo, SEM ray tracing (H13f) | **28,5 fps (35 ms)** contra 14,7 (68 ms) com RT; preparo 26 ms — mesmo sem RT a CPU é o piso |

**Causa do piscar, nomeada pelo fork** (`ambient.rs`, `fork-ray-tracing.md` "Known gaps"): com o builder rodando, as
estruturas DINÂMICAS do RT se sobrepõem (o título lê o tamanho compactado 1–2 quadros depois de pedir, sem olhar se já
chegou; a cópia do builder escreve por cima das vizinhas — "hundreds of copies landing on others right after loading
and at cutscene changes"). Por isso pisca nas cutscenes (personagens animadas = estruturas refeitas a cada quadro).
A faixa é remédio, não cura.

**GPU por comando** (diag `130632`, ranking — a soma é inflada pelas marcas de tempo): 32–42 ms por quadro na
cutscene, 65–109 ms no barco. Maiores: `CS_ScreenProbes_TraceRays_RayBinning` (luz indireta) e
`CS_RaytraceVBuffer_RayBinning` (visibilidade) — o RT por SOFTWARE do título, traduzido de wave64 para wave32.
`nvidia-smi` mostra a GPU "ocupada" 78–89% do tempo no mundo (sempre há um kernel rodando; não quer dizer saturada).

**Distância real até 60 fps (16,6 ms)**: hoje o quadro é 68 ms com RT, 35 ms sem. CPU: preparo 39 → ~10 ms
(thread que submete; na cutscene o passe de textura é 50–75% dele, e 55% dos slots olhados são reconfirmações de
texturas já enviadas e iguais). GPU: os passes de RT + 13 ms da faixa.

**Defeito para reportar ao fork**: sem RT o exe saiu sozinho aos 112 s no mundo (quadro 3502): "host GPU failure: a
host command list did not close (0x80070057)". Em 10+ runs com RT nunca aconteceu.

**Caminho a seguir (ordem)**
1. **Causa raiz do piscar**: uma diag com `VICTORY_BVH_TRACE=1` e capturas densas para contar as cópias que caem
   sobre outras na cutscene; depois a porta da forma "pareada" da CoolFox (tradutor; conflita em 18 pontos; com calma).
2. **CPU (o piso dos 60 fps)**: lista "What is next" do fork, item 1 — dividir o preparo em duas threads em fila e
   pedir a próxima submissão enquanto esta é enviada; "duas submissões em voo". Antes: perfilador da thread que
   submete para achar as funções mais caras do passe de textura.
3. **GPU**: perfil dos dois programas de RT maiores na tradução wave64→wave32.
4. **Ruído salpicado** (print do jogador, borda do barco): H13g em curso (capturas densas do barco).
5. Experimento barato que depende do jogador: `-ReserveThreads 0` (dar as 12 threads ao jogo em vez de 10) numa run
   de medição com o PC parado — nunca aplicado sem autorização (regra dos 2 threads reservados).

---
## ATUALIZAÇÃO 12:20 — a cena do mar está consertada; mediana com RT foi de 5,9 para 16,3 fps
O porte da **sala das arenas do RT** (CoolFox → fork, commit `813ed994a`) rodou em jogo (run `20261129-120737`,
release, RT ligado, 300 s): **mediana 16,3 fps (61 ms)**, cutscene 22–30 fps, **cena do barco/mar 13–19 fps com GPU de
3–14 ms** (na run anterior sem o porte: 2–4 fps, GPU de 227–514 ms por quadro, e queda aos 215 s) — e a run foi viva
até o fim. Nova referência salva em `best\` (`LEIA-MELHOR-RUN-20261129-120737.txt`, exe `813ed994a`). O quadro agora é
limitado pela **CPU**: preparo ~41 ms (passos das listas 25, dos quais refreshes 13; cópias 16), GPU 6 ms, volta 11 ms.
Para 60 fps o preparo precisa cair para ~12 ms. Continuam as 4 paradas de carregamento no começo (22 s; pipelines que
só a cena revela — cada pré-aquecimento corta; 2.857 feitos depois desta run, 88.571 conhecidos).

## Objetivo (pedido do jogador, 29/11)
> "/goal novo usando esse fork agora que ta carregando tudo: otimizar para **60 fps nativo, FULL FUNCIONAL**, com o
> ray tracing do ti'tulo. Ta' carregando tudo, so' ta' demorando muito pra carregar, e uns bugs que aparecem durante o
> carregamento e somem depois. Acho que e' questa~o de otimizar."

Estado do objetivo: **na~o alcançado**. Hoje: 23–28 fps com RT na cutscene, entre paradas de carregamento.

## O que estamos usando agora
| | |
|---|---|
| **Base de jogo** | fork `trustno1-coder/VIctory-NVIDIA` (8.104 estrelas; o que a maioria joga), commit `829188e969` + 2 commits nossos, em `D:\VIctoryWorkspace\wt-nvidia-fork`, ramo **`local/nvidia-rt`** |
| **Nossos commits no fork** | `c8e76226d` build de diag volta a compilar · `813ed994a` sala das arenas do RT na placa (porte da CoolFox; **ainda na~o rodou em jogo**) |
| **Exe** | RELEASE do fork (`target-nvidia-fork\release\victory.exe`, co'pia em `diag\` e em `best\`); RT ligado por `VICTORY_BVH_BUILDER=1;VICTORY_ACTIVATE_RAYS=1` |
| **Melhor run ate' agora** | `runs\20261129-105823` — salva em `best\` com LEIA-ME (exe, launch.json, resumo) |
| **Pipeline** | `pipeline.ps1 -Tree nvidiafork -Mode play -NoBuild -MaxSeconds 300 -Switches "VICTORY_BVH_BUILDER=1;VICTORY_ACTIVATE_RAYS=1" -Note "..."` |
| **Pre'-aquecimento de PSOs** | `tools\warm_fork.ps1 -Run <u'ltima run> -Again -Jobs 6` — **sempre antes de uma run**, offline |
| **Diagnostico** | `pipeline.ps1 -Tree nvidiaforkdiag -Mode diag -NoBuild -MaxSeconds 300 -Switches "..."` (capturas, tempos de GPU, linhas de memo'ria). **Na~o usar `-DeepDiagnostics`**: a camada de validac,a~o recusa uma co'pia BC3→BC7 do ti'tulo que o driver aceita |
| **CoolFox** | `wt-coolfox-rtx` (`d49968289`): na~o e' mais a base de jogo; fica como fonte de correcoes de RT e refere^ncia de imagem |
| **GitHub nosso** | `marcospaulco1-droid/Tropabxd` (pu'blico): ramos `nvidia-rt`, `coolfox-rtx`, `coolfox-rt-ports`, `coolfox-cpu-ports`, `coolfox-texture-room`, `coolfox-packed-pages`, `coolfox-class-blocks`, `coolfox-remap-journal`, `workspace-docs` (regras, docs, ferramentas, pipeline) |

## O que esta' provado (com numero)
- **Fork + RT, release, neste PC** (RTX 5070 Ti, Ryzen 5 7600, 64 GB), cutscene de abertura:
  - run `105823` (1.496 pipelines pre'-aquecidos): **23–28 fps entre paradas** (quadro 36–46 ms: preparo 24–35, co'pias 10, GPU 2–4, volta 8); 12 paradas > 2 s (56,6 s no total).
  - run `111649` (3.703 pre'-aquecidos): **19–25 fps por 10+ amostras seguidas**; 6 paradas (20,2 s); **caiu aos 215 s** (leitura de ponteiro nulo dentro do ti'tulo, `VCRUNTIME140.dll+0x1c136` ← game+0x3de6491).
  - **As paradas de carregamento sa~o compilac,a~o de pipeline**: 0,4 s por pipeline no driver (p90 6 s, p99 13,8 s, ma'ximo 52 s). Cada pre'-aquecimento cortou as paradas e subiu a mediana. Pre'-aquecidos ate' agora: **6.098** de 83.567 conhecidos.
- **Imagem** (diag run `113635`, 50 capturas): quadro 1300 (rosto) **sem mosaico**, textura completa; quadro 2000 (barco/mar) correto. O jogador confirmou: "na~o tem textura nenhuma bugada agora".
- **RT do fork no diag**: 25 arenas (1,5 GB) esta'veis; pa'ginas recusadas 2–6 por quadro depois da abertura; `ready` 1,7 ms por quadro.
- **CoolFox com RT no mesmo trecho**: 5,9 fps (170 ms; preparo 91 ms). Os 3 portes de RT do fork na CoolFox (`coolfoxrtports`): mediana igual, p90 do quadro 580 → 279 ms.

## Onde paramos (o que esta' em curso)
1. **Codigo**: tudo commitado; push dos ramos para o Tropabxd lanc,ado a`s 12:05 (ver resultado no log).
2. **Porte da sala de arenas** (`813ed994a`): compila, 5 testes novos + 82 vizinhos passam. **Falta**: rebuild do release, run de 300 s com RT, comparar a cena do barco/mar com a run `111649`.
3. **Diagnostico do fork** (`113635`): terminou vivo, 263 s, com capturas. **Falta ler**: tempos de GPU por comando no fim (na release a GPU ficou a 100% com quadros de 0,7–2,3 s), e o contexto da queda da run `111649` (o diag na~o caiu).

## Caminho a seguir (ordem)
1. **Carregar antes, na~o durante** — o pedido principal:
   a. Continuar o pre'-aquecimento (`warm_fork.ps1 ... -Again` depois de cada run) ate' as runs pararem de revelar pipelines novos; depois avaliar o aquecimento total (83.567; horas, em segundo plano, uma vez por build) e o `-Preload` do launcher do fork.
   b. Separar o resto da parada: na abertura ha' tambe'm traduc,a~o de shader em jogo (32–55 por run na primeira) e o regime do builder (700–1.900 dispatches por quadro descompactando as estruturas esta'ticas).
2. **Fluidez na cena do barco/mar**: rodar o porte da sala de arenas; se a GPU seguir a 100%, ler o rank de computes no diag e portar o que o fork tem para isso (o fork ja' tem: arenas posui'das, fim da tempestade de arenas, tamanho compactado por switch).
3. **A queda aos ~215 s** (ponteiro nulo no ti'tulo): procurar no diag o que vem antes; se for do RT (builder/estrutura compactada), os candidatos esta~o na lista `docs/refs/nvidia-fork/port-list-20261129.md`.
4. **Da CoolFox para o fork**: `VICTORY_MEMORY_SYNC_SELECTIVE`; as formas wave64 do builder; o que o tradutor da CoolFox faz pelos 196 shaders que o fork recusa.
5. **60 fps**: so' vale abaixo de 33 ms por quadro. Hoje o quadro limpo e' 36–46 ms na cutscene. Depois dos itens 1–3, medir o regime esta'vel (janela de 900 s) para saber a dista^ncia real. A trava de 30 fps do ti'tulo o fork ja' tira (`VICTORY_TITLE_FPS`).


## ATUALIZAÇÃO 12:35 — por que ainda carrega durante (medido na run 120737 e no PC)
- **CPU a 97% (mediana) e 100% (pico) durante o carregamento** (`sys.csv`): o perfil do fork compila pipelines com
  **12 workers** (`VICTORY_PIPELINE_WORKERS=12`, para PCs com mais de 16 GB de RAM) num CPU de 6 nu'cleos, por cima das
  threads do jogo. O fork usa 4 workers em PCs de 16 GB.
- **RAM**: o processo chega a 33 GB; livre cai para 5,8 GB; o log do fork: "6.360 MB livres, **4.616 MB de commit
  restantes**". Medido a`s 12:30 com o jogo aberto: commit livre **6,3 GB de 77,4 GB**; pagefile `C:\pagefile.sys`
  com 14.686 MB (pico de uso 8,9 GB). Compilac,a~o em jogo e' o pico ("compile memory" e' o nome da linha).
- As 4 paradas de abertura da 120737: 1,3 s (9 shaders traduzidos + 7 PSOs), 7,4 s e 6,9 s (log quase mudo: espera,
  provavelmente compiloc,a~o de um pipeline lento e/ou memo'ria), 6,5 s (24 PSOs).
- **Candidato a' queda aos 215 s**: esgotamento de commit (alloc,a'o devolve nulo; o ti'tulo leu ponteiro nulo).

DECISO~ES QUE SA'O DO JOGADOR (na~o apliquei nada): (a) aumentar o arquivo de paginação (ex.: 32-48 GB em C:, ou
gerenciado pelo sistema em todas as unidades) - custo: espac,o em disco; (b) rodar o aquecimento TOTAL de pipelines
(88.571; ~1 hora de CPU, com o jogo fechado) para nunca compilar em jogo.


## ATUALIZAÇÃO 12:40 — depois do reboot
- **Paginação em D: valendo**: `D:\pagefile.sys` 32 GB (ma'x. 48), nada em C:. Limite de commit 77 -> **95 GB**; commit livre
  6,3 -> **77 GB**. (Sem pa'gina em C:, o Windows na~o grava dump de kernel - na~o precisamos.)
- **Aquecimento TOTAL de pipelines em curso** desde 12:26 (`tools\warm_fork.ps1 -All -Jobs 8`, log
  `runs\state\warm-fork-all.log`): 85.714 para fazer; 20.000 nos primeiros 570 s. Autorizado pelo jogador.
- **Luz que pisca (relato do jogador) - causa nomeada pelo pro'prio fork** (`crates/victory-gpu/src/ambient.rs`): "com o
  builder rodando... enquanto as estruturas que os raios percorrem esta~o parcialmente erradas, essa luz trac,ada **pisca e
  fica preta em interiores**". O reme'dio do fork e' o switch **`VICTORY_AMBIENT_RT=0.7,1.5`** (existe no exe): mantem a
  estimativa esta'vevel de luz junto com os raios e segura a luz trac,ada numa banda - "seus detalhes dentro da banda, suas
  oscilac,o~es e co'modos pretos na~o". **Pro'ximo teste**: mesma cena, com e sem o switch, capturas em quadros
  consecutivos. Por que as estruturas esta~o "parcialmente erradas": os programas de SOMBRA do fork esta~o em forma
  APROXIMADA (`docs/wave64-folded.md`: `CS_GenerateShadowMasks` - "sombras de personagem em blocos";
  `CS_TraceShadowRays_Fullres` - APROXIMADA) e **um recusado**: `CS_TraceShadowRays_FullAdaptive` (o u'nico programa
  que o tradutor do fork na~o traduz, de 26.180; a CoolFox traduz pela forma "pareada"). Portar a forma parepada da CoolFox
  para o fork conflita em 18 pontos do tradutor (regra 22: na~o costurar) - e' o trabalho de imagem mais importante e
  exige calma (traduc,a~o errada de shader pode travar a GPU).
- **Textura demorada nas cutscenes**: de pro'pósito no perfil do fork (`VICTORY_TEXTURE_STAGE_MS=32`,
  `VICTORY_TEXTURE_CATCHUP=0`: 32 ms de upload por quadro, sem recuperac,a~o). Teste com switch: `...;VICTORY_TEXTURE_STAGE_MS=96;VICTORY_TEXTURE_CATCHUP=1`.
- Linha de prova do gancho do builder levada para o fork (`run.rs`); ainda por compilar.
