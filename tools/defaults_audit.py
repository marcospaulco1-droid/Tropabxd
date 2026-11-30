""" Auditoria de PADROES que viraram num intervalo de commits (o ponto cego do diff de variaveis).

    python tools\\defaults_audit.py <base>..<head> [<repo>]

    Um diff de ambiente so ve variavel que mudou de valor; nao ve um padrao que virou no codigo
    (a luz da agua: na C11 ligada por padrao, no main de 30/11 `left out by default on 32-lane hosts` -
    o mar saiu azul escuro e nenhum -Switch mostrava, H44/H45). Isto lista, do intervalo, os commits
    cujo assunto fala em padrao, e de cada um os switches nomeados no diff, para a fila de decisoes:
    ligar, desligar ou medir - um por um, antes de chamar a arvore de adotada.
"""
import re
import subprocess
import sys

WORDS = re.compile(r"by default|off by default|on by default|left out|opt[- ]in|opt[- ]out|defaults?\b|de fault", re.I)
SWITCH = re.compile(rb"VICTORY_[A-Z0-9_]+")


def git(repo, *args):
    return subprocess.run(["git", "-C", repo, *args], capture_output=True, check=False).stdout


def main():
    if ".." not in sys.argv[1]:
        raise SystemExit("uso: defaults_audit.py <base>..<head> [<repo>]")
    repo = sys.argv[2] if len(sys.argv) > 2 else r"D:\VIctoryWorkspace\VIctory"
    rng = sys.argv[1]
    log = git(repo, "log", "--no-merges", "--format=%h%x01%cd%x01%s", "--date=format:%d %H:%M", rng).decode("utf-8", "replace")
    rows = []
    for line in log.splitlines():
        parts = line.split("\x01")
        if len(parts) != 3:
            continue
        h, date, subject = parts
        body = git(repo, "log", "-1", "--format=%b", h).decode("utf-8", "replace")
        if not (WORDS.search(subject) or WORDS.search(body)):
            continue
        added = git(repo, "show", "--format=", "--unified=0", h)
        news = sorted({s.decode() for s in SWITCH.findall(added)})
        rows.append((date, h, subject[:110], news))
    print(f"{len(rows)} commits de padrao em {rng}")
    for date, h, subject, news in rows:
        print(f"{date} {h} {subject}")
        if news:
            print("      switches no diff: " + " ".join(news[:14]) + (" ..." if len(news) > 14 else ""))


if __name__ == "__main__":
    main()
