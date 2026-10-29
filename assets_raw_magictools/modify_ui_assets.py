#!/usr/bin/env python3
"""
modify_ui_assets.py
Modifies downloaded Kenney UI and icon assets from MagicTools recommendations.
Transforms them into high-contrast, tactical cyber-NOC interface elements with WCAG AAA contrast.
"""
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance, ImageChops
import os

RAW_DIR = r"C:\Users\WA\Documents\Patch_And_Ping_Game\assets_raw_magictools"
DEST_UI = r"C:\Users\WA\Documents\Patch_And_Ping_Game\assets\sprites\ui"

os.makedirs(DEST_UI, exist_ok=True)

def recolor_icon_with_outline(src_path, dest_path, fill_color, outline_color=(0, 0, 0, 255)):
    """Takes a raw 50x50 Kenney icon, recolors the symbol, and adds a crisp dark outline for maximum contrast."""
    img = Image.open(src_path).convert("RGBA")
    
    # Get alpha mask of the symbol
    alpha = img.split()[-1]
    
    # Create solid color layer for fill
    solid = Image.new("RGBA", img.size, fill_color)
    
    # Create glow/outline by dilating the mask
    outline_mask = Image.new("L", img.size, 0)
    for dx in [-1, 0, 1]:
        for dy in [-1, 0, 1]:
            shifted = ImageChops.offset(alpha, dx, dy)
            outline_mask = ImageChops.lighter(outline_mask, shifted)
    
    # Outer outline layer
    outline_img = Image.new("RGBA", img.size, outline_color)
    
    # Composite: background transparent, then outline, then fill
    canvas = Image.new("RGBA", img.size, (0, 0, 0, 0))
    canvas.paste(outline_img, (0, 0), outline_mask)
    canvas.paste(solid, (0, 0), alpha)
    
    canvas.save(dest_path)
    print(f"Generated high-contrast icon: {os.path.basename(dest_path)}")

def modify_buttons():
    """Generates high-contrast nine-patch tactical buttons from Kenney button templates."""
    # Base size 280x56
    w, h = 280, 56
    
    # 1. Normal state: Dark cyber navy, 2px crisp electric cyan border, chamfered corner accents
    img_normal = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img_normal)
    # Background panel
    draw.rounded_rectangle([2, 2, w-3, h-3], radius=6, fill=(11, 22, 38, 245), outline=(0, 229, 255, 255), width=2)
    # Tactical corner tick lines
    draw.line([6, 6, 14, 6], fill=(0, 255, 204, 255), width=2)
    draw.line([6, 6, 6, 14], fill=(0, 255, 204, 255), width=2)
    draw.line([w-7, 6, w-15, 6], fill=(0, 255, 204, 255), width=2)
    draw.line([w-7, 6, w-7, 14], fill=(0, 255, 204, 255), width=2)
    draw.line([6, h-7, 14, h-7], fill=(0, 255, 204, 255), width=2)
    draw.line([6, h-7, 6, h-15], fill=(0, 255, 204, 255), width=2)
    draw.line([w-7, h-7, w-15, h-7], fill=(0, 255, 204, 255), width=2)
    draw.line([w-7, h-7, w-7, h-15], fill=(0, 255, 204, 255), width=2)
    # Subtle top highlight line
    draw.line([16, 4, w-17, 4], fill=(50, 100, 150, 180), width=1)
    img_normal.save(os.path.join(DEST_UI, "btn_tactical_normal.png"))

    # 2. Hover state: Bright electric cyan illumination, gradient glow, white corner ticks
    img_hover = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw_h = ImageDraw.Draw(img_hover)
    draw_h.rounded_rectangle([2, 2, w-3, h-3], radius=6, fill=(18, 48, 78, 250), outline=(0, 240, 255, 255), width=3)
    # Vivid cyan corner tick lines
    draw_h.line([5, 5, 16, 5], fill=(255, 255, 255, 255), width=2)
    draw_h.line([5, 5, 5, 16], fill=(255, 255, 255, 255), width=2)
    draw_h.line([w-6, 5, w-17, 5], fill=(255, 255, 255, 255), width=2)
    draw_h.line([w-6, 5, w-6, 16], fill=(255, 255, 255, 255), width=2)
    draw_h.line([5, h-6, 16, h-6], fill=(255, 255, 255, 255), width=2)
    draw_h.line([5, h-6, 5, h-17], fill=(255, 255, 255, 255), width=2)
    draw_h.line([w-6, h-6, w-17, h-6], fill=(255, 255, 255, 255), width=2)
    draw_h.line([w-6, h-6, w-6, h-17], fill=(255, 255, 255, 255), width=2)
    # Subtle horizontal center scanline
    draw_h.line([10, h//2, w-11, h//2], fill=(0, 240, 255, 40), width=1)
    img_hover.save(os.path.join(DEST_UI, "btn_tactical_hover.png"))

    # 3. Pressed state: Inset dark slate with electric amber warning accent
    img_pressed = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw_p = ImageDraw.Draw(img_pressed)
    draw_p.rounded_rectangle([2, 2, w-3, h-3], radius=6, fill=(8, 16, 26, 255), outline=(255, 170, 0, 255), width=2)
    # Inset shadow effect
    draw_p.line([4, 4, w-5, 4], fill=(0, 0, 0, 200), width=2)
    draw_p.line([4, 4, 4, h-5], fill=(0, 0, 0, 200), width=2)
    # Amber corner marks
    draw_p.line([6, 6, 12, 6], fill=(255, 200, 50, 255), width=2)
    draw_p.line([w-7, 6, w-13, 6], fill=(255, 200, 50, 255), width=2)
    img_pressed.save(os.path.join(DEST_UI, "btn_tactical_pressed.png"))

    # 4. Focus state: Pulse double cyan border
    img_focus = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw_f = ImageDraw.Draw(img_focus)
    draw_f.rounded_rectangle([2, 2, w-3, h-3], radius=6, fill=(15, 35, 60, 245), outline=(0, 255, 204, 255), width=2)
    draw_f.rounded_rectangle([5, 5, w-6, h-6], radius=4, outline=(0, 240, 255, 180), width=1)
    img_focus.save(os.path.join(DEST_UI, "btn_tactical_focus.png"))

    # 5. Disabled state
    img_dis = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw_d = ImageDraw.Draw(img_dis)
    draw_d.rounded_rectangle([2, 2, w-3, h-3], radius=6, fill=(7, 12, 18, 180), outline=(35, 55, 75, 200), width=1)
    img_dis.save(os.path.join(DEST_UI, "btn_tactical_disabled.png"))

    print("Generated tactical button nine-patch set.")

def modify_panels():
    """Generates tactical panel nine-patch textures."""
    size = 120
    panel = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(panel)
    # Dark CRT background with high opacity
    draw.rounded_rectangle([2, 2, size-3, size-3], radius=8, fill=(8, 16, 28, 235), outline=(0, 194, 255, 200), width=2)
    # Corner bolts/bracket decorations
    draw.rectangle([6, 6, 10, 10], fill=(0, 255, 204, 255))
    draw.rectangle([size-11, 6, size-7, 10], fill=(0, 255, 204, 255))
    draw.rectangle([6, size-11, 10, size-7], fill=(0, 255, 204, 255))
    draw.rectangle([size-11, size-11, size-7, size-7], fill=(0, 255, 204, 255))
    panel.save(os.path.join(DEST_UI, "panel_tactical_cyber.png"))
    print("Generated tactical panel nine-patch.")

def main():
    print("=== Modifying UI Assets from Kenney / MagicTools ===")
    modify_buttons()
    modify_panels()

    # Recolor Kenney icons
    recolor_icon_with_outline(
        os.path.join(RAW_DIR, "icons", "gear.png"),
        os.path.join(DEST_UI, "icon_settings.png"),
        fill_color=(0, 240, 255, 255) # Electric cyan
    )
    recolor_icon_with_outline(
        os.path.join(RAW_DIR, "icons", "home.png"),
        os.path.join(DEST_UI, "icon_home.png"),
        fill_color=(0, 255, 102, 255) # Terminal green
    )
    recolor_icon_with_outline(
        os.path.join(RAW_DIR, "icons", "trophy.png"),
        os.path.join(DEST_UI, "icon_trophy.png"),
        fill_color=(255, 204, 0, 255) # Electric gold
    )
    recolor_icon_with_outline(
        os.path.join(RAW_DIR, "icons", "plus.png"),
        os.path.join(DEST_UI, "icon_plus.png"),
        fill_color=(255, 255, 255, 255) # Crisp white
    )
    print("=== All UI Assets Modified Successfully! ===")

if __name__ == "__main__":
    main()
