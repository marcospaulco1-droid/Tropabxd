""" Paradas de carregamento e se'rie de fps de uma run (linha de fps do fork e da CoolFox).

    python tools\\stalls.py <run> [<run> ...] [--limite 1000]

 Para cada run: amostras no mundo (a partir da 8a linha de fps), mediana de fps e de ms/quadro, paradas acima de
 `limite` ms (quantas, quanto duram no total, em que amostras), a me'diana sem as paradas e as medianas de preparo,
 GPU, volta. Depois as se'ries de fps, GPU (ms) e preparo (ms), para comparar runs cena a cena.
"""
import re
import statistics
import sys

RUNS = r"D:\VIctoryWorkspace\runs"
RX = re.compile(
    r"T\d\d:\d\d:\d\d\.\d+Z.*host: ([0-9.]+) fps, ([0-9.]+) ms/frame \(([0-9.]+) preparing: copies ([0-9.]+) ms [^,]*, "
    r"textures ([0-9.]+) ms[^;]*; ([0-9.]+) on the GPU; ([0-9.]+) copying back[^)]*\)(?:.*, (\d+) draws/frame.*?\((\d+) being made\))?"
)


def main(argv):
    limite, runs = 1000.0, []
    i = 0
    while i < len(argv):
        if argv[i] == "--limite":
            limite = float(argv[i + 1])
            i += 2
        else:
            runs.append(argv[i])
            i += 1
    for run in runs:
        rows = []
        try:
            f = open(rf"{RUNS}\{run}\run.err", encoding="utf-8", errors="replace")
        except OSError as e:
            print(f"== {run}: {e}")
            continue
        with f:
            for l in f:
                m = RX.search(l)
                if m:
                    rows.append(tuple(float(g) if g is not None else None for g in m.groups()))
        world = rows[7:]
        if not world:
            print(f"== {run}: sem linhas de fps")
            continue
        med = statistics.median
        fps, ms = [r[0] for r in world], [r[1] for r in world]
        stalls = [(k, r[1]) for k, r in enumerate(world) if r[1] > limite]
        clean = [r for r in world if r[1] <= limite]
        made = [int(r[8]) for r in world if r[8] is not None]
        print(f"== {run}: {len(world)} amostras no mundo | mediana {med(fps):.1f} fps ({med(ms):.0f} ms) | "
              f"paradas > {limite:.0f} ms: {len(stalls)} (soma {sum(s for _, s in stalls) / 1000:.1f} s) | "
              f"sem paradas: {len(clean)} amostras, {med([r[0] for r in clean]) if clean else 0:.1f} fps")
        if clean:
            p90 = sorted(r[1] for r in clean)[int(len(clean) * 0.9)]
            print(f"   sem paradas: preparo {med([r[2] for r in clean]):.0f} ms | copias {med([r[3] for r in clean]):.1f} | "
                  f"GPU {med([r[5] for r in clean]):.1f} | volta {med([r[6] for r in clean]):.1f} | p90 do quadro {p90:.0f} ms")
        print("   paradas (amostra, s):", ", ".join(f"{k}:{s / 1000:.1f}" for k, s in stalls) or "nenhuma")
        if made:
            print(f"   pipelines sendo feitos em jogo: pico {max(made)}, amostras com algum {sum(1 for x in made if x)} de {len(made)}")
        print("   fps :", " ".join(f"{r[0]:.0f}" for r in world))
        print("   GPU :", " ".join(f"{r[5]:.0f}" for r in world))
        print("   prep:", " ".join(f"{r[2]:.0f}" for r in world))


if __name__ == "__main__":
    main(sys.argv[1:])
