""" O fps por minuto de uma run, separando as amostras em que o jogo esperou uma pipeline ser feita (compilada em jogo).

    python tools\fpsminutes.py <run> [<run> ...] [--min-draws 1500]

    A mediana da run inteira esconde duas coisas (30/11, H59 com 600 s): (1) os primeiros minutos, em que o driver
    recompila shaders nos "D3D Background Thread"; (2) as esperas por pipelines que nao estavam no livro - cada uma
    0,7-3 s, e nelas o fps da amostra cai a 0,3-5 ("fps chega a quase 0"). Aqui cada linha e' um minuto do mundo:
    fps medio com e sem essas amostras, preparo e tempo da placa.
"""
import re
import statistics as st
import sys

FPS = re.compile(r"(\d+\.\d+) fps, (\d+\.\d+) ms/frame \((\d+\.\d+) preparing")
DRAWS = re.compile(r"(\d+) draws/frame")
MADE = re.compile(r"\((\d+) being made\)")
CARD = re.compile(r"the card's time per frame by kind of list \(card meter.*?\): ([\d.]+) ms in the title's")


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    min_draws = int(sys.argv[sys.argv.index("--min-draws") + 1]) if "--min-draws" in sys.argv else 1500
    for arg in args:
        run = arg.replace("\\", "/").removeprefix("runs/").rstrip("/")
        ls = open(f"runs/{run}/run.err", encoding="utf-8", errors="replace").read().splitlines()
        first = next((k for k, l in enumerate(ls) if FPS.search(l) and (d := DRAWS.search(l)) and int(d.group(1)) >= min_draws), None)
        if first is None:
            print(f"#{run}: sem mundo"); continue
        rows, card, minute, t0 = [], None, {}, None
        for l in ls[first:]:
            m = FPS.search(l)
            if m and (d := DRAWS.search(l)) and int(d.group(1)) >= min_draws:
                t = l[11:19]
                if t0 is None:
                    t0 = int(t[0:2]) * 3600 + int(t[3:5]) * 60 + int(t[6:8])
                sec = int(t[0:2]) * 3600 + int(t[3:5]) * 60 + int(t[6:8]) - t0
                made = int((MADE.search(l) or __import__("re").match(r"(0)", "0")).group(1)) if MADE.search(l) else 0
                rows.append((sec, float(m.group(1)), float(m.group(2)), float(m.group(3)), int(d.group(1)), made, card))
            elif (c := CARD.search(l)):
                card = float(c.group(1))
        print(f"#{run[-6:]}: {len(rows)} amostras com {min_draws}+ draws, {rows[-1][0] // 60 + 1} minutos do mundo")
        print(f"  {'min':>3s} {'n':>2s} {'fps':>5s} {'quadro':>6s} {'preparo':>7s} {'placa':>5s} {'draws':>5s} | {'n limpo':>7s} {'fps limpo':>9s} {'quadro limpo':>12s}")
        for r in rows:
            minute.setdefault(r[0] // 60, []).append(r)
        clean_all = []
        for mi, rs in sorted(minute.items()):
            clean = [r for r in rs if r[5] == 0 and r[1] >= 10]
            clean_all += clean
            c = lambda v, xs: (st.mean(v(x) for x in xs) if xs else float("nan"))
            print(f"  {mi + 1:3d} {len(rs):2d} {c(lambda x: x[1], rs):5.1f} {c(lambda x: x[2], rs):6.1f} {c(lambda x: x[3], rs):7.1f} {c(lambda x: x[6] or 0, rs):5.1f} {c(lambda x: x[4], rs):5.0f} | {len(clean):7d} {c(lambda x: x[1], clean):9.1f} {c(lambda x: x[2], clean):12.1f}")
        waits = [l for l in ls if re.search(r"waited_ms=\d+|pass over the screen was waited for", l)]
        w = sum(int(x) for x in (re.search(r"waited_ms=(\d+)", l).group(1) for l in waits if "waited_ms" in l))
        w += sum(int(x) for x in (re.search(r" ms=(\d+) made", l).group(1) for l in waits if "pass over the screen" in l))
        print(f"  LIMPO (sem espera por pipeline, fps >= 10): {len(clean_all)} de {len(rows)} amostras | fps {st.mean(r[1] for r in clean_all):.1f} | quadro {st.mean(r[2] for r in clean_all):.1f} | preparo {st.mean(r[3] for r in clean_all):.1f} | placa {st.mean((r[6] or 0) for r in clean_all):.1f}")
        print(f"  esperas por pipelines feitas em jogo: {len(waits)} eventos, {w / 1000:.1f} s no total")
        print()


if __name__ == "__main__":
    main()
