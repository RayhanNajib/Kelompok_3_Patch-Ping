"""Mat ESD bersih untuk workbench (640x360) - tanpa label zona berbahasa Inggris.

Briefing: mat ras kerja gelap + grid antistatik, TANPA teks (tekstur diregangkan
mengikuti panel, jadi teks baked akan gepeng). Label zona/sop hidup di UI (.gd).
"""
import os
from PIL import Image, ImageDraw

ROOT = "C:/Users/WA/Documents/Patch_And_Ping_Game"
OUT = ROOT + "/assets/sprites/workbench/workbench_mat.png"

MAT_BG = (13, 20, 34, 255)
MAT_BG2 = (17, 26, 43, 255)
MAT_BORDER = (48, 62, 82, 255)
GRID = (34, 47, 68, 150)
GRID_MAJOR = (52, 70, 96, 170)
TICK = (86, 104, 130, 190)
GOLD = (232, 196, 62, 255)
GOLD_HI = (250, 226, 130, 255)
OL = (10, 14, 22, 255)


def build(w=640, h=360):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    d.rounded_rectangle([4, 4, w - 5, h - 5], radius=14, fill=MAT_BG, outline=MAT_BORDER, width=2)
    d.rounded_rectangle([11, 11, w - 12, h - 12], radius=9, fill=MAT_BG2, outline=(30, 42, 60, 255), width=1)

    step = 24
    for x in range(24, w - 24, step):
        major = ((x - 24) // step) % 5 == 0
        d.line([(x, 24), (x, h - 24)], fill=GRID_MAJOR if major else GRID, width=1)
    for y in range(24, h - 24, step):
        major = ((y - 24) // step) % 5 == 0
        d.line([(24, y), (w - 24, y)], fill=GRID_MAJOR if major else GRID, width=1)

    for x in range(48, w - 48, 96):
        for y in range(48, h - 48, 96):
            d.line([(x - 4, y), (x + 4, y)], fill=TICK, width=1)
            d.line([(x, y - 4), (x, y + 4)], fill=TICK, width=1)

    # penggaris mm tipis di tepi bawah: tick panjang tiap 5, tanpa angka (anti-gepeng)
    ry = h - 22
    for i, x in enumerate(range(26, w - 26, 5)):
        long_t = i % 5 == 0
        d.line([(x, ry), (x, ry + (8 if long_t else 4))], fill=TICK if long_t else (70, 86, 110, 170), width=1)

    # lencana ESD (anti-statik) kiri-atas
    cx, cy, r = 34, 34, 15
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(20, 30, 48, 255), outline=GOLD, width=2)
    d.ellipse([cx - r + 4, cy - r + 4, cx + r - 4, cy + r - 4], outline=(78, 96, 124, 255), width=1)
    d.line([(cx - 8, cy + 9), (cx + 8, cy - 9)], fill=GOLD, width=2)
    d.line([(cx - 4, cy + 5), (cx + 4, cy - 5)], fill=GOLD_HI, width=1)
    return im


if __name__ == "__main__":
    img = build()
    img.save(OUT)
    print("EXIT 0", img.size, os.path.getsize(OUT), "bytes ->", OUT)
