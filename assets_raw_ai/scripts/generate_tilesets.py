import os
from PIL import Image, ImageDraw

def hex_to_rgb(hex_str):
    hex_str = hex_str.lstrip('#')
    return tuple(int(hex_str[i:i+2], 16) for i in (0, 2, 4))

def generate_lab_tileset():
    # 128x128 tileset (4x4 tiles of 32x32 px)
    size = 128
    tile_size = 32
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Palette
    c_floor_light = hex_to_rgb("#2A324B")
    c_floor_dark = hex_to_rgb("#1A1E29")
    c_wall_top = hex_to_rgb("#415A77")
    c_wall_front = hex_to_rgb("#2F3E55")
    c_table_top = hex_to_rgb("#475569")
    c_table_leg = hex_to_rgb("#1E293B")
    c_pc_monitor = hex_to_rgb("#0F172A")
    c_pc_screen = hex_to_rgb("#00E5FF")
    c_rack_body = hex_to_rgb("#111827")
    c_rack_led = hex_to_rgb("#00E676")

    # Tile (0,0): Floor Vinyl CBT (Grid antistatis)
    for x in range(0, tile_size):
        for y in range(0, tile_size):
            if (x // 16 + y // 16) % 2 == 0:
                img.putpixel((x, y), c_floor_light + (255,))
            else:
                img.putpixel((x, y), c_floor_dark + (255,))
    draw.rectangle([0, 0, 31, 31], outline=hex_to_rgb("#334155"), width=1)

    # Tile (1,0): Wall Top
    draw.rectangle([32, 0, 63, 31], fill=c_wall_top)
    draw.line([32, 31, 63, 31], fill=hex_to_rgb("#1E293B"), width=2)

    # Tile (2,0): Wall Front
    draw.rectangle([64, 0, 95, 31], fill=c_wall_front)
    draw.line([64, 30, 95, 30], fill=hex_to_rgb("#0F172A"), width=2)

    # Tile (3,0): Meja Komputer Client
    draw.rectangle([96, 0, 127, 18], fill=c_table_top)
    draw.rectangle([100, 18, 104, 31], fill=c_table_leg)
    draw.rectangle([119, 18, 123, 31], fill=c_table_leg)

    # Tile (0,1): PC Monitor di Meja
    draw.rectangle([0, 32, 31, 63], fill=(0,0,0,0))
    draw.rectangle([6, 36, 25, 52], fill=c_pc_monitor)
    draw.rectangle([8, 38, 23, 50], fill=c_pc_screen)
    draw.rectangle([13, 52, 18, 58], fill=c_pc_monitor)
    draw.rectangle([10, 58, 21, 60], fill=c_pc_monitor)

    # Tile (1,1): Server Rack 1U-4U Module
    draw.rectangle([32, 32, 63, 63], fill=c_rack_body)
    draw.rectangle([34, 34, 61, 40], outline=hex_to_rgb("#374151"), width=1)
    draw.rectangle([34, 42, 61, 48], outline=hex_to_rgb("#374151"), width=1)
    draw.rectangle([34, 50, 61, 56], outline=hex_to_rgb("#374151"), width=1)
    draw.point((36, 37), fill=c_rack_led)
    draw.point((39, 37), fill=c_rack_led)
    draw.point((36, 45), fill=c_rack_led)
    draw.point((39, 45), fill=hex_to_rgb("#FFB300"))

    # Tile (2,1): Patch Panel 24P
    draw.rectangle([64, 32, 95, 63], fill=c_rack_body)
    for p in range(66, 94, 4):
        draw.rectangle([p, 38, p+2, 42], fill=hex_to_rgb("#475569"))
        draw.rectangle([p, 50, p+2, 54], fill=hex_to_rgb("#475569"))

    # Tile (3,1): Cable Ducting / Tray
    draw.rectangle([96, 40, 127, 54], fill=hex_to_rgb("#64748B"))
    draw.line([96, 42, 127, 42], fill=hex_to_rgb("#94A3B8"))
    draw.line([96, 52, 127, 52], fill=hex_to_rgb("#334155"))

    raw_path = "C:/Users/WA/Documents/Patch_And_Ping_Game/assets_raw_ai/sprites_raw/tileset_lab_raw.png"
    curated_path = "C:/Users/WA/Documents/Patch_And_Ping_Game/assets/sprites/overworld/lab_cbt_tileset.png"
    img.save(raw_path)
    img.save(curated_path)
    print("SAVED_LAB_TILESET:", raw_path, curated_path)

def generate_workbench_sprites():
    # 1. Workbench Mat (640x360 px canvas stage)
    w, h = 640, 360
    mat = Image.new("RGBA", (w, h), hex_to_rgb("#131720"))
    draw = ImageDraw.Draw(mat)

    # Alas antistatis hijau tua (#0F382A)
    draw.rectangle([30, 30, w - 31, h - 31], fill=hex_to_rgb("#0F382A"), outline=hex_to_rgb("#1F5A44"), width=3)
    
    # Grid pada mat
    for x in range(30, w - 30, 20):
        draw.line([x, 30, x, h - 31], fill=hex_to_rgb("#144634"), width=1)
    for y in range(30, h - 30, 20):
        draw.line([30, y, w - 31, y], fill=hex_to_rgb("#144634"), width=1)

    # Save workbench mat
    raw_mat = "C:/Users/WA/Documents/Patch_And_Ping_Game/assets_raw_ai/sprites_raw/workbench_mat_raw.png"
    cur_mat = "C:/Users/WA/Documents/Patch_And_Ping_Game/assets/sprites/workbench/workbench_mat.png"
    mat.save(raw_mat)
    mat.save(cur_mat)
    print("SAVED_WORKBENCH_MAT:", raw_mat, cur_mat)

    # 2. RJ45 Connector Macro (160x200 px)
    rj = Image.new("RGBA", (160, 200), (0, 0, 0, 0))
    d_rj = ImageDraw.Draw(rj)
    # Body plastik transparan (#94A3B8 dengan alpha 180)
    d_rj.rectangle([20, 30, 140, 170], fill=(148, 163, 184, 180), outline=(226, 232, 240, 240), width=2)
    # Klip pengunci belakang
    d_rj.rectangle([65, 170, 95, 195], fill=(100, 116, 139, 220), outline=(203, 213, 225, 255), width=2)
    # 8 Slot Pin Emas di depan
    for i in range(8):
        px = 30 + (i * 13)
        d_rj.rectangle([px, 35, px + 8, 75], fill=hex_to_rgb("#FBBF24"), outline=hex_to_rgb("#D97706"), width=1)

    raw_rj = "C:/Users/WA/Documents/Patch_And_Ping_Game/assets_raw_ai/sprites_raw/rj45_macro_raw.png"
    cur_rj = "C:/Users/WA/Documents/Patch_And_Ping_Game/assets/sprites/workbench/rj45_connector.png"
    rj.save(raw_rj)
    rj.save(cur_rj)
    print("SAVED_RJ45:", raw_rj, cur_rj)

    # 3. Cable Tester (160x240 px)
    tester = Image.new("RGBA", (160, 240), (0, 0, 0, 0))
    dt = ImageDraw.Draw(tester)
    # Body tester kuning industri (#EAB308)
    dt.rectangle([10, 10, 150, 230], fill=hex_to_rgb("#EAB308"), outline=hex_to_rgb("#A16207"), width=3)
    # Layar panel hitam
    dt.rectangle([25, 25, 135, 175], fill=hex_to_rgb("#0F172A"), outline=hex_to_rgb("#334155"), width=2)
    # 8 Pasang LED Pin
    for i in range(8):
        ly = 35 + (i * 16)
        # Master LED
        dt.ellipse([40, ly, 50, ly + 10], fill=hex_to_rgb("#22C55E"), outline=hex_to_rgb("#15803D"))
        # Remote LED
        dt.ellipse([110, ly, 120, ly + 10], fill=hex_to_rgb("#22C55E"), outline=hex_to_rgb("#15803D"))

    raw_t = "C:/Users/WA/Documents/Patch_And_Ping_Game/assets_raw_ai/sprites_raw/cable_tester_raw.png"
    cur_t = "C:/Users/WA/Documents/Patch_And_Ping_Game/assets/sprites/workbench/cable_tester.png"
    tester.save(raw_t)
    tester.save(cur_t)
    print("SAVED_TESTER:", raw_t, cur_t)

if __name__ == "__main__":
    generate_lab_tileset()
    generate_workbench_sprites()
