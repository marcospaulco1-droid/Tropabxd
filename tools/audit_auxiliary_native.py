from pathlib import Path
import mmap,struct,zlib,re,json,blake3,argparse
from extract_container import packed_containers
u32=lambda b,o:struct.unpack_from('<I',b,o)[0]
u64=lambda b,o:struct.unpack_from('<Q',b,o)[0]
parser=argparse.ArgumentParser()
parser.add_argument('run',type=Path)
args=parser.parse_args()
log=(args.run/'shader-probe.log').read_text(encoding='utf-8-sig')
accepted=set(re.findall(r'#([0-9a-f]{16}) .*? emitted ',log))
rows=[]
p=Path('game/GTA6.Xbox.v1.0.2.1-<jogo>/shaders.rpf')
with p.open('rb') as f,mmap.mmap(f.fileno(),0,access=mmap.ACCESS_READ) as m:
 for off,b in packed_containers(m):
  h=blake3.blake3(b).hexdigest()[:16]
  if h not in accepted: continue
  stages=[]
  for n in range(u32(b,28)):
   at=u32(b,32+4*n)
   if b[at:at+4]!=b'DXIL':continue
   d=b[at+8:at+8+u32(b,at+4)]
   if d[24:28]!=b'XDAT':continue
   for i in range(u32(d,28)):
    kind,start,size=struct.unpack_from('<III',d,36+12*i)
    if kind not in (12,13):continue
    blob=d[start:start+size]
    raw=zlib.decompress(blob[24:]) if kind==13 else blob
    assert raw[:4]==b'FSSM'
    payload=raw[16:]
    for stage,slot in [('LS',8),('HS',16),('ES',24),('GS',32),('VS',40),('PS',48),('MS',72),('CS',96)]:
     if u64(payload,slot)!=0xDEADBEEFDEADBEEF: stages.append(stage)
  if any(s in stages for s in ('ES','LS','HS')):rows.append({'hash':h,'stages':stages})
result={'entries':rows,'count':len(rows),'all_es_with_vs':all(x['stages']==['ES','VS'] for x in rows)}
(args.run/'auxiliary-inventory.json').write_text(json.dumps(result,indent=2))
print({k:v for k,v in result.items() if k!='entries'});print(rows[:3])
