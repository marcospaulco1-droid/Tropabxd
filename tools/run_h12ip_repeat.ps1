$ErrorActionPreference = 'Stop'
Set-Location 'D:\VIctoryWorkspace'

& 'D:\VIctoryWorkspace\pipeline.ps1' `
    -Tree coolfox `
    -Mode play `
    -ControlRun '20261128-174842' `
    -MaxSeconds 180 `
    -NoBuild `
    -Switches 'VICTORY_BVH_BUILDER=1;VICTORY_ACTIVATE_RAYS=1;VICTORY_FILL_TITLE=1;VICTORY_INDIRECT_BATCH=2' `
    -Note 'H12ip repeticao quente: batch indirect=2 sem outra mudanca; confirmar ganho e integridade visual'

exit $LASTEXITCODE
