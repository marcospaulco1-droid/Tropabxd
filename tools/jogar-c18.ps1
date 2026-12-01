# Abre o jogo pela arvore C18 (nvidiafork16) com o menu F1 salvo aplicado. O JOGAR.bat chama este script: e' a BASE
# OFICIAL DO JOGADOR desde 30/11 a noite (pedido explicito do jogador, depois das runs 220700 e 221409); as launchers
# C11, C12, C13 e C14 ficam como referencia.
# A C18 = a C14 (main do fork de 30/11 + nossos consertos + PRs #4148 #4138 #4144 #4161 #4493) + seis PRs novos do fork:
# #4635 (quadros mostrados em ritmo parelho: menos quadros longos e curtos alternados), #4639 (workers do
# DirectStorage: 3 em prioridade normal em vez de 12), #4644 (espera de residencia so' para texturas - as esperas
# cairam de 31-34 mil por run (6,5 s parados) para 800 (0,14 s) - e o estoque de buffers de 64 KiB reposto),
# #4653 (write-watch pede so' as linhas escritas), #4650 (copias de 64 MB ou mais comparadas so' onde houve escrita
# recente), #4655 (fila de desenho em prioridade alta).
# Medido em 30/11 (runs 220700 e 221409, zero falhas, PC com 34-38% de carga externa): na comparacao pela mesma carga
# com a C14, o preparo do fio que submete caiu de 30,9 para 24,5 ms, a copia de volta de 9,9 para 8,2, o pouso da relay
# de 13,4 para 10,4, as amostras abaixo de 15 fps de 6 para 3 e o piscar para 2 em 190 (o melhor do dia). Por faixa de
# draws (2-4 mil / 4-6 mil): 19,0-19,6 / 16,8-18,7 contra 18,1-19,2 / 15,2-20,2 da C14 - ganho de 0,4 a 1,6 fps nas
# faixas pesadas, dentro do ruido da carga externa. A C14 fez 20,8 com o PC a 26% (run 202907).
# O ambiente e' o efetivo da run 20261130-221409 (launch.json): o da C12 + os tres padroes do PR #4138 desligados
# (VICTORY_SWEEP_AHEAD=0;VICTORY_REAPER=0;VICTORY_ASYNC_SWEEP=0) num CPU de 6 nucleos; o menu F1 salva em
# %LOCALAPPDATA%\victory\victory-settings.txt (VICTORY_MENU_*), traduzido aqui como o play-foxhound fazia.
# AVISO MEDIDO EM 30/11: o jogo roda em prioridade normal aqui; um programa pesado ao lado (o Chrome do jogador
# chegou a 45% do CPU do PC) tira 2-3 fps - feche antes de jogar.
param([switch]$NoMenu)

$ErrorActionPreference = 'Stop'
$ws  = 'D:\VIctoryWorkspace'
$exe = "$ws\target-nvidia-fork16\diag\victory.exe"
$game = "$ws\game\GTA6.Xbox.v1.0.2.1-<jogo>\game_scarlett_master.exe"
$tree = "$ws\wt-nvidia-fork16"

# A base: o ambiente efetivo da H76 (a C18)
$base = Get-Content (Join-Path $ws 'runs\20261130-221409\launch.json') -Raw | ConvertFrom-Json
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
$env:VICTORY_CACHE_DIR = 'D:\victory-data\cache-nvidia-fork16'

Write-Host "GTA VI pela camada VIctory C18 (nvidiafork16 - BASE OFICIAL): $exe"
Write-Host "Menu F1 salvo aplicado: res=$Res dlss=$Dlss framegen=$(if ($FrameGen) { $timesWanted } else { 'off' }) fg_type=$FgType"
Write-Host "Se o Chrome estiver aberto com algo pesado, feche: o jogo perde nucleos para ele."
Write-Host "Fecha esta janela para encerrar o jogo."
Set-Location $tree
& $exe run $game --execute
exit $LASTEXITCODE
