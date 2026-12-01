""" Dos stacks.txt do cdb: uma linha por thread com os primeiros quadros nossos, e a thread da falha por inteiro.

    python tools\\dumpthreads.py runs\\<run>\\stacks.txt [palavra da falha]
"""
import re
import sys

ls = open(sys.argv[1], encoding="utf-8", errors="replace").read().splitlines()
needle = sys.argv[2] if len(sys.argv) > 2 else "host GPU failure"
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
    return (x[:i] + "[...]" if i > 0 else x)[:170]


print(len(out), "threads")
for head, frames in out:
    name = re.search(r'"([^"]*)"', head)
    ours = [clean(f) for f in frames if "victory!" in f][:2]
    print("==", head[:46].lstrip(". "), (name.group(1) if name else "")[:26], "|", ours[0][40:150] if ours else "(sem quadros nossos)")
print()
for head, frames in out:
    if any(needle in f for f in frames) or any("fail" in f and "victory_gpu" in f for f in frames[:12]):
        print("======== thread da falha:", head[:60])
        for f in [clean(f) for f in frames if "victory!" in f or "d3d12" in f.lower() or "nvwgf" in f.lower()][:30]:
            print("    ", f)
