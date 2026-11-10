"""Generator mockup layout workbench v2 (tanpa panel kanan, tanpa bar info bawah).

Hasil: docs/stage1_concepts/workbench_layout_v2.html + renders/wb_v2_full.png + tiles.
Jalankan: python docs/stage1_concepts/gen_wb_layout_v2.py
"""
import os, re, subprocess
from PIL import Image 

ROOT = "C:/Users/WA/Documents/Patch_And_Ping_Game"
OUTD = ROOT + "/docs/stage1_concepts"
RD = OUTD + "/renders"
os.makedirs(RD, exist_ok=True)
W, H, SEC = 1440, 810, 5

T568B = ["#F0E2D2", "#EC6C20", "#ECF6EC", "#2C74D6", "#E2EEFA", "#3AA84E", "#ECE2D4", "#7E5230"]

CSS = """
:root{--ink:#e9eef5;--dim:#93a1b3;--line:#2a3444;--bg:#0c1119;--card:#131b26;--acc:#f2a541;--ok:#5fd08a;--bad:#e2604f}
*{box-sizing:border-box;margin:0;padding:0}
body{background:var(--bg);color:var(--ink);font-family:"Segoe UI",Arial,sans-serif}
.bay{width:1440px;height:810px;position:relative;overflow:hidden;background:#0f1620;border-bottom:6px solid #000}
.tag{position:absolute;left:16px;top:12px;z-index:60;background:#000d;border-left:3px solid var(--acc);padding:7px 12px;font-size:15px;max-width:520px}
.tag b{color:var(--acc)}
.note{position:absolute;left:16px;bottom:12px;z-index:60;background:#000d;border-left:3px solid var(--ok);padding:8px 12px;font-size:13px;max-width:640px;line-height:1.45;color:#cbd6e4}
.note.bad{border-left-color:var(--bad)}
.top{position:absolute;left:0;top:0;right:0;height:54px;background:#111a25;border-bottom:2px solid #24303f;display:flex;align-items:center;gap:10px;padding:0 16px;font-size:14px;z-index:20}
.top .ttl{font-weight:600;letter-spacing:.5px}
.tabs{margin-left:auto;display:flex;gap:6px}
.tab{border:1px solid #2f3d4d;padding:4px 10px;border-radius:3px;color:#c3cfdd;font-size:13px}
.tab.act{border-color:var(--acc);color:var(--acc)}
.chip{border:1px solid #2f3d4d;padding:3px 9px;border-radius:3px;color:#c3cfdd;font-size:12px}
.chip.on{border-color:var(--acc);color:var(--acc)}
.ws{position:absolute;left:0;top:54px;right:0;bottom:0;overflow:hidden}
.ws.rail{left:96px}
.mat{position:absolute;inset:0;background:
 repeating-linear-gradient(0deg,#1d2836 0 1px,transparent 1px 26px),
 repeating-linear-gradient(90deg,#1d2836 0 1px,transparent 1px 26px),
 linear-gradient(#16202b,#0f1720)}
.mat::after{content:"";position:absolute;inset:10px;border:1px solid #26313f;border-radius:10px}
.cable{position:absolute;border:2px solid #6a7484;border-radius:8px;overflow:hidden;box-shadow:0 8px 20px #0008}
.cable i{display:block;height:9px}
.jack{position:absolute;background:linear-gradient(#3a4655,#242e3a);border:1px solid #46566a;border-radius:3px}
.cut{position:absolute;width:2px;background:repeating-linear-gradient(0deg,#e2604f 0 8px,transparent 8px 14px)}
.pill{position:absolute;background:#000e;border:1px solid #3a4a5e;border-radius:14px;padding:6px 14px;font-size:14px;color:#ffe6a8}
.pill::after{content:"";position:absolute;left:22px;top:100%;width:1px;height:22px;background:#3a4a5e}
.slot{position:absolute;width:92px;height:70px;border:1px dashed #3a4a5e;border-radius:8px;background:#0d141d99;display:flex;align-items:flex-end;justify-content:center;font-size:11px;color:#8fa0b5;padding-bottom:3px}
.tool{position:absolute;border-radius:4px;box-shadow:0 6px 14px #0007}
.grip{background:repeating-linear-gradient(45deg,#e2b42c 0 5px,#c79a20 5px 10px);border:1px solid #8a6c14}
.lens{position:absolute;border:2px solid #4a5b73;border-radius:50%;background:radial-gradient(circle at 35% 30%,#22364e,#0d1622);box-shadow:0 10px 30px #000a}
.radial{position:absolute;border:1px dashed #46566a;border-radius:50%}
.it{position:absolute;width:78px;height:66px;border:1px solid #3a4a5e;border-radius:10px;background:#131b26f5;display:flex;align-items:center;justify-content:center;font-size:12px;color:#cdd8e6;text-align:center;box-shadow:0 6px 16px #0008}
.foot{position:absolute;right:16px;bottom:10px;z-index:60;font-size:12px;color:#7f8ea3;border:1px solid #2a3444;padding:4px 10px;border-radius:3px}
.notes li{margin-bottom:10px;line-height:1.55}
.drawer{position:absolute;background:#131b26f2;border:2px solid var(--acc);border-radius:10px;padding:12px;box-shadow:0 18px 40px #000c}
.dgr{position:absolute;left:0;right:0;bottom:0;height:12px;background:repeating-linear-gradient(90deg,#2a3444 0 10px,#1a2330 10px 20px)}
.rail{position:absolute;left:0;top:54px;bottom:0;width:96px;background:#111a25;border-right:2px solid #24303f;display:flex;flex-direction:column;align-items:center;gap:10px;padding:10px 0;z-index:25}
table{border-collapse:collapse;font-size:14px;margin-top:14px}
th,td{border:1px solid var(--line);padding:7px 10px;text-align:left}
th{background:#16202b;color:var(--acc)}
td.b{color:var(--ok)}td.r{color:var(--bad)}
"""


def cable(x, y, w=560, stripes=8, solid=False):
    rows = "".join(f'<i style="background:{c}"></i>' for c in T568B) if not solid else "".join(
        f'<i style="background:{T568B[i] if i % 2 == 0 else T568B[i]};opacity:.85"></i>' for i in range(stripes))
    return f'<div class="cable" style="left:{x}px;top:{y}px;width:{w}px">{rows}</div>'


def strip(tabs=1, chips="", title="TAHAP 1: KUPAS & URAI", extra=""):
    tb = "".join(f'<div class="tab{" act" if i == tabs else ""}">{i}</div>' for i in range(1, 6))
    return (f'<div class="top"><div class="ttl">{title}</div>{extra}'
            f'<div style="margin-left:auto;display:flex;gap:6px">{chips}</div><div class="chip" style="border:none;color:#7f8ea3">TAHAP</div><div class="tabs">{tb}</div></div>')


def slot_row(items, x0, y0, dx=104):
    return "".join(f'<div class="slot" style="left:{x0 + i * dx}px;top:{y0}px">{t}</div>' for i, t in enumerate(items))


# ---------------------------------------------------------------- Konsep 1
def konsep1():
    s = [strip(1, '<div class="chip on">Kupas 24.0 mm</div><div class="chip">Pisau 0.60 mm</div>'
                    '<div class="chip">Urai 4/4</div>')]
    s.append('<div class="ws"><div class="mat"></div>')
    s.append(cable(360, 330))
    s.append('<div class="cut" style="left:800px;top:300px;height:120px"></div>')
    s.append('<div class="jack" style="left:300px;top:322px;width:64px;height:82px"></div>')
    s.append('<div class="pill" style="left:716px;top:262px">Tahan stripper di rak &middot; putar x2</div>')
    s.append('<div class="tool grip" style="left:760px;top:452px;width:150px;height:26px"></div>')
    s.append(slot_row(["1", "2", "3", "4"], 40, 646))
    for i in range(3):
        s.append(f'<div style="position:absolute;left:{44 + i * 26}px;top:592px;width:14px;height:14px;border-radius:50%;'
                 f'border:2px solid {"#f2a541" if i < 2 else "#3a4a5e"};background:{"#f2a541" if i < 2 else "none"}"></div>')
    s.append('</div>')
    s.append('<div class="tag"><b>KONSEP 1</b> &middot; KANVAS PENUH + CHIP KONTEKSTUAL<br>'
             '<span style="font-size:13px;color:#b9c6d6">Panel kanan &amp; bar bawah dihapus &middot; status jadi chip 1 baris di strip atas</span></div>')
    s.append('<div class="note">Info pindah ke 3 tempat: tab tahap (navigasi), chip status (atas, 3 chip), '
             'chip kontekstual menempel objek. Rak alat mengambang kiri-bawah + 3 titik progres. '
             'Kanvas dapat +1060 px lebar yang dulu dipakai panel kanan.</div>')
    return "".join(s)


# ---------------------------------------------------------------- Konsep 2
def konsep2():
    s = [strip(1, '<div class="chip on">Kupas 24.0 mm</div><div class="chip">Pisau 0.60 mm</div>'
                    '<div class="chip">Urai 4/4</div><div class="chip">Lurus: belum</div>')]
    s.append('<div class="ws"><div class="mat"></div>')
    s.append(cable(300, 300, 620))
    s.append('<div class="cut" style="left:790px;top:270px;height:120px"></div>')
    s.append('<div class="radial" style="left:570px;top:250px;width:340px;height:340px"></div>')
    pos = [(701, 208), (852, 392), (760, 546), (596, 546), (452, 392)]
    for (x, y), t in zip(pos, ["STRIPPER", "FLUSH", "KRIMPER", "SISIR", "LUP"]):
        s.append(f'<div class="it" style="left:{x}px;top:{y}px">{t}</div>')
    s.append('<div class="pill" style="left:614px;top:604px;border-radius:10px">1 alat aktif</div>')
    s.append('<div class="tool grip" style="left:250px;top:452px;width:130px;height:24px"></div>')
    s.append('</div>')
    s.append('<div class="tag"><b>KONSEP 2</b> &middot; RODA ALAT (RADIAL)<br>'
             '<span style="font-size:13px;color:#b9c6d6">Tanpa rak &middot; tanpa panel kanan &middot; tanpa bar bawah</span></div>')
    s.append('<div class="note">Alat datang ke kursor (roda radial), bukan pemain ke rak. Semua angka di 4 chip atas. '
             'Risiko: kurang cocok untuk pemain yang ingin lihat semua alat sekaligus &rarr; sediakan tombol "paku rak".</div>')
    return "".join(s)


# ---------------------------------------------------------------- Konsep 3
def konsep3():
    s = [strip(1, '<div class="chip on">Kupas 24.0 mm</div><div class="chip">Urai 4/4</div>',
               extra='<div class="chip" style="border-color:#f2a541;color:#f2a541">? SOP</div>')]
    s.append('<div class="ws"><div class="mat"></div>')
    s.append(cable(320, 320))
    s.append('<div class="cut" style="left:760px;top:290px;height:120px"></div>')
    s.append('<div class="lens" style="left:60px;top:96px;width:210px;height:170px"></div>')
    s.append('<div style="position:absolute;left:78px;top:112px;font-size:13px;color:#cbd6e4">LUP 4x &middot; geser bebas</div>')
    s.append('<div class="dgr"></div>')
    s.append('<div class="drawer" style="left:930px;top:496px;width:430px;height:196px">'
             '<div style="font-size:13px;color:#f2a541;letter-spacing:1px">LACI ALAT (tarik dari tepi bawah)</div>'
             + slot_row(["1", "2", "3", "4"], 12, 46, 104) + '</div>')
    s.append('</div>')
    s.append('<div class="tag"><b>KONSEP 3</b> &middot; LACI TARIK + LUP MENGAMBANG<br>'
             '<span style="font-size:13px;color:#b9c6d6">Rak permanen dihapus &middot; SOP jadi overlay dipanggil</span></div>')
    s.append('<div class="note">Layar kosong sampai alat dipanggil: laci muncul saat tepi bawah disentuh/di-hover. '
             'LUP jadi jendela yang bisa digeser ke mana saja. SOP tidak permanen &mdash; tekan ? baru muncul.</div>')
    return "".join(s)


# ---------------------------------------------------------------- Konsep 4
def konsep4():
    s = [strip(1, '<div class="chip on">Urai 4/4</div><div class="chip">Skor 100%</div>',
               extra='<div class="chip" style="border-color:#f2a541;color:#f2a541">? SOP</div>')]
    s.append('<div class="rail">'
             '<div class="slot" style="position:static;width:74px;height:64px">1</div>'
             '<div class="slot" style="position:static;width:74px;height:64px">2</div>'
             '<div class="slot" style="position:static;width:74px;height:64px">3</div>'
             '<div class="slot" style="position:static;width:74px;height:64px">4</div></div>')
    s.append('<div class="ws rail"><div class="mat"></div>')
    s.append(cable(320, 320, 700))
    s.append('<div class="cut" style="left:820px;top:290px;height:120px"></div>')
    s.append('<div class="pill" style="left:756px;top:252px">Putar x2 lalu seret kanan</div>')
    s.append('<div class="tool grip" style="left:300px;top:452px;width:150px;height:26px"></div>')
    s.append('<div style="position:absolute;left:24px;top:560px;display:flex;flex-direction:column;gap:6px">'
             '<div class="chip">Kupas 24.0</div><div class="chip">Pisau 0.60</div></div>')
    s.append('</div>')
    s.append('<div class="tag"><b>KONSEP 4</b> &middot; RAIL KIRI + CHIP KONTEKSTUAL<br>'
             '<span style="font-size:13px;color:#b9c6d6">Info pindah ke kiri (bukan kanan) &middot; tetap 1 baris</span></div>')
    s.append('<div class="note">Pemain kidal/mouse kanan tetap punya ruang kerja penuh: 4 alat digantung vertikal di rail 96 px, '
             'kolom ini menggantikan panel kanan 340 px. Angka kritis saja (2 chip), sisanya di hover.</div>')
    return "".join(s)


# ---------------------------------------------------------------- Bandingkan
def banding():
    rows = [
        ("Konsep", "Info status", "Rak alat", "Dinding teks", "Risiko"),
        ("1 Kanvas penuh + chip", "chip strip atas", "mengambang kiri-bawah", "0", "status mudah terlewat"),
        ("2 Roda radial", "4 chip atas", "roda di kursor", "0", "butuh hafal posisi alat"),
        ("3 Laci tarik", "2 chip + overlay ?", "laci tepi bawah", "0", "alat kurang terlihat"),
        ("4 Rail kiri", "chip dalam rail", "rail vertikal kiri", "0", "kanvas bergeser 96 px"),
    ]
    tr = ""
    for i, r in enumerate(rows):
        cells = "".join(f'<t{"h" if i == 0 else "d"} class="{"b" if (i and j == 3) else ("r" if (i and j == 4 and i > 1) else "")}">{c}</td>'.replace("<td", "<th" if i == 0 else "<td").replace("</td>", "</th>" if i == 0 else "</td>") for j, c in enumerate(r))
        tr += f"<tr>{cells}</tr>"
    bugs = ["panel kanan 340 px = dinding teks (SOP 4 baris + telemetri 7 baris)",
            "bar bawah 158 px mencuri tinggi kanvas (layout lama 428 px saja)",
            "label tahap 5 terukur overflow (avail=1) karena container tersembunyi",
            "teks baked di tekstur mat (bahasa Inggris) &mdash; sudah dihapus",
            "cache .godot/imported membuat sprite baru tak tampil sebelum --import"]
    s = ['<div class="tag"><b>BANDINGKAN 4 ARAH &middot; SEMUA TANPA PANEL KANAN &amp; TANPA BAR INFO BAWAH</b></div>',
         '<div style="position:absolute;left:16px;top:76px;right:16px">'
         f'<table>{tr}</table>',
         '<div style="margin-top:22px;font-size:15px;color:#f2a541">BUG/KELEGAHAN YANG DIBUNUH DI SEMUA KONSEP</div>',
         '<ul style="margin-top:8px;font-size:14px;line-height:1.7;color:#cbd6e4;padding-left:20px">']
    s += [f"<li>{b}</li>" for b in bugs]
    s.append('</ul><div style="margin-top:18px;font-size:14px;color:#93a1b3">'
             'Zona tetap (4 konsep): 0&ndash;54 px strip navigasi+status &middot; 54&ndash;810 arena kerja '
             '&middot; interaksi tetap simulasi tangan (putar, usap, seret) &middot; tanpa tombol otomasi.</div></div>')
    return "".join(s)


def catatan(notes):
    items = "".join(f"<li><b style='color:#f2a541'>{n[0]}</b> &mdash; {n[1]}</li>" for n in notes)
    return ('<div class="tag"><b>CATATAN PER KONSEP &amp; ATURAN ZONA</b></div>'
            '<div style="position:absolute;left:16px;top:76px;right:16px">'
            f'<ul class="notes" style="font-size:15px;color:#cbd6e4;padding-left:20px">{items}</ul>'
            '<div style="margin-top:14px;font-size:15px;color:#f2a541">ATURAN ZONA (berlaku untuk keempat konsep)</div>'
            '<ul class="notes" style="margin-top:8px;font-size:15px;color:#cbd6e4;padding-left:20px">'
            '<li><b>0&ndash;54 px</b> strip atas: judul tahap + 5 tab navigasi + chip status 1 baris (maks 4 chip, 12 px).</li>'
            '<li><b>54&ndash;810 px</b> arena kerja: mat ESD full-bleed, tanpa panel kanan, tanpa bar informasi bawah.</li>'
            '<li>Interaksi tetap <b>simulasi tangan</b>: putar stripper, usap lilitan, seret alat &mdash; tanpa tombol otomasi.</li>'
            '<li>Teks hanya 2 jenis: chip status (angka) dan chip kontekstual (perintah 1 baris, menempel objek).</li>'
            '<li>Semua 5 tahap memakai kerangka yang sama; yang berubah hanya isi arena.</li>'
            '</ul></div>')


SECTIONS, NAMES, NOTES = [banding()], ["0_bandingkan"], []
for body, nm, title in ((konsep1(), "1_kanvas_penuh_chip", "KONSEP 1"),
                        (konsep2(), "2_roda_radial", "KONSEP 2"),
                        (konsep3(), "3_laci_tarik", "KONSEP 3"),
                        (konsep4(), "4_rail_kiri", "KONSEP 4")):
    m = re.search(r'<div class="note[^"]*">(.*?)</div>', body, re.S)
    if m:
        NOTES.append((title, re.sub(r"\s+", " ", m.group(1)).strip()))
        body = body.replace(m.group(0), "")
    body += '<div class="foot">MOCKUP 1440x810 &middot; bukan screenshot game</div>'
    SECTIONS.append(body)
    NAMES.append(nm)
SEC = len(SECTIONS)
SECTIONS.append(catatan(NOTES))
NAMES.append("5_catatan_zona")
SEC = len(SECTIONS)

html = ['<!DOCTYPE html><html lang="id"><head><meta charset="utf-8"><title>Patch and Ping - Layout Workbench v2</title>',
        f"<style>{CSS}</style></head><body>"]
for sec in SECTIONS:
    html.append(f'<div class="bay">{sec}</div>')
html.append("</body></html>")
hp = OUTD + "/workbench_layout_v2.html"
open(hp, "w", encoding="utf-8").write("\n".join(html))
print("html:", os.path.getsize(hp), "bytes,", SEC, "sections")

EDGE = next((p for p in ("C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
                         "C:/Program Files/Microsoft/Edge/Application/msedge.exe",
                         "C:/Program Files/Google/Chrome/Application/chrome.exe",
                         "C:/Program Files (x86)/Google/Chrome/Application/chrome.exe") if os.path.exists(p)), None)
print("edge:", EDGE)
full = RD + "/wb_v2_full.png"
subprocess.run([EDGE, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--no-first-run",
                f"--user-data-dir={os.environ.get('TMPDIR', '')}/edgeprof_wbv2_{os.getpid()}",
                "--virtual-time-budget=4000", f"--window-size={W},{H * SEC}", f"--screenshot={full}",
                "file:///" + hp.replace("\\", "/")], check=False)
im = Image.open(full).convert("RGB")
print("rendered:", im.size)
for i, nm in enumerate(NAMES):
    t = im.crop((0, i * H, W, (i + 1) * H))
    p = f"{RD}/wb_v2_{nm}.png"
    t.save(p)
    print(" tile:", p, t.size, os.path.getsize(p) // 1024, "KB")
