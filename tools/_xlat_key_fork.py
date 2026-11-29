""" A regex da chave de aquecimento do pipeline (xlatKeyRe) passa a cobrir os switches KEYED do tradutor do fork
    (regra 25: nas runs do fork com NAN_SCRUB etc o registro dizia cache pronto para chave errada).

    python tools\_xlat_key_fork.py
Lista lida de crates\victory-gpu\src\shader_cache.rs da wt-nvidia-fork5 (46 nomes); o que ja casa pela regex
existente (VICTORY_WAVE_, LDS_INIT_HOIST, ...) nao e' repetido. Ancora unica conferida por contagem antes de
gravar; sintaxe do arquivo novo conferida antes de gravar por cima.
"""
import datetime, os, re, shutil, subprocess

KEYED = ['VICTORY_WAVE_WIDE', 'VICTORY_WATER_VOLUME_PORTALS', 'VICTORY_WAVE_DEEP_SKIPS', 'VICTORY_WAVE_OWN_BITS', 'VICTORY_WAVE_LOCAL',
         'VICTORY_LDS_WRITE_ONLY_OK', 'VICTORY_LDS_LAST_RESORT', 'VICTORY_WAVE_WIDE_FALLBACK', 'VICTORY_WAVE_WIDE_FALLBACK_SKIP',
         'VICTORY_F16_NEAREST', 'VICTORY_FILTER_3D', 'VICTORY_HELPER_OWN', 'VICTORY_FIRSTLANE_OWN', 'VICTORY_FIRST_HALF',
         'VICTORY_STRICT_JOINS', 'VICTORY_UNIFORM_LOADS', 'VICTORY_MESH_OUTPUT_STRICT', 'VICTORY_BVH_FENCES', 'VICTORY_BVH_BOUNDS',
         'VICTORY_BVH_MISS', 'VICTORY_NAN_SCRUB', 'VICTORY_MEMORY_NEAR', 'VICTORY_MESH_LINK', 'VICTORY_QUAD_DIVERGENT',
         'VICTORY_THREAD_TICKET', 'VICTORY_LDS_LOOP_ATOMICS', 'VICTORY_LDS_BOUNDS', 'VICTORY_LDS_BOUNDS_EXEMPT', 'VICTORY_LDS_MESH_FREE',
         'VICTORY_RAW_HIGH', 'VICTORY_LOOPS_WAVE', 'VICTORY_LDS_FIRST_INIT', 'VICTORY_WAVE_ZERO_MASK', 'VICTORY_LDS_INIT_HOIST',
         'VICTORY_HDR_CLAMP', 'VICTORY_SAMPLED_MARKS', 'VICTORY_DEFRAG', 'VICTORY_SAFE_SINGLE_WAVE', 'VICTORY_CODE_TABLE_AFTER',
         'VICTORY_WAVE_FOLDED', 'VICTORY_WAVE_FOLDED_ONLY', 'VICTORY_WAVE_FOLDED_SKIP', 'VICTORY_WAVE_PAIR', 'VICTORY_WAVE_PAIR_NOT',
         'VICTORY_MINMAX_NONZERO', 'VICTORY_MED3_CLAMP']
path = r"D:\VIctoryWorkspace\pipeline.ps1"
raw = open(path, "rb").read()
bom = raw[:3] == b"\xef\xbb\xbf"
src = raw.decode("utf-8-sig")
antiga = "$xlatKeyRe = '^(VICTORY_WAVE_|VICTORY_WAVE64|VICTORY_FIRSTLANE_OWN$|VICTORY_F16_|VICTORY_GROUP_SYNC$|VICTORY_LDS_INIT_HOIST$|VICTORY_SHADER_OPT|VICTORY_SHADER_LOOP|VICTORY_HEAP_GUARD|VICTORY_HOST_WAVE|VICTORY_HOST_MAX_WAVE|VICTORY_VIEW_LIMIT|VICTORY_(AMBIENT|SHADOWMASK|EXPOSURE)_STUB)'"
assert src.count(antiga) == 1, ("ancora da regex", src.count(antiga), 1)
# os que a regex atual ja cobre (casam pelo prefixo ou nome exato)
atual = re.compile(r'^(VICTORY_WAVE_|VICTORY_WAVE64|VICTORY_FIRSTLANE_OWN$|VICTORY_F16_|VICTORY_GROUP_SYNC$|VICTORY_LDS_INIT_HOIST$|VICTORY_SHADER_OPT|VICTORY_SHADER_LOOP|VICTORY_HEAP_GUARD|VICTORY_HOST_WAVE|VICTORY_HOST_MAX_WAVE|VICTORY_VIEW_LIMIT|VICTORY_(AMBIENT|SHADOWMASK|EXPOSURE)_STUB)')
faltam = sorted(n for n in KEYED if not atual.match(n))
add = ''.join('|%s$' % n for n in faltam)
nova = antiga[:-1] + add + "'"
novo_arquivo = path + ".novo"
open(novo_arquivo, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.replace(antiga, nova).encode("utf-8"))
try:
    ps = subprocess.run(["powershell.exe", "-NoProfile", "-Command",
        "$t = $null; $e = $null; [void][System.Management.Automation.Language.Parser]::ParseFile('%s', [ref]$t, [ref]$e); $e.Count" % novo_arquivo],
        capture_output=True, text=True)
    n_err = int((ps.stdout or "").strip() or -1)
finally:
    os.remove(novo_arquivo)
assert n_err == 0, ("erros de sintaxe: nada gravado", n_err)
stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M")
shutil.copyfile(path, path + ".bak-" + stamp)
open(path, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.replace(antiga, nova).encode("utf-8"))
print("regex da chave cobre agora os %d KEYED que faltavam; 0 erros de sintaxe; copia pipeline.ps1.bak-%s" % (len(faltam), stamp))
print("acrescentados:", ', '.join(faltam))
