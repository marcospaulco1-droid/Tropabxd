""" VICTORY_PAGE_STAMPS=1 no ambiente da nvidiafork6 (regra 26: copia, ancoras, sintaxe antes de gravar).

    python tools\_page_stamps_on.py
H20 (run 064627): escritorio 23,7 fps (C8 sem: 21,8), preparo 31 -> 28, flushes 44 -> 26.
"""
import datetime, os, shutil, subprocess
path = r"D:\VIctoryWorkspace\pipeline.ps1"
raw = open(path, "rb").read()
bom = raw[:3] == b"\xef\xbb\xbf"
src = raw.decode("utf-8-sig")
linhas = src.split("\r\n" if "\r\n" in src else "\n")
i = next(k for k, l in enumerate(linhas) if l.startswith("  nvidiafork6 = @{"))
j = next(k for k in range(i, i + 5) if "env = @{" in linhas[k])
alvo = "VICTORY_ALIAS_TARGETS = '0'; VICTORY_LAZY_TWINS = '0'; "
assert alvo in linhas[j], linhas[j][:110]
assert "VICTORY_PAGE_STAMPS" not in linhas[j]
linhas[j] = linhas[j].replace(alvo, alvo + "VICTORY_PAGE_STAMPS = '1'; ", 1)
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
assert n_err == 0, ("erros: nada gravado", n_err)
stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M")
shutil.copyfile(path, path + ".bak-" + stamp)
open(path, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.encode("utf-8"))
print("PAGE_STAMPS=1 no ambiente da nvidiafork6; 0 erros; copia pipeline.ps1.bak-" + stamp)
