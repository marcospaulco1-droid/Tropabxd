""" Registra uma arvore NOVA da familia do fork (nvidiafork*) no pipeline.ps1, clonando a declaracao da nvidiafork2.

    python tools\\register_fork_tree.py <nome> <sufixo> "<comentario 1>" "<comentario 2>" ["VAR=VALOR;VAR2=VALOR2"]

 <nome>   : nome da arvore (ex.: nvidiafork3); <sufixo>: o numero da pasta (wt-nvidia-fork3, target-nvidia-fork3,
            cache-nvidia-fork3). A declaracao da nvidiafork2 e' clonada por inteiro (need + env: RT ligado por padrao,
            faixa, ar). O ultimo argumento, opcional, acrescenta variaveis ao ambiente da arvore nova.
 A familia do fork entra em lugares proprios do pipeline (nao nas listas da familia CoolFox de register_tree.py).
 Regra 26 do AGENTS.md: (a) copia de seguranca antes; (b) cada ancora conferida por contagem ANTES de gravar, e grava
 so' no fim; (c) o chamador reconfere com Parser::ParseFile (0 erros) e grep -c <nome>.
"""
import datetime
import shutil
import sys

path = r"D:\VIctoryWorkspace\pipeline.ps1"
name, suffix = sys.argv[1], sys.argv[2]
comment1, comment2 = sys.argv[3], sys.argv[4]
extra = sys.argv[5] if len(sys.argv) > 5 else ""
FROM = "nvidiafork2"
assert name.replace("nvidiafork", "") == suffix, "o nome tem de ser nvidiafork<sufixo>"
for bad in "'\"":
    assert bad not in name + suffix + comment1 + comment2, "sem aspas nos nomes e comentarios"
raw = open(path, "rb").read()
bom = raw[:3] == b"\xef\xbb\xbf"
src = raw.decode("utf-8-sig")
nl = "\r\n" if "\r\n" in src else "\n"
assert name not in src, "ja registrada"


def rep(a, b, n=1):
    global src
    assert src.count(a) == n, (a[:90], src.count(a), n)
    src = src.replace(a, b)


# 1. ValidateSet (sem espaco depois das virgulas): a ancora inclui o nome anterior da lista, que so' ali
#    aparece colado assim (as guardas usam ", " com espaco)
rep("'nvidiaforkdiag','%s'," % FROM, "'nvidiaforkdiag','%s','%s'," % (FROM, name))
# 2. a mesma matriz aparece duas vezes: a guarda da base de jogo e o aviso de RT desligado
rep("@('nvidiafork', '%s', 'nvidiaforkdiag')" % FROM, "@('nvidiafork', '%s', '%s', 'nvidiaforkdiag')" % (FROM, name), 2)
# 3. guarda do -CandidateVisual (a ancora inclui o "-or" para nao casar com a matriz da guarda da base)
rep("'nvidiafork', 'nvidiaforkdiag', '%s') -or" % FROM, "'nvidiafork', 'nvidiaforkdiag', '%s', '%s') -or" % (FROM, name))
# 4. exe de RELEASE feito a mao: so' com -NoBuild
rep("@('nvidiafork', '%s')) -and -not $NoBuild" % FROM, "@('nvidiafork', '%s', '%s')) -and -not $NoBuild" % (FROM, name))
# 5. a tabela: clonar a declaracao da FROM (comentarios + declaracao)
lines = src.split(nl)
i = next(k for k, l in enumerate(lines) if l.startswith("  %s = @{" % FROM))
j = i
while j > 0 and lines[j - 1].startswith("  # "):
    j -= 1
k = i
while not lines[k].rstrip().endswith("}"):
    k += 1
body = lines[j:k + 1]
assert len(body) >= 5 and any("need = " in l for l in body) and any("env = @{" in l for l in body), body
first_decl = next(n for n, l in enumerate(body) if not l.startswith("  # "))
old_suffix = FROM[len("nvidiafork"):]
cloned = ["  # " + comment1, "  # " + comment2] + [
    l.replace("%s = @{" % FROM, "%s = @{" % name)
     .replace('"$ws\\wt-nvidia-fork%s"' % old_suffix, '"$ws\\wt-nvidia-fork%s"' % suffix)
     .replace('"$ws\\target-nvidia-fork%s"' % old_suffix, '"$ws\\target-nvidia-fork%s"' % suffix)
     .replace("cache = 'D:\\victory-data\\cache-nvidia-fork%s'" % old_suffix, "cache = 'D:\\victory-data\\cache-nvidia-fork%s'" % suffix)
    for l in body[first_decl:]
]
assert any('%s = @{ dir = "$ws\\wt-nvidia-fork%s"; target = "$ws\\target-nvidia-fork%s"; cache = \'D:\\victory-data\\cache-nvidia-fork%s\'' % (name, suffix, suffix, suffix) in l for l in cloned), cloned
if extra:
    anchor = "VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; "
    hits = [n for n, l in enumerate(cloned) if anchor in l]
    assert len(hits) == 1, ("ambiente", len(hits))
    add = "".join("%s = '%s'; " % tuple(v.split("=", 1)) for v in extra.split(";") if v)
    cloned[hits[0]] = cloned[hits[0]].replace(anchor, anchor + add)
    for v in extra.split(";"):
        if v:
            assert "'%s'" % v.split("=", 1)[1] in cloned[hits[0]], v
# (so' a declarac,a~o: os comentarios novos podem citar a arvore de onde veio)
assert FROM not in "\n".join(cloned[2:]), cloned
lines[k + 1:k + 1] = cloned
src = nl.join(lines)
stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M")
shutil.copyfile(path, path + ".bak-" + stamp)
open(path, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.encode("utf-8"))
print("arvore %s registrada; copia em pipeline.ps1.bak-%s" % (name, stamp))
