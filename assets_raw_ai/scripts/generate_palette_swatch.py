import os
from PIL import Image, ImageDraw, ImageFont

def hex_to_rgb(hex_str):
    hex_str = hex_str.lstrip('#')
    return tuple(int(hex_str[i:i+2], 16) for i in (0, 2, 4))

def create_palette_swatch():
    # Dimensi swatch 640x360 pixel art scale
    width, height = 640, 360
    img = Image.new("RGBA", (width, height), hex_to_rgb("#1A1E29"))
    draw = ImageDraw.Draw(img)

    # Header border
    draw.rectangle([10, 10, width - 11, height - 11], outline=hex_to_rgb("#2A324B"), width=2)
    draw.rectangle([12, 12, width - 13, 45], fill=hex_to_rgb("#2A324B"))
    
    # 8 Warna Kawat
    wires_data = [
        ("1. Putih-Oranye", "#E2E8F0", "#F97316", True),
        ("2. Oranye", "#EA580C", "#EA580C", False),
        ("3. Putih-Hijau", "#E2E8F0", "#16A34A", True),
        ("4. Biru", "#2563EB", "#2563EB", False),
        ("5. Putih-Biru", "#E2E8F0", "#3B82F6", True),
        ("6. Hijau", "#15803D", "#15803D", False),
        ("7. Putih-Cokelat", "#E2E8F0", "#92400E", True),
        ("8. Cokelat", "#78350F", "#78350F", False)
    ]

    # Draw T568B Section
    start_x = 30
    start_y = 65
    box_w = 60
    box_h = 100

    for i, (name, base_c, stripe_c, is_striped) in enumerate(wires_data):
        x = start_x + (i * 72)
        y = start_y
        # Box background
        draw.rectangle([x, y, x + box_w, y + box_h], fill=hex_to_rgb(base_c), outline=hex_to_rgb("#000000"), width=1)
        if is_striped:
            for s in range(0, box_h, 16):
                draw.rectangle([x, y + s, x + box_w, y + s + 6], fill=hex_to_rgb(stripe_c))
        
        # Pin Number label box
        draw.rectangle([x, y + box_h + 5, x + box_w, y + box_h + 25], fill=hex_to_rgb("#2A324B"))

    # Draw T568A Section
    t568a_order = [
        ("1. Putih-Hijau", "#E2E8F0", "#16A34A", True),
        ("2. Hijau", "#15803D", "#15803D", False),
        ("3. Putih-Oranye", "#E2E8F0", "#F97316", True),
        ("4. Biru", "#2563EB", "#2563EB", False),
        ("5. Putih-Biru", "#E2E8F0", "#3B82F6", True),
        ("6. Oranye", "#EA580C", "#EA580C", False),
        ("7. Putih-Cokelat", "#E2E8F0", "#92400E", True),
        ("8. Cokelat", "#78350F", "#78350F", False)
    ]

    start_y_a = 215
    for i, (name, base_c, stripe_c, is_striped) in enumerate(t568a_order):
        x = start_x + (i * 72)
        y = start_y_a
        draw.rectangle([x, y, x + box_w, y + box_h], fill=hex_to_rgb(base_c), outline=hex_to_rgb("#000000"), width=1)
        if is_striped:
            for s in range(0, box_h, 16):
                draw.rectangle([x, y + s, x + box_w, y + s + 6], fill=hex_to_rgb(stripe_c))

    # Output paths
    raw_path = "C:/Users/WA/Documents/Patch_And_Ping_Game/assets_raw_ai/palette/palette_raw.png"
    curated_path = "C:/Users/WA/Documents/Patch_And_Ping_Game/assets/sprites/ui/palette_swatch_t568ab.png"

    img.save(raw_path)
    img.save(curated_path)
    print("SAVED_PALETTE:", raw_path, curated_path)

if __name__ == "__main__":
    create_palette_swatch()
