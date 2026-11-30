""" Porta de maquina quieta: so' deixa a run comecar quando o CPU ocupado FORA do nosso processo esta' baixo.

    python tools\\quietgate.py [--max-fora 20] [--espera 1200] [--amostra 10] [--pausa 20]

    Em 30/11 as mesmas arvores fizeram 19,1-19,6 com 22-29% do PC ocupado fora do jogo e 17,7-17,9 com 40-42% (o
    Chrome do jogador): a carga externa muda de minuto a minuto e decide o numero mais do que a mudanca testada.
    Amostra o tempo de CPU de todos os processos por `--amostra` segundos a cada `--amostra + --pausa`; quando a
    soma fora do nosso processo (python, powershell e robocopy nossos exclusos; o ZCode do agente entra) fica em
    `--max-fora`% do PC ou menos, sai com 0 e imprime a amostra; depois de `--espera` segundos sai com 1.
"""
import argparse
import time

import psutil

ap = argparse.ArgumentParser()
ap.add_argument("--max-fora", type=float, default=20)
ap.add_argument("--espera", type=float, default=1200)
ap.add_argument("--amostra", type=float, default=10)
ap.add_argument("--pausa", type=float, default=20)
a = ap.parse_args()
NCPU = psutil.cpu_count()
ME = {"python.exe", "powershell.exe", "robocopy.exe", "pwsh.exe"}


def snap():
    d = {}
    for p in psutil.process_iter(["pid", "name"]):
        try:
            d[p.info["pid"]] = (p.info["name"], sum(p.cpu_times()[:2]))
        except (psutil.NoSuchProcess, psutil.AccessDenied):
            pass
    return d


start = time.time()
while True:
    a0 = snap()
    t0 = time.time()
    time.sleep(a.amostra)
    b = snap()
    dt = time.time() - t0
    by = {}
    for pid, (name, c) in b.items():
        if pid in a0:
            by[name] = by.get(name, 0.0) + (c - a0[pid][1]) / dt / NCPU * 100
    fora = sum(v for k, v in by.items() if k not in ME and k != "System Idle Process")
    top = ", ".join(f"{k} {v:.0f}%" for k, v in sorted(by.items(), key=lambda x: -x[1]) if k != "System Idle Process" and k not in ME and v >= 0.5)[:150]
    print(f"{time.strftime('%H:%M:%S')} fora do nosso processo: {fora:.0f}% do PC | {top}", flush=True)
    if fora <= a.max_fora:
        print("QUIETO: pode lancar", flush=True)
        raise SystemExit(0)
    if time.time() - start > a.espera:
        print("NAO FEZ SILENCIO dentro da espera: lancar mesmo assim seria comparar com carga", flush=True)
        raise SystemExit(1)
    time.sleep(a.pausa)
