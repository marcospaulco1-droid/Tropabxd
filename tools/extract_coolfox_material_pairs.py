from pathlib import Path
import re, json, subprocess
log=Path('runs/20261126-200011/shader-probe.log').read_text(encoding='utf-8-sig')
meshes={m[1] for l in log.splitlines() if 'vertex plus primitive output size' in l and '(e.g.' not in l and (m:=re.search(r'#([0-9a-f]{16})',l))}
run=Path('runs/20261126-185221/run.err').read_text(encoding='utf-8-sig')
pairs=sorted({(m,p) for m,p in re.findall(r'host mesh pipeline shaders=\[mesh ([0-9a-f]{16}), pixel ([0-9a-f]{16})',run) if m in meshes})
print('Oversized meshes',len(meshes),'observed pairs',pairs)
Path('runs/state/coolfox-mesh-material-pairs.txt').write_text(','.join(m+'+'+p for m,p in pairs))
hashes=sorted({h for pair in pairs for h in pair})
if hashes: subprocess.run(['python','tools/extract_container.py','game/GTA6.Xbox.v1.0.2.1-<jogo>/shaders.rpf',','.join(hashes),'runs/state/coolfox-mesh-material-pairs'],check=True)
