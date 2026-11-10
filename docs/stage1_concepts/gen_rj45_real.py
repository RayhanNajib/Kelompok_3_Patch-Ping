# Sprites RJ-45 8P8C proporsi 1:1 dunia nyata (gaya pixel sama: supersample 4x, outline 1 px).
# Proporsi nyata dipakai: badan 11,6 : 8,3 : 13,5 mm; 8 kontak @ pitch 1,02 mm; kabel 5,5 mm; boot ~6 mm.
from PIL import Image, ImageDraw
import os

S = 4
OUTW = r"C:/Users/WA/Documents/Patch_And_Ping_Game/assets/sprites/workbench"
OUT1 = r"C:/Users/WA/Documents/Patch_And_Ping_Game/assets/sprites/workbench/stage1"
OL = (24, 28, 34, 255)
PVC = (128, 136, 152, 255)
PVC_D = (96, 104, 120, 255)
GOLD = (216, 170, 48, 255)
GOLD_HI = (250, 218, 112, 255)
METAL = (176, 186, 198, 255)
BOOT = (62, 92, 148, 255)
BOOT_D = (44, 68, 116, 255)
SHELL = (198, 210, 226)
CAV = (40, 44, 54, 255)
WIRES = [(250, 232, 214, 255), (236, 108, 32, 255), (236, 246, 236, 255), (44, 116, 214, 255),
         (226, 238, 250, 255), (58, 168, 78, 255), (236, 226, 212, 255), (126, 82, 48, 255)]
DIGITS = {"1": "010,110,010,010,111", "2": "111,001,111,100,111", "3": "111,001,111,001,111",
          "4": "101,101,111,001,001", "5": "111,100,111,001,111", "6": "111,100,111,101,111",
          "7": "111,001,001,001,001", "8": "111,101,111,101,111"}

BL, BH, CD, PITCH = 13.5, 8.3, 5.5, 1.02          # mm


def canvas(w, h):
    img = Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0))
    return img, ImageDraw.Draw(img)


def layer(w, h):
    im = Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def save(img, w, h, name, outdir=OUTW):
    img.resize((w, h), Image.NEAREST).save(os.path.join(outdir, name))
    print(name)


def rect(d, box, fill, outline=None, width=1):
    d.rectangle([v * S for v in box], fill=fill, outline=outline, width=width * S)


def digit(d, ch, x, y, col=(226, 232, 240, 255)):
    for r, row in enumerate(DIGITS[ch].split(",")):
        for c, v in enumerate(row):
            if v == "1":
                rect(d, (x + c, y + r, x + c + 1, y + r + 1), col)


def side_plug(d, img, w, h, u, ox, oy, boot_mm=9.0, state="inserted"):
    """Tampak samping, proporsi 1:1 (belakang kiri -> muka kanan). u = px desain per mm."""
    L, H, cd = BL * u, BH * u, CD * u
    xb = ox + boot_mm * u
    x1 = xb + L
    y0, y1 = oy, oy + H
    cy = (y0 + y1) / 2.0
    wires = state in ("inserted", "crimped")
    pw, pp = 0.60 * u, PITCH * u                     # lebar & pitch kontak = 1,02 mm
    span = 8 * pp

    sh, sd = layer(w, h)                             # bayangan lembut di bawah benda
    sd.rectangle([v * S for v in (2, y1 + 1, x1 + 2, y1 + 4)], fill=(0, 0, 0, 70))
    img = Image.alpha_composite(img, sh)
    d = ImageDraw.Draw(img)

    tp = xb - 3.4 * u                                # titik awal kerucut strain-relief
    if boot_mm > 0:                                  # kabel UTP + boot karet bergaris
        rect(d, (0, cy - cd / 2, tp, cy + cd / 2), PVC, OL)
        rect(d, (0, cy + cd / 2 - 0.55 * u, tp, cy + cd / 2), PVC_D)
        d.polygon([(q[0] * S, q[1] * S) for q in ((tp, cy - cd / 2), (xb - 0.9 * u, y0 + 0.35 * u),
                                                (xb, y0 + 0.35 * u), (xb, y1 - 0.35 * u),
                                                (xb - 0.9 * u, y1 - 0.35 * u), (tp, cy + cd / 2))],
                  fill=BOOT, outline=OL, width=S)   # flare -> bahu lurus -> pangkal cangkang
        rect(d, (tp - 0.4 * u, cy - cd / 2 - 0.5 * u, tp + 0.4 * u, cy + cd / 2 + 0.5 * u), BOOT_D, OL)
        for i in range(4):                           # rusuk boot meruncing ke depan
            bx = tp + i * 0.82 * u
            g = 0.22 * u * i
            rect(d, (bx, cy - cd / 2 - 0.55 * u + g, bx + 0.45 * u, cy + cd / 2 + 0.55 * u - g), BOOT_D, OL)
        rect(d, (0, cy - cd / 2 + 0.5, tp, cy - cd / 2 + 1.2), (176, 182, 196, 255))   # kilau jaket

    rect(d, (xb, y0, x1, y1), CAV, OL)               # rongga dalam cangkang
    if wires:                                        # 8 konduktor sejajar T568B (garis = pasangan berstripe)
        gap = (H - 2.2 * u) / 8.0
        th = max(2, int(gap // 2.2))
        for i in range(8):
            ya = y0 + 1.6 * u + i * gap + (gap - th) / 2
            xe = xb + 0.45 * (x1 - span - xb)
            base = WIRES[i] if i % 2 == 1 else tuple(min(255, c + int((255 - c) * 0.45)) for c in WIRES[i - 1][:3]) + (255,)
            rect(d, (xb + 1, ya - 0.5, xe, ya + th + 0.5), (26, 30, 38, 255))
            rect(d, (xb + 1, ya, xe, ya + th), base)
            if i % 2 == 0:                            # stripe warna pasangannya
                for k in range(4):
                    sx = xb + 4 + k * (span / 4.0)
                    rect(d, (sx, ya, sx + 2.0, ya + th), WIRES[i + 1])

    if wires:                                        # blok kontak internal: ujung kawat masuk IDC, tak tembus cangkang
        rect(d, (xb + 0.45 * (x1 - span - xb) - 1, y0 + 1.1 * u, x1 - 1, y1 - 1.1 * u), (34, 38, 48, 255), OL)
        for i in range(8):                           # alur IDC tempat kawat terkunci
            iy = y0 + 1.6 * u + i * ((H - 2.2 * u) / 8.0)
            rect(d, (x1 - span - 1.6, iy, x1 - 1.2, iy + max(1, int(((H - 2.2 * u) / 8.0) // 2.4))), (48, 54, 66, 255))

    fx = xb - 2.2 * u                                # klem ferrule mengurung jaket (di luar cangkang)
    rect(d, (fx, cy - cd / 2 - 0.4 * u, fx + 2.2 * u, cy + cd / 2 + 0.4 * u), METAL, OL)
    for i in range(3):
        yy = cy - cd / 2 + 0.6 * u + i * ((cd - 1.2 * u) / 2.0)
        rect(d, (fx + 0.5 * u, yy - 0.3, fx + 1.7 * u, yy + 0.3),
             (112, 120, 132, 255) if state == "crimped" else (222, 230, 240, 255))

    sh, sd = layer(w, h)                             # cangkang polikarbonat bening
    sd.rectangle([v * S for v in (xb, y0, x1, y1)], fill=SHELL + (86,))
    for k, al in ((0.0, 120), (0.9, 70), (1.7, 36)):   # gradasi highlight atas -> bodi
        sd.rectangle([v * S for v in (xb + 1, y0 + 0.3 * u + k * u * 0.5, x1 - 1, y0 + (0.9 + k) * u * 0.5)],
                     fill=(255, 255, 255, al))
    sd.rectangle([v * S for v in (xb + 1, y1 - 1.4 * u, x1 - 1, y1 - 1)], fill=(30, 38, 52, 70))
    img = Image.alpha_composite(img, sh)
    d = ImageDraw.Draw(img)
    d.rectangle([v * S for v in (xb, y0, x1, y1)], outline=OL, width=S)

    for i in range(8):                               # 8 kontak emas di bibir muka depan
        bx = x1 - span - pw + i * pp
        st = 0.30 * u if i % 2 else 0.0              # stagger dua baris (4+4)
        q = [(bx, y1 - 0.4), (bx, y1 - 1.3 * u - st), (bx + pw, y1 - 2.1 * u - st), (bx + pw, y1 - 0.4)]
        rect(d, (bx - 0.85, y1 - 2.4 * u - st, bx + pw + 0.85, y1), OL)  # kanal kontak
        d.polygon([(t[0] * S, t[1] * S) for t in q], fill=GOLD)
        d.polygon([(t[0] * S, t[1] * S) for t in q], outline=OL, width=S)
        rect(d, (bx, y1 - 2.1 * u - st, bx + pw, y1 - 1.65 * u - st), GOLD_HI)
        rect(d, (bx + 0.3, y1 - 0.75, bx + pw - 0.3, y1 - 0.4), (255, 246, 200, 255))  # tip pantul
    rect(d, (x1 - 0.8 * u, y0 + 0.4, x1, y1 - 0.4), (150, 160, 175, 255), OL)   # muka depan
    rect(d, (x1 - 0.5 * u, y0 + 0.4, x1, y1 - 0.4), (182, 192, 206, 255))
    if state == "empty":
        rect(d, (xb + 1, y0 + 1.2 * u, x1 - span - 1, y1 - 1.2 * u), CAV)
    rect(d, (xb + 1.2 * u, y0 + 0.5, xb + 2.4 * u, y1 - 0.5), (150, 160, 175, 190))   # ridge penekan crimp
    rect(d, (x1 - 2.0 * u, y1 - 0.9 * u, x1 - 1.0 * u, y1 - 0.2), (28, 32, 42, 255))  # keying notch muka

    lt, ld = layer(w, h)                             # tab kait: engsel pangkal, batang kaku, kait muka turun
    poly = [(xb + 3.2 * u, y0 + 2.6), (x1 - 3.6 * u, y0 - 1.6 * u),
            (x1 - 2.4 * u, y0 - 1.6 * u), (x1 - 2.4 * u, y0 - 0.3),
            (xb + 3.2 * u, y0 + 1.4)]
    ld.polygon([(q[0] * S, q[1] * S) for q in poly], fill=SHELL + (205,))
    ld.rectangle([v * S for v in (x1 - 3.4 * u, y0 - 1.5 * u, x1 - 1.5 * u, y0 - 0.1)], fill=(206, 216, 230, 240))
    ld.rectangle([v * S for v in (xb + 1.9 * u, y0 - 0.4, xb + 3.4 * u, y0 + 2.9)], fill=(176, 188, 205, 240))
    img = Image.alpha_composite(img, lt)
    d = ImageDraw.Draw(img)
    d.polygon([(q[0] * S, q[1] * S) for q in poly], outline=OL, width=S)
    d.rectangle([v * S for v in (x1 - 3.4 * u, y0 - 1.5 * u, x1 - 1.5 * u, y0 - 0.1)], outline=OL, width=S)
    d.rectangle([v * S for v in (xb + 1.9 * u, y0 - 0.4, xb + 3.4 * u, y0 + 2.9)], outline=OL, width=S)
    d.line([((xb + 3.7 * u) * S, (y0 + 1.5) * S), ((x1 - 2.9 * u) * S, (y0 - 1.2 * u) * S)],
           fill=(255, 255, 255, 215), width=S)
    d.line([((xb + 3.4 * u) * S, (y0 + 3.0) * S), ((x1 - 3.2 * u) * S, (y0 + 0.2) * S)],
           fill=(24, 28, 36, 190), width=S)         # bayangan tab di atas cangkang

# chamfer bibir muka (lead-in konektor)

    if state == "crimped":                           # jejak tuas penekan crimp
        for i in range(3):
            rect(d, (xb - 0.5 * u + i * 1.4 * u, y0 + 0.3, xb + 0.9 * u + i * 1.4 * u, y0 + 1.1),
                 (196, 206, 220, 255), OL)
    return img, d


# ---- 1. rj45_plug.png : tampak samping lengkap (Tahap 3, 256x160) ----
img, d = canvas(256, 160)
img, d = side_plug(d, img, 256, 160, 9.0, 4, 40, boot_mm=8.0, state="inserted")
save(img, 256, 160, "rj45_plug.png", OUT1)

# ---- 2-4. rj45_plug_{empty,inserted,crimped}.png (200x140) ----
for state, name in (("empty", "rj45_plug_empty.png"), ("inserted", "rj45_plug_inserted.png"),
                    ("crimped", "rj45_plug_crimped.png")):
    img, d = canvas(200, 140)
    img, d = side_plug(d, img, 200, 140, 7.5, 4, 39, boot_mm=9.0 if state != "empty" else 0.0, state=state)
    save(img, 200, 140, name)

# ---- 5. rj45_connector.png : muka depan 8P8C (200x140) ----
img, d = canvas(200, 140)
u = 10.0
fw, fh = 11.6 * u, 8.3 * u
fx, fy = 38, 26
rect(d, (fx, fy, fx + fw, fy + fh), (60, 64, 76, 255), OL)
for i in range(8):
    bx = fx + 1.8 * u + i * PITCH * u
    rect(d, (bx, fy + 1.2 * u, bx + 0.55 * u, fy + fh - 1.2 * u), GOLD, OL)
    rect(d, (bx, fy + 1.2 * u, bx + 0.55 * u, fy + 1.2 * u + 2), GOLD_HI)
    digit(d, str(i + 1), int(bx), int(fy + fh + 4))
rect(d, (fx + fw / 2 - 1.4 * u, fy - 1.6 * u, fx + fw / 2 + 1.4 * u, fy - 0.2 * u), (150, 160, 175, 255), OL)
save(img, 200, 140, "rj45_connector.png")

# ---- 6. rj45_connector_macro.png : makro 8 pad emas + konduktor T568B (200x140) ----
img, d = canvas(200, 140)
rect(d, (4, 10, 196, 130), (52, 58, 70, 255), OL)
for i in range(8):
    bx = 10 + i * 23
    rect(d, (bx, 22, bx + 13, 96), GOLD, OL)
    rect(d, (bx, 22, bx + 13, 32), GOLD_HI)
    rect(d, (bx, 66, bx + 13, 70), (170, 132, 32, 255))
    rect(d, (bx + 2, 100, bx + 11, 118), WIRES[i], OL)
    digit(d, str(i + 1), bx + 5, 12)
save(img, 200, 140, "rj45_connector_macro.png")

# ---- 7. rj45_pins_diagram.png : pinout T568B 1..8 (280x80) ----
img, d = canvas(280, 80)
for i in range(8):
    bx = 14 + i * 33
    rect(d, (bx, 24, bx + 24, 50), (52, 58, 70, 255), OL)
    rect(d, (bx + 8, 27, bx + 16, 47), GOLD, OL)
    rect(d, (bx + 8, 27, bx + 16, 31), GOLD_HI)
    rect(d, (bx + 8, 53, bx + 16, 61), WIRES[i], OL)
    digit(d, str(i + 1), bx + 10, 14)
save(img, 280, 80, "rj45_pins_diagram.png")

print("RJ-45 proporsi 1:1 done ->", OUTW, "|", OUT1)
