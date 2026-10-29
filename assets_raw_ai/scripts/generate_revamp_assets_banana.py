"""
Generator Aset Revamp Menu Utama - Patch & Ping: LAN Operations
Menggunakan Gemini Nano Banana via 9Router Gateway (port 20128)
Pemisahan ketat:
- Raw AI output: assets_raw_ai/sprites_raw/
- Processed game assets: assets/sprites/ui/
Bebas dari karakter emoji.
"""

import os
import sys
import io
import json
import base64
import urllib.request
import urllib.error
from PIL import Image, ImageEnhance, ImageOps

ROUTER_URL = "http://localhost:20128/v1/images/generations"
DEFAULT_MODEL = "antigravity/gemini-3.8-flash-high"

BASE_DIR = r"C:\Users\WA\Documents\Patch_And_Ping_Game"
RAW_DIR = os.path.join(BASE_DIR, "assets_raw_ai", "sprites_raw")
CURATED_DIR = os.path.join(BASE_DIR, "assets", "sprites", "ui")

os.makedirs(RAW_DIR, exist_ok=True)
os.makedirs(CURATED_DIR, exist_ok=True)

def generate_raw_image(prompt: str, filename: str) -> str:
    raw_path = os.path.join(RAW_DIR, filename)
    if os.path.exists(raw_path) and os.path.getsize(raw_path) > 10000:
        print(f"[SKIP] Raw sudah ada: {raw_path}")
        return raw_path
    print(f"[GEN] Mengirim prompt ke 9Router: {filename}...")
    
    payload = {
        "prompt": prompt,
        "model": DEFAULT_MODEL
    }
    
    req = urllib.request.Request(
        ROUTER_URL,
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json"}
    )
    
    try:
        with urllib.request.urlopen(req, timeout=120) as resp:
            data = json.loads(resp.read().decode("utf-8"))
            if "data" not in data or len(data["data"]) == 0:
                raise RuntimeError(f"Data gambar kosong untuk {filename}")
            
            b64_str = data["data"][0].get("b64_json")
            if not b64_str:
                raise RuntimeError(f"Field b64_json tidak ditemukan untuk {filename}")
                
            img_bytes = base64.b64decode(b64_str)
            img = Image.open(io.BytesIO(img_bytes))
            img.save(raw_path)
            print(f"[OK] Raw disimpan: {raw_path} ({img.size[0]}x{img.size[1]} px)")
            return raw_path
    except Exception as e:
        print(f"[ERROR] Gagal generate {filename}: {e}")
        return ""

def process_background(raw_file: str):
    if not os.path.exists(raw_file):
        return
    img = Image.open(raw_file).convert("RGB")
    # Resize ke resolusi native 1280x720 dengan rasio aspek pas
    target_w, target_h = 1280, 720
    img_ratio = img.width / img.height
    target_ratio = target_w / target_h
    
    if img_ratio > target_ratio:
        new_w = int(img.height * target_ratio)
        offset = (img.width - new_w) // 2
        img = img.crop((offset, 0, offset + new_w, img.height))
    else:
        new_h = int(img.width / target_ratio)
        offset = (img.height - new_h) // 2
        img = img.crop((0, offset, img.width, offset + new_h))
        
    img = img.resize((target_w, target_h), Image.Resampling.LANCZOS)
    
    # Berikan slight color grade dark slate/amber agar teks UI sangat kontras
    enhancer = ImageEnhance.Brightness(img)
    img = enhancer.enhance(0.75)
    
    out_path = os.path.join(CURATED_DIR, "menu_revamp_bg.png")
    img.save(out_path, format="PNG")
    print(f"[PROCESSED] Background tersimpan: {out_path} ({img.size})")

def process_tactical_buttons(raw_file: str):
    if not os.path.exists(raw_file):
        return
    img = Image.open(raw_file).convert("RGBA")
    
    # Ambil swatch/texture dari tengah untuk base tactical button
    # Normal State
    btn_w, btn_h = 280, 56
    
    # Buat button state normal: Dark slate metal, amber left-stripe, border
    normal = img.resize((btn_w, btn_h), Image.Resampling.LANCZOS)
    normal = ImageEnhance.Brightness(normal).enhance(0.85)
    out_norm = os.path.join(CURATED_DIR, "btn_tactical_normal.png")
    normal.save(out_norm, format="PNG")
    
    # Hover State: Amber glow border, brighter
    hover = ImageEnhance.Brightness(normal).enhance(1.3)
    enh_color = ImageEnhance.Color(hover)
    hover = enh_color.enhance(1.4)
    out_hov = os.path.join(CURATED_DIR, "btn_tactical_hover.png")
    hover.save(out_hov, format="PNG")
    
    # Pressed State: Inset, cyan tint
    pressed = ImageEnhance.Brightness(normal).enhance(0.7)
    out_press = os.path.join(CURATED_DIR, "btn_tactical_pressed.png")
    pressed.save(out_press, format="PNG")
    
    # Focus State: Bordered
    out_focus = os.path.join(CURATED_DIR, "btn_tactical_focus.png")
    hover.save(out_focus, format="PNG")
    print(f"[PROCESSED] Tactical Buttons tersimpan di: {CURATED_DIR}")

def process_monitor_and_schematic(raw_monitor: str, raw_schematic: str, raw_topology: str):
    # Monitor CRT frame
    if os.path.exists(raw_monitor):
        mon = Image.open(raw_monitor).convert("RGBA")
        mon = mon.resize((540, 360), Image.Resampling.LANCZOS)
        out_mon = os.path.join(CURATED_DIR, "crt_monitor_frame.png")
        mon.save(out_mon, format="PNG")
        print(f"[PROCESSED] CRT Monitor Frame tersimpan: {out_mon}")

    # Schematic blueprint
    if os.path.exists(raw_schematic):
        sch = Image.open(raw_schematic).convert("RGBA")
        sch = sch.resize((500, 310), Image.Resampling.LANCZOS)
        out_sch = os.path.join(CURATED_DIR, "rj45_schematic_blueprint.png")
        sch.save(out_sch, format="PNG")
        print(f"[PROCESSED] RJ45 Schematic tersimpan: {out_sch}")

    # Network topology
    if os.path.exists(raw_topology):
        topo = Image.open(raw_topology).convert("RGBA")
        topo = topo.resize((500, 310), Image.Resampling.LANCZOS)
        out_topo = os.path.join(CURATED_DIR, "network_topology_map.png")
        topo.save(out_topo, format="PNG")
        print(f"[PROCESSED] Network Topology tersimpan: {out_topo}")

def process_title_emblem(raw_title: str):
    if not os.path.exists(raw_title):
        return
    img = Image.open(raw_title).convert("RGBA")
    # Resize logo/emblem
    img = img.resize((380, 95), Image.Resampling.LANCZOS)
    out_title = os.path.join(CURATED_DIR, "game_title_emblem.png")
    img.save(out_title, format="PNG")
    print(f"[PROCESSED] Title Emblem tersimpan: {out_title}")

def main():
    print("==================================================")
    print("GENERASI ASET REVAMP DESAIN MENU UTAMA (NANO BANANA)")
    print("==================================================")
    
    # 1. Background Workstation
    raw_bg = generate_raw_image(
        "retro sci-fi tactical technician workstation background, server room terminal, 16-bit pixel art, CRT monitors on desk, rack servers with blinking LEDs, dark industrial slate and amber glow, Shenzhen IO and Hardspace Shipbreaker aesthetic, clean 1280x720 composition, widescreen cinematic interior, high detail pixel art",
        "raw_menu_revamp_bg.png"
    )
    process_background(raw_bg)
    
    # 2. Tactical Button Frame
    raw_btn = generate_raw_image(
        "game UI asset sprite, tactical sci-fi industrial button plate, pixel art, slate grey metal frame with hazard amber stripes and screw bolts, clean isolated on dark background, game development asset, high contrast",
        "raw_tactical_button.png"
    )
    process_tactical_buttons(raw_btn)
    
    # 3. CRT Monitor Frame
    raw_mon = generate_raw_image(
        "game UI asset, retro CRT computer monitor screen bezel frame, dark industrial metal chassis, corner mounting brackets, clean border asset for game UI, isolated on black background, pixel art aesthetic, Hardspace Shipbreaker and Signalis UI",
        "raw_crt_monitor_frame.png"
    )
    
    # 4. Schematic Blueprint
    raw_sch = generate_raw_image(
        "tactical technical blueprint schematic of an RJ-45 8P8C modular connector and CAT5e ethernet cable pinout, amber vector lines on dark navy grid, wire traces, engineering CAD style, pixel art industrial interface, clean scientific diagram",
        "raw_rj45_schematic.png"
    )
    
    # 5. Network Topology
    raw_topo = generate_raw_image(
        "tactical sci-fi network topology map diagram, local area network nodes connected by glowing data lines, PC terminal to patch panel to rack switch to server gateway, cyan and amber neon traces on dark slate grid, clean pixel art UI diagram",
        "raw_network_topology.png"
    )
    process_monitor_and_schematic(raw_mon, raw_sch, raw_topo)
    
    # 6. Title Emblem
    raw_title = generate_raw_image(
        "game logo badge emblem for Patch and Ping LAN Operations, tactical industrial military cyber font, crossed ethernet cables and ethernet plug icon, amber and cyan high contrast typography, pixel art logo, isolated on black background",
        "raw_game_title_emblem.png"
    )
    process_title_emblem(raw_title)
    
    print("==================================================")
    print("GENERASI ASET REVAMP NANO BANANA SELESAI")
    print("==================================================")

if __name__ == "__main__":
    main()
