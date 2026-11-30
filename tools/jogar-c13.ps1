# Abre o jogo pela arvore C13 (nvidiafork11: a C12 + os PRs #4148 #4138 #4144 #4161 da noite de 30/11, com os TRES
# padroes que o PR #4138 virou DESLIGADOS) com o menu F1 salvo aplicado. O JOGAR-C13.bat chama este script; e' a
# CANDIDATA mais nova - a base oficial segue sendo a C11 (JOGAR-C11.bat) ate o jogador pedir a troca (AGENTS.md).
# Medido em 30/11 (runs 182721 e 183913, RT por hardware, nada deixado de fora): mediana 19,1 e 19,6 - a C12 fez
# 17,9-18,8 nas mesmas condicoes - , zero falhas. Os quatro PRs nao dao fps neste PC; o que da e' NAO ligar os fios
# de fundo do #4138 (VICTORY_SWEEP_AHEAD, VICTORY_REAPER, VICTORY_ASYNC_SWEEP) numa maquina de 6 nucleos: com os
# tres ligados (como o fork entrega) a mesma arvore fez 17,6 (run 181503).
# O ambiente e' o efetivo da run 20261130-183913 (launch.json): o da C12 mais os tres switches em 0; o menu F1
# salva em %LOCALAPPDATA%\victory\victory-settings.txt (VICTORY_MENU_*), traduzido aqui como o play-foxhound fazia.
# AVISO MEDIDO EM 30/11: o jogo roda em prioridade normal aqui; se o Chrome (aba pesada) estiver aberto ele tira
# nucleos do jogo - com o jogo FECHADO o processo de GPU do Chrome mediu 45% do CPU do PC.
param([switch]$NoMenu)

$ErrorActionPreference = 'Stop'
$ws  = 'D:\VIctoryWorkspace'
$exe = "$ws\target-nvidia-fork11\diag\victory.exe"
$game = "$ws\game\GTA6.Xbox.v1.0.2.1-<jogo>\game_scarlett_master.exe"
$tree = "$ws\wt-nvidia-fork11"

# A base: o ambiente efetivo da H57 (a segunda amostra da C13 com os padroes do #4138 desligados)
$base = Get-Content (Join-Path $ws 'runs\20261130-183913\launch.json') -Raw | ConvertFrom-Json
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
$env:VICTORY_CACHE_DIR = 'D:\victory-data\cache-nvidia-fork11'

Write-Host "GTA VI pela camada VIctory C13 (nvidiafork11: a C12 + 4 PRs, fios de fundo do #4138 desligados - CANDIDATA; a base oficial e' a C11): $exe"
Write-Host "Menu F1 salvo aplicado: res=$Res dlss=$Dlss framegen=$(if ($FrameGen) { $timesWanted } else { 'off' }) fg_type=$FgType"
Write-Host "Se o Chrome estiver aberto com algo pesado, feche: o jogo perde nucleos para ele."
Write-Host "Fecha esta janela para encerrar o jogo."
Set-Location $tree
& $exe run $game --execute
exit $LASTEXITCODE
