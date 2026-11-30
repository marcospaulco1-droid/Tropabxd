""" Piscar de luz, medido nas capturas de uma run: brilho quadro a quadro e ce'lulas da tela.

    python tools\\flicker.py <run> [<run> ...] [--cells 8x4] [--limite 0.25] [--queda 0.20] [--mesma 0.5]

    Para cada captura (frame-N.png, em ordem de quadro): a lume^ncia do miolo da tela (fora das faixas pretas e
    da legenda), reduzida a 96x54 pontos. De um quadro capturado ao seguinte:
    - brilho: a me'dia de cada ce'lula de uma grade (pisca = ce'lula que muda mais que `limite` e volta);
    - queda de luz: o brilho do quadro cai mais que `queda` (20%) e a cena continua no lugar (correlac,a~o dos
      pontos acima de `mesma`): e' luz que apagou, na~o corte de ca^mera. Depois dela, em quantos quadros
      capturados o brilho volta a 90% do de antes.
    Limite de corte medido na run 130632 (cutscene de ca^mera na ma~o, 300 ms entre capturas): no mesmo plano a
    correlac,a~o fica de 0,59 a 0,98 mesmo com a luz apagada; num corte de cena cai a -0,21 a 0,47.
    Compara runs na mesma unidade (regra 21b); a cena tem de ser a mesma (mesma legenda/a^ngulo), porque o
    progresso na~o e' determini'stico (regra 27). Um corte de cena conta a parte: so' as quedas com a cena
    no lugar sa~o o defeito.
"""
import os
import re
import sys

import numpy as np
from PIL import Image

RUNS = r"D:\VIctoryWorkspace"
POINTS = (96, 54)


def load(path):
    im = Image.open(path).convert("L").resize(POINTS, Image.BOX)
    return np.asarray(im, dtype=np.float32) / 255.0


def inner(a):
    # Miolo: 12 % a 82 % da altura (fora das faixas e da legenda), 6 % a 94 % da largura.
    h, w = a.shape
    return a[int(h * 0.12):int(h * 0.82), int(w * 0.06):int(w * 0.94)]


def cells_of(a, cells):
    ch, cw = a.shape[0] // cells[1], a.shape[1] // cells[0]
    return a[: ch * cells[1], : cw * cells[0]].reshape(cells[1], ch, cells[0], cw).mean(axis=(1, 3))


PASTA = None  # --pasta: uma pasta de quadros (ex.: runs\<run>\screenrec, da tools\screenrec.py) no lugar do <run>\capture
def frames_of(run):
    cap = PASTA or os.path.join(RUNS, "runs", run, "capture")
    files = (f for f in os.listdir(cap) if re.fullmatch(r"frame-\d+\.png", f))
    return cap, sorted(files, key=lambda f: int(re.findall(r"\d+", f)[0]))


def main(argv):
    cells, limite, queda, mesma = (8, 4), 0.25, 0.20, 0.5
    runs = []
    global PASTA
    i = 0
    while i < len(argv):
        if argv[i] == "--pasta":
            PASTA = argv[i + 1]
            i += 2
        elif argv[i] == "--cells":
            cells = tuple(int(x) for x in argv[i + 1].split("x"))
            i += 2
        elif argv[i] == "--limite":
            limite = float(argv[i + 1])
            i += 2
        elif argv[i] == "--queda":
            queda = float(argv[i + 1])
            i += 2
        elif argv[i] == "--mesma":
            mesma = float(argv[i + 1])
            i += 2
        else:
            runs.append(argv[i])
            i += 1
    for run in runs:
        try:
            cap, files = frames_of(run)
        except OSError as e:
            print(f"== {run}: {e}")
            continue
        if len(files) < 3:
            print(f"== {run}: {len(files)} capturas (precisa de 3+)")
            continue
        frames = [int(re.findall(r"\d+", f)[0]) for f in files]
        imgs = [inner(load(os.path.join(cap, f))) for f in files]
        lum = np.array([a.mean() for a in imgs])
        # So' a parte depois do menu (quadros a partir do maior salto de brilho): o miolo do mundo.
        start = int(np.argmax(np.abs(np.diff(lum)))) + 1
        imgs, fr, lum = imgs[start:], frames[start:], lum[start:]
        grids = np.stack([cells_of(a, cells) for a in imgs])
        d = np.abs(np.diff(grids, axis=0))  # mudanc,a de cada ce'lula de um quadro ao seguinte
        flick = np.zeros(len(fr), dtype=int)
        for k in range(1, len(grids) - 1):
            a, b = grids[k] - grids[k - 1], grids[k + 1] - grids[k]
            # ce'lula que foi e voltou (sinais opostos), as duas mudanc,c,as acima do limite
            flick[k] = int(((np.sign(a) != np.sign(b)) & (np.abs(a) > limite) & (np.abs(b) > limite)).sum())
        step = np.median(np.diff(fr)) if len(fr) > 1 else 0
        print(f"== {run}: {len(fr)} quadros do mundo (capturados de {step:.0f} em {step:.0f} quadros), grade {cells[0]}x{cells[1]}, limite {limite:.0%}")
        print(f"   brilho me'dio {lum.mean():.3f} | quadros com alguma ce'lula piscando: {int((flick > 0).sum())} de {len(fr)} | "
              f"ce'lulas piscando por quadro: me'dia {flick.mean():.1f}, ma'x {int(flick.max())} de {cells[0] * cells[1]}")
        # Quedas de luz: brilho cai mais que `queda` e a cena continua no lugar.
        drops, cuts = [], 0
        for k in range(1, len(fr)):
            x, y = imgs[k - 1].ravel(), imgs[k].ravel()
            if x.std() < 1e-4 or y.std() < 1e-4:
                continue
            corr = float(np.corrcoef(x, y)[0, 1])
            rel = (lum[k] - lum[k - 1]) / max(lum[k - 1], 0.02)
            if corr < mesma:
                cuts += 1
            elif rel < -queda:
                back = next((j - k for j in range(k + 1, len(fr)) if lum[j] >= 0.9 * lum[k - 1]), None)
                drops.append((fr[k], rel, back))
        lost = sum(max(0.0, lum[k - 1] - lum[k]) for k in range(1, len(fr)) if (fr[k], (lum[k] - lum[k - 1]) / max(lum[k - 1], 0.02), None) in
                   [(f, r, None) for f, r, _ in drops])
        print(f"   transic,o~es: {len(fr) - 1} | cortes de cena ou ca^mera ra'pida (correlac,a~o < {mesma:.2f}): {cuts} | "
              f"QUEDAS DE LUZ (brilho cai > {queda:.0%} com a cena no lugar): {len(drops)}")
        if drops:
            volta = [b for _, _, b in drops if b is not None]
            print("   quedas (quadro, quanto caiu, quadros capturados ate' voltar a 90%): " +
                  ", ".join(f"{f} ({r:.0%}{'' if b is None else f', volta em {b}'})" for f, r, b in drops))
            print(f"   das quedas, {len(volta)} de {len(drops)} voltam; em {np.median(volta):.0f} quadros capturados na mediana"
                  if volta else "   nenhuma volta dentro das capturas")
        print("   brilho por quadro:", " ".join(f"{x:.2f}" for x in lum))


if __name__ == "__main__":
    main(sys.argv[1:])
