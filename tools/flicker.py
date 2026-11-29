""" Piscar de luz, medido nas capturas de uma run: brilho quadro a quadro em celulas da tela.

    python tools\\flicker.py <run> [<run> ...] [--cells 8x4] [--limite 0.25]

 Para cada captura (frame-N.png, em ordem de quadro): lumina^ncia media de cada ce'lula de uma grade no miolo da
 tela (fora das faixas pretas e da le'enda). Piscar = ce'lula que muda mais que `limite` (relac,a~o a me'dia local) de um
 quadro para o seguinte e volta no seguinte. Imprime por run: quadros, brilho me'dio, quantos quadros piscam, quantas
 ce'lulas por quadro e a maior oscilac,a~o. Compara runs na mesma unidade (regra 21b); a cena tem de ser a mesma
 (mesma legenda/a^ngulo), porque o progresso na~o e' determini'stico (regra 27).
"""
import os
import re
import sys

import numpy as np
from PIL import Image

RUNS = r"D:\VIctoryWorkspace\runs"


def load(path, cells):
    im = Image.open(path).convert("L")
    w, h = im.size
    a = np.asarray(im, dtype=np.float32) / 255.0
    # Miolo: 12 % a 82 % da altura (fora das faixas e da legenda), 6 % a 94 % da largura.
    a = a[int(h * 0.12):int(h * 0.82), int(w * 0.06):int(w * 0.94)]
    ch, cw = a.shape[0] // cells[1], a.shape[1] // cells[0]
    grid = a[: ch * cells[1], : cw * cells[0]].reshape(cells[1], ch, cells[0], cw).mean(axis=(1, 3))
    return grid


def main(argv):
    cells, limite = (8, 4), 0.25
    runs = []
    i = 0
    while i < len(argv):
        if argv[i] == "--cells":
            cells = tuple(int(x) for x in argv[i + 1].split("x"))
            i += 2
        elif argv[i] == "--limite":
            limite = float(argv[i + 1])
            i += 2
        else:
            runs.append(argv[i])
            i += 1
    for run in runs:
        cap = os.path.join(RUNS, run, "capture")
        files = sorted((f for f in os.listdir(cap) if re.fullmatch(r"frame-\d+\.png", f)), key=lambda f: int(re.findall(r"\d+", f)[0]))
        if len(files) < 3:
            print(f"== {run}: {len(files)} capturas (precisa de 3+)")
            continue
        frames = [int(re.findall(r"\d+", f)[0]) for f in files]
        grids = np.stack([load(os.path.join(cap, f), cells) for f in files])
        lum = grids.mean(axis=(1, 2))
        # So' a parte depois do menu (quadros a partir do maior salto de brilho): o miolo do mundo.
        start = int(np.argmax(np.abs(np.diff(lum)))) + 1 if len(lum) > 2 else 0
        g, fr = grids[start:], frames[start:]
        d = np.abs(np.diff(g, axis=0))  # mudanc,a de cada ce'lula de um quadro ao seguinte
        flick = np.zeros(len(fr), dtype=int)
        for k in range(1, len(g) - 1):
            a, b = g[k] - g[k - 1], g[k + 1] - g[k]
            # ce'lula que foi e voltou (sinais opostos), as duas mudanc,c,as acima do limite
            flick[k] = int(((np.sign(a) != np.sign(b)) & (np.abs(a) > limite) & (np.abs(b) > limite)).sum())
        mean = lum[start:].mean() if len(lum) > start else 0.0
        step = np.median(np.diff(fr)) if len(fr) > 1 else 0
        print(f"== {run}: {len(fr)} quadros do mundo (capturados de {step:.0f} em {step:.0f} quadros), grade {cells[0]}x{cells[1]}, limite {limite:.0%}")
        print(f"   brilho me'dio {mean:.3f} | quadros com alguma ce'lula piscando: {int((flick > 0).sum())} de {len(fr)} | "
              f"ce'lulas piscando por quadro: me'dia {flick.mean():.1f}, ma'x {int(flick.max())} de {cells[0] * cells[1]} | "
              f"maior salto de brilho entre quadros: {float(np.abs(np.diff(lum[start:])).max()) if len(lum) - start > 1 else 0:.3f}")
        worst = np.argsort(-flick)[:5]
        if len(worst) and flick.max() > 0:
            print("   piores quadros:", ", ".join(f"{fr[k]} ({flick[k]} ce'lulas)" for k in worst if flick[k] > 0))
        print("   brilho por quadro:", " ".join(f"{x:.2f}" for x in lum[start:]))


if __name__ == "__main__":
    main(sys.argv[1:])
