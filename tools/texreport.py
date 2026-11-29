""" Métricas de textura e de VRAM de uma run, lidas do run.err (última ocorrência de cada linha).

    python tools\\texreport.py 20261128-235259 [outra-run ...]

 Serve para comparar o controle e a candidata nas mesmas unidades (regra 21b do AGENTS.md).
"""
import os
import re
import sys

RUNS = r"D:\VIctoryWorkspace\runs"

PATTERNS = [
    ("passes sem sala (falta de sala)", r"passes that made none for lack of room: (\d+)"),
    ("texturas sem cópia do host", r"(\d+) title textures have no host copy yet \((\d+) MB"),
    ("cópias vivas que o título preenche", r"host copies the title fills: (\d+) alive (\d+) MB"),
    ("cópias vivas que o host renderiza", r"host copies the host renders to or writes: (\d+) alive (\d+) MB"),
    ("blocos de textura / livres / staging (MB)", r"memory in blocks[^:]*: (\d+) MB of textures(?:, (\d+) MB of them free[^,]*)?, (\d+) MB"),
    ("placa em uso / orçamento (MB)", r"the card: (\d+) MB in use of a budget of (\d+) MB, (\d+) MB of the PC's memory shared"),
    ("fila: slots / vencidos / mais velho (quadros) / aguardando memória / parcial", r"the queue: (\d+) slots, (\d+) of them due \(the oldest written (\d+) frames ago\), (\d+) waiting for their memory, (\d+) uploaded in part"),
    ("uploads gravados / deixados de fora (por quadro)", r"texture uploads: (\d+) recorded, (\d+) left out"),
    ("cortadas de intervalo livre sem sala (desde o início)", r"a texture is cut from a free range of a block the pool holds although the card has no room for new ones"),
    ("já na placa, atualizadas sem sala (desde o início)", r"brought up to date although the card has no room for new ones"),
    ("uploads totais / MB / esperando / não mapeadas", r"textures picked by index: (\d+) uploaded so far \((\d+) MB\), (\d+) waiting, (\d+) passed over unmapped"),
]


def last(path, pattern):
    found = None
    count = 0
    rx = re.compile(pattern)
    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            m = rx.search(line)
            if m:
                found = m
                count += 1
    return (found.groups() if found else None), count


def main(argv):
    for run in argv:
        err = os.path.join(RUNS, run, "run.err")
        summary = os.path.join(RUNS, run, "summary.txt")
        print(f"=== {run} ===")
        if not os.path.exists(err):
            print("  sem run.err")
            continue
        med = "?"
        if os.path.exists(summary):
            text = open(summary, encoding="utf-8-sig", errors="replace").read()
            m = re.search(r"fps no mundo:\s+mediana=([\d.]+)\s+amostras=(\d+)", text)
            if m:
                med = f"{m.group(1)} FPS ({m.group(2)} amostras)"
        print(f"  mediana no mundo: {med}")
        for label, pattern in PATTERNS:
            groups, count = last(err, pattern)
            where = "—" if groups is None else " ".join(g for g in groups if g is not None)
            if "so_far" in label or "desde o início" in label:
                where = f"{count} avisos" if groups is not None else "—"
            print(f"  {label}: {where}")
        with open(err, encoding="utf-8", errors="replace") as f:
            lost = sum(1 for line in f if re.search(r"device removed|DEVICE_HUNG|device lost|device went", line, re.I))
        print(f"  linhas de device removed/hung/lost: {lost}")


if __name__ == "__main__":
    main(sys.argv[1:])
