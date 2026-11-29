import json, sys, os
base = r"D:\VIctoryWorkspace\runs"
def env(run):
    with open(os.path.join(base, run, "launch.json"), encoding="utf-8-sig") as f:
        j = json.load(f)
    return j.get("environment", {}), j
runs = sys.argv[1:]
envs = []
for r in runs:
    e, j = env(r)
    envs.append({k: v for k, v in e.items() if v is not None and k != "VICTORY_CAPTURE_FRAMES" and k != "VICTORY_KEYS"})
    print(f"{r}: tree={j.get('tree')} commit={str(j.get('commit'))[:10]} mode={j.get('mode')} exe={str(j.get('executable_sha256'))[:12]}\n   note={j.get('note','')[:150]}")
keys = sorted(set().union(*[set(e) for e in envs]))
print("\n{:<34} ".format("switch") + " | ".join(r[-6:] for r in runs))
for k in keys:
    vals = [str(e.get(k, "-")) for e in envs]
    if len(set(vals)) > 1:
        print("{:<34} ".format(k.replace("VICTORY_", "")) + " | ".join(f"{v[:14]:<14}" for v in vals))
