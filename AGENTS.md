# VIctory / GTA VI: regras de trabalho

Fonte única das regras. `state.ps1` copia este arquivo para `C:\cyberhunt\.cursor\rules\victory-gta6.mdc`
(regra `alwaysApply` do Cursor) ao fim de cada run. Editar **aqui**, nunca no `.mdc`.

Alvo: GTA VI (dump Xbox Series `GTA6.Xbox.v1.0.2.1-<jogo>`) pelo VIctory numa RTX 5070 Ti (só ondas de
32 lanes), com imagem real no mundo, FPS jogável e sem congelar o PC.

## Protocolo de sessão (nesta ordem, sempre)

1. **Repositórios primeiro.** Rodar `upstream.ps1 -BaseRef <ramo da árvore em trabalho>` (fetch dos remotes +
   issues/PRs) e ler `docs\UPSTREAM.md`: a tabela "nossos draws descartados por motivo x commits" e os marcados
   **NOVO**. O fork da NVIDIA é o remote `nvidia-fork` do repo `VIctory` desde 30/11 (main + cabeças de todos os
   PRs em `nvidia-fork/pr-*`): antes disso o `fetch --all` não o buscava e 314 commits do main passaram um dia
   sem ser vistos. Sem `-BaseRef`, o relatório conta o que falta em relação à CoolFox (base antiga), não à nossa
   árvore. Antes de montar árvore nova: `python tools\defaults_audit.py <base>..<head>` (regra 29).
2. Ler `docs\STATE.md` (gerado: árvores, cobertura offline, TDR, últimas runs, análise da última run).
3. Ler `docs\HIPOTESES.md` (fila do que testar, com comando e critério de aceite).
4. Analisar o log da última run antes de mudar qualquer coisa: `runs\<run>\analysis.txt` e
   `python tools\perframe.py <run>...` (mediana das linhas "per frame" na janela pesada do mundo; a última linha do
   log só vale o último segundo).
5. Rodar a primeira hipótese `ABERTA` pelo `pipeline.ps1` com `-Note "Hn: ..."`.
6. Registrar o resultado em `docs\HIPOTESES.md` (CONFIRMADA / REFUTADA / INCONCLUSIVA, com a run e o número
   ou a captura que sustenta). O que o resultado sugerir entra como hipótese nova na fila.

## Onde as coisas estão

| O quê | Onde |
|---|---|
| Ciclo de teste | `pipeline.ps1 -Tree play\|testers\|cand\|fx\|fxnew\|fxnext\|r4play\|perf -Mode play\|diag -Note "Hn: ..."` |
| Árvore `play` | `wt-wave64`, branch `play-1440p` (main + wave64 EMULATE + nossos patches), exe em `target-play\diag` |
| Árvore `testers` | `wt-testers`, branch local `fps-testers` (`r4tedx/integration/testers@94e0ea5` + nossos commits de FPS e de pré-compilação), exe em `target-testers\diag`, cache em `cache-testers` |
| Árvore `cand` | `wt-cand`, branch `fps-merged` (testers + indirect-wave-dispatch); no jogo encerra aos 3–9 s — só para medição offline / bissecção |
| Árvore `fx` | `wt-fx`, branch `fx-main` (`fxceless/victory-fork` + chave de cache + `translate --cache`); **líder de imagem** (plano do jogo, sem 1440p); cache em `cache-fx`, `noInherit` + `noSkipFile` |
| Árvore `fxnew` | `wt-fxnew`, candidata do fxceless baseada em `9376fd60`; exe em `target-fxnew\diag`, cache próprio em `cache-fxnew` |
| Árvore `fxnext` | `wt-fxnext`, fxceless `f85101b6`; exe em `target-fxnext\diag`, cache próprio em `cache-fxnext` |
| Árvore `perf` | `wt-perf`, victory-perf `97c3aa24`; exe em `target-perf\diag`, cache próprio em `cache-perf`. Perfil explícito com `-ConsoleProfile` |
| Árvore `r4play` | `wt-r4play`, candidata `r4tedx/integration/play@08c1d354`; exe em `target-r4play\diag`, cache próprio em `cache-r4play`. Começar pelo censo offline de chaves dos PSOs |
| Shaders pré-compilados | `pipeline.ps1 -Tree <arvore> -WarmOnly -Note "..."` → `runs\state\precompiled-<arvore>.txt` e `precompile-<arvore>.log` (um hash por shader) |
| PSOs compute selecionados | `pipeline.ps1 -ComputePsoInputs <arquivos .dxbc> ...` → `prebuild-pso.log`. Usa a biblioteca da run e exige que todos os PSOs pedidos sejam aceitos. Pode combinar com `-WarmOnly`. |
| Diagnóstico de imagem | `pipeline.ps1 -Mode diag -DeepDiagnostics -DumpTargets -CaptureFrames <quadros> ...` → comandos, alvos PNG, culling, tempos e relatório de validação, se disponível. `launch.json` guarda a configuração efetiva da execução. |
| PSOs do shader pack | `-WarmPipelines` em exe com prebuild. Com `-WarmOnly` e `VICTORY_PREBUILD_KEYS` em `-Env`, lista as chaves e recusas sem construir os PSOs |
| Memo por chave | `runs\state\bykey\` — cobertura e warm reutilizados ao trocar de branch e voltar |
| Comparar traduções | `tools\compare_entries.py runs\state\entries-A.log runs\state\entries-B.log [run.err...]` |
| Faixa de benchmark cronometrado | `notice.ps1`, usada com `-MaxSeconds` quando a faixa está habilitada |
| Rascunho de cherry-pick | `wt-scratch` (usado só pelo `upstream.ps1`) |
| Repositório de remotes (só `git fetch`) | `VIctory`, em `testers-hot`, **não compila** |
| O que falta trazer dos forks | `upstream.ps1` → `docs\UPSTREAM.md`, `docs\UPSTREAM-LOG.md`, `runs\state\upstream-backlog.json` |
| Estado gerado | `state.ps1` → `docs\STATE.md` |
| Análise de uma run | `analyze.ps1 -Run <pasta>` → `analysis.txt` (tempo por frame, draws descartados por motivo, sistema) |
| Resumo de uma run num comando | `python tools\runcheck.py <run>...`: veredito e falhas, os termos do quadro por faixa de draws (`tools\terms.py` — preparo, espera de GPU, cópia de volta, cada coluna com o nome no script), texturas esperando sala, a memória da placa por tipo, o piscar da gravação de tela (`tools\flicker.py --pasta`) e a folha de contatos (`runs\<run>\folha.png`). Rodar depois de toda run de jogo com gravação |
| Gravação de tela | `python tools\screenrec.py --out runs\<run>\screenrec --depois 35 --segundos 150 --fps 10 --escala 0.5 --afinidade 0xC00` — acha so' o `victory.exe` com a janela do jogo (o título roda dentro dele; o primeiro victory.exe é o da pré-compilação) |
| Medianas do log ao longo da run | `python tools\perframe.py <run>...` (as linhas "per frame" do host: preparo e suas partes, tells, tempo da placa, relay; janela = primeira a última linha de fps com 2.000+ draws) e `python tools\lastlines.py <run-A> <run-B> "<regex>"...` (a última linha que casa, das duas runs, lado a lado) |
| Censo da placa por pipeline | run com `-Switches "...;VICTORY_CARD_METER_PIPELINES=1"` (medidor custa ~30% do fps: run de medição) e `python tools\cardpipes.py <run>` — ms por quadro, ligações por quadro e µs por ligação de cada pipeline, e o histograma por custo de cada ligação |
| Quem gasta o CPU | `python tools\procs.py --out runs\<run>\procs.csv --segundos 320` (por processo: total, kernel, interrupção, DPC e os processos que mais cresceram) e `python tools\threads.py --pid <victory.exe> --segundos 280 --out runs\<run>\threads.csv` (tempo de **CPU** por fio, com o nome dos fios nossos: `victory-submit`, `victory-list-N`, `victory-relay`…; tempo de CPU não muda com preempção) |
| Árvore nova no pipeline | `python tools\add_tree.py <nova> <origem> <pasta da worktree> <pasta do target> <cache> "<comentário 1>" ...` — clona a entrada da origem (regra 26: cópia, âncoras contadas, grava no fim) e põe o nome nas cinco listas |
| Lançadores do jogador | **`JOGAR.bat` = base oficial** (hoje a C22; `tools\jogar-c22.ps1`: ambiente efetivo de uma run de referência + menu F1 salvo). `JOGAR-C22.bat` é o mesmo; `JOGAR-C19.bat`, `-C18`, `-C11`, `-C12`, `-C13`, `-C14` são referências das árvores anteriores |
| Porta de máquina quieta | `python tools\quietgate.py --max-fora 20 --espera 1500` antes de lançar — só devolve 0 quando uma amostra de 10 s mostra ≤ 20% do PC ocupado fora do nosso processo (em 30/11 as mesmas árvores fizeram 19–20,8 com 22–26% e 17,7–17,9 com 40–42%: o Chrome do jogador decide mais que a mudança testada) |
| O que o runtime recusa ao fechar uma lista | `runs\state\closeprobe` (`cargo run --release --offline`): grava um comando e fecha; mediu 0x80070057 para copia entre formatos de bloco diferentes (BC7 <- BC3), indice fora da faixa, caixa fora do bloco em BC, transicao igual a igual ou escrita|leitura ou sem recurso, heap nao visivel, CopyBufferRegion passando do fim; S_OK para lista vazia, UAV global, recurso destruido antes do Close, reset enquanto grava. Com `VICTORY_HOST_TAIL=<n>` (nosso; 0 por padrao) o fail() do Close imprime os ultimos comandos NOSSOS por fio (barreiras, copias, marcas do close) |
| Rastro de comandos numa quebra | `-Switches "...;VICTORY_LIST_TAIL=512"`: o `fail()` imprime os últimos comandos traduzidos de cada fio; minidump em `<target>\diag\crash-<pid>.dmp`, pilhas com `cdb -z <dmp> -y <pasta do pdb> -c ".lines; ~*kn 40; q"` e `tools\dumpthreads.py` / `threadwith.py` / `framefind.py` |
| Amostrador do sistema | `sysmon.ps1` → `runs\<run>\sys.csv` (CPU, RAM, GPU, VRAM a cada 2 s) |
| Histórico | `runs\history.csv`, uma pasta por run em `runs\` |
| Pipelines pulados em toda run | `skip_pipelines.txt` (hash + evidência por linha) |
| Suspeitos de prender a GPU | `runs\suspects.txt` |

Tudo acima fica em `D:\VIctoryWorkspace`.

## Regras

As marcadas **[guarda]** são conferidas pelo `pipeline.ps1`, que recusa a run se forem violadas.

### Execução
1. **Toda run passa pelo `pipeline.ps1`.** Ele compila, confere o exe, mede a cobertura, pré-compila os
   shaders, lança com Enter automático em prioridade baixa e com 2 threads lógicos reservados para o resto do
   PC, amostra o sistema, vigia e analisa. Por padrão a janela fica aberta para teste manual, sem faixa. O
   parâmetro `-MaxSeconds` ativa o cronômetro de um benchmark, `-ShowNotice` ativa a faixa e
   `-ManualClose` força o modo manual.
2. **[guarda] Uma hipótese por run, declarada em `-Note`.** Sem `-Note` o pipeline recusa.
3. **[guarda] Árvore commitada.** O exe tem de corresponder a um commit; o pipeline recusa árvore suja
   (`-AllowDirty` só com o motivo na nota). O commit vai para `history.csv`.
4. **[guarda] Um switch só existe se estiver no exe.** A etapa VERIFY procura no binário as strings da
   árvore e de cada `-Env VICTORY_X=...`. Código achado por grep não prova nada sobre o exe que roda.
5. **[guarda] Toda run em jogo exige aquecimento de todos os shaders para a chave atual.** O comando é `translate --cache`
   nas árvores antigas ou `translate --warm all` na fxnew. Medido em
   24/11: `victory translate` sozinho NÃO grava no cache da run, só mede cobertura; o cache enchia durante o
   jogo e cada exe novo começava do zero (run 152433: 0 do cache, 326 traduzidos no jogo, 1.500 pipelines na
   fila). Árvores com o nosso commit `translate --cache` pré-compilam tudo antes da run (25.012 shaders, 8 min) e
   usam chave estável (`VICTORY_SHADER_CACHE_KEY` = hash das fontes do tradutor + switches da hipótese): mexer só
   na camada de GPU não esfria o cache; mexer em `crates\victory-shader` ou num switch esfria. O `analysis.txt`
   mostra "N vieram prontos do cache, M traduzidos durante a run"; M tem de ser 0 para comparar FPS. A fila de PSOs
   é medida à parte. O resumo registra seu pico e a última amostra para identificar quando é preciso repetir.
6. **Diagnóstico custa FPS.** `VICTORY_GPU_TIMING` e `VICTORY_D3D12_DRED` só em `-Mode diag`. FPS só se
   mede em `-Mode play`.
7. **Árvore de fork é candidata inteira, com cache próprio.** Entra como linha na tabela `$trees` do
   pipeline, em worktree própria, e roda pelo mesmo ciclo. Comparar árvores pela cobertura offline
   (`runs\state\coverage-<arvore>.txt`) antes de gastar uma run: `-WarmOnly` mede sem abrir o jogo.
7b. **A análise vale o que o log permite ler.** O jogo herda o ambiente do pipeline: um `TERM` de shell
    Unix (ex.: `TERM=xterm-256color` vindo do terminal da IDE) faz o tracing emitir códigos ANSI no
    `run.err` e o `analyze.ps1` não parseia nada — a run 20261128-192600 registrou mediana 0,0 com o
    jogo rodando 193 s no mundo até a reanálise com o log limpo (22.215 escapes; bruto preservado em
    `run.err.ansi`). Guarda no `pipeline.ps1`: `TERM` é removido e `NO_COLOR=1` imposto antes de abrir
    o jogo. Se uma run vier com escapes mesmo assim: limpar o log (guardando o bruto) e reanalisar
    (`analyze.ps1 -Run <caminho absoluto>`) antes de registrar qualquer número no histórico.
7c. **O A/B vale o que o `launch.json` efetivo diz, não o `-Note`.** A H12gj (20261127-155933)
    declarava mudar só THIN/JOIN_PARTS e mudou 16 switches: daí até a H12ir a cópia-de-volta
    ficou 33–106 ms e ~40 runs perseguiram sintomas. Antes de atribuir resultado a uma opção,
    comparar o `environment` das duas runs (`tools\envdiff.py <run-A> <run-B> ...`).
    O perfil do launcher da CoolFox (`Play-VIctory.cmd` de `f4b48ad7`, menos THIN, JOIN_PARTS,
    INDIRECT_BATCH e CARD_REHASH_RUNS) é o `env` padrão da árvore `coolfox` no `pipeline.ps1`
    desde 28/11; o ray tracing entra só por `-Switches` (`VICTORY_BVH_BUILDER=1;
    VICTORY_ACTIVATE_RAYS=1;VICTORY_FILL_TITLE=1`).
7d. **Porta de hook só vale com a linha que prova que pegou.** O título importa os métodos do
    `XboxBvhBuilder.dll` pelo executável principal (tabela de import do
    `game_scarlett_master.exe`, por nome), ligados uma única vez em `run.rs` por
    `image.bind_imports(&with_dlls, …)` — não pelas DLLs que ele carrega depois. A primeira
    porta de `dxr.rs` envolveu o resolvedor errado e a run 20261128-225827 mediu nada. Regras:
    ler a tabela de import e a ordem de bind antes de portar; e `run.log` tem de trazer
    `builder hook … -> wrapper … (real …)` para o tamanho compactado estar sendo respondido.
    Módulo portado silencioso ganha a linha.

### Segurança do PC
8. **[guarda] GPU presa congela o PC pelo `TdrDelay`.** Medido: 180 s de tela congelada com
   `TdrDelay=180`; com `TdrDelay=10` o driver reseta em ~13 s e o processo sai sozinho. O pipeline recusa
   rodar com `TdrDelay>30` ou com a alteração ainda sem reboot, salvo `-AcceptFreeze`.
9. **Registro e reboot são decisão do usuário.** Propor, explicar o custo, não aplicar sozinho.
10. **Nenhum processo zumbi, e conferir que morreu.** Um processo preso numa espera da GPU sobrevive ao
    `Stop-Process`; o pipeline confere e informa se continua vivo.
11. **PC engasgando se explica com `sys.csv`, não com palpite.** Medido na run 144822: CPU total 85%
    (o jogo 74% dos 12 threads, compilando pipelines), GPU 8%, VRAM 12 de 16 GB, RAM livre 33 GB.

### Evidência
12. **Só afirmar o que o log ou a captura mostra.** "Funcionou" exige o número ou a imagem. O resto é
    hipótese e vai escrito como hipótese em `docs\HIPOTESES.md`.
13. **`window closed` no log é fechamento pelo usuário** (botão X, Alt+F4). No modo manual, o pipeline
    aguarda a saída do jogo antes de registrar `ENCERRADA_MANUAL` e analisar as amostras. Em benchmark
    cronometrado, fechar antecipadamente dá `JANELA_FECHADA` e torna o resultado parcial. A faixa é
    usada apenas no benchmark cronometrado. As proteções contra falhas de GPU seguem ativas em ambos os modos.
14. **Não aplicar fix de issue sem o sintoma no nosso log.** Exemplo: #747 (slots dinâmicos) descartado
    porque o log tinha zero `no dynamic slots`.
15. **`+0x23cf683` (escrita em 0x0) é o watchdog do jogo, não corrupção** (issue #630): os presents pararam
    por dezenas de segundos. Procurar o que parou (`host submission still running`, `slow host submission`).
16c. **Framegen e DLSS ficam fora da mediana.** `F7` ou `VICTORY_FRAMEGEN=1` / `VICTORY_DLSS=1` são opt-in de quem joga. O pipeline apaga as duas variáveis, salvo `-Env` num teste manual. Framegen só repete a imagem nativa. DLSS não troca pixel: NGX não está ligado. Nenhum dos dois conta como 30 fps.
16. **FPS de terceiros: separar menu/loading de mundo aberto.** 30 fps em menu é comum; no mundo, os relatos
    públicos ficam entre 0,1 e 4 fps (fork fxceless ~2,5–4 numa 4070; testers ~2 aqui) e o `INTEGRATION.md`
    do r4tedx registra cena preta nas runs sem trava. Afirmação de "roda liso" precisa de link.
16b. **Controle real (devices 0–3) remove o pad substituto do teclado (device 4).** Com pad conectado,
    `VICTORY_KEYS` só no teclado (device 5) não passa do seletor de conta. As teclas scriptadas têm de
    setar também os botões do pad hospedeiro. Medido: H11–H11d parados a 30 fps / 13 draws no menu;
    culpamos a árvore até a run de controle na testers falhar igual. `analyze.ps1` imprime os dispositivos.

### Imagem
17. **Imagem se mede em draws descartados por motivo**, não em contagem de shaders: seção 2 do
    `analysis.txt`. Um motivo com 900 draws/frame vale mais que cem shaders raros.
18. **`being made` é fila de compilação de pipelines, não defeito.** A biblioteca de pipelines
    (`<cache>\pipelines`) persiste entre runs; a primeira run de uma árvore tem a fila cheia. Repetir a
    run antes de julgar a imagem.
19. **Skip é perda de imagem.** Cada hash em `skip_pipelines.txt` ou `-ExtraSkip` é geometria ou efeito
    que deixa de ser desenhado. Entra só com evidência, reduz-se por bissecção, sai quando não for
    necessário.
20. **Suspeito de trava = pipelines da submissão presa.** Se algum foi criado segundos antes, é ele; se
    todos já rodavam há minutos, a trava depende dos dados e a bissecção é pelo grupo.
21. **Julgar a imagem pelas capturas da run, e saber o que a captura mostra.** O `VICTORY_PRESENT_1440P`
    apresenta o alvo 2560x1440 do mundo, que é o buffer de IDs de triângulo (cada triângulo numa cor chapada,
    personagens em arco-íris): prova que a geometria rasteriza, não que os shaders de material e luz rodam.
    Imagem correta = cores de material e iluminação, não esse alvo. A lista de frames capturados tem de cobrir
    o frame em que o mundo entra (888 a 3.473 conforme a velocidade do boot); o pipeline captura até o 9000.
21b. **Tempo de frame que não aparece na linha de fps existe.** A linha `copy time per frame` (nosso commit de
    instrumentação) separa snapshots, comparação da cópia-de-volta, páginas não mapeadas e write-watch. Otimizar
    só o que ela mostrar como maior; registrar antes e depois na mesma unidade.

### Evolução com os repositórios
22. **Candidato de fork entra por cherry-pick de um commit, na worktree, se o `upstream.ps1` marcou
    LIMPO.** CONFLITO significa que depende de outros commits do mesmo fork: usar a árvore do fork como
    candidata (regra 7) em vez de costurar marcadores em `lower.rs`/`shader.rs`.
23. **Cada candidato é uma hipótese com critério numérico**: a coluna de `history.csv` que deve mudar
    (`descartados` cair, `seg_mundo` subir, `copias_ms` cair, `fps_mediana` subir).
24. **Resultado nosso que interessa ao upstream volta para lá em números**, no formato pedido pelo
    `INTEGRATION.md` (GPU, driver, descartados por motivo, bloco de device removed, switches). Nunca
    arquivos do jogo, dumps de shader nem capturas de tela.
25. **Regra nova nasce de erro medido.** Quando um erro de processo se repetir, escrever a regra aqui e,
    se der para conferir por máquina, a guarda no `pipeline.ps1`. Exemplo de 24/11: parâmetro `$Tree`
    colidiu com a variável `$tree` (PowerShell não diferencia maiúsculas) e a build rodou na pasta
    errada; parâmetros de script têm nome diferente de qualquer variável interna.
26. **Editar o `pipeline.ps1` por script exige três passos, na ordem: cópia, âncora conferida,
    sintaxe reconferida.** Em 28/11 um script que clonava a declaração de uma árvore copiou só a
    primeira linha (`nome = @{ dir = …`) e deixou o `need`/`env` da árvore anterior sem dono: 8
    erros de sintaxe e nenhuma run poderia ser lançada, sem cópia de segurança para voltar.
    Regras: (a) `cp pipeline.ps1 pipeline.ps1.bak-<data>-<hora>` antes do primeiro `sed`/script;
    (b) cada âncora conferida por `assert` de contagem **antes** de gravar, e gravar só no fim;
    (c) depois de gravar, `Parser::ParseFile` com **0 erros** e uma conferência funcional
    (todas as árvores com `need` e `env` em número igual). Uma árvore nova entra em **seis**
    lugares: `ValidateSet`, a guarda do `-CandidateVisual`, `$coolfoxWarm`, `$coolfoxPsoWarm`,
    a lista da linha ~615, a da ~733 e a tabela `$trees` — `grep -c <nome>` tem de dar 7.
    Ferramenta genérica que faz os três passos: `python tools\register_tree.py <nome> <última árvore>
    <pasta da worktree> "<string de prova no exe>" "<comentário 1>" "<comentário 2>"`.

### Imagem: descrever o defeito pela forma antes de abrir frente
27. **"Textura faltando" não é um diagnóstico: a forma do defeito nas capturas é.** Em 29/11 gastei
    o dia no pool de cópias (H12je, 7 runs) acreditando que a textura que faltava era cópia sem sala,
    porque os contadores diziam "11 mil texturas sem cópia". As capturas do controle nos quadros
    1300–1500 mostravam outra coisa: blocos de *tile* (~64 px, recorte em escada) em rosto/pescoço,
    mudando de lugar a cada quadro, nas builds com 2,6 GB e com 4,6 GB de texturas residentes —
    textura lida por tabela, com páginas mapeadas pelo título depois da cópia. Regra: antes de abrir
    uma frente de imagem, **abrir as capturas do controle no mesmo ponto** e escrever a forma
    (bloco de tile, textura inteira, cor, intermitente ou fixa); contar sem ver a forma não prova
    que aquele contador é o defeito visível. Dois cuidados medidos no mesmo dia: runs no mesmo
    número de quadro não estão no mesmo ponto da cena (o progresso não é determinístico) — comparar
    pelo momento (legenda/ângulo); e uma captura limpa não prova conserto se a vizinha tem o defeito.

28. **Árvore nova do fork = main novo + cherry-picks, nunca o merge da nossa linha inteira.** Medido em 30/11
    (C12): o merge de `local/nvidia-rt9` no main 84bd61e2c deu 24 arquivos e 127 blocos de conflito, e 52 erros
    de compilação — peças do PR #3102 penduradas no `host.rs`/`watch.rs` antigos; cada conserto puxava outro.
    Os cherry-picks um a um (36 commits: hotfix final de 29/11, PRs, nossos consertos) deram 21 limpos e 15
    com conflito local, resolvidos em uma hora. Do merge fica a lição: o que depende de `host.rs`/`watch.rs`
    de outra linha (o #3102 do lado do host) não se costura — ou entra como candidato próprio, ou fica fora.
    Ferramentas: `tools\conflicts.py <arquivo>` (lê os blocos) e `tools\resolve.py <arquivo> <arquivo>
    --ours-para|--theirs-para|--ambos-para|--manter-para <n,n>` (resolve por número do bloco; recusa bloco
    sem regra e não grava nada pela metade). `--ambos` em bloco de testes/funções corta uma função no meio:
    conferir os delimitadores depois (`cargo check` acha).

29. **Padrão que virou no código não aparece no diff de variáveis.** Medido em 30/11 (H44): o ambiente da C12
    saiu do launcher do fork, variável por variável igual — e o mar veio azul escuro. A luz volumétrica da água
    na C11 era ligada por padrão; o main novo a deixa de fora em placas de onda de 32 lanes
    (`dc76e3f23`, `VICTORY_WATER_LIGHT`), e nenhum `-Switch` mostra isso. Regras: (a) antes de montar o
    ambiente de uma árvore nova, `python tools\defaults_audit.py <base-anterior>..<head-novo>` e **um
    decidir por linha** (ligar, desligar, ou hipótese para medir) — o jogador quer tudo ligado: padrão
    desligado entra como hipótese de medição, nunca como silêncio; (b) a primeira run de imagem da árvore
    nova se compara com a gravação da árvore anterior **no mesmo plano** (praia, mar, margem do barco,
    escritório), não só pelo fps; (c) o jogador vê na tela o que a folha de contatos esconde — a observação
    dele ("o mar ficou escuro") vale como captura.

30. **Árvore nova só mede depois de quente.** Tradução nova = chave nova = biblioteca de PSOs fria: a H43
    (primeira run da C12) fez 0,2 fps com fila de PSOs em 994 — sem defeito nenhum. Ordem: pré-compilar
    (`-WarmOnly`: 0 recusas), copiar o livro do cache da árvore anterior (`known-*.bin`, `early/slow-pipelines.txt`,
    `static-samplers.txt`), aquecer offline a lista da abertura (`tools\warm_fork.ps1 -Again`), uma run de
    aquecimento, e só então a run que conta.
    Atalho medido em 30/11 (C13) para árvore com o **mesmo tradutor**: o cache de driver é por caminho do exe — o
    exe novo abre a própria pasta (nome-hash) em `D:\Caches\D3DSCache` na primeira execução (o `-WarmOnly`
    basta); copiar para ela os `*.dxcache` e `*.dxcache-wal` da pasta da árvore-mãe (os `-shm` não: são índice)
    e a primeira run de jogo já sai quente (fila de PSOs com pico 1 contra 994 de uma árvore fria) — sem run de
    aquecimento. A árvore-mãe é a pasta com o container grande (a C12: 788 MB).
31. **Run vale o CPU que sobrou fora do jogo.** Medido em 30/11: `cpu_total − cpu_victory` do `sys.csv` deu
    24–44% em **toda** run do dia; às 18:36, com o jogo **fechado**, o processo de GPU do Chrome do jogador
    (aba pesada) media 45% do PC (`tools\procs.py`). O jogo roda em `BelowNormal`: perde núcleos (e VRAM) para
    ele. `tools\runcheck.py` imprime "FORA DO JOGO"; acima de 30% a run não se compara com uma limpa. Fechar a
    aba é decisão do jogador (regra 9) — pedir, não fazer. Antes de uma run que vai ser comparada, passar pela
    porta `tools\quietgate.py`. Dentro do jogo, tempo de CPU por fio
    (`tools\threads.py`) separa trabalho real de preempção: o fio que submete gasta ~22 ms de CPU num preparo de
    ~27 ms de relógio.
32. **Arquivos LF são editados em modo binário.** `docs\HIPOTESES.md` é LF; a ferramenta de edição do agente
    grava CRLF no arquivo inteiro (30/11, duas vezes). Depois de qualquer edição: `grep -c $'\r'` tem de dar 0,
    ou inserir via Python com `open(p, "rb")`/`"wb"`. Outro erro medido do mesmo tipo (01/12): num heredoc do bash as barras invertidas de um caminho Windows
chegam ao Python como sequências de escape (`\t` vira TAB, `\v` vira tabulação vertical: "tools\terms.py" e
"D:\victory-data" ficaram com caracteres de controle no HIPOTESES.md). Texto com caminho Windows entra pela
ferramenta de escrita de arquivo ou por `bytes([92])`; nunca dentro de string Python em heredoc.

33. **Comando suspeito de recusa se mede na sonda antes de se raciocinar.** Medido em 01/12: a queda "a host command
    list did not close" (4 em ~75 runs, mais 4 em 25 no dia) rendeu um dia de hipóteses - índice fora da faixa, referência
    emprestada, corrida de tradução, fechamento duplo, alocador reposto - todas descartadas por uma sonda de cem linhas
    (`runs\state\closeprobe`) ou por um detector no exe. O que a achou: o rastro dos comandos NOSSOS na lista
    (`VICTORY_HOST_TAIL`) mostrou a cópia para a gêmea BC7, e a sonda a recusou com os comandos exatos (U1). Ordem:
    (a) rastro do que a camada gravou, não só do que o título pediu (o `LIST_TAIL` mostra as chamadas do título; o
    `HOST_TAIL`, as nossas - inclusive as que o título não pediu: gêmeas, zeros, envios, passos do close); (b) a sonda
    com os comandos exatos; (c) só então o conserto, medido na sonda antes de ir para o exe (V1/V2: bytes iguais).

## Fontes externas

- Repositório `Marvisak/VIctory` (issues e PRs). Remotes locais: alfycs, andy, belobug, bittertea, fqy, fxceless,
  lakshya, muhammed, origin, r4tedx, vitoriabr, vitutu, wasler, wbkepler, xvania7, zettrox. Referência paralela: `xcl-dev/xcl`.
- `wt-testers\INTEGRATION.md`: o que cada PR da árvore de testers faz, o que ficou de fora e por quê, e os
  relatos de testers com placa e tempo de mundo. Ler antes de mexer naquela árvore.
- Relatos de referência: #1086 (stack de nove mudanças, 0,4–0,9 fps no mundo), #841 (mundo em 1440p,
  RTX 3090), #630 (mapa dos autoencerramentos), #1247 (o que cada PR de shader destrava), #71 e #293
  (trava na entrada do mundo, tabela de descartes por motivo), #49 (resultados de testers).
- Fork público com imagem: `fxceless/victory-fork` (remote `fxceless`); README dele (2026-11-25): 2,5–4 fps,
  prólogo com textura/sol, interiores pretos, ray tracing ainda off.

## Decisao permanente: base de jogo = C22, arvore `nvidiafork20` (01/12/2026 02:40; pedido permanente do jogador de 30/11: "continue so' pare quando conseguir 60 fps ... tenha controle total")
Substitui a C19, no mesmo pedido: a C22 e' a C19 + tres consertos NOSSOS da queda intermitente. As demais regras e decisoes
continuam valendo (RT sempre on; nada capado; tudo em D:; launcher so' muda com numero; registry e reboot sao do jogador).
- O JOGADOR ABRE O `JOGAR.bat` -> `tools\jogar-c22.ps1` (ambiente efetivo da run 20261130-232634 = H85: DLSS Quality +
  geracao de quadros 3x, cache de DirectStorage, os tres padroes do #4138 desligados; KEEP_SHOWN=2; LIST_TAIL=512; tela
  cheia; menu F1 salvo por cima). `JOGAR-C22.bat` e' o mesmo. C19, C18 e C11-C14 sao referencias.
- C22 = ramo `local/nvidia-rt20` (worktree `wt-nvidia-fork20`, exe em `target-nvidia-fork20\diag`, cache
  `D:\victory-data\cache-nvidia-fork20` = copia da C19, 22,1 GB) = rt17 + a216d59a2, 2387c491b, 558872b4a,
  5b4f93e6b, 8ce93692c, 9867570ca, 87a05ffd1, 0b208e131, e3e48c853, 7eaedc552, 17f06a2a1:
  (1) `copy_texture_region` e `typed()` seguram o Arc<HostTexture> das duas texturas ate' o fim da chamada - `host_resource()`
  emprestava uma referencia de dentro de um Arc que ele mesmo soltava, e a copia morria quando outro fio a substituia
  (mais niveis, crescida) ou a solta por ociosidade, com a substituida liberada 1 s depois; (2) nenhuma copia e' gravada
  nomeando um subrecurso que a copia na placa nao tem (o indice passava modulo dos niveis em `sub_extent`);
  (3) a conferencia `alike` das duas extensoes so' AVISA (o runtime aceita copia inteira de outro formato quando o
  elemento tem o mesmo tamanho em bytes e a origem cabe no destino: as 22 de atlas por run, H97; sonda do Close); (4) a guarda no ENVIO (`record_upload`): nenhuma copia do staging nomeia nivel que
  a copia nao tem nem bytes alem do buffer de envio (a copia NOSSA gravada dentro da primeira copia do titulo);
  (5) 'a list is closed once' (9867570ca): o segundo fechamento espera o primeiro - descartado como causa (a sonda
  mediu E_FAIL, nao 0x80070057, no duplo fechamento) e mantido por ser inofensivo;
  (6) O CONSERTO (7eaedc552): a copia para a GEMEA COLOCADA de outro formato de bloco (visao BC7 sobre a memoria duma
  BC3: placed_twins) vai por um buffer da placa - o runtime recusa a copia textura -> textura entre BC7 e BC3
  (0x80070057 no Close) e aceita pelas duas copias com buffer, cada lado com o seu footprint (sonda: 65.536 bytes
  lidos de volta iguais). E' a causa da queda 'a host command list did not close'.
- A QUEDA: "host GPU failure: a host command list did not close (0x80070057)" - 4 em ~75 runs (H70, H83, H91, H93), sempre
  entre 106 e 133 s de mundo. O rastro (LIST_TAIL=512, run 20261201-012256) = o bake do titulo: nove CopyTextureRegion
  textura -> textura, destino niveis 0-8 <- origem niveis 3-11, duas listas seguidas, a segunda recusada. Causa provavel
  (nao provada): a referencia emprestada de uma copia ja' liberada (run 20261201-013954 leu uma vtable do D3D12Core no
  lugar da textura de origem). O mesmo emprestimo esta' nos outros 46 pontos de `host_resource()`: relato ao fork, secao L.
- A QUEDA "a host command list did not close (0x80070057)" ESTA' CONSERTADA (01/12 06:40). A CAUSA: no laco das gêmeas
  colocadas de copy_texture_region a camada gravava uma copia textura -> textura para a gemea de OUTRO formato de bloco
  (visao BC7 sobre a memoria duma BC3), que o runtime do PC recusa; so' quando a visao ja' tinha sido feita antes da
  copia (1 em 5 runs), e nunca com o debug layer (gravacao lenta: a visao vem depois). ACHADA pelo rastro dos comandos
  nossos (VICTORY_HOST_TAIL=96, run 20261201-060041) e pela sonda do Close (runs\state\closeprobe: U1 a copia para a
  gemea BC7 <- BC3 = 0x80070057; U3 a lista inteira do rastro = 0x80070057; V1/V2 a passagem por buffer = S_OK com os
  bytes iguais). VALIDADA: H125-H134 (modo 4K, 170 s, sem debug layer) = 10 runs, zero recusas (antes, no mesmo formato:
  2 em 10), a linha "a copy into a placed twin of another format goes through a buffer" em todas; H135 = a run completa
  na configuracao do jogador. No caminho ficaram descartados COM EVIDENCIA: fechamento duplo, reset enquanto grava, reset
  enquanto a GPU executa, recurso destruido antes do Close, corrida de traducao/detach/drop/reset (detector de dono
  calado na queda), indice fora da faixa, envio fora do buffer.
- O QUE FALTA EM ESTABILIDADE: a REMOCAO DE DISPOSITIVO (0x887A0006, "the device was lost before fence value"):
  10 em 24-25/11, 1 em 29/11, 1 em 44 runs de 01/12 (H132: quadro 1949, quatro pipelines ligados ali - runs\suspects.txt;
  os mesmos shaders rodam em toda run). Classe anterior a' C22, sem relacao com a gemea. Para cacar: build de diagnostico
  da C22 (target-nvidia-fork20-diag; recompilar com o conserto) com VICTORY_D3D12_DRED=light no modo 4K.
- Medido com o exe final (17f06a2a1): H125-H134 (modo 4K, 21,5-22,1 nas de 170 s) e H135 (configuracao do jogador).
- Medido com o exe final (9867570ca): H110 (modo 4K) e H114 (configuracao do jogador) - ver HIPOTESES.
- Medido (H100 e H101, zero falhas, 255-259 s de mundo, guarda sem um aviso, fila de PSOs pico 0): 23,5 / 23,4 de mediana;
  por faixa 29,9 / 23,7 / 20,7; preparo 20,9 ms (H92 = C19: 24,3; 29,9 / 24,9 / 21,7; preparo 21,0). Os consertos nao
  custam nada medivel. A C19 fazia 22,3 / 21,8 / 21,5 no modo 4K com o PC quieto (H77-H79).
- Candidatas NAO adotadas em 01/12: C21 (`nvidiafork19` = C19 + PRs do tradutor #4483 #4567 #4647 #4357 #4233 #4496 #4595
  #3524, com os consertos): 24,7 (H94) - neutra no modo DLSS Quality (limite = CPU), sao PRs de correcao de imagem; medir
  no modo 4K antes de promover. H98 (`VICTORY_LAZY_TEXTURES=0`): 7,9, VRAM cheia - fora. H99
  (`VICTORY_CARD_BUFFERS_MIN_KB=1024`): 13,4 - fora (o #4644 vale ~10 fps).
- A SALA DA PLACA e' o limite do rosto borrado e da textura que some e volta (HIPOTESES, H98/H99): 26-29 mil texturas por
  run feitas em niveis baixos por falta de sala e 105-115 mil soltas por ociosidade e refeitas; buffers do titulo 5,6 GB
  (grandes, precisos), alvos 1,9 GB, BLAS 0,9 GB, ~4,2 GB que o driver conta alem do que a camada rastreia.
- Mudanca desta decisao exige novo pedido explicito do jogador.

## Decisao permanente: base de jogo = C19, arvore `nvidiafork17` (30/11/2026 23:00;SUBSTITUIDA PELA C22 EM 01/12 02:40; pedido do jogador: "continue so' pare quando conseguir atingir 60 fps ... tenha controle total")
Substitui a base C18 da decisao abaixo, no mesmo dia e pelo mesmo pedido. As demais regras continuam.
- O JOGADOR ABRE O `JOGAR.bat` -> `tools\jogar-c19.ps1` (ambiente efetivo da run 20261130-224500); `JOGAR-C19.bat`
  e' o mesmo; C11, C12, C13, C14 e C18 sao referencias.
- C19 = C18 + tres commits do PR #4480 do fork (ramo `local/nvidia-rt17`, worktree `wt-nvidia-fork17`, cache
  `D:\victory-data\cache-nvidia-fork17`): o cache em disco das leituras decodificadas do DirectStorage
  (`VICTORY_DSTORAGE_CACHE=all`, LIGADO: primeira sessao decodifica e guarda em `<cache>\dstorage`, teto 150 GB; das
  seguintes as leituras repetidas voltam prontas), `VICTORY_PAGE_SKIP` e `VICTORY_SEND_COPIED_FIND` (no exe,
  desligados, por medir).
- Medido (H77/H78/H79, zero falhas, PC quieto com 16-21% de carga externa): 22,3 / 21,8 / 21,5 de mediana; faixas
  2-4 mil draws 22,4 / 21,6 / 22,4 e 4-6 mil 21,5 / 21,3 / 20,5 (C14: 19,2 / 20,2 com 26%; C11: 17,5). Com o cache
  quente a fila de texturas vem adiantada (aos 30 s: 46,8 mil enviadas e 11,8 mil passadas por pagina nao mapeada
  contra 38,6 mil e 19,9 mil da C14).
- Da C11 para a C19, em um dia: 17,5 -> ~21,9 (+25%), por cherry-picks limpos do proprio fork (regra 22) e pelos
  tres padroes do PR #4138 desligados num CPU de 6 nucleos.
- Continuam valendo: a porta de maquina quieta antes de toda run comparada; uma hipotese por run; o launcher so'
  muda com numero (regra 23).

## Decisao permanente: base de jogo = C18, arvore `nvidiafork16` (30/11/2026 22:25, pedido explicito do jogador de 21:20: "continue a otimizacao") — substituida pela de cima as 23:00
Substitui a base C14 da decisao abaixo, no mesmo dia e pelo mesmo pedido. As demais regras continuam.
- O JOGADOR ABRE O `JOGAR.bat` -> `tools\jogar-c18.ps1` (ambiente efetivo da run 20261130-221409); `JOGAR-C18.bat`
  e' o mesmo; C11, C12, C13 e C14 sao referencias.
- C18 = C14 + seis PRs novos do fork (cherry-picks limpos no ramo `local/nvidia-rt16`, worktree `wt-nvidia-fork16`,
  cache `D:\victory-data\cache-nvidia-fork16`): #4635 ritmo parelho do present, #4639 workers do DirectStorage (3 em
  prioridade normal), #4644 espera de residencia so' para texturas e estoque de buffers de 64 KiB, #4653 write-watch
  por linhas escritas, #4650 copias de 64 MB+ comparadas so' onde houve escrita, #4655 fila de desenho em prioridade alta.
- Medido (H75 e H76, zero falhas, PC com 34-38% de carga externa): contra a C14 na mesma carga, preparo 30,9 -> 24,5
  ms, copia de volta 9,9 -> 8,2, relay 13,4 -> 10,4, amostras abaixo de 15 fps 6 -> 3, piscar 2 em 190; por faixa de
  draws 2-4 mil / 4-6 mil: 19,0-19,6 / 16,8-18,7 (C14: 18,1-19,2 / 15,2-20,2). Mediana 18,7 nas duas (carga externa);
  a C14 fez 20,8 num momento de 26% de carga. As esperas de residencia cairam de 31-34 mil (6,5 s) para 800 (0,14 s).
- NAO adotadas na mesma noite: C17 (`nvidiafork15` = C14 + seis PRs de refresh: neutra), VICTORY_WAIT_SPIN=500 (19,3).
- A analise dos PRs abertos do fork pela API do GitHub (sem `gh` neste shell): `curl .../repos/trustno1-coder/
  VIctory-NVIDIA/pulls?state=open&per_page=100&sort=updated` e `pulls/<n>` para o corpo.

## Decisao permanente: base de jogo = C14, arvore `nvidiafork12` (30/11/2026 21:20, pedido explicito do jogador) — substituida pela de cima as 22:25
Substitui a decisao de 29/11 no que diz respeito a BASE DE JOGO. As demais regras daquele bloco continuam (RT
sempre on; nada capado; tudo em D:; registro e reboot sao decisao do jogador; nao promover sem numero).
- Pedido do jogador (30/11, "1, 2 e 3 pode fazer"): trocar a base oficial da C11 para a C14, fechar a aba pesada
  do Chrome ao jogar e limpar o cache de driver das arvores antigas.
- Onde: worktree `D:\VIctoryWorkspace\wt-nvidia-fork12`, ramo `local/nvidia-rt12` = a C13 (main 84bd61e2c +
  cherry-picks) + PR #4493. Arvore `nvidiafork12` no `pipeline.ps1`; cache `D:\victory-data\cache-nvidia-fork12`
  (livro de pipelines aquecido pelas runs do dia).
- O JOGADOR ABRE O `JOGAR.bat` (entrada estavel da base oficial; hoje chama `tools\jogar-c14.ps1`: ambiente
  efetivo da run 20261130-202907 = o da C12 + `VICTORY_SWEEP_AHEAD=0;VICTORY_REAPER=0;VICTORY_ASYNC_SWEEP=0` +
  menu F1 salvo). `JOGAR-C14.bat` e' o mesmo; `JOGAR-C11.bat`, `-C12` e `-C13` ficam como referencia.
- Medido neste PC com a maquina quieta (22-26% do CPU ocupado fora do jogo): C11 17,5; C12 18,3 (media de 4);
  C13 19,6; C14 20,8 (run 202907; preparo 23,2 ms; refresco de texturas 2,4 ms), 0 falhas em 3 runs da C14 e 0 em
  9 da C13. Com o Chrome do jogador pesado (40-42% do PC fora do jogo) as mesmas arvores fazem 17,7-17,9: a carga
  externa decide mais que a arvore (regra 31) - toda run que vai ser comparada passa pela porta `quietgate.py`.
- Candidatas NAO adotadas em 30/11: C15 (+ commit de streaming 57cde419c do PR #4553: paginas nao mapeadas -33%,
  mas 1 quebra em 3 runs, "a host command list did not close" 0x80070057, run 205653) e C16 (+ PR #4242: neutra).
  As arvores ficam registradas (`nvidiafork13`, `nvidiafork14`) para reproduzir a quebra com `VICTORY_LIST_TAIL=512`.
  C17 (`nvidiafork15` = C14 + seis PRs de refresh do fork: #4123 #4247 #4294 #4027 #4422 #4395): neutra (refreshes
  9,3 -> 9,4 ms na mesma carga; H72), nao adotada.
- Cache de driver limpo em 30/11 (pedido do jogador): 59 pastas de arvores antigas (61 GB) apagadas de
  `D:\Caches\D3DSCache`; ficaram as 6 arvores vivas (C11-C16; 5,8 GB). O cache e' por caminho do exe: arvore nova
  copia os containers da arvore-mae (regra 30) em vez de esquentar do zero.
- 60 FPS NAO FOI ATINGIDO e nao sai de switch: as paredes medidas em 30/11 estao em docs\HIPOTESES.md ("A PAREDE
  HOJE") - o refresco das copias dos buffers no fio que submete (o P0 do fork), a placa (43-95 ms por quadro) e o
  CPU de 6 nucleos. Todo ganho se reporta com numero; nao se promete 60.
- Mudanca desta decisao exige novo pedido explicito do jogador.

## Decisao permanente: base de jogo = fork trustno1-coder/VIctory-NVIDIA (29/11/2026, pedido explicito do jogador)
Substitui a decisao de 26/11 no que diz respeito a BASE DE JOGO (por sua vez substituida em 30/11 pela decisao acima). As demais regras daquele bloco continuam
(nao promover por contagem; preservar controle visual; classificar recusas).
- Pedido do jogador (29/11, 11:10, depois de ver a run 20261129-105823): "foi a MELHOR de todas ate agora" em
  textura e imagem; "importa tudo de melhoria de carregamento de textura pro nosso (...) ou comeca a usar ela
  como base e integrar melhorias nela". Medido nessa run, neste PC (RTX 5070 Ti, Ryzen 5 7600), com o ray
  tracing do titulo LIGADO, na cutscene de abertura: 23-28 fps entre as paradas de carregamento (quadro de
  36-46 ms; preparo 24-35 ms), contra 5,9 fps (170 ms; preparo 91 ms) da CoolFox no mesmo trecho.
- Onde: worktree `D:\VIctoryWorkspace\wt-nvidia-fork`, ramo `local/nvidia-rt`, criado de `829188e969` (main do
  fork em 29/11). Arvore `nvidiafork` no `pipeline.ps1` (ambiente = perfil padrao do `scripts/play-foxhound.ps1`
  do fork, sem DLSS/FG; RT por `-Switches "VICTORY_BVH_BUILDER=1;VICTORY_ACTIVATE_RAYS=1"`).
- ATUALIZACAO 29/11 20:40 (mesma decisao, base promovida dentro do mesmo fork, pelo pedido permanente de integrar as
  melhorias): a arvore que o jogador abre e' a `nvidiafork5` (wt-nvidia-fork5, ramo `local/nvidia-rt5` = hotfix +
  main f72cec771 + PRs #3067 #3063 #3058 #2993 #3070 #3068 #3066 #3064 #3062 #3065 #3069 #3073 #3074 #3061), com
  aliasing e gemeos preguicosos em 0 e `VICTORY_AMBIENT_FLOOR=0.25`. Validado no dia: 16,4 fps de mediana COM RT e
  imagem correta (195604), piscar do escritorio morto pelo piso (200840), imagem lavada e pontos verdes/roxos tirados
  pelo aliasing off (H14b/H14c, issue #1976). A `nvidiafork` fica como referencia. `VICTORY_ROOT_BIND_CACHE` (PR
  #3068) fica DESLIGADO (H14a).
- ATUALIZACAO 30/11 (candidatas ao lado da base oficial; a troca da base do jogador segue esperando pedido
  explicito): C12 = arvore `nvidiafork10` (wt-nvidia-fork10, ramo `local/nvidia-rt10` = main do fork de 30/11
  84bd61e2c + cherry-picks; RT por hardware `VICTORY_HW_RT=1`, copia de volta seletiva `VICTORY_WC_NO_BACK_HW=1`,
  `VICTORY_POOL_SMALL=1`, luz da agua, nada deixado de fora): 18,8/17,9/18,3/18,2 contra 17,5 da C11. C13 =
  arvore `nvidiafork11` (wt-nvidia-fork11, ramo `local/nvidia-rt11`) = C12 + PRs #4148 #4138 #4144 #4161, com os
  tres padroes que o #4138 virou DESLIGADOS (`VICTORY_SWEEP_AHEAD=0;VICTORY_REAPER=0;VICTORY_ASYNC_SWEEP=0` - com
  eles ligados, como o fork entrega, a mesma arvore faz 17,6: fios de fundo num CPU de 6 nucleos): 19,1/19,6
  (H56/H57). `JOGAR-C12.bat` e `JOGAR-C13.bat` abrem cada uma (`tools\jogar-c12.ps1`, `tools\jogar-c13.ps1`).
- ATUALIZACAO 30/11 a noite: C14 = arvore `nvidiafork12` (wt-nvidia-fork12, ramo `local/nvidia-rt12`) = C13 + PR #4493
  (textura vigiada sem escrita conferida a cada 64 quadros em vez de 8): 20,8 com o PC quieto (run 202907), preparo
  23,2 ms, 0 falhas em 3 runs - `JOGAR-C14.bat`. C15 = `nvidiafork13` (`local/nvidia-rt13`) = C14 + commit 57cde419c
  do PR #4553 (streaming do DirectStorage sem esperar mapeamento): paginas nao mapeadas -33%, 20,5 sob carga pesada,
  MAS 1 quebra em 3 runs ("a host command list did not close", 0x80070057, run 205653) - EM OBSERVACAO, fora do
  launcher. C16 = `nvidiafork14` (`local/nvidia-rt14`) = C15 + PR #4242 + #4454: neutra (so' recusa 512 buffers
  pequenos), nao adotada.
- O que o fork tem e a CoolFox nao tem: maquinaria de submissao ~4x mais barata, texturas virtuais do titulo
  carregando por inteiro, teto de 30 fps do titulo tiravel (`VICTORY_TITLE_FPS`), menu F1, DLSS/FG (opt-in).
- O que a CoolFox tem e o fork precisa receber (porta a mao, uma por run): sala na placa para arenas do RT com
  margem de 256 MB (cc169377b, 424bae66d); `VICTORY_MEMORY_SYNC_SELECTIVE`; as formas wave64 proprias do
  builder; o que mais o tradutor da CoolFox faz pelos 196 shaders que o do fork recusa.
- A CoolFox fica intacta em `wt-coolfox-rtx` (d49968289) como FONTE dessas correcoes e como referencia de
  imagem de RT; nao e' mais a arvore que o jogador abre.
- Regras que passam a valer para a base nova: (a) o exe de jogo do fork e' o RELEASE (o perfil diag do fork
  nao compilava; consertado em local/nvidia-rt) - FPS compara-se com release; capturas e contadores pedem o
  diag; (b) PSOs sao pre-aquecidos OFFLINE antes de qualquer run de jogo, SO' A LISTA DA ABERTURA E PARA A
  BIBLIOTECA, com o exe que o pipeline abre: `tools\warm_fork.ps1 -Run <run da arvore> -Again -Exe
  <target>\diag\victory.exe -Cache <cache da arvore> -More 'VICTORY_WARM_SHARED=1'` (3.066 pipelines em 340 s;
  o jogo abre com "host pipeline library loaded ... made=0 loaded=3086"). Medido em 29/11 (run 181145): o
  AQUECIMENTO TOTAL (88.573 pipelines, 43 min) NAO serve a run - ela so' carrega rapido o que esta' em
  `host-pipelines.bin`, e o cache do Direct3D e' por caminho do exe (a copia release escreve numa pasta, o jogo
  le de outra) - e enche C: com dezenas de GB de cache de shader. Arvore nova com a mesma traducao: copiar livro,
  biblioteca e shaders da arvore mae (`pipelines\{known-*,early-pipelines,host-pipelines,slow-pipelines,
  static-samplers}.bin/.txt` + `shaders\`); com traducao nova, pre-compilar (`-WarmOnly`) e aquecer de novo;
  (c) a referencia salva da melhor run esta' em `D:\VIctoryWorkspace\best\`.
- TUDO EM D: (pedido explicito do jogador, 29/11). Nada nosso cresce em C:. `%LOCALAPPDATA%\D3DSCache` ja e'
  juncao de `D:\Caches\D3DSCache`; pasta que precise sair de C: vai por `tools\move_to_d.ps1` (copia, confere,
  juncao, so' entao apaga). Levantamento: `tools\survey_c.ps1` e `tools\drives.ps1`. Registro, reinicio e o que
  pede administrador continuam sendo decisao do jogador (regra 9).
- IMAGEM DO FORK (medido em 29/11, issues #1976 e H14b): `VICTORY_ALIAS_TARGETS=0` e `VICTORY_LAZY_TWINS=0` (os
  padraes do hotfix). Aliasing ligado deixa a imagem lavada, poe pontos verdes e roxos em reflexos e faz o fundo
  atras dos personagens piscar para preto; aliasing desligado com LAZY_TWINS ligado faz a GPU esperar e da 5,9 fps.
  Nao religar aliasing para ganhar fps.
- Perfil do launcher do fork (`scripts\play-foxhound.ps1`) pula dois passos do jogo (`VICTORY_LEAVE_OUT`: nevoa
  de calor e defrag do heap de decalques). O jogador nao quer nada capado: teste com `VICTORY_LEAVE_OUT=` por
  captura e numero antes de deixar ligado ou desligado.
- Mudanca desta decisao exige novo pedido explicito do jogador.

## Decisao permanente: coolfox (26/11/2026, pedido explicito) — base de jogo substituida em 29/11; o resto vale
- Trabalhar SEMPRE sobre nossa coolfox, wt-coolfox-rtx / local/coolfox-water-transmission. Meta: eliminar recusas de shaders preservando imagem, Series X e estabilidade.
- Outros forks e heapshadow sao referencias de codigo e validacao offline; nao substituir a base de jogo por essas arvores. Trazer correcoes pontuais em descendentes da coolfox, com cache isolado quando necessario.
- Pipeline abre somente coolfox e usa coolfox por padrao. Mudanca desta decisao exige novo pedido explicito do jogador.
- Nunca promover apenas pela contagem de traducoes: heapshadow validou mais shaders mas apresentou tela preta, mediana1FPS, fila final1216PSOs (184652). Coolfox recuperou imagem (185221,confirmacao do jogador).
- Controle c90fd0e5:25759entradas aquecidas/226recusas. Classificar e corrigir essas recusas; nao chamar isso de100%. Preservar controle visual antes de cada lote de correcoes.
`nRegra de switches: -Switches recebe variaveis separadas por ponto e virgula; nunca espacos entre atribuicoes. Conferir effective_environment da run antes de atribuir resultado a uma opcao. H12eu194551 invalidada por esse erro; pipeline agora recusa esse formato.
