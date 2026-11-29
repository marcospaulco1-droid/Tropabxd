from pathlib import Path
import re, subprocess, json
log=Path('runs/20261126-200011/shader-probe.log').read_text(encoding='utf-8-sig')
lines=[x for x in log.splitlines() if (' validator:' in x or ' pipeline:' in x) and '(e.g.' not in x]
hashes=sorted({m[1] for x in lines if (m:=re.search(r'#([0-9a-f]{16})',x))})
print('Failure containers:',len(hashes))
Path('runs/state/coolfox-validation-failures.json').write_text(json.dumps({'hashes':hashes,'lines':lines},indent=2))
if hashes: subprocess.run(['python','tools/extract_container.py','game/GTA6.Xbox.v1.0.2.1-<jogo>/shaders.rpf',','.join(hashes),'runs/state/coolfox-validation-failures'],check=True)
