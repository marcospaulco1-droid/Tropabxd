# analyze.ps1 - le o log de uma run e escreve runs\<run>\analysis.txt com o que explica FPS e imagem:
#   - para onde vai o tempo de cada frame no mundo (copias na CPU, GPU, copia de volta)
#   - quantos draws por frame sao descartados, e POR QUAL MOTIVO (junta o hash com o motivo do tradutor)
#   - o que o sistema fazia (CPU, RAM, GPU, VRAM) se houver sys.csv
# Uso:  .\analyze.ps1 -Run D:\VIctoryWorkspace\runs\20261124-143357      (devolve um objeto com os numeros)
param([Parameter(Mandatory)][string]$Run)
$ErrorActionPreference = 'Continue'
$inv = [Globalization.CultureInfo]::InvariantCulture
function Num($s) { [double]::Parse($s, $inv) }
function Med($a) {
  $s = @($a | Sort-Object)
  if (-not $s.Count) { return 0 }
  $lo = [int][Math]::Floor(($s.Count - 1) / 2)
  $hi = [int][Math]::Floor($s.Count / 2)
  ($s[$lo] + $s[$hi]) / 2
}
$err = Join-Path $Run 'run.err'
$out = New-Object System.Collections.Generic.List[string]
$res = [ordered]@{ fps=0; fps_count=0; fps_min=0; fps_max=0; ms=0; copies_ms=0; textures_ms=0; gpu_ms=0; back_ms=0; draws=0; dropped=0; making=0; making_max=0; cache_hits=$null; cache_misses=$null; cache_sample_in_world=$false; top='' }
if (-not (Test-Path $err)) { 'sem run.err' | Set-Content (Join-Path $Run 'analysis.txt'); return [pscustomobject]$res }
# O redirecionamento pode manter o handle aberto após a saída do jogo.
$logStream = [System.IO.File]::Open($err, 'Open', 'Read', 'ReadWrite')
if (-not $logStream) { throw "Nao foi possivel abrir $err" }
$logReader = [System.IO.StreamReader]::new($logStream)
try { $lines = $logReader.ReadToEnd() -split '\r?\n' }
finally { $logReader.Dispose() }

# ---- motivo de cada shader que nao traduz ----
$why = @{}
$hostRefusals = @{}
$firstBinds = @{}
$descriptorFailures = New-Object System.Collections.Generic.List[object]
foreach ($x in $lines) {
  if ($x -match 'no free dynamic descriptor slots: a table is not made') {
    $fields = @{}
    foreach ($field in [regex]::Matches($x, '\b(n|failures|free|longest_free|capacity|cursor)=(\d+)')) {
      $fields[$field.Groups[1].Value] = [long]$field.Groups[2].Value
    }
    if ($fields.ContainsKey('capacity') -and $fields.ContainsKey('longest_free') -and $fields.ContainsKey('free') -and $fields.ContainsKey('n')) {
      $kind = if ($fields.free -lt $fields.n) { 'capacidade' } elseif ($fields.longest_free -lt $fields.n) { 'fragmentacao' } else { 'inconsistencia da busca' }
      $descriptorFailures.Add([pscustomobject]@{ kind=$kind; asked=$fields.n; free=$fields.free; longest=$fields.longest_free; capacity=$fields.capacity })
    }
  }
  if ($x -match 'shader does not translate.*hash=([0-9a-f]{16}) error=(.+)$') {
    $h = $Matches[1]; $e = $Matches[2]
    if ($e -match 'code at 0x[0-9a-f]+: (.+?) (is|are) not supported') { $why[$h] = $Matches[1] }
    else { $why[$h] = $e.Substring(0, [Math]::Min(80, $e.Length)) }
  }
  elseif ($x -match 'host pipeline refused error=(.+?) shaders=\[([^\]]+)\]') {
    $hostRefusals[$Matches[2]] = $Matches[1]
  }
  elseif ($x -match 'first bind pipeline=\S+ frame=(\d+) stage="([^"]+)" size=\d+ hash=([a-f0-9]{16})') {
    $shaderId = "$($Matches[2]) $($Matches[3])"
    if (-not $firstBinds.ContainsKey($shaderId)) { $firstBinds[$shaderId] = [int]$Matches[1] }
  }
}
$skips = @{}
$sum = Join-Path $Run 'summary.txt'
if (Test-Path $sum) { (Get-Content $sum | Where-Object { $_ -match '^skips usados:' }) -split '[\s,]+' | Where-Object { $_ -match '^[0-9a-f]{16}$' } | ForEach-Object { $skips[$_] = 1 } }

# ---- linhas de fps e blocos de descarte ----
$rows = New-Object System.Collections.Generic.List[object]
$drop = @{}; $blocks = 0; $inWorld = $false; $copystat = ''; $copytime = ''; $cacheHits = $null; $cacheMiss = 0
$lowDrawStart = $null
$longestLowDraw = $null
$snapMs = New-Object System.Collections.Generic.List[double]; $snapMb = New-Object System.Collections.Generic.List[double]
$backMs = New-Object System.Collections.Generic.List[double]; $backMb = New-Object System.Collections.Generic.List[double]
$flushMs = New-Object System.Collections.Generic.List[double]
$textureLockMs = New-Object System.Collections.Generic.List[double]
$relayLandings = New-Object System.Collections.Generic.List[double]
$relayFenceWaitMs = New-Object System.Collections.Generic.List[double]
$relayFetchMs = New-Object System.Collections.Generic.List[double]
$copyQueueJobs = New-Object System.Collections.Generic.List[double]
$copyQueueWaitMs = New-Object System.Collections.Generic.List[double]
$indirectClamps = New-Object System.Collections.Generic.List[double]
$settleWaitMs = [ordered]@{}
$descriptorTables = New-Object System.Collections.Generic.List[double]
$descriptorRefusals = New-Object System.Collections.Generic.List[double]
$pipelineWaitMs = New-Object System.Collections.Generic.List[double]
$sharedBufferCopies = 0
$joinedRelayRegions = New-Object System.Collections.Generic.List[double]
$refreshGapMb = New-Object System.Collections.Generic.List[double]
$cardHashPasses = New-Object System.Collections.Generic.List[double]
$cardHashPieces = New-Object System.Collections.Generic.List[double]
$cardComparePasses = New-Object System.Collections.Generic.List[double]
$textureQueue = New-Object System.Collections.Generic.List[object]
$textureStaging = New-Object System.Collections.Generic.List[object]
$textureDeferred = New-Object System.Collections.Generic.List[double]
$textureRemapDeferred = New-Object System.Collections.Generic.List[double]
foreach ($x in $lines) {
  if ($x -match '^(\S+)\s+INFO victory_gpu::host: ([\d.]+) fps, ([\d.]+) ms/frame') {
    $stamp = $Matches[1]
    $r = [ordered]@{ t=$stamp.Substring(11,8); stamp=$stamp; fps=(Num $Matches[2]); ms=(Num $Matches[3]); prep=0; copies=0; copies_mb=0; tex=0; gpu=0; back=0; draws=0; dropped=0; making=$null; heap_ms=$null }
    if ($x -match '\(([\d.]+) preparing')            { $r.prep = Num $Matches[1] }
    if ($x -match 'copies ([\d.]+) ms ([\d.]+) MB')  { $r.copies = Num $Matches[1]; $r.copies_mb = Num $Matches[2] }
    if ($x -match 'textures ([\d.]+) ms')            { $r.tex = Num $Matches[1] }
    if ($x -match '([\d.]+) on the\s+GPU')           { $r.gpu = Num $Matches[1] }
    if ($x -match '([\d.]+) copying back')           { $r.back = Num $Matches[1] }
    if ($x -match '(\d+) draws/frame')               { $r.draws = [int]$Matches[1] }
    if ($x -match 'dropped (\d+) without')           { $r.dropped = [int]$Matches[1] }
    if ($x -match '\((\d+) being made\)')            { $r.making = [int]$Matches[1] }
    if ($x -match 'heap buffers [\d.]+ passes ([\d.]+) ms') { $r.heap_ms = Num $Matches[1] }
    $inWorld = ($r.draws -ge 300)
    if ($inWorld) {
      $rows.Add([pscustomobject]$r)
      $blocks++
      $lowDrawStart = $null
    } elseif ($blocks) {
      $sampleAt = [DateTimeOffset]::Parse($stamp, $inv)
      if ($null -eq $lowDrawStart) { $lowDrawStart = $sampleAt }
      $span = ($sampleAt - $lowDrawStart).TotalSeconds
      if ($span -ge 10 -and ($null -eq $longestLowDraw -or $span -gt $longestLowDraw.seconds)) {
        $longestLowDraw = @{ start=$lowDrawStart; end=$sampleAt; seconds=$span; fps=$r.fps; draws=$r.draws }
      }
    }
  }
  elseif ($inWorld -and $x -match 'dropped ([\d.]+)/frame without a host pipeline: (.+)$') {
    $n = Num $Matches[1]; $k = $Matches[2]
    if ($k -match '^skipped shader') { $k = 'pulado por nos (skip_pipelines.txt / -ExtraSkip)' }
    elseif ($k -match '^(\w+) ([0-9a-f]{16})$') {
      $h = $Matches[2]
      if ($skips[$h]) { $k = 'pulado por nos (skip_pipelines.txt / -ExtraSkip)' }
      elseif ($why[$h]) { $k = $why[$h] }
      else { $k = "sem motivo no log ($($Matches[1]))" }
    }
    $drop[$k] = [double]$drop[$k] + $n
  }
  elseif ($x -match 'victory_gpu::copystat: copies per frame: (.+)$') { $copystat = $Matches[1] }
  elseif ($x -match 'victory_gpu::copystat: copy time per frame: (.+)$') {
    $copytime = $Matches[1]
    if ($inWorld) {
      if ($x -match 'snapshots ([\d.]+) ms ([\d.]+) MB') { $snapMs.Add((Num $Matches[1])); $snapMb.Add((Num $Matches[2])) }
      if ($x -match 'copy-back (\d+) ranges ([\d.]+) MB compared ([\d.]+) ms') { $backMb.Add((Num $Matches[2])); $backMs.Add((Num $Matches[3])) }
      if ($x -match 'flushed refreshes ([\d.]+) ms') { $flushMs.Add((Num $Matches[1])) }
    }
  }
  elseif ($x -match 'shaders from the cache and translated so far hits=(\d+) misses=(\d+)') {
    $cacheHits = [int]$Matches[1]; $cacheMiss = [int]$Matches[2]
    $res.cache_sample_in_world = $blocks -gt 0
  }
  elseif ($inWorld -and $x -match 'texture refreshes per frame.*?([\d.]+) ms waiting for title memory to hold still') {
    $textureLockMs.Add((Num $Matches[1]))
  }
  elseif ($inWorld -and $x -match 'the relay per frame .*? in ([\d.]+) landings .*? waited ([\d.]+) ms for the card with nothing to land and ([\d.]+) ms for fetches of card copies') {
    $relayLandings.Add((Num $Matches[1]))
    $relayFenceWaitMs.Add((Num $Matches[2]))
    $relayFetchMs.Add((Num $Matches[3]))
  }
  elseif ($inWorld -and $x -match 'the copy queues per frame .*? fetches of what shaders wrote: ([\d.]+) jobs, .*? our threads stood ([\d.]+) ms waiting for them') {
    $copyQueueJobs.Add((Num $Matches[1]))
    $copyQueueWaitMs.Add((Num $Matches[2]))
  }
  elseif ($inWorld -and $x -match 'waits for every earlier shader write, per frame: .*?; ([\d.]+) indirect commands bounded') {
    $indirectClamps.Add((Num $Matches[1]))
  }
  elseif ($inWorld -and $x -match 'victory_gpu::copystat: recording per frame') {
    if ($x -match '([\d.]+) ms waiting for pipelines') { $pipelineWaitMs.Add((Num $Matches[1])) }
    if ($x -match 'dynamic slots: ([\d.]+) tables asked, ([\d.]+) refused') {
      $descriptorTables.Add((Num $Matches[1]))
      $descriptorRefusals.Add((Num $Matches[2]))
    }
  }
  elseif ($x -match 'registered buffer copies reused for identical ranges shared=(\d+)') {
    $sharedBufferCopies += [long]$Matches[1]
  }
  elseif ($inWorld -and $x -match 'relay fetch regions joined saved=\d+ per_frame=([\d.]+)') {
    $joinedRelayRegions.Add((Num $Matches[1]))
  }
  elseif ($inWorld -and $x -match 'refresh batches left large gaps outside their requested ranges gap_mb_per_frame=([\d.]+)') {
    $refreshGapMb.Add((Num $Matches[1]))
  }
  elseif ($inWorld -and $x -match 'our passes over copies in the card.s memory per frame: ([\d.]+) hash passes over ([\d.]+) pieces.*?, ([\d.]+) compare passes') {
    $cardHashPasses.Add((Num $Matches[1]))
    $cardHashPieces.Add((Num $Matches[2]))
    $cardComparePasses.Add((Num $Matches[3]))
  }
  elseif ($inWorld -and $x -match 'texture staging per frame: ([\d.]+) mip levels gained, ([\d.]+) lost in ([\d.]+) detiles; ([\d.]+) partial refreshes deferred by retry interval') {
    $textureStaging.Add([pscustomobject]@{ stamp=$r.stamp; gained=(Num $Matches[1]); lost=(Num $Matches[2]); loss_events=(Num $Matches[3]); deferred=(Num $Matches[4]) })
  }
  elseif ($inWorld -and $x -match 'textures picked by index, the queue: (\d+) slots, (\d+) of them due \(the oldest written (\d+) frames ago\), (\d+) waiting for their memory, (\d+) uploaded in part') {
    $textureQueue.Add([pscustomobject]@{ stamp=$r.stamp; fps=$r.fps; ms=$r.ms; texture_ms=$r.tex; draws=$r.draws; pending_pso=$r.making; slots=[int]$Matches[1]; due=[int]$Matches[2]; oldest_frames=[int]$Matches[3]; memory=[int]$Matches[4]; partial=[int]$Matches[5] })
  }
  elseif ($inWorld -and $x -match 'texture refreshes that did not wait .*?([\d.]+) left for the next refresh') {
    $textureDeferred.Add((Num $Matches[1]))
  }
  elseif ($inWorld -and $x -match 'texture refreshes deferred during title memory remapping per frame .*?: ([\d.]+)') {
    $textureRemapDeferred.Add((Num $Matches[1]))
  }
  elseif ($inWorld -and $x -match 'of the waiting for the card in settles, per frame, by what settled: (.+)$') {
    foreach ($reason in ($Matches[1] -split ', ')) {
      if ($reason -notmatch '^(.+?) ([\d.]+)(?: ms)?$') { continue }
      $name = $Matches[1]
      if (-not $settleWaitMs.Contains($name)) { $settleWaitMs[$name] = New-Object System.Collections.Generic.List[double] }
      $settleWaitMs[$name].Add((Num $Matches[2]))
    }
  }
}

$out.Add("ANALISE da run $(Split-Path $Run -Leaf)")
$out.Add('')
# Entrada: com controle real conectado (dispositivos 0-3) nao existe o pad substituto do teclado (4).
# MEDIDO em 24/11: 4 runs seguidas pararam na tela de conta por isso, em 3 arvores diferentes; parecia regressao do tradutor.
$devs = @($lines | ForEach-Object { if ($_ -match 'input device device=(\d+) connected=(\w+)') { "$($Matches[1])=$($Matches[2])" } })
$realPad = @($devs | Where-Object { $_ -match '^[0-3]=true' }).Count -gt 0
$inputNote = "entrada: dispositivos [$($devs -join ' ')] (0-3 = controle real, 4 = pad substituto do teclado, 5 = teclado)" + $(if ($realPad) { ' -> CONTROLE REAL conectado' } else { '' })
if ($rows.Count -eq 0) {
  $out.Add('A run nao chegou ao mundo (nenhuma linha de fps com 300+ draws/frame).')
  $lastFps = $lines | Where-Object { $_ -match 'victory_gpu::host: [\d.]+ fps' } | Select-Object -Last 1
  if ($lastFps -and $lastFps -match ': ([\d.]+) fps.*?(\d+) draws/frame') { $out.Add("   ultima amostra: $($Matches[1]) fps com $($Matches[2]) draws/frame (30 fps com ~13 draws = parada numa tela de menu, nao travada)") }
  $out.Add("   $inputNote")
  if ($realPad) { $out.Add('   Com controle real o Enter automatico so chega ao jogo se o exe tiver o commit "VICTORY_KEYS presses its buttons on a connected host pad too". Antes de culpar a arvore, conferir isto.') }
}
else {
  $out.Add($inputNote)
  $fps = $rows | Measure-Object -Property fps -Minimum -Maximum
  $res.fps = Med ($rows | ForEach-Object fps); $res.ms = Med ($rows | ForEach-Object ms)
  $res.fps_count = $fps.Count; $res.fps_min = $fps.Minimum; $res.fps_max = $fps.Maximum
  $res.copies_ms = Med ($rows | ForEach-Object copies); $res.gpu_ms = Med ($rows | ForEach-Object gpu); $res.back_ms = Med ($rows | ForEach-Object back)
  $res.textures_ms = Med ($rows | ForEach-Object tex)
  $res.draws = Med ($rows | ForEach-Object draws); $res.dropped = Med ($rows | ForEach-Object dropped); $res.making = ($rows | Select-Object -Last 1).making
  $res.making_max = ($rows | Measure-Object -Property making -Maximum).Maximum
  $out.Add("1) PARA ONDE VAI O TEMPO DO FRAME no mundo ($($rows.Count) amostras de ~5 s)")
  $out.Add('   hora      fps   ms/frame | copias(CPU)  texturas  GPU   copia-de-volta | draws feitos  descartados(draws+dispatches)  pipelines compilando')
  # mostra no maximo 24 linhas: as 8 primeiras e as 16 ultimas
  $show = if ($rows.Count -le 24) { $rows } else { @($rows | Select-Object -First 8) + @($null) + @($rows | Select-Object -Last 16) }
  foreach ($r in $show) {
    if ($null -eq $r) { $out.Add('   ...'); continue }
    $out.Add(('   {0}  {1,5:N1}  {2,8:N0} | {3,6:N0} ms  {4,6:N0} ms  {5,4:N0} ms  {6,6:N0} ms     | {7,11}  {8,12}  {9,20}' -f $r.t,$r.fps,$r.ms,$r.copies,$r.tex,$r.gpu,$r.back,$r.draws,$r.dropped,$r.making))
  }
  $out.Add(('   mediana: {0:N1} fps, {4:N0} ms/frame | copias {1:N0} ms, volta {2:N0} ms, GPU {3:N0} ms, texturas {5:N0} ms (contadores podem se sobrepor)' -f $res.fps,$res.copies_ms,$res.back_ms,$res.gpu_ms,$res.ms,$res.textures_ms))
  if ($longestLowDraw) {
    $out.Add(('   apos entrar no mundo, trecho com menos de 300 draws: {0:HH:mm:ss} a {1:HH:mm:ss} UTC ({2:N1} s; ultima leitura {3:N1} fps e {4} draws/frame). Trecho excluido da mediana do mundo.' -f $longestLowDraw.start.UtcDateTime,$longestLowDraw.end.UtcDateTime,$longestLowDraw.seconds,$longestLowDraw.fps,$longestLowDraw.draws))
  }
  $budgetMs = 1000 / 30
  $at25 = @($rows | Where-Object { $_.ms -le 40 }).Count
  $out.Add("   meta de 25 fps: $at25/$($rows.Count) amostras do mundo com media de ate 40 ms por quadro")
  foreach ($load in ($rows | Group-Object { [int][Math]::Floor($_.draws / 2000) } | Sort-Object { [int]$_.Name })) {
    $firstDraw = [int]$load.Name * 2000
    $sortedMs = @($load.Group | ForEach-Object ms | Sort-Object)
    $p90Ms = $sortedMs[[int][Math]::Ceiling($sortedMs.Count * 0.9) - 1]
    $onBudget = @($sortedMs | Where-Object { $_ -le $budgetMs }).Count
    $out.Add(('   {0:N0}-{1:N0} draws/frame: {2} amostras | {3:N1} fps mediana, {4:N0} ms/frame p90 das amostras | {5}/{2} no orcamento de {6:N1} ms' -f $firstDraw,($firstDraw + 1999),$load.Count,(Med ($load.Group | ForEach-Object fps)),$p90Ms,$onBudget,$budgetMs))
  }
  $lightOnBudget = @($rows | Where-Object { $_.ms -le ($budgetMs + 0.05) -and $_.draws -lt 500 -and $_.gpu -lt 1 })
  if ($lightOnBudget.Count) {
    $out.Add(('   {0} amostras no orcamento tiveram menos de 500 draws e GPU abaixo de 1 ms. Conferir as capturas para excluir telas e transicoes.' -f $lightOnBudget.Count))
  }
  $psoReady = @($rows | Where-Object { $_.making -eq 0 })
  if ($psoReady.Count) {
    $out.Add(('   sem PSOs na fila ({0}/{1} amostras): {2:N1} fps | copias {3:N0} ms | texturas {4:N0} ms | GPU {5:N0} ms | volta {6:N0} ms' -f $psoReady.Count,$rows.Count,(Med ($psoReady | ForEach-Object fps)),(Med ($psoReady | ForEach-Object copies)),(Med ($psoReady | ForEach-Object tex)),(Med ($psoReady | ForEach-Object gpu)),(Med ($psoReady | ForEach-Object back))))
    $firstWorld = [DateTimeOffset]::Parse($rows[0].stamp, $inv)
    $firstReady = [DateTimeOffset]::Parse($psoReady[0].stamp, $inv)
    $out.Add(('   primeira amostra sem PSOs pendentes: {0:N1} s apos a primeira amostra do mundo' -f ($firstReady - $firstWorld).TotalSeconds))
  }
  if ($pipelineWaitMs.Count) {
    $out.Add(('   espera por PSOs na gravacao ({0} amostras, soma das threads): mediana {1:N1} ms/frame, pico {2:N1} ms/frame' -f $pipelineWaitMs.Count,(Med $pipelineWaitMs),($pipelineWaitMs | Measure-Object -Maximum).Maximum))
  }
  if ($textureLockMs.Count) {
    $out.Add(('   espera pelo remapeamento de texturas ({0} amostras do contador): mediana {1:N1} ms/frame, pico {2:N1} ms/frame' -f $textureLockMs.Count,(Med $textureLockMs),($textureLockMs | Measure-Object -Maximum).Maximum))
  }
  if ($textureStaging.Count) {
    $textureStaging | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $Run 'texture-staging-timeline.csv') -Encoding UTF8
    $out.Add(('   staging de texturas ({0} amostras): medianas/quadro {1:N1} mips ganhos, {2:N1} perdidos, {3:N1} detiles com perda, {4:N1} retries adiados; mascara de mips, nao residencia GPU nem prova de defeito' -f $textureStaging.Count,(Med ($textureStaging | ForEach-Object gained)),(Med ($textureStaging | ForEach-Object lost)),(Med ($textureStaging | ForEach-Object loss_events)),(Med ($textureStaging | ForEach-Object deferred))))
  }
  if ($textureQueue.Count) {
    $textureQueue | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $Run 'texture-timeline.csv') -Encoding UTF8
    $idle = @($textureQueue | Where-Object { $_.due -eq 0 }).Count
    $last = $textureQueue[$textureQueue.Count - 1]
    $out.Add("   fila sem texturas vencidas em $idle/$($textureQueue.Count) amostras do mundo; ultima amostra: $($last.slots) na fila, $($last.due) para tentar, $($last.memory) aguardando memoria, $($last.partial) parciais")
    $out.Add(('   fila de texturas indexadas ({0} amostras): medianas de {1:N0} slots, {2:N0} prontos para nova tentativa, {3:N0} aguardando memoria, {4:N0} parcialmente carregados' -f $textureQueue.Count,(Med ($textureQueue | ForEach-Object slots)),(Med ($textureQueue | ForEach-Object due)),(Med ($textureQueue | ForEach-Object memory)),(Med ($textureQueue | ForEach-Object partial))))
  }
  if ($textureDeferred.Count) {
    $out.Add(('   refreshes de textura adiados por pagina ausente ({0} amostras): mediana de {1:N1} por quadro, pico {2:N1}' -f $textureDeferred.Count,(Med $textureDeferred),($textureDeferred | Measure-Object -Maximum).Maximum))
  }
  if ($textureRemapDeferred.Count) {
    $out.Add(('   refreshes de textura adiados durante remapeamento ({0} amostras com adiamentos): mediana de {1:N1} por quadro, pico {2:N1}' -f $textureRemapDeferred.Count,(Med $textureRemapDeferred),($textureRemapDeferred | Measure-Object -Maximum).Maximum))
  }
  $heapMs = @($rows | Where-Object { $null -ne $_.heap_ms } | ForEach-Object heap_ms)
  if ($heapMs.Count) {
    $out.Add(('   passe no heap de descritores ({0} amostras): mediana {1:N1} ms/frame, pico {2:N1} ms/frame' -f $heapMs.Count,(Med $heapMs),($heapMs | Measure-Object -Maximum).Maximum))
  }
  if ($relayFetchMs.Count) {
    $out.Add(('   relay ({0} amostras do contador): mediana de {1:N1} lotes finalizados por frame. {2:N1} ms esperando dados da GPU e {3:N1} ms esperando conclusao de submissao' -f $relayFetchMs.Count,(Med $relayLandings),(Med $relayFetchMs),(Med $relayFenceWaitMs)))
  }
  if ($joinedRelayRegions.Count) {
    $out.Add(('   comandos de leitura de volta poupados ({0} amostras): mediana de {1:N0} por quadro, pico {2:N0}' -f $joinedRelayRegions.Count,(Med $joinedRelayRegions),($joinedRelayRegions | Measure-Object -Maximum).Maximum))
  }
  if ($refreshGapMb.Count) {
    $out.Add(('   lacunas entre faixas excluidas dos pedidos de refresh ({0} amostras com lacunas): mediana {1:N1} MiB/quadro, pico {2:N1} MiB/quadro' -f $refreshGapMb.Count,(Med $refreshGapMb),($refreshGapMb | Measure-Object -Maximum).Maximum))
  }
  if ($cardHashPasses.Count) {
    $out.Add(('   copias na VRAM ({0} amostras): medianas de {1:N0} passes de hash sobre {2:N0} pedacos e {3:N0} passes de comparacao por quadro' -f $cardHashPasses.Count,(Med $cardHashPasses),(Med $cardHashPieces),(Med $cardComparePasses)))
  }
  $waitReasons = @($settleWaitMs.GetEnumerator() | ForEach-Object {
    [pscustomobject]@{ name=$_.Key; ms=(Med $_.Value) }
  } | Where-Object ms -gt 0 | Sort-Object ms -Descending)
  if ($waitReasons.Count) {
    $out.Add('   espera por conclusao (medianas em ms/frame): ' + (($waitReasons | ForEach-Object { '{0} {1:N1}' -f $_.name,$_.ms }) -join ', '))
  }
  if ($copyQueueJobs.Count) {
    $out.Add(('   fila de copia dedicada ({0} amostras): mediana de {1:N1} leituras e {2:N1} ms de espera por frame' -f $copyQueueJobs.Count,(Med $copyQueueJobs),(Med $copyQueueWaitMs)))
  }
  if ($indirectClamps.Count) {
    $out.Add(('   clamps de argumentos indiretos ({0} amostras): mediana de {1:N0} por frame' -f $indirectClamps.Count,(Med $indirectClamps)))
  }
  if ($descriptorTables.Count) {
    $out.Add(('   descritores dinamicos ({0} amostras): mediana de {1:N0} tabelas pedidas, pico de {2:N1} recusadas por frame' -f $descriptorTables.Count,(Med $descriptorTables),($descriptorRefusals | Measure-Object -Maximum).Maximum))
  }
  if ($descriptorFailures.Count) {
    $res.descriptor_failure_samples = $descriptorFailures.Count
    $out.Add('   recusas detalhadas de descritores (amostragem exponencial, NAO total de recusas): ' + (($descriptorFailures | Group-Object kind | ForEach-Object { '{0}: {1}' -f $_.Name,$_.Count }) -join '; '))
    $lastFailure = $descriptorFailures[$descriptorFailures.Count - 1]
    $out.Add(('   ultima recusa detalhada: motivo={0}, pedido={1}, livres={2}, maior intervalo livre={3}, capacidade={4}' -f $lastFailure.kind,$lastFailure.asked,$lastFailure.free,$lastFailure.longest,$lastFailure.capacity))
  }
  $out.Add('')
  if ($copystat) { $out.Add('   copias por frame (ultima amostra): ' + $copystat); $out.Add('') }
  if ($snapMs.Count) {
    $res.snap_ms = Med $snapMs; $res.cmp_ms = Med $backMs
    $out.Add(('   DENTRO das copias (mediana de {0} amostras do mundo): snapshots antes da submissao {1:N0} ms / {2:N0} MB por frame; comparacao da copia-de-volta {3:N0} ms / {4:N0} MB; refreshes {5:N0} ms' -f $snapMs.Count,(Med $snapMs),(Med $snapMb),(Med $backMs),(Med $backMb),(Med $flushMs)))
    $out.Add('   tempo de copia (ultima amostra): ' + $copytime); $out.Add('')
  }
  $out.Add("2) DRAWS DESCARTADOS POR MOTIVO (media por frame, $blocks amostras) - e' isto que deixa a imagem preta ou em pedacos")
  $top = @($drop.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 14)
  foreach ($d in $top) { $out.Add(('   {0,8:N1}  {1}' -f ($d.Value / [Math]::Max(1,$blocks)), $d.Key)) }
  $res.top = (($top | Select-Object -First 3 | ForEach-Object { '{0:N0}x {1}' -f ($_.Value / [Math]::Max(1,$blocks)), $_.Key }) -join ' / ')
  $out.Add('')
}

# ---- eventos ----
$out.Add('3) EVENTOS')
$allocationFailures = @($lines | Select-String -Pattern 'memory allocation of (\d+) bytes failed')
$res.allocation_failures = $allocationFailures.Count
$res.largest_failed_allocation_bytes = 0L
foreach ($allocationFailure in $allocationFailures) {
  $failedBytes = [long]$allocationFailure.Matches[0].Groups[1].Value
  $res.largest_failed_allocation_bytes = [Math]::Max([long]$res.largest_failed_allocation_bytes, $failedBytes)
  $out.Add(('   FALHA DE ALOCACAO: {0} bytes ({1:F2} GiB) pedidos; o log nao identifica o recurso nem prova falta de VRAM.' -f $failedBytes, ($failedBytes / 1GB)))
}
$skinTotals = $lines | Select-String -SimpleMatch 'skin-bake draws and their own textures, so far' | Select-Object -Last 1
if ($skinTotals) {
  $out.Add('   composicao de pele, ultima amostra acumulada: ' + ($skinTotals.Line -replace '^.*?\(VICTORY_BAKE_SOURCES\)\s*',''))
}
$bakeRows = foreach ($bake in ($lines | Select-String -Pattern 'decoration bake:.*?frame=(\d+) bakes=(\d+) queued_at_the_last_pass=(\d+) due_at_the_last_pass=(\d+) uploaded_so_far=(\d+)')) {
  $fields = $bake.Matches[0].Groups
  [pscustomobject]@{ bake=[long]$fields[2].Value; frame=[long]$fields[1].Value; queued_before=[long]$fields[3].Value; due_before=[long]$fields[4].Value; uploads_so_far=[long]$fields[5].Value }
}
if ($bakeRows) {
  $bakeRows | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $Run 'material-bakes.csv') -Encoding UTF8
  foreach ($sample in ($bakeRows | Select-Object -First 6)) {
    $out.Add(('   bake de materiais {0} no quadro {1}: {2} na fila, {3} prontos para tentar, {4} uploads desde o inicio (ultimo passe)' -f $sample.bake,$sample.frame,$sample.queued_before,$sample.due_before,$sample.uploads_so_far))
  }
}
if ($sharedBufferCopies -gt 0) { $out.Add("   copias de buffers identicos reaproveitadas na run: $sharedBufferCopies") }
$ev = $lines | Where-Object { $_ -match 'VICTORY_PRESENT_1440P: |host submission still running|device removed|DEVICE_HUNG|unhandled exception|window closed|title did not finish|host pipelines all made' } | Select-Object -Last 12
foreach ($e in $ev) { $s = ($e -replace '^\S+T(\d\d:\d\d:\d\d)\S+\s+\w+\s+', '$1Z '); $out.Add('   ' + $s.Substring(0, [Math]::Min(190, $s.Length))) }
if ($null -ne $cacheHits) {
  $res.cache_hits = $cacheHits
  $res.cache_misses = $cacheMiss
  $phase = if ($res.cache_sample_in_world) { 'apos entrar no mundo' } else { 'antes da primeira amostra do mundo' }
  $out.Add("   cache de shaders ($phase): $cacheHits vieram prontos do cache, $cacheMiss traduzidos ate o contador")
}
if ($why.Count) {
  $out.Add("   shaders distintos com traducao recusada no log do jogo: $($why.Count)")
  foreach ($shader in ($why.GetEnumerator() | Sort-Object Name)) {
    $out.Add("      $($shader.Name)  $($shader.Value)")
  }
}
# O driver pode recusar um PSO no boot mesmo que o jogo nunca tente desenhar com ele.
# Conserve as combinacoes de estagios do PSO (um draw pode usar mais de um shader).
$launchPath = Join-Path $Run 'launch.json'
$launch = if (Test-Path -LiteralPath $launchPath) { Get-Content -LiteralPath $launchPath -Raw | ConvertFrom-Json }
$observedPipelines = @{}
foreach ($key in $hostRefusals.Keys) { $observedPipelines[$key] = $true }
foreach ($reason in $drop.Keys) {
  if ($reason -match '^refused \[([^\]]+)\]$') { $observedPipelines[$Matches[1]] = $true }
}
$selected = @{}
foreach ($entry in $launch.selected_compute_pso_inputs) {
  $candidateHash = [IO.Path]::GetFileNameWithoutExtension([string]$entry.path)
  if ($candidateHash -match '^[0-9a-f]{16}$') {
    $key = "compute $candidateHash"
    $selected[$key] = $true
    $observedPipelines[$key] = $true
  }
}
$pipelineEvidence = @(foreach ($key in ($observedPipelines.Keys | Sort-Object)) {
  $reason = "refused [$key]"
  [ordered]@{
    stages = $key
    selected_input = $selected.ContainsKey($key)
    host_refusal = $hostRefusals[$key]
    first_shader_binds = @(foreach ($stage in ($key -split ',\s*')) {
      if ($firstBinds.ContainsKey($stage)) { [ordered]@{ stage=$stage; frame=$firstBinds[$stage] } }
    })
    reported_world_drops_per_frame = if ($blocks) { [Math]::Round([double]$drop[$reason] / $blocks, 3) }
  }
})
$reported = @($drop.Keys | Where-Object { $_ -match '^refused \[' }).Count
$out.Add("   PSOs recusados pelo host na run: $($hostRefusals.Count) distintos | com descartes reportados no mundo: $reported ($blocks amostras)")
$out.Add("   shaders distintos com primeiro bind no log: $($firstBinds.Count) (quadros em shader-evidence.json)")
foreach ($key in ($selected.Keys | Sort-Object)) {
  $bind = if ($firstBinds.ContainsKey($key)) { "quadro $($firstBinds[$key])" } else { 'sem registro' }
  $out.Add("   PSO selecionado [$key]: primeiro bind $bind | recusa do host registrada: $($hostRefusals.ContainsKey($key))")
}
[ordered]@{
  run = Split-Path $Run -Leaf
  commit = $launch.commit
  precompile_summary = $launch.precompile
  world_samples = $blocks
  cache_hits_at_last_counter = $cacheHits
  cache_misses_at_last_counter = if ($null -ne $cacheHits) { $cacheMiss } else { $null }
  translation_refusals = $why
  first_bound_frame_by_stage_hash = $firstBinds
  pipelines = $pipelineEvidence
} | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $Run 'shader-evidence.json') -Encoding UTF8
$debugUnavailable = $lines | Select-String -Pattern 'no D3D12 debug layer' | Select-Object -First 1
$faceRows = @(foreach ($line in $lines) {
  if ($line -match 'facial UAV after dispatch.*?frame=(\d+) stage="?(\w+)"? slot=(\d+) address=(\d+) bytes=(\d+) digest=([a-f0-9]{64})') {
    [pscustomobject]@{ frame=[long]$Matches[1]; stage=$Matches[2]; slot=$Matches[3]; address=$Matches[4]; bytes=$Matches[5]; digest=$Matches[6] }
  }
})
if ($faceRows.Count) {
  $faceRows | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $Run 'face-readbacks.csv') -Encoding UTF8
  foreach ($group in ($faceRows | Group-Object stage,slot)) {
    $out.Add("   saida facial $($group.Name): $($group.Count) leituras da GPU, $(@($group.Group.frame | Sort-Object -Unique).Count) quadros, $(@($group.Group.digest | Sort-Object -Unique).Count) conteudos distintos")
  }
}
if ($debugUnavailable) { $out.Add('   validacao solicitada, mas indisponivel: ' + $debugUnavailable.Line) }
$debugIssues = @($lines | Select-String -Pattern '\bid=(\d+) severity=([0-2])\b' | Where-Object { $_.Line -match 'D3D12:' })
foreach ($issue in ($debugIssues | Group-Object { $_.Matches[0].Groups[1].Value } | Sort-Object Count -Descending | Select-Object -First 8)) {
  $out.Add("   validacao D3D12: $($issue.Count)x ID $($issue.Name) | $($issue.Group[0].Line)")
}
$culling = @($lines | Select-String -Pattern 'walls trace: the frame.s main pass.*?frame=(\d+)')
if ($culling.Count) {
  $out.Add("   culling em $($culling.Count) amostras: quadros $($culling[0].Matches[0].Groups[1].Value) a $($culling[-1].Matches[0].Groups[1].Value)")
}
$longCommands = @($lines | Select-String -Pattern "the card's time by command \(timing run\): .*?the longest ([\d.]+) ms: (.+)$" |
  ForEach-Object { [pscustomobject]@{ ms=(Num $_.Matches[0].Groups[1].Value); command=$_.Matches[0].Groups[2].Value } } |
  Group-Object command | ForEach-Object { $_.Group | Sort-Object ms -Descending | Select-Object -First 1 } |
  Sort-Object ms -Descending | Select-Object -First 5)
foreach ($timed in $longCommands) {
  $out.Add(('   pico por comando na GPU: {0:N2} ms | {1}' -f $timed.ms,$timed.command))
}
$peakUpload = $lines | Select-String -Pattern 'peak texture upload on the card: ([\d.]+) ms \| .+$' |
  Sort-Object { Num $_.Matches[0].Groups[1].Value } -Descending | Select-Object -First 1
if ($peakUpload) { $out.Add('   upload mais lento na GPU: ' + $peakUpload.Matches[0].Value) }
$targetCounts = @(Get-ChildItem -LiteralPath (Join-Path $Run 'capture') -File -Filter 'frame-*-f*.png' -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -match '^frame-\d+-\d+-' } |
  Group-Object { [int](($_.Name -split '-')[1]) } | Sort-Object { [int]$_.Name })
if ($targetCounts.Count) {
  $out.Add('   alvos PNG por quadro: ' + (($targetCounts | ForEach-Object { "$($_.Name)=$($_.Count)" }) -join ', '))
}
$lv = $lines | Where-Object { $_ -match 'levels after the black frame|a black frame after' } | Select-Object -Last 1
if ($lv -and $lv -match '(frame=\d+).*(levels=\[.*\])') { $out.Add("   brilho maximo dos ultimos frames apresentados (0=preto, 255=branco): $($Matches[1]) $($Matches[2])") }
$firstWorldUtc = if ($rows.Count) { [DateTimeOffset]::Parse($rows[0].stamp, $inv).UtcDateTime } else { [DateTime]::MinValue }
$captures = @(Get-ChildItem -LiteralPath (Join-Path $Run 'capture') -File -Filter 'frame-*.png' -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -match '^frame-\d+\.png$' -and $_.LastWriteTimeUtc -ge $firstWorldUtc } |
  Sort-Object { [int]($_.BaseName -replace '^frame-', '') })
$captureHashes = [System.Collections.Generic.Queue[string]]::new()
$repeatedCapture = $null
for ($i = 0; $i -lt $captures.Count; $i++) {
  $hash = (Get-FileHash -LiteralPath $captures[$i].FullName -Algorithm SHA256 -ErrorAction SilentlyContinue).Hash
  if (-not $hash) { $captureHashes.Clear(); continue }
  $captureHashes.Enqueue($hash)
  if ($captureHashes.Count -gt 8) { [void]$captureHashes.Dequeue() }
  if ($captureHashes.Count -lt 8) { continue }
  $firstCapture = $captures[$i - 7]
  $span = ($captures[$i].LastWriteTimeUtc - $firstCapture.LastWriteTimeUtc).TotalSeconds
  if ($span -lt 5 -or ($repeatedCapture -and $span -le $repeatedCapture.seconds)) { continue }
  $unique = @($captureHashes | Sort-Object -Unique)
  if ($unique.Count -le 2) {
    $repeatedCapture = @{ count=$unique.Count; first=$firstCapture.BaseName; last=$captures[$i].BaseName; seconds=$span }
  }
}
if ($repeatedCapture) {
  $out.Add(('   imagem repetida: {0} imagens PNG distintas em 8 capturas ({1} a {2}, {3:N1} s). O contador de presents sozinho nao comprova animacao.' -f $repeatedCapture.count,$repeatedCapture.first,$repeatedCapture.last,$repeatedCapture.seconds))
}
$out.Add('')

# ---- sistema ----
$sys = Join-Path $Run 'sys.csv'
if (Test-Path $sys) {
  $s = @(Import-Csv $sys)
  if ($s.Count) {
    $out.Add("4) SISTEMA durante a run ($($s.Count) amostras de 2 s) - o que faz o PC inteiro engasgar")
    foreach ($c in 'cpu_total','cpu_victory','ram_livre_gb','victory_gb','gpu_util','vram_mib','faltas_pag_s') {
      $v = @($s | ForEach-Object { [double]::Parse(([string]$_.$c), $inv) })
      $out.Add(('   {0,-14} mediana {1,9:N1}   min {2,9:N1}   max {3,9:N1}' -f $c, (Med $v), ($v | Measure-Object -Minimum).Minimum, ($v | Measure-Object -Maximum).Maximum))
    }
    $out.Add('')
  }
}
$out | Set-Content -Path (Join-Path $Run 'analysis.txt') -Encoding UTF8
[pscustomobject]$res
