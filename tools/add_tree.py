""" Registra uma arvore nova do pipeline.ps1 clonando a entrada de outra (regra 26 do AGENTS.md: copia, ancoras
    contadas, grava so' no fim).

    python tools\\add_tree.py <nova> <origem> <pasta-da-worktree> <pasta-do-target> <cache> "<comentario 1>" ["<comentario 2>" ...]

    Exemplo (30/11):  python tools\\add_tree.py nvidiafork11 nvidiafork10 wt-nvidia-fork11 target-nvidia-fork11
                        D:\\victory-data\\cache-nvidia-fork11 "C13: a C12 + os PRs de desempenho da noite"
    Clona need/env da <origem> (o ambiente da arvore-mae; ajustar depois se for o caso) e poe o nome novo nas
    listas: ValidateSet, a guarda do -CandidateVisual, a guarda da base, a do -NoBuild e a do aviso de RT.
    Depois de gravar: Parser::ParseFile com 0 erros e `grep -c <nova>` (deve dar 5: quatro listas + a tabela).
    Substitui tools\\register_tree.py, cuja ancora do ValidateSet nao existe mais desde 28/11.
"""
import datetime
import shutil
import sys

path = r"D:\VIctoryWorkspace\pipeline.ps1"
new, src, wtdir, target, cache, *comments = sys.argv[1:]
for bad in "'\"":
    assert bad not in new + src + wtdir + target + cache, "sem aspas nos nomes"
shutil.copyfile(path, path + ".bak-" + datetime.datetime.now().strftime("%Y%m%d-%H%M"))
raw = open(path, "rb").read()
bom = raw[:3] == b"\xef\xbb\xbf"
src_text = raw.decode("utf-8-sig")
nl = "\r\n" if "\r\n" in src_text else "\n"
assert new not in src_text, "ja registrada"
L = src_text.split(nl)


def rep(a, b, n=1):
    global L
    count = sum(l.count(a) for l in L)
    assert count == n, (a[:70], count, n)
    L = [l.replace(a, b) for l in L]


# the ValidateSet (names without spaces): the one line that starts it
k = next(k for k, l in enumerate(L) if l.startswith("  [Alias('Tree')][ValidateSet("))
assert L[k].count("'%s'," % src) == 1, ("ValidateSet", L[k].count("'%s'," % src))
L[k] = L[k].replace("'%s'," % src, "'%s','%s'," % (src, new))
# the spaced lists in the guards: the base and the RT warning (2), -NoBuild (1), wherever they are
n_sp = sum(l.count("'%s', '" % src) for l in L)
n_nb = sum(l.count("'%s'))" % src) for l in L)
assert (n_sp, n_nb) == (2, 1), ("guardas", n_sp, n_nb)
L = [l.replace("'%s', '" % src, "'%s', '%s', '" % (src, new)).replace("'%s'))" % src, "'%s', '%s'))" % (src, new)) for l in L]
# the -CandidateVisual guard lists the trees in another order: the new one goes after its source there too
k = next((k for k, l in enumerate(L) if l.startswith("if ($CandidateVisual")), None)
if k is not None and "'%s'" % src in L[k]:
    L[k] = L[k].replace("'%s'" % src, "'%s', '%s'" % (src, new), 1)
# the table entry: clone the source's lines (from its line to the line with noInherit)
i = next(k for k, l in enumerate(L) if l.startswith("  %s = @{ dir =" % src))
j = next(k for k in range(i, len(L)) if "noInherit" in L[k])
head = L[i].replace("  %s = @{ dir =" % src, "  %s = @{ dir =" % new, 1)
old_dir = L[i].split('dir = "')[1].split('"')[0]
old_target = L[i].split('target = "')[1].split('"')[0]
old_cache = L[i].split("cache = '")[1].split("'")[0]
head = head.replace(old_dir, "$ws\\" + wtdir).replace(old_target, "$ws\\" + target).replace(old_cache, cache)
clone = [head] + L[i + 1:j + 1]
notes = ["  # " + c for c in comments]
L[j + 1:j + 1] = notes + clone
out = nl.join(L).encode("utf-8")
if bom:
    out = b"\xef\xbb\xbf" + out
open(path, "wb").write(out)
print(f"{new} registrada: {sum(l.count(new) for l in L)} ocorrencias (esperado 5)")
