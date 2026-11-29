# ONDE ESTAMOS — 29/11/2026, 12:20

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
