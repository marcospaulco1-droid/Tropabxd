import json, sys, urllib.request, os
num = sys.argv[1]
outdir = os.path.join(os.environ.get("TEMP", "/tmp"), "gh")
os.makedirs(outdir, exist_ok=True)
def get(url):
    req = urllib.request.Request(url, headers={"Accept": "application/vnd.github+json", "User-Agent": "victory-research"})
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)
issue = get(f"https://api.github.com/repos/Marvisak/VIctory/issues/{num}")
comments = []
page = 1
while True:
    batch = get(f"https://api.github.com/repos/Marvisak/VIctory/issues/{num}/comments?per_page=100&page={page}")
    comments += batch
    if len(batch) < 100: break
    page += 1
with open(os.path.join(outdir, f"issue_{num}.md"), "w", encoding="utf-8") as f:
    f.write(f"# #{num} {issue['title']}\nstate={issue['state']} created={issue['created_at']} updated={issue['updated_at']} by={issue['user']['login']} comments={issue['comments']}\n\n{issue['body'] or ''}\n")
    for c in comments:
        f.write(f"\n\n---\n## comment by {c['user']['login']} at {c['created_at']}\n\n{c['body'] or ''}\n")
print("saved", os.path.join(outdir, f"issue_{num}.md"), "comments", len(comments), "body chars", len(issue['body'] or ''))
