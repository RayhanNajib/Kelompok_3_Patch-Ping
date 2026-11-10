# Potong full-page concept render jadi 6 tile + susun board audit.
import os, glob
from PIL import Image, ImageDraw, ImageFont

BASE = r"C:\Users\WA\Documents\Patch_And_Ping_Game\docs\stage1_concepts"
REND = os.path.join(BASE, "renders")
os.makedirs(REND, exist_ok=True)

WS = os.environ.get("BH_AGENT_WORKSPACE", ".")
cand = [os.path.join(BASE, "renders", "full_page.png"), os.path.join(WS, "stage1_concepts_full.png")]
cand += glob.glob(os.path.join(WS, "*full*.png"))
src = next((p for p in cand if os.path.exists(p)), None)
assert src, "full page render not found"
im = Image.open(src).convert("RGB")
print("full", src, im.size)

TILE_W, TILE_H = 1440, 810
names = ["A_panel_bench", "B_zoom_workbench", "C_rail_instruksi",
         "D_meja_bebas", "E_zen_minimal", "F_slot_terkunci"]
n = min(len(names), im.height // TILE_H)
tiles = []
for i in range(n):
    t = im.crop((0, i * TILE_H, TILE_W, (i + 1) * TILE_H))
    t.save(os.path.join(REND, f"konsep_{names[i]}.png"))
    tiles.append(t)
print("tiles", n)

# lembar gaya sprite = tile terakhir (bagian ke-7 bila ada), ambil irisan berikutnya
for j in range(n, im.height // TILE_H):
    t = im.crop((0, j * TILE_H, TILE_W, (j + 1) * TILE_H))
    t.save(os.path.join(REND, "gaya_sprite.png"))
    print("sprite sheet saved")

def font(sz, bold=True):
    for p in ([r"C:\Windows\Fonts\segoeuib.ttf"] if bold else []) + \
             [r"C:\Windows\Fonts\segoeui.ttf", r"C:\Windows\Fonts\arialbd.ttf"]:
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, sz)
            except Exception:
                pass
    return ImageFont.load_default()

F_T = font(58); F_S = font(28, False); F_L = font(34)
M, G, HEAD = 40, 24, 140
cols = 2
rows = (len(tiles) + cols - 1) // cols
W = M * 2 + TILE_W * cols + G * (cols - 1)
H = HEAD + M + TILE_H * rows + G * (rows - 1) + M
board = Image.new("RGB", (W, H), (11, 15, 22))
d = ImageDraw.Draw(board)
d.text((M, 34), "PATCH & PING - ROMBAK TAHAP 1", font=F_T, fill=(242, 165, 65))
d.text((M, 104), "Enam kandidat layout + logika/mekanik (A-F) dari referensi game. Mockup, belum diimplementasikan. Pilih satu untuk diwujudkan di Godot.",
       font=F_S, fill=(147, 161, 179))
lbl = ["A", "B", "C", "D", "E", "F"]
for i, t in enumerate(tiles):
    x = M + (i % cols) * (TILE_W + G)
    y = HEAD + M + (i // cols) * (TILE_H + G)
    board.paste(t, (x, y))
    d.rectangle([x - 2, y - 2, x + TILE_W + 1, y + TILE_H + 1], outline=(42, 52, 68), width=2)
    d.text((x + 14, y + 54), lbl[i], font=F_L, fill=(242, 165, 65))
board.save(os.path.join(BASE, "board_tahap1_6_konsep.png"))
small = board.resize((2200, int(H * 2200 / W)), Image.LANCZOS)
small.save(os.path.join(BASE, "board_tahap1_6_konsep_2200.png"))
print("board", board.size, "->", os.path.join(BASE, "board_tahap1_6_konsep.png"))
