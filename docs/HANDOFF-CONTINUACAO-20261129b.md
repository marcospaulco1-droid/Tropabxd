# Handoff de continuidade — 29/11/2026, 11:30 (MUDOU A BASE DE JOGO: fork trustno1 com RT)

 Este documento SUBSTITUI `HANDOFF-CONTINUACAO-20261129.md` (que por sua vez substitui o de 28/11) no que diz
 respeito a base de jogo. As regras do `AGENTS.md` valem; a decisao nova esta' la' em cima da antiga.

## 1. O QUE MUDOU E POR QUE (decisao do jogador, 29/11 11:10)
- O jogador viu a run `20261129-105823` — o fork `trustno1-coder/VIctory-NVIDIA` (commit `829188e969`, exe de
  RELEASE) com o ray tracing do ti'tulo LIGADO — e disse: "a MELHOR de todas ate' agora" (textura, imagem, "ate' o sol
  carregou"); "importa tudo (...) ou comeca a usar ela como base e integrar melhorias nela".
- Medido nessa run, neste PC (RTX 5070 Ti 16 GB, Ryzen 5 7600, 64 GB), cutscene de abertura: **23-28 fps entre as
  paradas de carregamento** (quadro de 36-46 ms; preparo 24-35 ms) contra **5,9 fps** (170 ms; preparo 91 ms) da
  CoolFox no mesmo trecho. Paradas de 4,8 / 5,7 / 8,2 / 12,9 s enquanto carregava.
- **Base de jogo agora: `wt-nvidia-fork`, ramo `local/nvidia-rt`** (de `829188e969` + 1 commit nosso: o build de
  diagnostico do fork volta a compilar, `c8e76226d`). A CoolFox fica intacta em `wt-coolfox-rtx` (`d49968289`) como
  FONTE de correcoes de RT e refere^ncia de imagem.

## 2. Onde as coisas estao
| O qu^e | Onde |
|---|---|
| Base de jogo (fork) | `D:\VIctoryWorkspace\wt-nvidia-fork`, ramo `local/nvidia-rt` (HEAD `c8e76226d`) |
| Exe de jogo (release) | `target-nvidia-fork\release\victory.exe` (e co'pia em `diag\` para o pipeline); **co'pia salva**: `best\victory-nvidiafork-829188e969-release.exe` |
| Melhor run ate' agora | `runs\20261129-105823` + `best\LEIA-MELHOR-RUN-20261129-105823.txt` (+ launch.json, summary) |
| A'rvores no pipeline | `nvidiafork` (release, so' com `-NoBuild`; o pipeline se recusa a construi-la) e `nvidiaforkdiag` (build de diag, target `target-nvidia-fork-diag`) |
| Ambiente das duas | perfil padrao do `scripts/play-foxhound.ps1` do fork, SEM DLSS/FG, 1080p (igual as runs da CoolFox); RT por `-Switches "VICTORY_BVH_BUILDER=1;VICTORY_ACTIVATE_RAYS=1"` |
| Cache do fork | `D:\victory-data\cache-nvidia-fork` (25.789 shaders traduzidos, **196 que o tradutor do fork recusa**; a CoolFox traduz os 25.985) |
| Pre'-aquecimento de PSOs | `tools\warm_fork.ps1 -Run <u'ltima run> [-Again] [-Jobs 6]` — OFFLINE, sem janela |
| CoolFox (fonte de portes) | `wt-coolfox-rtx` d49968289; candidatas: `wt-coolfox-rt-ports` (ad6a472b9: 3 cherry-picks de RT do fork; p90 do quadro 580 -> 279 ms, mediana igual), `wt-coolfox-cpu-ports` (na'o testada) |
| Ana'lise do fork | `docs\refs\nvidia-fork\port-list-20261129.md` (portes por valor/esforco: RT, CPU, memo'ria, shaders) |
| Ferramentas | `tools\keymed.py <run-A> <run-B>` (medianas e p90 de cada contador de linha de log), `tools\texreport.py`, `tools\register_tree.py` |

## 3. O que esta' provado sobre o fork NESTE PC (3 runs com RT)
| run | PSOs pre'-aquecidos | mediana | paradas > 2 s | observac,o~es |
|---|---|---|---|---|
| `20261129-102718` | 0 (primeira) | 0,2 | quadros de 3,4-8,6 s | 811 pipelines compilados EM JOGO; jogador fechou a janela aos 171 s |
| `20261129-105823` | 1.496 | 3,0 | 12 (56,6 s) | **a "melhor"**: 23-28 fps entre paradas; viva |
| `20261129-111649` | 3.703 | 5,9 | 6 (20,2 s) | 19-25 fps por 10+ amostras seguidas; **caiu aos 215 s** (leitura de ponteiro nulo dentro do ti'tulo, `VCRUNTIME140.dll+0x1c136`, chamado de game+0x3de6491) |
- **As paradas de carregamento sa~o compilac,a~o de pipeline**: cada pipeline leva 0,4 s no driver da NVIDIA (p90 6 s, p99 13,8 s, ma'ximo 52 s). Cada pre'-aquecimento cortou as paradas (56,6 -> 20,2 s) e subiu a me'diana. Total pre'-aquecido ate' 11:25: **6.098** de 83.567 conhecidos (so' os "usados").
- **Dois problemas abertos no fim da cena do barco/mar (~200 s)**: (1) quadros de 700 ms a 2,3 s com a **GPU a 100%** ("the card about 100% busy"; "803 ms in the title's 398 lists"); (2) a queda acima. O jogador viu "o mar bugado". O fork em release na'o emite as linhas de arena nem capturas - por isso o build de diag.

## 4. Pro'xima seque^ncia exata
1. **Exe de diag do fork** (`nvidiaforkdiag`): build pelo pipeline (lanc,ado 11:30), depois `-Mode diag -MaxSeconds 300` com RT e `-DeepDiagnostics`: capturas (1300-1500: mosaico?), linha "title memory by address" (arenas, pa'ginas recusadas), tempos de GPU por comando na cena do mar, e o relato da queda.
2. **Sala para as arenas do RT na placa** (porta a ma~o de CoolFox `cc169377b` + `424bae66d` para o fork; cherry-pick conflita em `resource.rs` e `shadow.rs`): o fork em release ficou em 13,8 GB de 14,8; na CoolFox esse porte levou a GPU de 76 para 22-46 ms. E' o primeiro candidato a explicar os quadros de segundos na cena do mar.
3. **Carregar antes**: depois de cada run, `tools\warm_fork.ps1 -Run <run> -Again`; quando as runs deixarem de revelar pipelines novos, avaliar o aquecimento total (83.567: horas, em segundo plano) e o `-Preload` do launcher do fork.
4. A queda (`+0x1c136`): procurar no log de diag o que ve'em antes (builder, arena, estrutura compactada); `docs/crash-addresses.md` do fork na'o lista esse enderec,o.
5. O que a CoolFox tem e o fork precisa (um por run): o item 2; `VICTORY_MEMORY_SYNC_SELECTIVE`; as formas wave64 do builder; o que o tradutor da CoolFox faz pelos 196 shaders recusados.
6. Do fork para "nosso" ja' esta' feito por construc,a~o (e' ele a base). Do que foi testado na CoolFox hoje e' u'til como conhecimento: `POOL_FULLEST` (blocos do pool), `ALLOCATOR_TRIM` por idade, `WC_NO_BACK`, `EARLY_DEPTH` (heat-haze em pixels de personagem: candidato ao mosaico das faces).

## 5. Comandos
Run de jogo (o que o jogador abre):
```
cd /d D:\VIctoryWorkspace
env -u TERM powershell.exe -NoProfile -ExecutionPolicy Bypass -File ./pipeline.ps1 -Tree nvidiafork -Mode play -NoBuild -MaxSeconds 300 -Switches "VICTORY_BVH_BUILDER=1;VICTORY_ACTIVATE_RAYS=1" -Note "<hipotese>"
```
(sem RT: tire os dois switches; com DLSS/FG: e' opt-in do fork, na'o conta como FPS - regra 16c)
Pre'-aquecimento (sempre antes, sem janela):
```
powershell -NoProfile -ExecutionPolicy Bypass -File tools\warm_fork.ps1 -Run <u'ltima run> -Again -Jobs 6
```
Diagnostico (capturas, GPU, memo'ria):
```
pipeline.ps1 -Tree nvidiaforkdiag -Mode diag -DeepDiagnostics -MaxSeconds 300 -Switches "VICTORY_BVH_BUILDER=1;VICTORY_ACTIVATE_RAYS=1" -Note "..."
```
Rebuild do release depois de mudar co'digo no fork:
```
cd /d D:\VIctoryWorkspace\wt-nvidia-fork && set CARGO_TARGET_DIR=D:\VIctoryWorkspace\target-nvidia-fork && cargo build --release --locked -p victory
copy /Y target-nvidia-fork\release\victory.exe target-nvidia-fork\diag\victory.exe
```
(Deixe o exe de release em `diag\`: e' de la' que o pipeline le^; o de diag fica em `target-nvidia-fork-diag\diag\`.)

## 6. Lico~es do dia (na~o repetir)
- Uma janela de 300 s desde o lanc,amento so' mede a ABERTURA (o builder do RT descompactando o mundo). O fork, com RT, faz 1-4 fps nessa fase no PC do autor e 23 depois. Medir tambe'm o regime esta'vel (janela de 900 s) - ainda na'o feito em nenhuma a'rvore.
- Nunca comparar FPS de build de diag com release; nunca comparar run com PSOs sendo feitos em jogo ("being made" > 0 na linha de fps, ou "PSOs em fila: pi'co").
- No fork, a primeira run em um cache novo compila centenas de pipelines em jogo e parece um congelamento: pre'-aquecer OFFLINE primeiro, e avisar o jogador quando uma run e' medic,a~o.
- Descrever defeito de imagem pela forma nas capturas (regra 27). O exe de release do fork na'o captura: use `nvidiaforkdiag`.
- Mudanc,a de base de jogo so' por pedido expli'cito (dado em 29/11) e registrada no `AGENTS.md`.
