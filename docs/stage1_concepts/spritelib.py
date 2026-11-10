# Helper bersama untuk sprite 1:1 Patch & Ping (supersample 4x, outline 1 px NEAREST downscale).
# Dipakai gen_tools_real.py / gen_cable_real.py / gen_net_real.py.
import math
import os
from PIL import Image, ImageDraw

S = 4
ROOT = r"C:/Users/WA/Documents/Patch_and_Ping_Game"
OUTW = ROOT + "/assets/sprites/workbench"
OUT1 = ROOT + "/assets/sprites/workbench/stage1"

OL = (24, 28, 34, 255)
CAV = (40, 44, 54, 255)
CAV_D = (26, 30, 38, 255)
STEEL = (150, 158, 170, 255)
STEEL_HI = (214, 222, 232, 255)
STEEL_D = (96, 104, 116, 255)
BLACK = (42, 46, 54, 255)
BLACK_L = (68, 74, 84, 255)
RUBBER = (34, 38, 46, 255)
YEL = (226, 180, 44, 255)
YEL_D = (172, 128, 24, 255)
BLUE = (52, 92, 158, 255)
BLUE_D = (34, 64, 118, 255)
RED = (196, 64, 52, 255)
RED_D = (144, 42, 34, 255)
GOLD = (216, 170, 48, 255)
GOLD_HI = (250, 218, 112, 255)
PVC = (128, 136, 152, 255)
PVC_D = (96, 104, 120, 255)
SHELL = (198, 210, 226, 255)
GREEN = (94, 208, 120, 255)
REDLED = (226, 88, 68, 255)
BODY_Y = (232, 196, 62, 255)

# T568B: pasangan (putih-bergaris, warna penuh) untuk kabel batch B
T568B = [("putih-oranye", (240, 226, 210, 255), (236, 108, 32, 255)),
         ("putih-hijau", (236, 246, 236, 255), (58, 168, 78, 255)),
         ("putih-biru", (226, 238, 250, 255), (44, 116, 214, 255)),
         ("putih-coklat", (236, 226, 212, 255), (126, 82, 48, 255))]
W8 = [(250, 232, 214, 255), (236, 108, 32, 255), (236, 246, 236, 255), (44, 116, 214, 255),
      (226, 238, 250, 255), (58, 168, 78, 255), (236, 226, 212, 255), (126, 82, 48, 255)]


def mix(p0, p1, t):
    return (p0[0] + (p1[0] - p0[0]) * t, p0[1] + (p1[1] - p0[1]) * t)


def hi_of(c, k=0.30):
    return tuple(min(255, int(v + (255 - v) * k)) for v in c[:3]) + (255,)


def lo_of(c, k=0.30):
    return tuple(max(0, int(v * (1 - k))) for v in c[:3]) + (255,)


def thick_seg(d, p0, p1, wid, fill, outline=OL, width=1):
    """Batang berarah (gagang menyilang) sebagai poligon lebar `wid`."""
    dx, dy = p1[0] - p0[0], p1[1] - p0[1]
    L = math.hypot(dx, dy) or 1.0
    nx, ny = -dy / L * wid / 2.0, dx / L * wid / 2.0
    poly(d, [(p0[0] + nx, p0[1] + ny), (p1[0] + nx, p1[1] + ny),
             (p1[0] - nx, p1[1] - ny), (p0[0] - nx, p0[1] - ny)], fill, outline, width)


def grip_pad(d, p0, p1, wid, base, dk, n=6):
    """Gagang karet: batang + rusuk jari + garis highlight."""
    thick_seg(d, p0, p1, wid, base)
    dx, dy = p1[0] - p0[0], p1[1] - p0[1]
    L = math.hypot(dx, dy) or 1.0
    nx, ny = -dy / L, dx / L
    a, b = mix(p0, p1, 0.30), mix(p0, p1, 0.92)
    line(d, (a[0] - nx * wid * 0.28, a[1] - ny * wid * 0.28),
         (b[0] - nx * wid * 0.28, b[1] - ny * wid * 0.28), hi_of(base))
    for i in range(1, n):
        c = mix(p0, p1, i / float(n))
        line(d, (c[0] - nx * wid * 0.34, c[1] - ny * wid * 0.34),
             (c[0] + nx * wid * 0.34, c[1] + ny * wid * 0.34), dk)


def wire(d, x0, x1, cy, r, fill, stripe=None, pitch=4.0):
    """Satu konduktor terisolasi mendatar (Ø ~0,95 mm), opsional garis spiral putih."""
    cyl_h(d, x0, x1, cy - r, cy + r, fill, 0.40, 0.34)
    if stripe:
        x = x0 + 1
        while x < x1 - 2:
            line(d, (x, cy - r * 0.25), (x + pitch * 0.5, cy + r * 0.25), stripe, 1)
            x += pitch


def canvas(w, h):
    img = Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0))
    return img, ImageDraw.Draw(img)


def layer(w, h):
    im = Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def save(img, w, h, name, outdir=OUTW, quiet=True):
    img.resize((w, h), Image.NEAREST).save(os.path.join(outdir, name))
    if not quiet:
        print(name)


def px(v):
    return v * S


def rect(d, box, fill, outline=None, width=1):
    d.rectangle([px(v) for v in box], fill=fill, outline=outline, width=width * S)


def rrect(d, box, r, fill, outline=OL, width=1):
    x0, y0, x1, y1 = [px(v) for v in box]
    d.rounded_rectangle([x0, y0, x1, y1], radius=r * S, fill=fill,
                        outline=outline, width=width * S)


def poly(d, pts, fill, outline=OL, width=1):
    q = [(t[0] * S, t[1] * S) for t in pts]
    d.polygon(q, fill=fill, outline=outline, width=width * S)


def line(d, p0, p1, fill, width=1):
    d.line([(p0[0] * S, p0[1] * S), (p1[0] * S, p1[1] * S)], fill=fill, width=width * S)


def ell(d, cx, cy, rx, ry, fill, outline=OL, width=1):
    d.ellipse([px(cx - rx), px(cy - ry), px(cx + rx), px(cy + ry)], fill=fill,
              outline=outline, width=width * S)


def cyl_h(d, x0, x1, y0, y1, base, hi=0.34, lo=0.30, orient="h"):
    """Silinder mendatar vertikal: bodi + highlight atas + bayangan bawah + outline."""
    rect(d, (x0, y0, x1, y1), base, OL)
    h = y1 - y0
    rect(d, (x0 + 1, y0 + 1, x1 - 1, y0 + max(1, h * 0.30)), tuple(min(255, int(c + (255 - c) * hi)) for c in base[:3]) + (255,))
    rect(d, (x0 + 1, y1 - max(1, h * 0.30), x1 - 1, y1 - 1), tuple(max(0, int(c * (1 - lo))) for c in base[:3]) + (255,))


def shadow(d, x0, x1, y, a=70, t=3):
    rect(d, (x0, y, x1, y + t), (0, 0, 0, a))


def stripe_bands(d, x0, y0, x1, height, base, stripe, seg=6, inset=0.28):
    """Pita miring = garis pembalut/print pada isolasi atau jaket."""
    x = x0 + 2
    while x < x1 - 3:
        w = min(seg, x1 - 3 - x)
        poly(d, [(x, y0 + height * inset), (x + w, y0 + height * (inset - 0.18)),
                 (x + w, y0 + height * (1 - inset + 0.18)), (x, y0 + height * (1 - inset))],
             stripe, outline=None, width=0)
        x += seg
