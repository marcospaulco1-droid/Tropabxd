""" O tempo de refresco de texturas por quadro ("texture refreshes per frame, all threads") e o pior quadro do inicio.

    python tools\texrefresh.py <run> [<run> ...]

    Mediana das linhas do contador depois da entrada no mundo, e a pior amostra de fps do primeiro minuto (onde o
    hash das texturas vigiadas mais pesa: PR #4493).
"""
import re
import statistics as st
import sys

REF = re.compile(r"texture refreshes per frame, all threads: ([\d.]+) ms")
FPS = re.compile(r"(\d+\.\d+) fps, (\d+\.\d+) ms/frame")


def main():
    print(f"{'run':16s} {'refresco ms':>11s} {'p90':>6s} {'n':>4s} | {'pior fps 1o min':>15s} {'quadro ms':>10s} | {'texturas ms/quadro (linha de fps)':>32s}")
    for arg in sys.argv[1:]:
        run = arg.replace("\\", "/").removeprefix("runs/").rstrip("/")
        ls = open(f"runs/{run}/run.err", encoding="utf-8", errors="replace").read().splitlines()
        first = next((k for k, l in enumerate(ls) if FPS.search(l) and (d := re.search(r"(\d+) draws/frame", l)) and int(d.group(1)) >= 1000), None)
        if first is None:
            print(f"{run[-6:]}: sem mundo"); continue
        refs = [float(m.group(1)) for l in ls[first:] if (m := REF.search(l))]
        early = [(float(m.group(1)), float(m.group(2))) for l in ls[first:first + 2500] if (m := FPS.search(l))]
        tex = [float(m.group(1)) for l in ls[first:] if (m := re.search(r"textures ([\d.]+) ms", l))]
        worst = min(early) if early else (float("nan"), float("nan"))
        print(f"{run[-6:]:16s} {st.median(refs):11.1f} {sorted(refs)[int(len(refs) * 0.9)]:6.1f} {len(refs):4d} | {worst[0]:15.1f} {worst[1]:10.0f} | {st.median(tex):32.1f}")


if __name__ == "__main__":
    main()
