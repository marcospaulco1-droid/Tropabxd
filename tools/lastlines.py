""" As ultimas linhas de medicao de duas runs, lado a lado, para comparar termo a termo (sem tabelar na mao).

    python tools\\lastlines.py <run-A> <run-B> <padrao-regex> [<padrao-regex> ...]

    Cada padrao: a ultima linha do run.err que casa, das duas runs, sem o prefixo de tempo e modulo.
"""
import os
import re
import sys

WS = r"D:\VIctoryWorkspace"


def last(run, pattern):
    hit = ""
    try:
        with open(os.path.join(WS, "runs", run, "run.err"), encoding="utf-8", errors="replace") as f:
            for l in f:
                if re.search(pattern, l):
                    hit = l
    except OSError as e:
        return str(e)
    return re.sub(r"^.*?victory_[a-z]+::[a-z_:]+: ", "", hit).rstrip()


def main():
    a, b, *pats = sys.argv[1:]
    for p in pats:
        print(f"=== /{p}/")
        for run in (a, b):
            print(f"  [{run[-6:]}] {last(run, p)[:1500]}")
        print()


if __name__ == "__main__":
    main()
