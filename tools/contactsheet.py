""" Folha de contatos de uma gravacao da janela: um quadro a cada N segundos, com a legenda do instante.

    python tools\contactsheet.py runs\<run>\screen --cada 10 [--de 0 --ate 300] [--saida folha.png] [--colunas 6]

    Para saber O QUE cada momento da gravacao mostra antes de ler qualquer contador (regra 27 do AGENTS.md).
"""
import argparse
import csv
import os

from PIL import Image, ImageDraw

ap = argparse.ArgumentParser()
ap.add_argument("pasta")
ap.add_argument("--cada", type=float, default=10.0)
ap.add_argument("--de", type=float, default=0.0)
ap.add_argument("--ate", type=float, default=1e9)
ap.add_argument("--saida", default="")
ap.add_argument("--colunas", type=int, default=6)
ap.add_argument("--largura", type=int, default=320)
a = ap.parse_args()

tempos = {}
with open(os.path.join(a.pasta, "tempos.csv"), newline="") as f:
    for linha in csv.reader(f):
        if linha and linha[0].isdigit():
            tempos[int(linha[0])] = int(linha[1]) / 1000.0
quadros = sorted(int(f[6:11]) for f in os.listdir(a.pasta) if f.startswith("frame-") and f.endswith(".png"))
escolhidos, t = [], a.de
for n in quadros:
    if tempos.get(n, n / 10.0) >= t and a.de <= tempos.get(n, 0) <= a.ate:
        escolhidos.append(n)
        t += a.cada
primeiro = Image.open(os.path.join(a.pasta, f"frame-{escolhidos[0]:05d}.png"))
alt = int(a.largura * primeiro.height / primeiro.width)
linhas = (len(escolhidos) + a.colunas - 1) // a.colunas
folha = Image.new("RGB", (a.colunas * a.largura, linhas * (alt + 16)), (30, 30, 30))
d = ImageDraw.Draw(folha)
for i, n in enumerate(escolhidos):
    im = Image.open(os.path.join(a.pasta, f"frame-{n:05d}.png")).convert("RGB").resize((a.largura, alt))
    x, y = (i % a.colunas) * a.largura, (i // a.colunas) * (alt + 16)
    folha.paste(im, (x, y + 16))
    d.text((x + 3, y + 2), f"{tempos.get(n, n / 10.0):.0f} s  quadro {n}", fill=(255, 255, 0))
saida = a.saida or os.path.join(a.pasta, f"folha-{a.de:.0f}-{min(a.ate, 9999):.0f}.png")
folha.save(saida)
print(saida, "|", len(escolhidos), "quadros")
