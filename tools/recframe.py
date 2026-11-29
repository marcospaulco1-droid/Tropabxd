""" Metricas por quadro de uma gravacao da janela (tools\\screenrec.py): estouro de branco, salpicado colorido,
piscar de luz. Para comparar runs pela MESMA CENA e nao pelo numero do quadro (regra 27).

    python tools\\recframe.py runs\\<run>\\screen [runs\\<outra>\\screen ...] [--ate 146] [--salto 1]
    python tools\\recframe.py runs\\<run>\\screen --resumo [--ate 146]

 1a passada (sem --resumo): le cada quadro (uma em --salto) e grava screen\\metricas.csv com, por quadro: indice,
 segundo, lum (luminancia media 0-255), branco (por cento de pixels quase brancos), rosa/verde/ciano (pontos isolados
 dessas cor: pixel que difere mais de 45 da media 7x7 dos vizinhos, como tools\\speckle.py), corte (1 se o quadro
 mudou inteiro em relacao ao anterior: correlacao < 0,5), e lum de cada celula de uma grade 6x4.
 --resumo: le o CSV e imprime, por trecho de --janela segundos: fps da gravacao, estouros (quadros com branco
 >= --branco por cento), salpicados (quadros com mais de --salpicos pontos coloridos) e piscadas (celula que cai
 mais de --queda por cento abaixo da mediana das 3 anteriores e volta em 2 quadros, com a camera parada: corte = 0
 e correlacao >= 0,8 com o quadro anterior). No fim lista os trechos com estouro e as piores piscadas.
 --ate descarta o que vem depois de tantos segundos (ex.: depois de uma quebra, quando a janela ja nao existe).
"""
import argparse
import csv
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

ap = argparse.ArgumentParser()
ap.add_argument("pastas", nargs="+")
ap.add_argument("--ate", type=float, default=1e9)
ap.add_argument("--salto", type=int, default=1)
ap.add_argument("--janela", type=float, default=10.0)
ap.add_argument("--branco", type=float, default=50.0)
ap.add_argument("--salpicos", type=int, default=200)
ap.add_argument("--queda", type=float, default=30.0)
ap.add_argument("--resumo", action="store_true")
a = ap.parse_args()

CX, CY = 6, 4


def medir(caminho, anterior):
    im = Image.open(caminho).convert("RGB")
    v = np.asarray(im, dtype=np.int16)
    h, w = v.shape[:2]
    cinza = np.asarray(im.convert("L").resize((w // 4, h // 4)), dtype=np.float32)
    corte, corr = 0, 1.0
    if anterior is not None and anterior.shape == cinza.shape:
        x, y = cinza.ravel() - cinza.mean(), anterior.ravel() - anterior.mean()
        d = float(np.sqrt((x * x).sum() * (y * y).sum()))
        corr = float((x * y).sum() / d) if d > 0 else 1.0
        corte = int(corr < 0.5)
    corpo = v[int(h * 0.08):int(h * 0.90)]
    lum = float(corpo.mean())
    branco = float((corpo.min(axis=2) >= 235).mean() * 100.0)
    m = np.asarray(im.filter(ImageFilter.BoxBlur(3)), dtype=np.int16)
    isolados = np.abs(v - m).max(axis=2) > 45
    r, g, b = v[..., 0], v[..., 1], v[..., 2]
    rosa = int((isolados & (r > g + 35) & (b > g + 35))[int(h * 0.08):int(h * 0.90)].sum())
    verde = int((isolados & (g > r + 35) & (g > b + 35))[int(h * 0.08):int(h * 0.90)].sum())
    ciano = int((isolados & (g > r + 45) & (b > r + 45))[int(h * 0.08):int(h * 0.90)].sum())
    celulas = []
    for cy in range(CY):
        for cx in range(CX):
            c = corpo[int(corpo.shape[0] * cy / CY):int(corpo.shape[0] * (cy + 1) / CY), int(corpo.shape[1] * cx / CX):int(corpo.shape[1] * (cx + 1) / CX)]
            celulas.append(float(c.mean()))
    return [lum, branco, rosa, verde, ciano, corte, round(corr, 3)] + [round(c, 1) for c in celulas], cinza


def passar(pasta):
    tempos = {}
    tcsv = os.path.join(pasta, "tempos.csv")
    if os.path.exists(tcsv):
        with open(tcsv, newline="") as f:
            for linha in csv.reader(f):
                if linha and linha[0].isdigit():
                    tempos[int(linha[0])] = int(linha[1]) / 1000.0
    quadros = sorted(f for f in os.listdir(pasta) if f.startswith("frame-") and f.endswith(".png"))[::a.salto]
    linhas, anterior = [], None
    for f in quadros:
        n = int(f[6:11])
        seg = tempos.get(n, n / 10.0)
        if seg > a.ate:
            break
        valores, anterior = medir(os.path.join(pasta, f), anterior)
        linhas.append([n, round(seg, 1)] + valores)
    saida = os.path.join(pasta, "metricas.csv")
    with open(saida, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["indice", "s", "lum", "branco", "rosa", "verde", "ciano", "corte", "corr"] + [f"c{i}" for i in range(CX * CY)])
        w.writerows(linhas)
    print(f"{pasta}: {len(linhas)} quadros medidos ate {a.ate:.0f} s -> metricas.csv", flush=True)


def resumo(pasta):
    with open(os.path.join(pasta, "metricas.csv"), newline="") as f:
        leitor = csv.reader(f)
        next(leitor)
        linhas = [[float(x) for x in l] for l in leitor]
    if not linhas:
        print(pasta, "sem metricas")
        return
    ncel = len(linhas[0]) - 9
    piscadas = []  # (s, celula, queda por cento)
    for i in range(3, len(linhas) - 2):
        l = linhas[i]
        if l[7] >= 0.5 or l[8] < 0.8:
            continue
        for c in range(ncel):
            antes = sorted(x[9 + c] for x in linhas[i - 3:i])
            base = antes[1]
            agora = l[9 + c]
            volta = max(linhas[i + 1][9 + c], linhas[i + 2][9 + c])
            if base > 12 and agora < base * (1 - a.queda / 100.0) and volta >= base * 0.9:
                piscadas.append((l[1], c, (1 - agora / base) * 100.0))
    print(f"== {pasta}")
    print(f"   quadros medidos: {len(linhas)} | duracao {linhas[-1][1]:.0f} s | estouro (branco >= {a.branco:.0f}%): {int(sum(1 for l in linhas if l[3] >= a.branco))} quadros | "
          f"salpicados (>{a.salpicos} pontos coloridos): {int(sum(1 for l in linhas if l[4] + l[5] + l[6] > a.salpicos))} quadros | "
          f"salpicos no total: rosa {int(sum(l[4] for l in linhas))}, verde {int(sum(l[5] for l in linhas))}, ciano {int(sum(l[6] for l in linhas))} | "
          f"cortes de camera: {int(sum(l[7] for l in linhas))} | piscadas de celula: {len(piscadas)}")
    print("   janela    quadros  lum  branco  salpic.(rosa/verde/ciano)  piscadas")
    ini = 0
    while ini < len(linhas):
        fim = ini
        while fim < len(linhas) and linhas[fim][1] < linhas[ini][1] + a.janela:
            fim += 1
        bloco = linhas[ini:fim]
        p = sum(1 for x in piscadas if bloco[0][1] <= x[0] < bloco[0][1] + a.janela)
        print(f"   {bloco[0][1]:5.0f}-{bloco[0][1] + a.janela:<4.0f} {len(bloco):5d}  {np.median([x[2] for x in bloco]):5.0f}  "
              f"{int(sum(1 for x in bloco if x[3] >= a.branco)):4d}   {int(sum(x[4] for x in bloco)):6d}/{int(sum(x[5] for x in bloco)):6d}/{int(sum(x[6] for x in bloco)):6d}   {p:4d}")
        ini = fim
    return piscadas


for pasta in a.pastas:
    if a.resumo:
        resumo(pasta)
    else:
        passar(pasta)
