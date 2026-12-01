""" A thread cuja pilha passa por uma palavra (ex.: a funcao que fechou a lista com erro), com os quadros nossos.

    python tools\\threadwith.py runs\\<run>\\stacks.txt <palavra> [<palavra2> ...]
"""
import re
import sys

ls = open(sys.argv[1], encoding="utf-8", errors="replace").read().splitlines()
words = sys.argv[2:]
BS = chr(92)
cur, out = None, []
for x in ls:
    if re.match(r"^\.? *\d+ +Id: ", x):
        cur = [x.strip(), []]
        out.append(cur)
    elif cur is not None:
        cur[1].append(x)


def clean(x):
    x = re.sub(r"\[/rustc[^\]]*\]", "", x.strip())
    i = x.find("[" + "D:" + BS + "VIctoryWorkspace")
    return (x[:i] + "[...]" if i > 0 else x)[:200]


for head, frames in out:
    if all(any(w in f for f in frames) for w in words):
        print("========", head[:70])
        for f in [clean(f) for f in frames if "victory!" in f or "d3d12" in f.lower() or "nvwgf" in f.lower() or "kernelbase" in f.lower()][:34]:
            print("    ", f)
