# upstream.ps1 - o que existe nos repositorios e ainda NAO esta na nossa arvore, cruzado com os NOSSOS sintomas.
#
#   .\upstream.ps1            fetch de todos os remotos + GitHub API, escreve docs\UPSTREAM.md
#   .\upstream.ps1 -NoApi     so git (sem gastar o limite de 60 chamadas/hora da API)
#   .\upstream.ps1 -NoApply   nao testa cherry-pick a seco (mais rapido)
#   .\upstream.ps1 -BaseRef fxnext-shadow-reuse   compara com a base visual
#
# O relatorio e' o BACKLOG inteiro (tudo que falta na nossa arvore), nao so o que chegou desde a ultima vez;
# o que chegou desde a ultima checagem vem marcado NOVO. Para cada commit de uma categoria nossa:
#   aplica = LIMPO / CONFLITO  (cherry-pick a seco sobre -BaseRef, numa worktree de rascunho; cache por HEAD)
#   T      = o mesmo assunto ja esta na arvore candidata r4tedx/integration/testers
# Estado em runs\state\upstream.json e runs\state\upstream-backlog.json.
# Nada aqui aplica mudanca: so lista candidatos. Adotar = uma hipotese em docs\HIPOTESES.md + uma run.
param([switch]$NoApi, [switch]$NoApply, [int]$PerRef = 400, [string]$BaseRef = 'local/coolfox-water-transmission')
$ErrorActionPreference = 'Continue'
$ws    = 'D:\VIctoryWorkspace'
$repo  = "$ws\VIctory"
$cand  = 'r4tedx/integration/testers'
$scratch = "$ws\wt-scratch"
$docs  = "$ws\docs"
$stateDir = "$ws\runs\state"
New-Item -ItemType Directory -Force -Path $docs,$stateDir | Out-Null
$stateFile = "$stateDir\upstream.json"
$backFile  = "$stateDir\upstream-backlog.json"
$now = Get-Date

# categorias = os problemas medidos nas nossas runs (ver docs\STATE.md)
$cats = [ordered]@{
  'FPS (copias de memoria na CPU)'           = 'cop(y|ies)|shadow|async|upload|refresh|address space|write.?watch|page fault|snapshot|texture hash|materializ|bounce'
  'SHADERS QUE NAO TRADUZEM'                 = 'untracked mask|lane mask|readfirstlane|read as data|read only as data|unknown.?stride|structured buffer|LDS|ballot|SGPR|root parameter|root constants|image atomic|phi|waterfall|barycentric|gather4|sample_d|interpolat'
  'MATERIAIS / ILUMINACAO'                   = 'helper lanes?|quad_perm|derivativ|texture alias|\bskin\b|albedo|sRGB|ambient light|indirect light|shadow mask|ray.trac|stale texture|texture mip'
  'TRAVA DA GPU (submissao que nao termina)' = 'hang|hung|device remov|TDR|still running|watchdog|mesh shader|mesh pipeline|wave64 mesh|loop limit|infinite'
  'TELA PRETA (imagem nao chega ao present)' = 'present|plane|typeless|black|upscal|1440|resolve|swap ?chain|output target|render target format|R9G9B9E5|sRGB'
  'CACHE / PIPELINES (aquecimento, PSO)'     = 'cache key|warm|pipeline library|pipeline pre.?build|load .* from the library|PSO|in-flight|dedup|AOT'
  'WAVE64 / LANES'                           = 'wave64|wave32|lane'
}

$ours = git -C $repo rev-parse --verify --end-of-options "$BaseRef^{commit}" 2>$null
if ($LASTEXITCODE -ne 0 -or -not $ours) { throw "BaseRef invalida: $BaseRef" }
Write-Output ("[{0}] fetch de todos os remotos..." -f $now.ToString('HH:mm:ss'))
$oldTerminalPrompt = $env:GIT_TERMINAL_PROMPT
$oldGcmInteractive = $env:GCM_INTERACTIVE
try {
  $env:GIT_TERMINAL_PROMPT = '0'
  $env:GCM_INTERACTIVE = 'never'
  $fetchOutput = @(git -C $repo -c http.lowSpeedLimit=1 -c http.lowSpeedTime=20 fetch --all --prune --quiet 2>&1)
  $fetchOk = $LASTEXITCODE -eq 0
} finally {
  $env:GIT_TERMINAL_PROMPT = $oldTerminalPrompt
  $env:GCM_INTERACTIVE = $oldGcmInteractive
}
if (-not $fetchOk) {
  Write-Warning 'Fetch incompleto. O relatorio usa as referencias disponiveis no repositorio local.'
  $fetchOutput | ForEach-Object { Write-Warning ($_.ToString()) }
}

$tips = @{}
git -C $repo for-each-ref --format='%(refname:short)|%(objectname)' refs/remotes | ForEach-Object {
  $p = $_ -split '\|'; if ($p.Count -eq 2 -and $p[0] -notmatch '/HEAD$') { $tips[$p[0]] = $p[1] }
}
$old = @{}; $lastCheck = $null
if (Test-Path $stateFile) {
  $j = Get-Content $stateFile -Raw | ConvertFrom-Json
  $lastCheck = [datetime]$j.checked
  $j.tips.PSObject.Properties | ForEach-Object { $old[$_.Name] = $_.Value }
}
$changed = @($tips.Keys | Where-Object { $old.ContainsKey($_) -and $old[$_] -ne $tips[$_] }).Count
$newBranches = @($tips.Keys | Where-Object { -not $old.ContainsKey($_) }).Count

# backlog anterior: quando cada commit foi visto pela primeira vez, e o resultado do cherry-pick a seco
$prev = @{}
if (Test-Path $backFile) { (Get-Content $backFile -Raw | ConvertFrom-Json) | ForEach-Object { $prev[$_.subj] = $_ } }
$firstBacklog = ($prev.Count -eq 0)

# assuntos que ja estao na nossa arvore (cherry-picks tem outro hash) e na arvore candidata
$oursSubj = @{}; git -C $repo log --format='%s' -n 6000 $ours 2>$null | ForEach-Object { $oursSubj[$_] = 1 }
$candSubj = @{}; git -C $repo log --format='%s' -n 6000 $cand 2>$null | ForEach-Object { $candSubj[$_] = 1 }
$oursHead = $ours.Trim()

# BACKLOG: todo commit de qualquer branch remoto que nao esta na nossa arvore (um por assunto)
$seen = @{}; $rows = New-Object System.Collections.Generic.List[object]
foreach ($ref in ($tips.Keys | Sort-Object)) {
  git -C $repo log --no-merges --format='%H|%ci|%s' -n $PerRef "^$ours" $ref 2>$null | ForEach-Object {
    $p = $_ -split '\|', 3
    if ($p.Count -eq 3 -and -not $seen.ContainsKey($p[2]) -and -not $oursSubj.ContainsKey($p[2])) {
      $seen[$p[2]] = 1
      $tags = @($cats.Keys | Where-Object { $p[2] -match $cats[$_] })
      $o = $prev[$p[2]]
      if ($o -and -not $p[0].StartsWith($o.sha)) { $o = $null }
      $cachedApply = $o -and $o.apply_head -and $oursHead.StartsWith($o.apply_head)
      $rows.Add([pscustomobject]@{
        sha = $p[0]; when = $p[1].Substring(5,11); ref = $ref; subj = $p[2]; tags = $tags
        first_seen = $(if ($o) { $o.first_seen } else { $now.ToString('o') })
        isNew = (-not $o -and -not $firstBacklog)
        inCand = $candSubj.ContainsKey($p[2])
        apply = $(if ($cachedApply) { $o.apply } else { '' })
        apply_head = $(if ($cachedApply) { $oursHead } else { '' })
      })
    }
  }
}
$tagged = @($rows | Where-Object { $_.tags.Count -gt 0 })
Write-Output ("backlog: {0} commits fora da nossa arvore ({1} em categorias nossas, {2} novos desde a ultima checagem)" -f $rows.Count, $tagged.Count, @($rows | Where-Object isNew).Count)

# cherry-pick a seco dos commits de categoria, numa worktree de rascunho (nunca na arvore de trabalho)
if (-not $NoApply) {
  $todo = @($tagged | Where-Object { -not $_.apply })
  if ($todo.Count) {
    if (-not (Test-Path $scratch)) { git -C $repo worktree add -f --detach $scratch $ours 2>&1 | Out-Null }
    git -C $scratch checkout -q --detach $ours 2>&1 | Out-Null
    git -C $scratch reset -q --hard $ours 2>&1 | Out-Null
    Write-Output ("cherry-pick a seco de {0} commits sobre {1}@{2}..." -f $todo.Count, $BaseRef, $oursHead)
    foreach ($r in $todo) {
      git -C $scratch cherry-pick -n $r.sha 2>&1 | Out-Null
      $code = $LASTEXITCODE
      $conf = @(git -C $scratch diff --name-only --diff-filter=U 2>$null)
      $r.apply = if ($code -eq 0 -and $conf.Count -eq 0) { 'LIMPO' } else { 'CONFLITO (' + (($conf | ForEach-Object { Split-Path $_ -Leaf } | Select-Object -First 3) -join ',') + ')' }
      $r.apply_head = $oursHead
      git -C $scratch cherry-pick --abort 2>&1 | Out-Null
      git -C $scratch reset -q --hard $ours 2>&1 | Out-Null
      git -C $scratch clean -fdq 2>&1 | Out-Null
    }
  }
}

# nossos sintomas: draws descartados por motivo, da ultima run analisada (analysis.txt, secao 2)
$lastRun = Get-ChildItem "$ws\runs" -Directory | Where-Object { $_.Name -match '^\d{8}-\d{6}$' -and (Test-Path "$($_.FullName)\analysis.txt") } | Sort-Object Name -Descending | Select-Object -First 1
$reasons = @()
if ($lastRun) {
  $sec = $false
  $reasons = @(Get-Content "$($lastRun.FullName)\analysis.txt" | ForEach-Object {
    if ($_ -match '^2\) ') { $sec = $true } elseif ($_ -match '^3\) ') { $sec = $false }
    elseif ($sec -and $_ -match '^\s+([\d.,]+)\s{2}(.+)$') { [pscustomobject]@{ n = $Matches[1]; why = $Matches[2].Trim() } }
  })
}

# ---------- escreve docs\UPSTREAM.md ----------
$md = New-Object System.Collections.Generic.List[string]
$md.Add("# UPSTREAM: o que existe nos repositorios e falta na nossa arvore")
$md.Add("")
$md.Add("Gerado por ``upstream.ps1`` em $($now.ToString('dd/MM/yyyy HH:mm:ss')). Nao editar a mao.")
if (-not $fetchOk) { $md.Add('Fetch incompleto. A contagem abaixo usa as referencias disponiveis no repositorio local.') }
$md.Add("Branches remotos: $($tips.Count) | alterados desde $(if ($lastCheck) { $lastCheck.ToString('dd/MM HH:mm') } else { 'sempre' }): $changed | novos: $newBranches.")
$md.Add("Backlog: $($rows.Count) commits fora de ``$BaseRef@$($oursHead.Substring(0,12))`` (um por assunto), $($tagged.Count) em categorias nossas, $(@($rows | Where-Object isNew).Count) NOVOS.")
$md.Add("")
$md.Add("- **aplica**: cherry-pick a seco sobre a nossa arvore. LIMPO = entra sozinho; CONFLITO = depende de outros commits do mesmo fork.")
$md.Add("- **T**: o mesmo assunto ja esta em ``$cand`` (arvore candidata ``-Tree testers`` do pipeline).")
$md.Add("- Adotar algo daqui = uma hipotese em ``docs\HIPOTESES.md`` + uma run do ``pipeline.ps1``. Nunca merge direto.")
$md.Add("")
$md.Add("## Nossos draws descartados por motivo (run $($lastRun.Name)) x commits que citam o motivo")
$md.Add("")
if ($reasons.Count -eq 0) { $md.Add("(sem run analisada)") } else {
  $md.Add("| draws/frame | motivo no nosso log | commits do backlog que citam o motivo (aplica) |"); $md.Add("|---|---|---|")
  foreach ($r in $reasons) {
    $key = ($r.why -replace '^(a|an|the) ','' -replace ' in divergent control flow','' -replace ' holding lanes elsewhere','').Trim()
    $words = @($key -split '\s+' | Where-Object { $_.Length -ge 4 -and $_ -notmatch '^(that|with|from|read|data|only|does|into|have|being|made|kind|prepare|failed|compute|mesh|false|pulado|por|nos)$' } | Select-Object -First 3)
    $m = @()
    if ($words.Count) { $m = @($rows | Where-Object { $s = $_.subj; @($words | Where-Object { $s -match [regex]::Escape($_) }).Count -ge [math]::Min(2,$words.Count) } | Sort-Object { $_.apply -ne 'LIMPO' } | Select-Object -First 5) }
    $cell = if ($m.Count) { ($m | ForEach-Object { "``$($_.sha.Substring(0,12))`` $($_.ref)$(if ($_.inCand) { ' [T]' }) ($(if ($_.apply) { ($_.apply -split ' ')[0] } else { '?' }))" }) -join '; ' } else { '-' }
    $md.Add("| $($r.n) | $($r.why) | $cell |")
  }
}
$md.Add("")
foreach ($c in $cats.Keys) {
  $hit = @($rows | Where-Object { $_.tags -contains $c } | Sort-Object @{e={-not $_.isNew}}, @{e={$_.apply -ne 'LIMPO'}}, @{e={$_.when};Descending=$true})
  $md.Add("## $c ($($hit.Count); LIMPO: $(@($hit | Where-Object { $_.apply -eq 'LIMPO' }).Count); NOVOS: $(@($hit | Where-Object isNew).Count))")
  $md.Add("")
  if ($hit.Count -eq 0) { $md.Add("(nada)"); $md.Add(""); continue }
  $md.Add("| commit | quando | aplica | T | branch | assunto |"); $md.Add("|---|---|---|---|---|---|")
  $hit | Select-Object -First 45 | ForEach-Object { $md.Add("| $(if ($_.isNew) { '**NOVO** ' })``$($_.sha.Substring(0,12))`` | $($_.when) | $($_.apply) | $(if ($_.inCand) { 'T' }) | $($_.ref) | $($_.subj.Replace('|','/')) |") }
  if ($hit.Count -gt 45) { $md.Add(""); $md.Add("(+$($hit.Count - 45) nao listados; todos em ``runs\state\upstream-backlog.json``)") }
  $md.Add("")
}

if (-not $NoApi) {
  $hdr = @{ 'Accept'='application/vnd.github+json'; 'User-Agent'='victory-upstream' }
  $apiSince = if ($lastCheck) { $lastCheck } else { $now.AddHours(-24) }
  $md.Add("## Issues e PRs atualizados desde $($apiSince.ToString('dd/MM HH:mm')) (Marvisak/VIctory)")
  $md.Add("")
  try {
    $u = 'https://api.github.com/repos/Marvisak/VIctory/issues?state=all&sort=updated&direction=desc&per_page=100&since=' + $apiSince.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    $items = Invoke-RestMethod -Uri $u -Headers $hdr -TimeoutSec 30
    $want = '5070|4070|4080|NVIDIA|hang|HUNG|still running|watchdog|23cf683|1440|black|present|cop(y|ies)|fps|world|mesh|wave64|untracked mask|lane mask|cache|readfirstlane|SGPR'
    $pick = @($items | Where-Object { $_.title -match $want } | Select-Object -First 40)
    $md.Add("Atualizados: $($items.Count) (limite de 100 por chamada). Relevantes para os nossos sintomas: $($pick.Count).")
    $md.Add("")
    $md.Add("| # | tipo | estado | atualizado (UTC) | titulo |"); $md.Add("|---|---|---|---|---|")
    foreach ($x in $pick) {
      $kind = if ($x.pull_request) { 'PR' } else { 'issue' }
      $t = $x.title; if ($t.Length -gt 120) { $t = $t.Substring(0,120) + '...' }
      $md.Add("| [#$($x.number)]($($x.html_url)) | $kind | $($x.state) | $(([datetime]$x.updated_at).ToUniversalTime().ToString('dd/MM HH:mm')) | $($t.Replace('|','/')) |")
    }
  } catch { $md.Add("(API falhou: $($_.Exception.Message))") }
  $md.Add("")
}
$md | Set-Content -Path "$docs\UPSTREAM.md" -Encoding UTF8

# grava o estado novo
[pscustomobject]@{ checked = $now.ToString('o'); tips = $tips } | ConvertTo-Json -Depth 4 | Set-Content -Path $stateFile -Encoding UTF8
$rows | Select-Object sha,when,ref,subj,tags,first_seen,inCand,apply,apply_head | ConvertTo-Json -Depth 4 | Set-Content -Path $backFile -Encoding UTF8
$fetchNote = if ($fetchOk) { '' } else { 'fetch incompleto; ' }
Add-Content -Path "$docs\UPSTREAM-LOG.md" -Encoding UTF8 -Value ("- $($now.ToString('dd/MM HH:mm')): $fetchNote$changed branches alterados, $newBranches novos; backlog $($rows.Count) commits, $(@($rows | Where-Object isNew).Count) novos; " + (($cats.Keys | ForEach-Object { $c=$_; "$((@($rows | Where-Object { $_.tags -contains $c })).Count) " + ($c -split ' \(')[0] }) -join ', '))

foreach ($c in $cats.Keys) { $h = @($rows | Where-Object { $_.tags -contains $c }); Write-Output ("  {0,4} ({1,3} limpos, {2,2} novos)  {3}" -f $h.Count, @($h | Where-Object { $_.apply -eq 'LIMPO' }).Count, @($h | Where-Object isNew).Count, $c) }
Write-Output "relatorio: $docs\UPSTREAM.md"
