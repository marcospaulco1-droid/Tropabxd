# Abre o jogo pela arvore C19 (nvidiafork17) na MELHOR CONFIGURACAO MEDIDA para o jogador testar (30/11 23:45, pedido:
# "configure o jogar bat com o melhor run possivel pra eu testar"). O JOGAR.bat chama este script.
#
# O QUE ESTA LIGADO (tudo medido no pipeline, run 20261130-232634 = H85, zero falhas; e 20261130-232056 = H84 sem o FG):
#   - C19: main do fork de 30/11 + os consertos nossos + os PRs do fork que ganharam numero aqui (a base nativa fez
#     22,3 / 21,8 / 21,5 fps com o PC quieto; a C11 de manha fazia 17,5).
#   - RT por hardware (VICTORY_HW_RT=1), luz da agua, nada deixado de fora.
#   - Cache de DirectStorage (VICTORY_DSTORAGE_CACHE=all): as leituras repetidas voltam decodificadas do disco - as
#     texturas chegam mais cedo nas sessoes seguintes (em D:\victory-data\cache-nvidia-fork17\dstorage; teto 150 GB).
#   - DLSS Quality (VICTORY_DLSS=1, modo quality: cena de 1706x960 reescalada para 1440p) - nativo 22,5 fps.
#   - Geracao de quadros 3x do DLSS (VICTORY_FRAMEGEN=1, X=3): ~66 fps NA TELA a partir dos 22 nativos. O gerado
#     nao e' fps de jogo de verdade: a resposta de controle e' a dos 22 nativos.
#   - TELA CHEIA sem borda (VICTORY_FULLSCREEN=1) - pedido do jogador; o pipeline media em janela.
# O QUE FICA DE FORA, por enquanto: o modo nativo 1080p (27,8 fps na unica run, melhor imagem que o DLSS) - o
#   processo caiu aos 112 s nessa run com "a host command list did not close"; so' entra no launcher depois de
#   entendido. O menu F1 (salvo em %LOCALAPPDATA%\victory\victory-settings.txt) continua valendo por cima daqui: e'
#   nele que se troca resolucao, DLSS e geracao de quadros.
param([switch]$NoMenu, [switch]$Janela)

$ErrorActionPreference = 'Stop'
$ws  = 'D:\VIctoryWorkspace'
$exe = "$ws\target-nvidia-fork17\diag\victory.exe"
$game = "$ws\game\GTA6.Xbox.v1.0.2.1-<jogo>\game_scarlett_master.exe"
$tree = "$ws\wt-nvidia-fork17"

# A base: o ambiente efetivo da H85 (C19 + DLSS Quality + geracao de quadros 3x)
$base = Get-Content (Join-Path $ws 'runs\20261130-232634\launch.json') -Raw | ConvertFrom-Json
foreach ($p in $base.environment.PSObject.Properties) {
    if ($null -ne $p.Value -and "$($p.Value)" -ne '') { Set-Item "env:$($p.Name)" "$($p.Value)" }
}

# O menu F1 salvo: a mesma traducao que o launcher do fork faz (victory-settings.txt)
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
if ($Res -eq '1440') { Remove-Item Env:VICTORY_RENDER_1080P -ErrorAction SilentlyContinue }   # nativo 1440p quebra o titulo nas arvores atuais (H81): fica o modo 4K do jogo
elseif ($Res -eq '1080to1440') { $env:VICTORY_RENDER_1080P = '1' }

# DLSS e frame generation (o SDK da NVIDIA em D:\sdk)
$sl = 'D:\sdk\nvidia\Streamline\bin\x64'
if ($Dlss -ne 'off' -and (Test-Path (Join-Path $sl 'sl.interposer.dll'))) {
    $env:VICTORY_DLSS = '1'; $env:VICTORY_DLSS_MODE = $Dlss; $env:VICTORY_STREAMLINE_DIR = $sl
    if ($FrameGen) {
        $env:VICTORY_FRAMEGEN = '1'; $env:VICTORY_FRAMEGEN_X = [string]$timesWanted
        $env:VICTORY_TEXTURE_ROOM_PERCENT = if ($timesWanted -gt 2) { '74' } else { '80' }
        $env:VICTORY_FRAMEGEN_ROOM_RESERVE = '1'
    } else { Remove-Item Env:VICTORY_FRAMEGEN -ErrorAction SilentlyContinue; $env:VICTORY_TEXTURE_ROOM_PERCENT = '86' }
} else {
    Remove-Item Env:VICTORY_DLSS, Env:VICTORY_FRAMEGEN -ErrorAction SilentlyContinue
    $env:VICTORY_TEXTURE_ROOM_PERCENT = '86'
    Write-Host "DLSS desligado (menu off ou SDK ausente em $sl)"
}

# Tela cheia sem borda (o menu F1 pode desligar: VICTORY_FULLSCREEN vazio la' nao manda aqui; use -Janela)
if ($Janela) { $env:VICTORY_FULLSCREEN = '0' } else { $env:VICTORY_FULLSCREEN = '1' }

# Menos "textura some e volta" (PR #4602 do fork; medido na H86): enquanto a textura nova de uma ranhura sobe, a
# ranhura segue mostrando a que mostrava (qualquer uma da mesma dimensao) em vez do cinza neutro: as mostragens da
# neutra caíram de 173.974 para 64.584-73.587 por run (-57%), zero falhas em tres runs.
$env:VICTORY_KEEP_SHOWN = '2'

# Rastro dos ultimos comandos traduzidos de cada fio (nosso): se o jogo cair com "a host command list did not
# close" (3 vezes em ~70 runs hoje, entre 106 e 133 s de mundo), o log diz quais foram os ultimos comandos do fio
# que falhou - sem isto o dump nao nomeia o comando. Custo: uma escrita por comando numa memoria por fio.
$env:VICTORY_LIST_TAIL = '512'

# Sem TERM de shell Unix (a regra 7b: ANSI quebra o analyze)
Remove-Item Env:TERM -ErrorAction SilentlyContinue
$env:NO_COLOR = '1'
$env:VICTORY_CACHE_DIR = 'D:\victory-data\cache-nvidia-fork17'

Write-Host "GTA VI pela camada VIctory C19 (nvidiafork17) - DLSS $Dlss, geracao de quadros $(if ($FrameGen) { $timesWanted } else { 'off' })x, $(if ($Janela) { 'janela' } else { 'tela cheia' }) - BASE OFICIAL"
Write-Host "Se o Chrome estiver aberto com algo pesado, feche: o jogo perde nucleos para ele."
Write-Host "Fecha a janela do jogo (Alt+F4) para encerrar."
Set-Location $tree
& $exe run $game --execute
exit $LASTEXITCODE
