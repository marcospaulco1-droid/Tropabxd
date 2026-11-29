""" Registra uma arvore nova do pipeline.ps1 pela regra 26 do AGENTS.md.

    python tools\\register_tree.py <nome> <anterior> <pasta_da_worktree> "<string de prova no exe>" "<comentario 1>" "<comentario 2>"

 <anterior> e' a u'ltima arvore registrada (a declaracao dela e' clonada: need + env; e o nome dela e' a ancora
 das seis listas). (a) copia de seguranca antes; (b) ancora por contagem ANTES de gravar; grava so' no fim;
 (c) o chamador confere: Parser::ParseFile com 0 erros e grep -c <nome> = 7.
"""
import datetime
import shutil
import sys

path = r"D:\VIctoryWorkspace\pipeline.ps1"
name, last, folder, proof, comment1, comment2 = sys.argv[1:7]
# opcional: o nome que precede o novo no ValidateSet quando a u'ltima a'rvore registrada na'o e' da fami'lia
# (as listas de warm/PSO so' te^m a fami'lia CoolFox; o ValidateSet te'm todas as a'rvores)
after = sys.argv[7] if len(sys.argv) > 7 else last
for bad in "'\"":
    assert bad not in name + last + folder + proof, "sem aspas nos nomes"

stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M")
shutil.copyfile(path, path + ".bak-" + stamp)
raw = open(path, "rb").read()
bom = raw[:3] == b"\xef\xbb\xbf"
src = raw.decode("utf-8-sig")
nl = "\r\n" if "\r\n" in src else "\n"
assert name not in src, "ja registrada"


def rep(a, b, n=1):
    global src
    assert src.count(a) == n, (a[:70], src.count(a), n)
    src = src.replace(a, b)


# ValidateSet (sem espacos) e as outras cinco listas (guarda do -CandidateVisual, warm, pso, ~629, ~747),
# onde cada nome vem depois de ", '" (a ultima registrada aparece assim exatamente cinco vezes)
rep("'%s','r4cool','heapshadow','rtxworker')]" % after, "'%s','%s','r4cool','heapshadow','rtxworker')]" % (after, name))
rep(", '%s'" % last, ", '%s', '%s'" % (last, name), 5)

# a tabela: clonar a declaracao inteira da <anterior> (comentario + dir/target/cache + need + env)
lines = src.split(nl)
i = next(k for k, l in enumerate(lines) if l.startswith("  %s = @{" % last))
j = i
while j > 0 and lines[j - 1].startswith("  # "):
    j -= 1
k = i
while not lines[k].rstrip().endswith("}"):
    k += 1
body = lines[j:k + 1]
assert len(body) >= 4 and any("need = " in l for l in body) and any("env = @{" in l for l in body), body
first_decl = next(n for n, l in enumerate(body) if not l.startswith("  # "))
old_folder = next(l.split('dir = "$ws\\')[1].split('"')[0] for l in body if 'dir = "$ws\\' in l)
old_cache = next(l.split("cache = '")[1].split("'")[0] for l in body if "cache = '" in l)
old_need = next(l for l in body if "need = " in l)
# a string de prova da declaracao antiga: a u'ltima entre aspas simples do need
old_proof = old_need.rstrip("}").split("'")[-2]
cloned = ["  # " + comment1, "  # " + comment2] + [
    l.replace(last, name)
     .replace("$ws\\" + old_folder, "$ws\\" + folder)
     .replace("target-" + old_folder[len("wt-"):], "target-" + folder[len("wt-"):])
     .replace("'%s'" % old_proof, "'%s'" % proof)
    for l in body[first_decl:]
]
cache_name = "cache-coolfox-" + name[len("coolfox"):]
cloned = [l.replace(old_cache, old_cache.rsplit("\\", 1)[0] + "\\" + cache_name) for l in cloned]
assert any('%s = @{ dir = "$ws\\%s"' % (name, folder) in l for l in cloned), cloned
assert any("target = " in l and folder[len("wt-"):] in l and cache_name in l for l in cloned), cloned
assert any(proof in l for l in cloned), cloned
assert last not in "\n".join(cloned), cloned
lines[k + 1:k + 1] = cloned
src = nl.join(lines)
open(path, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.encode("utf-8"))
print("arvore %s registrada; copia em pipeline.ps1.bak-%s" % (name, stamp))
