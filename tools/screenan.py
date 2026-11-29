""" Linha do tempo de uma gravac,a~o da janela (tools\\screenrec.py): brilho, cortes, pi scar por ce'lula e nitidez.

    python tools\\screenan.py <pasta> [--celulas 16x9] [--limite 0.12] [--cada 10]

    Le^ frame-NNNNN.png e tempos.csv. Para cada quadro: brilho do miolo (fora das faixas pretas), correlac,a~o com o
    quadro anterior (abaixo de 0,5 = corte de cena), ce'lulas que PISCAM (mudanc,a acima de `limite` de um quadro ao
    seguinte em sinais opostos: foi e voltou) e nitidez (varia^ncia do Laplaciano, para ver textura chegando). Imprime
    uma linha a cada `cada` quadros (ms, brilho, nitidez, cortes, ce'lulas piscando) e os trechos com mais pi scar.
    A gravac,a~o esta' em 10 fps: um piscar de 25 Hz do jogo aparece como oscilac,a~o entre quadros gravados, na~o quadro a
    quadro do jogo.
"""
import argparse
import os
import re
import sys

import numpy as np
from PIL import Image


def laplacian_var(a):
    return float(np.abs(4 * a[1:-1, 1:-1] - a[:-2, 1:-1] - a[2:, 1:-1] - a[1:-1, :-2] - a[1:-1, 2:]).mean())


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("pasta")
    ap.add_argument("--celulas", default="16x9")
    ap.add_argument("--limite", type=float, default=0.12)
    ap.add_argument("--cada", type=int, default=10)
    a = ap.parse_args()
    cx, cy = (int(x) for x in a.celulas.split("x"))
    files = sorted(f for f in os.listdir(a.pasta) if re.fullmatch(r"frame-\d+\.png", f))
    if len(files) < 3:
        raise SystemExit("gravac,a~o curta ou vazia")
    times = {}
    tp = os.path.join(a.pasta, "tempos.csv")
    if os.path.exists(tp):
        for line in open(tp, encoding="ascii").read().splitlines()[1:]:
            i, ms = line.split(",")
            times[int(i)] = int(ms)
    rows, prev = [], None
    for i, f in enumerate(files):
        g = np.asarray(Image.open(os.path.join(a.pasta, f)).convert("L"), dtype=np.float32) / 255
        h, w = g.shape
        inner = g[int(h * 0.12):int(h * 0.84), int(w * 0.05):int(w * 0.95)]
        ch, cw = inner.shape[0] // cy, inner.shape[1] // cx
        cells = inner[: ch * cy, : cw * cx].reshape(cy, ch, cx, cw).mean(axis=(1, 3))
        corr = float(np.corrcoef(prev.ravel(), cells.ravel())[0, 1]) if prev is not None and cells.shape == prev.shape else 1.0
        rows.append({"i": i, "ms": times.get(i, int(i * 100)), "lum": float(cells.mean()), "sharp": laplacian_var(inner), "corr": corr, "cells": cells})
        prev = cells
    flick = np.zeros(len(rows), dtype=int)
    for k in range(1, len(rows) - 1):
        d1, d2 = rows[k]["cells"] - rows[k - 1]["cells"], rows[k + 1]["cells"] - rows[k]["cells"]
        if d1.shape != d2.shape:
            continue
        flick[k] = int(((np.sign(d1) != np.sign(d2)) & (np.abs(d1) > a.limite) & (np.abs(d2) > a.limite)).sum())
    cuts = [k for k in range(1, len(rows)) if rows[k]["corr"] < 0.5]
    print(f"== {a.pasta}: {len(rows)} quadros, {rows[-1]['ms'] / 1000:.0f} s; {len(cuts)} cortes de cena; quadros com ce'lulas piscando: {int((flick > 0).sum())} "
          f"(ma'x {int(flick.max())} de {cx * cy})")
    print("  ms      s   brilho  nitidez  cort  pisc")
    for r, fl in list(zip(rows, flick))[::a.cada]:
        print(f"  {r['ms']:6d} {r['ms'] / 1000:5.1f}  {r['lum']:.3f}   {r['sharp']:.4f}    {'#' if r['corr'] < 0.5 else ' '}     {fl:3d}")
    worst = [k for k in np.argsort(-flick)[:12] if flick[k] > 0]
    if worst:
        print("  trechos com mais pi scar (s: ce'lulas):", ", ".join(f"{rows[k]['ms'] / 1000:.1f}: {flick[k]}" for k in sorted(worst)))


if __name__ == "__main__":
    main()
