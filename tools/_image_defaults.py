""" Aliasing de alvos e gemeos preguicosos DESLIGADOS nas arvores da familia do fork (regra 26).

    python tools\_image_defaults.py
Medido em 29/11 (issues #1976 e H14b/H14c): com aliasing ligado a imagem sai lavada com pontos verdes e roxos em
reflexos; desligado e' a imagem correta e custa ~0,4 fps. LAZY_TWINS=1 so' com aliasing desligado tira o piscar do
escritorio mas faz a GPU esperar (5,9 fps): os dois ficam em 0 (padrao do hotfix). Runs podem ligar por -Switches.
"""
import datetime, os, shutil, subprocess
path = r"D:\VIctoryWorkspace\pipeline.ps1"
raw = open(path, "rb").read()
bom = raw[:3] == b"\xef\xbb\xbf"
src = raw.decode("utf-8-sig")
pedaco = "VICTORY_ALIAS_TARGETS = '1'; VICTORY_LAZY_TWINS = '1'; "
n = src.count(pedaco)
assert n == 3, ("arvores com aliasing ligado", n, 3)
src = src.replace(pedaco, "VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; ")
novo = path + ".novo"
open(novo, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.encode("utf-8"))
try:
    ps = subprocess.run(["powershell.exe", "-NoProfile", "-Command",
        "$t = $null; $e = $null; [void][System.Management.Automation.Language.Parser]::ParseFile('%s', [ref]$t, [ref]$e); $e.Count" % novo],
        capture_output=True, text=True)
    n_err = int((ps.stdout or "").strip() or -1)
finally:
    os.remove(novo)
assert n_err == 0, ("erros de sintaxe: nada gravado", n_err)
stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M")
shutil.copyfile(path, path + ".bak-" + stamp)
open(path, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.encode("utf-8"))
print("aliasing e gemeos preguicosos em 0 nas 3 arvores; 0 erros de sintaxe; copia pipeline.ps1.bak-" + stamp)
