""" Salpicado colorido (pontos rosa/verde/ciano isolados) nas capturas de uma run - o rui'do da a'gua ao sol.

    python tools\\speckle.py <run> [<run> ...] [--de 1700] [--ate 99999] [--limite 45] [--cor 35]

    Para cada captura entre `de` e `ate`: ponto isolado = pixel que difere mais que `limite` (0-255) da me'dia 7x7 dos
    vizinhos; salpicado = ponto isolado cuja cor e' rosa/magenta (verde abaixo dos outros por mais que `cor`), verde
    a'cido ou ciano. Imprime por run: quadros, quantos salpicos de cada cor, os quadros com mais, e o total.
    Medido na run 20261129-135146 (cena do barco, diag): a a'gua em a^ngulo rasante, onde bate o reflexo do sol,
    sai com pontos rosa, verdes e brancos de 2-4 pixels (barco, ce'u e mangue limpos) - quadro 2126: 3.526 pontos
    verdes e 69 mil pontos isolados; mediana dos quadros limpos: 0.
    Compara runs na mesma cena e pela mesma janela de quadros (regra 27: o progresso na~o e' determini'stico).
"""
import os
import re
import sys

import numpy as np
from PIL import Image, ImageFilter

RUNS = r"D:\VIctoryWorkspace"


def speckles(path, limite, cor):
    im = Image.open(path).convert("RGB")
    a = np.asarray(im, dtype=np.int16)
    m = np.asarray(im.filter(ImageFilter.BoxBlur(3)), dtype=np.int16)
    isolated = np.abs(a - m).max(axis=2) > limite
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    pink = (r > g + cor) & (b > g + cor)
    green = (g > r + cor) & (g > b + cor)
    cyan = (g > r + cor + 10) & (b > r + cor + 10)
    body = slice(int(a.shape[0] * 0.08), int(a.shape[0] * 0.90))  # fora das faixas pretas
    return int((isolated & pink)[body].sum()), int((isolated & green)[body].sum()), int((isolated & cyan)[body].sum()), int(isolated[body].sum())


def main(argv):
    lo, hi, limite, cor, runs = 1000, 10**9, 45, 35, []
    i = 0
    while i < len(argv):
        if argv[i] == "--de":
            lo, i = int(argv[i + 1]), i + 2
        elif argv[i] == "--ate":
            hi, i = int(argv[i + 1]), i + 2
        elif argv[i] == "--limite":
            limite, i = float(argv[i + 1]), i + 2
        elif argv[i] == "--cor":
            cor, i = int(argv[i + 1]), i + 2
        else:
            runs.append(argv[i])
            i += 1
    for run in runs:
        cap = os.path.join(RUNS, "runs", run, "capture")
        try:
            files = [f for f in os.listdir(cap) if re.fullmatch(r"frame-\d+\.png", f)]
        except OSError as e:
            print(f"== {run}: {e}")
            continue
        frames = sorted(int(re.findall(r"\d+", f)[0]) for f in files)
        frames = [n for n in frames if lo <= n <= hi]
        if not frames:
            print(f"== {run}: sem capturas entre {lo} e {hi}")
            continue
        rows = [(n, *speckles(os.path.join(cap, f"frame-{n}.png"), limite, cor)) for n in frames]
        tot = np.array([r[1:] for r in rows])
        print(f"== {run}: {len(rows)} quadros de {frames[0]} a {frames[-1]} | salpicos no total: rosa {int(tot[:, 0].sum())}, "
              f"verde {int(tot[:, 1].sum())}, ciano {int(tot[:, 2].sum())} | pontos isolados no total {int(tot[:, 3].sum())}")
        print(f"   quadros com mais de 200 salpicos coloridos: {int(((tot[:, 0] + tot[:, 1] + tot[:, 2]) > 200).sum())} | "
              f"mediana por quadro: rosa {int(np.median(tot[:, 0]))}, verde {int(np.median(tot[:, 1]))}, pontos {int(np.median(tot[:, 3]))}")
        worst = sorted(rows, key=lambda r: -(r[1] + r[2] + r[3]))[:6]
        print("   piores quadros:", ", ".join(f"{n} (rosa {p}, verde {g}, ciano {c}, isolados {t})" for n, p, g, c, t in worst))


if __name__ == "__main__":
    main(sys.argv[1:])
