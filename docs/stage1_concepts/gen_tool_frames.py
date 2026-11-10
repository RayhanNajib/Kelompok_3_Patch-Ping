"""Frame animasi kerja per alat (pixel art 1:1, supersample 4x, outline 1 px NEAREST).

Satu alat = satu set frame unik di assets/sprites/workbench/tools/.
Tidak ada sprite yang dipakai dua alat, tidak ada salinan di dua direktori.

Jalankan: python docs/stage1_concepts/gen_tool_frames.py
"""
import os
from PIL import Image, ImageDraw

S = 4
ROOT = "C:/Users/WA/Documents/Patch_And_Ping_Game"
OUTT = ROOT + "/assets/sprites/workbench/tools"

OL = (24, 28, 34, 255)
CAV = (40, 44, 54, 255)
STEEL = (150, 158, 170, 255)
STEEL_HI = (214, 222, 232, 255)
STEEL_D = (96, 104, 116, 255)
BLACK = (42, 46, 54, 255)
RUBBER = (34, 38, 46, 255)
YEL = (226, 180, 44, 255)
YEL_D = (172, 128, 24, 255)
BLUE = (52, 92, 158, 255)
BLUE_D = (34, 64, 118, 255)
RED = (196, 64, 52, 255)
RED_D = (144, 42, 34, 255)
GOLD = (216, 170, 48, 255)
GOLD_HI = (250, 218, 112, 255)
GREEN = (94, 208, 120, 255)
REDLED = (226, 88, 68, 255)
LED_OFF = (58, 64, 74, 255)
PVC = (128, 136, 152, 255)
SHELL = (198, 210, 226, 255)
W8 = [(250, 232, 214, 255), (236, 108, 32, 255), (236, 246, 236, 255), (44, 116, 214, 255),
      (226, 238, 250, 255), (58, 168, 78, 255), (236, 226, 212, 255), (126, 82, 48, 255)]


def canvas(w, h):
    return Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0))


def sc(v):
    return int(round(v * S))


def rr(d, x0, y0, x1, y1, rad, fill, ol=OL, ow=1):
    d.rounded_rectangle([sc(x0), sc(y0), sc(x1), sc(y1)], radius=sc(rad),
                        fill=fill, outline=ol, width=sc(ow) if ol else 0)


def rct(d, x0, y0, x1, y1, fill):
    d.rectangle([sc(x0), sc(y0), sc(x1), sc(y1)], fill=fill)


def el(d, cx, cy, rx, ry, fill, ol=OL):
    d.ellipse([sc(cx - rx), sc(cy - ry), sc(cx + rx), sc(cy + ry)], fill=fill,
              outline=ol, width=sc(1) if ol else 0)


def li(d, p0, p1, fill, w=1):
    d.line([sc(p0[0]), sc(p0[1]), sc(p1[0]), sc(p1[1])], fill=fill, width=sc(w))


def save(im, name, w, h):
    os.makedirs(OUTT, exist_ok=True)
    out = im.resize((w, h), Image.NEAREST)
    p = f"{OUTT}/{name}.png"
    out.save(p)
    return p


def wire(d, x0, y0, x1, gap=0.9, dia=2.0):
    """kabel 8 konduktor horizontal (T568B) - tinggi total = 8*dia+gaps."""
    y = y0
    for c in W8:
        rct(d, x0, y, x1, y + dia, c)
        y += dia + gap


# ------------------------------------------------------------------ stripper
def stripper(pose):
    w, h = 240, 96
    im = canvas(w, h)
    d = ImageDraw.Draw(im)
    cy = h / 2
    gap = {"idle": 0.0, "grip": 0.0, "spin1": 2.4, "spin2": 5.0, "open": 11.0}[pose]
    ang = {"idle": 0, "grip": 0, "spin1": 45, "spin2": 135, "open": 135}[pose]
    # gagang
    rr(d, 8, cy - 11, 148, cy + 11, 5, BLACK)
    rr(d, 12, cy - 8, 144, cy - 3, 2, (58, 63, 74, 255))
    rr(d, 12, cy + 3, 144, cy + 8, 2, RUBBER)
    bright = YEL if pose != "idle" else YEL_D
    rr(d, 24, cy - 11, 96, cy + 11, 4, bright)
    for k in range(7):
        x = 30 + k * 9.5
        li(d, (x, cy - 9), (x, cy + 9), YEL_D, 1)
    # kepala: dua rahang + baut poros
    rr(d, 148, cy - 12, 236, cy - 12 + 9 - gap * 0.35, 3, STEEL)
    rr(d, 148, cy + 12 - 9 + gap * 0.35, 236, cy + 12, 3, STEEL_D)
    rr(d, 150, cy - 10, 234, cy - 4 - gap * 0.35, 2, STEEL_HI)
    el(d, 152, cy, 6, 6, (168, 176, 188, 255))
    el(d, 152, cy, 2, 2, OL)
    # kabel di mulut rahang
    wire(d, 140, cy - 8 + gap, 240, 0.7, 1.8)
    if pose == "open":
        li(d, (196, cy - 12), (196, cy + 12), (18, 20, 26, 255), 2)
    # dial pemutar + jarum
    el(d, 46, cy - 22, 9, 9, STEEL_D)
    el(d, 46, cy - 22, 6, 6, (72, 80, 92, 255))
    import math
    a = math.radians(ang)
    li(d, (46, cy - 22), (46 + 5 * math.cos(a), cy - 22 - 5 * math.sin(a)), YEL, 1)
    for k in range(12):
        aa = math.radians(k * 30)
        li(d, (46 + 8 * math.cos(aa), cy - 22 + 8 * math.sin(aa)),
           (46 + 10 * math.cos(aa), cy - 22 + 10 * math.sin(aa)), (120, 128, 140, 255), 1)
    return save(im, f"tool_stripper_{pose}", w, h)


# ------------------------------------------------------------------ flush cutter
def cutter(pose):
    w, h = 240, 96
    im = canvas(w, h)
    d = ImageDraw.Draw(im)
    cy = h / 2
    gap = {"idle": 9.0, "squeeze": 4.0, "snap": 0.0}[pose]
    # gagang dua batang
    for sgn, col in ((-1, RED), (1, RED_D)):
        y0 = cy + sgn * 13
        rr(d, 18, y0 - 6, 150, y0 + 6, 5, col)
        rr(d, 22, y0 - 4, 146, y0 + 4, 3, (232, 96, 78, 255) if sgn < 0 else (168, 52, 42, 255))
    # poros + rahang
    rr(d, 144, cy - 13, 234, cy - 13 + 8 - gap * 0.4, 3, STEEL_HI)
    rr(d, 144, cy + 13 - 8 + gap * 0.4, 234, cy + 13, 3, STEEL)
    el(d, 148, cy, 6, 6, (176, 184, 196, 255))
    el(d, 148, cy, 2, 2, OL)
    wire(d, 150, cy - 7 + gap, 232, 0.6, 1.6)
    if pose == "snap":
        li(d, (206, cy - 14), (206, cy + 14), (16, 18, 24, 255), 2)
        rr(d, 214, cy + 16, 232, cy + 22, 2, PVC)   # potongan jatuh
    return save(im, f"tool_flush_cutter_{pose}", w, h)


# ------------------------------------------------------------------ crimper
def crimper(pose):
    w, h = 240, 96
    im = canvas(w, h)
    d = ImageDraw.Draw(im)
    cy = h / 2
    drop = {"idle": 0.0, "press1": 3.0, "press2": 6.5, "lock": 9.5}[pose]
    # gagang
    rr(d, 10, cy - 12, 142, cy + 12, 6, BLACK)
    for sgn, col in ((-1, BLUE), (1, BLUE_D)):
        y0 = cy + sgn * 9
        rr(d, 22, y0 - 5, 126, y0 + 5, 4, col)
    rr(d, 126, cy - 12, 148, cy + 12, 3, (58, 64, 74, 255))
    # kepala pres
    rr(d, 146, cy - 14, 236, cy - 14 + 12 - drop, 3, STEEL)
    rr(d, 148, cy - 12, 234, max(cy - 11.5, cy - 6 - drop), 2, STEEL_HI)
    rr(d, 146, cy + 6, 236, cy + 16, 3, STEEL_D)
    # gigi ratchet
    for k in range(4):
        li(d, (156 + k * 12, cy - 2 - drop), (160 + k * 12, cy + 2 - drop), (86, 94, 106, 255), 1)
    if pose != "idle":
        rr(d, 176, cy - 4 - drop, 220, cy + 6, 3, (36, 120, 196, 255))       # badan RJ45
        rct(d, 182, cy - 2 - drop, 218, cy + 1, GOLD)                        # pin emas
    if pose == "lock":
        el(d, 166, cy + 12, 3, 3, GREEN)
    return save(im, f"tool_crimper_{pose}", w, h)


# ------------------------------------------------------------------ comb
def comb(pose):
    w, h = 160, 96
    im = canvas(w, h)
    d = ImageDraw.Draw(im)
    lean = {"idle": 0.0, "rake1": -3.0, "rake2": 3.0}[pose]
    rr(d, 8, 12, 152, 26, 4, STEEL)
    rr(d, 10, 14, 150, 20, 2, STEEL_HI)
    for k in range(7):
        x = 22 + k * 19
        li(d, (x + lean, 26), (x, 44), STEEL_D, 2)
    spread = {"idle": 0.0, "rake1": 4.0, "rake2": 9.0}[pose]
    for k, c in enumerate(W8):
        y = 52 + k * (3.4 if pose == "idle" else 4.6)
        off = 0 if k % 2 == 0 else spread
        rct(d, 16 + off, y, 146 - off, y + 3, c)
    if pose != "idle":
        li(d, (150, 50 + lean), (150, 86 + lean), (150, 200, 170, 255), 1)
    return save(im, f"tool_wire_comb_{pose}", w, h)


# ------------------------------------------------------------------ magnifier
def magnifier(pose):
    w, h = 96, 96
    im = canvas(w, h)
    d = ImageDraw.Draw(im)
    el(d, 42, 40, 30, 30, (34, 54, 78, 190), (74, 90, 116, 255))
    el(d, 42, 40, 25, 25, None if pose == "focus" else (0, 0, 0, 0), (140, 170, 200, 255))
    if pose == "focus":
        el(d, 42, 40, 8, 8, None, (232, 196, 62, 255))
        li(d, (42, 24), (42, 56), (232, 196, 62, 160), 1)
        li(d, (26, 40), (58, 40), (232, 196, 62, 160), 1)
    rr(d, 62, 62, 78, 88, 6, BLACK)
    rr(d, 64, 64, 76, 86, 4, (68, 74, 84, 255))
    li(d, (36, 32), (30, 26), (200, 224, 246, 180), 1)
    return save(im, f"tool_magnifier_{pose}", w, h)


# ------------------------------------------------------------------ lan tester
def tester(pose, remote=False):
    w, h = (96, 180) if not remote else (72, 160)
    im = canvas(w, h)
    d = ImageDraw.Draw(im)
    rr(d, 6, 6, w - 6, h - 6, 8, (188, 196, 210, 255))
    rr(d, 9, 9, w - 9, h - 9, 6, SHELL)
    # port RJ45 di atas
    rr(d, w / 2 - 12, 4, w / 2 + 12, 16, 2, STEEL_D)
    nled = 9
    y0, step = 30, 14
    for i in range(nled):
        y = y0 + i * step
        if y > h - 22:
            break
        on_green = pose == "ok"
        on_red = pose == "fail"
        scanning = isinstance(pose, int) and pose == i
        col = GREEN if (on_green or scanning) else (REDLED if on_red else LED_OFF)
        el(d, w / 2, y, 5, 5, col, OL)
        if col != LED_OFF:
            el(d, w / 2, y, 2.5, 2.5, (250, 250, 230, 255), None)
        rr(d, w / 2 + 8, y - 3, w - 12, y + 3, 2, (150, 158, 172, 255))
    # tombol ON di bawah
    rr(d, w / 2 - 14, h - 24, w / 2 + 14, h - 12, 4, RUBBER if pose == "idle" else YEL_D)
    return save(im, f"lan_{'remote' if remote else 'tester_master'}_"
                     f"{pose if isinstance(pose, int) else pose}", w, h)


# ------------------------------------------------------------------ lan switch
def switch(pose):
    w, h = 360, 170
    im = canvas(w, h)
    d = ImageDraw.Draw(im)
    rr(d, 6, 40, w - 6, 132, 8, (72, 79, 92, 255))
    rr(d, 9, 43, w - 9, 129, 6, (56, 62, 74, 255))
    for p in range(8):
        x = 22 + p * 42
        rr(d, x, 52, x + 34, 84, 3, (24, 28, 36, 255))
        for k in range(4):
            rct(d, x + 4 + k * 8, 56, x + 10 + k * 8, 60, GOLD)
        rct(d, x + 4, 66, x + 30, 70, (6, 8, 12, 255))
        if pose == "idle":
            led = LED_OFF
        elif pose == "link":
            led = GREEN
        else:
            led = GREEN if p % 2 == 0 else REDLED
        el(d, x + 8, 92, 4, 4, led, OL)
        el(d, x + 22, 92, 4, 4, GREEN if pose == "blink" and p % 2 else LED_OFF, OL)
        rct(d, x + 4, 100, x + 30, 104, (86, 94, 106, 255))
    rr(d, 6, 132, w - 6, 140, 3, (44, 49, 60, 255))
    li(d, (10, 44), (w - 10, 44), (120, 130, 146, 255), 1)
    return save(im, f"lan_switch_{pose}", w, h)


if __name__ == "__main__":
    made = []
    for p in ("idle", "grip", "spin1", "spin2", "open"):
        made.append(stripper(p))
    for p in ("idle", "squeeze", "snap"):
        made.append(cutter(p))
    for p in ("idle", "press1", "press2", "lock"):
        made.append(crimper(p))
    for p in ("idle", "rake1", "rake2"):
        made.append(comb(p))
    for p in ("idle", "focus"):
        made.append(magnifier(p))
    for i in range(9):
        made.append(tester(i))
        made.append(tester(i, remote=True))
    for p in ("ok", "fail"):
        made.append(tester(p))
        made.append(tester(p, remote=True))
    for p in ("idle", "link", "blink"):
        made.append(switch(p))
    print("EXIT 0 -", len(made), "frame ->", OUTT)
    for p in made:
        print("  ", os.path.basename(p), os.path.getsize(p), "B")
