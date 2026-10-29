#!/usr/bin/env python3
"""
Generator Aset Antarmuka & Menu Utama (Homescreen)
Proyek: Patch & Ping: LAN Operations (Godot 4.7)
Format: PNG RGBA 1280x720 & UI Sprites
Zero Emoji Compliance
"""

import os
import shutil
import math
from PIL import Image, ImageDraw, ImageFont, ImageFilter

def create_menu_background(width=1280, height=720) -> Image.Image:
    img = Image.new("RGBA", (width, height), (13, 17, 23, 255))
    draw = ImageDraw.Draw(img)

    # 1. Gradient Dinding Ruang Server / Lab Komputer
    for y in range(0, 440):
        t = y / 440.0
        r = int(10 + t * 8)
        g = int(14 + t * 12)
        b = int(22 + t * 18)
        draw.line([(0, y), (width, y)], fill=(r, g, b, 255))

    # Grid ubin dinding teknis di latar belakang
    for x in range(0, width, 64):
        draw.line([(x, 0), (x, 440)], fill=(20, 28, 40, 60), width=1)
    for y in range(0, 440, 64):
        draw.line([(0, y), (width, y)], fill=(20, 28, 40, 60), width=1)

    # 2. Lampu Flouresen Atas
    draw.rectangle([340, 0, 940, 14], fill=(220, 235, 245, 255))
    draw.rectangle([360, 14, 920, 18], fill=(100, 180, 240, 180))

    # 3. Server Rack 42U di Kiri Latar Belakang (X: 40 s.d. 280, Y: 40 s.d. 440)
    rack_left, rack_top, rack_w, rack_h = 40, 40, 230, 400
    draw.rectangle([rack_left, rack_top, rack_left + rack_w, rack_top + rack_h], fill=(16, 20, 28, 255), outline=(40, 50, 70, 255), width=2)
    # Rak rails & mount units (U)
    for u in range(12):
        uy = rack_top + 16 + u * 32
        draw.rectangle([rack_left + 8, uy, rack_left + rack_w - 8, uy + 26], fill=(22, 28, 38, 255), outline=(32, 42, 56, 255), width=1)
        # Baut rak
        draw.ellipse([rack_left + 12, uy + 10, rack_left + 16, uy + 14], fill=(70, 80, 95, 255))
        draw.ellipse([rack_left + rack_w - 16, uy + 10, rack_left + rack_w - 12, uy + 14], fill=(70, 80, 95, 255))
        # Status LEDs pada patch panel dan switch
        for led_i in range(14):
            lx = rack_left + 26 + led_i * 13
            ly = uy + 8
            # Variasi warna LED: Hijau aktif, Amber berkedip, Cyan uplink
            if (u + led_i) % 5 == 0:
                led_col = (0, 229, 255, 255) # Cyan
            elif (u + led_i) % 3 == 0:
                led_col = (255, 179, 0, 255) # Amber
            elif (u * 2 + led_i) % 7 == 0:
                led_col = (40, 50, 60, 255)  # Off
            else:
                led_col = (0, 230, 118, 255) # Hijau
            draw.rectangle([lx, ly, lx + 5, ly + 4], fill=led_col)
            # Port RJ-45 kecil
            draw.rectangle([lx, ly + 7, lx + 7, ly + 14], fill=(10, 12, 16, 255))

    # Papan pengumuman / Diagram Pinout UTP di Kanan Latar Belakang (X: 1000 s.d. 1240, Y: 60 s.d. 340)
    board_x, board_y, board_w, board_h = 1000, 60, 240, 270
    draw.rectangle([board_x, board_y, board_x + board_w, board_y + board_h], fill=(30, 36, 46, 255), outline=(80, 95, 120, 255), width=3)
    draw.rectangle([board_x + 10, board_y + 10, board_x + board_w - 10, board_y + board_h - 10], fill=(22, 28, 38, 255))
    # Judul diagram kecil
    try:
        font_sm = ImageFont.truetype("C:/Windows/Fonts/consolab.ttf", 12)
        font_xs = ImageFont.truetype("C:/Windows/Fonts/consola.ttf", 10)
    except:
        font_sm = ImageFont.load_default()
        font_xs = font_sm

    draw.text((board_x + 20, board_y + 16), "STANDAR TIA/EIA-568", fill=(0, 229, 255, 255), font=font_sm)
    draw.line([(board_x + 20, board_y + 32), (board_x + board_w - 20, board_y + 32)], fill=(0, 229, 255, 120), width=1)
    draw.text((board_x + 20, board_y + 40), "T568A: W-G, G, W-O, BL", fill=(200, 220, 240, 255), font=font_xs)
    draw.text((board_x + 20, board_y + 56), "       W-BL, O, W-BR, BR", fill=(200, 220, 240, 255), font=font_xs)
    draw.text((board_x + 20, board_y + 78), "T568B: W-O, O, W-G, BL", fill=(255, 180, 0, 255), font=font_xs)
    draw.text((board_x + 20, board_y + 94), "       W-BL, G, W-BR, BR", fill=(255, 180, 0, 255), font=font_xs)

    # Mini sketsa kabel UTP pada papan
    wire_sample_colors = [
        (230, 245, 230), (46, 125, 50), (255, 235, 220), (21, 101, 192),
        (225, 240, 255), (239, 108, 0), (245, 235, 230), (109, 76, 65)
    ]
    for idx, c in enumerate(wire_sample_colors):
        wx = board_x + 24 + idx * 24
        draw.rectangle([wx, board_y + 120, wx + 14, board_y + 160], fill=c, outline=(0, 0, 0, 200), width=1)
        draw.text((wx + 2, board_y + 164), str(idx + 1), fill=(160, 180, 200, 255), font=font_xs)

    draw.text((board_x + 20, board_y + 185), "STRAIGHT: A-to-A / B-to-B", fill=(0, 230, 118, 255), font=font_xs)
    draw.text((board_x + 20, board_y + 202), "CROSSOVER: A-to-B (Auto-MDIX)", fill=(255, 110, 64, 255), font=font_xs)
    draw.text((board_x + 20, board_y + 225), "STATUS: LAB READY 2026", fill=(0, 229, 255, 200), font=font_xs)

    # 4. Kabel Tray di Atas (Gantungan Kabel Jaringan)
    draw.rectangle([0, 20, width, 32], fill=(26, 32, 42, 255), outline=(45, 55, 70, 255), width=1)
    for bx in range(10, width, 40):
        # Bundel kabel UTP biru & kuning
        draw.line([(bx, 22), (bx + 30, 25)], fill=(30, 136, 229, 255), width=3)
        draw.line([(bx + 5, 26), (bx + 35, 28)], fill=(253, 216, 53, 255), width=2)
        draw.line([(bx + 2, 28), (bx + 32, 30)], fill=(76, 175, 80, 255), width=2)

    # 5. Monitor CRT / Terminal NOC di Tengah Latar Belakang (X: 380 s.d. 900, Y: 110 s.d. 440)
    mon_x, mon_y, mon_w, mon_h = 390, 110, 500, 310
    # Bingkai luar CRT
    draw.rounded_rectangle([mon_x, mon_y, mon_x + mon_w, mon_y + mon_h], radius=16, fill=(38, 46, 58, 255), outline=(65, 80, 100, 255), width=3)
    # Bezel layar dalam
    draw.rounded_rectangle([mon_x + 24, mon_y + 20, mon_x + mon_w - 24, mon_y + mon_h - 40], radius=10, fill=(12, 18, 24, 255), outline=(20, 28, 38, 255), width=2)
    # Layar fosfor gelap (Phosphor Screen)
    screen_rect = [mon_x + 30, mon_y + 26, mon_x + mon_w - 30, mon_y + mon_h - 46]
    draw.rectangle(screen_rect, fill=(6, 24, 18, 255))

    # Teks terminal retro di monitor
    try:
        font_term = ImageFont.truetype("C:/Windows/Fonts/consola.ttf", 13)
        font_term_bold = ImageFont.truetype("C:/Windows/Fonts/consolab.ttf", 14)
    except:
        font_term = font_sm
        font_term_bold = font_sm

    draw.text((mon_x + 44, mon_y + 38), "NOC-LAB-TERMINAL // TIA-EIA-568 DIAGNOSTIC v4.7", fill=(0, 255, 136, 255), font=font_term_bold)
    draw.line([(mon_x + 44, mon_y + 58), (mon_x + mon_w - 44, mon_y + 58)], fill=(0, 255, 136, 100), width=1)
    
    term_lines = [
        "[OK] ETH-01: RJ-45 Physical Link UP 1000Mbps Full-Duplex",
        "[OK] EIA/TIA-568B Standard Applied - Pinout Validated (8/8)",
        "[INFO] Attenuation: -1.2 dB/100m | NEXT: >65dB (Passed)",
        ">> ping 192.168.1.1 -t 64 -l 32",
        "Reply from 192.168.1.1: bytes=32 time=0.84ms TTL=64",
        "Reply from 192.168.1.1: bytes=32 time=0.79ms TTL=64",
        "Reply from 192.168.1.1: bytes=32 time=0.82ms TTL=64",
        "Packet Loss: 0% (3/3 received) - LAN Operation Active",
        ">> STANDBY FOR TECHNICIAN SHIFT..."
    ]
    for i, tline in enumerate(term_lines):
        color = (0, 255, 170, 255) if "Reply" in tline or "OK" in tline else (180, 255, 210, 220)
        if "STANDBY" in tline:
            color = (0, 229, 255, 255)
        draw.text((mon_x + 44, mon_y + 68 + i * 18), tline, fill=color, font=font_term)

    # Scanline CRT effect halus di atas layar monitor
    for sy in range(screen_rect[1], screen_rect[3], 4):
        draw.line([(screen_rect[0], sy), (screen_rect[2], sy)], fill=(0, 0, 0, 50), width=1)

    # Stand monitor CRT
    draw.rectangle([mon_x + mon_w//2 - 40, mon_y + mon_h - 40, mon_x + mon_w//2 + 40, mon_y + mon_h], fill=(30, 36, 46, 255))
    draw.rectangle([mon_x + mon_w//2 - 80, mon_y + mon_h - 10, mon_x + mon_w//2 + 80, mon_y + mon_h + 10], fill=(22, 26, 34, 255))

    # 6. Meja Kerja Teknisi (Workbench Tabletop) di Bagian Bawah (Y: 420 s.d. 720)
    bench_top = 420
    # Gradient alas antistatis karet ESD
    for y in range(bench_top, height):
        t = (y - bench_top) / float(height - bench_top)
        r = int(22 + t * 6)
        g = int(32 + t * 8)
        b = int(46 + t * 12)
        draw.line([(0, y), (width, y)], fill=(r, g, b, 255))

    # Garis tepi meja dengan lis metal
    draw.line([(0, bench_top), (width, bench_top)], fill=(80, 100, 130, 255), width=3)
    draw.line([(0, bench_top + 3), (width, bench_top + 3)], fill=(40, 55, 75, 255), width=2)

    # Grid alas ESD anti-statis (garis hijau/cyan redup)
    for gx in range(0, width, 40):
        draw.line([(gx, bench_top + 10), (gx, height)], fill=(0, 229, 255, 18), width=1)
    for gy in range(bench_top + 10, height, 40):
        draw.line([(0, gy), (width, gy)], fill=(0, 229, 255, 18), width=1)

    # Penggaris milimeter (Ruler) pada sisi meja
    draw.rectangle([0, bench_top + 4, width, bench_top + 20], fill=(16, 22, 30, 255))
    for rx in range(0, width, 8):
        tick_h = 10 if rx % 80 == 0 else (6 if rx % 40 == 0 else 3)
        draw.line([(rx, bench_top + 4), (rx, bench_top + 4 + tick_h)], fill=(120, 150, 180, 200), width=1)
        if rx % 80 == 0 and rx > 0:
            draw.text((rx - 8, bench_top + 16), f"{rx//8}cm", fill=(100, 130, 160, 200), font=font_xs)

    # 7. Objek Fisik di Atas Meja Kerja:
    # A. Gulungan Kabel LAN Biru CAT6 di Kiri (X: 100, Y: 460)
    for rad in range(70, 20, -6):
        draw.ellipse([80 + (70 - rad), 450 + (70 - rad), 220 - (70 - rad), 590 - (70 - rad)], outline=(30, 136, 229, 255), width=5)
    # Kabel yang keluar dari gulungan mengarah ke tengah meja
    draw.line([(210, 520), (380, 560), (480, 550)], fill=(30, 136, 229, 255), width=7)
    # Ujung kabel terkupas dengan 8 kawat menjulur
    wire_cols = [
        (255, 255, 255), (255, 140, 0), (255, 255, 255), (30, 144, 255),
        (255, 255, 255), (46, 139, 87), (255, 255, 255), (139, 69, 19)
    ]
    for wi, wcol in enumerate(wire_cols):
        wy = 540 + wi * 3
        draw.line([(480, 550), (515, wy)], fill=wcol, width=2)

    # B. Tang Crimping RJ-45 Logam di Kanan Bawah (X: 1020, Y: 480)
    # Pegangan karet oranye
    draw.line([(1060, 480), (1180, 640)], fill=(255, 110, 20, 255), width=16)
    draw.line([(1110, 470), (1220, 610)], fill=(255, 110, 20, 255), width=16)
    # Kepala pemotong logam
    draw.polygon([(1030, 470), (1070, 450), (1110, 480), (1070, 520)], fill=(120, 130, 145, 255), outline=(180, 190, 205, 255))
    draw.rectangle([1055, 475, 1075, 495], fill=(50, 55, 65, 255)) # Lubang RJ-45 die

    # C. Cangkir Kopi Teknisi IT (X: 880, Y: 460)
    draw.rectangle([870, 460, 920, 520], fill=(220, 230, 240, 255), outline=(150, 160, 180, 255), width=2)
    draw.arc([910, 470, 935, 510], 270, 90, fill=(220, 230, 240, 255), width=4)
    draw.text((878, 485), "NOC", fill=(30, 60, 100, 255), font=font_sm)

    # Vignette lembut di tepian layar
    vignette = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    vdraw = ImageDraw.Draw(vignette)
    for edge in range(40):
        alpha = int((40 - edge) * 2.5)
        vdraw.rectangle([edge, edge, width - edge, height - edge], outline=(0, 0, 0, alpha), width=1)
    
    img = Image.alpha_composite(img, vignette)
    return img

def create_game_logo(width=640, height=180) -> Image.Image:
    img = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    try:
        font_main = ImageFont.truetype("C:/Windows/Fonts/consolab.ttf", 46)
        font_sub = ImageFont.truetype("C:/Windows/Fonts/consolab.ttf", 18)
    except:
        font_main = ImageFont.load_default()
        font_sub = font_main

    # Background frame hexagonal / banner cyber
    draw.polygon([
        (20, 20), (width - 40, 20), (width - 20, 40),
        (width - 20, height - 30), (width - 50, height - 10),
        (30, height - 10), (10, height - 30), (10, 30)
    ], fill=(12, 18, 28, 230), outline=(0, 229, 255, 255))

    # Border glow interior
    draw.polygon([
        (24, 24), (width - 44, 24), (width - 24, 44),
        (width - 24, height - 34), (width - 54, height - 14),
        (34, height - 14), (14, height - 34), (14, 34)
    ], outline=(0, 140, 180, 160))

    # Ikon RJ-45 Plug di kiri (X: 36, Y: 36)
    draw.rectangle([40, 36, 96, 96], fill=(40, 52, 68, 255), outline=(0, 229, 255, 255), width=2)
    # Latch klip plastik
    draw.polygon([(56, 36), (80, 36), (72, 20), (64, 20)], fill=(0, 229, 255, 255))
    # 8 pin emas konektor RJ-45
    for p in range(8):
        px = 46 + p * 6
        draw.rectangle([px, 84, px + 3, 94], fill=(255, 215, 0, 255))

    # Teks Judul Utama: PATCH & PING
    title_text = "PATCH & PING"
    # Shadow drop
    draw.text((122, 38), title_text, fill=(5, 10, 18, 255), font=font_main)
    # Highlight
    draw.text((120, 36), title_text, fill=(0, 229, 255, 255), font=font_main)

    # Sub-header: LAN OPERATIONS
    sub_bg = [120, 96, width - 40, 134]
    draw.rectangle(sub_bg, fill=(255, 179, 0, 240))
    sub_text = "LAN OPERATIONS // KURIKULUM PPLG"
    draw.text((136, 104), sub_text, fill=(12, 18, 26, 255), font=font_sub)

    # Aksen 8 kawat warna di bagian bawah logo
    wire_swatches = [
        (255, 140, 0), (255, 255, 255), (46, 139, 87), (255, 255, 255),
        (30, 144, 255), (255, 255, 255), (139, 69, 19), (255, 255, 255)
    ]
    for wi, wcol in enumerate(wire_swatches):
        draw.rectangle([120 + wi * 56, 144, 120 + (wi + 1) * 56 - 4, 150], fill=wcol)

    return img

def create_button_textures():
    bw, bh = 280, 52
    states = {
        "button_normal": {
            "bg": (22, 30, 42, 255),
            "border": (0, 163, 196, 255),
            "led": (255, 160, 0, 255), # Amber standby
            "border_w": 2
        },
        "button_hover": {
            "bg": (28, 42, 60, 255),
            "border": (0, 229, 255, 255),
            "led": (0, 230, 118, 255), # Green active
            "border_w": 3
        },
        "button_pressed": {
            "bg": (14, 20, 30, 255),
            "border": (0, 230, 118, 255),
            "led": (0, 255, 170, 255), # Bright green
            "border_w": 2
        },
        "button_focus": {
            "bg": (26, 38, 54, 255),
            "border": (255, 215, 0, 255),
            "led": (0, 229, 255, 255), # Cyan focus
            "border_w": 3
        }
    }

    textures = {}
    for name, conf in states.items():
        img = Image.new("RGBA", (bw, bh), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)
        # Background bevel
        draw.rectangle([0, 0, bw - 1, bh - 1], fill=conf["bg"], outline=conf["border"], width=conf["border_w"])
        # Sudut cyber diagonal di pojok kiri atas dan kanan bawah
        draw.polygon([(0, 0), (10, 0), (0, 10)], fill=(0, 0, 0, 0))
        draw.polygon([(bw - 10, bh), (bw, bh - 10), (bw, bh)], fill=(0, 0, 0, 0))
        draw.line([(0, 10), (10, 0)], fill=conf["border"], width=conf["border_w"])
        draw.line([(bw - 10, bh - 1), (bw - 1, bh - 10)], fill=conf["border"], width=conf["border_w"])

        # Status LED pip di sisi kiri tombol
        draw.rectangle([14, bh // 2 - 5, 24, bh // 2 + 5], fill=conf["led"], outline=(10, 14, 20, 255), width=1)
        textures[name] = img

    return textures

def create_pinout_reference_chart(width=960, height=540) -> Image.Image:
    img = Image.new("RGBA", (width, height), (14, 19, 28, 255))
    draw = ImageDraw.Draw(img)

    try:
        font_title = ImageFont.truetype("C:/Windows/Fonts/consolab.ttf", 22)
        font_h2 = ImageFont.truetype("C:/Windows/Fonts/consolab.ttf", 16)
        font_body = ImageFont.truetype("C:/Windows/Fonts/consola.ttf", 13)
        font_bold = ImageFont.truetype("C:/Windows/Fonts/consolab.ttf", 13)
    except:
        font_title = ImageFont.load_default()
        font_h2 = font_title
        font_body = font_title
        font_bold = font_title

    # Header Bar
    draw.rectangle([0, 0, width, 54], fill=(20, 28, 40, 255), outline=(0, 229, 255, 255), width=2)
    draw.text((30, 14), "MANUAL RESMI STANDAR PENGKABELAN UTP TIA/EIA-568", fill=(0, 229, 255, 255), font=font_title)

    # Kolom Kiri: TIA/EIA-568A (X: 30 s.d. 465)
    col1_x, col1_w = 30, 435
    draw.rectangle([col1_x, 70, col1_x + col1_w, 380], fill=(18, 24, 34, 255), outline=(0, 230, 118, 200), width=2)
    draw.rectangle([col1_x, 70, col1_x + col1_w, 105], fill=(24, 34, 48, 255))
    draw.text((col1_x + 16, 78), "STANDAR TIA/EIA-568A (T568A)", fill=(0, 230, 118, 255), font=font_h2)

    pinout_568a = [
        ("Pin 1", "Putih - Hijau", (220, 245, 220), (46, 125, 50), "Tx+ (Transmit Data +)"),
        ("Pin 2", "Hijau", (46, 125, 50), (255, 255, 255), "Tx- (Transmit Data -)"),
        ("Pin 3", "Putih - Oranye", (255, 235, 215), (239, 108, 0), "Rx+ (Receive Data +)"),
        ("Pin 4", "Biru", (21, 101, 192), (255, 255, 255), "Bidirectional 1000BASE-T"),
        ("Pin 5", "Putih - Biru", (220, 235, 255), (21, 101, 192), "Bidirectional 1000BASE-T"),
        ("Pin 6", "Oranye", (239, 108, 0), (255, 255, 255), "Rx- (Receive Data -)"),
        ("Pin 7", "Putih - Cokelat", (245, 235, 225), (109, 76, 65), "Bidirectional 1000BASE-T"),
        ("Pin 8", "Cokelat", (109, 76, 65), (255, 255, 255), "Bidirectional 1000BASE-T"),
    ]
    for idx, (pin, name, bg_col, text_col, func) in enumerate(pinout_568a):
        py = 118 + idx * 31
        draw.rectangle([col1_x + 16, py, col1_x + 60, py + 24], fill=(30, 40, 56, 255), outline=(50, 65, 90, 255))
        draw.text((col1_x + 20, py + 4), pin, fill=(200, 220, 240, 255), font=font_bold)
        # Swatch Kawat
        draw.rectangle([col1_x + 70, py, col1_x + 220, py + 24], fill=bg_col, outline=(0, 0, 0, 180), width=1)
        draw.text((col1_x + 78, py + 4), name, fill=text_col, font=font_bold)
        draw.text((col1_x + 230, py + 4), func, fill=(160, 180, 200, 255), font=font_body)

    # Kolom Kanan: TIA/EIA-568B (X: 495 s.d. 930)
    col2_x, col2_w = 495, 435
    draw.rectangle([col2_x, 70, col2_x + col2_w, 380], fill=(18, 24, 34, 255), outline=(255, 179, 0, 200), width=2)
    draw.rectangle([col2_x, 70, col2_x + col2_w, 105], fill=(24, 34, 48, 255))
    draw.text((col2_x + 16, 78), "STANDAR TIA/EIA-568B (T568B - Standar Lab)", fill=(255, 179, 0, 255), font=font_h2)

    pinout_568b = [
        ("Pin 1", "Putih - Oranye", (255, 235, 215), (239, 108, 0), "Tx+ (Transmit Data +)"),
        ("Pin 2", "Oranye", (239, 108, 0), (255, 255, 255), "Tx- (Transmit Data -)"),
        ("Pin 3", "Putih - Hijau", (220, 245, 220), (46, 125, 50), "Rx+ (Receive Data +)"),
        ("Pin 4", "Biru", (21, 101, 192), (255, 255, 255), "Bidirectional 1000BASE-T"),
        ("Pin 5", "Putih - Biru", (220, 235, 255), (21, 101, 192), "Bidirectional 1000BASE-T"),
        ("Pin 6", "Hijau", (46, 125, 50), (255, 255, 255), "Rx- (Receive Data -)"),
        ("Pin 7", "Putih - Cokelat", (245, 235, 225), (109, 76, 65), "Bidirectional 1000BASE-T"),
        ("Pin 8", "Cokelat", (109, 76, 65), (255, 255, 255), "Bidirectional 1000BASE-T"),
    ]
    for idx, (pin, name, bg_col, text_col, func) in enumerate(pinout_568b):
        py = 118 + idx * 31
        draw.rectangle([col2_x + 16, py, col2_x + 60, py + 24], fill=(30, 40, 56, 255), outline=(50, 65, 90, 255))
        draw.text((col2_x + 20, py + 4), pin, fill=(200, 220, 240, 255), font=font_bold)
        # Swatch Kawat
        draw.rectangle([col2_x + 70, py, col2_x + 220, py + 24], fill=bg_col, outline=(0, 0, 0, 180), width=1)
        draw.text((col2_x + 78, py + 4), name, fill=text_col, font=font_bold)
        draw.text((col2_x + 230, py + 4), func, fill=(160, 180, 200, 255), font=font_body)

    # Panel Bawah: Aturan Topologi Kabel (Y: 395 s.d. 515)
    draw.rectangle([30, 395, width - 30, 515], fill=(20, 28, 40, 255), outline=(0, 229, 255, 160), width=2)
    draw.text((46, 406), "PENGGUNAAN JENIS KABEL PADA KURIKULUM JARINGAN KOMPUTER:", fill=(0, 229, 255, 255), font=font_bold)
    
    draw.text((46, 432), "1. Kabel Straight-Through (T568B <-> T568B atau T568A <-> T568A)", fill=(255, 215, 0, 255), font=font_bold)
    draw.text((68, 452), "Digunakan menghubungkan dua perangkat BERBEDA: Workstation PC -> Switch Hub, Router -> Switch Hub.", fill=(200, 220, 240, 255), font=font_body)

    draw.text((46, 474), "2. Kabel Crossover (T568A <-> T568B)", fill=(255, 110, 64, 255), font=font_bold)
    draw.text((68, 494), "Digunakan menghubungkan dua perangkat SEJENIS: PC -> PC langsung, Switch -> Switch, Router -> Router.", fill=(200, 220, 240, 255), font=font_body)

    return img

def main():
    base_dir = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    raw_sprites_dir = os.path.join(base_dir, "assets_raw_ai", "sprites_raw")
    prod_ui_dir = os.path.join(base_dir, "assets", "sprites", "ui")

    os.makedirs(raw_sprites_dir, exist_ok=True)
    os.makedirs(prod_ui_dir, exist_ok=True)

    print("[MENU ASSETS GENERATOR] Memulai generasi visual Menu Homescreen...")

    # 1. Background Meja Kerja / Lab NOC (1280x720)
    bg_img = create_menu_background(1280, 720)
    bg_raw = os.path.join(raw_sprites_dir, "menu_background_raw.png")
    bg_prod = os.path.join(prod_ui_dir, "menu_background.png")
    bg_img.save(bg_raw)
    shutil.copy2(bg_raw, bg_prod)
    print("  -> menu_background.png tersimpan (1280x720).")

    # 2. Game Logo Patch & Ping (640x180)
    logo_img = create_game_logo(640, 180)
    logo_raw = os.path.join(raw_sprites_dir, "game_logo_raw.png")
    logo_prod = os.path.join(prod_ui_dir, "game_logo.png")
    logo_img.save(logo_raw)
    shutil.copy2(logo_raw, logo_prod)
    print("  -> game_logo.png tersimpan (640x180).")

    # 3. Textures Tombol UI (Normal, Hover, Pressed, Focus)
    btn_dict = create_button_textures()
    for btn_name, btn_img in btn_dict.items():
        b_raw = os.path.join(raw_sprites_dir, f"{btn_name}_raw.png")
        b_prod = os.path.join(prod_ui_dir, f"{btn_name}.png")
        btn_img.save(b_raw)
        shutil.copy2(b_raw, b_prod)
        print(f"  -> {btn_name}.png tersimpan.")

    # 4. Pinout Reference Chart (960x540)
    chart_img = create_pinout_reference_chart(960, 540)
    chart_raw = os.path.join(raw_sprites_dir, "pinout_reference_chart_raw.png")
    chart_prod = os.path.join(prod_ui_dir, "pinout_reference_chart.png")
    chart_img.save(chart_raw)
    shutil.copy2(chart_raw, chart_prod)
    print("  -> pinout_reference_chart.png tersimpan (960x540).")

    print("[MENU ASSETS GENERATOR] Selesai dengan sukses.")

if __name__ == "__main__":
    main()
