""" Procura quadros nossos com uma palavra nos stacks.txt do cdb, com o numero da thread.

    python tools\\framefind.py runs\\<run>\\stacks.txt <regex> [<regex> ...]
"""
import re
import sys

ls = open(sys.argv[1], encoding="utf-8", errors="replace").read().splitlines()
BS = chr(92)
pats = [re.compile(p, re.I) for p in sys.argv[2:]]
head = ""
for i, x in enumerate(ls):
    if re.match(r"^\.? *\d+ +Id: ", x):
        head = x.strip()[:60]
    if "victory!" in x and any(p.search(x) for p in pats):
        y = re.sub(r"\[/rustc[^\]]*\]", "", x.strip())
        k = y.find("[" + "D:" + BS + "VIctoryWorkspace")
        y = (y[:k] + "[...]" if k > 0 else y)
        print(f"{i:5d} {head[-34:]:34s} {y[:170]}")
