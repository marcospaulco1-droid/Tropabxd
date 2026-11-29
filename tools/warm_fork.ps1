# Aquece os pipelines que o titulo criou nas runs do fork (VICTORY_PIPELINE_BOOK) sem abrir o jogo.
# Ambiente = o efetivo da run indicada (launch.json), para os pipelines sairem iguais aos do jogo.
param([string]$Run = '20261129-102718', [int]$Jobs = 6, [switch]$Again, [switch]$All)
$ErrorActionPreference = 'Stop'
$ws = 'D:\VIctoryWorkspace'
$j = Get-Content (Join-Path $ws "runs\$Run\launch.json") -Raw | ConvertFrom-Json
foreach ($p in $j.environment.PSObject.Properties) {
  if ($null -ne $p.Value -and "$($p.Value)" -ne '') { Set-Item "env:$($p.Name)" "$($p.Value)" }
  else { Remove-Item "env:$($p.Name)" -ErrorAction SilentlyContinue }
}
$env:VICTORY_CACHE_DIR = 'D:\victory-data\cache-nvidia-fork'
Remove-Item Env:TERM -ErrorAction SilentlyContinue
$env:NO_COLOR = '1'
$exe = Join-Path $ws 'target-nvidia-fork\release\victory.exe'
$t0 = Get-Date
# -All: todos os pipelines que o ti'tulo ja' criou (o livro), na~o so' os usados em runs - "carregar antes, na~o durante".
if ($All) { & $exe warm --jobs $Jobs }
elseif ($Again) { & $exe warm --used --again --jobs $Jobs } else { & $exe warm --used --jobs $Jobs }
"exit=$LASTEXITCODE em $([int]((Get-Date) - $t0).TotalSeconds) s"
