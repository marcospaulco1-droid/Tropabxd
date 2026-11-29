""" RT sempre ligado nas arvores do fork (pedido do jogador: "RT SEMPRE ON"), e aviso quando uma run do fork rodar sem.

    python tools\\_rt_on_default.py

 Nasce de um erro medido (regra 25): a run 20261129-152622 foi lanc,ada sem -Switches e rodou SEM o builder do RT; os
 seus nu'meros (19 fps) foram lidos como "com RT" durante uma hora. Com VICTORY_BVH_BUILDER=1 e
 VICTORY_ACTIVATE_RAYS=1 no ambiente das a'rvores, uma run sem -Switches ja' tem RT; para rodar sem, dizer
 explicitamente: -Switches 'VICTORY_BVH_BUILDER=0;VICTORY_ACTIVATE_RAYS=0' (o -Switches e' aplicado depois do ambiente
 da a'rvore: pipeline.ps1, linhas 497-498). Regra 26: (a) co'pia; (b) a^ncoras por contagem ANTES de gravar, grava so' no
 fim; (c) o chamador reconfere com Parser::ParseFile.
"""
import datetime
import shutil

path = r"D:\VIctoryWorkspace\pipeline.ps1"
raw = open(path, "rb").read()
bom = raw[:3] == b"\xef\xbb\xbf"
src = raw.decode("utf-8-sig")
nl = "\r\n" if "\r\n" in src else "\n"
OLD_ENV = "VICTORY_AMBIENT = '0.8'; VICTORY_AMBIENT_AIR = '1'; VICTORY_AMBIENT_SPECULAR = '1'; VICTORY_AMBIENT_RT = '1.0,2.0';"
NEW_ENV = "VICTORY_BVH_BUILDER = '1'; VICTORY_ACTIVATE_RAYS = '1'; " + OLD_ENV
assert src.count(OLD_ENV) == 3, ("ambiente das arvores do fork", src.count(OLD_ENV), 3)
OLD_C = "RT so' por -Switches."
NEW_C = "RT LIGADO por padra~o desde 29/11 16:45 (pedido do jogador: sempre on; a run 152622 sem -Switches rodou sem RT e os seus nu'meros foram lidos como com RT); para rodar sem: -Switches 'VICTORY_BVH_BUILDER=0;VICTORY_ACTIVATE_RAYS=0'."
assert src.count(OLD_C) == 1, ("comentario", src.count(OLD_C), 1)
OLD_S = 'Say "RUN pid='
assert src.count(OLD_S) == 1, ("linha RUN", src.count(OLD_S), 1)
WARN = (
    "if ($TreeName -in @('nvidiafork', 'nvidiafork2', 'nvidiaforkdiag') -and $env:VICTORY_BVH_BUILDER -ne '1') {"
    + nl +
    "  Say \"AVISO: RT DESLIGADO nesta run do fork (VICTORY_BVH_BUILDER='$env:VICTORY_BVH_BUILDER') - o jogador quer RT sempre on; so' vale com -Note dizendo por que.\""
    + nl + "}" + nl
)
src = src.replace(OLD_ENV, NEW_ENV)
src = src.replace(OLD_C, NEW_C)
src = src.replace(OLD_S, WARN + OLD_S)
stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M")
shutil.copyfile(path, path + ".bak-" + stamp)
open(path, "wb").write((b"\xef\xbb\xbf" if bom else b"") + src.encode("utf-8"))
print("RT por padra~o nas 3 arvores do fork e aviso sem RT; co'pia em pipeline.ps1.bak-" + stamp)
