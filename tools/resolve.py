""" Resolve, num arquivo em cherry-pick, cada bloco de conflito por uma regra simples e explicita.

    python tools\\resolve.py <arquivo> <saida> --theirs-para <n1,n2,..> [--ours-para n3,..]

    Os blocos de conflito (<<<<<<< ... ======= ... >>>>>>>) sao numerados desde 1. `--theirs-para`
    toma o lado que veio (o commit aplicado) para esses blocos, com `wait_for_all(host, &self.list)`
    trocado por `wait_for_all(host, self)` (a assinatura do main novo); `--ours-para` toma o lado
    do main. Os blocos nao nomeados param com erro: nenhum arquivo e' gravado pela metade.
"""
import re
import sys

BLOCK = re.compile(
    rb"<<<<<<< [^\n]*\n(.*?)^=======\n(.*?)^>>>>>>> [^\n]*\n", re.S | re.M
)


def main():
    path, out = sys.argv[1], sys.argv[2]
    theirs, ours, both, keep = [], [], [], []
    if "--theirs-para" in sys.argv:
        theirs = [int(x) for x in sys.argv[sys.argv.index("--theirs-para") + 1].split(",")]
    if "--ours-para" in sys.argv:
        ours = [int(x) for x in sys.argv[sys.argv.index("--ours-para") + 1].split(",")]
    if "--ambos-para" in sys.argv:
        both = [int(x) for x in sys.argv[sys.argv.index("--ambos-para") + 1].split(",")]
    if "--manter-para" in sys.argv:
        keep = [int(x) for x in sys.argv[sys.argv.index("--manter-para") + 1].split(",")]
    data = open(path, "rb").read()
    n = [0]

    def pick(m):
        n[0] += 1
        if n[0] in theirs:
            t = m.group(2).replace(b"wait_for_all(host, &self.list)", b"wait_for_all(host, self)")
            return t
        if n[0] in ours:
            return m.group(1)
        if n[0] in both:
            return m.group(1) + m.group(2)
        if n[0] in keep:
            return m.group(0)
        raise SystemExit(f"bloco {n[0]} sem regra; nada gravado")

    new = BLOCK.sub(pick, data)
    open(out, "wb").write(new)
    print(f"{n[0]} blocos resolvidos")


if __name__ == "__main__":
    main()
