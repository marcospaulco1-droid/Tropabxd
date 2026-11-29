import re, shutil, datetime
path = r"D:\VIctoryWorkspace\pipeline.ps1"
name = "coolfoxtexroom"
# (a) copia antes
stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M")
shutil.copyfile(path, path + ".bak-" + stamp)
raw = open(path, "rb").read()
bom = raw[:3] == b"\xef\xbb\xbf"
src = raw.decode("utf-8-sig")
nl = "\r\n" if "\r\n" in src else "\n"
assert "coolfoxtexroom" not in src

def rep(a, b, n=1):
    global src
    assert src.count(a) == n, (a[:70], src.count(a))
    src = src.replace(a, b)

# (b) as seis listas, por ancora exata
rep("'coolfoxarenaroom','coolfoxrtimage','coolfoxrtfaults','r4cool','heapshadow','rtxworker')]",
    "'coolfoxarenaroom','coolfoxrtimage','coolfoxrtfaults','%s','r4cool','heapshadow','rtxworker')]" % name)
a = "'coolfoxresidency', 'coolfoxarenaroom', 'coolfoxrtimage', 'coolfoxrtfaults'"
rep(a, "'coolfoxresidency', 'coolfoxarenaroom', 'coolfoxrtimage', 'coolfoxrtfaults', '%s'" % name, 4)
rep("'coolfoxfences', 'coolfoxpageruns', 'coolfoxarenaroom', 'coolfoxrtimage', 'coolfoxrtfaults')) {",
    "'coolfoxfences', 'coolfoxpageruns', 'coolfoxarenaroom', 'coolfoxrtimage', 'coolfoxrtfaults', '%s')) {" % name)

# (c) a tabela: clonar a declaracao inteira da coolfoxrtfaults (comentario + dir + need + env)
lines = src.split(nl)
i = next(k for k, l in enumerate(lines) if l.startswith("  coolfoxrtfaults = @{"))
j = i
while j > 0 and lines[j - 1].startswith("  # "):
    j -= 1
block = lines[j:i + 1]
# o corpo: da linha 'dir' ate a linha que fecha o env (termina em '}')
k = i
while not lines[k].rstrip().endswith("}"):
    k += 1
body = lines[j:k + 1]
assert len(body) >= 4 and any("need = " in l for l in body) and any("env = @{ VICTORY_HOST_WAVE" in l for l in body), body
first_decl = next(n for n, l in enumerate(body) if not l.startswith("  # "))
cloned = [
    "  # H12je: com a placa sem sala para um bloco novo, uma textura escolhida por i'ndice e' cortada de um intervalo",
    "  # livre de um bloco que o pool ja' tem (na'o gasta VRAM nova); so' bloco novo pede sala. Unico commit c19b2232d",
    "  # sobre a base d49968289; mesmo tradutor: semeia PSOs da base e na'o esfria o cache. Alvo: as ~10 mil",
    "  # texturas retidas por falta de sala com o pool parte vazio (run 235259).",
] + body[first_decl:]
cloned = [l.replace("coolfoxrtfaults", name).replace("wt-coolfox-rt-faults", "wt-coolfox-texture-room")
           .replace("target-coolfox-rt-faults", "target-coolfox-texture-room").replace("cache-coolfox-rt-faults", "cache-coolfox-texture-room")
           .replace("'VICTORY_RT_FAULT_MB','pages held from faults'", "'free range of a block the pool holds'") for l in cloned]
assert any("coolfoxtexroom = @{ dir = \"$ws\\wt-coolfox-texture-room\"" in l for l in cloned), cloned
assert any("free range of a block the pool holds" in l for l in cloned)
lines[k + 1:k + 1] = cloned
src = nl.join(lines)
# (gravar so' no fim)
open(path, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.encode("utf-8"))
print("arvore %s registrada; copia em pipeline.ps1.bak-%s" % (name, stamp))
