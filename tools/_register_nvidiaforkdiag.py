""" Registra a arvore nvidiaforkdiag (o fork em build de DIAGNOSTICO) e adapta as guardas do pipeline a'
 nova base de jogo (decisao de 29/11): nvidiafork e nvidiaforkdiag rodam sem -CandidateVisual; a nvidiafork
 (exe de RELEASE, feito a mao) nunca e' construida pelo pipeline. Regra 26.
"""
import datetime
import shutil

path = r"D:\VIctoryWorkspace\pipeline.ps1"
stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M")
shutil.copyfile(path, path + ".bak-" + stamp)
raw = open(path, "rb").read()
bom = raw[:3] == b"\xef\xbb\xbf"
src = raw.decode("utf-8-sig")
nl = "\r\n" if "\r\n" in src else "\n"
name = "nvidiaforkdiag"
assert name not in src, "ja registrada"


def rep(a, b, n=1):
    global src
    a = a.replace("\n", nl)
    b = b.replace("\n", nl)
    assert src.count(a) == n, (a[:70], src.count(a), n)
    src = src.replace(a, b)


# listas
rep("'nvidiafork','coolfoxrtports'", "'nvidiafork','%s','coolfoxrtports'" % name)
rep("'coolfoxrel', 'nvidiafork') -or -not $ControlRun", "'coolfoxrel', 'nvidiafork', '%s') -or -not $ControlRun" % name)
# guarda da base: as duas a'rvores do fork sa~o base de jogo agora
rep("if (-not $WarmOnly -and -not $ShaderProbeOnly -and $TreeName -ne 'coolfox' -and -not $CandidateVisual) {\n"
    "  throw 'Base permanente: coolfox. Outras arvores sao referencias offline; nao substituir a base visual.'",
    "if (-not $WarmOnly -and -not $ShaderProbeOnly -and $TreeName -ne 'coolfox' -and $TreeName -notin @('nvidiafork', 'nvidiaforkdiag') -and -not $CandidateVisual) {\n"
    "  throw 'Base de jogo: coolfox (ate 29/11) ou nvidiafork (desde 29/11). Outras arvores sao referencias; usar -CandidateVisual.'")
# a nvidiafork e' RELEASE feito a mao: o pipeline nunca a construi' (construiria o diag por cima do exe de jogo)
rep("if ($DeepDiagnostics -and ($Mode -ne 'diag' -or $WarmOnly)) { throw '-DeepDiagnostics requer -Mode diag com execucao do jogo.' }",
    "if ($DeepDiagnostics -and ($Mode -ne 'diag' -or $WarmOnly)) { throw '-DeepDiagnostics requer -Mode diag com execucao do jogo.' }\n"
    "if ($TreeName -eq 'nvidiafork' -and -not $NoBuild) { throw 'nvidiafork e o exe de RELEASE do fork, feito a mao (cargo build --release --locked -p victory e copia para diag\\): use -NoBuild; para o build de diagnostico use a arvore nvidiaforkdiag.' }")

# tabela: clonar a declarac,a'o da nvidiafork
lines = src.split(nl)
i = next(k for k, l in enumerate(lines) if l.startswith("  nvidiafork = @{"))
j = i
while j > 0 and lines[j - 1].startswith("  # "):
    j -= 1
k = i
while not lines[k].rstrip().endswith("}"):
    k += 1
block = lines[j:k + 1]
assert any("env = @{" in l and "VICTORY_SOFT_VIEWS" in l for l in block), block
body = block[next(n for n, l in enumerate(block) if not l.startswith("  # ")):]
new = [
    "  # O fork em build de DIAGNOSTICO (capturas, tempos de GPU, linhas de memoria): mesmo codigo e cache da nvidiafork;",
    "  # o exe fica em target-nvidia-fork-diag. O build de diag do fork foi consertado em local/nvidia-rt (c8e76226d).",
] + [l.replace("  nvidiafork = @{", "  %s = @{" % name).replace("$ws\\target-nvidia-fork\"", "$ws\\target-nvidia-fork-diag\"")
     for l in body]
assert new[2].startswith("  %s = @{ dir" % name) and "target-nvidia-fork-diag" in new[2], new[2]
assert any("VICTORY_SOFT_VIEWS" in l for l in new)
lines[k + 1:k + 1] = new
src = nl.join(lines)
open(path, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.encode("utf-8"))
print("arvore %s registrada e guardas adaptadas; copia em pipeline.ps1.bak-%s" % (name, stamp))
