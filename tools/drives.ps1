# Discos, particoes e espaco livre (so' leitura).
Get-CimInstance Win32_LogicalDisk | Where-Object DriveLetter | ForEach-Object {
  '{0}  {1,7:N1} GB no total  {2,7:N1} GB livres  {3}' -f $_.DeviceID, ($_.Size / 1e9), ($_.FreeSpace / 1e9), $_.VolumeName
}
''
Get-Partition | Where-Object DriveLetter | ForEach-Object {
  '{0}  disco {1}  {2,7:N1} GB' -f $_.DriveLetter, $_.DiskNumber, ($_.Size / 1e9)
}
''
Get-PhysicalDisk | ForEach-Object { 'disco {0}: {1}  {2}  {3:N0} GB' -f $_.DeviceId, $_.FriendlyName, $_.MediaType, ($_.Size / 1e9) }
''
# Arquivos de sistema na raiz de C: (memoria virtual, hibernacao): o jogador quer tudo em D:
foreach ($n in 'pagefile.sys', 'swapfile.sys', 'hiberfil.sys') {
  $f = Get-Item -LiteralPath (Join-Path 'C:\' $n) -Force -ErrorAction SilentlyContinue
  if ($f) { '{0}: {1:N2} GB' -f $n, ($f.Length / 1e9) } else { "${n}: nao existe em C:\" }
}
Get-CimInstance Win32_PageFileUsage | ForEach-Object { 'pagefile em uso: {0}  {1} MB alocados, {2} MB em uso' -f $_.Name, $_.AllocatedBaseSize, $_.CurrentUsage }
