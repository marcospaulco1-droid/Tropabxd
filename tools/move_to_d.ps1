# Muda pastas de C: para D: sem quebrar caminho nenhum: copia, confere, troca a original por uma juncao (junction)
# para a copia em D: e so' entao apaga a original. Para o jogador, que quer tudo em D: (29/11/2026).
#
#   powershell -File tools\move_to_d.ps1 -Lista runs\state\mover-para-d.txt [-ManterOriginal]
#
# O arquivo da lista tem uma pasta por linha, no formato  origem|destino  (destino em D:; comentarios com #):
#   C:\Users\<usuario>\AppData\Local\pip\cache|D:\Caches\pip
# Para cada linha, nesta ordem:
#   1. se a origem ja e' uma juncao para o destino, nada a fazer;
#   2. robocopy copia a origem para o destino (retoma se ja comecou); falha tem de dar 0;
#   3. segunda passada em modo lista: 0 a copiar e 0 falha, senao alguem esta escrevendo ali e a pasta fica
#      para outra hora (nada e' trocado);
#   4. a original e' renomeada para <nome>.old-on-C (aqui recusa se houver arquivo aberto dentro), a juncao e'
#      criada no lugar dela e conferida (alvo, contagem de itens, arquivo de prova indo de C: para D:); se a
#      juncao nao sair, a original volta ao nome dela;
#   5. com -ManterOriginal a .old-on-C fica; sem ele ela e' apagada (o que e' logo conferido).
# Nada e' apagado antes de a copia estar conferida e a juncao funcionando. O diario de cada copia fica em
# runs\state\robocopy-<nome>.log.
param([Parameter(Mandatory)][string]$Lista, [switch]$ManterOriginal)
$ErrorActionPreference = 'Continue'
$ws = 'D:\VIctoryWorkspace'
$diario = Join-Path $ws 'runs\state'

function Resumo([string[]]$saida, [string]$rotulo) {
  # linha do resumo do robocopy em portugues: "<rotulo>:  Total Copiada Ignorada Incompativel Falha Extras".
  # E' a ULTIMA linha com o rotulo: sem /NJH o cabecalho traz "Arquivos: *.*" (o filtro) antes do resumo, e ler
  # aquela dava "sem resumo" (29/11 19:07: a primeira passada copiou tudo e nao trocou nada).
  $l = $saida | Where-Object { $_ -match ("^\s*" + [regex]::Escape($rotulo) + "\s*:") } | Select-Object -Last 1
  if (-not $l) { return $null }
  return @([regex]::Matches($l, '\d+') | ForEach-Object { [int64]$_.Value })
}

function Copia([string]$de, [string]$para, [string]$log) {
  $null = New-Item -ItemType Directory -Force -Path $para
  # (/TEE: com /LOG sozinho o robocopy nao escreve nada no console, e o resumo e' lido do console - sem ele a
  #  primeira passada de 29/11 copiou tudo e nao trocou nada, "robocopy sem resumo")
  $saida = & robocopy.exe $de $para /E /COPY:DAT /DCOPY:DAT /R:2 /W:2 /XJ /MT:16 /NP /NFL /NDL /TEE "/LOG:$log" 2>&1
  $codigo = $LASTEXITCODE
  $a = Resumo $saida 'Arquivos'; $b = Resumo $saida 'Bytes'
  if ($null -eq $a -or $a.Count -lt 6) { return @{ ok = $false; texto = 'robocopy sem resumo (codigo ' + $codigo + ')' } }
  $giB = if ($b -and $b.Count -ge 2) { [math]::Round($b[1] / 1GB, 2) } else { 0 }
  $ok = ($a[4] -eq 0) -and ($codigo -lt 8)
  return @{ ok = $ok; texto = ('{0} arquivos ({1} copiados), {2} GiB, falha {3}' -f $a[0], $a[1], $giB, $a[4]) }
}

function EmDia([string]$de, [string]$para) {
  $saida = & robocopy.exe $de $para /E /L /NJH /BYTES /NC /NDL /NFL /XJ /R:0 /W:0 2>&1
  $a = Resumo $saida 'Arquivos'
  if ($null -eq $a -or $a.Count -lt 6) { return $false }
  return ($a[1] -eq 0 -and $a[4] -eq 0)
}

$linhas = Get-Content -LiteralPath $Lista -Encoding UTF8 | Where-Object { $_.Trim() -and -not $_.Trim().StartsWith('#') }
$resultados = @()
$numero = 0
foreach ($linha in $linhas) {
  $numero++
  $parts = $linha -split '\|'
  if ($parts.Count -ne 2) { $resultados += [pscustomobject]@{ Origem = $linha; GB = ''; Resultado = 'linha sem origem|destino' }; continue }
  $origem = $parts[0].Trim().TrimEnd('\'); $destino = $parts[1].Trim().TrimEnd('\')
  if (-not $origem.StartsWith('C:\', [StringComparison]::OrdinalIgnoreCase) -or -not $destino.StartsWith('D:\', [StringComparison]::OrdinalIgnoreCase)) {
    $resultados += [pscustomobject]@{ Origem = $origem; GB = ''; Resultado = 'pulada: so' + "'" + ' C: para D:' }; continue
  }
  if ($destino.StartsWith($origem + '\', [StringComparison]::OrdinalIgnoreCase) -or $origem.StartsWith($destino + '\', [StringComparison]::OrdinalIgnoreCase)) {
    $resultados += [pscustomobject]@{ Origem = $origem; GB = ''; Resultado = 'pulada: uma pasta dentro da outra' }; continue
  }
  if (-not (Test-Path -LiteralPath $origem -PathType Container)) { $resultados += [pscustomobject]@{ Origem = $origem; GB = ''; Resultado = 'nao existe' }; continue }
  $item = Get-Item -LiteralPath $origem -Force
  if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
    $resultados += [pscustomobject]@{ Origem = $origem; GB = ''; Resultado = if ($item.Target -contains $destino) { 'ja e juncao para o destino' } else { "ja e juncao para $($item.Target -join ','): nao mexi" } }
    continue
  }
  $nome = Split-Path $origem -Leaf
  $antiga = Join-Path (Split-Path $origem -Parent) "$nome.old-on-C"
  if (Test-Path -LiteralPath $antiga) { $resultados += [pscustomobject]@{ Origem = $origem; GB = ''; Resultado = "existe $antiga de uma tentativa anterior: resolver antes" }; continue }
  Write-Output "[$(Get-Date -Format HH:mm:ss)] $numero de $($linhas.Count): $origem -> $destino"
  # 2) copia
  $c = Copia $origem $destino (Join-Path $diario "robocopy-$nome.log")
  if (-not $c.ok) { $resultados += [pscustomobject]@{ Origem = $origem; GB = ''; Resultado = 'copia com falha, nada trocado: ' + $c.texto }; continue }
  # 3) segunda passada: nada mudou durante a copia?
  if (-not (EmDia $origem $destino)) { $c2 = Copia $origem $destino (Join-Path $diario "robocopy-$nome-2.log"); if (-not (EmDia $origem $destino)) { $resultados += [pscustomobject]@{ Origem = $origem; GB = ''; Resultado = 'algo escreve na pasta durante a copia (em uso?): nada trocado, ' + $c.texto }; continue } }
  $gb = [math]::Round(((Get-ChildItem -LiteralPath $destino -Recurse -Force -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum) / 1e9, 2)
  # 4) troca
  try {
    Rename-Item -LiteralPath $origem -NewName "$nome.old-on-C" -ErrorAction Stop
    $feita = $false
    try {
      $saida = & cmd.exe /c mklink /J "$origem" "$destino" 2>&1
      if ($LASTEXITCODE -ne 0) { throw "mklink: $saida" }
      $j = Get-Item -LiteralPath $origem -Force
      if (-not ($j.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'a juncao nao foi criada' }
      if (@($j.Target) -notcontains $destino) { throw "a juncao aponta para $($j.Target -join ',')" }
      if ((Get-ChildItem -LiteralPath $origem -Force | Measure-Object).Count -ne (Get-ChildItem -LiteralPath $destino -Force | Measure-Object).Count) { throw 'a juncao nao lista o que o destino tem' }
      $prova = Join-Path $origem 'zcode-juncao-prova.tmp'
      [IO.File]::WriteAllText($prova, 'prova')
      if (-not (Test-Path -LiteralPath (Join-Path $destino 'zcode-juncao-prova.tmp'))) { throw 'um arquivo criado pelo caminho de C: nao apareceu em D:' }
      Remove-Item -LiteralPath $prova
      $feita = $true
    } catch {
      if (Test-Path -LiteralPath $origem) { & cmd.exe /c rmdir "$origem" | Out-Null }
      Rename-Item -LiteralPath $antiga -NewName $nome
      throw "a troca nao deu certo e a original voltou ao lugar: $($_.Exception.Message)"
    }
  } catch {
    $resultados += [pscustomobject]@{ Origem = $origem; GB = $gb; Resultado = 'pasta em uso (arquivo aberto dentro), nada trocado: ' + $_.Exception.Message.Split([char]10)[0] }
    continue
  }
  # 5) apagar a original
  $fim = "juncao feita; $gb GB em D:; $($c.texto)"
  if (-not $ManterOriginal) {
    Remove-Item -LiteralPath $antiga -Recurse -Force -ErrorAction SilentlyContinue
    if (Test-Path -LiteralPath $antiga) { $fim += "; RESTOU em $antiga (arquivo aberto na hora de apagar)" } else { $fim += '; original apagada' }
  } else { $fim += "; original mantida em $antiga" }
  $resultados += [pscustomobject]@{ Origem = $origem; GB = $gb; Resultado = $fim }
}
''
$resultados | ForEach-Object { '{0,8} GB  {1}' -f $_.GB, $_.Origem; "          -> $($_.Resultado)" }
''
'C: livres agora: {0:N1} GB' -f ((Get-PSDrive C).Free / 1e9)
