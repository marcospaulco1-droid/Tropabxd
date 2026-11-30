""" VICTORY_TEXTURES_IN_PC=1 no ambiente das arvores nvidiafork5 e nvidiafork7 (regra 26).

    python tools\_textures_in_pc_on.py
Medido em 29/11: sem o spill, a run 211522 caiu no bug da linha da VRAM (0x80070057 apos "admitted just over the
room line", issues #3254/#3320/#3323); com o spill (204836), 331 s viva com a placa cheia e 9,4 GB compartilhados.
"""
import datetime, os, shutil, subprocess
path = r"D:\VIctoryWorkspace\pipeline.ps1"
raw = open(path, "rb").read()
bom = raw[:3] == b"\xef\xbb\xbf"
src = raw.decode("utf-8-sig")
alvo = "VICTORY_AMBIENT_FLOOR = '0.25'; "
assert src.count(alvo) == 1, ("arvores com o piso", src.count(alvo), 1)
linhas = src.split("\r\n" if "\r\n" in src else "\n")
i = next(k for k, l in enumerate(linhas) if l.startswith("  nvidiafork5 = @{"))
j = next(k for k in range(i, i + 5) if "env = @{" in linhas[k])
assert alvo in linhas[j]
linhas[j] = linhas[j].replace(alvo, alvo + "VICTORY_TEXTURES_IN_PC = '1'; ")
# a nvidiafork7 (clonada depois do piso): ganha o spill tambem
i7 = next(k for k, l in enumerate(linhas) if l.startswith("  nvidiafork7 = @{"))
j7 = next(k for k in range(i7, i7 + 5) if "env = @{" in linhas[j7] if False) if False else next(k for k in range(i7, i7 + 5) if "env = @{" in linhas[k])
assert "VICTORY_TEXTURES_IN_PC" not in linhas[j7]
linhas[j7] = linhas[j7].replace("VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; ", "VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; VICTORY_TEXTURES_IN_PC = '1'; ")
src = ("\r\n" if "\r\n" in raw.decode("utf-8-sig") else "\n").join(linhas)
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
print("VICTORY_TEXTURES_IN_PC=1 nas arvores nvidiafork5 e nvidiafork7; 0 erros; copia pipeline.ps1.bak-" + stamp)
