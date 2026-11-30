""" Pilhas de um minidump ja' salvas pelo cdb (tools\\stacks.py nao abre o dump: le o txt).

    cdb -z <dump.dmp> -y <pasta com victory.pdb> -c ".lines; ~*kn 60; q" > stacks.txt
    python tools\\stacks.py stacks.txt [nome-da-thread ...]

    Sem nomes: uma linha por thread que tem quadros nossos (victory_gpu / victory_hle / d3d12 / driver).
    Com nomes: as pilhas limpas (sem o ruido de enderecos e o prefixo do rustc).
"""
import re
import sys

PATH = re.compile(r"\[D:\\VIctoryWorkspace\\wt-nvidia-fork9\\")
RUSTC = re.compile(r"\[/rustc[^\]]*\]")
ADDR = re.compile(r"00007ff[0-9a-f]`[0-9a-f]+")


def clean(x: str) -> str:
    x = RUSTC.sub("", x)
    x = PATH.sub("[", x)
    x = ADDR.sub("ADDR", x)
    x = x.replace("victory!", "")
    return x[:200]


def threads(lines):
    out, cur = [], None
    for x in lines:
        if re.match(r"^\.? *\d+ +Id: ", x):
            cur = [x, []]
            out.append(cur)
        elif cur is not None:
            cur[1].append(x)
    return out


def census(lines):
    """ Os quadros nossos (funcao + arquivo + linha) de todas as threads, por quantidade. """
    seen = {}
    frame = re.compile(r"(victory_(?:gpu|hle|shader|loader)::[^\[]+?\+0x[0-9a-f]+) \[([^\]]+)\]")
    for head, body in threads(lines):
        found = []
        for f in body:
            m = frame.search(f)
            if m:
                site = f"{m.group(1).strip()} [{m.group(2)}]"
                if site not in found:
                    found.append(site)
        for site in found:
            seen.setdefault(site, []).append(head.split()[0].lstrip("."))
    for site, who in sorted(seen.items(), key=lambda kv: -len(kv[1])):
        print(f"{len(who):3d} x {site[:150]}  threads={','.join(who[:8])}")


def main():
    lines = open(sys.argv[1], encoding="utf-8", errors="replace").read().split("\n")
    wanted = sys.argv[2:]
    if wanted == ["census"]:
        census(lines)
        return
    if wanted == ["raw"]:
        # A stack read as memory (dps @rsp): our return addresses, in order, once each.
        seen = []
        for x in lines:
            if "victory!" not in x:
                continue
            x = re.sub(r"^[0-9a-f`]+ +", "", x.strip())
            x = clean(x)
            site = x.split("[")[0]
            if ("std::" in site or "core::" in site) and "thread" not in site and "panic" not in site:
                continue
            if x not in seen:
                seen.append(x)
        for x in seen:
            print(x)
        return
    for head, body in threads(lines):
        name = re.search(r'"([^"]+)"', head)
        name = name.group(1) if name else ""
        frames = [f for f in body if re.search(r"victory_gpu|victory_hle|d3d12|nvwgf|dxgi", f)]
        if not wanted:
            if frames:
                print(f"{len(frames):3d} | {head.strip()[:100]}")
            continue
        if name in wanted or (not name and head.split()[0].lstrip(".") in wanted):
            print("=========== " + (name or head.split()[0]))
            for f in body[:60]:
                if f.strip():
                    print("  " + clean(f.strip()))


if __name__ == "__main__":
    main()
