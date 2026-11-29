""" Filtro "clean" do git para o repositorio dos documentos do workspace: anonimiza SO' A CO'PIA PUBLICADA.
 Troca o nome da pasta do jogo e o usuario do Windows por marcas; os arquivos no disco ficam como esta~o.
 Configurado em .git/config ([filter "anon"] clean = python tools/git_anon.py) e .gitattributes (* filter=anon).
 Le stdin, escreve stdout, em bytes.
"""
import sys

RULES = [
    (b"GTA6.Xbox.v1.0.2.1-<jogo>", b"GTA6.Xbox.v1.0.2.1-<jogo>"),
    (b"GTA6.Xbox.v1.0.2.1-<jogo>".lower(), b"Gta6.Xbox.v1.0.2.1-<jogo>"),
    (b"Users\\TMJ", b"Users\\<usuario>"),
    (b"Users/<usuario>", b"Users/<usuario>"),
    (b"TMJ\\AppData", b"<usuario>\\AppData"),
    (b"<usuario>/AppData", b"<usuario>/AppData"),
    (b"TMJ\\.zcode", b"<usuario>\\.zcode"),
]


def main():
    data = sys.stdin.buffer.read()
    for old, new in RULES:
        data = data.replace(old, new)
    sys.stdout.buffer.write(data)


if __name__ == "__main__":
    main()
