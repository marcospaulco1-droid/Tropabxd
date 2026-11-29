"""Recorta um conteiner DXBC, cru ou em SGD5, pelo hash de 16 hex que o log mostra.

Uso: python extract_container.py <pasta do jogo ou arquivo> <hash16>[,<hash16>...] <pasta de saida>
     Acrescentar --source-tail para hashes do CLI que incluem os bytes ate o fim do arquivo.

Serve para comparar OFFLINE a traducao de UM shader entre arvores
(`victory translate --cache <arquivo>` com VICTORY_CACHE_DIR numa pasta vazia: a entrada
que aparece e a traducao; bytes iguais = traducao igual). A saida fica fora do repositorio
e nunca vai para o upstream (regra: so numeros).
"""
import mmap
import os
import sys
import zlib

import blake3


def packed_containers(data):
    if data.find(b"SGD5") < 0:
        return

    marker = b"\xe7\xdc\x0d\x00"
    offset = data.find(marker, 4)
    while offset >= 0:
        length = int.from_bytes(data[offset - 4:offset], "little")
        if offset + 12 <= len(data) and 12 < length <= len(data) - offset:
            repeated_length = int.from_bytes(data[offset + 4:offset + 8], "little")
            size = int.from_bytes(data[offset + 8:offset + 12], "little")
            if repeated_length == length and 32 <= size <= 64 << 20:
                inflater = zlib.decompressobj(wbits=-zlib.MAX_WBITS)
                try:
                    shader = inflater.decompress(data[offset + 12:offset + length], size + 1)
                except zlib.error:
                    shader = b""
                if inflater.eof and len(shader) == size and shader.startswith(b"DXBC"):
                    yield offset, shader
        offset = data.find(marker, offset + 4)


if __name__ == '__main__':
    src, wanted, out = sys.argv[1], set(sys.argv[2].lower().split(',')), sys.argv[3]
    source_tail = '--source-tail' in sys.argv[4:]
    os.makedirs(out, exist_ok=True)
    files = [src] if os.path.isfile(src) else [
        os.path.join(src, f) for f in os.listdir(src)
        if f.lower().endswith(('.rpf', '.dll', '.exe')) and os.path.getsize(os.path.join(src, f)) < (2 << 30)
    ]
    found = set()
    for path in files:
        with open(path, 'rb') as f, mmap.mmap(f.fileno(), 0, access=mmap.ACCESS_READ) as m:
            at = m.find(b'DXBC')
            while at >= 0 and wanted - found:
                if at + 32 <= len(m):
                    size = int.from_bytes(m[at + 24:at + 28], 'little')
                    if 32 <= size <= (16 << 20) and at + size <= len(m):
                        h = blake3.blake3(m[at:at + size]).hexdigest()[:16]
                        end = at + size
                        if source_tail and h not in wanted:
                            tail_hash = blake3.blake3(m[at:]).hexdigest()[:16]
                            if tail_hash in wanted:
                                h, end = tail_hash, len(m)
                        if h in wanted and h not in found:
                            found.add(h)
                            with open(os.path.join(out, h + '.dxbc'), 'wb') as o:
                                o.write(m[at:end])
                            print(f'{h}: {end - at} bytes de {os.path.basename(path)}@{at:#x}')
                at = m.find(b'DXBC', at + 4)
            if wanted - found:
                for offset, shader in packed_containers(m):
                    h = blake3.blake3(shader).hexdigest()[:16]
                    if h in wanted and h not in found:
                        found.add(h)
                        with open(os.path.join(out, h + '.dxbc'), 'wb') as o:
                            o.write(shader)
                        print(f'{h}: {len(shader)} bytes de {os.path.basename(path)}@{offset:#x} (SGD5)')
                        if not wanted - found:
                            break
        if not wanted - found:
            break
    for h in sorted(wanted - found):
        print(f'{h}: NAO ENCONTRADO')
