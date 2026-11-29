""" Registra uma arvore NOVA da familia do fork (nvidiafork*) no pipeline.ps1, clonando a declaracao de outra.

    python tools\\register_fork_tree.py <nome> <sufixo> <origem> --com "<comentario 1>" "<comentario 2>"
                                      [--env "VAR=VALOR;VAR2=VALOR2"] [--need "VAR;VAR2"]

 <nome>   : nome da arvore (ex.: nvidiafork4); <sufixo>: o numero da pasta (wt-nvidia-fork4, target-nvidia-fork4,
            cache-nvidia-fork4). <origem>: a arvore da familia cuja declaracao (need + env) e' clonada por inteiro
            (ex.: nvidiafork3). --env acrescenta variaveis ao ambiente da arvore nova; --need, nomes que o exe tem de
            ter (a etapa VERIFY procura a string no binario).
 A familia do fork entra em seis lugares proprios do pipeline (nas listas da familia CoolFox nao: para essas,
 tools\\register_tree.py). Regra 26 do AGENTS.md: (a) copia de seguranca antes; (b) cada ancora conferida por
 contagem ANTES de gravar, e grava so' no fim; (c) o chamador reconfere com Parser::ParseFile (0 erros) e
 grep -c <nome>.
"""
import argparse
import datetime
import os
import re
import shutil
import subprocess

path = r"D:\VIctoryWorkspace\pipeline.ps1"
ap = argparse.ArgumentParser()
ap.add_argument("nome")
ap.add_argument("sufixo")
ap.add_argument("origem")
ap.add_argument("--com", nargs=2, required=True)
ap.add_argument("--env", default="")
ap.add_argument("--need", default="")
a = ap.parse_args()
name, suffix, origin = a.nome, a.sufixo, a.origem
comment1, comment2 = a.com
for bad in "'\"":
    assert bad not in name + suffix + origin + comment1 + comment2, "sem aspas nos nomes e comentarios"
assert name.replace("nvidiafork", "") == suffix, "o nome tem de ser nvidiafork<sufixo>"
raw = open(path, "rb").read()
bom = raw[:3] == b"\xef\xbb\xbf"
src = raw.decode("utf-8-sig")
nl = "\r\n" if "\r\n" in src else "\n"
assert name not in src, "ja registrada"


def rep(pattern, repl, n):
    """ Troca as n ocorrencias da expressao (contadas ANTES de qualquer gravaac,a~o). """
    global src
    hits = re.findall(pattern, src)
    assert len(hits) == n, (pattern[:70], len(hits), n)
    src = re.sub(pattern, repl, src)


# 1. ValidateSet (a linha do parametro, nomes colados por virgula sem espaco): o nome entra depois da origem
line = next(l for l in src.split(nl) if l.startswith("  [Alias('Tree')][ValidateSet("))
assert line.count("'%s'," % origin) == 1, ("ValidateSet", line.count("'%s'," % origin))
rep(r"(\[Alias\('Tree'\)\]\[ValidateSet\([^\r\n]*?)'%s'," % origin, r"\1'%s','%s'," % (origin, name), 1)
# 2. a guarda da base de jogo e o aviso de RT desligado: a mesma matriz, com espaco apos a virgula
rep(r"@\('nvidiafork'(?:, 'nvidiafork\d+')*, '%s', 'nvidiaforkdiag'\)" % origin,
    lambda m: m.group(0).replace(" '%s', 'nvidiaforkdiag')" % origin, " '%s', '%s', 'nvidiaforkdiag')" % (origin, name)), 2)
# 3. guarda do -CandidateVisual (a ancora inclui o "-or" para nao casar com a matriz da guarda da base)
rep(r"'nvidiafork', 'nvidiaforkdiag'(?:, 'nvidiafork\d+')*, '%s'\) -or" % origin,
    lambda m: m.group(0).replace(" '%s') -or" % origin, " '%s', '%s') -or" % (origin, name)), 1)
# 4. exe de RELEASE feito a mao: so' com -NoBuild
rep(r"@\('nvidiafork'(?:, 'nvidiafork\d+')*, '%s'\)\) -and -not \$NoBuild" % origin,
    lambda m: m.group(0).replace(" '%s')) -and" % origin, " '%s', '%s')) -and" % (origin, name)), 1)

# 5. a tabela: clonar a declaracao da origem (comentarios + declaracao) para logo depois dela
lines = src.split(nl)
i = next(k for k, l in enumerate(lines) if l.startswith("  %s = @{" % origin))
j = i
while j > 0 and lines[j - 1].startswith("  # "):
    j -= 1
k = i
while not lines[k].rstrip().endswith("}"):
    k += 1
body = lines[j:k + 1]
assert len(body) >= 5 and any("need = " in l for l in body) and any("env = @{" in l for l in body), body
first_decl = next(n for n, l in enumerate(body) if not l.startswith("  # "))
old_suffix = origin[len("nvidiafork"):]
if origin == "nvidiafork":
    tail = '"$ws\\wt-nvidia-fork"', '"$ws\\target-nvidia-fork"', "'D:\\victory-data\\cache-nvidia-fork'"
else:
    tail = ('"$ws\\wt-nvidia-fork%s"' % old_suffix, '"$ws\\target-nvidia-fork%s"' % old_suffix,
            "'D:\\victory-data\\cache-nvidia-fork%s'" % old_suffix)


def move(l):
    l = l.replace("%s = @{" % origin, "%s = @{" % name)
    if origin == "nvidiafork":
        # a base: os caminhos sao os dela sem sufixo; os da nova levam o sufixo antes do fecho das aspas
        l = l.replace('dir = "$ws\\wt-nvidia-fork"', 'dir = "$ws\\wt-nvidia-fork%s"' % suffix)
        l = l.replace('target = "$ws\\target-nvidia-fork"', 'target = "$ws\\target-nvidia-fork%s"' % suffix)
        l = l.replace("cache = 'D:\\victory-data\\cache-nvidia-fork'", "cache = 'D:\\victory-data\\cache-nvidia-fork%s'" % suffix)
    else:
        for t in tail:
            assert t in l or not ("wt-" in l or "target-" in l or "cache" in l), (t, l[:120])
        l = l.replace(tail[0], '"$ws\\wt-nvidia-fork%s"' % suffix)
        l = l.replace(tail[1], '"$ws\\target-nvidia-fork%s"' % suffix)
        l = l.replace(tail[2], "'D:\\victory-data\\cache-nvidia-fork%s'" % suffix)
    return l


cloned = ["  # " + comment1, "  # " + comment2] + [move(l) for l in body[first_decl:]]
decl = [l for l in cloned if not l.startswith("  # ")]
assert any('%s = @{ dir = "$ws\\wt-nvidia-fork%s"; target = "$ws\\target-nvidia-fork%s"; cache = \'D:\\victory-data\\cache-nvidia-fork%s\'' % (name, suffix, suffix, suffix) in l for l in decl), decl
need_line = next(l for l in decl if "need = " in l)
if a.need:
    idx = cloned.index(need_line)
    assert need_line.rstrip().endswith("'"), need_line
    # ...,'ULTIMO' vira ...,'ULTIMO','NOVO'
    cloned[idx] = need_line.rstrip() + "".join(",'%s'" % v for v in a.need.split(";") if v)
    names = re.findall(r"'([^']*)'", cloned[idx])
    assert names and all("," not in n and " " not in n for n in names), cloned[idx]
    for v in a.need.split(";"):
        if v:
            assert v in names, v
if a.env:
    anchor = "VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; "
    hits = [n for n, l in enumerate(decl) if anchor in l]
    assert len(hits) == 1, ("ambiente", len(hits))
    n = cloned.index(decl[hits[0]])
    add = "".join("%s = '%s'; " % tuple(v.split("=", 1)) for v in a.env.split(";") if v)
    cloned[n] = cloned[n].replace(anchor, anchor + add)
    for v in a.env.split(";"):
        if v:
            assert "'%s'" % v.split("=", 1)[1] in cloned[n], v
# (so' a declarac,a~o: os comentarios novos podem citar a arvore de onde veio)
assert origin not in "\n".join(cloned[2:]), cloned[2:]
lines[k + 1:k + 1] = cloned
src = nl.join(lines)
# (c) a sintaxe do arquivo NOVO e' conferida antes de gravar por cima (o parse de depois descobriria o erro
#     com o pipeline ja' quebrado, como em 29/11 17:49: uma aspa a mais no need deixou 5 erros e foi preciso
#     voltar a copia). Com um erro, nada e' gravado.
novo = path + ".novo"
open(novo, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.encode("utf-8"))
try:
    ps = subprocess.run(["powershell.exe", "-NoProfile", "-Command",
                         "$t = $null; $e = $null; [void][System.Management.Automation.Language.Parser]::ParseFile("
                         "'%s', [ref]$t, [ref]$e); $e.Count" % novo], capture_output=True, text=True)
    n_err = int((ps.stdout or "").strip() or -1)
finally:
    os.remove(novo)
assert n_err == 0, ("erros de sintaxe no pipeline novo: nada gravado", n_err, (ps.stdout or "")[:300], (ps.stderr or "")[:300])
stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M")
shutil.copyfile(path, path + ".bak-" + stamp)
open(path, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.encode("utf-8"))
print("arvore %s registrada a partir de %s; 0 erros de sintaxe; copia em pipeline.ps1.bak-%s" % (name, origin, stamp))
