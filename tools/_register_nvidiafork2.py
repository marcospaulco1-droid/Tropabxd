""" Registra a arvore nvidiafork2 (fork trustno1 + hotfix v2026.11.29.02 + nossos commits, em wt-nvidia-fork2) no pipeline.ps1.

    python tools\\_register_nvidiafork2.py

 A familia do fork (nvidiafork, nvidiaforkdiag) entra em lugares próprios do pipeline, nao nas listas da familia
 CoolFox que tools\\register_tree.py usa; por isto um roteiro a parte. Regra 26 do AGENTS.md: (a) copia de seguranca
 antes; (b) cada ancora conferida por contagem ANTES de gravar, e grava so' no fim; (c) o chamador reconfere com
 Parser::ParseFile (0 erros) e confere que as tres arvores do fork aparecem nos guardas e na tabela.
"""
import datetime
import shutil

path = r"D:\VIctoryWorkspace\pipeline.ps1"
name = "nvidiafork2"
raw = open(path, "rb").read()
bom = raw[:3] == b"\xef\xbb\xbf"
src = raw.decode("utf-8-sig")
nl = "\r\n" if "\r\n" in src else "\n"
assert name not in src, "ja registrada"


def rep(a, b, n=1):
    global src
    assert src.count(a) == n, (a[:80], src.count(a), n)
    src = src.replace(a, b)


# 1. ValidateSet
rep("'nvidiaforkdiag',", "'nvidiaforkdiag','%s'," % name)
# 2. guarda da base de jogo (antes da lista do -CandidateVisual: as duas terminam em ", 'nvidiaforkdiag')")
rep("$TreeName -notin @('nvidiafork', 'nvidiaforkdiag')", "$TreeName -notin @('nvidiafork', 'nvidiafork2', 'nvidiaforkdiag')")
# 3. guarda do -CandidateVisual (lista entre aspas simples, separada por ", "; a ancora inclui o "-or" que se segue
#    para na~o casar com a matriz da guarda da base de jogo)
rep(", 'nvidiafork', 'nvidiaforkdiag') -or", ", 'nvidiafork', 'nvidiaforkdiag', '%s') -or" % name, 1)
# 4. o exe de jogo do fork e' feito a mao: so' com -NoBuild
rep("if ($TreeName -eq 'nvidiafork' -and -not $NoBuild) {", "if (($TreeName -in @('nvidiafork', 'nvidiafork2')) -and -not $NoBuild) {")
# 5. a tabela: clonar a declaracao da nvidiafork (comentarios + declaracao)
lines = src.split(nl)
i = next(k for k, l in enumerate(lines) if l.startswith("  nvidiafork = @{"))
j = i
while j > 0 and lines[j - 1].startswith("  # "):
    j -= 1
k = i
while not lines[k].rstrip().endswith("}"):
    k += 1
body = lines[j:k + 1]
assert len(body) >= 5 and any("need = " in l for l in body) and any("env = @{" in l for l in body), body
first_decl = next(n for n, l in enumerate(body) if not l.startswith("  # "))
cloned = [
    "  # CANDIDATA (29/11 15:58): o fork trustno1 no HOTFIX v2026.11.29.02 (f889bb076: aliasing de alvos desligado por",
    "  # padrao; memoria de GPU com corte de listas ociosas; 393.216 slots de descritor; wave64 folding desligado) + os",
    "  # nossos 4 commits por cherry-pick limpo (ramo local/nvidia-rt2). Cache proprio: a traducao mudou. A base de jogo",
    "  # segue nvidiafork ate' esta validar em jogo (regra 7). Exe de RELEASE feito a mao: so' com -NoBuild.",
] + [
    l.replace("nvidiafork = @{", "%s = @{" % name)
     .replace('"$ws\\wt-nvidia-fork"', '"$ws\\wt-nvidia-fork2"')
     .replace('target = "$ws\\target-nvidia-fork";', 'target = "$ws\\target-nvidia-fork2";')
     .replace("cache = 'D:\\victory-data\\cache-nvidia-fork'", "cache = 'D:\\victory-data\\cache-nvidia-fork2'")
     .replace("'VICTORY_TITLE_FPS'", "'VICTORY_TITLE_FPS','VICTORY_LAZY_TWINS','VICTORY_WAVE_FOLDED'")
    for l in body[first_decl:]
]
assert any('%s = @{ dir = "$ws\\wt-nvidia-fork2"; target = "$ws\\target-nvidia-fork2"; cache = \'D:\\victory-data\\cache-nvidia-fork2\'' % name in l for l in cloned), cloned
assert any("'VICTORY_LAZY_TWINS'" in l and "'VICTORY_AMBIENT_RT'" in l for l in cloned), cloned
assert all("nvidiaforkdiag" not in l for l in cloned), cloned
lines[k + 1:k + 1] = cloned
src = nl.join(lines)

stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M")
shutil.copyfile(path, path + ".bak-" + stamp)
open(path, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.encode("utf-8"))
print("arvore %s registrada; copia em pipeline.ps1.bak-%s" % (name, stamp))
