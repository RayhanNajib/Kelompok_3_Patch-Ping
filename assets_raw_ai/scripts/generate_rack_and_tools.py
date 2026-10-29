#!/usr/bin/env python3
"""
Generator Aset Rack Server & Peralatan Meja Kerja
Proyek: Patch & Ping: LAN Operations (Godot 4.7)
Format: PNG RGBA
Zero Emoji Compliance
"""

import os
import shutil
from PIL import Image, ImageDraw, ImageFont

def create_server_rack_42u(width=240, height=540) -> Image.Image:
    img = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Rangka Luar Rack 42U Besi Hitam
    draw.rectangle([0, 0, width - 1, height - 1], fill=(16, 20, 26, 255), outline=(50, 60, 75, 255), width=3)
    # Bezel Kaca Tempered / Pintu Jaring Ventilasi
    draw.rectangle([14, 14, width - 15, height - 15], fill=(22, 28, 38, 255), outline=(35, 45, 60, 255), width=2)

    # 14 Rack Units (Slot 1U/2U)
    for u in range(14):
        uy = 24 + u * 35
        # Panel unit frame
        draw.rectangle([20, uy, width - 21, uy + 30], fill=(26, 34, 46, 255), outline=(42, 54, 72, 255), width=1)
        # Baut mounting rack kuping
        draw.ellipse([24, uy + 12, 28, uy + 16], fill=(80, 95, 115, 255))
        draw.ellipse([width - 29, uy + 12, width - 25, uy + 16], fill=(80, 95, 115, 255))

        if u % 3 == 0:
            # 24-Port Switch dengan LED menyala
            for p in range(12):
                px = 38 + p * 13
                # LED aktivitas
                led_c = (0, 230, 118, 255) if (u + p) % 3 != 0 else (255, 179, 0, 255)
                draw.rectangle([px, uy + 6, px + 5, uy + 10], fill=led_c)
                # Port RJ-45 mini
                draw.rectangle([px, uy + 13, px + 7, uy + 22], fill=(10, 14, 20, 255), outline=(30, 40, 55, 255), width=1)
        elif u % 3 == 1:
            # Patch Panel Kabel Teratur
            for p in range(12):
                px = 38 + p * 13
                draw.rectangle([px, uy + 10, px + 8, uy + 22], fill=(15, 20, 30, 255), outline=(45, 55, 75, 255))
                # Kabel patch terpasang
                draw.line([(px + 4, uy + 22), (px + 4, uy + 30)], fill=(30, 136, 229, 255), width=2)
        else:
            # Blanking panel / Server Blade
            draw.rectangle([34, uy + 6, width - 35, uy + 24], fill=(18, 24, 32, 255))
            draw.line([(34, uy + 15), (width - 35, uy + 15)], fill=(35, 45, 60, 255), width=1)

    return img

def create_switch_24p_faceplate(width=520, height=80) -> Image.Image:
    img = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Chasis Logam Hitam Matte 1U
    draw.rectangle([0, 0, width - 1, height - 1], fill=(22, 28, 38, 255), outline=(60, 75, 95, 255), width=2)
    # Kuping Rackmount di Kiri dan Kanan
    draw.rectangle([0, 0, 24, height - 1], fill=(35, 45, 60, 255), outline=(60, 75, 95, 255), width=1)
    draw.ellipse([8, 16, 16, 24], fill=(120, 140, 165, 255))
    draw.ellipse([8, height - 25, 16, height - 17], fill=(120, 140, 165, 255))

    draw.rectangle([width - 25, 0, width - 1, height - 1], fill=(35, 45, 60, 255), outline=(60, 75, 95, 255), width=1)
    draw.ellipse([width - 17, 16, width - 9, 24], fill=(120, 140, 165, 255))
    draw.ellipse([width - 17, height - 25, width - 9, height - 17], fill=(120, 140, 165, 255))

    try:
        font_sm = ImageFont.truetype("C:/Windows/Fonts/consolab.ttf", 11)
        font_xs = ImageFont.truetype("C:/Windows/Fonts/consola.ttf", 9)
    except:
        font_sm = ImageFont.load_default()
        font_xs = font_sm

    draw.text((36, 12), "GIGABIT MANAGED SWITCH 24-PORT // TIA-568", fill=(0, 229, 255, 255), font=font_sm)

    # 24 Port RJ-45 dalam 2 baris (12 atas, 12 bawah)
    for i in range(12):
        col_x = 36 + i * 38
        # Port Atas (Ganjil: 1, 3, 5, ... 23)
        draw.rectangle([col_x, 30, col_x + 18, 48], fill=(12, 16, 22, 255), outline=(50, 65, 85, 255), width=1)
        draw.rectangle([col_x + 22, 32, col_x + 27, 37], fill=(0, 230, 118, 255) if (i % 2 == 0) else (255, 179, 0, 255))
        draw.text((col_x + 22, 39), f"{i*2 + 1}", fill=(160, 180, 200, 255), font=font_xs)

        # Port Bawah (Genap: 2, 4, 6, ... 24)
        draw.rectangle([col_x, 54, col_x + 18, 72], fill=(12, 16, 22, 255), outline=(50, 65, 85, 255), width=1)
        draw.rectangle([col_x + 22, 56, col_x + 27, 61], fill=(0, 230, 118, 255) if (i % 3 != 0) else (40, 50, 65, 255))
        draw.text((col_x + 22, 63), f"{i*2 + 2}", fill=(160, 180, 200, 255), font=font_xs)

    return img

def create_crimping_tool(width=320, height=480) -> Image.Image:
    img = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Gagang Tang Crimper Karet Oranye-Hitam
    # Handle Kiri
    draw.line([(100, 220), (70, 440)], fill=(255, 102, 0, 255), width=28)
    draw.line([(100, 220), (70, 440)], fill=(30, 30, 30, 255), width=12) # Grip karet
    # Handle Kanan
    draw.line([(180, 220), (220, 440)], fill=(255, 102, 0, 255), width=28)
    draw.line([(180, 220), (220, 440)], fill=(30, 30, 30, 255), width=12)

    # Mekanisme Pivot & Ratchet Logam Baja Karbon
    draw.polygon([
        (80, 120), (200, 120), (220, 220), (60, 220)
    ], fill=(110, 120, 135, 255), outline=(170, 180, 195, 255), width=2)
    # Baut Pivot Tengah
    draw.ellipse([130, 160, 150, 180], fill=(60, 70, 85, 255), outline=(200, 210, 225, 255), width=2)

    # Kepala Rahang Crimping RJ-45 (8P8C)
    draw.polygon([
        (90, 40), (190, 40), (200, 120), (80, 120)
    ], fill=(90, 100, 115, 255), outline=(180, 190, 205, 255), width=2)
    # Cavity Die RJ-45
    draw.rectangle([115, 55, 165, 95], fill=(30, 35, 45, 255), outline=(200, 210, 225, 255), width=2)
    # Gigi penekan pin tembaga (8 bilah)
    for b in range(8):
        bx = 120 + b * 5
        draw.rectangle([bx, 60, bx + 3, 72], fill=(255, 215, 0, 255))

    return img

def create_utp_cable_bundle(width=200, height=360) -> Image.Image:
    img = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Selubung Luar Kabel PVC Biru CAT6 (Jacket)
    draw.rectangle([70, 180, 130, 360], fill=(21, 101, 192, 255), outline=(13, 71, 161, 255), width=2)
    # Teks cetakan jacket
    try:
        font_xs = ImageFont.truetype("C:/Windows/Fonts/consola.ttf", 9)
    except:
        font_xs = ImageFont.load_default()
    draw.text((75, 240), "UTP CAT6 4P", fill=(255, 255, 255, 180), font=font_xs)
    draw.text((75, 260), "TIA/EIA 568", fill=(255, 255, 255, 180), font=font_xs)

    # Tulang Pemisah Silang Plastik (Cross Spine / Spline)
    draw.rectangle([95, 140, 105, 180], fill=(220, 230, 240, 255))

    # 4 Pasang Kawat Terpilin (Twisted Pairs) Mengembang ke Atas:
    wires = [
        ("W-G", (220, 245, 220), (46, 125, 50), 20),
        ("G",   (46, 125, 50),   (46, 125, 50), 40),
        ("W-O", (255, 235, 215), (239, 108, 0), 65),
        ("BL",  (21, 101, 192),  (21, 101, 192), 90),
        ("W-BL",(220, 235, 255), (21, 101, 192), 115),
        ("O",   (239, 108, 0),   (239, 108, 0), 140),
        ("W-BR",(245, 235, 225), (109, 76, 65), 165),
        ("BR",  (109, 76, 65),   (109, 76, 65), 180),
    ]

    for name, c_fill, c_line, target_x in wires:
        # Jalur kawat melengkung dari dalam jacket ke posisi sejajar
        draw.line([(100, 180), (target_x, 120), (target_x, 30)], fill=c_fill, width=5)
        draw.line([(100, 180), (target_x, 120), (target_x, 30)], fill=c_line, width=1)
        # Ujung tembaga telanjang terbuka
        draw.rectangle([target_x - 2, 10, target_x + 2, 30], fill=(255, 180, 50, 255))

    return img

def main():
    base_dir = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    raw_sprites_dir = os.path.join(base_dir, "assets_raw_ai", "sprites_raw")
    prod_rack_dir = os.path.join(base_dir, "assets", "sprites", "rack")
    prod_bench_dir = os.path.join(base_dir, "assets", "sprites", "workbench")

    os.makedirs(raw_sprites_dir, exist_ok=True)
    os.makedirs(prod_rack_dir, exist_ok=True)
    os.makedirs(prod_bench_dir, exist_ok=True)

    print("[RACK & TOOLS GENERATOR] Memulai generasi visual...")

    # 1. Server Rack 42U
    rack_img = create_server_rack_42u(240, 540)
    rack_raw = os.path.join(raw_sprites_dir, "server_rack_42u_raw.png")
    rack_prod = os.path.join(prod_rack_dir, "server_rack_42u.png")
    rack_img.save(rack_raw)
    shutil.copy2(rack_raw, rack_prod)
    print("  -> server_rack_42u.png tersimpan.")

    # 2. Switch 24-Port Faceplate
    sw_img = create_switch_24p_faceplate(520, 80)
    sw_raw = os.path.join(raw_sprites_dir, "switch_24p_faceplate_raw.png")
    sw_prod = os.path.join(prod_rack_dir, "switch_24p_faceplate.png")
    sw_img.save(sw_raw)
    shutil.copy2(sw_raw, sw_prod)
    print("  -> switch_24p_faceplate.png tersimpan.")

    # 3. Crimping Tool
    crimp_img = create_crimping_tool(320, 480)
    crimp_raw = os.path.join(raw_sprites_dir, "crimping_tool_raw.png")
    crimp_prod = os.path.join(prod_bench_dir, "crimping_tool.png")
    crimp_img.save(crimp_raw)
    shutil.copy2(crimp_raw, crimp_prod)
    print("  -> crimping_tool.png tersimpan.")

    # 4. UTP Cable Bundle
    bundle_img = create_utp_cable_bundle(200, 360)
    bundle_raw = os.path.join(raw_sprites_dir, "utp_cable_bundle_raw.png")
    bundle_prod = os.path.join(prod_bench_dir, "utp_cable_bundle.png")
    bundle_img.save(bundle_raw)
    shutil.copy2(bundle_raw, bundle_prod)
    print("  -> utp_cable_bundle.png tersimpan.")

    print("[RACK & TOOLS GENERATOR] Selesai dengan sukses.")

if __name__ == "__main__":
    main()
