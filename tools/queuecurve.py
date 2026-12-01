""" A fila de texturas no inicio do mundo, run contra run: enviadas, esperando e passadas por pagina nao mapeada.

    python tools\\queuecurve.py <run> [<run> ...] [--pontos 10,20,30,40,60,80,100,120]

    O instante zero e' a primeira linha do contador de cada run. Serve para comparar se uma arvore ou um switch faz as
    texturas CHEGAREM mais cedo (mais "enviadas" e menos "nao mapeadas" nos mesmos segundos) - o caso do cache de
    DirectStorage (PR #4480), em que a segunda sessao le as requisicoes ja' decodificadas.
"""
import re
import sys

LINE = re.compile(r"(\d+) uploaded so far.*?, (\d+) waiting, (\d+) passed over unmapped")


def series(run):
    out, t0 = [], None
    for l in open(f"runs/{run}/run.err", encoding="utf-8", errors="replace"):
        m = LINE.search(l)
        if not m:
            continue
        h, mi, s = int(l[11:13]), int(l[14:16]), int(l[17:19])
        t = h * 3600 + mi * 60 + s
        if t0 is None:
            t0 = t
        out.append((t - t0, int(m.group(1)), int(m.group(2)), int(m.group(3))))
    return out


def at(s, sec):
    return min(s, key=lambda x: abs(x[0] - sec))


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    pontos = [5, 10, 15, 20, 30, 40, 60, 80, 100, 120]
    if "--pontos" in sys.argv:
        i = sys.argv.index("--pontos")
        pontos = [int(x) for x in sys.argv[i + 1].split(",")]
        args = [a for a in args if a != sys.argv[i + 1]]
    runs = [a.replace("\\", "/").removeprefix("runs/").rstrip("/") for a in args]
    ss = [series(r) for r in runs]
    for sec in pontos + ["fim"]:
        cells = []
        for r, s in zip(runs, ss):
            x = s[-1] if sec == "fim" else at(s, sec)
            cells.append(f"{r[-6:]}: enviadas {x[1]:7d} esperando {x[2]:6d} nao map. {x[3]:6d} (t={x[0]:3d}s)")
        print(f"{str(sec):>4s} | " + " | ".join(cells))


if __name__ == "__main__":
    main()
