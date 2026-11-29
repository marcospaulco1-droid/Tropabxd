$ErrorActionPreference = 'Stop'

& "$PSScriptRoot\..\pipeline.ps1" `
  -TreeName coolfoxxor `
  -Mode diag `
  -ConsoleProfile series-x `
  -WarmOnly `
  -AcceptFreeze `
  -Note 'H12gm: validar CoolFox com tile XOR Series X para heightmap R32 da agua, sem abrir jogo'

exit $LASTEXITCODE
