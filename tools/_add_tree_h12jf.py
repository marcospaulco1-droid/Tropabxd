""" Registra a arvore coolfoxpackedpages (H12jf) no pipeline.ps1, pela regra 26 do AGENTS.md:
(a) copia de seguranca antes; (b) cada ancora conferida por contagem ANTES de gravar; gravar so' no fim;
(c) depois: Parser::ParseFile com 0 erros e conferencia funcional (feita pelo chamador, em PowerShell).
"""
import datetime
import shutil

path = r"D:\VIctoryWorkspace\pipeline.ps1"
name = "coolfoxpackedpages"
from_name = "coolfoxtexroom"
worktree = r"D:\VIctoryWorkspace\wt-coolfox-packed-pages"

# (a) copia antes de qualquer coisa
stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M")
shutil.copyfile(path, path + ".bak-" + stamp)
raw = open(path, "rb").read()
bom = raw[:3] == b"\xef\xbb\xbf"
src = raw.decode("utf-8-sig")
nl = "\r\n" if "\r\n" in src else "\n"
assert name not in src, "ja registrada"
assert "coolfoxpackedpages" not in src


def rep(a, b, n=1):
    global src
    assert src.count(a) == n, (a[:70], src.count(a), n)
    src = src.replace(a, b)


# (b) ValidateSet
rep("'%s','r4cool','heapshadow','rtxworker')]" % from_name,
    "'%s','%s','r4cool','heapshadow','rtxworker')]" % (from_name, name))
# as outras cinco listas (guarda do -CandidateVisual, warm, pso, linha ~629, linha ~747)
rep("'coolfoxrtimage', 'coolfoxrtfaults', '%s'" % from_name,
    "'coolfoxrtimage', 'coolfoxrtfaults', '%s', '%s'" % (from_name, name), 5)

# (c) a tabela: clonar a declaracao inteira da coolfoxtexroom (comentario + dir/target/cache + need + env)
lines = src.split(nl)
i = next(k for k, l in enumerate(lines) if l.startswith("  %s = @{" % from_name))
j = i
while j > 0 and lines[j - 1].startswith("  # "):
    j -= 1
block = lines[j:i + 1]
k = i
while not lines[k].rstrip().endswith("}"):
    k += 1
body = lines[j:k + 1]
assert len(body) >= 4 and any("need = " in l for l in body) and any("env = @{" in l for l in body), body
first_decl = next(n for n, l in enumerate(body) if not l.startswith("  # "))
comment = [
    "  # H12jf: estrutura compactada (BVH) trocada no mesmo endereco guarda as paginas (port manual do 49269a799",
    "  # do fork NVIDIA); raio que andava bytes compactados como no' ate' o limite = quadros de segundos ao",
    "  # transmitir. Dois commits (0f339c98d, 58714a970) sobre a base d49968289; mesmo tradutor: cache quente.",
]
cloned = comment + [l.replace(from_name, name).replace(r"wt-coolfox-texture-room", "wt-coolfox-packed-pages")
                       .replace(r"target-coolfox-texture-room", "target-coolfox-packed-pages")
                       .replace(r"cache-coolfox-texture-room", "cache-coolfox-packed-pages")
                       .replace("'free range of a block the pool holds'", "'gave way to another one at the same address'")
                    for l in body[first_decl:]]
assert any('%s = @{ dir = "$ws\\wt-coolfox-packed-pages"' % name in l for l in cloned), cloned
assert any("gave way to another one at the same address" in l for l in cloned), cloned
assert from_name not in "\n".join(cloned), cloned
lines[k + 1:k + 1] = cloned
src = nl.join(lines)
# (gravar so' no fim)
open(path, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.encode("utf-8"))
print("arvore %s registrada (%d linhas de tabela); copia em pipeline.ps1.bak-%s" % (name, len(cloned), stamp))
