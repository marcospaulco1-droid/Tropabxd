""" O tempo da placa por PIPELINE, em media ao longo do mundo (as tabelas que o card meter escreve a cada 256 quadros).

    python tools\\cardpipes.py <run> [--min-total 15] [--top 40]

    Pedir VICTORY_CARD_METER_PIPELINES=1 na run: a cada troca de pipeline dentro das listas do titulo o meter
    fecha um par de timestamps, e a cada 256 quadros o log traz "card time by pipeline ... per frame over 256
    frames: T ms in N bindings of K pipelines; the largest follow" e as 48 maiores. Aqui: so' as tabelas do mundo
    (total >= --min-total ms), media por pipeline, quantas vezes e' ligado por quadro e quanto custa cada ligacao
    (us) - o que diz se um passe e' caro por chamada ou por numero de chamadas. O nome vem do scene-shaders.csv
    da run (nomes no shaders.rpf), quando ha'.
"""
import csv
import os
import re
import sys

HEAD = re.compile(r"card time by pipeline .* per frame over (\d+) frames: ([\d.]+) ms in (\d+) bindings of (\d+) pipelines")
ROW = re.compile(r"pipeline\s+([\d.]+) ms a frame in\s+([\d.]+) bindings \(\s*([\d.]+) us each\): (.*)$")


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    min_total = float(sys.argv[sys.argv.index("--min-total") + 1]) if "--min-total" in sys.argv else 15.0
    top = int(sys.argv[sys.argv.index("--top") + 1]) if "--top" in sys.argv else 40
    run = args[0]
    names = {}
    try:
        with open(os.path.join("runs", run, "scene-shaders.csv"), encoding="utf-8-sig") as f:
            for r in csv.DictReader(f):
                if r["names_in_pack"]:
                    names[f"{r['stage']} {r['hash']}"] = r["names_in_pack"]
    except OSError:
        pass
    tables, cur = [], None
    with open(os.path.join("runs", run, "run.err"), encoding="utf-8", errors="replace") as f:
        for l in f:
            if (h := HEAD.search(l)):
                cur = {"frames": int(h.group(1)), "total": float(h.group(2)), "bindings": int(h.group(3)), "kinds": int(h.group(4)), "rows": []}
                tables.append(cur)
            elif cur is not None and (m := ROW.search(l)):
                cur["rows"].append((float(m.group(1)), float(m.group(2)), float(m.group(3)), m.group(4).strip()))
    world = [t for t in tables if t["total"] >= min_total]
    if not world:
        sys.exit(f"{run}: nenhuma tabela com {min_total}+ ms (tabelas: {len(tables)})")
    print(f"#{run[-6:]}: {len(tables)} tabelas de 256 quadros, {len(world)} no mundo (total >= {min_total} ms)")
    print(f"  total por quadro nas tabelas do mundo: min {min(t['total'] for t in world):.1f} / media {sum(t['total'] for t in world) / len(world):.1f} / max {max(t['total'] for t in world):.1f} ms; "
          f"ligacoes de pipeline por quadro: {sum(t['bindings'] for t in world) / len(world):.0f}; tipos: {sum(t['kinds'] for t in world) / len(world):.0f}")
    listed = sum(r[0] for t in world for r in t["rows"]) / len(world)
    mean_total = sum(t["total"] for t in world) / len(world)
    print(f"  as 48 maiores de cada tabela somam {listed:.1f} ms por quadro em media; o resto ({mean_total - listed:.1f} ms) fica fora delas")
    # as 48 maiores por custo de CADA ligacao: passa pesado e raro, ou troca pequena demais
    bins = {">= 1000 us por ligacao": [0.0, 0.0], "300-1000 us": [0.0, 0.0], "100-300 us": [0.0, 0.0], "< 100 us": [0.0, 0.0]}
    for t in world:
        for ms, binds, us, name in t["rows"]:
            k = ">= 1000 us por ligacao" if us >= 1000 else "300-1000 us" if us >= 300 else "100-300 us" if us >= 100 else "< 100 us"
            bins[k][0] += ms / len(world)
            bins[k][1] += binds / len(world)
    for k, (ms, binds) in bins.items():
        print(f"    {k:24s} {ms:6.2f} ms por quadro em {binds:7.1f} ligacoes")
    agg = {}
    for t in world:
        for ms, binds, us, name in t["rows"]:
            a = agg.setdefault(name, [0.0, 0.0, 0.0, 0])
            a[0] += ms / len(world)
            a[1] += binds / len(world)
            a[2] = max(a[2], us)
            a[3] += 1
    print(f"\n  {'ms/quadro':>9s} {'%':>5s} {'ligacoes':>8s} {'us/lig':>7s} {'tabelas':>7s}  pipeline (nome no shaders.rpf)")
    for name, (ms, binds, us, n) in sorted(agg.items(), key=lambda x: -x[1][0])[:top]:
        print(f"  {ms:9.2f} {100 * ms / mean_total:5.1f} {binds:8.1f} {us:7.0f} {n:7d}  {name}  {names.get(name, '')}")


if __name__ == "__main__":
    main()
