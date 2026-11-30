""" Tira VICTORY_CBV_ROOT/CBV_CARD do need da nvidiafork8 (herdado da cadeia fork6/fork7; a C9 nao os tem).

    python tools\_cbv_out_of_need.py
Regra 26: copia, ancoras por contagem, sintaxe do arquivo novo conferida antes de gravar.
"""
import datetime, os, shutil, subprocess
path = r"D:\VIctoryWorkspace\pipeline.ps1"
raw = open(path, "rb").read()
bom = raw[:3] == b"\xef\xbb\xbf"
src = raw.decode("utf-8-sig")
linhas = src.split("\r\n" if "\r\n" in src else "\n")
i = next(k for k, l in enumerate(linhas) if l.startswith("  nvidiafork8 = @{"))
j = next(k for k in range(i, i + 5) if "need = " in linhas[k])
antes = linhas[j]
assert "'VICTORY_CBV_ROOT'" in antes, antes[-160:]
linhas[j] = antes.replace(",'VICTORY_CBV_ROOT'", "").replace("'VICTORY_CBV_ROOT',", "").replace("'VICTORY_CBV_ROOT'", "").replace(",'VICTORY_CBV_CARD'", "").replace("'VICTORY_CBV_CARD',", "").replace("'VICTORY_CBV_CARD'", "")
assert "'VICTORY_CBV_ROOT'" not in linhas[j] and "'VICTORY_CBV_CARD'" not in linhas[j]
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
print("CBV_ROOT/CBV_CARD fora do need da nvidiafork8; 0 erros; copia pipeline.ps1.bak-" + stamp)
