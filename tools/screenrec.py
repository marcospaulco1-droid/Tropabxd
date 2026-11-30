""" Grava a janela do jogo na tela, em tempo real, para ver piscar que a captura da diag na~o pega (a diag cai para 3-5 fps).

    python tools\\screenrec.py --pid <pid do victory.exe> --out <pasta> [--segundos 60] [--fps 15] [--escala 0.5] [--depois 75]

    Espera `depois` segundos (para a cena chegar), depois grava por `segundos`: a cada 1/fps copia o reta^ngulo da janela
    (PIL ImageGrab, a janela tem de estar visi'vel na tela) e salva em escala reduzida como frame-<n>-<ms>.png, mais um
    tempos.csv (indice, milissegundos desde o comec,o da gravac,a~o). tools/flicker.py na~o le^ esta pasta: use
    --pasta nas ferramentas que a aceitarem, ou copie para <run>\\capture renomeando. Custo: menos de um nu'cleo.
"""
import argparse
import ctypes
import os
import time
from ctypes import wintypes

from PIL import Image, ImageGrab

user32 = ctypes.windll.user32
user32.SetProcessDPIAware()


def window_rect(pid):
    found = []
    proc = ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)

    def visit(hwnd, _):
        owner = wintypes.DWORD()
        user32.GetWindowThreadProcessId(hwnd, ctypes.byref(owner))
        if owner.value == pid and user32.IsWindowVisible(hwnd):
            rect = wintypes.RECT()
            user32.GetWindowRect(hwnd, ctypes.byref(rect))
            area = (rect.right - rect.left) * (rect.bottom - rect.top)
            if area > 200_000:
                found.append((area, (rect.left, rect.top, rect.right, rect.bottom)))
        return True

    user32.EnumWindows(proc(visit), 0)
    return max(found)[1] if found else None


def game_pid():
    """ O processo do jogo: o victory.exe com a janela do jogo na tela (o ti'tulo tem VIctory).
        O primeiro victory.exe que aparece e' o da pre'-compilac,a~o e sai em segundos (as gravac,o~es de
        30/11 falharam por ele); o jogo roda dentro de victory.exe, na~o ha' processo do ti'tulo.
    """
    found = []
    proc = ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)

    def visit(hwnd, _):
        if not user32.IsWindowVisible(hwnd):
            return True
        title = ctypes.create_unicode_buffer(256)
        user32.GetWindowTextW(hwnd, title, 256)
        if "VIctory" not in title.value:
            return True
        owner = wintypes.DWORD()
        user32.GetWindowThreadProcessId(hwnd, ctypes.byref(owner))
        rect = wintypes.RECT()
        user32.GetWindowRect(hwnd, ctypes.byref(rect))
        if (rect.right - rect.left) * (rect.bottom - rect.top) > 200_000:
            found.append(owner.value)
        return True

    user32.EnumWindows(proc(visit), 0)
    return found[0] if len(set(found)) == 1 else (found[0] if found else 0)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--pid", type=int, default=0, help="0 (padrao): acha so' o victory.exe com a janela do jogo")
    ap.add_argument("--out", required=True)
    ap.add_argument("--segundos", type=float, default=60)
    ap.add_argument("--fps", type=float, default=15)
    ap.add_argument("--escala", type=float, default=0.5)
    ap.add_argument("--depois", type=float, default=0)
    ap.add_argument("--espera", type=float, default=150, help="ate' quantos segundos esperar a janela do jogo aparecer")
    ap.add_argument("--afinidade", default="", help="ma'scara hexadecimal das threads lo'gicas do gravador (ex.: 0xC00 = as 2 que o pipeline reserva do jogo)")
    a = ap.parse_args()
    if a.afinidade:
        # So' nas threads que o pipeline deixou fora do jogo: na~o tira CPU dele.
        kernel32 = ctypes.windll.kernel32
        kernel32.SetProcessAffinityMask(kernel32.GetCurrentProcess(), int(a.afinidade, 16))
    os.makedirs(a.out, exist_ok=True)
    t0 = time.perf_counter()
    while time.perf_counter() - t0 < a.depois:
        time.sleep(0.5)
    rect = None
    for _ in range(int(a.espera * 2)):
        if a.pid == 0:
            a.pid = game_pid()
            if not a.pid:
                time.sleep(0.5)
                continue
        rect = window_rect(a.pid)
        if rect:
            break
        time.sleep(0.5)
    if not rect:
        raise SystemExit("janela do jogo nao achada")
    rows, n, end, step = [], 0, time.perf_counter() + a.segundos, 1.0 / a.fps
    start = time.perf_counter()
    while time.perf_counter() < end:
        at = time.perf_counter() - start
        im = ImageGrab.grab(bbox=rect, all_screens=True)
        if a.escala != 1:
            im = im.resize((int(im.width * a.escala), int(im.height * a.escala)), Image.BILINEAR)
        im.save(os.path.join(a.out, f"frame-{n:05d}.png"))
        rows.append(f"{n},{at * 1000:.0f}")
        n += 1
        wait = start + n * step - time.perf_counter()
        if wait > 0:
            time.sleep(wait)
    with open(os.path.join(a.out, "tempos.csv"), "w", encoding="ascii") as f:
        f.write("indice,ms\n" + "\n".join(rows) + "\n")
    print(f"gravados {n} quadros de {a.segundos:.0f} s em {a.out} (janela {rect})")


if __name__ == "__main__":
    main()
