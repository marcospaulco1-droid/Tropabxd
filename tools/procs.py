""" Quem gasta o CPU durante uma run: amostra por processo e por tipo de tempo do sistema (usuario, kernel, interrupcao, DPC).

    python tools\\procs.py --out runs\\<run>\\procs.csv [--segundos 330] [--cada 10] [--top 12]

    O sys.csv do pipeline so' tem o total do PC e o do victory.exe. Em 30/11 (H54 e H55) o total deu 95-99% com o
    victory.exe em 52%: quase metade da maquina era gasta fora do processo do jogo, e o sys.csv nao diz por quem.
    Este roda ao lado do jogo e grava, a cada intervalo: o total do PC, o tempo de usuario, de kernel (system), de
    interrupcao e de DPC (trabalho do driver na kernel), e os processos que mais cresceram em tempo de CPU.
    Custo: uma leitura de psutil por intervalo (menos de um nucleo por segundo).
"""
import argparse
import csv
import os
import time

import psutil

ap = argparse.ArgumentParser()
ap.add_argument("--out", required=True)
ap.add_argument("--segundos", type=float, default=330)
ap.add_argument("--cada", type=float, default=10)
ap.add_argument("--top", type=int, default=12)
a = ap.parse_args()

NCPU = psutil.cpu_count()


def snap():
    procs = {}
    for p in psutil.process_iter(["pid", "name"]):
        try:
            pid = p.info["pid"]
            t = p.cpu_times()
            procs[pid] = (p.info["name"], t.user + t.system)
        except (psutil.NoSuchProcess, psutil.AccessDenied):
            pass
    return procs


def main():
    psutil.cpu_times_percent(None)  # zera o medidor do sistema
    prev, t0 = snap(), time.time()
    start = t0  # o relogio da run e' outro: t0 e' zerado a cada intervalo
    means = {}
    rows = []
    while time.time() - start < a.segundos:
        time.sleep(a.cada)
        procs, now = snap(), time.time()
        dt = now - t0
        t0 = now
        sysd = psutil.cpu_times_percent(None)
        grown = []
        for pid, (name, t) in procs.items():
            if pid in prev:
                d = (t - prev[pid][1]) / dt / NCPU * 100
                if d > 0.2:
                    grown.append((d, name, pid))
                    m = means.setdefault(name, [0.0, 0])
                    m[0] += d
                    m[1] += 1
        prev = procs
        grown.sort(reverse=True)
        row = {"hora": time.strftime("%H:%M:%S"), "cpu_%": round(100 - sysd.idle, 1), "usuario_%": round(sysd.user, 1),
               "kernel_%": round(sysd.system, 1), "interrupcao_%": round(getattr(sysd, "interrupt", 0.0), 1),
               "dpc_%": round(getattr(sysd, "dpc", 0.0), 1)}
        for k, (d, name, pid) in enumerate(grown[:a.top]):
            row[f"p{k + 1}"] = f"{name}#{pid}={d:.1f}"
        rows.append(row)
    keys = list(rows[0].keys()) if rows else []
    for r in rows:
        for k in r:
            if k not in keys:
                keys.append(k)
    os.makedirs(os.path.dirname(a.out), exist_ok=True)
    with open(a.out, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=keys)
        w.writeheader()
        w.writerows(rows)
    print(f"{len(rows)} amostras de {a.cada:.0f} s em {a.out}")
    if rows:
        for k in ("cpu_%", "usuario_%", "kernel_%", "interrupcao_%", "dpc_%"):
            v = [r[k] for r in rows if k in r]
            if v:
                print(f"  {k:14s} media {sum(v) / len(v):5.1f}  maximo {max(v):5.1f}")
    print("  processos por participacao media na run (% do PC):")
    for name, (s, n) in sorted(means.items(), key=lambda x: -x[1][0])[:a.top]:
        print(f"    {name[:34]:34s} {s / max(1, len(rows)):6.1f}")


if __name__ == "__main__":
    main()
