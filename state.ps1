# state.ps1 - gera docs\STATE.md a partir dos FATOS (git, exe, registro, historico de runs) e
# copia AGENTS.md para a regra do Cursor. Chamado pelo pipeline.ps1 ao fim de cada run.
# Nao editar docs\STATE.md nem o .mdc a mao.
$ErrorActionPreference = 'Continue'
$ws   = 'D:\VIctoryWorkspace'
$docs = "$ws\docs"
$st   = "$ws\runs\state"
New-Item -ItemType Directory -Force -Path $docs | Out-Null
$trees = [ordered]@{
  play    = @{ dir = "$ws\wt-wave64";  exe = "$ws\target-play\diag\victory.exe";    what = 'main + wave64 EMULATE (bittertea) + nossos patches' }
  testers = @{ dir = "$ws\wt-testers"; exe = "$ws\target-testers\diag\victory.exe"; what = 'branch fps-testers: r4tedx/integration/testers + nossos commits de FPS e pre-compilacao' }
  cand    = @{ dir = "$ws\wt-cand";    exe = "$ws\target-cand\diag\victory.exe";    what = 'branch fps-merged: fps-testers + r4tedx/testers/indirect-wave-dispatch (H11: o jogo encerra aos 3-9 s de mundo)' }
  fx      = @{ dir = "$ws\wt-fx";      exe = "$ws\target-fx\diag\victory.exe";      what = 'branch fx-main: fork fxceless/victory-fork (main + ~37 mil linhas; README dele: prologo com textura e sol, 2,5-4 fps numa RTX 4070)' }
  fxnew   = @{ dir = "$ws\wt-fxnew";   exe = "$ws\target-fxnew\diag\victory.exe";   what = 'candidata fxceless/victory-fork atualizada em 25/11, com cache proprio' }
  fxnext  = @{ dir = "$ws\wt-fxnext";  exe = "$ws\target-fxnext\diag\victory.exe";  what = 'fxceless f85101b6: fila de copia e submissao assincrona, com cache proprio' }
  perf    = @{ dir = "$ws\wt-perf";    exe = "$ws\target-perf\diag\victory.exe";    what = 'victory-perf 97c3aa24: escala de render e ajustes nos indirects, com cache proprio' }
  perfquad = @{ dir = "$ws\wt-perf-quad"; exe = "$ws\target-perf-quad\diag\victory.exe"; what = 'referencia perf com leitura de pixels auxiliares nas bordas, com cache proprio' }
  perfwave = @{ dir = "$ws\wt-perf-wave"; exe = "$ws\target-perf-wave\diag\victory.exe"; what = 'perf-wave-mask-probe com restauracao de mascaras wave64 e cache proprio' }
  perfwater = @{ dir = "$ws\wt-perf-firstlane"; exe = "$ws\target-perf-firstlane\diag\victory.exe"; what = 'perf-water-wide-probe com selecao do fallback Wave32 por hash e cache proprio' }
  perfdiag = @{ dir = "$ws\wt-perf-shader-report"; exe = "$ws\target-perf-shader-report\diag\victory.exe"; what = 'perfwater com recusas por hash e diagnostico de upload de texturas' }
  perfsampler = @{ dir = "$ws\wt-perf-sampler-choice"; exe = "$ws\target-perf-sampler-choice\diag\victory.exe"; what = 'perfdiag com escolha de sampler estatico pelo fluxo de controle' }
  rtxworker = @{ dir = "$ws\wt-rtx-worker"; exe = "$ws\target-rtx-worker\diag\victory.exe"; what = 'fxceless com upload em thread propria, fontes dos materiais de pele e leitura FSSM' }
  coolfox = @{ dir = "$ws\wt-coolfox-rtx"; exe = "$ws\target-coolfox-rtx\diag\victory.exe"; what = 'cool_fox f4b48ad7: perfil de residencia RTX do codec-d' }
  r4cool = @{ dir = "$ws\wt-r4cool"; exe = "$ws\target-r4cool\diag\victory.exe"; what = 'candidata isolada r4tedx/cool/play-2: traducoes wave32 e sombras; sem promocao visual' }
  heapshadow = @{ dir = "$ws\wt-heapshadow"; exe = "$ws\target-heapshadow\diag\victory.exe"; what = 'candidata aaad9ce5: enderecos de views escolhidas dinamicamente, somente sondas offline' }
  fx854 = @{ dir = "$ws\wt-fx-pr854"; exe = "$ws\target-fx-pr854\diag\victory.exe"; what = 'fxceless PR 854: Wave64 em pares sobre Wave32 NVIDIA' }
  perftext = @{ dir = "$ws\wt-perf-water-fssm"; exe = "$ws\target-perf-water-fssm\diag\victory.exe"; what = 'perfbuoy com leitura de FSSM descomprimido' }
  perfbuoy = @{ dir = "$ws\wt-perf-water-readback"; exe = "$ws\target-perf-water-readback\diag\victory.exe"; what = 'perfmaterials com readback e layout XOR dos mapas de altura da agua' }
  perfface = @{ dir = "$ws\wt-perf-face-readback"; exe = "$ws\target-perf-face-readback\diag\victory.exe"; what = 'perfmaterials com amostra do buffer de animacao facial depois do dispatch' }
  perfmaterials = @{ dir = "$ws\wt-perf-sampler-pops"; exe = "$ws\target-perf-sampler-pops\diag\victory.exe"; what = 'perfsampler com acessos de pixel ordenados (POPS) para materiais de roupa' }
  r4play  = @{ dir = "$ws\wt-r4play";  exe = "$ws\target-r4play\diag\victory.exe";  what = 'candidata r4tedx/integration/play, com prebuild de PSOs e cache proprio' }
}
$md = New-Object System.Collections.Generic.List[string]
function Add($s) { $md.Add([string]$s) }

Add "# STATE: estado atual do port (gerado)"
Add ""
Add "Gerado por ``state.ps1`` em $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss'). **Nao editar a mao**: rode ``state.ps1``."
Add "Decisoes e proximos passos: ``docs\HIPOTESES.md``. O que falta trazer dos repositorios: ``docs\UPSTREAM.md``."
Add ""

# ---- arvores, exes, cache, cobertura ----
Add "## Arvores (``pipeline.ps1 -Tree <nome>``)"
Add ""
Add "| arvore | o que e' | HEAD | pendencias | exe (sha256) | cache aquecido | programas emitidos offline | ultimo aquecimento (em cache / tentados) |"
Add "|---|---|---|---|---|---|---|---|"
foreach ($n in $trees.Keys) {
  $t = $trees[$n]
  if (-not (Test-Path $t.dir)) { continue }
  $head = git -C $t.dir log -1 --format='%h %s' 2>$null
  if ($head.Length -gt 70) { $head = $head.Substring(0,70) + '...' }
  $dirty = @(git -C $t.dir status --porcelain 2>$null).Count
  $sha = ''; $warm = 'sem exe'
  if (Test-Path $t.exe) {
    $sha = (Get-FileHash $t.exe -Algorithm SHA256).Hash.ToLower()
    $wf = "$st\warmed-$n.txt"
    $w = if (Test-Path $wf) { ((Get-Content $wf -Raw).Trim() -split ' ')[0] } elseif ($n -eq 'play' -and (Test-Path "$st\warmed.txt")) { (Get-Content "$st\warmed.txt" -Raw).Trim() } else { '' }
    $warm = if ($w -eq $sha) { 'sim' } elseif ($w -like 'src-*') { "chave estavel ``$w`` (conferida pelo pipeline a cada run)" } else { 'NAO (reaquece na proxima run)' }
    $sha = $sha.Substring(0,12)
  }
  $cov = '-'
  $cf = "$st\coverage-$n.txt"
  if (Test-Path $cf) {
    $e = 0; $tot = 0
    Get-Content $cf | ForEach-Object { if ($_ -match '(\d+) emitted of (\d+)') { $e += [int]$Matches[1]; $tot += [int]$Matches[2] } }
    if ($tot) { $cov = "$e de $tot" }
  }
  $stock = '-'
  $pf = "$st\precompiled-$n.txt"
  if (Test-Path $pf) {
    $census = ((Get-Content -LiteralPath $pf -Raw) -split ' \| ',2)[1]
    if ($census -match '^shaders\s+(\d+) translated, (\d+) already cached, (\d+) failed') {
      $ready = [int]$Matches[1] + [int]$Matches[2]
      $stock = "$ready / $($ready + [int]$Matches[3])"
    } elseif ($census -match '^all hashes asked, (\d+) found: (\d+) translated now, (\d+) in the cache already') {
      $stock = "$([int]$Matches[2] + [int]$Matches[3]) / $($Matches[1])"
    } elseif ($census -match '^containers\s+(\d+) in .*?: (\d+) already cached, (\d+) translated') {
      $stock = "$([int]$Matches[2] + [int]$Matches[3]) / $($Matches[1])"
    } elseif ($census -match '^(\d+) of (\d+) in the cache') {
      $stock = "$($Matches[1]) / $($Matches[2])"
    }
  }
  Add "| ``$n`` | $($t.what) | ``$head`` | $dirty | ``$sha`` | $warm | $cov | $stock |"
}
Add ""
foreach ($n in $trees.Keys) {
  $cf = "$st\coverage-$n.txt"
  if (Test-Path $cf) {
    Add "<details><summary>Cobertura offline de <code>$n</code>: por estagio e por motivo de recusa</summary>"
    Add ""
    Add '```'
    Get-Content $cf | Select-Object -First 22 | ForEach-Object { Add $_ }
    Add '```'
    Add "</details>"
    Add ""
  }
}

# ---- TDR ----
$k = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' -ErrorAction SilentlyContinue
$boot = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
$setAt = if (Test-Path "$ws\tdr10.log") { (Get-Item "$ws\tdr10.log").LastWriteTime } else { $null }
Add "## TDR (quanto o PC congela se a GPU prender)"
Add ""
Add "- Registro: TdrLevel=$($k.TdrLevel) TdrDelay=$($k.TdrDelay) TdrDdiDelay=$($k.TdrDdiDelay)"
if ($setAt) { Add "- Alterado em $($setAt.ToString('dd/MM HH:mm:ss')); ultimo boot $($boot.ToString('dd/MM HH:mm:ss')); valendo: $(if ($boot -gt $setAt) { 'SIM' } else { 'NAO, falta reiniciar' })" }
Add ""

# ---- runs ----
$hist = "$ws\runs\history.csv"
Add "## Ultimas runs (``runs\history.csv``)"
Add ""
if (Test-Path $hist) {
  $rows = @(Import-Csv $hist)
  Add "| run | arvore | modo | commit | veredito | seg no mundo | fps | draws feitos | descartados | copias ms | nao traduzem | hipotese |"
  Add "|---|---|---|---|---|---|---|---|---|---|---|---|"
  $rows | Select-Object -Last 14 | ForEach-Object {
    $n = [string]$_.nota; if ($n.Length -gt 120) { $n = $n.Substring(0,120) + '...' }
    $tr = if ($_.arvore) { $_.arvore } else { 'play' }
    Add "| $($_.run) | $tr | $($_.modo) | $($_.commit) | **$($_.veredito)** | $($_.seg_mundo) | $($_.fps_mediana) | $($_.draws) | $($_.descartados) | $($_.copias_ms) | $($_.nao_traduzem) | $($n.Replace('|','/')) |"
  }
  Add ""
  $alive = @($rows | Where-Object { $_.veredito -eq 'TEMPO_ESGOTADO_VIVO' })
  $best = $rows | Sort-Object { [int]$_.seg_mundo } -Descending | Select-Object -First 1
  Add "- Total de runs: $($rows.Count) | sobreviveram ate o limite de tempo: $($alive.Count) | maior tempo no mundo: $($best.seg_mundo) s (run $($best.run), arvore $($best.arvore), $($best.veredito))"
} else { Add "(sem runs)" }
Add ""

# ---- ultima run em detalhe ----
$last = Get-ChildItem "$ws\runs" -Directory | Where-Object { $_.Name -match '^\d{8}-\d{6}$' -and (Test-Path "$($_.FullName)\summary.txt") } | Sort-Object Name -Descending | Select-Object -First 1
if ($last) {
  Add "## Ultima run: $($last.Name)"
  Add ""
  Add '```'
  Get-Content "$($last.FullName)\summary.txt" | ForEach-Object { Add $_ }
  Add '```'
  Add ""
  if (Test-Path "$($last.FullName)\analysis.txt") {
    Add '```'
    Get-Content "$($last.FullName)\analysis.txt" | ForEach-Object { Add $_ }
    Add '```'
    Add ""
  }
}

# ---- skips e suspeitos ----
Add "## Pipelines pulados em toda run (``skip_pipelines.txt``): cada linha e' imagem que deixa de ser desenhada"
Add ""
Add '```'
if (Test-Path "$ws\skip_pipelines.txt") { Get-Content "$ws\skip_pipelines.txt" | Where-Object { $_ -match '^[0-9a-fA-F]{16}' } | ForEach-Object { Add $_ } }
Add '```'
Add ""
if (Test-Path "$ws\runs\suspects.txt") {
  Add "## Suspeitos de prender a GPU (``runs\suspects.txt``, ultimos 5)"
  Add ""
  Add '```'
  Get-Content "$ws\runs\suspects.txt" -Tail 5 | ForEach-Object { Add $_ }
  Add '```'
  Add ""
}
Add '## Auditorias offline de shaders (sem execucao do jogo)'
Add ''
if (Test-Path "$ws\runs\state\translation-only.lock") {
  Add '**Jogo bloqueado por pedido expresso: concluir a validacao antes de abrir.**'
  Add ''
}
$probeRuns = Get-ChildItem "$ws\runs" -Directory | Where-Object Name -match '^\d{8}-\d{6}$' | Sort-Object Name -Descending
$probeCount = 0
foreach ($probeRun in $probeRuns) {
  $probePath = Join-Path $probeRun.FullName 'shader-probe.json'
  if (-not (Test-Path $probePath)) { continue }
  $probe = Get-Content $probePath -Raw | ConvertFrom-Json
  $probeScope = if ($probe.scope) { $probe.scope } else { 'selected-containers (formato anterior)' }
  Add "- Run $($probe.run), arvore $($probe.tree), commit $($probe.commit), escopo $probeScope. Exit $($probe.exit_code) nao prova cobertura completa."
  foreach ($line in $probe.summary) { Add "  - $line" }
  $probeCount++
  if ($probeCount -ge 4) { break }
}
Add ''
$md | Set-Content -Path "$docs\STATE.md" -Encoding UTF8

# ---- AGENTS.md -> regra alwaysApply do Cursor (fonte unica: AGENTS.md) ----
$agents = "$ws\AGENTS.md"
$mdc = 'C:\cyberhunt\.cursor\rules\victory-gta6.mdc'
if ((Test-Path $agents) -and (Test-Path (Split-Path $mdc))) {
  $front = @('---', 'description: Regras de trabalho para o port GTA VI via VIctory em D:\VIctoryWorkspace (RTX 5070 Ti). Gerado de D:\VIctoryWorkspace\AGENTS.md por state.ps1; editar la.', 'alwaysApply: true', '---', '')
  # sem BOM: um BOM antes do '---' quebra o cabecalho da regra
  [System.IO.File]::WriteAllLines($mdc, [string[]]($front + (Get-Content $agents -Encoding UTF8)), (New-Object System.Text.UTF8Encoding($false)))
}
Write-Output "$docs\STATE.md"
