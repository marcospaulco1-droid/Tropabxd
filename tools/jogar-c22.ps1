# Abre o jogo pela arvore C22 (nvidiafork20) na MELHOR CONFIGURACAO MEDIDA para o jogador testar (01/12 02:20).
# A C22 e' a C19 (base oficial de 30/11 23:00) + tres consertos nossos da queda "a host command list did not close
# (0x80070057)" que acabou 4 de ~75 runs, sempre entre 106 e 133 s de mundo (H70, H83, H91, H93):
#   1. a copia de textura (CopyTextureRegion) segura o Arc das duas copias na placa ate' o fim da chamada - host_resource()
#      emprestava uma referencia de dentro de um Arc que ele mesmo soltava, e a copia morria quando outro fio a substituia
#      (mais niveis, crescida) ou a soltava por ociosidade (commits a216d59a2 / 558872b4a);
#   2. nenhuma copia e' gravada nomeando um subrecurso que a copia na placa nao tem (2387c491b) - o indice passava modulo
#      dos niveis e o Close recusava a lista.
# Mesmo tradutor da C19: mesmo cache de shaders (copiado), mesmos PSOs, mesmo DirectStorage.
#
# O QUE ESTA LIGADO (tudo medido no pipeline; H85 = run 20261130-232634, H92 = 20261201-003404, H100 = a C22):
#   - RT por hardware (VICTORY_HW_RT=1), luz da agua, nada deixado de fora.
#   - Cache de DirectStorage (VICTORY_DSTORAGE_CACHE=all): as leituras repetidas voltam decodificadas do disco - as
#     texturas chegam mais cedo nas sessoes seguintes (em D:\victory-data\cache-nvidia-fork20\dstorage; teto 150 GB).
#   - DLSS Quality (VICTORY_DLSS=1, modo quality: cena de 1706x960 reescalada para 1440p) - ~24 fps nativos com os
#     12 fios do CPU (H92: 24,3; H94: 24,7).
#   - Geracao de quadros 3x do DLSS (VICTORY_FRAMEGEN=1, X=3): ~72 fps NA TELA a partir dos 24 nativos. O gerado
#     nao e' fps de jogo de verdade: a resposta de controle e' a dos 24 nativos.
#   - TELA CHEIA sem borda (VICTORY_FULLSCREEN=1) - pedido do jogador.
#   - VICTORY_KEEP_SHOWN=2: a ranhura de textura segue mostrando o que mostrava enquanto a nova sobe (neutras -57%).
# O QUE FICA DE FORA, por enquanto: o modo nativo 1080p (a unica run limpa fez 21,0). O menu F1 (salvo em
#   %LOCALAPPDATA%\victory\victory-settings.txt) continua valendo por cima daqui: e' nele que se troca resolucao, DLSS
#   e geracao de quadros.
param([switch]$NoMenu, [switch]$Janela)

$ErrorActionPreference = 'Stop'
$ws  = 'D:\VIctoryWorkspace'
$exe = "$ws\target-nvidia-fork20\diag\victory.exe"
$game = "$ws\game\GTA6.Xbox.v1.0.2.1-<jogo>\game_scarlett_master.exe"
$tree = "$ws\wt-nvidia-fork20"

# A base: o ambiente efetivo da H85 (C19 + DLSS Quality + geracao de quadros 3x) - o mesmo da arvore C22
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
# close", o log diz quais foram os ultimos comandos do fio que falhou. Custo: uma escrita por comando.
$env:VICTORY_LIST_TAIL = '512'

# Sem TERM de shell Unix (a regra 7b: ANSI quebra o analyze)
Remove-Item Env:TERM -ErrorAction SilentlyContinue
$env:NO_COLOR = '1'
$env:VICTORY_CACHE_DIR = 'D:\victory-data\cache-nvidia-fork20'

Write-Host "GTA VI pela camada VIctory C22 (nvidiafork20 = C19 + consertos da queda) - DLSS $Dlss, geracao de quadros $(if ($FrameGen) { $timesWanted } else { 'off' })x, $(if ($Janela) { 'janela' } else { 'tela cheia' })"
Write-Host "Se o Chrome estiver aberto com algo pesado, feche: o jogo perde nucleos para ele."
Write-Host "Fecha a janela do jogo (Alt+F4) para encerrar."
Set-Location $tree
& $exe run $game --execute
exit $LASTEXITCODE
