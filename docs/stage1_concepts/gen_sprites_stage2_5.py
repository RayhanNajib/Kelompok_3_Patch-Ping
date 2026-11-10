# Sprites tambahan tahap 2-5 (gaya sama: supersample 4x, outline 1 px). Output: assets/sprites/workbench/stage1/
from PIL import Image, ImageDraw
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gen_sprites_stage1 import canvas, save, rr, cable, circle_metal, blade, OUT, CJ, PVC, GRY, BLK

# ---- cable_end_8wires.png : ujung kabel terkelupas berisi 8 kawat lurus + penggaris 12 mm ----
img, d = canvas(640, 160)
cable(d, 8, 60, 200, 100, PVC)
for i in range(8):
    y = 62 + i * 4
for i, (_, base, stripe) in enumerate(CJ):
    y = 58 + i * 6
    cable(d, 196, y, 596, y + 5, base, stripe=stripe, seg=7)
for mm in range(13):                                  # penggaris 12 mm di ujung kawat
    x = 200 + mm * 24
    h = 30 if mm % 5 == 0 else 16
    col = (232, 72, 60, 255) if mm == 12 else (226, 232, 240, 255)
    d.line([(x * 4, 4 * 4), (x * 4, (4 + h) * 4)], fill=col, width=4)
d.line([(200 * 4, 4 * 4), (488 * 4, 4 * 4)], fill=(226, 232, 240, 255), width=4)
save(img, 640, 160, "cable_end_8wires.png")

# ---- rj45_plug.png : konektor RJ-45 bening, 8 pin emas, klem ----
img, d = canvas(256, 160)
rr(d, (18, 40, 186, 124), (196, 208, 220, 210), radius=6)
rr(d, (18, 40, 186, 60), (232, 240, 248, 235), radius=6)
for i in range(8):
    x = 32 + i * 19
    rr(d, (x, 46, x + 13, 88), (214, 168, 46, 255), radius=2)
    rr(d, (x + 2, 50, x + 11, 62), (246, 214, 108, 255), radius=2)
rr(d, (18, 88, 186, 100), (168, 178, 190, 255), radius=2)
blade(d, [(186, 76), (240, 70), (248, 84), (186, 92)], (206, 216, 228, 255))
rr(d, (60, 122, 140, 146), (180, 190, 202, 255), radius=4)
circle_metal(d, 214, 40, 9, (150, 158, 170, 255))
save(img, 256, 160, "rj45_plug.png")

# ---- lan_cable_patch.png : kabel patch dengan konektor di kedua ujung ----
img, d = canvas(640, 120)
cable(d, 120, 46, 520, 74, (58, 108, 176, 255))
rr(d, (34, 36, 122, 84), (196, 208, 220, 215), radius=5)
rr(d, (518, 36, 606, 84), (196, 208, 220, 215), radius=5)
for i in range(6):
    rr(d, (40 + i * 13, 40, 50 + i * 13, 60), (214, 168, 46, 255), radius=2)
    rr(d, (524 + i * 13, 40, 534 + i * 13, 60), (214, 168, 46, 255), radius=2)
blade(d, [(96, 60), (128, 54), (148, 66), (96, 74)], (168, 178, 190, 255))
save(img, 640, 120, "lan_cable_patch.png")

# ---- lan_switch.png : switch 8 port untuk skenario PC-ke-Switch ----
img, d = canvas(360, 170)
rr(d, (10, 24, 350, 122), (52, 58, 70, 255), radius=6)
rr(d, (10, 24, 350, 44), (86, 94, 108, 255), radius=5)
for i in range(8):
    x = 24 + i * 40
    rr(d, (x, 96, x + 32, 116), (26, 30, 38, 255), radius=2)
    rr(d, (x + 4, 100, x + 28, 112), (196, 208, 220, 200), radius=1)
for i in range(8):
    d.ellipse([(26 + i * 40) * 4, 56 * 4, (32 + i * 40) * 4, 62 * 4], fill=(90, 220, 120, 255))
for i in range(3):
    d.ellipse([(26 + i * 40) * 4, 72 * 4, (32 + i * 40) * 4, 78 * 4], fill=(70, 76, 90, 255))
rr(d, (250, 132, 340, 156), (40, 46, 56, 255), radius=4)
save(img, 360, 170, "lan_switch.png")

print("stage2-5 sprites done ->", OUT)
