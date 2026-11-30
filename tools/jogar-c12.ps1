# Abre o jogo pela arvore C12 (nvidiafork10: main do fork de 30/11 + nossos consertos, RT POR HARDWARE) com o
# menu F1 salvo aplicado. O JOGAR-C12.bat chama este script; e' a CANDIDATA - a base oficial segue sendo a C11
# (JOGAR-C11.bat) ate o jogador pedir a troca (AGENTS.md, decisao de 26/11).
# Medido em 30/11 (runs 164234, 164858 e 170520, nativo 1440p, sem geracao de quadros): mediana 18,8, 17,9 e 18,3 (C11: 17,5),
# zero falhas, mar claro (luz da agua), arvores no lugar, RT ligado nos nucleos da placa (VICTORY_HW_RT=1), e NADA
# deixado de fora (a relocalizacao de rostos e a nevoa de calor correm, como o jogador pediu).
# O ambiente e' o efetivo da run 20261130-170520 (launch.json), ja com o conjunto da arvore; o menu F1 salva em
# %LOCALAPPDATA%\victory\victory-settings.txt (VICTORY_MENU_*), traduzido aqui como o play-foxhound fazia.
param([switch]$NoMenu)

$ErrorActionPreference = 'Stop'
$ws  = 'D:\VIctoryWorkspace'
$exe = "$ws\target-nvidia-fork10\diag\victory.exe"
$game = "$ws\game\GTA6.Xbox.v1.0.2.1-<jogo>\game_scarlett_master.exe"
$tree = "$ws\wt-nvidia-fork10"

# A base: o ambiente efetivo da H53 (a run da C12 com nada deixado de fora)
$base = Get-Content (Join-Path $ws 'runs\20261130-170520\launch.json') -Raw | ConvertFrom-Json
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
$env:VICTORY_CACHE_DIR = 'D:\victory-data\cache-nvidia-fork10'

Write-Host "GTA VI pela camada VIctory C12 (nvidiafork10, RT por hardware - CANDIDATA; a base oficial e' a C11): $exe"
Write-Host "Menu F1 salvo aplicado: res=$Res dlss=$Dlss framegen=$(if ($FrameGen) { $timesWanted } else { 'off' }) fg_type=$FgType"
Write-Host "Fecha esta janela para encerrar o jogo."
Set-Location $tree
& $exe run $game --execute
exit $LASTEXITCODE
