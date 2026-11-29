""" Medianas de nu'meros de linhas de log de uma run (todas as ocorrencias de cada espcie de linha).

    python tools\\keymed.py <run-A> <run-B> [<run-C> ...]

 Cada linha da tabela: o que, e para cada run a mediana (e p90) do nu'mero capturado. Compara runs nas
 mesmas unidades (regra 21b). Serve para fps/preparing/copias, perguntas ao kernel sobre a memoria, etc.
"""
import os
import re
import statistics
import sys

RUNS = r"D:\VIctoryWorkspace\runs"

# (rotulo, regex da linha; o primeiro grupo entre parenteses e' o nu'mero medido)
KEYS = [
    ("fps (linha de fps)", r"victory_gpu::host: ([0-9.]+) fps, [0-9.]+ ms/frame"),
    ("ms por quadro", r"victory_gpu::host: [0-9.]+ fps, ([0-9.]+) ms/frame"),
    ("preparing (ms)", r"ms/frame \(([0-9.]+) preparing: copies"),
    ("copias (ms)", r"preparing: copies ([0-9.]+) ms"),
    ("GPU (ms)", r"; ([0-9.]+) on the GPU;"),
    ("volta / copying back (ms)", r"; [0-9.]+ on the GPU; ([0-9.]+) copying back"),
    ("perguntas ao kernel sobre a memoria (ms)", r"asking about title memory per frame, all threads: \d+ kernel askings over \d+ MB \(([0-9.]+) ms"),
    ("GB perguntados ao kernel por quadro", r"asking about title memory per frame, all threads: \d+ kernel askings over (\d+) MB"),
    ("thread que submete: perguntas ao write-watch (ms)", r"the submitting thread: ([0-9.]+) ms asking the write watch"),
    ("thread que submete: passos das listas (ms)", r"the submitting thread: .*?([0-9.]+) in the lists' steps \(refreshes"),
    ("thread que submete: refreshes (ms)", r"in the lists' steps \(refreshes ([0-9.]+) in"),
    ("passe do heap: olhar slots (ms)", r"the pass over the heap's views per frame: ([0-9.]+) ms looking at slots"),
    ("refreshes de textura (ms)", r"texture refreshes per frame, all threads: ([0-9.]+) ms"),
    ("aterrissagem: trazer o que foi buscado (ms)", r"merging what was fetched ([0-9.]+) ms \("),
    ("faltas de pagina por quadro", r"; (\d+) page faults;"),
    ("arena: dispatches que constroem por quadro", r"per frame \d+ dispatches that read, (\d+) that build"),
    ("arena: pa'ginas recusadas por quadro", r"(\d+(?:\.\d+)?) pages turned down"),
    ("blocos do pool (MB)", r"memory in blocks[^:]*: (\d+) MB of textures"),
]


def values(path, rx):
    out = []
    r = re.compile(rx)
    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            m = r.search(line)
            if m:
                try:
                    out.append(float(m.group(1)))
                except ValueError:
                    pass
    return out


def main(argv):
    runs = argv
    for label, rx in KEYS:
        cells = []
        for run in runs:
            v = values(os.path.join(RUNS, run, "run.err"), rx)
            if not v:
                cells.append("-")
                continue
            v.sort()
            p90 = v[min(len(v) - 1, int(len(v) * 0.9))]
            fmt = (lambda x: f"{x:.0f}") if v[-1] >= 100 else (lambda x: f"{x:.1f}")
            cells.append(f"{fmt(statistics.median(v))} (p90 {fmt(p90)}; n={len(v)})")
        print(f"{label:48s} | " + " | ".join(f"{run[-6:]}: {c}" for run, c in zip(runs, cells)))


if __name__ == "__main__":
    main(sys.argv[1:])
