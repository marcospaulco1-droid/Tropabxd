""" Baixa issues e PRs de um repositorio do GitHub (titulo, texto, comentarios; em PR: se foi aplicado) para leitura.

    python tools\\ghfetch.py <dono/repo> <numero> [<numero> ...] [--chars 6000]

    Salva em %TEMP%\\gh\\<repo>-<numero>.md e imprime um resumo: estado, data, autor, se e' PR e foi aplicado (merged),
    o texto ate' `chars` e cada comentario ate' um terco disso. API pu'blica sem token (60 pedidos por hora);
    nunca imprime token: so' usa um se GH_TOKEN existir no ambiente.
"""
import json
import os
import sys
import urllib.request

API = "https://api.github.com"


def get(url):
    headers = {"Accept": "application/vnd.github+json", "User-Agent": "victory-research"}
    token = os.environ.get("GH_TOKEN")
    if token:
        headers["Authorization"] = f"Bearer {token}"
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)


def main(argv):
    repo, nums, chars = argv[0], [], 6000
    i = 1
    while i < len(argv):
        if argv[i] == "--chars":
            chars, i = int(argv[i + 1]), i + 2
        else:
            nums.append(int(argv[i]))
            i += 1
    outdir = os.path.join(os.environ.get("TEMP", "/tmp"), "gh")
    os.makedirs(outdir, exist_ok=True)
    for n in nums:
        try:
            it = get(f"{API}/repos/{repo}/issues/{n}")
        except Exception as e:
            print(f"== {repo}#{n}: {e}")
            continue
        is_pr = "pull_request" in it
        merged = None
        if is_pr:
            try:
                merged = get(f"{API}/repos/{repo}/pulls/{n}").get("merged")
            except Exception as e:
                merged = f"? ({e})"
        comments = []
        page = 1
        while True:
            try:
                batch = get(f"{API}/repos/{repo}/issues/{n}/comments?per_page=100&page={page}")
            except Exception as e:
                comments.append({"user": {"login": "?"}, "created_at": "", "body": f"[comentarios nao baixados: {e}]"})
                break
            comments += batch
            if len(batch) < 100:
                break
            page += 1
        path = os.path.join(outdir, f"{repo.replace('/', '-')}-{n}.md")
        with open(path, "w", encoding="utf-8") as f:
            f.write(f"# {repo}#{n} {it['title']}\nstate={it['state']} created={it['created_at']} updated={it['updated_at']} "
                    f"by={it['user']['login']} pr={is_pr} merged={merged} comments={len(comments)}\n\n{it.get('body') or ''}\n")
            for c in comments:
                f.write(f"\n\n---\n## {c['user']['login']} {c['created_at']}\n\n{c.get('body') or ''}\n")
        body = (it.get("body") or "").replace("\r", "")
        print(f"== {repo}#{n} [{it['state']}]{' PR merged=' + str(merged) if is_pr else ''} {it['created_at'][:16]} por {it['user']['login']}: {it['title']}")
        print(f"   salvo em {path}")
        print("   " + body[:chars].replace("\n", "\n   "))
        for c in comments:
            text = (c.get("body") or "").replace("\r", "")
            print(f"   --- {c['user']['login']} {c['created_at'][:16]}:\n   " + text[:chars // 3].replace("\n", "\n   "))


if __name__ == "__main__":
    main(sys.argv[1:])
