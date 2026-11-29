$ErrorActionPreference = 'Stop'

$workspace = Split-Path -Parent $PSScriptRoot
Set-Location $workspace

& "$workspace\pipeline.ps1" `
  -TreeName coolfox `
  -Mode play `
  -ConsoleProfile series-x `
  -ManualClose `
  -Switches 'VICTORY_THIN=0;VICTORY_JOIN_PARTS=1' `
  -Note 'H12gj: A/B NVIDIA da lista direta; desligar thin e joins para preservar pele e ordem de submissions'

exit $LASTEXITCODE
