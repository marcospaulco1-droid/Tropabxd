# Aquece os pipelines que o título criou nas runs do fork (VICTORY_PIPELINE_BOOK) sem abrir o jogo.
# Ambiente = o efetivo da run indicada (launch.json), para os pipelines saírem iguais aos do jogo.
# -Exe e -Cache: outra build e outro cache (ex.: a candidata nvidiafork2: target-nvidia-fork2 e cache-nvidia-fork2).
# Para um cache novo, copiar antes o livro do cache antigo (known-shaders.bin, known-pipelines.bin,
# early-pipelines.txt, slow-pipelines.txt, warm-bad.txt, static-samplers.txt) - e NÃO warm-done.txt nem
# host-pipelines.bin, que são do tradutor antigo: o livro guarda o código do título e vale para qualquer tradutor.
param([string]$Run = '20261129-102718', [int]$Jobs = 6, [switch]$Again, [switch]$All,
      [string]$Exe = 'D:\VIctoryWorkspace\target-nvidia-fork\release\victory.exe',
      [string]$Cache = 'D:\victory-data\cache-nvidia-fork',
      [string]$More = '')   # "VAR=valor;VAR2=valor2": o que a arvore tem a mais que a run indicada (ex.: arvore nova sem run)
$ErrorActionPreference = 'Stop'
$ws = 'D:\VIctoryWorkspace'
$j = Get-Content (Join-Path $ws "runs\$Run\launch.json") -Raw | ConvertFrom-Json
foreach ($p in $j.environment.PSObject.Properties) {
  if ($null -ne $p.Value -and "$($p.Value)" -ne '') { Set-Item "env:$($p.Name)" "$($p.Value)" }
  else { Remove-Item "env:$($p.Name)" -ErrorAction SilentlyContinue }
}
# Depois do ambiente da run: as variaveis da arvore nova (o jogo tera estas; o aquecimento tem de ter as mesmas,
# porque entram na chave do cache de shaders).
foreach ($kv in ($More -split ';' | Where-Object { $_ })) {
  $pair = $kv -split '=', 2; Set-Item "env:$($pair[0])" $pair[1]
}
$env:VICTORY_CACHE_DIR = $Cache
Remove-Item Env:TERM -ErrorAction SilentlyContinue
$env:NO_COLOR = '1'
$exe = $Exe
$t0 = Get-Date
# -All: todos os pipelines que o título já criou (o livro), não só os usados em runs - "carregar antes, não durante".
if ($All) { & $exe warm --jobs $Jobs }
elseif ($Again) { & $exe warm --used --again --jobs $Jobs } else { & $exe warm --used --jobs $Jobs }
"exit=$LASTEXITCODE em $([int]((Get-Date) - $t0).TotalSeconds) s"
