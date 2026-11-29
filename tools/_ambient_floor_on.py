""" VICTORY_AMBIENT_FLOOR=0.25 no ambiente da nvidiafork5 (regra 26).

    python tools\_ambient_floor_on.py
Medido em 29/11 (H15a, run 200840): o piso da luz ambiente mata o piscar do escritorio (0-4 por 10 s contra 14-40
em todas as configuracoes sem piso) sem custo na fase do escritorio (23,1 -> 23,4 fps); a causa do piscar era a
estimativa de luz indireta colapsando (PR #3073 do fork).
"""
import datetime, os, shutil, subprocess
path = r"D:\VIctoryWorkspace\pipeline.ps1"
raw = open(path, "rb").read()
bom = raw[:3] == b"\xef\xbb\xbf"
src = raw.decode("utf-8-sig")
alvo = "VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; "
assert src.count(alvo) == 3, ("arvores com o padrao de imagem", src.count(alvo), 3)
# apenas a declaracao da nvidiafork5 ganha o piso: a linha dela e' a unica com wt-nvidia-fork5
linhas = src.split("\r\n" if "\r\n" in src else "\n")
i = next(k for k, l in enumerate(linhas) if l.startswith("  nvidiafork5 = @{"))
j = next(k for k in range(i, i + 5) if "env = @{" in linhas[k])
assert alvo in linhas[j], linhas[j][:120]
linhas[j] = linhas[j].replace(alvo, alvo + "VICTORY_AMBIENT_FLOOR = '0.25'; ")
src = ("\r\n" if "\r\n" in src else "\n").join(linhas)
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
print("VICTORY_AMBIENT_FLOOR=0.25 no ambiente da nvidiafork5; 0 erros de sintaxe; copia pipeline.ps1.bak-" + stamp)
