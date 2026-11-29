""" Diz qual e' a conta do GitHub cuja credencial esta' no Gerenciador de Credenciais do Windows e lista os
 repositorio'ios dela. Na'o imprime o token. (Para saber para onde e' "nosso github".) """
import json
import subprocess
import sys
import urllib.request

try:
    out = subprocess.run(["git", "credential", "fill"], input="protocol=https\nhost=github.com\n\n",
                         capture_output=True, text=True, timeout=60, env={**__import__("os").environ, "GCM_INTERACTIVE": "Never", "GIT_TERMINAL_PROMPT": "0"})
    creds = dict(l.split("=", 1) for l in out.stdout.splitlines() if "=" in l)
except Exception as e:
    print("credential fill falhou:", e)
    sys.exit(1)
user, pw = creds.get("username"), creds.get("password")
if not pw:
    print("sem credencial armazenada (username=%r)" % user)
    sys.exit(1)


def get(url):
    req = urllib.request.Request(url, headers={"Authorization": "Bearer " + pw, "Accept": "application/vnd.github+json", "User-Agent": "victory-workspace"})
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)


me = get("https://api.github.com/user")
print("conta:", me["login"], "|", me.get("name"), "| repos publicos:", me.get("public_repos"), "| repos particulares:", me.get("total_private_repos"))
repos = get("https://api.github.com/user/repos?per_page=100&sort=pushed&affiliation=owner,collaborator")
for r in repos[:40]:
    print(f"  {r['full_name']} | {r['visibility']} | {'fork' if r['fork'] else 'proprio'} | pushed {r['pushed_at'][:10]} | {(r.get('description') or '')[:60]}")
