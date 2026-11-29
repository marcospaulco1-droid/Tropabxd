""" Busca issues e PRs de va'rios reposito'rios do GitHub pelo ti'tulo e pelo texto (API pu'blica, so' leitura).

    python tools\\ghsearch.py "<termos>" [--repos a/b,c/d] [--tudo] [--limite 12]

    `--repos`: repositu'rios (padra~o: os forks do projeto VIctory); a busca e' OR entre eles. Sem token: 10 pedidos por
    minuto. Imprime numero, repositu'rio, estado, data, ti'tulo e a primeira frase do texto que tem algum dos termos.
    Nunca imprime token: so' usa um se a varia'vel GH_TOKEN existir no ambiente.
"""
import json
import os
import re
import sys
import urllib.parse
import urllib.request

DEFAULT_REPOS = "trustno1-coder/VIctory-NVIDIA,readmet3xt-lab/foxhound,Marvisak/VIctory,fxceless/victory-fork,avatarmanz/VIctory-7900XTX,Belobug/VIctory-Belobug-AMD,DexNom/VIctory"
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
    terms, repos, tudo, limite = argv[0], DEFAULT_REPOS, False, 12
    i = 1
    while i < len(argv):
        if argv[i] == "--repos":
            repos, i = argv[i + 1], i + 2
        elif argv[i] == "--tudo":
            tudo, i = True, i + 1
        elif argv[i] == "--limite":
            limite, i = int(argv[i + 1]), i + 2
        else:
            i += 1
    repo_part = " ".join(f"repo:{r.strip()}" for r in repos.split(",") if r.strip())
    words = [w for w in re.split(r"\s+(?:OR|\|)\s+|\s+", terms) if w]
    for word in words:
        q = f'{repo_part} "{word}"' if " " in word else f"{repo_part} {word}"
        if not tudo:
            q += " in:title,body"
        url = f"{API}/search/issues?q={urllib.parse.quote(q)}&per_page={limite}&sort=updated"
        try:
            data = get(url)
        except Exception as e:  # limite de pedidos, rede
            print(f"== {word}: {e}")
            continue
        print(f"== {word}: {data.get('total_count', 0)} resultados (mostrando ate {limite})")
        for it in data.get("items", []):
            kind = "PR" if "pull_request" in it else "ISSUE"
            body = it.get("body") or ""
            hit = next((s.strip() for s in re.split(r"(?<=[.!?])\s+|\n+", body) if word.lower() in s.lower()), "")
            print(f"   {kind} #{it['number']} [{it['state']}] {it['updated_at'][:10]} {it['repository_url'].split('repos/')[-1]}: {it['title'][:110]}")
            if hit:
                print(f"      {hit[:230]}")


if __name__ == "__main__":
    main(sys.argv[1:])
