""" Descrição, branches e releases de repositórios do GitHub (API pública, sem token).

    python tools\\ghrepo.py <dono/repo> [<dono/repo> ...]
"""
import json
import sys
import urllib.request


def get(url):
    req = urllib.request.Request(url, headers={"Accept": "application/vnd.github+json", "User-Agent": "victory-research"})
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)


def main(repos):
    for full in repos:
        try:
            r = get(f"https://api.github.com/repos/{full}")
            b = get(f"https://api.github.com/repos/{full}/branches?per_page=100")
            rel = get(f"https://api.github.com/repos/{full}/releases?per_page=5")
        except Exception as e:
            print(f"## {full}: ERROR {e}")
            continue
        print(f"## {full}  stars={r['stargazers_count']} forks={r['forks_count']} pushed={r['pushed_at'][:16]} size_kb={r['size']} default={r['default_branch']} lang={r.get('language')}")
        print(f"   desc: {(r.get('description') or '')[:300]}")
        print("   branches: " + ", ".join(x["name"] for x in b[:40]))
        for x in rel:
            a = x.get("assets") or []
            print(f"   release: {x['tag_name']} {x['published_at'][:10]} assets=" + ", ".join(f"{y['name']}({y['download_count']})" for y in a[:6]))


if __name__ == "__main__":
    main(sys.argv[1:])
