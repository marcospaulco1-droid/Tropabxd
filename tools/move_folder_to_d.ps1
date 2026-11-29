# Troca uma pasta de C: por uma juncao para a copia que ja esta em D: (o jogador quer tudo em D:).
#   powershell -File tools\move_folder_to_d.ps1 -Origem "C:\...\D3DSCache" -Destino "D:\Caches\D3DSCache"
# 1) confere que o destino e' uma copia fiel (robocopy em modo lista: 0 arquivos a copiar, 0 falhas);
# 2) renomeia a original para <nome>.old-on-C; 3) cria a juncao; 4) confere (contagem e arquivo de prova).
# Se a juncao nao sair, a original volta ao nome dela e nada e' apagado. A pasta .old-on-C fica para o chamador
# apagar depois de ver o programa funcionando (aqui: apagar so' depois de uma run real gravar no destino).
param([Parameter(Mandatory)][string]$Origem, [Parameter(Mandatory)][string]$Destino)
$ErrorActionPreference = 'Stop'
$nome = Split-Path $Origem -Leaf
$antiga = Join-Path (Split-Path $Origem -Parent) "$nome.old-on-C"
if (-not (Test-Path -LiteralPath $Origem -PathType Container)) { throw "origem nao existe: $Origem" }
if (-not (Test-Path -LiteralPath $Destino -PathType Container)) { throw "destino nao existe: $Destino" }
if ((Get-Item -LiteralPath $Origem -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "a origem ja e' uma juncao: $Origem" }
if (Test-Path -LiteralPath $antiga) { throw "ja existe $antiga : resolva antes (apagar depois de conferir, ou renomear de volta)" }
# 1) a copia em D: tem de ter tudo o que C: tem
$conf = & robocopy.exe $Origem $Destino /E /L /NJH /BYTES /NC /NDL /NFL /XJ /R:0 /W:0
$linha = $conf | Where-Object { $_ -match '^\s*Arquivos\s*:' } | Select-Object -First 1
if (-not $linha) { throw 'robocopy nao deu o resumo' }
$nums = [regex]::Matches($linha, '\d+') | ForEach-Object { [int]$_.Value }
# colunas: Total Copiada(=a copiar, em modo lista) Ignorada Incompativel Falha Extras
if ($nums.Count -lt 6 -or $nums[1] -ne 0 -or $nums[4] -ne 0) { throw "a copia em D: difere da original (total $($nums[0]), a copiar $($nums[1]), falha $($nums[4])): rode o robocopy de novo" }
"copia conferida: $($nums[0]) arquivos, 0 a copiar, 0 falha"
# 2) renomear (aqui falha se houver arquivo aberto dentro)
Rename-Item -LiteralPath $Origem -NewName "$nome.old-on-C"
try {
  # 3) juncao (mklink /J nao precisa de administrador dentro do perfil do usuario)
  $saida = & cmd.exe /c mklink /J "$Origem" "$Destino" 2>&1
  if ($LASTEXITCODE -ne 0) { throw "mklink: $saida" }
  # 4) conferencia
  $item = Get-Item -LiteralPath $Origem -Force
  if (-not ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'a juncao nao foi criada' }
  if ($item.Target -notcontains $Destino) { throw "a juncao aponta para $($item.Target), nao para $Destino" }
  $novo = (Get-ChildItem -LiteralPath $Origem -Force | Measure-Object).Count
  $direto = (Get-ChildItem -LiteralPath $Destino -Force | Measure-Object).Count
  if ($novo -ne $direto) { throw "a juncao lista $novo itens e o destino tem $direto" }
  $prova = Join-Path $Origem 'zcode-juncao-prova.tmp'
  [IO.File]::WriteAllText($prova, 'prova')
  if (-not (Test-Path -LiteralPath (Join-Path $Destino 'zcode-juncao-prova.tmp'))) { throw 'um arquivo criado pelo caminho de C: nao apareceu em D:' }
  Remove-Item -LiteralPath $prova
  "OK: $Origem agora e' uma juncao para $Destino ($novo itens). A original ficou em $antiga"
} catch {
  $erro = $_.Exception.Message
  if (Test-Path -LiteralPath $Origem) { cmd.exe /c rmdir "$Origem" | Out-Null }
  Rename-Item -LiteralPath $antiga -NewName $nome
  throw "a troca nao deu certo e a original voltou ao lugar: $erro"
}
