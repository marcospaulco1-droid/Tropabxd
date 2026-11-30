""" Os termos do quadro, mediana por faixa de draws, das linhas de fps de uma run.

    python tools\\terms.py <run> [<run> ...] [--min-draws 500]

    Cada linha de fps do jogo: "N fps, F ms/frame (P preparing: copies C ms, textures T ms; G on the GPU;
    V copying back". Mediana por faixa de draws (so' o mundo: draws >= --min-draws). As colunas saem com o
    nome do que sao: em 30/11 uma tabela feita a mao trocou "GPU" por "texturas" e "volta" por "GPU" e a
    conclusao foi escrita com o rotulo errado (docs/HIPOTESES.md, mapa termo a termo - corrigido).
"""
import re
import statistics as st
import sys

LINE = re.compile(
    r"(\d+\.\d+) fps, (\d+\.\d+) ms/frame \((\d+\.\d+) preparing: copies ([\d.]+) ms ([\d.]+) MB, "
    r"textures ([\d.]+) ms ([\d.]+) MB; (\d+\.\d+) on the GPU; (\d+\.\d+) copying back ([\d.]+) MB"
)
NAMES = ["fps", "quadro", "preparo", "copias_ms", "copias_MB", "texturas_ms", "texturas_MB", "gpu", "volta_ms", "volta_MB"]
BANDS = [(500, 2000), (2000, 4000), (4000, 9000)]


def rows(run, min_draws):
    out = []
    try:
        f = open(f"runs/{run}/run.err", encoding="utf-8", errors="replace")
    except OSError as e:
        sys.exit(str(e))
    for l in f:
        m = LINE.search(l)
        if not m:
            continue
        d = re.search(r"(\d+) draws/frame", l)
        if not d or int(d.group(1)) < min_draws:
            continue
        out.append(([float(x) for x in m.groups()], int(d.group(1))))
    return out


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    min_draws = int(sys.argv[sys.argv.index("--min-draws") + 1]) if "--min-draws" in sys.argv else 500
    print(f"{'run':16s} {'faixa':10s} {'n':>3s} {'fps':>5s} {'quadro':>6s} {'preparo':>7s} {'copias':>6s} {'textur':>6s} {'GPU':>6s} {'volta':>6s} {'resto':>6s}")
    for run in args:
        r = rows(run, min_draws)
        for lo, hi in BANDS + [(500, 9000)]:
            b = [x for x in r if lo <= x[1] < hi]
            if not b:
                continue
            m = [st.median(x[0][k] for x in b) for k in range(10)]
            resto = m[1] - m[2] - m[5] - m[7] - m[8]
            # the total row is the one that spans the whole range; the 4k-9k band used to be labelled "tudo" too
            label = "tudo" if (lo, hi) == (500, 9000) else f"{lo//1000}-{hi//1000}k"
            print(f"{run[-6:]:16s} {label:10s} {len(b):3d} {m[0]:5.1f} {m[1]:6.1f} {m[2]:7.1f} {m[3]:6.1f} {m[5]:6.1f} {m[7]:6.1f} {m[8]:6.1f} {resto:6.1f}")


if __name__ == "__main__":
    main()
