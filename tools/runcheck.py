""" O resumo de uma run de jogo num comando: termos do quadro, texturas e memoria da placa, piscar, folha de contatos.

    python tools\\runcheck.py <run> [<run> ...]

    Para cada run (pasta em runs\\): (1) veredito, falhas, fila de PSOs; (2) os termos do quadro por faixa de
    draws (tools\\terms.py - os nomes das colunas vem de la); (3) texturas enviadas / esperando sala / passadas
    por nao mapeadas e a memoria da placa por tipo no fim da run; (4) o piscar da gravacao de tela, se houver
    (tools\\flicker.py --pasta), e a folha de contatos dela (tools\\contactsheet.py).

    Referencias medidas em 30/11 (escritorio, RT on, luz da agua on): C11 17,5 fps, 3 quadros com celula
    piscando em 154, ~2.350 texturas esperando no fim; C12 + RT por hardware + WC_NO_BACK_HW 17,1, 1 em 146,
    3.353 esperando. Regra 29: comparar com a arvore anterior no mesmo plano, nao so o numero.
"""
import csv
import os
import re
import statistics as st
import subprocess
import sys

WS = r"D:\VIctoryWorkspace"


def lines(run):
    try:
        return open(os.path.join(WS, "runs", run, "run.err"), encoding="utf-8", errors="replace").read().splitlines()
    except OSError as e:
        sys.exit(str(e))


def summary(run):
    try:
        return open(os.path.join(WS, "runs", run, "summary.txt"), encoding="utf-8-sig", errors="replace").read()
    except OSError:
        return ""


def last(lines_, pattern):
    for l in reversed(lines_):
        if re.search(pattern, l):
            return re.sub(r"^.*?victory_[a-z]+::[a-z_:]+: ", "", l)
    return ""


def check(arg):
    run = arg.replace("\\", "/").removeprefix("runs/").rstrip("/")
    ls = lines(run)
    sm = summary(run)
    get = lambda k: (re.search(k + r":\s*(.*)", sm) or [None, "?"])[1]
    print(f"################ {run}")
    print(f"veredito {get('veredito')} | mundo {get('mundo')} | falhas {sum(bool(re.search(p, l)) for l in ls for p in ('host GPU failure', 'unhandled exception', 'panicked'))}")
    subprocess.run([sys.executable, os.path.join(WS, "tools", "terms.py"), run])
    t = last(ls, r"textures picked by index")
    m = re.search(r"(\d+) uploaded so far.*?, (\d+) waiting, (\d+) passed over unmapped", t)
    if m:
        print(f"texturas: {m.group(1)} enviadas | {m.group(2)} ESPERANDO SALA | {m.group(3)} passadas por nao mapeadas")
    for part in last(ls, r"the card's memory by kind").split("; "):
        print("placa: " + part[:200])
    w = last(ls, r"declared written in write-combined")
    m = re.search(r"(\d+) hash passes over (\d+) pieces.*?(\d+) compare passes; ([\d.]+) MB declared written in write-combined", w)
    if m:
        print(f"copia de volta: {m.group(1)} passes de hash sobre {m.group(2)} pedacos, {m.group(3)} de comparacao; {m.group(4)} MB write-combined deixados na placa")
    # o CPU do PC menos o do jogo: em 30/11 deu 24-44% em toda run (o processo de GPU do Chrome do jogador, sozinho,
    # mediu 45% com o jogo fechado) e o jogo roda em prioridade baixa - comparar so' runs com esta carga parecida
    try:
        sys_rows = list(csv.DictReader(open(os.path.join(WS, "runs", run, "sys.csv"), encoding="utf-8-sig")))[20:]
        live = [r for r in sys_rows if r["cpu_victory"] not in ("", "0.0") and float(r["vram_mib"]) > 8000]
        if live:
            tot = [float(r["cpu_total"]) for r in live]
            vic = [float(r["cpu_victory"]) for r in live]
            other = st.median([a - b for a, b in zip(tot, vic)])
            print(f"CPU do PC: total {st.median(tot):.0f}% | jogo {st.median(vic):.0f}% | FORA DO JOGO {other:.0f}%"
                  + ("  <-- CARGA EXTERNA ALTA (Chrome? apps?): o fps desta run nao compara com uma run limpa" if other > 30 else ""))
    except OSError:
        pass
    rec = os.path.join(WS, "runs", run, "screenrec")
    if os.path.isdir(rec) and any(f.startswith("frame-") for f in os.listdir(rec)):
        out = subprocess.run([sys.executable, os.path.join(WS, "tools", "flicker.py"), run, "--pasta", rec], capture_output=True, text=True, encoding="utf-8", errors="replace").stdout
        for l in out.splitlines()[1:3]:
            print("piscar: " + re.sub(r"\s+", " ", l)[:230])
        sheet = os.path.join(WS, "runs", run, "folha.png")
        subprocess.run([sys.executable, os.path.join(WS, "tools", "contactsheet.py"), rec, "--cada", "6", "--saida", sheet, "--colunas", "5", "--largura", "460"], capture_output=True)
        print(f"folha de contatos: {sheet}")
    print()


if __name__ == "__main__":
    for r in sys.argv[1:]:
        check(r)
