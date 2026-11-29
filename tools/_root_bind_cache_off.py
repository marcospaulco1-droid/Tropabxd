""" Tira VICTORY_ROOT_BIND_CACHE=1 do ambiente das arvores nvidiafork4 e nvidiafork5 (regra 26 do AGENTS.md).

    python tools\_root_bind_cache_off.py

 Medido em 29/11: com o PR #3068 ligado a run 185652 (C5) parou aos 104 s de mundo com "host GPU failure: a host
 command list did not close (0x80070057)"; a mesma build com VICTORY_ROOT_BIND_CACHE=0 (run 190151) passou do
 ponto e seguiu viva. O switch e' opt-in no PR e fica desligado aqui. (a) copia de seguranca; (b) ancoras por
 contagem ANTES de gravar; (c) sintaxe conferida em um arquivo novo ANTES de gravar por cima.
"""
import datetime
import os
import shutil
import subprocess

path = r"D:\VIctoryWorkspace\pipeline.ps1"
raw = open(path, "rb").read()
bom = raw[:3] == b"\xef\xbb\xbf"
src = raw.decode("utf-8-sig")
pedaco = "VICTORY_ROOT_BIND_CACHE = '1'; "
assert src.count(pedaco) == 2, ("ambientes com o switch ligado", src.count(pedaco), 2)
nota = {
    "C5 = C3 + PRs de CPU #3068 e #3066;": "  # H14a (29/11 19:05): VICTORY_ROOT_BIND_CACHE=1 QUEBRA (run 185652: command list did not close 0x80070057 aos 104 s); com 0 a run 190151 passou do ponto. Fica desligado.",
}
ancora_antiga = "  # C5 = C3 + PRs de CPU #3068 e #3066; o frame e limitado pela thread que submete (preparo 23-43 ms, GPU 3-8 ms)."
assert src.count(ancora_antiga) == 1, ("comentario da nvidiafork4", src.count(ancora_antiga))
ancora5 = '  nvidiafork5 = @{ dir = "$ws\wt-nvidia-fork5"'
assert src.count(ancora5) == 1, ("declaracao da nvidiafork5", src.count(ancora5))
src = src.replace(pedaco, "")
src = src.replace(ancora_antiga, ancora_antiga + "\r\n" + nota["C5 = C3 + PRs de CPU #3068 e #3066;"] if "\r\n" in src else ancora_antiga + "\n" + nota["C5 = C3 + PRs de CPU #3068 e #3066;"])
nl = "\r\n" if "\r\n" in raw.decode("utf-8-sig") else "\n"
assert src.count(ancora5) == 1
src = src.replace(ancora5, "  # H14a (29/11 19:05): VICTORY_ROOT_BIND_CACHE fica desligado tambem aqui (run 185652 quebrou com 1)." + nl + ancora5)
novo = path + ".novo"
open(novo, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.encode("utf-8"))
try:
    ps = subprocess.run(["powershell.exe", "-NoProfile", "-Command",
                         "$t = $null; $e = $null; [void][System.Management.Automation.Language.Parser]::ParseFile("
                         "'%s', [ref]$t, [ref]$e); $e.Count" % novo], capture_output=True, text=True)
    n_err = int((ps.stdout or "").strip() or -1)
finally:
    os.remove(novo)
assert n_err == 0, ("erros de sintaxe no pipeline novo: nada gravado", n_err)
stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M")
shutil.copyfile(path, path + ".bak-" + stamp)
open(path, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.encode("utf-8"))
print("VICTORY_ROOT_BIND_CACHE=1 removido das arvores nvidiafork4 e nvidiafork5; 0 erros de sintaxe; copia em pipeline.ps1.bak-" + stamp)
