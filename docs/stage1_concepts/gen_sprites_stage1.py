# Generates real-world-looking pixel sprites (4x supersample -> 1px outline) for Stage 1 zoom view.
# Output: assets/sprites/workbench/stage1/*.png
from PIL import Image, ImageDraw
import os, math

OUT = r"C:/Users/WA/Documents/Patch_And_Ping_Game/assets/sprites/workbench/stage1"
S = 4  # supersample: 1 design px = 4 real px
os.makedirs(OUT, exist_ok=True)


def canvas(w, h):
    img = Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0))
    return img, ImageDraw.Draw(img)


def save(img, w, h, name):
    img.resize((w, h), Image.NEAREST).save(os.path.join(OUT, name))
    print(name)


def rr(d, box, base, radius=3, outline=(24, 28, 34, 255), hi=0.30, lo=0.35):
    """Rounded rect with 1px dark outline, top highlight band, bottom shadow band."""
    x0, y0, x1, y1 = [v * S for v in box]
    r = radius * S
    d.rounded_rectangle([x0, y0, x1, y1], radius=r, fill=base, outline=outline, width=S)
    inner_w = x1 - x0 - 2 * S
    if inner_w > 0:
        top = tuple(min(255, int(c + (255 - c) * hi)) for c in base[:3]) + (255,)
        bot = tuple(max(0, int(c * (1 - lo))) for c in base[:3]) + (255,)
        d.rounded_rectangle([x0 + S, y0 + S, x1 - S, y0 + 4 * S], radius=max(0, r - S), fill=top)
        d.rounded_rectangle([x0 + S, y1 - 4 * S, x1 - S, y1 - S], radius=max(0, r - S), fill=bot)
    return d


def circle_metal(d, cx, cy, rad, base=(168, 178, 190, 255)):
    x, y, r = cx * S, cy * S, rad * S
    d.ellipse([x - r, y - r, x + r, y + r], fill=base, outline=(24, 28, 34, 255), width=S)
    d.ellipse([x - r + S, y - r + S, x + r - S, y - r * 0.4], fill=(214, 222, 232, 255))


def blade(d, pts, base=(190, 198, 210, 255)):
    d.polygon([(p[0] * S, p[1] * S) for p in pts], fill=base, outline=(24, 28, 34, 255))


def cable(d, x0, y0, x1, y1, base, stripe=None, seg=6):
    """Horizontal cylinder: body + top highlight + bottom shadow, optional spiral stripe."""
    d.line([(x0 * S, (y1 + 4) * S), (x1 * S, (y1 + 4) * S)], fill=(0, 0, 0, 70), width=3 * S)
    rr(d, (x0, y0, x1, y1), base, radius=min(4, (y1 - y0) // 2))
    if stripe:
        h = y1 - y0
        x = x0 + 2
        left = x
        while left < x1 - 3:
            w = min(seg, x1 - 3 - left)
            d.polygon([(left * S, (y0 + h * 0.28) * S), ((left + w) * S, (y0 + h * 0.10) * S),
                       ((left + w) * S, (y0 + h * 0.90) * S), (left * S, (y0 + h * 0.72) * S)],
                      fill=stripe)
            left += seg


PVC = (124, 132, 148, 255)
YEL = (232, 184, 34, 255)
RED = (196, 62, 52, 255)
BLU = (46, 96, 176, 255)
GRY = (122, 132, 146, 255)
BLK = (46, 50, 58, 255)

# ---- 1. Rotary stripper (real: yellow body, black grip, gray blade head) ----
img, d = canvas(240, 96)
rr(d, (10, 34, 150, 68), YEL, radius=5)
for i in range(6):
    rr(d, (118 + i * 5, 30, 121 + i * 5, 72), BLK, radius=1)
rr(d, (14, 30, 44, 72), BLK, radius=4)           # grip
blade(d, [(150, 44), (186, 40), (186, 48), (150, 52)])   # upper blade
blade(d, [(150, 58), (186, 56), (186, 64), (150, 68)])
circle_metal(d, 152, 54, 9)
circle_metal(d, 96, 36, 9, (206, 212, 222, 255))
d.ellipse([91 * S, 31 * S, 101 * S, 41 * S], fill=(120, 128, 140, 255), outline=(24, 28, 34, 255), width=S)
rr(d, (18, 40, 24, 62), (150, 158, 170, 255), radius=1)
save(img, 240, 96, "tool_rotary_stripper.png")

# ---- 2. Flush cutter (real: red handles, silver jaws, pivot screw) ----
img, d = canvas(240, 96)
rr(d, (10, 40, 104, 60), RED, radius=6)
rr(d, (10, 40, 104, 50), (222, 86, 74, 255), radius=4)
rr(d, (10, 44, 104, 56), (150, 40, 34, 255), radius=4)
rr(d, (10, 22, 112, 42), RED, radius=6)
circle_metal(d, 132, 47, 11, (150, 158, 170, 255))
blade(d, [(136, 38), (196, 30), (196, 40), (140, 46)])
blade(d, [(136, 56), (196, 52), (196, 62), (140, 58)])
save(img, 240, 96, "tool_flush_cutter.png")

# ---- 3. RJ-45 crimper (real: blue grips, silver ratchet body) ----
img, d = canvas(240, 96)
rr(d, (8, 22, 78, 74), BLU, radius=6)
rr(d, (8, 22, 78, 42), (86, 136, 216, 255), radius=5)
rr(d, (46, 34, 128, 66), GRY, radius=4)
for i in range(4):                                   # ratchet notches
    rr(d, (56 + i * 14, 36, 62 + i * 14, 44), (96, 104, 116, 255), radius=1)
rr(d, (122, 26, 168, 74), (104, 112, 124, 255), radius=3)
blade(d, [(168, 34), (204, 30), (204, 44), (168, 48)])
blade(d, [(168, 54), (204, 52), (204, 66), (168, 68)])
save(img, 240, 96, "tool_crimper_rj45.png")

# ---- 4. Wire comb (8 teeth) ----
img, d = canvas(160, 96)
rr(d, (16, 14, 144, 34), GRY, radius=3)
for i in range(8):
    rr(d, (22 + i * 15, 34, 29 + i * 15, 82), (156, 166, 180, 255), radius=1)
save(img, 160, 96, "tool_wire_comb.png")

# ---- 5. Magnifier / inspection loupe ----
img, d = canvas(160, 160)
d.ellipse([18 * S, 12 * S, 122 * S, 116 * S], fill=(96, 150, 186, 120), outline=(150, 160, 174, 255), width=5 * S)
d.ellipse([30 * S, 24 * S, 96 * S, 72 * S], fill=(226, 240, 250, 40))
rr(d, (108, 104, 132, 150), (150, 160, 174, 255), radius=4)
save(img, 160, 160, "tool_magnifier.png")

# ---- 6. UTP cable, zoom view: jacket + cut end exposing 4 twisted pairs ----
img, d = canvas(640, 240)
cable(d, 60, 84, 520, 156, PVC)
for i, y in enumerate(range(96, 148, 14)):          # jacket print bands
    rr(d, (96 + i * 46, y, 132 + i * 46, y + 5), (176, 182, 192, 255), radius=1)
# cut face of the jacket (annulus) drawn BEFORE the conductors so it never hides them
d.rectangle([498 * S, 84 * S, 516 * S, 156 * S], fill=(74, 80, 92, 255))
d.ellipse([496 * S, 82 * S, 524 * S, 158 * S], fill=(96, 102, 114, 255), outline=(24, 28, 34, 255), width=S)
d.ellipse([502 * S, 90 * S, 518 * S, 150 * S], fill=(38, 42, 50, 255))
pairs = [((236, 108, 32, 255), (250, 232, 214, 255), 96),
         ((58, 168, 78, 255), (232, 244, 232, 255), 78),
         ((44, 116, 214, 255), (226, 238, 250, 255), 62),
         ((126, 82, 48, 255), (232, 222, 208, 255), 46)]
for base, stripe, y in pairs:
    cable(d, 500, y, 604, y + 12, base, stripe=stripe, seg=5)
save(img, 640, 240, "utp_cable_zoom.png")

# ---- 7. Removed PVC sleeve (tube with open end, wall thickness visible) ----
img, d = canvas(200, 160)
rr(d, (18, 16, 182, 144), (128, 134, 146, 255), radius=10)
d.ellipse([30 * S, 30 * S, 96 * S, 130 * S], fill=(26, 29, 35, 255), outline=(24, 28, 34, 255), width=S)
d.ellipse([38 * S, 38 * S, 88 * S, 122 * S], fill=(74, 80, 92, 255))
rr(d, (96, 24, 176, 40), (168, 174, 186, 255), radius=4)
d.line([(18 * S, 148 * S), (182 * S, 148 * S)], fill=(24, 28, 34, 255), width=S)
save(img, 200, 160, "utp_jacket_sleeve.png")

# ---- 8. Jumper wires (single conductor, 8 T568B colors) ----
CJ = [("1_putih_oranye", (250, 232, 214, 255), (236, 108, 32, 255)),
      ("2_oranye", (236, 108, 32, 255), None),
      ("3_putih_hijau", (232, 244, 232, 255), (58, 168, 78, 255)),
      ("4_biru", (44, 116, 214, 255), None),
      ("5_putih_biru", (226, 238, 250, 255), (44, 116, 214, 255)),
      ("6_hijau", (58, 168, 78, 255), None),
      ("7_putih_coklat", (232, 222, 208, 255), (126, 82, 48, 255)),
      ("8_coklat", (126, 82, 48, 255), None)]
for name, base, stripe in CJ:
    img, d = canvas(192, 24)
    cable(d, 6, 5, 168, 19, base, stripe=stripe, seg=7)
    rr(d, (168, 3, 190, 21), (206, 212, 220, 255), radius=2)   # dupont pin
    save(img, 192, 24, "jumper_wire_%s.png" % name)

# ---- 9. Straightened 8-wire bundle in T568B order ----
img, d = canvas(640, 120)
for i, (_, base, stripe) in enumerate(CJ):
    y = 6 + i * 14
    cable(d, 8, y, 600, y + 11, base, stripe=stripe, seg=8)
for i in range(8):                                            # comb-aligned guide marks
    rr(d, (604, 6 + i * 14, 630, 17 + i * 14), (168, 178, 192, 255), radius=2)
save(img, 640, 120, "jumper_bundle_straight.png")

# ---- 10. Hand cursor (pointer, grey glove) ----
img, d = canvas(64, 64)
rr(d, (20, 26, 40, 58), (216, 220, 228, 255), radius=8)
rr(d, (24, 8, 34, 34), (232, 236, 242, 255), radius=5)
rr(d, (34, 14, 44, 34), (222, 226, 234, 255), radius=5)
rr(d, (8, 30, 22, 44), (222, 226, 234, 255), radius=6)
rr(d, (20, 44, 44, 56), (200, 206, 216, 255), radius=4)
save(img, 64, 64, "hand_pointer.png")

# ---- 11. Pair sprites (twisted = crossing sinusoids, untwisted = parallel) ----
PAIRS2 = [("orange", (236, 108, 32, 255), (250, 232, 214, 255)),
          ("green", (58, 168, 78, 255), (232, 244, 232, 255)),
          ("blue", (44, 116, 214, 255), (226, 238, 250, 255)),
          ("brown", (126, 82, 48, 255), (232, 222, 208, 255))]


def wire_x(d, x, y, w, h, base, stripe, phase):
    """One wire drawn as a polyline following a sine; stripe bands give the 'white wire' look."""
    pts = []
    steps = 28
    for i in range(steps + 1):
        t = i / steps
        px = x + t * w
        py = y + math.sin(t * math.pi * 3.0 + phase) * (h * 0.32)
        pts.append((px, py))
    for i in range(len(pts) - 1):
        t = i / (len(pts) - 1)
        col = stripe if (int(t * 14) % 2 == 0 and stripe) else base
        d.line([(pts[i][0] * S, pts[i][1] * S), (pts[i + 1][0] * S, pts[i + 1][1] * S)],
               fill=col, width=5 * S)
    d.line([(pts[0][0] * S, pts[0][1] * S), (pts[-1][0] * S, pts[-1][1] * S)],
           fill=(0, 0, 0, 0), width=0)


for name, base, stripe in PAIRS2:
    img, d = canvas(280, 34)
    d.line([(6 * S, 17 * S), (274 * S, 17 * S)], fill=(0, 0, 0, 40), width=6 * S)   # soft shadow under wires
    wire_x(d, 6, 14, 268, 10, base, stripe, 0.0)
    wire_x(d, 6, 20, 268, 10, stripe or base, base, math.pi)
    save(img, 280, 34, "pair_%s_twisted.png" % name)

    img, d = canvas(280, 34)
    d.line([(6 * S, 17 * S), (274 * S, 17 * S)], fill=(0, 0, 0, 40), width=6 * S)
    cable(d, 6, 9, 274, 17, base, stripe=stripe, seg=8)
    cable(d, 6, 19, 274, 27, stripe or base, stripe=base, seg=8)
    save(img, 280, 34, "pair_%s_untwisted.png" % name)

print("done ->", OUT)
