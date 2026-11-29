"""Compara as listas de `victory translate --cache --list` de duas arvores, shader por shader.

Uso: python compare_entries.py <lista A> <lista B> [run.err ...]

Cada linha da lista: `shader <hash do conteiner> translated|cached <hash da entrada>` ou `... failed`.
Hash de entrada igual = traducao igual (DXIL e metadados que a run le).
Com um ou mais run.err, diz tambem quais dos shaders ligados nessas runs (`first bind`) mudaram,
na ordem em que aparecem: e a lista de suspeitos quando uma arvore regride.
So numeros e hashes; nada do jogo sai daqui.
"""
import re
import sys


def load(path):
    out = {}
    raw = open(path, 'rb').read()  # o PowerShell grava `*>` em UTF-16
    text = raw.decode('utf-16') if raw[:2] in (b'\xff\xfe', b'\xfe\xff') else raw.decode('utf-8', errors='replace')
    for line in text.splitlines():
        m = re.match(r'shader ([0-9a-f]{16}) (translated|cached|failed)(?: ([0-9a-f]{16}))?', line.strip())
        if m:
            out[m.group(1)] = m.group(3)  # None = nao traduz
    return out


a, b = load(sys.argv[1]), load(sys.argv[2])
both = [h for h in a if h in b]
same = [h for h in both if a[h] and a[h] == b[h]]
changed = [h for h in both if a[h] and b[h] and a[h] != b[h]]
gained = [h for h in both if not a[h] and b[h]]
lost = [h for h in both if a[h] and not b[h]]
neither = [h for h in both if not a[h] and not b[h]]
print(f'conteineres: {len(both)} (A={len(a)}, B={len(b)})')
print(f'  traducao igual:            {len(same)}')
print(f'  traducao MUDOU:            {len(changed)}')
print(f'  so B traduz (ganho):       {len(gained)}')
print(f'  so A traduz (perda):       {len(lost)}')
print(f'  nenhuma traduz:            {len(neither)}')
changed_set, gained_set, lost_set = set(changed), set(gained), set(lost)
for log in sys.argv[3:]:
    seen, rows = set(), []
    for line in open(log, encoding='utf-8', errors='replace'):
        m = re.search(r'first bind .*frame=(\d+) stage="(\w+)" size=(\d+) hash=([0-9a-f]{16})', line)
        if m and m.group(4) not in seen:
            seen.add(m.group(4))
            rows.append((int(m.group(1)), m.group(2), m.group(4)))
    hit = [(f, s, h, 'MUDOU' if h in changed_set else 'ganho' if h in gained_set else 'perda')
           for f, s, h in rows if h in changed_set or h in gained_set or h in lost_set]
    print(f'\n{log}: {len(rows)} shaders ligados; {sum(1 for x in hit if x[3] == "MUDOU")} com traducao mudada, '
          f'{sum(1 for x in hit if x[3] == "ganho")} ganhos, {sum(1 for x in hit if x[3] == "perda")} perdidos')
    for f, s, h, what in hit[:40]:
        print(f'  frame {f:>5}  {s:<8} {h}  {what}')
    if len(hit) > 40:
        print(f'  ... e mais {len(hit) - 40}')
