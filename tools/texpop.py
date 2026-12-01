""" Textura que SOME E VOLTA numa gravacao de tela: blocos da imagem que mudam entre dois quadros capturados e
voltam ao que eram um ou dois quadros depois (A -> B -> A), com a camera parada.

    python tools\\texpop.py runs\\<run>\\screenrec [--blocos 8] [--limite 40] [--voltar 20] [--fora 3]

    Cada quadro e' dividido em blocos de --blocos x --blocos pixels (na escala da gravacao). Um bloco "pisca" no
    quadro k se: (1) a camera esta' parada (mediana das diferencas do quadro todo < --fora), (2) o bloco muda mais de
    --limite (0-255) de k-1 para k, (3) e volta a menos de --voltar do que era em k-1 em k+1 ou k+2. E' a assinatura
    "a textura some e volta" (neutra ou antiga no lugar, depois a certa); movimento de personagem e legenda nao
    voltam ao que eram. A gravacao pega ~2-3 quadros nativos por captura a 10 fps, entao um pisca de 1-3 quadros
    nativos aparece em uma captura. Saida: pares contados, blocos por 100 quadros, e os quadros para abrir.
"""
import argparse
import os
import sys

import numpy as np
from PIL import Image

ap = argparse.ArgumentParser()
ap.add_argument("pasta")
ap.add_argument("--blocos", type=int, default=8)
ap.add_argument("--limite", type=float, default=40)
ap.add_argument("--voltar", type=float, default=20)
ap.add_argument("--fora", type=float, default=3)
a = ap.parse_args()
files = sorted(f for f in os.listdir(a.pasta) if f.startswith("frame-"))
if not files:
    sys.exit("sem quadros em " + a.pasta)
grids = []
for f in files:
    im = np.asarray(Image.open(os.path.join(a.pasta, f)).convert("L"), dtype=np.int16)
    im = im[int(im.shape[0] * 0.07):, :]  # sem a barra do canto (o painel de fps)
    bh, bw = im.shape[0] // a.blocos, im.shape[1] // a.blocos
    g = im[: bh * a.blocos, : bw * a.blocos].reshape(bh, a.blocos, bw, a.blocos).mean(axis=(1, 3))
    grids.append(g)
events, still = [], 0
for k in range(1, len(grids) - 2):
    g0, g1 = grids[k - 1], grids[k]
    if g0.shape != g1.shape:
        continue
    d = np.abs(g1 - g0)
    if float(np.median(d)) >= a.fora or float(np.mean(d)) > 25:
        continue
    still += 1
    went = d > a.limite
    if not went.any():
        continue
    back = np.zeros_like(went)
    for j in (1, 2):
        if k + j < len(grids) and grids[k + j].shape == g0.shape:
            back |= np.abs(grids[k + j] - g0) < a.voltar
    flash = went & back
    n = int(flash.sum())
    if n:
        ys, xs = np.nonzero(flash)
        events.append((k, n, int(100 * xs.mean() // bw), int(100 * ys.mean() // bh), int(d[flash].max())))
per100 = 100 * sum(e[1] for e in events) / max(1, still)
print(f"{a.pasta}: {len(files)} quadros, {still} pares com a camera parada | PISCADAS: {len(events)} quadros, {sum(e[1] for e in events)} blocos = {per100:.1f} blocos por 100 quadros parados")
print("  quadros (indice, blocos, x%, y%, forca):", " ".join(f"{e[0]}:{e[1]}b@{e[2]},{e[3]}/{e[4]}" for e in events[:50]))
