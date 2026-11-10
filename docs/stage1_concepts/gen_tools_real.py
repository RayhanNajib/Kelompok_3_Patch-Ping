"""Batch A: alat tangan 1:1 (pengupas putar, tang potong rata, tang crimp RJ-45, sisir kawat).

Skala nyata: pengupas 130x32 mm, tang potong 125x22 mm, tang crimp 190x58 mm, sisir 85x48 mm.
Kanvas tiap file = ukuran lama supaya tata letak Godot tidak bergeser.
Gaya: product-shot (tanpa kabel di dalam sprite), supersample 4x + outline 1 px.
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from spritelib import *  # noqa: F401,F403

LEN_STRIP, LEN_CUT, LEN_CRIMP, LEN_COMB = 180.0, 125.0, 190.0, 78.0
# LEN_STRIP 180 = bentang desain pengupas (gagang 52 + bodi 44 + kenop 26 + kepala 44).


# ---------------- 1. Pengupas kabel putar (rotary stripper) ----------------
def rotary_stripper(w, h):
    u = (w - 6) / LEN_STRIP
    cy = h / 2.0
    img, d = canvas(w, h)
    shadow(d, 6, w - 4, cy + 20 * u, 70, 3)
    rrect(d, (8 * u, cy - 17 * u, 56 * u, cy + 17 * u), 5, BLACK)           # gagang belakang
    grip_pad(d, (12 * u, cy - 15 * u), (52 * u, cy - 15 * u), 9 * u, YEL, YEL_D, 5)
    grip_pad(d, (12 * u, cy + 15 * u), (52 * u, cy + 15 * u), 9 * u, YEL, YEL_D, 5)
    rect(d, (14 * u, cy - 5 * u, 54 * u, cy + 5 * u), RUBBER)
    rect(d, (56 * u, cy - 13 * u, 100 * u, cy + 13 * u), STEEL_D, OL)       # tabung badan
    rect(d, (57 * u, cy - 12 * u, 99 * u, cy - 6 * u), STEEL)
    for i in range(3):                                                     # sekrup panel badan
        ell(d, (66 + i * 14) * u, cy + 7 * u, 1.6 * u, 1.6 * u, STEEL)
    rect(d, (60 * u, cy - 2 * u, 96 * u, cy + 3 * u), BLACK)               # plat merek
    rect(d, (62 * u, cy - 1 * u, 82 * u, cy + 2 * u), (196, 72, 56, 255))
    rrect(d, (100 * u, cy - 24 * u, 126 * u, cy + 24 * u), 4, BLACK)        # kenop kedalaman pisau
    for i in range(7):
        line(d, ((102 + i * 3.4) * u, cy - 21 * u), ((102 + i * 3.4) * u, cy + 21 * u), BLACK_L)
    ell(d, 113 * u, cy, 8 * u, 8 * u, (168, 176, 188, 255))                                # penanda kedalaman pisau
    line(d, (113 * u, cy - 6 * u), (113 * u, cy - 1 * u), (232, 96, 72, 255), 1)
    ell(d, 113 * u, cy, 3 * u, 3 * u, RUBBER)
    rrect(d, (118 * u, cy - 3 * u, 142 * u, cy + 3 * u), 1, STEEL_D)         # leher poros
    ccx, cr = 158 * u, 20 * u                                               # kepala pisau berputar
    ell(d, ccx, cy, cr + 2 * u, cr + 2 * u, STEEL_D)
    ell(d, ccx, cy, cr, cr, STEEL)
    ell(d, ccx, cy, cr - 4 * u, cr - 4 * u, (176, 186, 198, 255))
    for k in range(3):                                                      # 3 mata pisau jarak 120 derajat
        a = math.radians(90 + k * 120)
        bx0, by0 = ccx + math.cos(a) * 6 * u, cy + math.sin(a) * 6 * u
        bx1, by1 = ccx + math.cos(a) * (cr - 2 * u), cy + math.sin(a) * (cr - 2 * u)
        line(d, (bx0, by0), (bx1, by1), STEEL_HI, 2)
        ell(d, bx1 - math.cos(a) * 2 * u, by1 - math.sin(a) * 2 * u, 1.8 * u, 1.8 * u, STEEL_D)
    for k in range(12):                                                     # graduasi kedalaman pisau
        a = math.radians(k * 30)
        r0, r1 = cr - 6.6 * u, cr - 2.0 * u
        line(d, (ccx + math.cos(a) * r0, cy + math.sin(a) * r0),
             (ccx + math.cos(a) * r1, cy + math.sin(a) * r1), STEEL_D)
    ell(d, ccx, cy, 5.5 * u, 5.5 * u, CAV)                                  # lubang lewat kabel dia 5,5 mm
    ell(d, ccx, cy, 2 * u, 2 * u, STEEL_HI)
    return img


# ---------------- 2. Tang potong rata (flush cutter) ----------------
def flush_cutter(w, h, opening=0.0):
    u = (w - 14) / LEN_CUT
    cy = h / 2.0
    img, d = canvas(w, h)
    shadow(d, 8, w - 6, cy + 14 * u, 70, 3)
    piv = 52 * u                       # poros lebih dekat ujung -> gagang panjang, rahang pendek
    tip = 5 * u
    g = opening * u * 0.5
    for s_ in (1, -1):                                                      # rahang pendek tebal
        a = (tip, cy + s_ * (2.4 + g))
        b = (piv - 2 * u, cy + s_ * 3.6 * u)
        thick_seg(d, a, b, 6.2 * u, STEEL_HI if s_ < 0 else STEEL)
        line(d, (tip + 1.5, cy + s_ * (0.6 + g * 0.8)), (piv - 4 * u, cy + s_ * 1.0 * u),
             (252, 253, 255, 235), 1)                                       # bevel mata potong rata
    for i in range(4):                                                      # pegas spiral pengembali
        x = piv + 9 * u + i * 4.2 * u
        line(d, (x, cy - 3.4 * u), (x + 2.4 * u, cy + 3.4 * u), STEEL_D)
        line(d, (x + 2.4 * u, cy + 3.4 * u), (x + 4.2 * u, cy), STEEL_D)
    ell(d, piv, cy, 6.5 * u, 6.5 * u, STEEL)                                # sekrup poros
    line(d, (piv - 4.4 * u, cy), (piv + 4.4 * u, cy), BLACK)
    line(d, (piv, cy - 4.4 * u), (piv, cy + 4.4 * u), BLACK)
    ell(d, piv, cy, 1.7 * u, 1.7 * u, STEEL_HI)
    for s_ in (1, -1):                                                      # gagang panjang menyilang
        p0 = (piv + 2 * u, cy + s_ * 3 * u)
        p1 = (w - 12, cy + s_ * 13 * u)
        thick_seg(d, p0, p1, 8 * u, STEEL_D)
        grip_pad(d, mix(p0, p1, 0.18), mix(p0, p1, 0.90), 10 * u, RED, RED_D, 5)
        ell(d, p1[0], p1[1], 4.6 * u, 4.6 * u, RUBBER)
    return img


# ---------------- 3. Tang crimp RJ-45 (8P8C) ----------------
def crimper(w, h, gap_mm=16.0):
    """gap_mm = bukaan die: 16 terbuka, 8 separuh, 1 terkunci (ratchet)."""
    u = (w - 26) / LEN_CRIMP
    cy = h / 2.0
    img, d = canvas(w, h)
    g = gap_mm * u * 0.5
    HD = 15 * u
    bx0, bx1 = 4 * u, 92 * u
    shadow(d, 6, w - 8, cy + 26 * u, 70, 3)
    rect(d, (bx0, cy - g - HD, bx0 + 8 * u, cy + g + HD), STEEL_D, OL)      # punggung pemegang die
    rrect(d, (bx0 + 6 * u, cy - g - HD, bx1, cy - g), 3, STEEL)             # pelat atas
    rect(d, (bx0 + 8 * u, cy - g - HD + 2, bx1 - 3 * u, cy - g - HD + 6), STEEL_HI)
    rrect(d, (bx0 + 6 * u, cy + g, bx1, cy + g + HD), 3, STEEL_D)           # pelat bawah
    rect(d, (bx0 + 8 * u, cy + g + HD - 6, bx1 - 4 * u, cy + g + HD - 2), (120, 128, 140, 255))
    rect(d, (bx0 + 14 * u, cy - 2.6 * u, bx1 - 12 * u, cy + 2.6 * u), CAV)  # rongga konektor 8P8C
    tx0, tx1 = bx0 + 19 * u, bx0 + 31.4 * u                                   # 8 posisi kontak (pitch 1,02 mm)
    rect(d, (tx0, cy - g - 4.6 * u, tx1, cy - g), GOLD)
    rect(d, (tx0, cy - g - 4.6 * u, tx1, cy - g - 2.6 * u), GOLD_HI)
    rect(d, (tx0, cy + g, tx1, cy + g + 2.6 * u), (150, 122, 44, 255))
    for i in range(1, 4):                                                     # notch pemisah (terbaca di skala akhir)
        nx = tx0 + i * (tx1 - tx0) / 4.0
        rect(d, (nx - 0.35 * u, cy - g - 4.6 * u, nx + 0.35 * u, cy - g), (140, 104, 30, 255))
    ell(d, bx0 + 10 * u, cy, 2.0 * u, 2.8 * u, CAV_D)                       # mulut kabel dia 5,5 mm
    rrect(d, (bx1 - 10 * u, cy - 13 * u - g, bx1 + 22 * u, cy - 6 * u - g), 2, STEEL_D)  # tuas ratchet
    for i in range(7):
        rect(d, (bx1 - 4 * u + i * 3.2 * u, cy - 7 * u - g, bx1 - 0.6 * u + i * 3.2 * u,
                 cy - 4 * u - g), STEEL)
    ell(d, bx1 + 5 * u, cy, 6 * u, 6 * u, STEEL)                            # poros
    line(d, (bx1 + 1 * u, cy), (bx1 + 9 * u, cy), BLACK)
    ell(d, bx1 + 5 * u, cy, 1.6 * u, 1.6 * u, STEEL_HI)
    for s_ in (1, -1):                                                      # gagang biru (bentuk identik tiap frame)
        p0 = (bx1 + 2 * u, cy + s_ * 4 * u)
        p1 = (w - 16, cy + s_ * 21 * u)
        thick_seg(d, p0, p1, 12 * u, STEEL_D)
        grip_pad(d, mix(p0, p1, 0.26), mix(p0, p1, 0.90), 14 * u, BLUE, BLUE_D, 6)
        ell(d, p1[0], p1[1], 7 * u, 7 * u, RUBBER)
    return img


# ---------------- 4. Sisir kawat (wire comb, 8 celah 1,02 mm) ----------------
def wire_comb(w, h):
    u = (w - 6) / LEN_COMB
    cy = h / 2.0
    img, d = canvas(w, h)
    shadow(d, 6, w - 8, cy + 17 * u, 70, 3)
    rrect(d, (6 * u, cy - 17 * u, 60 * u, cy + 17 * u), 3, (74, 80, 92, 255))   # bodi sisir (kontras naik)
    rect(d, (8 * u, cy - 16 * u, 58 * u, cy - 13 * u), (98, 104, 118, 255))
    for i in range(8):                                                          # 8 celah, pitch seragam
        gx = 10.5 * u + i * 5.6 * u
        rect(d, (gx, cy - 17 * u, gx + 2.6 * u, cy - 2 * u), (10, 12, 16, 255), OL)  # kedalaman celah
        rect(d, (gx + 2.6 * u, cy - 17 * u, gx + 3.4 * u, cy - 2 * u), STEEL_D)       # rim terang
        rect(d, (gx + 3.4 * u, cy - 17 * u, gx + 4.2 * u, cy - 2 * u), (58, 63, 74, 255))
    rect(d, (9 * u, cy + 6 * u, 58 * u, cy + 14 * u), (96, 102, 116, 255))      # pengunci karet
    for i in range(4):
        line(d, ((18 + i * 10) * u, cy + 6 * u), ((18 + i * 10) * u, cy + 14 * u), CAV_D)
    rrect(d, (58 * u, cy - 11 * u, 74 * u, cy + 11 * u), 3, YEL)                # gagang kuning
    for i in range(4):
        line(d, ((61 + i * 4) * u, cy - 9 * u), ((61 + i * 4) * u, cy + 9 * u), YEL_D)
    ell(d, 70 * u, cy, 2.6 * u, 2.6 * u, CAV_D)                                 # lubang gantung
    return img


if __name__ == "__main__":
    save(rotary_stripper(240, 96), 240, 96, "tool_rotary_stripper.png", OUT1)
    save(rotary_stripper(120, 120), 120, 120, "tool_rotary_stripper.png", OUTW)
    save(rotary_stripper(180, 180), 180, 180, "rotary_stripper.png", OUTW)
    save(rotary_stripper(180, 180), 180, 180, "wire_stripper.png", OUTW)
    save(flush_cutter(240, 96), 240, 96, "tool_flush_cutter.png", OUT1)
    save(flush_cutter(120, 144), 120, 144, "tool_flush_cutter.png", OUTW)
    save(flush_cutter(180, 180), 180, 180, "flush_cutter.png", OUTW)
    save(flush_cutter(240, 96, 5.0), 240, 96, "flush_cutter_open.png", OUTW)
    save(crimper(240, 96, 1.0), 240, 96, "tool_crimper_rj45.png", OUT1)
    for gap, nm in ((16.0, "open"), (8.0, "mid"), (1.0, "crimped")):
        save(crimper(320, 180, gap), 320, 180, "crimping_tool_%s.png" % nm, OUTW)
        save(crimper(240, 120, gap), 240, 120, "tool_crimper_%s.png" % nm, OUTW)
    save(crimper(320, 180, 16.0), 320, 180, "crimping_tool.png", OUTW)
    save(wire_comb(160, 96), 160, 96, "tool_wire_comb.png", OUT1)
    save(wire_comb(120, 72), 120, 72, "tool_wire_comb.png", OUTW)
    print("batch A done")
