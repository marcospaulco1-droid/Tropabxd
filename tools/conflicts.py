""" Mostra os blocos de conflito de um arquivo em merge, numerados e compactos.

    python tools\\conflicts.py <arquivo> [--linhas 40] [--bloco N] [--todas]

    Cada bloco: numero, linhas, o lado nosso (HEAD: o main novo) e o lado deles (a nossa linha),
    cortados em `--linhas` linhas por lado (as linhas de codigo contam poupar contexto em branco).
"""
import re
import sys

BLOCK = re.compile(r"^<<<<<<< [^\n]*\n(.*?)^=======\n(.*?)^>>>>>>> [^\n]*\n", re.S | re.M)


def main():
    path = sys.argv[1]
    lim = int(sys.argv[sys.argv.index("--linhas") + 1]) if "--linhas" in sys.argv else 40
    want = None
    if "--bloco" in sys.argv:
        want = int(sys.argv[sys.argv.index("--bloco") + 1])
    text = open(path, encoding="utf-8", errors="replace").read()
    for n, m in enumerate(BLOCK.finditer(text), 1):
        if want is not None and n != want:
            continue
        ours, theirs = m.group(1), m.group(2)
        line = text.count("\n", 0, m.start()) + 1
        co = [x for x in ours.split("\n") if x.strip()]
        ct = [x for x in theirs.split("\n") if x.strip()]
        print(f"##### bloco {n} na linha {line}: nosso {len(ours.splitlines())} linhas ({len(co)} de codigo), deles {len(theirs.splitlines())} ({len(ct)})")
        if len(co) <= lim and len(ct) <= lim or "--todas" in sys.argv:
            print("--- NOSSO (main novo):")
            print(ours.rstrip("\n"))
            print("--- DELES (nossa linha):")
            print(theirs.rstrip("\n"))
        else:
            same = co == ct
            print(f"  (codigo igual dos dois lados: {same})")
            print("--- NOSSO, inicio:")
            print("\n".join(ours.splitlines()[: lim // 2]))
            print("--- NOSSO, fim:")
            print("\n".join(ours.splitlines()[-lim // 2 :]))
            print("--- DELES, inicio:")
            print("\n".join(theirs.splitlines()[: lim // 2]))
            print("--- DELES, fim:")
            print("\n".join(theirs.splitlines()[-lim // 2 :]))
        print()


if __name__ == "__main__":
    main()
