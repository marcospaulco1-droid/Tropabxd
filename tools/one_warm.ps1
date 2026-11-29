# Mede quanto tempo UM exe leva para fazer pipelines ja aquecidos por OUTRA copia do exe (caminho diferente):
# o driver guarda o que fez por caminho do programa e placa (apps/victory/src/warm.rs), e o pipeline
# roda <target>\diag\victory.exe enquanto o aquecimento foi feito com <target>\release\victory.exe.
#   powershell -File tools\one_warm.ps1 -Exe <exe> -Cache <cache> -These 100-139 [-More "VAR=..;.."] [-Run <run>]
param([Parameter(Mandatory)][string]$Exe, [Parameter(Mandatory)][string]$Cache, [string]$These = '100-139',
      [string]$More = '', [string]$Run = '20261129-171611')
$ErrorActionPreference = 'Stop'
$ws = 'D:\VIctoryWorkspace'
if ($Run) {
  $j = Get-Content (Join-Path $ws "runs\$Run\launch.json") -Raw | ConvertFrom-Json
  foreach ($p in $j.environment.PSObject.Properties) {
    if ($null -ne $p.Value -and "$($p.Value)" -ne '') { Set-Item "env:$($p.Name)" "$($p.Value)" }
    else { Remove-Item "env:$($p.Name)" -ErrorAction SilentlyContinue }
  }
}
foreach ($kv in ($More -split ';' | Where-Object { $_ })) { $pair = $kv -split '=', 2; Set-Item "env:$($pair[0])" $pair[1] }
$env:VICTORY_CACHE_DIR = $Cache
Remove-Item Env:TERM -ErrorAction SilentlyContinue
$env:NO_COLOR = '1'
$a, $b = $These -split '-'
$list = (($a..$b) | ForEach-Object { "$_" }) -join ','
$t0 = Get-Date
# (o exe registra no stderr: o erro do PowerShell nao pode parar o roteiro por causa disso)
$ErrorActionPreference = 'Continue'
$out = & $Exe warm --these $list 2>&1 | ForEach-Object { "$_" } | Where-Object { $_ -like 'made *' }
$ms = $out | ForEach-Object { [double](($_ -split ' ')[2]) } | Sort-Object
$n = $ms.Count
if ($n -gt 0) {
  $copia = Split-Path (Split-Path $Exe) -Leaf
  $med = $ms[[int]($n / 2)]; $p90 = $ms[[int]($n * 0.9)]; $max = $ms[-1]; $soma = ($ms | Measure-Object -Sum).Sum / 1000
  $parede = ((Get-Date) - $t0).TotalSeconds
  Write-Output ("copia=" + $copia + " | " + $n + " pipelines: mediana " + [math]::Round($med, 1) + " ms, p90 " + [math]::Round($p90, 1) + " ms, max " + [math]::Round($max, 0) + " ms, soma " + [math]::Round($soma, 1) + " s, parede " + [math]::Round($parede, 1) + " s")
} else { "nenhuma linha made" }

