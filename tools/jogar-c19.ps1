# Abre o jogo pela arvore C19 (nvidiafork17) com o menu F1 salvo aplicado. O JOGAR.bat chama este script: e' a BASE
# OFICIAL DO JOGADOR desde 30/11 23:00 (tres runs 223232, 223809 e 224500: 22,3 / 21,8 / 21,5 com o PC quieto, zero
# falhas); as launchers C11, C12, C13, C14 e C18 ficam como referencia.
# A C19 = a C18 (main do fork de 30/11 + nossos consertos + PRs #4148 #4138 #4144 #4161 #4493 #4635 #4639 #4644
# #4653 #4650 #4655) + tres commits do PR #4480 do fork ("Optimizations for RTX 5070 Ti + Ryzen 5 5600X"):
#   - VICTORY_DSTORAGE_CACHE=all (LIGADO): cache em disco, em <cache>\dstorage, das leituras decodificadas do
#     DirectStorage. No console a descompressao (zlib + BCPack) e' do hardware; aqui gastava uns 3 dos 12 fios do
#     CPU. A PRIMEIRA sessao decodifica e guarda (14 GB em 5 minutos; teto de 150 GB); das seguintes em diante as
#     leituras repetidas voltam prontas: e' o que faz as texturas chegarem mais cedo numa sessao repetida (H78, aos
#     30 s: 46,8 mil enviadas e 11,8 mil passadas por pagina nao mapeada, contra 38,6 mil e 19,9 mil da C14).
#   - VICTORY_PAGE_SKIP e VICTORY_SEND_COPIED_FIND entram no exe desligados (ainda nao medidos aqui).
# Medido em 30/11 (PC quieto, 16-21% de carga externa): mediana 22,3 / 21,8 / 21,5; por faixa de draws 2-4 mil:
# 22,4 / 21,6 / 22,4 e 4-6 mil: 21,5 / 21,3 / 20,5 (a C14 fez 19,2 / 20,2; a C11 17,5 de mediana). Quadro 45-46 ms.
# O ambiente e' o efetivo da run 20261130-224500 (launch.json): o da C12 + os tres padroes do PR #4138 desligados
# (VICTORY_SWEEP_AHEAD=0;VICTORY_REAPER=0;VICTORY_ASYNC_SWEEP=0) num CPU de 6 nucleos, mais o cache; o menu F1
# salva em %LOCALAPPDATA%\victory\victory-settings.txt (VICTORY_MENU_*), traduzido aqui como o play-foxhound fazia.
# AVISO MEDIDO EM 30/11: o jogo roda em prioridade normal aqui; um programa pesado ao lado (o Chrome do jogador
# chegou a 45% do CPU do PC) tira 2-3 fps - feche antes de jogar. O jogo usa os 12 fios do CPU (as runs do pipeline
# medem com 10, para deixar o PC solto).
param([switch]$NoMenu)

$ErrorActionPreference = 'Stop'
$ws  = 'D:\VIctoryWorkspace'
$exe = "$ws\target-nvidia-fork17\diag\victory.exe"
$game = "$ws\game\GTA6.Xbox.v1.0.2.1-<jogo>\game_scarlett_master.exe"
$tree = "$ws\wt-nvidia-fork17"

# A base: o ambiente efetivo da H79 (a C19 com o cache de DirectStorage ligado)
$base = Get-Content (Join-Path $ws 'runs\20261130-224500\launch.json') -Raw | ConvertFrom-Json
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
$env:VICTORY_CACHE_DIR = 'D:\victory-data\cache-nvidia-fork17'

Write-Host "GTA VI pela camada VIctory C19 (nvidiafork17, cache de DirectStorage ligado - BASE OFICIAL): $exe"
Write-Host "Menu F1 salvo aplicado: res=$Res dlss=$Dlss framegen=$(if ($FrameGen) { $timesWanted } else { 'off' }) fg_type=$FgType"
Write-Host "Se o Chrome estiver aberto com algo pesado, feche: o jogo perde nucleos para ele."
Write-Host "Fecha esta janela para encerrar o jogo."
Set-Location $tree
& $exe run $game --execute
exit $LASTEXITCODE
