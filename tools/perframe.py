""" As linhas "per frame" do log, em mediana ao longo da run (a ultima linha so' vale o ultimo segundo).

    python tools\\perframe.py <run> [<run> ...] [--min-draws 2000]

    Le o run.err, acha a janela do mundo pesado (da primeira a' ultima linha de fps com draws >= --min-draws) e
    dela tira a mediana de cada medida "per frame" que o host escreve a cada poucos segundos. Uma tabela feita com
    a ultima linha (30/11, H55 x H54) leu o ultimo segundo da cena e pareceu a run inteira; daqui em diante e' isto.
"""
import re
import statistics as st
import sys

FPS = re.compile(r"(\d+\.\d+) fps, (\d+\.\d+) ms/frame \((\d+\.\d+) preparing: copies ([\d.]+) ms")
DRAWS = re.compile(r"(\d+) draws/frame")
# (nome, regua com um numero entre parenteses) - os nomes saem como estao aqui
M = [
    ("preparo", r"preparing per frame, the submitting thread: ([\d.]+) ms"),
    ("relogio_escrita", r"ms in its submissions: ([\d.]+) asking the write watch"),
    ("bytes_sob_voos", r"asking the write watch.*?, ([\d.]+) putting the title's bytes"),
    ("passos_listas", r"under flights' writes, ([\d.]+) in the lists' steps"),
    ("refreshes", r"\(refreshes ([\d.]+) in"),
    ("flushes", r"refreshes [\d.]+ in (\d+) flushes of"),
    ("tells", r"flushes of (\d+),"),
    ("nao_copiam_nada", r"flushes of \d+, (\d+) of them known to copy nothing"),
    ("varias_threads", r"known to copy nothing, (\d+) on several threads"),
    ("copias_preench", r"shader writes; copies and fills ([\d.]+)"),
    ("copias_na_placa", r"([\d.]+) for copies in the card's memory"),
    ("trava_envio", r"ahead of these ([\d.]+) waiting for the submission lock"),
    ("passos_planejados", r"submission lock, ([\d.]+) planning steps done on the card"),
    ("heaps_varreduras", r"([\d.]+) the heaps' records and what is swept"),
    ("apos_envio", r"after the sending ([\d.]+)"),
    ("envio_gravacao", r"SUBMIT_SPLIT\): ([\d.]+) ms recording"),
    ("gpu_titulo_ms", r"read a second after the frames\): ([\d.]+) ms in the title's"),
    ("gpu_listas_titulo", r"ms in the title's (\d+) lists"),
    ("gpu_listas_nossas", r"up to date, ([\d.]+) ms in"),
    ("gpu_comparar", r"of our lists that bring the card's copies up to date, ([\d.]+) ms in"),
    ("placa_livre_ms", r"nothing of ours queued ([\d.]+) ms"),
    ("placa_atras_ms", r"ms \(the card about \d+% busy by this count\), ([\d.]+) ms of that while the submitting thread was working"),
    ("placa_ocupada_%", r"the card about (\d+)% busy"),
    ("envio_espera_ms", r"flights each time\), ([\d.]+) ms waiting for the card"),
    ("settles", r"sent ahead per frame: [\d.]+ in ([\d.]+) settles"),
    ("relay_pouso_ms", r"and was ([\d.]+) ms landing in all"),
    ("relay_espera_ms", r"that thread waited ([\d.]+) ms for the card with nothing to land"),
    ("thin_chamadas", r"\(VICTORY_THIN\): (\d+) in"),
    ("thin_ms", r"\(VICTORY_THIN\): \d+ in ([\d.]+) ms"),
    ("texturas_refr_ms", r"texture refreshes per frame, all threads: ([\d.]+) ms"),
]
M = [(n, re.compile(p)) for n, p in M]


def load(run, min_draws):
    ls = open(f"runs/{run}/run.err", encoding="utf-8", errors="replace").read().splitlines()
    heavy = [k for k, l in enumerate(ls) if FPS.search(l) and (d := DRAWS.search(l)) and int(d.group(1)) >= min_draws]
    if not heavy:
        sys.exit(f"{run}: nenhuma linha de fps com {min_draws}+ draws")
    return ls[heavy[0]:heavy[-1] + 1], (heavy[0], heavy[-1], len(heavy))


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    min_draws = int(sys.argv[sys.argv.index("--min-draws") + 1]) if "--min-draws" in sys.argv else 2000
    data = {}
    for run in args:
        ls, win = load(run, min_draws)
        fps = [float(FPS.search(l).group(1)) for l in ls if FPS.search(l) and DRAWS.search(l) and int(DRAWS.search(l).group(1)) >= min_draws]
        row = {"fps(pesado)": fps}
        for name, rx in M:
            for k in range(1, (rx.groups or 1) + 1):
                v = [float(m.group(k)) for l in ls if (m := rx.search(l))]
                if v:
                    row[name if k == 1 else f"{name}#{k}"] = v
        data[run] = row
        print(f"#{run}: janela do mundo pesado = linhas {win[0]}..{win[1]}, {win[2]} amostras de fps")
    names = ["fps(pesado)"] + [n for r in args for n in data[r] if n not in ("fps(pesado)",) and (r == args[0] or n not in sum(([x for x in data[q]] for q in args[:args.index(r)]), []))]
    print(f"\n{'mediana':16s}" + "".join(f"{r[-6:]:>14s}" for r in args))
    for n in names:
        cells = []
        for r in args:
            v = data[r].get(n)
            cells.append(f"{st.median(v):14.1f}" if v else f"{'-':>14s}")
        print(f"{n:16s}" + "".join(cells))
    print(f"\n{'n':16s}" + "".join(f"{len(data[r].get('preparo', [])):>14d}" for r in args))


if __name__ == "__main__":
    main()
