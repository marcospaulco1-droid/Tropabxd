import csv, sys
rows = list(csv.reader(open(r"D:\VIctoryWorkspace\runs\history.csv", encoding="utf-8-sig")))
hdr = rows[0]
print(" | ".join(f"{i}:{h}" for i, h in enumerate(hdr)))
lo, hi = sys.argv[1], sys.argv[2]
for r in rows[1:]:
    if lo <= r[0] <= hi:
        d = dict(zip(hdr, r + [""] * (len(hdr) - len(r))))
        print(f"{r[0]} {d.get('arvore','?'):<10} fps={d.get('fps_mediana','?'):>5} mundo={d.get('seg_mundo','?'):>5} draws={d.get('draws_feitos','?'):>7} copias={d.get('copias_ms','?'):>3} volta={d.get('volta_ms','?'):>4} gpu={d.get('gpu_ms','?'):>4} | {d.get('hipotese','')[:95]}")
