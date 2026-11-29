# Tamanho ocupado em disco de pastas (so' leitura: robocopy em modo lista, sem copiar nada).
#   powershell -File survey_c.ps1 -Pastas C:\Users,C:\Windows          (uma por vez, todas no nivel dado)
#   powershell -File survey_c.ps1 -Nivel C:\                            (cada subpasta direta de C:\)
#   powershell -File survey_c.ps1 -Profundo 2 -Nivel C:\Users\<usuario>       (duas profundidades)
# Pula juncoes e links (XJ) para nao contar duas vezes nem entrar em loop. Pastas sem acesso aparecem com -1.
param([string[]]$Pastas = @(), [string]$Nivel = '', [int]$Profundo = 1, [switch]$ArquivosRaiz)
$ErrorActionPreference = 'Continue'

function Tamanho([string]$pasta) {
  if (-not (Test-Path -LiteralPath $pasta -PathType Container)) { return $null }
  # (resumo em portugues: "    Bytes:   123456   123456 ..." - a primeira coluna e' o total; o texto vem sem separador com /BYTES,
  #  mas tiramos qualquer ponto por via das duvidas)
  $res = & robocopy.exe $pasta 'NULL' /L /S /NJH /BYTES /NC /NDL /NFL /XJ /R:0 /W:0 2>$null
  foreach ($l in $res) { if ($l -match '^\s*Bytes\s*:\s*([\d\.]+)') { return [int64]($Matches[1] -replace '\D', '') } }
  return -1
}

function Listar([string]$base, [int]$resta) {
  $itens = foreach ($d in (Get-ChildItem -LiteralPath $base -Directory -Force -ErrorAction SilentlyContinue | Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) })) {
    $b = Tamanho $d.FullName
    [pscustomobject]@{ GB = if ($b -ge 0) { [math]::Round($b / 1e9, 2) } else { -1 }; Pasta = $d.FullName; Caminho = $d.FullName; Arquivo = $false }
  }
  if ($ArquivosRaiz) {
    $f = Get-ChildItem -LiteralPath $base -File -Force -ErrorAction SilentlyContinue | Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) }
    foreach ($x in $f) { $itens += [pscustomobject]@{ GB = [math]::Round($x.Length / 1e9, 2); Pasta = $x.FullName + '  (arquivo)'; Caminho = $x.FullName; Arquivo = $true } }
  }
  $itens | Where-Object { $_.GB -ge 0.3 -or $_.GB -eq -1 } | Sort-Object GB -Descending | ForEach-Object { '{0,9:N2} GB  {1}' -f $_.GB, $_.Pasta }
  if ($resta -gt 1) {
    foreach ($i in ($itens | Where-Object { $_.GB -ge 3 -and -not $_.Arquivo } | Sort-Object GB -Descending)) {
      ''
      "== $($i.Caminho)"
      Listar $i.Caminho ($resta - 1)
    }
  }
}

# (-File entrega "a,b,c" como um texto so': separamos aqui)
$Pastas = @($Pastas | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
if ($Pastas.Count) {
  foreach ($p in $Pastas) { $b = Tamanho $p; if ($null -eq $b) { "   (nao existe)  $p" } else { '{0,9:N2} GB  {1}' -f ($b / 1e9), $p } }
}
if ($Nivel) { Listar $Nivel $Profundo }
