import json, sys, urllib.request, os
out = os.path.join(os.environ.get("TEMP", "/tmp"), "gh"); os.makedirs(out, exist_ok=True)
def get(url):
    req = urllib.request.Request(url, headers={"Accept": "application/vnd.github+json", "User-Agent": "victory-research"})
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)
for num in sys.argv[1:]:
    try:
        p = get(f"https://api.github.com/repos/Marvisak/VIctory/pulls/{num}")
    except Exception as e:
        print(f"#{num}: ERROR {e}"); continue
    files = get(p["diff_url"].replace(".diff", "/files?per_page=100")) if False else get(f"https://api.github.com/repos/Marvisak/VIctory/pulls/{num}/files?per_page=100")
    with open(os.path.join(out, f"pr_{num}.json"), "w", encoding="utf-8") as f:
        json.dump({"pr": p, "files": files}, f)
    print(f"#{num} [{p['state']}{' MERGED' if p.get('merged') else ''}] {p['title'][:150]}")
    print(f"    head={p['head']['label']} sha={p['head']['sha'][:10]} base={p['base']['ref']} +{p['additions']}/-{p['deletions']} files={p['changed_files']} commits={p['commits']} updated={p['updated_at'][:10]} draft={p['draft']}")
    for fl in files[:14]:
        print(f"      {fl['status']:<9} +{fl['additions']:<5} -{fl['deletions']:<5} {fl['filename']}")
    if len(files) > 14: print(f"      ... {len(files)-14} more files")
