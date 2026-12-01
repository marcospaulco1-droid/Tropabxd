# pipeline.ps1 - ciclo unico de teste do VIctory/GTA VI. Uma mudanca por run.
#
#   .\pipeline.ps1 -Mode play          # run rapida (sem diagnosticos pesados)
#   .\pipeline.ps1 -Mode diag          # GPU_TIMING + DRED: cada lista isolada, acha o pipeline que trava
#   .\pipeline.ps1 -Mode play -NoBuild # reusa o exe atual
#
# Etapas: BUILD -> VERIFY -> WARM (por chave de traducao) -> RUN -> SUPERVISE -> REPORT
# Saida: runs\<data-hora>\{launch.json,run.err,run.log,summary.txt,analysis.txt} e runs\history.csv
param(
  [ValidateSet('play','diag')][string]$Mode = 'play',
  # (nomes internos diferentes de $tree/$env: variaveis do PowerShell nao diferenciam maiusculas)
  [Alias('Tree')][ValidateSet('play','testers','cand','fx','fxnew','fxnext','r4play','perf','perfquad','perfwave','perfwater','perfdiag','perfsampler','perfmaterials','perfface','perfbuoy','perftext','fx854','coolfox','coolfoxuploadpool','coolfoxviewturn','coolfoxminlod','coolfoxconstants','coolfoxpages','coolfoxpageswater','coolfoxpageretry','coolfoxqueue','coolfoxaliaspin','coolfoxfences','coolfoxpageruns','coolfoxquad','coolfoxxor','coolfoxwaterlight','coolfoxresidency','coolfoxarenaroom','coolfoxrtimage','coolfoxrtfaults','coolfoxtexroom','coolfoxpackedpages','coolfoxclassblocks','coolfoxremapjournal','nvidiafork','nvidiaforkdiag','nvidiafork2','nvidiafork3','nvidiafork4','nvidiafork5','nvidiafork7','nvidiafork6','nvidiafork8','nvidiafork9','nvidiafork10','nvidiafork11','nvidiafork12','nvidiafork13','nvidiafork14','nvidiafork15','nvidiafork16','nvidiafork17','nvidiafork18','nvidiafork19','nvidiafork20','nvidiafork21','nvidiafork22','coolfoxrtports','coolfoxrel','r4cool','heapshadow','rtxworker')][string]$TreeName = 'coolfox',   # base permanente escolhida pelo jogador
  [ValidateSet('series-x','series-s')][string]$ConsoleProfile,
  # Modo que o console informa ao titulo e limite da janela hospedeira. O perfil
  # padrao e o painel fisico desta maquina; nao confundir com escala de textura.
  [ValidatePattern('^\d{3,5}x\d{3,5}$')][string]$DisplayMode = '1920x1080',
  [ValidatePattern('^\d{8}-\d{6}$')][string]$ControlRun, # conferir parametros de medicao com o launch.json da run de controle
  [Alias('Env')][string]$Switches = '',   # switches extras da hipotese: 'VICTORY_X=1;VICTORY_Y=a,b' (conferidos no exe)
  [switch]$NoNotice,               # nao mostrar a faixa "nao feche a janela"
  [switch]$ShowNotice,             # mostra a faixa apenas quando solicitado
  [int]$ReserveThreads = 2,        # threads logicos que o jogo NAO usa (0 = usa todos)
  [switch]$WarmOnly,               # so build + cobertura + pre-compilacao dos shaders; nao roda o jogo
  [switch]$ForceWarm,              # revisita todas as entradas mesmo com memo; preserva o cache
  [string]$ShaderProbeOnly,        # pasta DXBC: valida DXIL e cria PSOs, sem jogo nem marca de cache quente
  [switch]$ShaderAuditAll,         # inventario completo do jogo: validar e criar PSOs, nunca executar o titulo
  [switch]$ShaderAuditNoPipelines, # inventario completo de traducao/DXIL sem inicializar o dispositivo de teste
  [ValidateRange(1,8)][int]$ShaderProbeJobs = 2,
  [ValidatePattern('^\d{8}-\d{6}$')][string]$ShaderAuditRun, # reutiliza cobertura global aprovada do mesmo exe e switches
  [switch]$WarmPipelines,          # inclui o prebuild de PSOs que o exe oferece
  [switch]$CandidateVisual,        # uma candidata isolada, explicitamente comparada contra controle
  [string[]]$ComputePsoInputs = @(), # conteineres .dxbc individuais para prebuild no cache da run
  [switch]$NoBuild,
  [switch]$UseLinkedExe,          # -NoBuild: valida o exe em diag\deps quando a janela trava o exe principal
  [switch]$DumpTargets,
  [switch]$CaptureAudio,           # grava somente o audio do jogo em runs/<run>/game-audio.wav
  [switch]$DeepDiagnostics,       # em diag: validacao D3D12 e trace de readbacks/culling
  [int]$MaxSeconds = 420,          # ativa o cronometro apenas quando informado
  [switch]$ManualClose,           # sem cronometro nem faixa, mesmo com -MaxSeconds informado
  [int]$StallSeconds = 30,         # sem linha de fps por este tempo, depois do mundo = travou
  [string]$ExtraSkip = '',         # hashes extras (teste de bisseccao), separados por virgula
  [string]$CaptureFrames = '',     # substitui a lista de frames capturados
  [switch]$AllowDirty,             # permite arvore com mudancas nao commitadas (explicar na -Note)
  [switch]$AcceptFreeze,           # permite rodar com TdrDelay longo (trava = PC congelado por minutos)
  [string]$Note = ''
)
$ErrorActionPreference = 'Continue'
# PowerShell 7 can turn a native program's normal stderr progress (the translator
# reports each thousand containers there) into a NativeCommandError.  That used to
# abort a warm after the coverage pass even though `victory translate` was healthy,
# leaving an empty precompile log and no warm-only record.  The pipeline evaluates
# the native exit code explicitly below, so stderr must remain data for Out-File.
if (Get-Variable -Name PSNativeCommandUseErrorActionPreference -ErrorAction SilentlyContinue) {
  $PSNativeCommandUseErrorActionPreference = $false
}
if ($ShaderAuditAll) {
  if ($ShaderProbeOnly) { throw 'Escolha ShaderAuditAll ou ShaderProbeOnly.' }
  $ShaderProbeOnly = Join-Path $PSScriptRoot 'game\GTA6.Xbox.v1.0.2.1-<jogo>'
}
if ($ShaderAuditNoPipelines -and -not $ShaderAuditAll) {
  throw 'ShaderAuditNoPipelines requer ShaderAuditAll.'
}
if ($CandidateVisual -and ($TreeName -notin @('coolfoxuploadpool', 'coolfoxviewturn', 'coolfoxminlod', 'coolfoxpageswater', 'coolfoxconstants', 'coolfoxwaterlight', 'coolfoxpageretry', 'coolfoxqueue', 'coolfoxaliaspin', 'coolfoxfences', 'coolfoxpageruns', 'coolfoxresidency', 'coolfoxarenaroom', 'coolfoxrtimage', 'coolfoxrtfaults', 'coolfoxtexroom', 'coolfoxpackedpages', 'coolfoxclassblocks', 'coolfoxremapjournal', 'coolfoxrtports', 'coolfoxrel', 'nvidiafork', 'nvidiaforkdiag', 'nvidiafork2', 'nvidiafork3', 'nvidiafork4', 'nvidiafork5', 'nvidiafork7', 'nvidiafork6', 'nvidiafork8', 'nvidiafork9') -or -not $ControlRun)) {
  throw '-CandidateVisual requer uma candidata permitida e -ControlRun; nao promove a arvore.'
}
if (-not $WarmOnly -and -not $ShaderProbeOnly -and $TreeName -ne 'coolfox' -and $TreeName -notin @('nvidiafork', 'nvidiafork2', 'nvidiafork3', 'nvidiafork4', 'nvidiafork5', 'nvidiafork7', 'nvidiafork6', 'nvidiafork8', 'nvidiafork9', 'nvidiafork10', 'nvidiafork11', 'nvidiafork12', 'nvidiafork13', 'nvidiafork14', 'nvidiafork15', 'nvidiafork16', 'nvidiafork17', 'nvidiafork18', 'nvidiafork19', 'nvidiafork20', 'nvidiafork21', 'nvidiafork22', 'nvidiaforkdiag') -and -not $CandidateVisual) {
  throw 'Base de jogo: coolfox (ate 29/11) ou nvidiafork (desde 29/11). Outras arvores sao referencias; usar -CandidateVisual.'
}
if (-not $WarmOnly -and -not $ShaderProbeOnly -and (Test-Path "$PSScriptRoot\runs\state\translation-only.lock")) {
  throw 'Execucao em jogo bloqueada: concluir auditoria das traducoes primeiro. Use -WarmOnly ou -ShaderProbeOnly.'
}
if ($ShaderProbeOnly) {
  if ($WarmOnly -or $WarmPipelines -or $ComputePsoInputs.Count -or $ControlRun) { throw 'ShaderProbeOnly deve ser uma etapa isolada.' }
  $ShaderProbeOnly = (Resolve-Path -LiteralPath $ShaderProbeOnly -ErrorAction Stop).Path
  if (-not $ShaderAuditAll -and -not (Get-ChildItem -LiteralPath $ShaderProbeOnly -Filter '*.dxbc' -File -ErrorAction Stop)) { throw 'ShaderProbeOnly requer pasta com DXBCs.' }
}
if ($DeepDiagnostics -and ($Mode -ne 'diag' -or $WarmOnly)) { throw '-DeepDiagnostics requer -Mode diag com execucao do jogo.' }
if (($TreeName -in @('nvidiafork', 'nvidiafork2', 'nvidiafork3', 'nvidiafork4', 'nvidiafork5', 'nvidiafork7', 'nvidiafork6', 'nvidiafork8', 'nvidiafork9', 'nvidiafork10', 'nvidiafork11', 'nvidiafork12', 'nvidiafork13', 'nvidiafork14', 'nvidiafork15', 'nvidiafork16', 'nvidiafork17', 'nvidiafork18', 'nvidiafork19', 'nvidiafork20', 'nvidiafork21', 'nvidiafork22')) -and -not $NoBuild) { throw 'nvidiafork e o exe de RELEASE do fork, feito a mao (cargo build --release --locked -p victory e copia para diag\): use -NoBuild; para o build de diagnostico use a arvore nvidiaforkdiag.' }
if ($Mode -ne 'diag' -and $Switches -match '(?i)(?:^|;)\s*VICTORY_FACE_READBACK\s*=\s*1\s*(?:;|$)') { throw 'VICTORY_FACE_READBACK requer -Mode diag.' }
if ($WarmPipelines -and $ComputePsoInputs.Count) { throw 'Escolha -WarmPipelines ou -ComputePsoInputs.' }
$selectedPsoPaths = @($ComputePsoInputs | ForEach-Object {
  $file = Get-Item -LiteralPath $_ -ErrorAction Stop
  if ($file.PSIsContainer -or $file.Extension -ne '.dxbc') { throw "Entrada de PSO deve ser um arquivo .dxbc: $_" }
  $file.FullName
} | Sort-Object -Unique)
$manualWindow = $ManualClose -or -not $PSBoundParameters.ContainsKey('MaxSeconds')
$ws    = 'D:\VIctoryWorkspace'
if ($ControlRun) {
  $control = Get-Content -Raw -LiteralPath "$ws\runs\$ControlRun\launch.json" -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
  if ($WarmOnly -or $control.mode -ne $Mode -or [string]$control.console -ne [string]$ConsoleProfile -or
      $control.manual_close -ne [bool]$manualWindow -or $control.max_seconds -ne $MaxSeconds -or
      $control.stall_seconds -ne $StallSeconds) {
    throw "Controle $ControlRun diverge em modo, perfil do console ou temporizador. Confira launch.json."
  }
  if ([string]$control.environment.VICTORY_DISPLAY_MODE -ne $DisplayMode -or
      [string]$control.environment.VICTORY_WINDOW_MAX -ne $DisplayMode) {
    throw "Controle $ControlRun diverge no modo de exibicao. Nao compare 1080p com outra resolucao."
  }
  if (!$CaptureFrames) { $CaptureFrames = $control.environment.VICTORY_CAPTURE_FRAMES }
  if ($CaptureFrames -ne $control.environment.VICTORY_CAPTURE_FRAMES) { throw "Quadros de captura diferentes do controle $ControlRun." }
  $controlInputs = @($control.selected_compute_pso_inputs | Where-Object { $_ } | ForEach-Object path | Sort-Object -Unique)
  if (($controlInputs -join '|') -ne ($selectedPsoPaths -join '|')) { throw "Entradas de PSO diferentes do controle $ControlRun." }
}
# Arvores que o pipeline sabe compilar e rodar. Candidato novo = uma linha aqui + worktree propria.
#   need  = strings que TEM de estar no exe (regra: um switch so existe se estiver no exe)
#   env   = ambiente proprio da arvore
#   cache = VICTORY_CACHE_DIR proprio, para caches de arvores diferentes nao se misturarem
$trees = @{
  play    = @{ dir = "$ws\wt-wave64";  target = "$ws\target-play";    cache = "$ws\cache"
               need = 'VICTORY_PRESENT_1440P','VICTORY_WAVE64_EMULATE','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','host submission still running'
               env  = @{ VICTORY_WAVE64_EMULATE = 'emulate' } }
  testers = @{ dir = "$ws\wt-testers"; target = "$ws\target-testers"; cache = "$ws\cache-testers"
               need = 'VICTORY_PRESENT_1440P','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_SKIP_WAVE64'
               env  = @{} }
  # candidata da vez (H11): wt-cand, branch local sobre a arvore de fork a medir + nossos commits de harness
  cand    = @{ dir = "$ws\wt-cand";    target = "$ws\target-cand";    cache = "$ws\cache-cand"
               need = 'VICTORY_PRESENT_1440P','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_SKIP_WAVE64'
               env  = @{} }
  # fork fxceless/victory-fork (main do upstream + ~37 mil linhas): apresenta o plano do proprio jogo,
  # entao nao tem nem precisa do VICTORY_PRESENT_1440P. Branch local fx-main em wt-fx.
  fx      = @{ dir = "$ws\wt-fx";      target = "$ws\target-fx";      cache = "$ws\cache-fx"
               need = 'VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_PIPELINE_WAIT_MS'
               env  = @{}; noInherit = $true; noSkipFile = $true }
  fxnew   = @{ dir = "$ws\wt-fxnew";   target = "$ws\target-fxnew";   cache = "$ws\cache-fxnew"
               need = 'VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_PIPELINE_WAIT_MS'
               env  = @{}; noInherit = $true; noSkipFile = $true }
  fxnext  = @{ dir = "$ws\wt-fxnext";  target = "$ws\target-fxnext";  cache = "$ws\cache-fxnext"
               need = 'VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_QUEUE2'
               env  = @{}; noInherit = $true; noSkipFile = $true }
  r4play  = @{ dir = "$ws\wt-r4play";  target = "$ws\target-r4play";  cache = "$ws\cache-r4play"
               need = 'VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_PREBUILD_KEYS'
               env  = @{}; noInherit = $true; noSkipFile = $true }
  perf    = @{ dir = "$ws\wt-perf";    target = "$ws\target-perf";    cache = "$ws\cache-perf"
               need = 'VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_RENDER_SCALE'
               env  = @{}; noInherit = $true; noSkipFile = $true }
  perfquad = @{ dir = "$ws\wt-perf-quad"; target = "$ws\target-perf-quad"; cache = "$ws\cache-perf-quad"
                need = 'VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_RENDER_SCALE'
                env  = @{}; noInherit = $true; noSkipFile = $true; seedPipelines = "$ws\cache-perf\pipelines" }
  perfwave = @{ dir = "$ws\wt-perf-wave"; target = "$ws\target-perf-wave"; cache = "$ws\cache-perf-wave"
                need = 'VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_RENDER_SCALE'
                env  = @{}; noInherit = $true; noSkipFile = $true; seedPipelines = "$ws\cache-perf\pipelines" }
  perfwater = @{ dir = "$ws\wt-perf-firstlane"; target = "$ws\target-perf-firstlane"; cache = "$ws\cache-perf-water"
                 need = 'VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_RENDER_SCALE','VICTORY_WAVE_WIDE_HASHES'
                 env  = @{}; noInherit = $true; noSkipFile = $true; seedPipelines = "$ws\cache-perf-wave\pipelines" }
  perfdiag = @{ dir = "$ws\wt-perf-shader-report"; target = "$ws\target-perf-shader-report"; cache = "$ws\cache-perf-shader-report"
                need = 'VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_RENDER_SCALE','VICTORY_WAVE_WIDE_HASHES','list-failures','peak texture upload on the card'
                env  = @{}; noInherit = $true; noSkipFile = $true; seedPipelines = "$ws\cache-perf-water\pipelines" }
  perfsampler = @{ dir = "$ws\wt-perf-sampler-choice"; target = "$ws\target-perf-sampler-choice"; cache = "$ws\cache-perf-sampler-choice"
                   need = 'VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_RENDER_SCALE','VICTORY_WAVE_WIDE_HASHES','list-failures'
                   env = @{}; noInherit = $true; noSkipFile = $true; seedPipelines = "$ws\cache-perf-water\pipelines" }
  perfmaterials = @{ dir = "$ws\wt-perf-sampler-pops"; target = "$ws\target-perf-sampler-pops"; cache = "$ws\cache-perf-sampler-pops"
                     need = 'VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_RENDER_SCALE','VICTORY_WAVE_WIDE_HASHES','list-failures'
                     env = @{}; noInherit = $true; noSkipFile = $true; seedPipelines = "$ws\cache-perf-sampler-choice\pipelines" }
  rtxworker = @{ dir = "$ws\wt-rtx-worker"; target = "$ws\target-rtx-worker"; cache = "$ws\cache-rtx-worker"
            need = 'VICTORY_HEAP_WORKER','VICTORY_BAKE_SOURCES','VICTORY_SKIP_PIPELINES','VICTORY_KEYS'
            env = @{}; noInherit = $true; noSkipFile = $true }
  # Cache de shaders fora do checkout: o runtime recusa dados derivados dentro
  # de uma arvore VIctory e esta localizacao mantem C: livre.
  coolfox = @{ dir = "$ws\wt-coolfox-rtx"; target = "$ws\target-coolfox-rtx"; cache = 'D:\victory-data\cache-coolfox-rtx'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS'
            # Estes dois switches eram herdados por acaso do shell anterior.
            # Sem eles seis compute wave64 de VFX ficam fora da traducao na RTX de 32 lanes.
            # Registra combinacoes reais para que `victory warm` consiga
            # construir PSOs antes da proxima cutscene; nao muda o renderer.
            # H12he/H12hi: nao esperar a pagina ausente durante o refresh. O fallback
            # preserva o ultimo conteudo enquanto a fila a repoe; FILL pede o recheck.
            # A repeticao quente eliminou a espera de remapeamento (26,7 -> 0,0 ms)
            # sem miss de shader, PSO recusado, TDR ou tela preta persistente.
            # Perfil do launcher oficial da CoolFox (Play-VIctory.cmd do commit-base f4b48ad7),
            # padrao desde 28/11: as runs de 26-27/11 com ele faziam 10,6-21,7 FPS e copia-de-volta
            # de 12-22 ms; a H12gj o derrubou por engano e a volta foi a 33-106 ms (HIPOTESES.md,
            # H12is/H12it/H12iw). Fora de proposito: THIN=1 e JOIN_PARTS=8 (omitiam pele e repetiam
            # quadros), INDIRECT_BATCH=2 (refutado em H12ip) e CARD_REHASH_RUNS (neutro em H12ir).
            # O ray tracing NAO entra aqui: e opt-in por -Switches (VICTORY_BVH_BUILDER=1;
            # VICTORY_ACTIVATE_RAYS=1;VICTORY_FILL_TITLE=1) porque ainda tem imagem a corrigir.
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1'; VICTORY_RELAY = '2'; VICTORY_WIDE_BACK = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_RELAY_COPY = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_MAP_THREADS = '1'; VICTORY_CARD_AWAKE = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1.5'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_LEVELS_ON_DEMAND = '1'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_CARD_BUFFERS_MB = '1024' }; noInherit = $true; noSkipFile = $true }
  # H12ix: o tamanho compactado que o titulo pede ao builder esta no slot quando ele le
  # (VICTORY_BVH_SIZE_ANSWER, porta do fork NVIDIA; dxr.rs). Unico commit 308dcd7c6 sobre a base
  # 424bae66d; mesmo tradutor, mesmas entradas: semeia PSOs da base e nao esfria o cache.
  coolfoxrtimage = @{ dir = "$ws\wt-coolfox-rt-image"; target = "$ws\target-coolfox-rt-image"; cache = 'D:\victory-data\cache-coolfox-rt-image'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_BVH_SIZE_ANSWER','XboxBvhBuilder.dll'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1'; VICTORY_RELAY = '2'; VICTORY_WIDE_BACK = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_RELAY_COPY = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_MAP_THREADS = '1'; VICTORY_CARD_AWAKE = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1.5'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_LEVELS_ON_DEMAND = '1'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_CARD_BUFFERS_MB = '1024' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12jb: paginas que um raio achou vazias sao recicladas sob um orcamento (VICTORY_RT_FAULT_MB),
  # em vez de tomadas so ate 2.048 por sessao (o contador so crescia). Unico commit 5227dd252 sobre
  # a base 7b79b5c21; mesmo tradutor: semeia PSOs da base e nao esfria o cache. Alvo: silhuetas sem luz
  # e o custo dos cortes de cena (H12ja 232256: 8,1 FPS em regime, 3,2 nos cortes).
  coolfoxrtfaults = @{ dir = "$ws\wt-coolfox-rt-faults"; target = "$ws\target-coolfox-rt-faults"; cache = 'D:\victory-data\cache-coolfox-rt-faults'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_RT_FAULT_MB','pages held from faults'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1'; VICTORY_RELAY = '2'; VICTORY_WIDE_BACK = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_RELAY_COPY = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_MAP_THREADS = '1'; VICTORY_CARD_AWAKE = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1.5'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_LEVELS_ON_DEMAND = '1'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_CARD_BUFFERS_MB = '1024' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12je: com a placa sem sala para um bloco novo, uma textura escolhida por i'ndice e' cortada de um intervalo
  # livre de um bloco que o pool ja' tem (na'o gasta VRAM nova); so' bloco novo pede sala. Unico commit c19b2232d
  # sobre a base d49968289; mesmo tradutor: semeia PSOs da base e na'o esfria o cache. Alvo: as ~10 mil
  # texturas retidas por falta de sala com o pool parte vazio (run 235259).
  coolfoxtexroom = @{ dir = "$ws\wt-coolfox-texture-room"; target = "$ws\target-coolfox-texture-room"; cache = 'D:\victory-data\cache-coolfox-texture-room'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','free range of a block the pool holds'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1'; VICTORY_RELAY = '2'; VICTORY_WIDE_BACK = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_RELAY_COPY = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_MAP_THREADS = '1'; VICTORY_CARD_AWAKE = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1.5'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_LEVELS_ON_DEMAND = '1'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_CARD_BUFFERS_MB = '1024' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12jf: estrutura compactada (BVH) trocada no mesmo endereco guarda as paginas (port manual do 49269a799
  # do fork NVIDIA); raio que andava bytes compactados como no' ate' o limite = quadros de segundos ao
  # transmitir. Dois commits (0f339c98d, 58714a970) sobre a base d49968289; mesmo tradutor: cache quente.
  coolfoxpackedpages = @{ dir = "$ws\wt-coolfox-packed-pages"; target = "$ws\target-coolfox-packed-pages"; cache = 'D:\victory-data\cache-coolfox-packed-pages'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','gave way to another one at the same address'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1'; VICTORY_RELAY = '2'; VICTORY_WIDE_BACK = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_RELAY_COPY = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_MAP_THREADS = '1'; VICTORY_CARD_AWAKE = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1.5'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_LEVELS_ON_DEMAND = '1'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_CARD_BUFFERS_MB = '1024' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12jg/jh: linha 'memory of the card by use' + teto adaptativo das listas ociosas (63a2864b4) e blocos de
  # textura por classe de tamanho (ac9a31910), sobre a base d49968289. Mesmo tradutor: cache quente.
  coolfoxclassblocks = @{ dir = "$ws\wt-coolfox-class-blocks"; target = "$ws\target-coolfox-class-blocks"; cache = 'D:\victory-data\cache-coolfox-class-blocks'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','memory of the card by use'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1'; VICTORY_RELAY = '2'; VICTORY_WIDE_BACK = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_RELAY_COPY = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_MAP_THREADS = '1'; VICTORY_CARD_AWAKE = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1.5'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_LEVELS_ON_DEMAND = '1'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_CARD_BUFFERS_MB = '1024' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12jk: paginas que o runtime mapeia na memoria do titulo contam como escritas no diario (texturas lidas por
  # tabela voltam a ser lidas apos o mapeamento: aa7e23008); sobre a base d49968289. Mesmo tradutor: cache quente.
  coolfoxremapjournal = @{ dir = "$ws\wt-coolfox-remap-journal"; target = "$ws\target-coolfox-remap-journal"; cache = 'D:\victory-data\cache-coolfox-remapjournal'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','pages held from faults'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1'; VICTORY_RELAY = '2'; VICTORY_WIDE_BACK = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_RELAY_COPY = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_MAP_THREADS = '1'; VICTORY_CARD_AWAKE = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1.5'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_LEVELS_ON_DEMAND = '1'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_CARD_BUFFERS_MB = '1024' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12jn: tre^s portes de RT do fork trustno1 por cherry-pick limpo sobre a base d49968289 - arenas possui'das (kernel nao
  # perguntado: 59e7a0133), fim da tempestade de arenas (30b979ee4), tamanho compactado por switch (655611b6c).
  coolfoxrtports = @{ dir = "$ws\wt-coolfox-rt-ports"; target = "$ws\target-coolfox-rt-ports"; cache = 'D:\victory-data\cache-coolfox-rtports'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_LOW_EARLY_MB'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1'; VICTORY_RELAY = '2'; VICTORY_WIDE_BACK = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_RELAY_COPY = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_MAP_THREADS = '1'; VICTORY_CARD_AWAKE = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1.5'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_LEVELS_ON_DEMAND = '1'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_CARD_BUFFERS_MB = '1024' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12jo: a BASE d49968289 em RELEASE (o que o fork publica), para medir quanto o build de diagnostico custa;
  # mesmo tradutor e mesmo cache da coolfox; exe de release copiado para target-coolfox-rel por mim (cargo build --release).
  coolfoxrel = @{ dir = "$ws\wt-coolfox-rtx"; target = "$ws\target-coolfox-rel"; cache = 'D:\victory-data\cache-coolfox-rtx'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','pages held from faults'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1'; VICTORY_RELAY = '2'; VICTORY_WIDE_BACK = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_RELAY_COPY = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_MAP_THREADS = '1'; VICTORY_CARD_AWAKE = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1.5'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_LEVELS_ON_DEMAND = '1'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_CARD_BUFFERS_MB = '1024' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # REFERENCIA, na'o base de jogo (decisao permanente: coolfox): trustno1-coder/VIctory-NVIDIA em 829188e969, com o perfil
  # padrao do scripts/play-foxhound.ps1 (Series X; sem DLSS/FG para ficar na mesma faixa das nossas runs de 1080p).
  # RT LIGADO por padra~o desde 29/11 16:45 (pedido do jogador: sempre on; a run 152622 sem -Switches rodou sem RT e os seus nu'meros foram lidos como com RT); para rodar sem: -Switches 'VICTORY_BVH_BUILDER=0;VICTORY_ACTIVATE_RAYS=0'. Cache proprio; na'o herda o ambiente da coolfox.
  nvidiafork = @{ dir = "$ws\wt-nvidia-fork"; target = "$ws\target-nvidia-fork"; cache = 'D:\victory-data\cache-nvidia-fork'
            need = 'VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_TABLED_REREAD','VICTORY_POOL_SMALL','VICTORY_TITLE_FPS'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '0'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = 'auto'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.0,2.0'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = '02384a60fda6f2d0,731a39171b568298'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1' }; noInherit = $true; noSkipFile = $true }
  # CANDIDATA (29/11 15:58): o fork trustno1 no HOTFIX v2026.11.29.02 (f889bb076: aliasing de alvos desligado por
  # padrao; memoria de GPU com corte de listas ociosas; 393.216 slots de descritor; wave64 folding desligado) + os
  # nossos 4 commits por cherry-pick limpo (ramo local/nvidia-rt2). Cache proprio: a traducao mudou. A base de jogo
  # segue nvidiafork ate' esta validar em jogo (regra 7). Exe de RELEASE feito a mao: so' com -NoBuild.
  nvidiafork2 = @{ dir = "$ws\wt-nvidia-fork2"; target = "$ws\target-nvidia-fork2"; cache = 'D:\victory-data\cache-nvidia-fork2'
            need = 'VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_TABLED_REREAD','VICTORY_POOL_SMALL','VICTORY_TITLE_FPS','VICTORY_LAZY_TWINS','VICTORY_WAVE_FOLDED'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '0'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = 'auto'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.0,2.0'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = '02384a60fda6f2d0,731a39171b568298'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1' }; noInherit = $true; noSkipFile = $true }
  # CANDIDATA C3 (29/11 17:10): a nvidiafork2 (hotfix v2026.11.29.02 + nossos commits) + os PRs de RT do fork: #3067 caixas invertidas falham
  # no teste de raio (+57 por cento com RT no PC do autor), #3063 reidratacao do BVH com 32 voltas e coerencia so onde pede (+15), #3058 ceu nos reflexos com o builder ligado, #2993 o programa de sombra traduz.
  nvidiafork3 = @{ dir = "$ws\wt-nvidia-fork3"; target = "$ws\target-nvidia-fork3"; cache = 'D:\victory-data\cache-nvidia-fork3'
            need = 'VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_TABLED_REREAD','VICTORY_POOL_SMALL','VICTORY_TITLE_FPS','VICTORY_LAZY_TWINS','VICTORY_WAVE_FOLDED','VICTORY_TEXTURES_IN_PC'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '0'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = 'auto'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_WAVE_FOLDED = '1'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.0,2.0'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = '02384a60fda6f2d0,731a39171b568298'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1' }; noInherit = $true; noSkipFile = $true }
  # CANDIDATA C5 (29/11 17:52): a nvidiafork3 + os PRs de CPU #3068 (VICTORY_ROOT_BIND_CACHE: a lista nao repete um root binding que ja tem) e #3066 (UAV de tabela que o store do shader nao nomeia nao e marcado para copia de volta). Mesma chave de shaders da C3: usa o aquecimento dela. Ramo local/nvidia-rt4. Exe de RELEASE feito a mao: so com -NoBuild.
  # C5 = C3 + PRs de CPU #3068 e #3066; o frame e limitado pela thread que submete (preparo 23-43 ms, GPU 3-8 ms).
  # H14a (29/11 19:05): VICTORY_ROOT_BIND_CACHE=1 QUEBRA (run 185652: command list did not close 0x80070057 aos 104 s); com 0 a run 190151 passou do ponto. Fica desligado.
  nvidiafork4 = @{ dir = "$ws\wt-nvidia-fork4"; target = "$ws\target-nvidia-fork4"; cache = 'D:\victory-data\cache-nvidia-fork4'
            need = 'VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_TABLED_REREAD','VICTORY_POOL_SMALL','VICTORY_TITLE_FPS','VICTORY_LAZY_TWINS','VICTORY_WAVE_FOLDED','VICTORY_TEXTURES_IN_PC','VICTORY_ROOT_BIND_CACHE'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '0'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = 'auto'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_WAVE_FOLDED = '1'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.0,2.0'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = '02384a60fda6f2d0,731a39171b568298'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1' }; noInherit = $true; noSkipFile = $true }
  # CANDIDATA C6 (29/11 17:57): a nvidiafork4 + o main novo do fork (f72cec771: dobramento do foliage antes das formas largas, menu F1 com salvar e sair, XMem com 8 GiB de reserva) + o resto do conjunto de PRs do autor do fork: #3064 cinco correcoes de traducao (stores de menos canais agora traduzem), #3062 niveis das copias retidas, #3065 tabela de profundidade so no resolve, #3069 (RELAY_COPY_RUNS ligado; SPLIT_SUBMIT e WAVE_ZERO_MASK por -Switches), #3073 (AMBIENT_FLOOR, FSR_RESET, RESIDENCY_LIMITED por -Switches), #3074 diagnostico, #3061 testes. Ramo local/nvidia-rt5. Cache proprio: a traducao mudou. Exe de RELEASE feito a mao: so com -NoBuild.
  # C6 = C5 + main novo + #3064 #3062 #3065 #3069 #3073 #3074 #3061; RT ligado, faixa 1,0-2,0, ar 1x.
  # H14a (29/11 19:05): VICTORY_ROOT_BIND_CACHE fica desligado tambem aqui (run 185652 quebrou com 1).
  nvidiafork5 = @{ dir = "$ws\wt-nvidia-fork5"; target = "$ws\target-nvidia-fork5"; cache = 'D:\victory-data\cache-nvidia-fork5'
            need = 'VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_TABLED_REREAD','VICTORY_POOL_SMALL','VICTORY_TITLE_FPS','VICTORY_LAZY_TWINS','VICTORY_WAVE_FOLDED','VICTORY_TEXTURES_IN_PC','VICTORY_ROOT_BIND_CACHE','VICTORY_RELAY_COPY_RUNS','VICTORY_SPLIT_SUBMIT','VICTORY_AMBIENT_FLOOR','VICTORY_FSR_RESET'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '0'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = 'auto'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_RELAY_COPY_RUNS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_TEXTURES_IN_PC = '1'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_WAVE_FOLDED = '1'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.0,2.0'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = '02384a60fda6f2d0,731a39171b568298'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1' }; noInherit = $true; noSkipFile = $true }
  # CANDIDATA C7 (29/11 21:05): a nvidiafork5 + o main novo do fork (41adb5516) por merge LIMPO (zero conflito): leva de perf da noite - #2530 shadow refresh hotpath, #2604 single-pass-ask-once, #2509 parallel small host copies, #2607 remap queue + compaction, #2971 coalesce written pages, #2814 fault ask spin backoff, #2854 split write watch, #2834, #2116, #2795, e o tamanho nativo 1440p para monitores fora de 16:9. Ramo local/nvidia-rt7 (wt-nvidia-fork7). Exe de RELEASE feito a mao: so com -NoBuild.
  # C7 = C6 + main novo (perf CPU).
  nvidiafork7 = @{ dir = "$ws\wt-nvidia-fork7"; target = "$ws\target-nvidia-fork7"; cache = 'D:\victory-data\cache-nvidia-fork7'
            need = 'VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_TABLED_REREAD','VICTORY_POOL_SMALL','VICTORY_TITLE_FPS','VICTORY_LAZY_TWINS','VICTORY_WAVE_FOLDED','VICTORY_TEXTURES_IN_PC','VICTORY_ROOT_BIND_CACHE','VICTORY_RELAY_COPY_RUNS','VICTORY_SPLIT_SUBMIT','VICTORY_AMBIENT_FLOOR','VICTORY_FSR_RESET','VICTORY_BVH_BUILDER'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '0'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = 'auto'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_RELAY_COPY_RUNS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_TEXTURES_IN_PC = '1'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_WAVE_FOLDED = '1'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.0,2.0'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = '02384a60fda6f2d0,731a39171b568298'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1' }; noInherit = $true; noSkipFile = $true }
  # CANDIDATA C8 (29/11 21:30): a nvidiafork5 + o PR #3102 tuning-v3 (CBV_ROOT/CBV_CARD: constantes por root SRVs em vez de ~12 mil tabelas de descritor refeitas por quadro; no PC do autor a thread que submete caiu de 114 para 90 ms e as esperas pela placa de 41 para 3 ms) por merge manual de 175 blocos. Sem CBV_ROOT a chave e a da C6 (biblioteca reusada); com CBV_ROOT=1 muda (precompilar e aquecer). Ramo local/nvidia-rt6 (wt-nvidia-fork6). Exe de RELEASE feito a mao: so com -NoBuild.
  # C8 = C6 + #3102. VICTORY_CBV_ROOT=1 e o alvo da arvore; rodar primeiro sem ele para validar o merge.
  nvidiafork6 = @{ dir = "$ws\wt-nvidia-fork6"; target = "$ws\target-nvidia-fork6"; cache = 'D:\victory-data\cache-nvidia-fork6'
            need = 'VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_TABLED_REREAD','VICTORY_POOL_SMALL','VICTORY_TITLE_FPS','VICTORY_LAZY_TWINS','VICTORY_WAVE_FOLDED','VICTORY_TEXTURES_IN_PC','VICTORY_ROOT_BIND_CACHE','VICTORY_RELAY_COPY_RUNS','VICTORY_SPLIT_SUBMIT','VICTORY_AMBIENT_FLOOR','VICTORY_FSR_RESET','VICTORY_BVH_BUILDER','VICTORY_CBV_ROOT','VICTORY_CBV_CARD'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '0'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = 'auto'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_RELAY_COPY_RUNS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_PAGE_STAMPS = '1'; VICTORY_LAZY_READS = '1'; VICTORY_FRONT_SIFT = '1'; VICTORY_FLUSH_SIFT = '1'; VICTORY_GUARDS_SHARD = '1'; VICTORY_SWEEP_ASYNC = '1'; VICTORY_LIST_VIEWS_KEEP = '1'; VICTORY_SWEEP_ASIDE = '1'; VICTORY_TEXTURES_IN_PC = '1'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_WAVE_FOLDED = '1'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.0,2.0'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = '02384a60fda6f2d0,731a39171b568298'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1' }; noInherit = $true; noSkipFile = $true }
  # CANDIDATA C9 (30/11 01:00): a nvidiafork5 + o PR #2801 (Translate single-stream triangle geometry shaders, de rastapasta; porta do r4tedx/ryotdev 0d45a59; no PC do autor as recusas caem de 200 para 5 e os 195/195 geometry shaders emitem, validam e criam pipelines de hardware). Conflito unico resolvido com o TablePlan do nosso #3066. O pedido do jogador: terminar os shaders que faltam traduzir. Tradutor novo: pre-compilar e aquecer. Ramo local/nvidia-rt8. Exe de RELEASE feito a mao: so com -NoBuild.
  # C9 = C6 + traducao de geometry shaders (a META dos 195).
  nvidiafork8 = @{ dir = "$ws\wt-nvidia-fork8"; target = "$ws\target-nvidia-fork8"; cache = 'D:\victory-data\cache-nvidia-fork8'
            need = 'VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_TABLED_REREAD','VICTORY_POOL_SMALL','VICTORY_TITLE_FPS','VICTORY_LAZY_TWINS','VICTORY_WAVE_FOLDED','VICTORY_TEXTURES_IN_PC','VICTORY_ROOT_BIND_CACHE','VICTORY_RELAY_COPY_RUNS','VICTORY_SPLIT_SUBMIT','VICTORY_AMBIENT_FLOOR','VICTORY_FSR_RESET','VICTORY_BVH_BUILDER','VICTORY_BVH_BUILDER'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '0'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = 'auto'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_RELAY_COPY_RUNS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_TEXTURES_IN_PC = '1'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_WAVE_FOLDED = '1'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.0,2.0'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = '02384a60fda6f2d0,731a39171b568298'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1' }; noInherit = $true; noSkipFile = $true }
  # CANDIDATA C10 (30/11 07:50): a nvidiafork6 + quatro commits do PR #1944 (8 GB cards) escolhidos a mao: ce4a104a5 passado do orcamento nenhuma primeira subida que mantem a placa acima dele (A QUEBRA 0x80070057 DA LINHA DA VRAM), b3c421669 VICTORY_RESIDENCY_PRIORITY mantem render targets residentes primeiro, d58325fec locks redundantes fora do caminho quente de refresh, 77fbc0769 ask_once em uma passada, df85cc9eb paraleliza copias pequenas da submissao. Conflitos de nome resolvidos (is_kept = asking_kept nosso). Ramo local/nvidia-rt9 (wt-nvidia-fork9). Tradutor intacto: biblioteca da C6 vale. Exe de RELEASE feito a mao: so com -NoBuild.
  # C10 = C8 + conserto da linha da VRAM + hot paths do refresh. Testar contra H23 070815 (escritorio 27,3).
  nvidiafork9 = @{ dir = "$ws\wt-nvidia-fork9"; target = "$ws\target-nvidia-fork9"; cache = 'D:\victory-data\cache-nvidia-fork9'
            need = 'VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_TABLED_REREAD','VICTORY_POOL_SMALL','VICTORY_TITLE_FPS','VICTORY_LAZY_TWINS','VICTORY_WAVE_FOLDED','VICTORY_TEXTURES_IN_PC','VICTORY_ROOT_BIND_CACHE','VICTORY_RELAY_COPY_RUNS','VICTORY_SPLIT_SUBMIT','VICTORY_AMBIENT_FLOOR','VICTORY_FSR_RESET','VICTORY_BVH_BUILDER','VICTORY_BVH_BUILDER','VICTORY_RESIDENCY_PRIORITY'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '1'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = 'auto'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_RELAY_COPY_RUNS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_TEXTURES_IN_PC = '1'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_WAVE_FOLDED = '1'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.2,2.0'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = '02384a60fda6f2d0,731a39171b568298'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_SLOT_EVICT = '0'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_SUBMIT_SPLIT = '1'; VICTORY_OFF_LINE = '1'; VICTORY_BUDGET_PACK = '1' }; noInherit = $true; noSkipFile = $true }
  # C12: main do fork de 30/11 (84bd61e2c: HW_RT, texturas em placa cheia, DirectStorage, fat LTO) + hotfix final de 29/11 +
  # PRs + nossos consertos, por cherry-pick (sem o PR 3102: o main cobre com o conjunto dele). O ambiente e' o perfil do
  # play-nvidia.ps1 + o conjunto de benchmark do victory play (CARD_ALL, UAV_FOLD, esperas, comparacao preguicosa),
  # explicito porque o pipeline abre com run (os padroes do play nao se aplicam sozinhos).
  nvidiafork10 = @{ dir = "$ws\wt-nvidia-fork10"; target = "$ws\target-nvidia-fork10"; cache = 'D:\victory-data\cache-nvidia-fork10'
            need = 'VICTORY_WATER_LIGHT','VICTORY_WC_NO_BACK_HW','VICTORY_HW_RT','VICTORY_UAV_FOLD','VICTORY_WAIT_SHARE','VICTORY_QUIET_WAITS','VICTORY_LAZY_NARROW','VICTORY_TABLE_SAME','VICTORY_SAMPLED_MARKS','VICTORY_SAMPLED_EVICT','VICTORY_SMALL_WHEN_FULL','VICTORY_RANGE_MEMO','VICTORY_SLOT_EVICT_ASIDE','VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_AMBIENT_FLOOR','VICTORY_BVH_INVERTED_MISS','VICTORY_BVH_COHERENT_GLC','VICTORY_SHADER_LOOP_LIMIT_OF','VICTORY_WAVE_FOLDED','VICTORY_SUBMIT_SPLIT','VICTORY_OFF_LINE','VICTORY_RESIDENCY_PRIORITY','VICTORY_FSR_RESET'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '1'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = '0'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1'; VICTORY_TEXTURE_ROOM_PERCENT = '86'; VICTORY_SLOT_EVICT_ASIDE = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.2,2.0'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = 'none'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_MISS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_WAVE_FOLDED = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_SUBMIT_SPLIT = '1'; VICTORY_OFF_LINE = '1'; VICTORY_RESIDENCY_PRIORITY = '1'; VICTORY_FSR_RESET = '1'; VICTORY_UAV_FOLD = '1'; VICTORY_WAIT_SHARE = '1'; VICTORY_QUIET_WAITS = '1'; VICTORY_LAZY_NARROW = '1'; VICTORY_TABLE_SAME = '1'; VICTORY_SAMPLED_MARKS = '1'; VICTORY_SAMPLED_EVICT = '0'; VICTORY_WATER_LIGHT = '1'; VICTORY_HW_RT = '1'; VICTORY_WC_NO_BACK_HW = '1' }; noInherit = $true; noSkipFile = $true }
  # C13: a C12 + quatro PRs de desempenho da noite de 30/11 que entraram limpos (PR #4148 aneis de decodificacao BC6H/BC7; PR #4138 aposentadoria e varreduras periodicas em threads de fundo; PR #4144 corte de overhead de BLAS/TLAS do RT por hardware; PR #4161 texturas vigiadas por escrita depois da ultima conferida). Mesmo ambiente da C12.
  # Cinco PRs pequenos ficaram fora: tres dependem de PRs nao mesclados (bitmap CLEAN/HELD, front_complete), dois sao contra uma base mais antiga (o main ja tem a propria versao).
  nvidiafork11 = @{ dir = "$ws\wt-nvidia-fork11"; target = "$ws\target-nvidia-fork11"; cache = 'D:\victory-data\cache-nvidia-fork11'
            need = 'VICTORY_WATER_LIGHT','VICTORY_WC_NO_BACK_HW','VICTORY_HW_RT','VICTORY_UAV_FOLD','VICTORY_WAIT_SHARE','VICTORY_QUIET_WAITS','VICTORY_LAZY_NARROW','VICTORY_TABLE_SAME','VICTORY_SAMPLED_MARKS','VICTORY_SAMPLED_EVICT','VICTORY_SMALL_WHEN_FULL','VICTORY_RANGE_MEMO','VICTORY_SLOT_EVICT_ASIDE','VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_AMBIENT_FLOOR','VICTORY_BVH_INVERTED_MISS','VICTORY_BVH_COHERENT_GLC','VICTORY_SHADER_LOOP_LIMIT_OF','VICTORY_WAVE_FOLDED','VICTORY_SUBMIT_SPLIT','VICTORY_OFF_LINE','VICTORY_RESIDENCY_PRIORITY','VICTORY_FSR_RESET'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '1'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = '0'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1'; VICTORY_TEXTURE_ROOM_PERCENT = '86'; VICTORY_SLOT_EVICT_ASIDE = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.2,2.0'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = 'none'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_MISS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_WAVE_FOLDED = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_SUBMIT_SPLIT = '1'; VICTORY_OFF_LINE = '1'; VICTORY_RESIDENCY_PRIORITY = '1'; VICTORY_FSR_RESET = '1'; VICTORY_UAV_FOLD = '1'; VICTORY_WAIT_SHARE = '1'; VICTORY_QUIET_WAITS = '1'; VICTORY_LAZY_NARROW = '1'; VICTORY_TABLE_SAME = '1'; VICTORY_SAMPLED_MARKS = '1'; VICTORY_SAMPLED_EVICT = '0'; VICTORY_WATER_LIGHT = '1'; VICTORY_HW_RT = '1'; VICTORY_WC_NO_BACK_HW = '1' }; noInherit = $true; noSkipFile = $true }
  # C14: a C13 + o PR #4493 (textura vigiada sem escrita e' conferida a cada 64 quadros em vez de 8, e os turnos de hash espalhados por pagina; o autor mede 6,0 -> 2,5 ms por quadro de todos os fios no primeiro cutscene). Mesmo ambiente da C13.
  # Os tres padroes do PR #4138 seguem desligados por -Switches (SWEEP_AHEAD=0;REAPER=0;ASYNC_SWEEP=0), como na H56-H63.
  nvidiafork12 = @{ dir = "$ws\wt-nvidia-fork12"; target = "$ws\target-nvidia-fork12"; cache = 'D:\victory-data\cache-nvidia-fork12'
            need = 'VICTORY_WATER_LIGHT','VICTORY_WC_NO_BACK_HW','VICTORY_HW_RT','VICTORY_UAV_FOLD','VICTORY_WAIT_SHARE','VICTORY_QUIET_WAITS','VICTORY_LAZY_NARROW','VICTORY_TABLE_SAME','VICTORY_SAMPLED_MARKS','VICTORY_SAMPLED_EVICT','VICTORY_SMALL_WHEN_FULL','VICTORY_RANGE_MEMO','VICTORY_SLOT_EVICT_ASIDE','VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_AMBIENT_FLOOR','VICTORY_BVH_INVERTED_MISS','VICTORY_BVH_COHERENT_GLC','VICTORY_SHADER_LOOP_LIMIT_OF','VICTORY_WAVE_FOLDED','VICTORY_SUBMIT_SPLIT','VICTORY_OFF_LINE','VICTORY_RESIDENCY_PRIORITY','VICTORY_FSR_RESET'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '1'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = '0'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1'; VICTORY_TEXTURE_ROOM_PERCENT = '86'; VICTORY_SLOT_EVICT_ASIDE = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.2,2.0'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = 'none'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_MISS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_WAVE_FOLDED = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_SUBMIT_SPLIT = '1'; VICTORY_OFF_LINE = '1'; VICTORY_RESIDENCY_PRIORITY = '1'; VICTORY_FSR_RESET = '1'; VICTORY_UAV_FOLD = '1'; VICTORY_WAIT_SHARE = '1'; VICTORY_QUIET_WAITS = '1'; VICTORY_LAZY_NARROW = '1'; VICTORY_TABLE_SAME = '1'; VICTORY_SAMPLED_MARKS = '1'; VICTORY_SAMPLED_EVICT = '0'; VICTORY_WATER_LIGHT = '1'; VICTORY_HW_RT = '1'; VICTORY_WC_NO_BACK_HW = '1' }; noInherit = $true; noSkipFile = $true }
  # C15: a C14 + o commit 57cde419c do PR #4553 (Paul Hachmang): o streaming do titulo nao espera mais um mapeamento do host por pagina lida - o DirectStorage le em vistas guardadas nos livros do runtime (VICTORY_SOFT_VIEWS) e poe os bytes nas paginas pela vista da secao. Mira as texturas que nao chegam a tempo nos cutscenes. Mesmo ambiente da C13.
  # Os tres padroes do PR #4138 seguem desligados por -Switches (SWEEP_AHEAD=0;REAPER=0;ASYNC_SWEEP=0).
  nvidiafork13 = @{ dir = "$ws\wt-nvidia-fork13"; target = "$ws\target-nvidia-fork13"; cache = 'D:\victory-data\cache-nvidia-fork13'
            need = 'VICTORY_WATER_LIGHT','VICTORY_WC_NO_BACK_HW','VICTORY_HW_RT','VICTORY_UAV_FOLD','VICTORY_WAIT_SHARE','VICTORY_QUIET_WAITS','VICTORY_LAZY_NARROW','VICTORY_TABLE_SAME','VICTORY_SAMPLED_MARKS','VICTORY_SAMPLED_EVICT','VICTORY_SMALL_WHEN_FULL','VICTORY_RANGE_MEMO','VICTORY_SLOT_EVICT_ASIDE','VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_AMBIENT_FLOOR','VICTORY_BVH_INVERTED_MISS','VICTORY_BVH_COHERENT_GLC','VICTORY_SHADER_LOOP_LIMIT_OF','VICTORY_WAVE_FOLDED','VICTORY_SUBMIT_SPLIT','VICTORY_OFF_LINE','VICTORY_RESIDENCY_PRIORITY','VICTORY_FSR_RESET'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '1'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = '0'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1'; VICTORY_TEXTURE_ROOM_PERCENT = '86'; VICTORY_SLOT_EVICT_ASIDE = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.2,2.0'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = 'none'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_MISS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_WAVE_FOLDED = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_SUBMIT_SPLIT = '1'; VICTORY_OFF_LINE = '1'; VICTORY_RESIDENCY_PRIORITY = '1'; VICTORY_FSR_RESET = '1'; VICTORY_UAV_FOLD = '1'; VICTORY_WAIT_SHARE = '1'; VICTORY_QUIET_WAITS = '1'; VICTORY_LAZY_NARROW = '1'; VICTORY_TABLE_SAME = '1'; VICTORY_SAMPLED_MARKS = '1'; VICTORY_SAMPLED_EVICT = '0'; VICTORY_WATER_LIGHT = '1'; VICTORY_HW_RT = '1'; VICTORY_WC_NO_BACK_HW = '1' }; noInherit = $true; noSkipFile = $true }
  # C16: a C15 + o PR #4242 (as copias dos buffers do titulo na placa param na linha da fila de texturas - antes iam ate 97% do orcamento por cima da linha, espremendo as texturas: 3,8 GB de copias com 5-9 mil texturas esperando) e o PR #4454 (sem varredura completa dos pools no primeiro envio). Mesmo ambiente da C13.
  # Os tres padroes do PR #4138 seguem desligados por -Switches (SWEEP_AHEAD=0;REAPER=0;ASYNC_SWEEP=0).
  nvidiafork14 = @{ dir = "$ws\wt-nvidia-fork14"; target = "$ws\target-nvidia-fork14"; cache = 'D:\victory-data\cache-nvidia-fork14'
            need = 'VICTORY_WATER_LIGHT','VICTORY_WC_NO_BACK_HW','VICTORY_HW_RT','VICTORY_UAV_FOLD','VICTORY_WAIT_SHARE','VICTORY_QUIET_WAITS','VICTORY_LAZY_NARROW','VICTORY_TABLE_SAME','VICTORY_SAMPLED_MARKS','VICTORY_SAMPLED_EVICT','VICTORY_SMALL_WHEN_FULL','VICTORY_RANGE_MEMO','VICTORY_SLOT_EVICT_ASIDE','VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_AMBIENT_FLOOR','VICTORY_BVH_INVERTED_MISS','VICTORY_BVH_COHERENT_GLC','VICTORY_SHADER_LOOP_LIMIT_OF','VICTORY_WAVE_FOLDED','VICTORY_SUBMIT_SPLIT','VICTORY_OFF_LINE','VICTORY_RESIDENCY_PRIORITY','VICTORY_FSR_RESET'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '1'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = '0'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1'; VICTORY_TEXTURE_ROOM_PERCENT = '86'; VICTORY_SLOT_EVICT_ASIDE = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.2,2.0'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = 'none'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_MISS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_WAVE_FOLDED = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_SUBMIT_SPLIT = '1'; VICTORY_OFF_LINE = '1'; VICTORY_RESIDENCY_PRIORITY = '1'; VICTORY_FSR_RESET = '1'; VICTORY_UAV_FOLD = '1'; VICTORY_WAIT_SHARE = '1'; VICTORY_QUIET_WAITS = '1'; VICTORY_LAZY_NARROW = '1'; VICTORY_TABLE_SAME = '1'; VICTORY_SAMPLED_MARKS = '1'; VICTORY_SAMPLED_EVICT = '0'; VICTORY_WATER_LIGHT = '1'; VICTORY_HW_RT = '1'; VICTORY_WC_NO_BACK_HW = '1' }; noInherit = $true; noSkipFile = $true }
  # C17: a C14 (base oficial) + sete commits de refresh do fork (30/11): PR #4247 (guard-first, opt-in), #4123 (lembrar por sombra o veredito 'nao copia nada' entre flushes do lote; o autor mede refreshes 28,0 -> 14,1-19,3 ms), #4294 (faixa sem escrita no journal pula a varredura), #4027 (VICTORY_COPY_OPEN_UNLOCKED, ligado), #4422 (reusar o bitset de peneira), #4395 (GetWriteWatch por reserva). Mira o maior item do fio que submete: refreshes 9-15 ms por quadro. SEM o commit de streaming da C15.
  # O PR #4532 nao aplicou (conflito). Os tres padroes do PR #4138 seguem desligados por -Switches (SWEEP_AHEAD=0;REAPER=0;ASYNC_SWEEP=0).
  nvidiafork15 = @{ dir = "$ws\wt-nvidia-fork15"; target = "$ws\target-nvidia-fork15"; cache = 'D:\victory-data\cache-nvidia-fork15'
            need = 'VICTORY_WATER_LIGHT','VICTORY_WC_NO_BACK_HW','VICTORY_HW_RT','VICTORY_UAV_FOLD','VICTORY_WAIT_SHARE','VICTORY_QUIET_WAITS','VICTORY_LAZY_NARROW','VICTORY_TABLE_SAME','VICTORY_SAMPLED_MARKS','VICTORY_SAMPLED_EVICT','VICTORY_SMALL_WHEN_FULL','VICTORY_RANGE_MEMO','VICTORY_SLOT_EVICT_ASIDE','VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_AMBIENT_FLOOR','VICTORY_BVH_INVERTED_MISS','VICTORY_BVH_COHERENT_GLC','VICTORY_SHADER_LOOP_LIMIT_OF','VICTORY_WAVE_FOLDED','VICTORY_SUBMIT_SPLIT','VICTORY_OFF_LINE','VICTORY_RESIDENCY_PRIORITY','VICTORY_FSR_RESET'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '1'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = '0'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1'; VICTORY_TEXTURE_ROOM_PERCENT = '86'; VICTORY_SLOT_EVICT_ASIDE = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.2,2.0'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = 'none'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_MISS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_WAVE_FOLDED = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_SUBMIT_SPLIT = '1'; VICTORY_OFF_LINE = '1'; VICTORY_RESIDENCY_PRIORITY = '1'; VICTORY_FSR_RESET = '1'; VICTORY_UAV_FOLD = '1'; VICTORY_WAIT_SHARE = '1'; VICTORY_QUIET_WAITS = '1'; VICTORY_LAZY_NARROW = '1'; VICTORY_TABLE_SAME = '1'; VICTORY_SAMPLED_MARKS = '1'; VICTORY_SAMPLED_EVICT = '0'; VICTORY_WATER_LIGHT = '1'; VICTORY_HW_RT = '1'; VICTORY_WC_NO_BACK_HW = '1' }; noInherit = $true; noSkipFile = $true }
  # C18: a C14 (base oficial) + seis PRs novos do fork (madrugada de 01/12): #4635 (quadros mostrados em ritmo parelho: o 1% low sobe 28% com a media igual), #4639 (workers do DirectStorage: um quarto, em prioridade normal onde dividem os nucleos do quadro), #4644 (menos travadas ao carregar uma cena: espera de residencia so' para texturas e o estoque de buffers de 64 KiB reposto), #4653 (write-watch pede so' as linhas escritas desde a ultima pergunta), #4650 (copias de 64 MB ou mais comparadas so' onde houve escrita recente), #4655 (fila de desenho em prioridade alta).
  # O PR #3760 conflitou. Os tres padroes do PR #4138 seguem desligados por -Switches (SWEEP_AHEAD=0;REAPER=0;ASYNC_SWEEP=0).
  nvidiafork16 = @{ dir = "$ws\wt-nvidia-fork16"; target = "$ws\target-nvidia-fork16"; cache = 'D:\victory-data\cache-nvidia-fork16'
            need = 'VICTORY_WATER_LIGHT','VICTORY_WC_NO_BACK_HW','VICTORY_HW_RT','VICTORY_UAV_FOLD','VICTORY_WAIT_SHARE','VICTORY_QUIET_WAITS','VICTORY_LAZY_NARROW','VICTORY_TABLE_SAME','VICTORY_SAMPLED_MARKS','VICTORY_SAMPLED_EVICT','VICTORY_SMALL_WHEN_FULL','VICTORY_RANGE_MEMO','VICTORY_SLOT_EVICT_ASIDE','VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_AMBIENT_FLOOR','VICTORY_BVH_INVERTED_MISS','VICTORY_BVH_COHERENT_GLC','VICTORY_SHADER_LOOP_LIMIT_OF','VICTORY_WAVE_FOLDED','VICTORY_SUBMIT_SPLIT','VICTORY_OFF_LINE','VICTORY_RESIDENCY_PRIORITY','VICTORY_FSR_RESET'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '1'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = '0'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1'; VICTORY_TEXTURE_ROOM_PERCENT = '86'; VICTORY_SLOT_EVICT_ASIDE = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.2,2.0'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = 'none'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_MISS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_WAVE_FOLDED = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_SUBMIT_SPLIT = '1'; VICTORY_OFF_LINE = '1'; VICTORY_RESIDENCY_PRIORITY = '1'; VICTORY_FSR_RESET = '1'; VICTORY_UAV_FOLD = '1'; VICTORY_WAIT_SHARE = '1'; VICTORY_QUIET_WAITS = '1'; VICTORY_LAZY_NARROW = '1'; VICTORY_TABLE_SAME = '1'; VICTORY_SAMPLED_MARKS = '1'; VICTORY_SAMPLED_EVICT = '0'; VICTORY_WATER_LIGHT = '1'; VICTORY_HW_RT = '1'; VICTORY_WC_NO_BACK_HW = '1' }; noInherit = $true; noSkipFile = $true }
  # C19: a C18 (base oficial) + tres commits do PR #4480 do fork (Optimizations for RTX 5070 Ti + Ryzen 5 5600X) que aplicaram limpos: VICTORY_DSTORAGE_CACHE (cache em disco das leituras decodificadas do DirectStorage: a primeira sessao decodifica e guarda em <cache>\dstorage, as seguintes leem prontas), VICTORY_PAGE_SKIP (o refresh pula paginas que o titulo reescreveu com os mesmos bytes) e VICTORY_SEND_COPIED_FIND (copia de buffer acha as copias que toca por onde comecam). Todos desligados por padrao: ligam por -Switches.
  # Os outros nove commits do PR conflitaram (base de 26-27/11). Os tres padroes do PR #4138 seguem desligados por -Switches (SWEEP_AHEAD=0;REAPER=0;ASYNC_SWEEP=0).
  nvidiafork17 = @{ dir = "$ws\wt-nvidia-fork17"; target = "$ws\target-nvidia-fork17"; cache = 'D:\victory-data\cache-nvidia-fork17'
            need = 'VICTORY_WATER_LIGHT','VICTORY_WC_NO_BACK_HW','VICTORY_HW_RT','VICTORY_UAV_FOLD','VICTORY_WAIT_SHARE','VICTORY_QUIET_WAITS','VICTORY_LAZY_NARROW','VICTORY_TABLE_SAME','VICTORY_SAMPLED_MARKS','VICTORY_SAMPLED_EVICT','VICTORY_SMALL_WHEN_FULL','VICTORY_RANGE_MEMO','VICTORY_SLOT_EVICT_ASIDE','VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_AMBIENT_FLOOR','VICTORY_BVH_INVERTED_MISS','VICTORY_BVH_COHERENT_GLC','VICTORY_SHADER_LOOP_LIMIT_OF','VICTORY_WAVE_FOLDED','VICTORY_SUBMIT_SPLIT','VICTORY_OFF_LINE','VICTORY_RESIDENCY_PRIORITY','VICTORY_FSR_RESET'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '1'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = '0'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1'; VICTORY_TEXTURE_ROOM_PERCENT = '86'; VICTORY_SLOT_EVICT_ASIDE = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.2,2.0'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = 'none'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_MISS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_WAVE_FOLDED = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_SUBMIT_SPLIT = '1'; VICTORY_OFF_LINE = '1'; VICTORY_RESIDENCY_PRIORITY = '1'; VICTORY_FSR_RESET = '1'; VICTORY_UAV_FOLD = '1'; VICTORY_WAIT_SHARE = '1'; VICTORY_QUIET_WAITS = '1'; VICTORY_LAZY_NARROW = '1'; VICTORY_TABLE_SAME = '1'; VICTORY_SAMPLED_MARKS = '1'; VICTORY_SAMPLED_EVICT = '0'; VICTORY_WATER_LIGHT = '1'; VICTORY_HW_RT = '1'; VICTORY_WC_NO_BACK_HW = '1' }; noInherit = $true; noSkipFile = $true }
  # C20: a C19 (base oficial) + dez commits de PRs abertos do fork (01/12): #2647 (write-watch da submissao, planejamento dos passos na placa, invalidacao de lotes por faixa e pouso assincrono), #4488 (fan-out aninhado do wide_each_scoped no take_all), #4654 (preparar a proxima submissao enquanto uma e' enviada), #4651 e #4602 (texturas: a ranhura mantem o que mostrou ate a nova subir; impressao de recheck), #4648 (comparar quatro blocos completos de pouso antes da cauda), #4646 (nao colocar memoria privada nao rastreada sob submissoes em curso), #4604 (workers do DirectStorage em prioridade normal), #4527 (VICTORY_WC_BAR=3, opt-in), #4338 (VICTORY_RT_BIG_ASIDE, opt-in), #4652 (VICTORY_RECOPY, opt-in).
  # Os PRs #4340, #3626, #4489, #4337, #4643 e #3760 conflitaram. Os tres padroes do PR #4138 seguem desligados por -Switches (SWEEP_AHEAD=0;REAPER=0;ASYNC_SWEEP=0).
  nvidiafork18 = @{ dir = "$ws\wt-nvidia-fork18"; target = "$ws\target-nvidia-fork18"; cache = 'D:\victory-data\cache-nvidia-fork18'
            need = 'VICTORY_WATER_LIGHT','VICTORY_WC_NO_BACK_HW','VICTORY_HW_RT','VICTORY_UAV_FOLD','VICTORY_WAIT_SHARE','VICTORY_QUIET_WAITS','VICTORY_LAZY_NARROW','VICTORY_TABLE_SAME','VICTORY_SAMPLED_MARKS','VICTORY_SAMPLED_EVICT','VICTORY_SMALL_WHEN_FULL','VICTORY_RANGE_MEMO','VICTORY_SLOT_EVICT_ASIDE','VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_AMBIENT_FLOOR','VICTORY_BVH_INVERTED_MISS','VICTORY_BVH_COHERENT_GLC','VICTORY_SHADER_LOOP_LIMIT_OF','VICTORY_WAVE_FOLDED','VICTORY_SUBMIT_SPLIT','VICTORY_OFF_LINE','VICTORY_RESIDENCY_PRIORITY','VICTORY_FSR_RESET'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '1'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = '0'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1'; VICTORY_TEXTURE_ROOM_PERCENT = '86'; VICTORY_SLOT_EVICT_ASIDE = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.2,2.0'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = 'none'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_MISS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_WAVE_FOLDED = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_SUBMIT_SPLIT = '1'; VICTORY_OFF_LINE = '1'; VICTORY_RESIDENCY_PRIORITY = '1'; VICTORY_FSR_RESET = '1'; VICTORY_UAV_FOLD = '1'; VICTORY_WAIT_SHARE = '1'; VICTORY_QUIET_WAITS = '1'; VICTORY_LAZY_NARROW = '1'; VICTORY_TABLE_SAME = '1'; VICTORY_SAMPLED_MARKS = '1'; VICTORY_SAMPLED_EVICT = '0'; VICTORY_WATER_LIGHT = '1'; VICTORY_HW_RT = '1'; VICTORY_WC_NO_BACK_HW = '1' }; noInherit = $true; noSkipFile = $true }
  # C21: a C19 (base oficial) + PRs do TRADUTOR do fork (01/12): #4483 (VICTORY_HOST_WAVE=32 e view heaps compactos), #4567 (reverte as dobras de inteiro do #2357: cabelo embaralhado), #4647 (cobertura de stencil como texels sem sinal, no registrador), #4357 (um select para a primeira faixa de uma onda dividida), #4233 (instrucoes VALU da RDNA2 exatas), #4496 (luz da agua dobrada antes dos ramos), #4595 (atomic add de negacao), #3524 (teto de 65 VGPRs na dobracao inicial de wave64 - ocupacao). Tradutor novo = chave nova: cache, livro de PSOs e aquecimento proprios.
  # Os tres padroes do PR #4138 seguem desligados por -Switches (SWEEP_AHEAD=0;REAPER=0;ASYNC_SWEEP=0).
  nvidiafork19 = @{ dir = "$ws\wt-nvidia-fork19"; target = "$ws\target-nvidia-fork19"; cache = 'D:\victory-data\cache-nvidia-fork19'
            need = 'VICTORY_WATER_LIGHT','VICTORY_WC_NO_BACK_HW','VICTORY_HW_RT','VICTORY_UAV_FOLD','VICTORY_WAIT_SHARE','VICTORY_QUIET_WAITS','VICTORY_LAZY_NARROW','VICTORY_TABLE_SAME','VICTORY_SAMPLED_MARKS','VICTORY_SAMPLED_EVICT','VICTORY_SMALL_WHEN_FULL','VICTORY_RANGE_MEMO','VICTORY_SLOT_EVICT_ASIDE','VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_AMBIENT_FLOOR','VICTORY_BVH_INVERTED_MISS','VICTORY_BVH_COHERENT_GLC','VICTORY_SHADER_LOOP_LIMIT_OF','VICTORY_WAVE_FOLDED','VICTORY_SUBMIT_SPLIT','VICTORY_OFF_LINE','VICTORY_RESIDENCY_PRIORITY','VICTORY_FSR_RESET'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '1'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = '0'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1'; VICTORY_TEXTURE_ROOM_PERCENT = '86'; VICTORY_SLOT_EVICT_ASIDE = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.2,2.0'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = 'none'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_MISS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_WAVE_FOLDED = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_SUBMIT_SPLIT = '1'; VICTORY_OFF_LINE = '1'; VICTORY_RESIDENCY_PRIORITY = '1'; VICTORY_FSR_RESET = '1'; VICTORY_UAV_FOLD = '1'; VICTORY_WAIT_SHARE = '1'; VICTORY_QUIET_WAITS = '1'; VICTORY_LAZY_NARROW = '1'; VICTORY_TABLE_SAME = '1'; VICTORY_SAMPLED_MARKS = '1'; VICTORY_SAMPLED_EVICT = '0'; VICTORY_WATER_LIGHT = '1'; VICTORY_HW_RT = '1'; VICTORY_WC_NO_BACK_HW = '1' }; noInherit = $true; noSkipFile = $true }
  # C22: a C19 (base oficial) + tres consertos nossos da queda 'a host command list did not close' (01/12): a copia de textura segura o Arc das duas copias na placa ate' o fim da chamada (host_resource emprestava uma referencia de um Arc que soltava), e nenhuma copia nomeia um subrecurso que a copia nao tem. Mesmo tradutor da C19: cache copiado dela.
  # Os tres padroes do PR #4138 seguem desligados por -Switches (SWEEP_AHEAD=0;REAPER=0;ASYNC_SWEEP=0).
  nvidiafork20 = @{ dir = "$ws\wt-nvidia-fork20"; target = "$ws\target-nvidia-fork20"; cache = 'D:\victory-data\cache-nvidia-fork20'
            need = 'VICTORY_WATER_LIGHT','VICTORY_WC_NO_BACK_HW','VICTORY_HW_RT','VICTORY_UAV_FOLD','VICTORY_WAIT_SHARE','VICTORY_QUIET_WAITS','VICTORY_LAZY_NARROW','VICTORY_TABLE_SAME','VICTORY_SAMPLED_MARKS','VICTORY_SAMPLED_EVICT','VICTORY_SMALL_WHEN_FULL','VICTORY_RANGE_MEMO','VICTORY_SLOT_EVICT_ASIDE','VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_AMBIENT_FLOOR','VICTORY_BVH_INVERTED_MISS','VICTORY_BVH_COHERENT_GLC','VICTORY_SHADER_LOOP_LIMIT_OF','VICTORY_WAVE_FOLDED','VICTORY_SUBMIT_SPLIT','VICTORY_OFF_LINE','VICTORY_RESIDENCY_PRIORITY','VICTORY_FSR_RESET'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '1'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = '0'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1'; VICTORY_TEXTURE_ROOM_PERCENT = '86'; VICTORY_SLOT_EVICT_ASIDE = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.2,2.0'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = 'none'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_MISS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_WAVE_FOLDED = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_SUBMIT_SPLIT = '1'; VICTORY_OFF_LINE = '1'; VICTORY_RESIDENCY_PRIORITY = '1'; VICTORY_FSR_RESET = '1'; VICTORY_UAV_FOLD = '1'; VICTORY_WAIT_SHARE = '1'; VICTORY_QUIET_WAITS = '1'; VICTORY_LAZY_NARROW = '1'; VICTORY_TABLE_SAME = '1'; VICTORY_SAMPLED_MARKS = '1'; VICTORY_SAMPLED_EVICT = '0'; VICTORY_WATER_LIGHT = '1'; VICTORY_HW_RT = '1'; VICTORY_WC_NO_BACK_HW = '1' }; noInherit = $true; noSkipFile = $true }
  # C23: a C22 (base oficial) + quatro PRs do fork para a FILA DE TEXTURAS (01/12): #4827 (admite os primeiros uploads que reusam faixas livres do pool na reserva dinamica - a recusa de sala), #4768 (sem varreduras de pool desnecessarias; reserva KEEP_FREE_MB), #4756 (VICTORY_TEXTURE_FAST_QUEUE=1: prioriza as texturas nao enviadas, destrava o catch-up sob pressao nao critica de RAM), #4206 (VICTORY_FILL_AHEAD=1: o staging de um upload novo preenchido ao lado da gravacao). Mesmo tradutor da C22: cache copiado dela.
  # Os tres padroes do PR #4138 seguem desligados por -Switches (SWEEP_AHEAD=0;REAPER=0;ASYNC_SWEEP=0).
  nvidiafork21 = @{ dir = "$ws\wt-nvidia-fork21"; target = "$ws\target-nvidia-fork21"; cache = 'D:\victory-data\cache-nvidia-fork21'
            need = 'VICTORY_WATER_LIGHT','VICTORY_WC_NO_BACK_HW','VICTORY_HW_RT','VICTORY_UAV_FOLD','VICTORY_WAIT_SHARE','VICTORY_QUIET_WAITS','VICTORY_LAZY_NARROW','VICTORY_TABLE_SAME','VICTORY_SAMPLED_MARKS','VICTORY_SAMPLED_EVICT','VICTORY_SMALL_WHEN_FULL','VICTORY_RANGE_MEMO','VICTORY_SLOT_EVICT_ASIDE','VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_AMBIENT_FLOOR','VICTORY_BVH_INVERTED_MISS','VICTORY_BVH_COHERENT_GLC','VICTORY_SHADER_LOOP_LIMIT_OF','VICTORY_WAVE_FOLDED','VICTORY_SUBMIT_SPLIT','VICTORY_OFF_LINE','VICTORY_RESIDENCY_PRIORITY','VICTORY_FSR_RESET'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '1'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = '0'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1'; VICTORY_TEXTURE_ROOM_PERCENT = '86'; VICTORY_SLOT_EVICT_ASIDE = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.2,2.0'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = 'none'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_MISS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_WAVE_FOLDED = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_SUBMIT_SPLIT = '1'; VICTORY_OFF_LINE = '1'; VICTORY_RESIDENCY_PRIORITY = '1'; VICTORY_FSR_RESET = '1'; VICTORY_UAV_FOLD = '1'; VICTORY_WAIT_SHARE = '1'; VICTORY_QUIET_WAITS = '1'; VICTORY_LAZY_NARROW = '1'; VICTORY_TABLE_SAME = '1'; VICTORY_SAMPLED_MARKS = '1'; VICTORY_SAMPLED_EVICT = '0'; VICTORY_WATER_LIGHT = '1'; VICTORY_HW_RT = '1'; VICTORY_WC_NO_BACK_HW = '1' }; noInherit = $true; noSkipFile = $true }
  # C24: a C23 (C22 + PRs de textura) + seis PRs do fork para a COPIA DE VOLTA e o WRITE-WATCH (01/12): #4771 (VICTORY_LANDED_FAST: pouso sem trava, word-scanned take_landed), #4394 (indice de buffers declarados nos planos de copia), #4807 (uma submissao refresca as faixas distantes de uma copia apar te, nao o intervalo), #4775 (VICTORY_UNIFIED_ALIAS_STRICT=1, opt-in), #4576 (VICTORY_SUBMIT_PARALLEL=<n>, opt-in), #4571 (limita os vaoes nas perguntas de write-watch por submissao). Mesmo tradutor da C22: cache copiado dela.
  # Os tres padroes do PR #4138 seguem desligados por -Switches (SWEEP_AHEAD=0;REAPER=0;ASYNC_SWEEP=0).
  nvidiafork22 = @{ dir = "$ws\wt-nvidia-fork22"; target = "$ws\target-nvidia-fork22"; cache = 'D:\victory-data\cache-nvidia-fork22'
            need = 'VICTORY_WATER_LIGHT','VICTORY_WC_NO_BACK_HW','VICTORY_HW_RT','VICTORY_UAV_FOLD','VICTORY_WAIT_SHARE','VICTORY_QUIET_WAITS','VICTORY_LAZY_NARROW','VICTORY_TABLE_SAME','VICTORY_SAMPLED_MARKS','VICTORY_SAMPLED_EVICT','VICTORY_SMALL_WHEN_FULL','VICTORY_RANGE_MEMO','VICTORY_SLOT_EVICT_ASIDE','VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_AMBIENT_FLOOR','VICTORY_BVH_INVERTED_MISS','VICTORY_BVH_COHERENT_GLC','VICTORY_SHADER_LOOP_LIMIT_OF','VICTORY_WAVE_FOLDED','VICTORY_SUBMIT_SPLIT','VICTORY_OFF_LINE','VICTORY_RESIDENCY_PRIORITY','VICTORY_FSR_RESET'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '1'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = '0'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1'; VICTORY_TEXTURE_ROOM_PERCENT = '86'; VICTORY_SLOT_EVICT_ASIDE = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.2,2.0'; VICTORY_AMBIENT_FLOOR = '0.25'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = 'none'; VICTORY_NAN_SCRUB = '1'; VICTORY_BVH_MISS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_WAVE_FOLDED = '1'; VICTORY_BVH_INVERTED_MISS = '1'; VICTORY_BVH_COHERENT_GLC = '1'; VICTORY_SHADER_LOOP_LIMIT_OF = 'caa78b8ca62bc3d6:32,28918b7150a7aad5:32'; VICTORY_SUBMIT_SPLIT = '1'; VICTORY_OFF_LINE = '1'; VICTORY_RESIDENCY_PRIORITY = '1'; VICTORY_FSR_RESET = '1'; VICTORY_UAV_FOLD = '1'; VICTORY_WAIT_SHARE = '1'; VICTORY_QUIET_WAITS = '1'; VICTORY_LAZY_NARROW = '1'; VICTORY_TABLE_SAME = '1'; VICTORY_SAMPLED_MARKS = '1'; VICTORY_SAMPLED_EVICT = '0'; VICTORY_WATER_LIGHT = '1'; VICTORY_HW_RT = '1'; VICTORY_WC_NO_BACK_HW = '1' }; noInherit = $true; noSkipFile = $true }
  # O fork em build de DIAGNOSTICO (capturas, tempos de GPU, linhas de memoria): mesmo codigo e cache da nvidiafork;
  # o exe fica em target-nvidia-fork-diag. O build de diag do fork foi consertado em local/nvidia-rt (c8e76226d).
  nvidiaforkdiag = @{ dir = "$ws\wt-nvidia-fork"; target = "$ws\target-nvidia-fork-diag"; cache = 'D:\victory-data\cache-nvidia-fork'
            need = 'VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_AMBIENT_RT','VICTORY_TABLED_REREAD','VICTORY_POOL_SMALL','VICTORY_TITLE_FPS'
            env = @{ VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '0'; VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = 'auto'; VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; VICTORY_QUEUE_HOST_TEXTURES = '0'; VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.0,2.0'; VICTORY_EARLY_DEPTH = '1'; VICTORY_LEAVE_OUT = '02384a60fda6f2d0,731a39171b568298'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1' }; noInherit = $true; noSkipFile = $true }
  # H12iw: sala no cartao reservada para as arenas de memoria do titulo por endereco (onde o
  # builder de BVH escreve e os raios leem), e nenhuma textura a menos de 256 MB do orcamento.
  # Unico commit 9b8e5a18f sobre a base 67e921a16; mesmos switches e mesmas entradas de shader,
  # por isso semeia a biblioteca de PSOs da base. Causa-raiz do RT lento: runs 214018 e 214800.
  coolfoxarenaroom = @{ dir = "$ws\wt-coolfox-arena-room"; target = "$ws\target-coolfox-arena-room"; cache = 'D:\victory-data\cache-coolfox-arena-room'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_MEMORY_ARENA_ROOM_MB','no room on the card for an arena'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12ij: somente contadores por familia de alocacao no caminho de residencia.
  # Nao altera o render; exige o mesmo warm completo antes de uma leitura RT.
  coolfoxresidency = @{ dir = "$ws\wt-coolfox-residency-meter"; target = "$ws\target-coolfox-residency-meter"; cache = 'D:\victory-data\cache-coolfox-residency-meter'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','residency by allocation family per frame'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12hu precursor limpo: reutiliza somente buffers de upload entre listas.
  # Permanece candidato offline; a guarda abaixo impede abrir jogo fora da base.
  coolfoxuploadpool = @{ dir = "$ws\wt-coolfox-upload-pool"; target = "$ws\target-coolfox-upload-pool"; cache = 'D:\victory-data\cache-coolfox-upload-pool'
            need = 'VICTORY_UPLOAD_POOL','VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12hw: uma view de textura usada em slot tardio/virado nao e relida no
  # meio do turno, quando o titulo pode ter trocado o descritor.
  coolfoxviewturn = @{ dir = "$ws\VIctory\wt-coolfox-viewturn"; target = "$ws\target-coolfox-viewturn"; cache = 'D:\victory-data\cache-coolfox-viewturn'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12hy: ResourceMinLODClamp pertence ao recurso, nao ao inicio movido da view.
  # Candidata isolada de qualidade de mip; sem reduzir escala, mips ou Stage96.
  coolfoxminlod = @{ dir = "$ws\wt-coolfox-minlod"; target = "$ws\target-coolfox-minlod"; cache = 'D:\victory-data\cache-coolfox-minlod'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12gx: candidata isolada da CoolFox para abrir no lugar o heap de
  # constantes de 174 MiB; sem jogo ate passar build, testes e warm completo.
  coolfoxconstants = @{ dir = "$ws\wt-coolfox-constants"; target = "$ws\target-coolfox-constants"; cache = 'D:\victory-data\cache-coolfox-constants'
            need = 'VICTORY_INPLACE_CONSTANTS','VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # Candidata isolada H12ge: somente auditoria/aquecimento. A guarda no
  # inicio do script bloqueia execucao do jogo para qualquer arvore nao-base.
  # Fresh build destination: preserve a stale locked diagnostics executable
  # rather than overwriting or deleting it after an interrupted audit.
  coolfoxpages = @{ dir = "$ws\wt-coolfox-page-write"; target = "$ws\target-coolfox-page-write-h12gk"; cache = "$ws\cache-coolfox-page-write"
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1' }; noInherit = $true; noSkipFile = $true }
  # H12gs: reconciliacao de paginas de escrita crua sobre a base da agua XOR.
  # Permanece candidata isolada: primeiro warm/auditoria e so entra em jogo
  # depois de cache completo e comparacao visual contra H12gq.
  coolfoxpageswater = @{ dir = "$ws\wt-coolfox-page-write-water"; target = "$ws\target-coolfox-page-write-water-h12gs"; cache = 'D:\victory-data\cache-coolfox-page-write-water'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12ha: pequena retomada de texturas cujo conteudo chega apos o primeiro
  # passe de espelhamento. Cache e biblioteca proprios preservam o controle.
  coolfoxpageretry = @{ dir = "$ws\wt-coolfox-pagewrites-retry"; target = "$ws\target-coolfox-pagewrites-retry"; cache = 'D:\victory-data\cache-coolfox-pagewrites-retry'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12hd: somente telemetria da causa que deixa slots bindless na fila.
  # Nao altera o caminho de renderizacao e permanece candidata ate a leitura
  # da primeira run quente identificar uma causa mensuravel.
  coolfoxqueue = @{ dir = "$ws\wt-coolfox-page-submit"; target = "$ws\target-coolfox-queue"; cache = 'D:\victory-data\cache-coolfox-queue'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','blocked since start: card room'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12hf: a fonte de uma copia alias fica retida ate a lista gravar a copia.
  # Correcao pequena para a liberacao vista nos logs; cache e PSOs proprios.
  coolfoxaliaspin = @{ dir = "$ws\wt-coolfox-aliaspin-current"; target = "$ws\target-coolfox-aliaspin-current"; cache = 'D:\victory-data\cache-coolfox-aliaspin-current'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_ALIAS_COPY'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12hn: fence real antes de reutilizar os pares lista/query de timestamps.
  # Nao altera shaders, escala, mips, RT, textura nem a semantica dos draws.
  coolfoxfences = @{ dir = "$ws\wt-coolfox-fence-slots"; target = "$ws\target-coolfox-fence-slots"; cache = 'D:\victory-data\cache-coolfox-fence-slots'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # H12hp: reter os PageRuns resolvidos no Submit do DirectStorage, para que
  # a reutilizacao posterior da lista do titulo nao redirecione uploads.
  coolfoxpageruns = @{ dir = "$ws\wt-coolfox-page-runs"; target = "$ws\target-coolfox-page-runs"; cache = 'D:\victory-data\cache-coolfox-page-runs'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_FILL = '1' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  # Candidata H12gi: corrigir leituras de quad em pixel shaders nos helper lanes.
  # Permanece proibida de abrir o jogo; so pode compilar, auditar e aquecer o cache proprio.
  coolfoxquad = @{ dir = "$ws\wt-coolfox-quadreads"; target = "$ws\target-coolfox-quadreads"; cache = "$ws\cache-coolfox-quadreads"
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1' }; noInherit = $true; noSkipFile = $true }
  # Candidata H12gm: enderecamento Series X para o layout XOR do heightmap
  # R32_FLOAT da agua. Derivada da CoolFox; so warm/auditoria ate os testes
  # de formatos e a validacao do readback passarem.
  coolfoxxor = @{ dir = "$ws\wt-coolfox-water-xor"; target = "$ws\target-coolfox-water-xor"; cache = 'D:\victory-data\cache-coolfox-water-xor'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_DATA_DIR = 'D:\victory-data\data-coolfox-water-xor' }; noInherit = $true; noSkipFile = $true }
  # H12gy: somente a reescrita da lista de tiles da luz da agua para Wave32.
  # Cache proprio: muda o tradutor; so vira run visual apos warm e auditoria.
  coolfoxwaterlight = @{ dir = "$ws\wt-coolfox-water-light"; target = "$ws\target-coolfox-water-light"; cache = 'D:\victory-data\cache-coolfox-water-light'
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_WATER_TILE_SLOTS'
            env = @{ VICTORY_HOST_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999'; VICTORY_WAVE_LOCAL = 'idiom'; VICTORY_WAVE_PAIRS = '1'; VICTORY_PIPELINE_BOOK = '1'; VICTORY_TEXTURE_STAGE_MB = '96' }; noInherit = $true; noSkipFile = $true; seedPipelines = 'D:\victory-data\cache-coolfox-rtx\pipelines' }
  r4cool = @{ dir = "$ws\wt-r4cool"; target = "$ws\target-r4cool"; cache = "$ws\cache-r4cool"
            need = 'VICTORY_UPLOAD_AHEAD','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_HOST_MAX_WAVE'
            env = @{ VICTORY_HOST_MAX_WAVE = '32' }; noInherit = $true; noSkipFile = $true }
  heapshadow = @{ dir = "$ws\wt-heapshadow"; target = "$ws\target-heapshadow"; cache = "$ws\cache-heapshadow"
            need = 'VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_HOST_MAX_WAVE','VICTORY_VIEW_LIMIT'
            # RTX 5070 Ti: run 131444 reports 1,000,000 views; the last is null.
            env = @{ VICTORY_HOST_MAX_WAVE = '32'; VICTORY_VIEW_LIMIT = '999999' }; noInherit = $true; noSkipFile = $true }
  fx854 = @{ dir = "$ws\wt-fx-pr854"; target = "$ws\target-fx-pr854"; cache = "$ws\cache-fx-pr854"
            need = 'VICTORY_WAVE_PAIRS','VICTORY_SKIP_PIPELINES','VICTORY_KEYS'
            env = @{}; noInherit = $true; noSkipFile = $true }
  perftext = @{ dir = "$ws\wt-perf-water-fssm"; target = "$ws\target-perf-water-fssm"; cache = "$ws\cache-perf-water-fssm"
                need = 'VICTORY_TEXTURE_BACK','VICTORY_RENDER_SCALE','list-failures'
                env = @{}; noInherit = $true; noSkipFile = $true; seedPipelines = "$ws\cache-perf-water-readback\pipelines" }
  perfbuoy = @{ dir = "$ws\wt-perf-water-readback"; target = "$ws\target-perf-water-readback"; cache = "$ws\cache-perf-water-readback"
                need = 'VICTORY_TEXTURE_BACK','VICTORY_RENDER_SCALE','list-failures'
                env = @{}; noInherit = $true; noSkipFile = $true; seedPipelines = "$ws\cache-perf-sampler-pops\pipelines" }
  perfface = @{ dir = "$ws\wt-perf-face-readback"; target = "$ws\target-perf-face-readback"; cache = "$ws\cache-perf-face-readback"
                need = 'VICTORY_FACE_READBACK','VICTORY_RENDER_SCALE','list-failures'
                env = @{}; noInherit = $true; noSkipFile = $true; seedPipelines = "$ws\cache-perf-sampler-pops\pipelines" }
}
$T     = $trees[$TreeName]
$tree  = $T.dir
$tdir  = $T.target
$ve    = if ($UseLinkedExe) { "$tdir\diag\deps\victory.exe" } else { "$tdir\diag\victory.exe" }
if ($UseLinkedExe -and -not $NoBuild) { throw '-UseLinkedExe requer -NoBuild; prepare o artefato antes de seleciona-lo.' }
$extraEnv = [ordered]@{}
if ($Switches -match '\s+VICTORY_[A-Z0-9_]+\s*=') {
  throw 'Switches deve separar variaveis por ponto e virgula (;), nao por espacos. Nenhuma run foi lancada.'
}
foreach ($pair in ($Switches -split ';' | Where-Object { $_.Trim() })) {
  $kv = $pair.Split('=', 2)
  if ($kv.Count -ne 2 -or $kv[0].Trim() -notmatch '^VICTORY_\w+$') { Write-Output "RECUSADO: -Env invalido: '$pair' (use VICTORY_NOME=valor;...)"; exit 1 }
  $extraEnv[$kv[0].Trim()] = $kv[1].Trim()
}
$game  = "$ws\game\GTA6.Xbox.v1.0.2.1-<jogo>"
$exe   = "$game\game_scarlett_master.exe"
$state = "$ws\runs\state"
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$run   = "$ws\runs\$stamp"
if ($CaptureAudio) {
  $extraEnv['VICTORY_AUDIO_CAPTURE'] = Join-Path $run 'game-audio.wav'
  if (-not $extraEnv.Contains('VICTORY_LOG')) {
    $extraEnv['VICTORY_LOG'] = 'info,victory_hle::modules::audio=debug'
  }
}
New-Item -ItemType Directory -Force -Path $state,$run | Out-Null
function Say($m) { Write-Output ("[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $m) }

# Um segundo warm da mesma arvore abre os mesmos catálogos/PSOs no mesmo
# cache e só repete trabalho (ou disputa a biblioteca D3D12). O handle fica
# vivo até o fim deste processo; se ele cair, o Windows solta a trava.
$pipelineLockPath = Join-Path $state "pipeline-$TreeName.lock"
try {
  $pipelineLock = [System.IO.File]::Open(
    $pipelineLockPath,
    [System.IO.FileMode]::OpenOrCreate,
    [System.IO.FileAccess]::ReadWrite,
    [System.IO.FileShare]::None
  )
  $pipelineLock.SetLength(0)
  $pipelineLockText = [System.Text.Encoding]::UTF8.GetBytes("pid=$PID started=$(Get-Date -Format o) tree=$TreeName cache=$($T.cache)")
  $pipelineLock.Write($pipelineLockText, 0, $pipelineLockText.Length)
  $pipelineLock.Flush()
} catch [System.IO.IOException] {
  Say "RECUSADO: outra pipeline da arvore $TreeName ainda usa o cache. Aguarde-a terminar antes de iniciar outra."
  exit 1
}

# ---------- 0. GUARDAS: as regras de AGENTS.md que da para conferir por maquina ----------
# (a) toda run testa UMA hipotese declarada
if (-not $Note.Trim()) { Say "RECUSADO: informe -Note com a hipotese desta run (regra: uma mudanca por run)."; exit 1 }
# (b) a arvore tem de estar commitada: o exe precisa corresponder a um commit
$dirty = @(git -C $tree status --porcelain 2>$null)
if ($dirty.Count -gt 0 -and -not $AllowDirty) {
  Say "RECUSADO: $($dirty.Count) arquivo(s) nao commitado(s) em $tree. Commite (ou use -AllowDirty e diga por que na -Note)."
  $dirty | Select-Object -First 6 | ForEach-Object { "    $_" }
  exit 1
}
$commit = (git -C $tree rev-parse --short HEAD 2>$null)
# (c) GPU presa congela o PC pelo TdrDelay: nao rodar com TDR longo sem aceite explicito
$tdrKey = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' -ErrorAction SilentlyContinue
$tdrDelay = if ($tdrKey -and $null -ne $tdrKey.TdrDelay) { [int]$tdrKey.TdrDelay } else { 2 }
# A auditoria de traducao nunca executa o titulo nem envia um frame para a GPU.
# Ela deve continuar possivel em uma sessao de terminal onde CIM esteja indisponivel;
# a mesma guarda permanece obrigatoria para qualquer execucao do jogo.
if (-not $ShaderProbeOnly) {
  # WMI/CIM can be unavailable in a restricted terminal even though the
  # registry is readable. Do not turn that transient into permission to run
  # a potentially long TDR: derive a conservative boot timestamp from the
  # monotonic Windows uptime only when CIM itself fails.
  $bootSource = 'CIM'
  try {
    $bootAt = (Get-CimInstance Win32_OperatingSystem -ErrorAction Stop).LastBootUpTime
  } catch {
    $bootSource = 'TickCount64'
    $uptimeMs = [Environment]::TickCount64
    $bootAt = if ($uptimeMs -gt 0) { (Get-Date).AddMilliseconds(-[double]$uptimeMs) } else { [datetime]::MinValue }
    Say "AVISO: CIM indisponivel; usando $bootSource para conferir a antiguidade do TDR."
  }
  $tdrSetAt = if (Test-Path "$ws\tdr10.log") { (Get-Item "$ws\tdr10.log").LastWriteTime } else { [datetime]::MinValue }
  $tdrEffective = ($bootAt -gt $tdrSetAt)
  if (($tdrDelay -gt 30 -or -not $tdrEffective) -and -not $AcceptFreeze) {
    Say "RECUSADO: TdrDelay=$tdrDelay s, valendo desde o boot=$tdrEffective. Uma GPU presa congelaria o PC por minutos. Reinicie (ou rode tdr10.ps1), ou use -AcceptFreeze."
    exit 1
  }
}
function LoadEnv {
  Get-Content "$ws\ambiente.env" | ForEach-Object {
    $line = $_.Trim()
    if ($line -match '^\$env:(\w+)\s*=\s*[''"](.+?)[''"]') { Set-Item -Path "env:$($Matches[1])" -Value $Matches[2] }
  }
}

# ---------- 1. BUILD ----------
if (-not $NoBuild) {
  Say "BUILD ($tree)"
  $env:Path = 'C:\Users\<usuario>\.cargo\bin;' + $env:Path
  $env:CARGO_TARGET_DIR = $tdir
  Push-Location $tree
  # Cargo reports normal compile progress on stderr.  Keeping that stream
  # separate prevents PowerShell from treating it as NativeCommandError and
  # abandoning a long offline build before the pipeline can record its exit.
  $buildStdout = "$run\build.stdout.log"
  $buildStderr = "$run\build.stderr.log"
  # Run through cmd.exe so Cargo's Windows console progress cannot be
  # surfaced as a PowerShell NativeCommandError before `$LASTEXITCODE` is
  # captured.  Both streams remain individual run artifacts.
  $buildCommand = 'cargo build --profile diag -p victory --features diagnostics 1> "{0}" 2> "{1}"' -f $buildStdout, $buildStderr
  & cmd.exe /d /c $buildCommand
  $code = $LASTEXITCODE
  Pop-Location
  Get-Content $buildStdout, $buildStderr -ErrorAction SilentlyContinue | Set-Content -LiteralPath "$run\build.log" -Encoding UTF8
  if ($code -ne 0) {
    Say "BUILD FALHOU (exit $code). Erros:"
    Select-String -Path "$run\build.log" -Pattern '^error' -Context 0,8 | Select-Object -First 5 | ForEach-Object { $_.Line; $_.Context.PostContext }
    exit 2
  }
}
if (-not (Test-Path $ve)) { Say "ERRO: $ve nao existe"; exit 2 }

# ---------- 2. VERIFY: o binario contem os switches que a run vai usar ----------
$bytes = [System.IO.File]::ReadAllBytes($ve)
$text  = [System.Text.Encoding]::ASCII.GetString($bytes)
$need  = @($T.need) + @($extraEnv.Keys)
if ($DeepDiagnostics) { $need += 'VICTORY_D3D12_DEBUG','VICTORY_D3D12_DRED','VICTORY_GPU_TIMING','VICTORY_WALLS_TRACE' }
if ($DumpTargets -and -not $WarmOnly) { $need += 'VICTORY_DUMP_TARGETS' }
$missing = @($need | Where-Object { -not $text.Contains($_) })
if ($missing.Count -gt 0) {
  # medicao offline (-WarmOnly) nao usa switches de run; para RODAR o jogo eles tem de existir
  if ($WarmOnly) { Say ("VERIFY aviso: o exe nao contem " + ($missing -join ', ') + " (so medicao offline; esta arvore nao pode rodar pelo pipeline sem isso)") }
  else { Say ("VERIFY FALHOU: o exe nao contem: " + ($missing -join ', ')); exit 3 }
}
$sha = [System.BitConverter]::ToString([System.Security.Cryptography.SHA256]::Create().ComputeHash($bytes)).Replace('-','').ToLower()
$sha12 = $sha.Substring(0,12)
# Chave estavel do cache de shaders: se o exe aceita VICTORY_SHADER_CACHE_KEY, a chave e' o hash das FONTES
# de que a traducao depende (tudo em crates\ menos a camada de GPU e a HLE), e nao o hash do exe.
# Assim uma mudanca so na GPU nao custa 7 min de reaquecimento; mexeu no tradutor, a chave muda sozinha.
function HashText([string]$s) {
  $h = [System.Security.Cryptography.SHA256]::Create().ComputeHash([System.Text.Encoding]::UTF8.GetBytes($s))
  [System.BitConverter]::ToString($h).Replace('-','').ToLower().Substring(0,16)
}
# switches da hipotese (todos) para log/summary; so os que mudam a TRADUCAO entram na chave do cache
$switchText = (($extraEnv.GetEnumerator() | Sort-Object Key | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join ';')
# MEDIDO em 24/11: meter VICTORY_RELAY=2 na chave forçava 7 min de re-precompilacao a toa (RELAY so muda
# submissao/copia-de-volta). A chave acompanha o que shader_cache.rs / emit leem na traducao.
$xlatKeyRe = '^(VICTORY_WAVE_|VICTORY_WAVE64|VICTORY_FIRSTLANE_OWN$|VICTORY_F16_|VICTORY_GROUP_SYNC$|VICTORY_LDS_INIT_HOIST$|VICTORY_SHADER_OPT|VICTORY_SHADER_LOOP|VICTORY_HEAP_GUARD|VICTORY_HOST_WAVE|VICTORY_HOST_MAX_WAVE|VICTORY_VIEW_LIMIT|VICTORY_(AMBIENT|SHADOWMASK|EXPOSURE)_STUB)|VICTORY_BVH_BOUNDS$|VICTORY_BVH_FENCES$|VICTORY_BVH_MISS$|VICTORY_CODE_TABLE_AFTER$|VICTORY_DEFRAG$|VICTORY_FILTER_3D$|VICTORY_FIRST_HALF$|VICTORY_HDR_CLAMP$|VICTORY_HELPER_OWN$|VICTORY_LDS_BOUNDS$|VICTORY_LDS_BOUNDS_EXEMPT$|VICTORY_LDS_FIRST_INIT$|VICTORY_LDS_LAST_RESORT$|VICTORY_LDS_LOOP_ATOMICS$|VICTORY_LDS_MESH_FREE$|VICTORY_LDS_WRITE_ONLY_OK$|VICTORY_LOOPS_WAVE$|VICTORY_MED3_CLAMP$|VICTORY_MEMORY_NEAR$|VICTORY_MESH_LINK$|VICTORY_MESH_OUTPUT_STRICT$|VICTORY_MINMAX_NONZERO$|VICTORY_NAN_SCRUB$|VICTORY_QUAD_DIVERGENT$|VICTORY_RAW_HIGH$|VICTORY_SAFE_SINGLE_WAVE$|VICTORY_SAMPLED_MARKS$|VICTORY_STRICT_JOINS$|VICTORY_THREAD_TICKET$|VICTORY_UNIFORM_LOADS$|VICTORY_WATER_VOLUME_PORTALS$'
LoadEnv
foreach ($name in 'VICTORY_WAVE64_EMULATE','VICTORY_FIRSTLANE_OWN','VICTORY_WAVE_WIDE_HASHES','VICTORY_SHADER_LOOP_LIMIT') {
  Remove-Item "Env:$name" -ErrorAction SilentlyContinue
}
foreach ($k in $T.env.Keys) { Set-Item -Path "env:$k" -Value $T.env[$k] }
foreach ($k in $extraEnv.Keys) { Set-Item -Path "env:$k" -Value $extraEnv[$k] }
$xlatSettings = @(Get-ChildItem Env: | Where-Object { $_.Name -match $xlatKeyRe } | Sort-Object Name)
$xlatText = ($xlatSettings | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join ';'
$cacheKey = ''
if ($text.Contains('VICTORY_SHADER_CACHE_KEY')) {
  $listing = @(git -C $tree ls-tree -r HEAD -- crates Cargo.lock 2>$null | Where-Object { $_ -notmatch "`tcrates/victory-(gpu|hle)/" -or $_ -match "`tcrates/victory-gpu/src/shader_cache\.rs$" })
  if ($listing.Count -gt 50) { $cacheKey = 'src-' + (HashText (($listing -join "`n") + "`n" + $xlatText)) }
}
# a cobertura offline so depende do tradutor (crates\victory-shader) e dos switches de traducao
$covListing = @(git -C $tree ls-tree -r HEAD -- crates/victory-shader 2>$null)
$covKey = if ($covListing.Count -gt 20) { 'cov-' + (HashText (($covListing -join "`n") + "`n" + $xlatText)) } else { "cov-$sha12" }
# Os CLIs dos forks gravam no cache da run com comandos e resumos diferentes.
# A familia CoolFox sempre oferece `translate --warm all`; o texto do binario
# pode nao preservar a frase inteira do resumo e antes a heuristica escolhia
# por engano o legado `--cache` nas candidatas derivadas dela.
$coolfoxWarm = $TreeName -in @('coolfox', 'coolfoxuploadpool', 'coolfoxviewturn', 'coolfoxminlod', 'coolfoxconstants', 'coolfoxpages', 'coolfoxpageswater', 'coolfoxpageretry', 'coolfoxqueue', 'coolfoxaliaspin', 'coolfoxfences', 'coolfoxpageruns', 'coolfoxquad', 'coolfoxxor', 'coolfoxwaterlight', 'coolfoxresidency', 'coolfoxarenaroom', 'coolfoxrtimage', 'coolfoxrtfaults', 'coolfoxtexroom', 'coolfoxpackedpages', 'coolfoxclassblocks', 'coolfoxremapjournal', 'coolfoxrtports', 'coolfoxrel')
$coolfoxPsoWarm = $TreeName -in @('coolfox', 'coolfoxuploadpool', 'coolfoxviewturn', 'coolfoxminlod', 'coolfoxconstants', 'coolfoxpageswater', 'coolfoxpageretry', 'coolfoxqueue', 'coolfoxaliaspin', 'coolfoxfences', 'coolfoxpageruns', 'coolfoxwaterlight', 'coolfoxresidency', 'coolfoxarenaroom', 'coolfoxrtimage', 'coolfoxrtfaults', 'coolfoxtexroom', 'coolfoxpackedpages', 'coolfoxclassblocks', 'coolfoxremapjournal', 'coolfoxrtports', 'coolfoxrel')
$warmAll = $coolfoxWarm -or ($text.Contains('VICTORY_WARM_SECONDS') -and $text.Contains('in the cache already'))
$nativeWarm = -not $coolfoxWarm -and $text.Contains('VICTORY_PREBUILD_KEYS') -and $text.Contains('already cached')
$precompileCommand = $text.Contains('stage filter') -and $text.Contains('already cached') -and $text.Contains('compute PSOs')
$precompileListsFailures = $precompileCommand -and $text.Contains('list-failures')
$canPrecompile = $precompileCommand -or $warmAll -or $nativeWarm -or ($text.Contains('do not translate') -and $text.Contains('already there'))
if ($WarmPipelines -and -not ($nativeWarm -or $precompileCommand -or $coolfoxPsoWarm)) { Say 'RECUSADO: este exe nao oferece prebuild de PSOs.'; exit 4 }
if ($selectedPsoPaths.Count -and -not $precompileCommand) { Say 'RECUSADO: este exe nao oferece precompile --pipelines.'; exit 4 }
if ($extraEnv.Contains('VICTORY_PREBUILD_KEYS') -and (-not $WarmOnly -or -not $WarmPipelines)) {
  Say 'RECUSADO: VICTORY_PREBUILD_KEYS requer -WarmOnly -WarmPipelines.'
  exit 4
}
$text = $null; $bytes = $null
Say "VERIFY ok | arvore=$TreeName commit=$commit exe $sha12 ($((Get-Item $ve).LastWriteTime.ToString('HH:mm:ss')))"

# ---------- 3. WARM: cache de shaders e' chaveado pelo hash do exe ----------
$env:VICTORY_CACHE_DIR = $T.cache
New-Item -ItemType Directory -Force -Path $T.cache | Out-Null
# A biblioteca identifica PSOs pelo DXIL, assinatura raiz e estado. A candidata
# com tradutor alterado reaproveita os PSOs que continuam correspondendo ao titulo.
$pipelineSeed = if ($T.seedPipelines) { $T.seedPipelines } elseif ($TreeName -ne 'testers' -and -not $T.noInherit) { "$ws\cache-testers\pipelines" }
if ($pipelineSeed -and -not (Test-Path "$($T.cache)\pipelines") -and (Test-Path $pipelineSeed)) {
  Copy-Item -LiteralPath $pipelineSeed -Destination "$($T.cache)\pipelines" -Recurse -ErrorAction Stop
  Say "biblioteca de pipelines copiada de $pipelineSeed"
}
# Nao forcar 32. Com a variavel setada, pixel, mesh e compute cortam todo
# loop nesse numero e o desenho sai pela metade (cabelo, luz). Sem ela o
# tradutor usa o teto por estagio: 128 pixel, 256 mesh, 4096 compute
# (lower.rs), abaixo do 2^20 que prendia a GPU. O fork do uiliannn usa 4096.
# A chave do cache inclui o limite, entao tirar o 32 recompila os shaders.
$warmFile = "$state\warmed-$TreeName.txt"
if ($TreeName -eq 'play' -and -not (Test-Path $warmFile) -and (Test-Path "$state\warmed.txt")) { Copy-Item "$state\warmed.txt" $warmFile }
Remove-Item Env:VICTORY_SHADER_CACHE_KEY -ErrorAction SilentlyContinue
if ($cacheKey) { $env:VICTORY_SHADER_CACHE_KEY = $cacheKey; Say "cache de shaders com chave estavel $cacheKey (fontes do tradutor)" }
$warmJobs = [Math]::Max(2, [Environment]::ProcessorCount - $ReserveThreads)
$env:VICTORY_LOG = 'warn'
if ($ShaderProbeOnly) {
  $probeKind = if ($ShaderAuditNoPipelines) { 'validar shaders/DXIL sem inicializar PSOs' } else { 'validar shaders e criar PSOs na GPU' }
  Say "PROBE: $probeKind; inventarioCompleto=$ShaderAuditAll; sem jogo"
  @{
    status='running'; started_at=(Get-Date -Format o); run=$stamp; tree=$TreeName
    commit=$commit; executable_sha256=$sha; inputs=$ShaderProbeOnly
    scope=$(if ($ShaderAuditAll) { 'full-game-inventory' } else { 'selected-containers' })
  } | ConvertTo-Json | Set-Content "$run\shader-probe-status.json" -Encoding UTF8
  # Do not merge the translator's progress stream into PowerShell's error
  # records.  Native stderr progress is otherwise surfaced as
  # NativeCommandError and an interrupted host can leave the probe marked
  # `running` with no exit evidence.  Keep both streams as run evidence and
  # append stderr after the process has actually returned.
  $probeStdout = "$run\shader-probe.stdout.log"
  $probeStderr = "$run\shader-probe.stderr.log"
  $probePipelines = if ($ShaderAuditNoPipelines) { '' } else { ' --pipelines' }
  $probeCommand = '"{0}" translate --validate{1} --list --jobs {2} "{3}" 1> "{4}" 2> "{5}"' -f $ve, $probePipelines, $ShaderProbeJobs, $ShaderProbeOnly, $probeStdout, $probeStderr
  & cmd.exe /d /c $probeCommand
  $probeExit = $LASTEXITCODE
  Get-Content $probeStdout, $probeStderr -ErrorAction SilentlyContinue | Set-Content "$run\shader-probe.log" -Encoding UTF8
  @{
    run=$stamp; tree=$TreeName; commit=$commit; executable_sha256=$sha
    inputs=$ShaderProbeOnly; switches=$xlatText; exit_code=$probeExit
    scope=$(if ($ShaderAuditAll) { 'full-game-inventory' } else { 'selected-containers' })
    jobs=$ShaderProbeJobs
    effective_environment=@(Get-ChildItem Env: | Where-Object Name -like 'VICTORY_*' | Sort-Object Name | ForEach-Object { @{name=$_.Name;value=$_.Value} })
    input_files=@(Get-ChildItem -LiteralPath $ShaderProbeOnly -Filter '*.dxbc' -File | Sort-Object Name | ForEach-Object {
      @{ name=$_.Name; bytes=$_.Length; sha256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLower() }
    })
    summary=@(Get-Content "$run\shader-probe.log" | Where-Object { $_ -match '^(containers|programs|DXIL)\s|^\s+\d+ emitted of|^\s+\d+\s+(emit|resources|I/O|structure)\S*:' })
  } | ConvertTo-Json -Depth 4 | Set-Content "$run\shader-probe.json" -Encoding UTF8
  @{
    status='finished'; finished_at=(Get-Date -Format o); exit_code=$probeExit
    report='shader-probe.json'; acceptance='inspect counts and failures; exit zero alone is not full validation'
  } | ConvertTo-Json | Set-Content "$run\shader-probe-status.json" -Encoding UTF8
  Get-Content "$run\shader-probe.log" | Where-Object { $_ -match 'emitted of|^\s+\d+\s+(emit|resources):' } | ForEach-Object { Say $_ }
  if ($ShaderAuditAll -and $probeExit -eq 0) {
    $checker = if ($ShaderAuditNoPipelines) { "$ws\tools\check_translation_audit.py" } else { "$ws\tools\check_shader_audit.py" }
    & python $checker $run --executable $ve
    if ($LASTEXITCODE -ne 0) {
      Say 'AUDITORIA INCOMPLETA: consultar shader-audit-acceptance.json; jogo continua bloqueado.'
      exit 5
    }
  }
  Say "PROBE concluido, exit=$probeExit; emissoes e PSOs devem ser conferidos no relatorio, sem promocao automatica"
  exit $probeExit
}
# 3a. COBERTURA offline: quantos programas do jogo esta arvore consegue emitir (comparavel entre arvores,
#     sem rodar o jogo). MEDIDO em 24/11: `victory translate` NAO grava no cache da run; so mede.
# Memo por chave (runs\state\bykey): trocar de branch numa arvore e voltar nao refaz o que ja foi medido.
# MEDIDO em 24/11: ir do update 10 para o 9 e voltar custou 2 x 15 min de cobertura + pre-compilacao repetidas.
$byKey = "$state\bykey"; New-Item -ItemType Directory -Force -Path $byKey | Out-Null
$covFile = "$state\coverage-$TreeName.txt"
if ($ShaderAuditRun) {
  $auditFolder = Join-Path "$ws\runs" $ShaderAuditRun
  & python "$ws\tools\check_shader_audit.py" $auditFolder --executable $ve
  if ($LASTEXITCODE -ne 0) { throw 'ShaderAuditRun nao comprovou validacao completa para este executavel.' }
  $auditEvidence = Get-Content "$auditFolder\shader-probe.json" -Raw | ConvertFrom-Json
  if ($auditEvidence.tree -ne $TreeName -or $auditEvidence.switches -ne $xlatText) {
    throw 'ShaderAuditRun tem arvore ou switches diferentes; nao reutilizar cobertura.'
  }
  $auditCoverage = @("arvore=$TreeName commit=$commit exe=$sha12 auditoria=$ShaderAuditRun chave=$covKey")
  $auditCoverage += @($auditEvidence.summary | Where-Object { $_ -match 'emitted of' })
  $auditCoverage | Set-Content $covFile -Encoding UTF8
  Copy-Item $covFile "$byKey\$covKey.txt" -Force
  Say "COBERTURA: auditoria global $ShaderAuditRun conferida pelo SHA e switches; aquecimento continua obrigatorio."
}
$covHave = if (Test-Path $covFile) { (Get-Content $covFile -TotalCount 1) } else { '' }
if ($covHave -notmatch [regex]::Escape("chave=$covKey") -and (Test-Path "$byKey\$covKey.txt")) {
  Copy-Item "$byKey\$covKey.txt" $covFile -Force
  $covHave = (Get-Content $covFile -TotalCount 1)
}
if ($covHave -notmatch [regex]::Escape("chave=$covKey")) {
  Say "COBERTURA: tradutor novo, medindo (~7 min, $warmJobs threads)"
  & $ve translate --jobs $warmJobs $game 2>&1 | Out-File -FilePath "$run\warm.log" -Encoding UTF8
  if ($LASTEXITCODE -ne 0) { Say "COBERTURA FALHOU (exit $LASTEXITCODE), ver $run\warm.log"; exit 4 }
  $cov = @("arvore=$TreeName commit=$commit exe=$sha12 em $(Get-Date -Format 'dd/MM HH:mm') chave=$covKey")
  $cov += @(Get-Content "$run\warm.log" | Where-Object { $_ -match '^(programs|DXIL)\s|^\s+\d+ emitted of|^\s+\d+\s+(emit|resources|I/O|structure)\S*:' } | ForEach-Object { ($_ -replace '\s+\(e\.g\..*$', '') })
  $cov | Set-Content -Path $covFile -Encoding UTF8
  Copy-Item $covFile "$byKey\$covKey.txt" -Force
  Get-Content $covFile | Where-Object { $_ -match 'emitted of' } | ForEach-Object { Say ("  cobertura: " + $_.Trim()) }
} else { Say "COBERTURA: ja medida para este tradutor ($covKey)" }
# 3b. PRE-COMPILACAO: todos os shaders do jogo traduzidos para o cache que a run le, antes da run.
#     Sem isto o cache so enche DURANTE a run (centenas de traducoes enquanto os pipelines do mundo esperam).
# warmKey = chave do cache (fontes + switches de traducao); RELAY/LATE_WAIT nao esfriam
$warmKey = "$(if ($cacheKey) { $cacheKey } else { $sha }) $xlatText".Trim()
$warmed = if (Test-Path $warmFile) { (Get-Content $warmFile -Raw).Trim() } else { '' }
$warmMemo = "$byKey\warm-$TreeName-$(HashText $warmKey)"
$precompiledFile = "$state\precompiled-$TreeName.txt"
$census = if (Test-Path $precompiledFile) { ([string](Get-Content $precompiledFile -Raw)).Trim() } else { '' }
$hasShaders = [bool](Get-ChildItem "$($T.cache)\shaders" -File -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1)
$cacheReady = $hasShaders -and $warmed -eq $warmKey -and $census.StartsWith("$warmKey | ")
if (-not $cacheReady -and $hasShaders -and (Test-Path "$warmMemo.txt") -and (Test-Path "$warmMemo.log")) {
  # este cache (por arvore) ja foi pre-compilado com esta chave: restaura o registro em vez de traduzir de novo
  $memoCensus = ([string](Get-Content "$warmMemo.txt" -Raw)).Trim()
  if ($memoCensus.StartsWith("$warmKey | ")) {
    Copy-Item "$warmMemo.txt" $precompiledFile -Force -ErrorAction Stop
    Copy-Item "$warmMemo.log" "$state\precompile-$TreeName.log" -Force -ErrorAction Stop
    Set-Content -Path $warmFile -Value $warmKey -ErrorAction Stop
    $census = $memoCensus
    $cacheReady = $true
  }
}
if (-not $canPrecompile) {
  if ($WarmOnly) { Say 'WarmOnly: cobertura medida. Este exe nao oferece pre-compilacao; sem run.'; exit 0 }
  Say 'RECUSADO: este exe nao oferece pre-compilacao de todos os shaders antes da run.'
  exit 4
}
if ($ForceWarm -or -not $cacheReady -or -not $WarmOnly) {
  # Uma marca antiga sobrevive a uma limpeza parcial do cache. Antes de abrir
  # o jogo percorremos os conteineres novamente e repomos entradas ausentes.
  if ($cacheReady) { Say "PRECOMPILE: verificando as entradas da chave em disco antes de abrir o jogo ($warmJobs threads)" }
  else { Say "PRECOMPILE: traduzindo todos os shaders do jogo para o cache (~7 min, $warmJobs threads)" }
  $warmArgs = @(if ($precompileCommand) { 'precompile' } elseif ($warmAll) { 'translate', '--warm', 'all' } elseif ($nativeWarm) { 'translate', '--cache' } else { 'translate', '--cache', '--list' })
  if ($precompileListsFailures) { $warmArgs += '--list-failures' }
  if ($warmAll) { Remove-Item Env:VICTORY_WARM_SECONDS -ErrorAction SilentlyContinue }
  & $ve @warmArgs --jobs $warmJobs $game 2>&1 | Out-File -FilePath "$run\precompile.log" -Encoding UTF8
  if ($LASTEXITCODE -ne 0) { Say "PRECOMPILE FALHOU (exit $LASTEXITCODE), ver $run\precompile.log"; exit 4 }
  $summaryPattern = if ($precompileCommand) { '^shaders\s+\d+ translated, \d+ already cached, \d+ failed \([\d.]+ s\)$' }
    elseif ($warmAll) { '^warm-up\s+all hashes asked, [1-9]\d* found: .* do not translate; (?!.*stopped)' }
    elseif ($nativeWarm) { '^containers\s+[1-9]\d* in .* already cached, \d+ translated, \d+ refused$' }
    else { '^precompiled\s+[1-9]\d* of \d+ in the cache' }
  $warmSummary = Select-String -Path "$run\precompile.log" -Pattern $summaryPattern | Select-Object -Last 1
  if (-not $warmSummary) { Say "PRECOMPILE FALHOU: sem resumo de aquecimento completo, ver $run\precompile.log"; exit 4 }
if ($TreeName -in @('coolfox', 'coolfoxuploadpool', 'coolfoxviewturn', 'coolfoxminlod', 'coolfoxconstants', 'coolfoxpages', 'coolfoxpageswater', 'coolfoxpageretry', 'coolfoxqueue', 'coolfoxaliaspin', 'coolfoxfences', 'coolfoxpageruns', 'coolfoxxor', 'coolfoxwaterlight', 'coolfoxresidency', 'coolfoxarenaroom', 'coolfoxrtimage', 'coolfoxrtfaults', 'coolfoxtexroom', 'coolfoxpackedpages', 'coolfoxclassblocks', 'coolfoxremapjournal', 'coolfoxrtports', 'coolfoxrel')) {
    $warmRefusals = [regex]::Match($warmSummary.Line, '(\d+) (?:do not translate|refused|failed)\b')
    if (-not $warmRefusals.Success -or [int]$warmRefusals.Groups[1].Value -ne 0) {
      Say 'PRECOMPILE INCOMPLETO: coolfox exige zero recusas antes de marcar cache completo ou abrir o jogo.'
      exit 4
    }
  }
  if ($precompileCommand) {
    $counts = [regex]::Match($warmSummary.Line, '^shaders\s+(\d+) translated, (\d+) already cached, (\d+) failed')
    $containers = Select-String -Path "$run\precompile.log" -Pattern '^containers\s+(\d+) unique .*\b0 filtered\b' | Select-Object -Last 1
    $cachedCount = [int]$counts.Groups[1].Value + [int]$counts.Groups[2].Value
    $attempts = $cachedCount + [int]$counts.Groups[3].Value
    if (-not $containers -or $cachedCount -eq 0 -or $attempts -ne [int]$containers.Matches[0].Groups[1].Value) {
      Say "PRECOMPILE FALHOU: o resumo nao comprova a tentativa de todos os conteineres DXIL, ver $run\precompile.log"
      exit 4
    }
  }
  $precompiled = $warmSummary.Line -replace '^(precompiled|warm-up)\s+', ''
  if ($warmAll) {
    & python "$ws\tools\warm_failures.py" "$run\precompile.log" "$run\warm-failures.json" | Out-File "$run\warm-failures-summary.txt" -Encoding UTF8
    if ($LASTEXITCODE -ne 0) { Say 'AVISO: resumo por hash falhou; preservar precompile.log para auditoria.' }
  }
  Set-Content -Path $precompiledFile -Value "$warmKey | $precompiled" -ErrorAction Stop
  Copy-Item "$run\precompile.log" "$state\precompile-$TreeName.log" -Force -ErrorAction Stop
  Copy-Item $precompiledFile "$warmMemo.txt" -Force -ErrorAction Stop
  Copy-Item "$run\precompile.log" "$warmMemo.log" -Force -ErrorAction Stop
  Set-Content -Path $warmFile -Value $warmKey -ErrorAction Stop
  Say "PRECOMPILE ok | $precompiled"
} else {
  $precompiled = $census.Substring($warmKey.Length + 3)
  Say "PRECOMPILE: cache ja completo para esta chave ($precompiled)"
}
if ($WarmPipelines -or $selectedPsoPaths.Count) {
  $prebuildInputs = @(if ($selectedPsoPaths.Count) { $selectedPsoPaths } else { $game })
  if ($coolfoxPsoWarm) {
    # O catalogo da CoolFox e' composto pelos pipelines vistos nas runs. O
    # comando `warm` os constrói em processos isolados e grava a biblioteca
    # D3D12 antes do jogo, evitando a primeira cutscene preta por `being made`.
    Say "PSO PREBUILD: catalogo CoolFox ($warmJobs processos)"
    $prebuildArgs = @('warm')
    $prebuildPattern = '^\d+ made in [\d.]+ s \((\d+) have no host pipeline, (\d+) ended their process\);'
  } elseif ($precompileCommand) {
    Say "PSO PREBUILD: compute ($warmJobs threads de traducao)"
    $prebuildArgs = @('precompile', '--pipelines')
    if ($precompileListsFailures) { $prebuildArgs += '--list-failures' }
    $prebuildPattern = '^compute PSOs\s+(\d+) compiled, (\d+) already in library, (\d+) refused$'
  } else {
    Say "PSO PREBUILD: shader pack ($warmJobs threads)"
    $prebuildArgs = @('translate', '--cache', '--pipelines')
    $prebuildPattern = '^pipelines\s+[1-9]\d* in the pack,'
  }
  $prebuildTail = if ($coolfoxPsoWarm) { @('--jobs', $warmJobs) } else { @('--jobs', $warmJobs) + @($prebuildInputs) }
  & $ve @prebuildArgs @prebuildTail 2>&1 | Out-File -FilePath "$run\prebuild-pso.log" -Encoding UTF8
  $prebuildCode = $LASTEXITCODE
  $prebuildSummary = Select-String -Path "$run\prebuild-pso.log" -Pattern $prebuildPattern | Select-Object -Last 1
  if ($prebuildCode -ne 0 -or -not $prebuildSummary) { Say "PSO PREBUILD FALHOU (exit $prebuildCode), ver $run\prebuild-pso.log"; exit 4 }
  if ($precompileCommand) {
    $counts = $prebuildSummary.Matches[0].Groups
    $accepted = [int]$counts[1].Value + [int]$counts[2].Value
    if ($selectedPsoPaths.Count -and ($accepted -ne $selectedPsoPaths.Count -or [int]$counts[3].Value -ne 0)) {
      Say "PSO PREBUILD FALHOU: $accepted de $($selectedPsoPaths.Count) entradas aceitas, ver $run\prebuild-pso.log"
      exit 4
    }
    if ($accepted -eq 0) { Say "PSO PREBUILD FALHOU: nenhum PSO compute na biblioteca, ver $run\prebuild-pso.log"; exit 4 }
  }
  if ($coolfoxPsoWarm) {
    $unavailable = [int]$prebuildSummary.Matches[0].Groups[1].Value
    $crashed = [int]$prebuildSummary.Matches[0].Groups[2].Value
    if ($unavailable -ne 0 -or $crashed -ne 0) {
      Say "PSO PREBUILD INCOMPLETO: $unavailable sem pipeline host, $crashed processos encerrados; ver $run\prebuild-pso.log"
      exit 4
    }
  }
  Say $prebuildSummary.Line
}
if ($WarmOnly) {
  [ordered]@{
    run=$stamp; note=$Note; tree=$TreeName; commit=$commit; executable_sha256=$sha
    warm_key=$warmKey; coverage_key=$covKey; precompile=$precompiled
    translation_environment=$xlatText
    coverage=@(Get-Content -LiteralPath $covFile | Select-Object -Skip 1)
    selected_compute_pso_inputs=@($selectedPsoPaths); prebuild_summary=$prebuildSummary.Line
  } | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath "$run\warm-only.json" -Encoding UTF8
  Say "WarmOnly: cobertura e pre-compilacao registradas em $run\warm-only.json"
  exit 0
}

# H12eg: these three containers were inspected and have no recognized native code.
# Every other cache refusal blocks this candidate's manual test.
if ($TreeName -eq 'heapshadow') {
  $warmAuditPath = Join-Path $run 'warm-failures.json'
  if (-not (Test-Path -LiteralPath $warmAuditPath)) { throw 'Sem auditoria por hash do aquecimento; nao abrir heapshadow.' }
  $warmAudit = Get-Content -LiteralPath $warmAuditPath -Raw | ConvertFrom-Json
  $nonNativeContainers = @('4020190494a61497','4c5fc5c67358e92c','4fdce72a7391279e')
  $unexpectedRefusals = @($warmAudit.failures | Where-Object {
    $_.hash -notin $nonNativeContainers -or $_.category -ne 'unsupported_stage_container'
  })
  if (-not $warmAudit.complete_hash_inventory -or $unexpectedRefusals.Count) {
    throw "Aquecimento incompleto: recusas nao classificadas em $warmAuditPath; nao abrir heapshadow."
  }
}

# ---------- 4. RUN ----------
$skipFile = "$ws\skip_pipelines.txt"
$skip = @()
# skip_pipelines.txt e' evidencia das arvores play/testers; uma arvore com noSkipFile roda como o autor dela roda
# (cada skip e' imagem que deixa de ser desenhada) e so recebe o que vier em -ExtraSkip
if ((Test-Path $skipFile) -and -not $T.noSkipFile) {
  $skip = @(Get-Content $skipFile | ForEach-Object { ($_ -split '#')[0].Trim() } | Where-Object { $_ -match '^[0-9a-fA-F]{16}$' })
}
if ($ExtraSkip) { $skip += @($ExtraSkip -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '^[0-9a-fA-F]{16}$' }) }
$skip = @($skip | Select-Object -Unique)

$diagnosticNames = 'VICTORY_GPU_TIMING','VICTORY_D3D12_DRED','VICTORY_D3D12_DEBUG','VICTORY_D3D12_GBV','VICTORY_WALLS_TRACE','VICTORY_DUMP_TARGETS','VICTORY_COPY_MODE'
foreach ($v in $diagnosticNames) { Remove-Item "Env:$v" -ErrorAction SilentlyContinue }
# CoolFox escolhe os render targets a partir do modo DXGI reportado. A antiga
# flag PRESENT_1440P pertence somente a arvores legadas e nao deve vazar para
# esta base: o perfil padrao e 1920x1080, a resolucao nativa do painel.
if ($TreeName -in @('coolfox', 'coolfoxuploadpool', 'coolfoxviewturn', 'coolfoxminlod', 'coolfoxconstants', 'coolfoxwaterlight', 'coolfoxpageretry', 'coolfoxqueue', 'coolfoxaliaspin', 'coolfoxfences', 'coolfoxpageruns', 'coolfoxarenaroom', 'coolfoxrtimage', 'coolfoxrtfaults', 'coolfoxtexroom', 'coolfoxpackedpages', 'coolfoxclassblocks', 'coolfoxremapjournal', 'coolfoxrtports', 'coolfoxrel')) {
  Remove-Item Env:VICTORY_PRESENT_1440P -ErrorAction SilentlyContinue
  $env:VICTORY_DISPLAY_MODE = $DisplayMode
  $env:VICTORY_WINDOW_MAX = $DisplayMode
  # Framegen and DLSS stay out of measured runs. A manual test opts in with
  # -Env VICTORY_FRAMEGEN=1 and/or VICTORY_DLSS=1, or with F7 in the window.
  if (-not $extraEnv.Contains('VICTORY_FRAMEGEN')) { Remove-Item Env:VICTORY_FRAMEGEN -ErrorAction SilentlyContinue }
  if (-not $extraEnv.Contains('VICTORY_DLSS')) { Remove-Item Env:VICTORY_DLSS -ErrorAction SilentlyContinue }
} else {
  $env:VICTORY_PRESENT_1440P = '1'
}
$env:VICTORY_LOG = 'info'
$env:VICTORY_SKIP_PIPELINES = ($skip -join ',')
if ($Mode -eq 'diag') { $env:VICTORY_GPU_TIMING = '1'; $env:VICTORY_D3D12_DRED = '1' }
if ($DeepDiagnostics) { $env:VICTORY_D3D12_DEBUG = '1'; $env:VICTORY_WALLS_TRACE = '1' }
# A hipotese pode pedir um destes de proposito. O wipe acima e' so para uma
# run anterior nao vazar; sem repor, -Switches VICTORY_GPU_TIMING=1 nao chega
# no jogo (H12ah, 24/11).
foreach ($k in $extraEnv.Keys) { Set-Item -Path "env:$k" -Value $extraEnv[$k] }
# Enter no boot e entradas adicionais da hipotese, com ou sem foco.
$bootKeys = @(4..70 | Where-Object { $_ % 2 -eq 0 } | ForEach-Object { "$($_):Enter" })
$extraKeys = $extraEnv['VICTORY_KEYS']
if ($extraKeys) { $bootKeys += $extraKeys }
$env:VICTORY_KEYS = $bootKeys -join ','
# frames apresentados, densos na faixa onde o mundo comeca (~1030-1300 conforme o boot)
$env:VICTORY_CAPTURE = "$run\capture"
# MEDIDO em 24/11 (run 155150): com cache pre-compilado o boot roda a 26 fps e o mundo so entra no frame ~3470;
# a lista que parava em 2600 nao capturou nenhum frame do mundo. Por isso vai ate 9000.
$env:VICTORY_CAPTURE_FRAMES = (@(960..1100 | Where-Object { $_ % 5 -eq 0 }) + @(1101..3400 | Where-Object { $_ % 100 -eq 0 }) + @(3401..3700 | Where-Object { $_ % 10 -eq 0 }) + @(3701..9000 | Where-Object { $_ % 25 -eq 0 }) -join ',')
# com Enter automatico o mundo entra perto do frame 1000; os primeiros ~25 frames sao os que sobrevivem hoje
if ($DumpTargets) { $env:VICTORY_DUMP_TARGETS = '1'; $env:VICTORY_CAPTURE_FRAMES = '1006,1012,1018,1030,1060,1120' }
if ($CaptureFrames) { $env:VICTORY_CAPTURE_FRAMES = $CaptureFrames }
New-Item -ItemType Directory -Force -Path $env:VICTORY_CAPTURE | Out-Null

$effectiveEnv = [ordered]@{}
$recordedNames = @($T.env.Keys) + @($extraEnv.Keys) + @($xlatSettings | ForEach-Object Name) + $diagnosticNames + @('VICTORY_CACHE_DIR','VICTORY_SHADER_CACHE_KEY','VICTORY_PRESENT_1440P','VICTORY_DISPLAY_MODE','VICTORY_WINDOW_MAX','VICTORY_LOG','VICTORY_SKIP_PIPELINES','VICTORY_KEYS','VICTORY_CAPTURE_FRAMES')
foreach ($name in ($recordedNames | Sort-Object -Unique)) {
  $effectiveEnv[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
}
[ordered]@{
  run = $stamp
  note = $Note
  tree = $TreeName
  commit = $commit
  executable_sha256 = $sha
  warm_key = $warmKey
  precompile = $precompiled
  selected_compute_pso_inputs = @($selectedPsoPaths | ForEach-Object {
    [ordered]@{ path = $_; sha256 = (Get-FileHash -LiteralPath $_ -Algorithm SHA256 -ErrorAction Stop).Hash }
  })
  mode = $Mode
  console = $ConsoleProfile
  control_run = $ControlRun
  manual_close = [bool]$manualWindow
  max_seconds = $MaxSeconds
  stall_seconds = $StallSeconds
  environment = $effectiveEnv
} | ConvertTo-Json -Depth 4 | Set-Content -Path "$run\launch.json" -Encoding UTF8

$err = "$run\run.err"; $log = "$run\run.log"
# O jogo herda este ambiente. Um TERM de shell Unix (ex.: TERM=xterm-256color do
# terminal de uma IDE) faz o tracing do jogo emitir codigos ANSI no run.err e o
# analyze.ps1 nao parseia nada (run 20261128-192600: 22215 escapes, analise vazia,
# corridigida limpando o log; bruto preservado em run.err.ansi). NO_COLOR e o padrao
# que o tracing-subscriber respeita; TERM nao tem uso legitimo para o jogo.
if (Get-ChildItem Env:TERM -ErrorAction SilentlyContinue) {
  Say "TERM=$env:TERM do shell removido do ambiente do jogo (ANSI quebrava o analyze)"
  Remove-Item Env:TERM -ErrorAction SilentlyContinue
}
$env:NO_COLOR = '1'
$runArgs = "run `"$exe`" --execute"
if ($ConsoleProfile) { $runArgs += " --console $ConsoleProfile"; Say "perfil do console: $ConsoleProfile" }
$proc = Start-Process -FilePath $ve -WorkingDirectory $tree -ArgumentList $runArgs -RedirectStandardOutput $log -RedirectStandardError $err -PassThru -WindowStyle Normal
try { $proc.PriorityClass = 'BelowNormal' } catch {}
# deixa threads logicos fora do jogo, para o resto do PC responder (medido: o jogo ocupa 74% dos 12 threads)
$logical = [Environment]::ProcessorCount
$affinity = 'todos'
if ($ReserveThreads -gt 0 -and $ReserveThreads -lt $logical) {
  try { $proc.ProcessorAffinity = [IntPtr]([int64]((1 -shl ($logical - $ReserveThreads)) - 1)); $affinity = "$($logical - $ReserveThreads) de $logical threads" } catch { $affinity = "todos (falhou: $($_.Exception.Message))" }
}
Set-Content -Path "$ws\bootplay.pid" -Value $proc.Id
if ($TreeName -in @('nvidiafork', 'nvidiafork2', 'nvidiafork3', 'nvidiafork4', 'nvidiafork5', 'nvidiafork7', 'nvidiafork6', 'nvidiafork8', 'nvidiafork9', 'nvidiafork10', 'nvidiafork11', 'nvidiafork12', 'nvidiafork13', 'nvidiafork14', 'nvidiafork15', 'nvidiafork16', 'nvidiafork17', 'nvidiafork18', 'nvidiafork19', 'nvidiafork20', 'nvidiafork21', 'nvidiafork22', 'nvidiaforkdiag') -and $env:VICTORY_BVH_BUILDER -ne '1') {
  Say "AVISO: RT DESLIGADO nesta run do fork (VICTORY_BVH_BUILDER='$env:VICTORY_BVH_BUILDER') - o jogador quer RT sempre on; so' vale com -Note dizendo por que."
}
Say "RUN pid=$($proc.Id) arvore=$TreeName modo=$Mode skips=$($skip.Count) prioridade=BelowNormal afinidade=$affinity | pasta: $run"
if ($extraEnv.Count) { Say ("  switches da hipotese: " + (($extraEnv.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join ' ')) }
# amostrador do sistema (CPU/RAM/GPU/VRAM a cada 2 s) -> sys.csv; sai sozinho quando o processo acabar
Start-Process -FilePath powershell -WindowStyle Hidden -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$ws\sysmon.ps1`" -ProcId $($proc.Id) -Out `"$run\sys.csv`"" | Out-Null
# A faixa so e usada em benchmarks com cronometro.
if ($manualWindow) { Say 'Janela manual: feche o jogo quando terminar; sem limite de tempo.' }
elseif ($ShowNotice -and -not $NoNotice) {
  $until = (Get-Date).AddSeconds($MaxSeconds + 15).ToString('HH:mm')
  try { Start-Process -FilePath powershell -WindowStyle Hidden -ArgumentList "-NoProfile -STA -ExecutionPolicy Bypass -File `"$ws\notice.ps1`" -ProcId $($proc.Id) -Until $until" -ErrorAction Stop | Out-Null } catch {}
}

# ---------- 5. SUPERVISE ----------
$t0 = Get-Date
$fs = $null; $rd = $null
$worldAt = $null; $worldFrame = $null; $lastFps = $null; $lastFrame = 0
$verdict = ''; $stuck = ''; $present1440 = $false; $stuckSecs = 0
$manualWindowClosed = $false
while (-not $verdict) {
  Start-Sleep -Seconds 3
  if (-not $rd -and (Test-Path $err)) {
    $fs = [System.IO.File]::Open($err, 'Open', 'Read', 'ReadWrite')
    $rd = New-Object System.IO.StreamReader($fs)
  }
  if ($rd) {
    while ($null -ne ($line = $rd.ReadLine())) {
      if ($line -match ' ([\d.]+) fps, .*? (\d+) draws/frame') {
        $lastFps = Get-Date
        if ([int]$Matches[2] -ge 300) {
          if (-not $worldAt) { $worldAt = Get-Date; Say "mundo: entrou (draws/frame=$($Matches[2]))" }
        }
      }
      if ($line -match 'frame=(\d+)') { $f = [int]$Matches[1]; if ($f -gt $lastFrame) { $lastFrame = $f }; if ($worldAt -and -not $worldFrame) { $worldFrame = $f } }
      if ($line -match 'VICTORY_PRESENT_1440P: presenting') { $present1440 = $true }
      if ($line -match 'host submission still running') {
        if ($line -match 'waited_s=(\d+)') { $stuckSecs = [int]$Matches[1] }
        if ($line -match 'stuck=\{(.*?)\}') { $stuck = $Matches[1] -replace '"','' -replace '\s','' }
        # 21 s: com TdrDelay curto o Windows reseta antes e o veredito vira DEVICE_REMOVED (com DRED)
        if ($stuckSecs -ge 21) { $verdict = 'GPU_PRESA' }
      }
      if ($line -match 'device removed|DEVICE_HUNG|DEVICE_REMOVED') { $verdict = 'DEVICE_REMOVED' }
      if ($line -match 'unhandled exception (0x[0-9a-f]+) at \S+\+(0x[0-9a-f]+)') { $verdict = "TITULO_ENCERROU $($Matches[1])@+$($Matches[2])" }
      if ($line -match 'window closed') {
        if ($manualWindow) { $manualWindowClosed = $true }
        elseif (-not $verdict) { $verdict = 'JANELA_FECHADA' }
      }
    }
  }
  $alive = Get-Process -Id $proc.Id -ErrorAction SilentlyContinue
  if (-not $verdict) {
    if (-not $alive) { $verdict = if ($manualWindowClosed) { 'ENCERRADA_MANUAL' } else { 'PROCESSO_SAIU' } }
    elseif ($worldAt -and $lastFps -and ((Get-Date) - $lastFps).TotalSeconds -ge $StallSeconds) { $verdict = "TRAVOU_SEM_PRESENT_${StallSeconds}s" }
    elseif (-not $manualWindow -and ((Get-Date) - $t0).TotalSeconds -ge $MaxSeconds) { $verdict = 'TEMPO_ESGOTADO_VIVO' }
  }
}
$runEndedAt = Get-Date
if ($verdict -eq 'DEVICE_REMOVED') { Start-Sleep -Seconds 4 }   # deixa o relatorio DRED terminar de ser escrito
if ($rd) { $rd.Close() }
# nunca deixar zumbi: so encerra se o pid ainda for o nosso exe, e CONFERE se morreu.
# Um processo preso numa espera da GPU nao morre ate o driver ser resetado (TdrDelay).
$procState = 'ja tinha saido'
$p = Get-CimInstance Win32_Process -Filter "ProcessId=$($proc.Id)" -ErrorAction SilentlyContinue
if ($p -and $p.ExecutablePath -eq $ve) {
  $naturalExit = $false
  if ($verdict -eq 'TEMPO_ESGOTADO_VIVO') {
    try {
      $proc.Refresh()
      if ($proc.CloseMainWindow()) { $naturalExit = $proc.WaitForExit(4000) }
    } catch { }
  }
  if (-not $naturalExit) {
    $p = Get-CimInstance Win32_Process -Filter "ProcessId=$($proc.Id)" -ErrorAction SilentlyContinue
    if ($p -and $p.ExecutablePath -eq $ve) { Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue }
  }
  $gone = $naturalExit
  for ($n = 0; -not $gone -and $n -lt 10; $n++) { Start-Sleep -Seconds 1; $gone = -not (Get-Process -Id $proc.Id -ErrorAction SilentlyContinue) }
  if ($gone) { $procState = if ($naturalExit) { 'janela fechada e saida conferida' } else { 'encerrado e conferido' } }
  else {
    $tdr = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' -ErrorAction SilentlyContinue).TdrDelay
    $procState = "AINDA VIVO apos kill (preso na GPU; so sai quando o Windows resetar o driver, TdrDelay=${tdr}s)"
  }
}
Say "processo: $procState"

# ---------- 6. REPORT ----------
$worldSecs = if ($worldAt) { [math]::Round(($runEndedAt - $worldAt).TotalSeconds) } else { 0 }
$untr = (Select-String -Path $err -Pattern 'shader does not translate' -ErrorAction SilentlyContinue | Measure-Object).Count
$captures = @(Get-ChildItem "$run\capture" -Filter '*.png' -ErrorAction SilentlyContinue)
$lastCapture = ($captures | ForEach-Object { if ($_.BaseName -match '^frame-(\d+)$') { [int]$Matches[1] } } | Measure-Object -Maximum).Maximum
if ($null -ne $lastCapture) { $lastFrame = [Math]::Max($lastFrame, $lastCapture) }
$conclusive = if ($verdict -eq 'JANELA_FECHADA') { "  => INCONCLUSIVA: a janela recebeu comando de fechar (X / Alt+F4) aos $worldSecs s de mundo" } else { '' }
$summary = @(
  "run:            $stamp  arvore=$TreeName  modo=$Mode  exe=$sha12  commit=$commit  tdr=${tdrDelay}s  afinidade=$affinity",
  "hipotese:       $Note",
  "switches:       $((($extraEnv.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join ' '))",
  "pre-compilacao: $precompiled",
  "perfil console: $(if ($ConsoleProfile) { $ConsoleProfile } else { 'auto' })",
  "janela:         $(if ($manualWindow) { 'fechamento manual' } else { "limite de ${MaxSeconds}s" })",
  "veredito:       $verdict$conclusive",
  "mundo:          entrou=$([bool]$worldAt)  frame_entrada=$worldFrame  ultimo_frame_observado=$lastFrame  segundos_no_mundo=$worldSecs",
  "present 1440p:  $present1440",
  "falhas no log:  $untr ocorrencias de 'shader does not translate' durante o jogo (cobertura offline na pre-compilacao)",
  "skips usados:   $($skip -join ',')",
  "gpu presa:      ${stuckSecs}s  pipelines=[$stuck]",
  "processo:       $procState",
  "capturas:       $($captures.Count) em $run\capture"
)
if ($stuck) { Add-Content -Path "$ws\runs\suspects.txt" -Value ("$stamp  exe=$sha12  $stuck") -Encoding UTF8 }
$summary | Set-Content -Path "$run\summary.txt" -Encoding UTF8
$hist = "$ws\runs\history.csv"
# analise do log: tempo por frame, draws descartados por motivo, sistema
$a = & "$ws\analyze.ps1" -Run $run
if (Test-Path -LiteralPath "$run\shader-evidence.json") {
  $named = & python "$ws\tools\scene_shaders.py" "$game\shaders.rpf" $run "$state\shader-pack-names.json"
  if ($LASTEXITCODE -eq 0 -and $named) { $summary += "shaders em cena: $named (scene-shaders.csv)" }
  else { $summary += 'shaders em cena: mapeamento de nomes indisponivel; ver shader-evidence.json' }
}
$ic = [System.Globalization.CultureInfo]::InvariantCulture
$med = $a.fps.ToString('0.0', $ic)
$summary += [string]::Format($ic, 'fps no mundo:   mediana={0}  amostras={1}  min={2}  max={3}', $med,$a.fps_count,$a.fps_min,$a.fps_max)
if ($null -ne $a.cache_hits) {
  $phase = if ($a.cache_sample_in_world) { 'apos entrar no mundo' } else { 'antes da primeira amostra do mundo' }
  $summary += "cache em jogo:  $($a.cache_hits) servidos, $($a.cache_misses) traduzidos ($phase)"
  if ($a.cache_misses -gt 0) { $summary += 'cache em jogo:  amostra com compilacao de shaders; repetir antes de comparar FPS' }
} else { $summary += 'cache em jogo:  sem contador no log' }
if ($a.draws -gt 0) { $summary += "PSOs em fila:   pico=$($a.making_max) ultima_amostra=$($a.making)" }
$summary | Set-Content -Path "$run\summary.txt" -Encoding UTF8
if (-not (Test-Path $hist)) { 'run,modo,exe,veredito,frame_entrada,ultimo_frame,seg_mundo,fps_mediana,present1440,nao_traduzem,skips,gpu_presa_s,nota,commit,arvore,draws,descartados,copias_ms,gpu_ms,volta_ms' | Set-Content $hist -Encoding UTF8 }
([string]::Format($ic, '{0},{1},{2},{3},{4},{5},{6},{7},{8},{9},{10},{11},{12},{13},{14},{15},{16},{17:F0},{18:F0},{19:F0}', $stamp,$Mode,$sha12,$verdict,$worldFrame,$lastFrame,$worldSecs,$med,$present1440,$untr,$skip.Count,$stuckSecs,($Note -replace ',',';'),$commit,$TreeName,$a.draws,$a.dropped,$a.copies_ms,$a.gpu_ms,$a.back_ms)) | Add-Content $hist -Encoding UTF8
Write-Output ''
$summary
Write-Output ''
Get-Content "$run\analysis.txt"
# docs\STATE.md e' sempre regenerado a partir dos fatos (historico, arvore, registro)
if (Test-Path "$ws\state.ps1") { & "$ws\state.ps1" | Out-Null; Say "docs\STATE.md atualizado" }

