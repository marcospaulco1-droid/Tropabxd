""" Quadros estourados de branco numa gravacao da janela (tools\screenrec.py): em que momento e por quanto tempo.

    python tools\whiteout.py runs\<run>\screen [runs\<outro>\screen ...] [--limite 50] [--fps 10] [--salto 2]

 Para cada pasta: a frac,ao de pixels quase brancos (os tres canais >= 235) por quadro (uma em --salto), os trechos
 em que ela passa de --limite por cento (inicio, fim, segundos, pico) e o pico geral. Serve para conferir a praia
 estourada com RT (171611) nas candidatas: mesmo momento da cena, nao mesmo numero de quadro (regra 27).
"""
import argparse
import os
import sys

from PIL import Image

ap = argparse.ArgumentParser()
ap.add_argument("pastas", nargs="+")
ap.add_argument("--limite", type=float, default=50.0)
ap.add_argument("--fps", type=float, default=10.0)
ap.add_argument("--salto", type=int, default=2)
a = ap.parse_args()
try:
    import numpy as np
except ImportError:
    np = None


def brancos(caminho):
    im = Image.open(caminho).convert("RGB")
    if np is not None:
        v = np.asarray(im)
        return float((v.min(axis=2) >= 235).mean() * 100.0)
    px = im.getdata()
    return 100.0 * sum(1 for p in px if p[0] >= 235 and p[1] >= 235 and p[2] >= 235) / max(1, im.width * im.height)


for pasta in a.pastas:
    quadros = sorted(f for f in os.listdir(pasta) if f.startswith("frame-") and f.endswith(".png"))[::a.salto]
    serie = []
    for f in quadros:
        n = int(f[6:11])
        serie.append((n, brancos(os.path.join(pasta, f))))
    if not serie:
        print(pasta, "sem quadros")
        continue
    pico = max(serie, key=lambda x: x[1])
    print(f"== {pasta}: {len(quadros)} quadros lidos (1 em {a.salto}); pico {pico[1]:.0f}% de quase branco no quadro {pico[0]} ({pico[0] / a.fps:.0f} s)")
    trecho = None
    achados = 0
    for n, b in serie + [(-1, -1.0)]:
        dentro = b >= a.limite
        if dentro and trecho is None:
            trecho = [n, n, b]
        elif dentro:
            trecho[1] = n
            trecho[2] = max(trecho[2], b)
        elif trecho is not None:
            achados += 1
            dur = (trecho[1] - trecho[0]) / a.fps + 1.0 / a.fps * a.salto
            print(f"   estourado: quadros {trecho[0]}-{trecho[1]} ({trecho[0] / a.fps:.0f}-{trecho[1] / a.fps:.0f} s, {dur:.0f} s), pico {trecho[2]:.0f}%")
            trecho = None
    if not achados:
        print(f"   nenhum trecho com {a.limite:.0f}% ou mais")
