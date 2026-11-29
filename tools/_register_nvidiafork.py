""" Registra a arvore de REFERENCIA nvidiafork (trustno1-coder/VIctory-NVIDIA) no pipeline.ps1 - regra 26.
 Nao e' base de jogo (decisao permanente: coolfox); roda so' com -CandidateVisual, cache proprio, sem herdar
 o ambiente da coolfox. Ambiente = perfil padrao do scripts/play-foxhound.ps1 do fork (829188e969), sem DLSS/FG.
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
name = "nvidiafork"
assert name not in src, "ja registrada"


def rep(a, b, n=1):
    global src
    assert src.count(a) == n, (a[:70], src.count(a), n)
    src = src.replace(a, b)


# ValidateSet e a guarda do -CandidateVisual (as listas de warm/PSO ficam de fora: nao e' da familia)
rep("'coolfoxremapjournal','r4cool','heapshadow','rtxworker')]",
    "'coolfoxremapjournal','%s','r4cool','heapshadow','rtxworker')]" % name)
rep("'coolfoxremapjournal') -or -not $ControlRun", "'coolfoxremapjournal', '%s') -or -not $ControlRun" % name)

FORK_ENV = ("VICTORY_THIN = '1'; VICTORY_JOIN_PARTS = '8'; VICTORY_RELAY_COPY = '1'; VICTORY_WIDE_BACK = '1'; "
            "VICTORY_CARD_REHASH_RUNS = '1'; VICTORY_JOIN_COPIES = '1'; VICTORY_CARD_STEPS = '2'; "
            "VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_INDIRECT_BATCH = '2'; "
            "VICTORY_UPLOAD_AHEAD = '1'; VICTORY_SHOW_AFTER = '1'; VICTORY_MAP_THREADS = '1'; "
            "VICTORY_WC_NO_BACK = '1'; VICTORY_WC_NO_BACK_MIN_KB = '1024'; VICTORY_SOFT_VIEWS = 'copies'; "
            "VICTORY_TEXTURE_POOL = '1'; VICTORY_RIPE_BLOCKS = '0'; VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_TEXTURE_CATCHUP = '0'; "
            "VICTORY_TEXTURE_STAGE_MS = '32'; VICTORY_LEVELS_ON_DEMAND = 'auto'; "
            "VICTORY_PRELUDE_UPLOADS = '1'; VICTORY_SHOW_NEW_LATER = '1'; VICTORY_POOL_SMALL = '1'; VICTORY_TABLED_REREAD = '1'; "
            "VICTORY_QUEUE_HOST_TEXTURES = '0'; "
            "VICTORY_HEAP_SYNC_FIRST = '1'; VICTORY_SYNC_IN_PLACE = '1'; VICTORY_SPANS_QUICK = '1'; VICTORY_SYNC_FINE = '1'; "
            "VICTORY_HEAP_SYNC_AT_SUBMIT = '1'; VICTORY_TEXSPK_PASS_MS = '8'; VICTORY_PASSES_HOT = '1'; VICTORY_HELPER_PRIORITY = '1'; "
            "VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1.5'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_EARLY_DEPTH = '1'; "
            "VICTORY_LEAVE_OUT = '02384a60fda6f2d0,731a39171b568298'; "
            "VICTORY_PIPELINE_BOOK = '1'; VICTORY_PIPELINE_LOWEST = '0'; VICTORY_PIPELINE_WORKERS = '12'; VICTORY_PIPELINE_SLOW = '0'; "
            "VICTORY_SLOT_EVICT = '1'; VICTORY_ALLOCATOR_TRIM = '1'; VICTORY_BUDGET_PACK = '1'")
NEED = "'VICTORY_BVH_BUILDER','VICTORY_ACTIVATE_RAYS','VICTORY_TABLED_REREAD','VICTORY_POOL_SMALL','VICTORY_TITLE_FPS'"

entry = [
    "  # REFERENCIA, na'o base de jogo (decisao permanente: coolfox): trustno1-coder/VIctory-NVIDIA em 829188e969, com o perfil",
    "  # padrao do scripts/play-foxhound.ps1 (Series X; sem DLSS/FG para ficar na mesma faixa das nossas runs de 1080p).",
    "  # RT so' por -Switches. Cache proprio; na'o herda o ambiente da coolfox.",
    "  %s = @{ dir = \"$ws\\wt-nvidia-fork\"; target = \"$ws\\target-nvidia-fork\"; cache = 'D:\\victory-data\\cache-nvidia-fork'" % name,
    "            need = %s" % NEED,
    "            env = @{ %s }; noInherit = $true; noSkipFile = $true }" % FORK_ENV,
]
lines = src.split(nl)
i = next(k for k, l in enumerate(lines) if l.startswith("  coolfoxremapjournal = @{"))
k = i
while not lines[k].rstrip().endswith("}"):
    k += 1
assert k - i <= 4, lines[i:k + 1]
lines[k + 1:k + 1] = entry
src = nl.join(lines)
open(path, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.encode("utf-8"))
print("arvore %s registrada; copia em pipeline.ps1.bak-%s" % (name, stamp))
