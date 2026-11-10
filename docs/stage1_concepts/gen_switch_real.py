"""Batch C: lan_switch.png - switch desktop 8 port 1:1 (sasis 154x28 mm, u=2.25 px/mm).

Kanvas 360x170 dipertahankan agar ukuran aset tidak berubah; sasis digambar proporsional
di tengah kanvas (sisa kanvas transparan).
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from spritelib import *
from gen_tester_real import FONT

U = 2.25
STEEL_MID = (72, 79, 92, 255)
JACK = (24, 28, 36, 255)


def txt(d, x, y, s, col, sc=1):
    for n, ch in enumerate(s):
        rows = FONT.get(ch)
        if not rows:
            continue
        for r, row in enumerate(rows):
            for c, bit in enumerate(row):
                if bit == "1":
                    rect(d, (x + (n * 4 + c) * sc, y + r * sc, x + (n * 4 + c) * sc + sc, y + r * sc + sc), col)


def lan_switch(w, h):
    img, d = canvas(w, h)
    cy = h / 2.0
    hh = 28.0 * U
    x0, x1 = 6, w - 6
    top = cy - hh / 2.0
    shadow(d, x0 + 4, x1 - 4, top + hh + 10, 120, 3)
    rect(d, (x0, top, x1, top + hh), (52, 58, 70, 255), OL)                     # sasis
    rect(d, (x0, top, x1, top + 22 * U / 2.4), (92, 100, 114, 255), OL)         # muka atas
    rect(d, (x0 + 5, top + 24 * U / 2.4, x1 - 5, top + hh - 4), (44, 49, 60, 255), OL)  # panel depan
    pitch = (x1 - 12 - x0) / 8.0
    pw, ph = 14.5 * U, 13.5 * U
    for i in range(8):
        px = x0 + 8 + i * pitch
        cx = px + pw / 2.0
        jy = top + hh - 5 - ph
        rrect(d, (px, jy, px + pw, jy + ph), 3, JACK, OL)                        # rumah jack RJ45
        rrect(d, (px + 2, jy + 3, px + pw - 2, jy + ph - 2), 2, (10, 12, 16, 255))  # rongga
        rect(d, (cx - 4, jy - 3, cx + 4, jy + 2), (16, 18, 24, 255), OL)         # klep/kait RJ45
        rect(d, (px + 3, jy + 3, px + pw - 3, jy + 6), (6, 8, 12, 255))         # bayangan dalam rongga
        for k in range(4):                                                       # 4 kontak emas menempel dinding atas
            rect(d, (px + 3 + k * 8, jy + 2, px + 7 + k * 8, jy + 4), GOLD)
        rect(d, (cx - 3, jy + ph - 4, cx + 3, jy + ph - 1), (14, 16, 20, 255))  # kait/klep masuk dari tepi bawah
        rect(d, (cx - 2, jy + ph - 7, cx + 2, jy + ph - 4), (44, 50, 60, 255))
        rect(d, (px, jy + ph - 3, px + pw, jy + ph - 1), (14, 16, 20, 255))      # bibir bawah
        rect(d, (cx - 5, top + 10, cx - 1, top + 14), (94, 208, 120, 255))       # LED link
        rect(d, (cx + 2, top + 10, cx + 6, top + 14), GOLD)                       # LED activity
        txt(d, cx - 2, jy + ph + 1, str(i + 1), (196, 204, 216))
    for sx in (x0 + 9, x1 - 11):                                                  # sekrup sasis
        ell(d, sx + 2, top + hh - 9, 2.4, 2.4, (120, 128, 142, 255), OL)
    return img


if __name__ == "__main__":
    save(lan_switch(360, 170), 360, 170, "lan_switch.png", OUTW)
    save(lan_switch(360, 170), 360, 170, "lan_switch.png", OUT1)
    print("batch C done")
