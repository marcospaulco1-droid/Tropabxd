$ErrorActionPreference = 'Stop'

$workspace = Split-Path -Parent $PSScriptRoot
Set-Location $workspace

& "$workspace\pipeline.ps1" `
  -NoBuild `
  -TreeName coolfoxpages `
  -Mode diag `
  -ShaderAuditAll `
  -ShaderAuditNoPipelines `
  -ShaderProbeJobs 2 `
  -Note 'H12gh: auditoria global completa de emissao e validacao DXIL sem PSO'

exit $LASTEXITCODE
