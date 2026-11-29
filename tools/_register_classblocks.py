""" Registra a arvore coolfoxclassblocks (H12jg/jh) no pipeline.ps1, pela regra 26 do AGENTS.md:
(a) copia de seguranca antes; (b) cada ancora conferida por contagem ANTES de gravar; gravar so' no fim;
(c) depois: Parser::ParseFile com 0 erros e conferencia funcional (pelo chamador). """
import datetime
import shutil

path = r"D:\VIctoryWorkspace\pipeline.ps1"
name = "coolfoxclassblocks"
from_name = "coolfoxpackedpages"
previous = "coolfoxtexroom"
proof = "memory of the card by use"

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


# ValidateSet
rep("'%s','%s','r4cool','heapshadow','rtxworker')]" % (previous, from_name),
    "'%s','%s','%s','r4cool','heapshadow','rtxworker')]" % (previous, from_name, name))
# as outras cinco listas
rep("'coolfoxtexroom', '%s'" % from_name, "'coolfoxtexroom', '%s', '%s'" % (from_name, name), 5)

# a tabela: clonar a declaracao inteira da from_name (comentario + dir/target/cache + need + env)
lines = src.split(nl)
i = next(k for k, l in enumerate(lines) if l.startswith("  %s = @{" % from_name))
j = i
while j > 0 and lines[j - 1].startswith("  # "):
    j -= 1
k = i
while not lines[k].rstrip().endswith("}"):
    k += 1
body = lines[j:k + 1]
assert len(body) >= 4 and any("need = " in l for l in body) and any("env = @{" in l for l in body), body
first_decl = next(n for n, l in enumerate(body) if not l.startswith("  # "))
comment = [
    "  # H12jg/jh: linha 'memory of the card by use' + teto adaptativo das listas ociosas (63a2864b4) e blocos de",
    "  # textura por classe de tamanho (ac9a31910), sobre a base d49968289. Mesmo tradutor: cache quente.",
]
cloned = comment + [l.replace(from_name, name)
                       .replace("wt-coolfox-packed-pages", "wt-coolfox-class-blocks")
                       .replace("target-coolfox-packed-pages", "target-coolfox-class-blocks")
                       .replace("cache-coolfox-packed-pages", "cache-coolfox-class-blocks")
                       .replace("'gave way to another one at the same address'", "'%s'" % proof)
                    for l in body[first_decl:]]
assert any('%s = @{ dir = "$ws\\wt-coolfox-class-blocks"' % name in l for l in cloned), cloned
assert any(proof in l for l in cloned), cloned
assert from_name not in "\n".join(cloned), cloned
lines[k + 1:k + 1] = cloned
src = nl.join(lines)
open(path, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.encode("utf-8"))
print("arvore %s registrada (%d linhas de tabela); copia em pipeline.ps1.bak-%s" % (name, len(cloned), stamp))
