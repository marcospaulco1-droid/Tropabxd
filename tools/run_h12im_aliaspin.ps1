$ErrorActionPreference = 'Stop'
Set-Location 'D:\VIctoryWorkspace'

& 'D:\VIctoryWorkspace\pipeline.ps1' `
    -Tree coolfoxaliaspin `
    -CandidateVisual `
    -Mode play `
    -ControlRun '20261128-174842' `
    -MaxSeconds 180 `
    -NoBuild `
    -Switches 'VICTORY_BVH_BUILDER=1;VICTORY_ACTIVATE_RAYS=1;VICTORY_FILL_TITLE=1' `
    -Note 'H12im repeticao quente: pin de alias apenas; comparar blocos e reuploads sem mudar qualidade ou RT'

exit $LASTEXITCODE
