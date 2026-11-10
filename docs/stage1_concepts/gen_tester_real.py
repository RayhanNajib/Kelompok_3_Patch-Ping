"""Batch A2: LAN tester 1:1 (unit master + unit remote terminasi).

Bodi ABS 52 x 95 mm, 9 LED (1-8 + G), port RJ45 8P8C di atas, label panel.
Kanvas 96x180 (dipakai lan_tester_master.png & lan_tester_remote.png).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from spritelib import *  # noqa: F401,F403

DEV_W, DEV_H = 52.0, 95.0
FONT = {}
for _ch, _rows in {
    "0": ("111","101","101","101","111"), "1": ("010","110","010","010","111"),
    "2": ("111","001","111","100","111"), "3": ("111","001","111","001","111"),
    "4": ("101","101","111","001","001"), "5": ("111","100","111","001","111"),
    "6": ("111","100","111","101","111"), "7": ("111","001","001","001","001"),
    "8": ("111","101","111","101","111"), "9": ("111","101","111","001","111"),
    "A": ("010","101","111","101","101"), "B": ("110","101","110","101","110"),
    "C": ("111","100","100","100","111"), "D": ("110","101","101","101","110"),
    "E": ("111","100","111","100","111"), "F": ("111","100","111","100","100"),
    "G": ("111","100","101","101","111"), "H": ("101","101","111","101","101"),
    "I": ("111","010","010","010","111"), "J": ("001","001","001","101","111"),
    "K": ("101","101","110","101","101"), "L": ("100","100","100","100","111"),
    "M": ("101","111","111","101","101"), "N": ("110","101","101","101","101"),
    "O": ("111","101","101","101","111"), "P": ("111","101","111","100","100"),
    "R": ("111","101","111","110","101"), "S": ("111","100","111","001","111"),
    "T": ("111","010","010","010","010"), "U": ("101","101","101","101","111"),
    "V": ("101","101","101","101","010"), "W": ("101","101","111","111","101"),
    "X": ("101","101","010","101","101"), "Y": ("101","101","010","010","010"),
    "Z": ("111","001","010","100","111"), "/": ("001","001","010","100","100"),
}.items():
    FONT[_ch] = _rows



def text3x5(d, x0, y0, txt, color, g=1.25):
    """Label huruf/angka 3x5 px, ukuran 1 px = g mm (terbaca di sprite 96 px)."""
    x = x0
    for ch in txt:
        rows = FONT.get(ch)
        if rows:
            for r, row in enumerate(rows):
                for c, bit in enumerate(row):
                    if bit == "1":
                        rect(d, (x + c * g, y0 + r * g, x + (c + 1) * g, y0 + (r + 1) * g), color)
        x += 4 * g
    return x


def led(d, cx, cy, r, lit, ring=True):
    if ring:
        ell(d, cx, cy, r * 1.55, r * 1.55, CAV_D)
    ell(d, cx, cy, r, r, GREEN if lit else (52, 62, 60, 255))
    if lit:
        ell(d, cx - r * 0.3, cy - r * 0.35, r * 0.34, r * 0.34, (226, 255, 232, 255))


def rj45_port(d, cx, y, u, jack_w=13.0, jack_h=9.0):
    """Jack 8P8C sisi atas: rongga gelap + 8 kontak emas + kait plastik."""
    x0, x1 = cx - jack_w * u / 2, cx + jack_w * u / 2
    rrect(d, (x0, y, x1, y + jack_h * u), 1, CAV_D)
    rrect(d, (x0 + 0.8 * u, y + 0.8 * u, x1 - 0.8 * u, y + jack_h * u - 1.2 * u), 1, (16, 18, 24, 255))
    for i in range(8):                                                     # kontak emas 1,02 mm
        px_ = cx - 4.08 * u + i * 1.02 * u
        rect(d, (px_, y + 1.6 * u, px_ + 0.6 * u, y + jack_h * u - 2.0 * u), GOLD)
    rect(d, (cx - 3.2 * u, y - 1.4 * u, cx + 3.2 * u, y + 0.4 * u), SHELL)  # kait konektor


def tester(w, h, remote=False):
    u = w / DEV_W
    img, d = canvas(w, h)
    x0, y0 = 2 * u, 3 * u
    x1, y1 = (DEV_W - 2) * u, (DEV_H - 3) * u
    rrect(d, (x0 + 1.5 * u, y0 + 3 * u, x1 + 1.5 * u, y1 + 2 * u), 3, (0, 0, 0, 70))   # drop shadow
    rrect(d, (x0, y0, x1, y1), 4, BLACK)                                              # bodi ABS
    rect(d, (x0 + 1.2 * u, y0 + 1.2 * u, x1 - 1.2 * u, y0 + 3.2 * u), BLACK_L)        # highlight atas
    rect(d, (x0 + 1.2 * u, y1 - 3.6 * u, x1 - 1.2 * u, y1 - 1.2 * u), (30, 33, 40, 255))
    for yy in (20.0, 34.0, 60.0):                                                     # garis sekat panel
        line(d, (x0 + 2.5 * u, y0 + yy * u), (x1 - 2.5 * u, y0 + yy * u), STEEL_D)
    rj45_port(d, DEV_W / 2.0 + 0.6, y0 + 4.2 * u, u)                                  # port di sisi atas
    for i in range(9):                                                                # 9 LED berlabel 1-8 + G
        cx = x0 + (7.2 + i * 4.55) * u
        cyy = y0 + 26.5 * u
        text3x5(d, cx - 2.2 * u, cyy - 9.6 * u, "G" if i == 8 else str(i + 1), (176, 184, 196, 255))
        led(d, cx, cyy, 1.35 * u, lit=(i == 0))
    if not remote:
        rrect(d, (x0 + 3.0 * u, y0 + 38.0 * u, x0 + 15.0 * u, y0 + 48.0 * u), 1, CAV_D)   # sakelar geser
        rect(d, (x0 + 4.2 * u, y0 + 39.4 * u, x0 + 8.6 * u, y0 + 46.6 * u), YEL)
        text3x5(d, x0 + 16.6 * u, y0 + 40.4 * u, "ON/OFF", (176, 184, 196, 255), 1.15)
        text3x5(d, x0 + 27.0 * u, y0 + 40.4 * u, "TEST", (176, 184, 196, 255), 1.15)
        ell(d, x0 + 36.0 * u, y0 + 43.6 * u, 4.6 * u, 4.6 * u, (150, 44, 38, 255))          # tombol test
        ell(d, x0 + 36.0 * u, y0 + 43.6 * u, 3.0 * u, 3.0 * u, RED)
        rect(d, (x0 + 2.6 * u, y0 + 52.0 * u, x1 - 2.6 * u, y0 + 56.6 * u), (26, 29, 36, 255))  # label panel
        text3x5(d, x0 + 9.0 * u, y0 + 52.6 * u, "MASTER", (222, 226, 234, 255), 1.25)
    else:
        rect(d, (x0 + 2.6 * u, y0 + 38.0 * u, x1 - 2.6 * u, y0 + 42.6 * u), (26, 29, 36, 255))
        text3x5(d, x0 + 9.0 * u, y0 + 38.6 * u, "REMOTE", (222, 226, 234, 255), 1.25)
        rrect(d, (x0 + 3.0 * u, y0 + 45.0 * u, x0 + 17.0 * u, y0 + 55.0 * u), 1, CAV_D)     # tutup baterai
        for i in range(3):
            line(d, (x0 + (5.0 + i * 4.4) * u, y0 + 54.0 * u), (x0 + (9.4 + i * 4.4) * u, y0 + 46.0 * u),
                 (74, 80, 92, 255))
        text3x5(d, x0 + 19.5 * u, y0 + 47.0 * u, "9V", (176, 184, 196, 255))
    for i in range(4):                                                                # sekrup bodi
        ell(d, x0 + (4.5 + i * 13.0) * u, y1 - 2.6 * u, 0.7 * u, 0.7 * u, STEEL_D)
    rect(d, (x0 + 2.6 * u, y0 + 62.0 * u, x1 - 2.6 * u, y0 + 88.0 * u), (36, 40, 48, 255))  # pelat spesifikasi
    text3x5(d, x0 + 4.4 * u, y0 + 64.0 * u, "RJ45", (166, 174, 186, 255), 1.25)
    text3x5(d, x0 + 4.4 * u, y0 + 70.0 * u, "T568B", (166, 174, 186, 255), 1.25)
    text3x5(d, x0 + 4.4 * u, y0 + 76.0 * u, "8P8C", (166, 174, 186, 255), 1.25)
    text3x5(d, x0 + 4.4 * u, y0 + 82.0 * u, "GND", (226, 88, 68, 255), 1.25)
    return img


if __name__ == "__main__":
    save(tester(96, 180, False), 96, 180, "lan_tester_master.png")
    save(tester(96, 180, True), 96, 180, "lan_tester_remote.png")
    save(tester(240, 180, False), 240, 180, "lan_tester_master_big.png")
    print("batch A2 done")
