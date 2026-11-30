# Abre o jogo pela arvore C14 (nvidiafork12: a C13 + o PR #4493 - a textura vigiada sem escrita e' conferida a cada 64
# quadros em vez de a cada 8, e os turnos de hash espalham por pagina) com o menu F1 salvo aplicado. O JOGAR-C14.bat
# chama este script; e' a CANDIDATA com o melhor numero medido neste PC - a base oficial segue sendo a C11
# (JOGAR-C11.bat) ate o jogador pedir a troca (AGENTS.md).
# Medido em 30/11 (run 202907 com o PC quieto: 26% do CPU ocupado fora do jogo): mediana 20,8 - a C13 fez 19,6 com
# 22% (H57) e 17,7 com 42% - , zero falhas; preparo do fio que submete 23,2 ms (C13: 29,3); refresco de texturas
# 2,4 ms (7,4). Com o Chrome pesado a C14 fez 17,9-18,1 (a C13 na mesma carga: 17,7): a carga fora do jogo decide
# mais do que a arvore - feche o que estiver pesado antes de jogar.
# O ambiente e' o efetivo da run 20261130-202907 (launch.json): o da C13 mais os tres padroes do PR #4138 desligados
# (VICTORY_SWEEP_AHEAD=0;VICTORY_REAPER=0;VICTORY_ASYNC_SWEEP=0) num CPU de 6 nucleos; o menu F1 salva em
# %LOCALAPPDATA%\victory\victory-settings.txt (VICTORY_MENU_*), traduzido aqui como o play-foxhound fazia.
param([switch]$NoMenu)

$ErrorActionPreference = 'Stop'
$ws  = 'D:\VIctoryWorkspace'
$exe = "$ws\target-nvidia-fork12\diag\victory.exe"
$game = "$ws\game\GTA6.Xbox.v1.0.2.1-<jogo>\game_scarlett_master.exe"
$tree = "$ws\wt-nvidia-fork12"

# A base: o ambiente efetivo da H67 (a C14 com o PC quieto: 20,8)
$base = Get-Content (Join-Path $ws 'runs\20261130-202907\launch.json') -Raw | ConvertFrom-Json
foreach ($p in $base.environment.PSObject.Properties) {
    if ($null -ne $p.Value -and "$($p.Value)" -ne '') { Set-Item "env:$($p.Name)" "$($p.Value)" }
}

# O menu F1 salvo: a mesma traducao que o play-foxhound faz (victory-settings.txt)
$menu = [ordered]@{}
$menuFile = Join-Path $env:LOCALAPPDATA 'victory\victory-settings.txt'
if (-not $NoMenu -and (Test-Path -LiteralPath $menuFile)) {
    foreach ($line in Get-Content -LiteralPath $menuFile) {
        if ($line -match '^\s*(VICTORY_[A-Z0-9_]+)\s*=(.*)$') { $menu[$Matches[1]] = $Matches[2].Trim() }
    }
}
$Res = '1440'; $Dlss = 'off'; $FrameGen = $false; $timesWanted = 2; $FgType = 'auto'
if ($menu['VICTORY_MENU_RES'] -in '1440', '1080to1440', '4k') { $Res = $menu['VICTORY_MENU_RES'] }
if ($menu['VICTORY_MENU_DLSS'] -in 'off', 'dlaa', 'quality', 'balanced', 'performance', 'ultraperformance') { $Dlss = $menu['VICTORY_MENU_DLSS'] }
if ($menu.Contains('VICTORY_MENU_FRAMEGEN')) { $FrameGen = $menu['VICTORY_MENU_FRAMEGEN'] -match '^[1-6]$'; if ($menu['VICTORY_MENU_FRAMEGEN'] -match '^[2-6]$') { $timesWanted = [int]$menu['VICTORY_MENU_FRAMEGEN'] } }
if ($menu['VICTORY_MENU_FG_TYPE'] -in 'auto', 'dlss', 'fsr') { $FgType = $menu['VICTORY_MENU_FG_TYPE'] }

# A resolucao pedida pelo menu (o launcher aplica depois do base)
if ($Res -eq '1440') { $env:VICTORY_NATIVE_1440P = '1' }
elseif ($Res -eq '1080to1440') { $env:VICTORY_RENDER_1080P = '1' }

# DLSS e frame generation (o SDK da NVIDIA em D:\sdk, onde baixamos)
$sl = 'D:\sdk\nvidia\Streamline\bin\x64'
if ($Dlss -ne 'off' -and (Test-Path (Join-Path $sl 'sl.interposer.dll'))) {
    $env:VICTORY_DLSS = '1'; $env:VICTORY_DLSS_MODE = $Dlss; $env:VICTORY_STREAMLINE_DIR = $sl
    if ($FrameGen) {
        $env:VICTORY_FRAMEGEN = '1'; $env:VICTORY_FRAMEGEN_X = [string]$timesWanted
        $env:VICTORY_TEXTURE_ROOM_PERCENT = if ($timesWanted -gt 2) { '74' } else { '80' }
        $env:VICTORY_FRAMEGEN_ROOM_RESERVE = '1'
    }
} else {
    Remove-Item Env:VICTORY_DLSS, Env:VICTORY_FRAMEGEN -ErrorAction SilentlyContinue
    Write-Host "DLSS desligado (menu off ou SDK ausente em $sl)"
}

# Sem TERM de shell Unix (a regra 7b: ANSI quebra o analyze)
Remove-Item Env:TERM -ErrorAction SilentlyContinue
$env:NO_COLOR = '1'
$env:VICTORY_CACHE_DIR = 'D:\victory-data\cache-nvidia-fork12'

Write-Host "GTA VI pela camada VIctory C14 (nvidiafork12: a C13 + PR #4493 - CANDIDATA; a base oficial e' a C11): $exe"
Write-Host "Menu F1 salvo aplicado: res=$Res dlss=$Dlss framegen=$(if ($FrameGen) { $timesWanted } else { 'off' }) fg_type=$FgType"
Write-Host "Se o Chrome estiver aberto com algo pesado, feche: o jogo perde nucleos para ele."
Write-Host "Fecha esta janela para encerrar o jogo."
Set-Location $tree
& $exe run $game --execute
exit $LASTEXITCODE
