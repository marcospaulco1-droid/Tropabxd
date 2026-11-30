""" Os fios do jogo, por nome e por tempo de CPU: quem gasta o processador DENTRO do victory.exe.

    python tools\\threads.py --pid <victory.exe> --segundos 300 [--cada 2] [--top 24] [--out runs\\<run>\\threads.csv]

    O tempo por fio e' tempo de CPU (usuario + kernel), nao de relogio: se o fio que submete gasta o mesmo tempo
    de CPU por quadro em duas runs e o relogio difere, a diferenca e' preemptacao (outro processo levando o nucleo),
    nao trabalho. Os fios nossos tem descricao (victory-reaper, victory-sweep, ...); os do titulo nao tem.
    Cada linha do resumo: % de UM fio logico (100 = um nucleo inteiro); o total do processo e' a soma / fios do PC.
"""
import argparse
import ctypes
import csv
import os
import time
from ctypes import wintypes

import psutil

k32 = ctypes.WinDLL("kernel32", use_last_error=True)
k32.OpenThread.restype = wintypes.HANDLE
k32.OpenThread.argtypes = [wintypes.DWORD, wintypes.BOOL, wintypes.DWORD]
k32.GetThreadDescription.argtypes = [wintypes.HANDLE, ctypes.POINTER(ctypes.c_wchar_p)]
k32.LocalFree.argtypes = [ctypes.c_void_p]


def thread_name(tid):
    h = k32.OpenThread(0x0800, False, tid)  # THREAD_QUERY_LIMITED_INFORMATION
    if not h:
        return ""
    try:
        desc = ctypes.c_wchar_p()
        if k32.GetThreadDescription(h, ctypes.byref(desc)) == 0 or not desc.value:
            return ""
        name = desc.value
        k32.LocalFree(ctypes.cast(desc, ctypes.c_void_p))
        return name
    finally:
        k32.CloseHandle(h)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--pid", type=int, required=True)
    ap.add_argument("--segundos", type=float, default=300)
    ap.add_argument("--cada", type=float, default=2)
    ap.add_argument("--top", type=int, default=24)
    ap.add_argument("--out", default="")
    a = ap.parse_args()
    p = psutil.Process(a.pid)
    ncpu = psutil.cpu_count()
    names, total, born, first, last = {}, {}, {}, {}, {}
    prev = {}
    start = t0 = time.time()
    rows = []
    while time.time() - start < a.segundos:
        try:
            ts = {t.id: t.user_time + t.system_time for t in p.threads()}
        except (psutil.NoSuchProcess, psutil.AccessDenied):
            break
        now = time.time()
        dt = now - t0
        t0 = now
        line = {}
        for tid, t in ts.items():
            if tid not in names:
                names[tid] = thread_name(tid)
                born[tid] = now - start
            if tid in prev:
                d = t - prev[tid]
                total[tid] = total.get(tid, 0.0) + d
                first.setdefault(tid, now)
                last[tid] = now
                if d > 0.05:
                    line[names[tid] or f"fio {tid}"] = round(d / dt * 100, 1)
        prev = ts
        rows.append(line)
        time.sleep(a.cada)
    span = time.time() - start
    # por nome: fios com o mesmo nome se juntam. A media e' o tempo de CPU de todos eles dividido pela RUN inteira -
    # dividido pela vida de cada fio, um fio curto (a varredura de memoria nasce e mora a cada 5 s) parecia um
    # nucleo inteiro (30/11: "victory-process-memory 128%" numa run em que ele ficou em ~0,2 fio).
    by_name = {}
    for tid, t in total.items():
        n = names[tid] or "(sem nome: fios do titulo ou da runtime)"
        s = by_name.setdefault(n, [0.0, 0, 0.0])
        s[0] += t
        s[1] += 1
        s[2] = max(s[2], t / max(1.0, last[tid] - first[tid]) * 100)
    for n, s in by_name.items():
        s[0] = s[0] / span * 100
    out.append(f"processo {a.pid} ({p.name()}), {span:.0f} s, {ncpu} fios logicos; tempos em % de UM fio logico")
    out.append(f"  soma de todos os fios: {sum(v[0] for v in by_name.values()):6.1f}%  (= {sum(v[0] for v in by_name.values()) / ncpu:5.1f}% do PC)")
    out.append(f"  {'nome do fio (do nosso) ou grupo':58s} {'fios':>4s} {'media':>7s} {'max 1':>6s}")
    for n, (mean, cnt, mx) in sorted(by_name.items(), key=lambda x: -x[1][0])[:a.top]:
        out.append(f"  {n[:58]:58s} {cnt:4d} {mean:7.1f} {mx:6.1f}")
    text = "\n".join(out)
    print(text)
    if a.out:
        keys = []
        for r in rows:
            for k in r:
                if k not in keys:
                    keys.append(k)
        with open(a.out, "w", newline="", encoding="utf-8") as f:
            w = csv.DictWriter(f, fieldnames=["segundo"] + keys)
            w.writeheader()
            for i, r in enumerate(rows):
                w.writerow({"segundo": round(i * a.cada, 1), **r})


if __name__ == "__main__":
    main()
