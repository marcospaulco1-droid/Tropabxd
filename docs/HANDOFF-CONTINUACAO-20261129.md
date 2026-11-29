# Handoff de continuidade — 29/11/2026, manhã (TEXTURA PRIMEIRO: causa da queda achada; H12je estável, ainda sem aceite; mapa da VRAM)

> **ATUALIZAÇÃO 10:05 (a mais recente).** **H12jk** (páginas mapeadas entram no diário do watch, `aa7e23008`, worktree `wt-coolfox-remap-journal`, árvore `coolfoxremapjournal`): **REFUTADA como conserto do mosaico** — run `20261129-094435`, mesma cena (quadro 1500), o mosaico de tiles continua; e a run teve compilação de shader em jogo (mediana não comparável). Base segue `d49968289`, nada promovido. A forma do defeito, refinada: os tiles errados têm **conteúdo de outra textura** (sobras), não zeros — pista para H12jl (pedaço reutilizado de bloco onde a textura nova não escreveu: páginas ainda não mapeadas; no console tile não mapeado lê zero). Separado: "face inteira preta" (quadro 1600 de 094435, 2200 do controle). Regra 27 nova no `AGENTS.md` (descrever defeito de imagem pela forma nas capturas). Ferramenta genérica de registro de árvore: `tools\register_tree.py`. Detalhes: fim de `docs\HIPOTESES.md`.

> **ATUALIZAÇÃO 09:45 (a mais recente; vale sobre tudo o que vier diferente abaixo).**
> - **Nada promovido. Base continua `d49968289`.** Controle fresco de hoje (run `20261129-092512`): mediana **5,9** (170 ms/quadro). O de ontem: 5,7. Controle estável.
> - **Teto das listas ociosas do host** (128 quando a placa passa de 4/5 do orçamento; 512 antes) — commit `63a2864b4` em `wt-coolfox-class-blocks` (ramo `local/coolfox-class-blocks-step1`), árvore `coolfoxclassblocks`. **VRAM confirmada em 3 runs**: placa 14,5–15,0 GB (controle 15,9), "outros" 2,7–3,1 GB (antes 4,2), 4,5–4,6 GB de texturas residentes (controle 2,6). **Mas mediana 3,7 / 5,0 / 4,4 contra 5,7–5,9**: FALHA no aceite de FPS em 3 de 3. Fica em candidata. Onde vai o tempo extra: run 1 — 91,5 ms esperando em perguntas sobre a memória do título (lock de remapeamento) e 21,9 ms no passe do heap; run 2 — a thread que submete espera 25,8 ms pela GPU. Cópias e volta iguais ao controle.
> - **Caminho de intervalo livre do pool (H12je v2–v5)**: em cima do teto não aumenta residência e multiplica uploads por 4–8× (210 mil contra 26–58 mil). **Fora.** Ramo `local/coolfox-texture-room` fica como registro; o que vale nele é o conserto da queda (`3ca3baf3b`).
> - **Blocos por classe de tamanho (H12jh, `ac9a31910`)**: refutado — os buracos vêm da evicção espalhada, não do tamanho das peças. Fora.
> - **A "textura faltando" que se vê na imagem é OUTRA coisa**: mosaico de *tiles* (~64 px, recorte em escada) em rosto/pescoço, presente no controle E nas candidatas, mudando de lugar a cada quadro (capturas 1300/1400 de `20261128-235259` e `20261129-090907`). São texturas virtuais do título sendo preenchidas por mapeamento de páginas; cada página mapeada reenvia a textura *inteira* (2–40 uploads por quadro). **Próxima hipótese: H12jk, envio por tile** (só os tiles das páginas recém-mapeadas).
> - **Ordem próxima**: H12jk → entender o custo de FPS de mais textura residente → decidir o teto de listas com o jogador (VRAM/textura contra ~15–37% de FPS) → H12jf (páginas compactadas; candidata pronta, não rodada) → CPU da camada.
> - Runs desta sessão, na ordem: 003421 e 072605 (caíram), 073100 (diag sem camada), 074953 (diag com camada: nomeou o comando), 080025 (v2), 081934 (v3), 083039 (v4), 084426 (ablação A, LIST_POOL=0), 085754 (Run 1: só o teto), 090907 (Run 2: teto + classes), 091716 (v5), 092512 (controle fresco). Detalhes e critérios: fim de `docs\HIPOTESES.md`.
> - Ferramentas novas nesta sessão: linha de log `memory of the card by use` (nas candidatas; portada em `63a2864b4`); `tools\_register_classblocks.py`, `tools\_port_byuse_to_base.py`, `tools\_add_tree_h12jf.py`.

> **ATUALIZAÇÃO 08:50 (depois da v4; vale sobre o quevier diferente abaixo).** A v4 (run `20261129-083039`) terminou viva com mediana 3,5 FPS (40 am.), placa 16.414 MB, 4,7 GB de texturas residentes. v3 e v4 têm o mesmo comportamento (o pool de tiles de `tiles.rs` **não é usado** neste perfil: 0 MB) e deram 4,6 e 3,5 → **a mediana de uma run isolada varia ±25%**. Série da candidata (v2/v3/v4: 4,4 / 4,6 / 3,5) toda abaixo do controle (5,7): **H12je REFUTADA no aceite**; não promover nesta forma. O que fica dela: o conserto da queda (`3ca3baf3b`) e a linha de diagnóstico `memory of the card by use`.
> **A linha nova fechou o mapa da VRAM (v4, fim, MB):** blocos de texturas 7.552 (2.809 livres dentro) | arenas 784 | cópias de buffers na placa 1.023 | alvos 2.817 | **outros 3.974** | em uso 16.414. Dois alvos novos, ambos de ~3–4 GB: **(1) fragmentação do pool** — 7.552 − 2.809 = 4.743 = as cópias vivas exatas: 2,8 GB presos em blocos de 64 MiB com peças vivas espalhadas; **(2) "outros"** — ~1 GB antes do mundo, 2,6 GB ao entrar, 4,0 GB ao fim: alocadores de lista, pipelines, heaps de descritores, buffers de trabalho.
> **Sequência corrigida (§6 abaixo está desatualizado a partir do item 2):** (a) H12jg — identificar os "outros" 4 GB por ablação em runs diag de 180 s (suspeito 1: alocadores de comando das ~2.500 listas do host; suspeito 2: memória de PSO); (b) H12jh — blocos de textura por classe de tamanho (contra os 2,8 GB de fragmentação; mudança contida em `pool.rs`, sobre a BASE); (c) H12ji — orçamento global de VRAM; (d) H12jf — páginas da estrutura compactada (candidata pronta, não rodada); (e) só então CPU da camada (§5.b). Detalhes e critérios de aceite de cada uma: fim de `docs\HIPOTESES.md`.
> **A conta que faz a meta caber**: o título pede ~5,8 GB de texturas + 2,8 de alvos + 1,0 de buffers + 0,8–2,3 de RT = 10,4–11,9 GB; com "outros" em ~1,5 GB e sem fragmentação, cabe em ~12–13,5 GB dentro do orçamento de 14,5–15,2 GB. Hoje não cabe porque 4 GB são "outros" e 2,8 GB são fragmentação.

 Leia primeiro. O handoff de 28/11 à noite (`HANDOFF-CONTINUACAO-20261128.md`) continua valendo para tudo o que é RT
 (arena, dxr, faults). Este cobre o que veio depois: a fila de textura.

## 1. RESUMO EXECUTIVO

- **Base de jogo continua `d49968289`** (wt-coolfox-rtx, branch `local/coolfox-water-transmission`, exe `019ed582b164`). NADA foi promovido nesta sessão.
- **O pedido do jogador é "TEXTURA PRIMEIRO"**: textura residente sem estourar a VRAM, depois fluidez; meta final 60 fps com RT.
- **Achado principal**: a textura falta por EVICÇÃO SEM READMISSÃO. Ao entrar no mundo o título liga ~15.500 texturas = 5,8 GB em segundos; a placa fica cheia e a varredura de cópias ociosas derruba para 2,6 GB; como a placa fica a menos de 256 MB do orçamento, nada volta (controle 235259: 9.640 cópias soltas, 8 feitas de novo).
- **A candidata H12je** (árvore `coolfoxtexroom`, worktree `wt-coolfox-texture-room`) deixa o passe usar intervalos livres dos blocos já pagos. Funciona (4,5–5 GB residentes contra 2,6), **estável** desde o commit `3ca3baf3b`, mas **ainda falha o aceite**: a placa passa de 16 GB e pagina, e a mediana cai para 4,4–4,6 FPS (controle 5,7).
- **Por que a placa passa**: há TRÊS pools de textura crescendo cada um por conta própria, mais arenas e cópias de buffers. Um deles (heaps de tiles, texturas ≥ 1 MiB) não tinha regra nenhuma e não aparecia no log. A v4 fecha isso e roda agora.
- **Camada de debug da D3D12 instalada no PC** (autorizado pelo jogador, 29/11 07:36–07:48, "Graphics Tools" do Windows, DISM, sem reboot). De hoje em diante `-Mode diag` com `VICTORY_D3D12_DEBUG=1` NOMEIA o comando inválido (antes: `0x887A002D`, componente ausente).
- **Dos dois repositórios pedidos**: o fork NVIDIA ajuda e é fonte de correções pontuais (lista no §9); o sixmoon não ajuda no nosso gargalo.

## 2. Onde as coisas estão

| O quê | Onde |
|---|---|
| Base de jogo | `D:\VIctoryWorkspace\wt-coolfox-rtx`, commit `d49968289` |
| Candidata H12je (textura) | `D:\VIctoryWorkspace\wt-coolfox-texture-room`, branch `local/coolfox-texture-room`, commits sobre a base: `c19b2232d` → `1de496117` → `3ca3baf3b` (conserto da queda) → `63202babe` (v3) → v4 (ver `git log`) |
| Candidata H12jf (RT, páginas da estrutura compactada) | `D:\VIctoryWorkspace\wt-coolfox-packed-pages`, branch `local/coolfox-packed-pages`, commit `58714a970` (port manual do `49269a799` do fork NVIDIA). Registrada no pipeline como `coolfoxpackedpages`. AINDA NÃO FOI COMPILADA NEM RODADA. |
| Controle de referência (300 s, play, RT) | run `20261128-235259` (base d49968289): mediana 5,7 FPS (47 amostras), placa 15.902/14.862 MB, pool 6.144 MB |
| Runs desta sessão | `20261129-003421` e `-072605` (caíram: comando inválido), `-073100` (diag sem camada), `-074953` (diag COM camada: nomeou o comando), `-080025` (v2: viva, aceite falha), `-081934` (v3), v4 = a run seguinte a 08:27 |
| Hipóteses | `docs\HIPOTESES.md`: H12je (desenho, andamento, v2 resultado, v3 aberta), H12jf, "VARREDURA 29/11 - os dois repos" |
| Relatório de textura/VRAM | `python tools\texreport.py <run> [<run>...]` |
| Novo na candidata | linha de log `memory of the card by use` (divisão da VRAM; v3 em bytes por bug, corrigido na v4) |

## 3. O que esta sessão provou (cada afirmação com a run)

1. **A queda `a host command list did not close (0x80070057)`** (runs 003421, 072605) era defeito do MEU port, nomeado pela camada de debug na run 074953: `ResourceBarrier: Committed Resource ('texture 512x512 f56 flags 0x0') cannot use aliasing barrier since committed resource memory cannot be aliased (id=528)`. Causa: `pool::texture` passava "não cria bloco" como um `make()` que devolve `None`; o pool trata `None` como BLOCO QUE FALHOU e entra em recuo de 500 ms (`retry_growth_at`), global a todas as threads; nele, qualquer outra thread que pedisse textura sem intervalo livre caia em recurso *committed*, e o primeiro upload dele gravava a barreira de aliasing (inválida para committed). O crescimento "à frente" (`VICTORY_RIPE_BLOCKS`) chamava o mesmo `make()` a cada corte, logo o recuo era permanente.
2. **Conserto (`3ca3baf3b`)**: `Pool::take_ripe` recebe `grow` (sem permissão o `make` não é chamado: nada falha, ninguém recua); `pool::holds(texture)` (dado privado `PIECE`) — a barreira de aliasing só é gravada para textura que saiu de bloco. Isto também fecha um defeito LATENTE da base (committed + pool ligado = lista recusada). Teste novo `an_ask_not_allowed_a_block_holds_nobody_back` (falha no código anterior por construção). Suíte `victory-gpu`: 355 ok, as 2 falhas já existiam na base.
3. **v2 (080025)**: viva 248 s; 5.025 MB de cópias do título residentes; MAS placa 17.743 MB, pool 8.512 MB para 5.026 MB de peças, mediana 4,4.
4. **v3 (081934, `63202babe`)**: bloco novo só com `resource::card_margin()` (placa deixa 256 MB sob o orçamento, sem crédito pelos livres do pool) perguntado NO momento do bloco; sem committed acima da margem; linha "by use". Pool contido em 7.296 MB; arenas caíram para 784 MB (12) contra 2.295 (37) no controle — as texturas tomaram o lugar das páginas do RT; placa 16.663 MB; "outros" = 4,7 GB crescendo.
5. **"Outros" = heaps de tiles** (`tiles.rs`: heap DEFAULT de 64 MiB, 1.024 tiles de 64 KiB, para texturas ≥ 1 MiB com `VICTORY_LEVELS_ON_DEMAND=1`): criados sem perguntar a placa, sem linha no log. A v4 fecha os dois.

## 4. O mapa da VRAM (o dado que muda o tamanho do problema)

Máquina: Ryzen 5 7600 (6 núcleos/12 threads), 64 GB RAM, RTX 5070 Ti **16 GB**. Orçamento WDDM: 14,5–15,2 GB (varia). Series X: 16 GB unificada, ~13,5 GB para jogos, 8 núcleos/16 threads.

**A placa está sempre cheia** (~15,8 GB em uso contra 14,8 de orçamento), com RT (pool 6,1 + arenas 2,3 GB) e sem RT (pool 8,1, arenas 0; run 192600). O pool cresce até a regra mandar parar.

No fim da v3 (linha "by use", MB): blocos de texturas 7.296 (2.730 livres dentro) | heaps de tiles (não nomeado: dentro de "outros") | arenas 784 | cópias de buffers na placa 1.022 | alvos que o host renderiza 2.819 | em uso 16.663 | **outros 4.742**. No começo da run (antes do mundo) os "outros" são ~1 GB (driver/runtime).

Quem decide cada um hoje:
- blocos de 64 MiB: regra `room()` do passe + (v3) `card_margin()` por bloco.
- heaps de tiles: NENHUMA (v4: `card_margin()`).
- arenas do RT: `arena_room_kept` + `VICTORY_RT_FAULT_MB` (1024 MB de páginas de falta).
- cópias de buffers na placa: `VICTORY_CARD_BUFFERS_MB` (1024) / `MIN_KB` (64).
- alvos: o título (perfil de console).

**Consequência medida**: cada GB que uma categoria toma sai de outra. Dar textura tira páginas do RT (arenas 2,3 → 0,8 GB); dar RT tira textura. Sem um orçamento global explícito, a soma passa do físico e o sistema pagina (v2: 17,7 GB numa placa de 16).

## 5. Big picture: o que separa do "60 fps com RT, nativo, sem encher a VRAM"

Números medidos (logs de 28/11 e 29/11):
- Regime estável (controle 235259): ~150 ms por quadro = 6,5 FPS. CPU do lado da camada: cópias/refreshes ~68 ms, cópia-de-volta/aterrissagem ~40 ms, passe do heap ~19 ms, refreshes de textura ~26 ms (somam entre threads; parte se sobrepõe). GPU: 22–46 ms. Logo **o quadro é limitado pelo trabalho da camada na CPU**, não pela placa.
- Regime de entrada/corte: 1 s+ por quadro — o título reconstrói o mundo de RT (757–1.458 dispatches de builder por quadro; "nothing of ours queued 1.575 ms").
- Estado da arte público (sixmoon/foxhound, README de 28/11): **21–33 fps num RTX 5090 com 9950X3D, SEM ray tracing** ("the game's own can be turned on, but it is slow and the picture breaks"); CPU da camada 20–27 ms + GPU ~25 ms por quadro.
- O que a camada faz: o título é código x64 (roda nativo na CPU), mas grava buffers de comando da RDNA2 e shaders na ISA do console; a camada traduz comando a comando para D3D12 do PC e cada shader para DXIL. A memória unificada do console não existe no PC: tudo que a GPU lê tem de ter cópia na VRAM, e tudo que o título escreve tem de ser detectado e copiado. Esse "detectar e copiar" é o custo de 100+ ms por quadro.

Para 60 fps (16,6 ms) com RT seria preciso, ao mesmo tempo:
1. CPU da camada ≤ ~10 ms por quadro e fora do caminho crítico: hoje ~100–130 ms → fator ~10.
2. GPU ≤ 16 ms COM RT: hoje 22–46 ms já sem contar o build de RT (que passa de 1 s quando o título reconstrói).
3. Texturas + alvos + RT dentro do orçamento de VRAM sem paginar (esta sessão: em curso).

**Verdade sem enfeite**: nenhum fork público chega perto do item 1 ou 2; o melhor resultado publicado é ~25 fps sem RT numa placa 3× mais rápida que a nossa. Não prometo 60 fps com RT; o que dá para fazer é derrubar os gargalos na ordem em que aparecem, medindo cada um. A ordem, pelo que está medido:
 a. **VRAM com orçamento global** (textura residente sem paginar) — em curso (H12je v4).
 b. **CPU da camada**: a maquinaria de cópia/comparação (refreshes, write-watch, 96 mil faltas de página/s, aterrissagem). É o maior ganho de FPS disponível: se o trabalho da CPU coubesse sob o tempo da GPU, o quadro iria de ~150 ms para ~40 ms (3–4×). Referências de ideias no fork NVIDIA: `27d312d38` (refreshes sem trava), `54d7e6424` (MEMORY_NO_WAIT), `0a55f7f24`, `059e5c5c4`, `d3…` (lista no §9). Todas em outra linhagem: portar à mão, uma por run.
 c. **GPU**: qualidade dos shaders traduzidos (wave64 em wave32) e o custo do RT emulado (builder por compute traduzido).
 d. Trava de 30 fps do próprio título (issue #2469): só no fim.

## 6. Próxima sequência exata (na ordem)

1. **Ler a run da v4** (`runs\<run>\summary.txt`, `python tools\texreport.py <run> 20261128-235259`, e as linhas `memory of the card by use`). Aceite: placa em uso ao fim ≤ ~16,1 GB; mediana ≥ 5,1; cópias vivas ≥ 2,6 GB (ideal ~5 GB); 0 quedas. Se "outros" ainda crescer sem nome: o próximo suspeito é memória de pipelines/PSOs e heaps de descritores (medir com `VICTORY_CARD_BUFFERS_MB=64` numa run diag para separar).
2. Se a v4 cumprir: **promover** os commits da candidata para a base (`git -C wt-coolfox-rtx cherry-pick c19b2232d 1de496117 3ca3baf3b 63202babe <v4>`), gate `-WarmOnly`, e uma repetição quente de 300 s na base. Se não cumprir: registrar e ajustar a margem (`REAL_MARGIN` 256 → 512/768 MB) como H12je v5 — é switch só se virar variável de ambiente; hoje é constante.
3. **Orçamento global de VRAM** (hipótese nova, H12jg): um limite para a SOMA (texturas + arenas + cópias de buffer) abaixo do orçamento WDDM menos uma folga fixa (ex.: 1 GB), com as categorias dividindo por prioridade: alvos > RT arenas (com teto) > texturas. Hoje não existe essa soma.
4. **H12jf** (RT, páginas da estrutura compactada): compilar a `coolfoxpackedpages`, gate, run 300 s contra um controle da base; procurar a linha `a packed structure gave way to another one at the same address`. Fecha ou não o caso de quadros de segundos ao transmitir.
5. Ir para o item 5.b (CPU da camada), um port por run, sempre com `tools\envdiff.py` antes de atribuir resultado.

## 7. Comandos (cole no terminal; sem `TERM`; fora do sandbox)

Run da candidata de textura (300 s, RT, contra o controle):
```
cd /d D:\VIctoryWorkspace
env -u TERM powershell.exe -NoProfile -ExecutionPolicy Bypass -File ./pipeline.ps1 -Tree coolfoxtexroom -Mode play -CandidateVisual -ControlRun 20261128-235259 -MaxSeconds 300 -Switches "VICTORY_BVH_BUILDER=1;VICTORY_ACTIVATE_RAYS=1;VICTORY_FILL_TITLE=1" -Note "H12je vN: <o que mudou>; RT; controle 20261128-235259"
```
Diagnóstico com a camada de debug (o controle tem de ser do MESMO modo e temporizador):
```
pipeline.ps1 -Tree coolfoxtexroom -Mode diag -DeepDiagnostics -CandidateVisual -ControlRun 20261128-175931 -MaxSeconds 180 -Switches "VICTORY_BVH_BUILDER=1;VICTORY_ACTIVATE_RAYS=1;VICTORY_FILL_TITLE=1;VICTORY_D3D12_DEBUG=1" -Note "H12je-diag: <motivo>"
```
Ler uma run:
```
python tools\texreport.py <run> 20261128-235259
grep "memory of the card by use" runs\<run>\run.err | tail -5
grep -c "did not close\|device removed" runs\<run>\run.err
```
Testes da candidata (fora do pipeline):
```
cd /d D:\VIctoryWorkspace\wt-coolfox-texture-room
set CARGO_TARGET_DIR=D:\VIctoryWorkspace\target-coolfox-texture-room
cargo test -p victory-gpu --lib -- pool:: resource::tests::only_free tiles::
cargo check -p victory-gpu --features diagnostics
```

## 8. Erros de método desta sessão (não repetir)

1. **"Declinar" devolvendo `None` num caminho que trata `None` como falha muda estado global** (o recuo do pool). Toda recusa nova tem de ser distinguível de "falhou". Custou 3 runs.
2. **Apóstrofo dentro de `-Note` em aspas simples fecha a string do bash** (a run nem lançou). Nota sem apóstrofo, ou aspas duplas.
3. **Arquivo baixado por engano dentro da worktree** (`nv_commits.json`) fez a guarda de árvore limpa recusar; conferir `git status` antes de lançar.
4. **`-Note` com controle de outro modo/temporizador é recusada** (`-CandidateVisual` exige controle igual em modo e temporizador).
5. **Afirmei "pool do controle meio vazio", "corrigi", e des-corrigi**: o certo está nos números — na candidata, pool − livres = cópias vivas do título exatamente; logo no controle (6.144 MB de pool, 2.608 MB vivos) havia ~3,5 GB livres. Alvos que o host renderiza NÃO ficam nos blocos de 64 MiB.
6. **A camada de debug não estava instalada** e a primeira run diag a pediu em vão; agora está. Se o PC for formatado, instalar de novo (`DISM /Online /Add-Capability /CapabilityName:Tools.Graphics.DirectX~~~~0.0.1.0`, elevado).
7. `docs\HIPOTESES.md` tinha 1 byte UTF-8 inválido (linha 836, "começo") que impedia o leitor de arquivos de abrir; corrigido (cópia em `HIPOTESES.md.bak-20261129-utf8`). `README.md` da raiz também tem bytes inválidos (não é nosso, não mexi).

## 9. Os dois repositórios pedidos (resumo; detalhes em HIPOTESES.md, "VARREDURA 29/11")

- `trustno1-coder/VIctory-NVIDIA`: 765 commits novos (ondas 1–6 do upstream). Vale portar, por ordem: `49269a799` (páginas da estrutura compactada — já é a H12jf), `99b285525` (PLANE_SAME/PLANE_PIN), `27d312d38` (refreshes sem trava), `63f38f150` (pool de UAV), `8faef60ce` (VRAM por uso), `dbba4ad7b` (PARTIAL_WRITTEN). Já equivalentes na base: `de2d4ba1b`, `5b66a1d0e`. Mesma ideia da H12je em outra linhagem: `a38716d` (upstream) + `e29da098c`.
- `srmooon/sixmoon`: fork do foxhound com launcher/menu; "Save memory" troca RAM por VRAM (ReBAR) — o oposto do nosso limite. Nada a portar agora.

## 10. Estado do pipeline e arquivos novos

- `pipeline.ps1`: árvore `coolfoxpackedpages` registrada (7 sítios, 0 erros de sintaxe; cópia `pipeline.ps1.bak-20261129-0749`). Árvores da sessão anterior continuam (`coolfoxtexroom` etc.).
- Ferramentas: `tools\texreport.py`, `tools\_add_tree_h12jf.py` (registro de árvore com âncoras conferidas).
- Remotos no repo `VIctory` (só fetch): `nvidia-fork/main` em `829188e96`, `sixmoon/main` em `5c8063ed20`, `origin/main` em `63bcca43c6`.
