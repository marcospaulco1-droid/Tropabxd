# sysmon.ps1 - amostra o sistema a cada 2 s enquanto o processo da run existir. Lancado pelo pipeline.ps1.
# Serve para responder com numeros "por que o PC inteiro engasga": CPU cheia, RAM, GPU ocupada ou VRAM estourada.
param([Parameter(Mandatory)][int]$ProcId, [Parameter(Mandatory)][string]$Out)
$inv = [Globalization.CultureInfo]::InvariantCulture
$cores = [Environment]::ProcessorCount
'hora,cpu_total,cpu_victory,ram_livre_gb,victory_gb,gpu_util,vram_mib,faltas_pag_s' | Set-Content $Out -Encoding ASCII
$prevCpu = $null; $prevAt = $null
while ($true) {
  $p = Get-Process -Id $ProcId -ErrorAction SilentlyContinue
  if (-not $p) { break }
  $now = Get-Date
  $cpuV = 0.0
  try {
    $t = $p.TotalProcessorTime.TotalSeconds
    if ($null -ne $prevCpu) { $cpuV = 100.0 * ($t - $prevCpu) / (($now - $prevAt).TotalSeconds * $cores) }
    $prevCpu = $t; $prevAt = $now
  } catch {}
  $cpuT = 0; $avail = 0; $pf = 0
  try { $cpuT = (Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'").PercentProcessorTime } catch {}
  try { $m = Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory; $avail = $m.AvailableMBytes / 1024.0; $pf = $m.PageFaultsPersec } catch {}
  $gu = 0; $vr = 0
  try { $g = (& nvidia-smi --query-gpu=utilization.gpu,memory.used --format=csv,noheader,nounits 2>$null) -split ','; $gu = [int]$g[0]; $vr = [int]$g[1] } catch {}
  $ws = 0.0; try { $ws = $p.WorkingSet64 / 1GB } catch {}
  ([string]::Format($inv, '{0:HH:mm:ss},{1},{2:F1},{3:F1},{4:F1},{5},{6},{7}', $now, $cpuT, $cpuV, $avail, $ws, $gu, $vr, $pf)) | Add-Content $Out -Encoding ASCII
  Start-Sleep -Milliseconds 1500
}
