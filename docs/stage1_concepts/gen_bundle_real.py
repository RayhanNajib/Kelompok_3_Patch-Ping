"""Batch B: utp_cable_bundle.png 240x400 - gulungan kabel UTP 1:1.

Skala 2 px/mm: jaket dia 5 mm, 4 pasangan terpilin, pita warna tiap 1 cm,
strap velcro, dua ujung terkelupas 12 mm menampakkan twisted pair T568B.
"""
import os
import sys
import math

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from spritelib import *  # noqa: F401,F403

PPM = 2.0
CABLE_D = 5.0 * PPM
STRIPE_STEP = 10.0 * PPM


def band(d, x0, x1, cy, wid, base, dk):
    rect(d, (x0, cy - wid / 2, x1, cy + wid / 2), base)
    rect(d, (x0, cy - wid / 2, x1, cy - wid / 2 + 2), hi_of(base, 0.22))
    rect(d, (x0, cy + wid / 2 - 2, x1, cy + wid / 2), dk)


def run_h(d, x0, x1, cy, wid, stripes=True):
    band(d, min(x0, x1), max(x0, x1), cy, wid, PVC, PVC_D)
    if stripes:
        n = int(abs(x1 - x0) / STRIPE_STEP)
        cols = [BLUE, (236, 108, 32, 255), (58, 168, 78, 255), (126, 82, 48, 255), BLUE, (236, 108, 32, 255)]
        for i in range(1, n + 1):
            sx = min(x0, x1) + i * STRIPE_STEP
            if sx + 2 > max(x0, x1):
                break
            rect(d, (sx, cy - wid / 2, sx + 2, cy + wid / 2), cols[i % len(cols)])


def bend(d, cx, cy, r, a0, a1, wid):
    """U-turn setengah lingkaran, digambar segmen lurus."""
    steps = 26
    for i in range(steps):
        t0, t1 = i / steps, (i + 1) / steps
        p0 = (cx + math.cos(a0 + (a1 - a0) * t0) * r, cy + math.sin(a0 + (a1 - a0) * t0) * r)
        p1 = (cx + math.cos(a0 + (a1 - a0) * t1) * r, cy + math.sin(a0 + (a1 - a0) * t1) * r)
        thick_seg(d, p0, p1, wid, PVC, PVC_D, 1)


def twisted_end(d, x, ytop, n=4):
    """Ujung terkelupas 15 mm: 4 pasangan terpilin (dua untaian sinusoida berlawanan fasa)."""
    L, period, amp = 30, 8.0, 3.2
    for k in range(n):
        acc = T568B[k][2]
        base = tuple(int(a + (b - a) * 0.22) for a, b in zip(T568B[k][1][:3], acc[:3])) + (255,)
        y = ytop - 8 - k * 9
        for i in range(L):
            off = amp * math.sin(2 * math.pi * (i + k * 1.7) / period)
            rect(d, (x - 2 + i, y + off - 1.2, x - 1 + i, y + off + 1.2), acc)
            rect(d, (x - 2 + i, y - off - 1.2, x - 1 + i, y - off + 1.2), base)
def bundle(w, h):
    img, d = canvas(w, h)
    xl, xr, wid = 40, w - 44, CABLE_D
    ytop, y1, y2 = 96, 250, 310
    r = (y2 - y1) / 2.0
    mid = (y1 + y2) / 2.0
    shadow(d, 10, w - 10, y2 + 26, 90, 3)
    stems = (xl + 34, xr - 34)
    for x in stems:                                                  # dua batang jaket naik ke ujung terkelupas
        rect(d, (x - wid / 2, ytop, x + wid / 2, y1), PVC, PVC_D)
        rect(d, (x - wid / 2, ytop, x - wid / 2 + 2, y1), hi_of(PVC, 0.22))
        for n, yy in enumerate(range(104, int(y1) - 8, 20)):
            rect(d, (x - wid / 2, yy, x + wid / 2, yy + 2), [BLUE, (236, 108, 32, 255), (58, 168, 78, 255)][n % 3])
    run_h(d, xl, xr, y1, wid)
    bend(d, xr, mid, r, -math.pi / 2, math.pi / 2, wid)
    run_h(d, xl, xr, y2, wid)
    bend(d, xl, mid, r, math.pi / 2, 3 * math.pi / 2, wid)
    band(d, xl - wid / 2, xr + wid / 2, mid, wid + 6, (34, 38, 46, 255), OL)     # strap velcro
    rect(d, (w / 2 - 26, mid - wid / 2 - 4, w / 2 + 26, mid + wid / 2 + 4), (52, 58, 70, 255), OL)   # gesper strap
    rect(d, (w / 2 - 20, mid - wid / 2 + 1, w / 2 + 20, mid + wid / 2 - 1), (26, 29, 36, 255))
    rect(d, (w / 2 - 26, mid - wid / 2 - 4, w / 2 - 20, mid + wid / 2 + 4), (78, 86, 100, 255), OL)
    for x in stems:                                                  # ujung terkelupas 12 mm
        rect(d, (x - wid / 2, ytop - 10, x + wid / 2, ytop), PVC_D, OL)
        twisted_end(d, x, ytop)
    return img


if __name__ == "__main__":
    save(bundle(240, 400), 240, 400, "utp_cable_bundle.png")
    print("batch B done")
