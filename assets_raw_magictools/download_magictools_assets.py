#!/usr/bin/env python3
"""
download_magictools_assets.py
Download curated CC0 / open-source game development assets from MagicTools recommendations.
Separated into assets_raw_magictools/
"""
import urllib.request
import os
import sys

BASE_DIR = r"C:\Users\WA\Documents\Patch_And_Ping_Game\assets_raw_magictools"

DOWNLOAD_MANIFEST = {
    # Fonts
    "fonts/Kenney Future.ttf": "https://raw.githubusercontent.com/ereborstudios/kenney-fonts/main/Kenney%20Future.ttf",
    "fonts/Kenney Future Narrow.ttf": "https://raw.githubusercontent.com/ereborstudios/kenney-fonts/main/Kenney%20Future%20Narrow.ttf",
    "fonts/Kenney Blocks.ttf": "https://raw.githubusercontent.com/ereborstudios/kenney-fonts/main/Kenney%20Blocks.ttf",
    "fonts/Kenney Pixel Square.ttf": "https://raw.githubusercontent.com/ereborstudios/kenney-fonts/main/Kenney%20Pixel%20Square.ttf",
    "fonts/ShareTechMono-Regular.ttf": "https://raw.githubusercontent.com/google/fonts/main/ofl/sharetechmono/ShareTechMono-Regular.ttf",

    # Audio SFX (Kenney interface sounds & digital audio)
    "audio/sfx/click.ogg": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/audio/sfx/kenney-interface-sounds/click.ogg",
    "audio/sfx/ui_tap.ogg": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/audio/sfx/kenney-interface-sounds/ui_tap.ogg",
    "audio/sfx/place.ogg": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/audio/sfx/kenney-interface-sounds/place.ogg",
    "audio/sfx/error.ogg": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/audio/sfx/kenney-interface-sounds/error.ogg",
    "audio/sfx/invalid.ogg": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/audio/sfx/kenney-interface-sounds/invalid.ogg",
    "audio/sfx/win.ogg": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/audio/sfx/kenney-interface-sounds/win.ogg",
    "audio/sfx/tutorial_step.ogg": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/audio/sfx/kenney-interface-sounds/tutorial_step.ogg",
    "audio/sfx/combo.ogg": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/audio/sfx/kenney-digital-audio/combo.ogg",
    "audio/sfx/streak_1.ogg": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/audio/sfx/kenney-digital-audio/streak_1.ogg",
    "audio/sfx/line_clear.ogg": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/audio/sfx/kenney-digital-audio/line_clear.ogg",

    # Audio Music / BGM
    "audio/music/spacy_loop.ogg": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/audio/music/opengameart-electronicfreaker/spacy_loop.ogg",
    "audio/music/menu.ogg": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/audio/music/opengameart-wipics/menu.ogg",
    "audio/music/stage_2.ogg": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/audio/music/juhani-junkala/stage_2.ogg",

    # UI Textures & Icons (Kenney UI pack & Game Icons)
    "ui/button_rectangle_flat_blue.png": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/ui/kenney-ui-pack/button_rectangle_flat_blue.png",
    "ui/button_rectangle_depth_flat_blue.png": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/ui/kenney-ui-pack/button_rectangle_depth_flat_blue.png",
    "ui/panel_blue.png": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/ui/kenney-ui-pack-rpg-expansion/panel_blue.png",
    "icons/gear.png": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/ui/kenney-game-icons/gear.png",
    "icons/home.png": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/ui/kenney-game-icons/home.png",
    "icons/trophy.png": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/ui/kenney-game-icons/trophy.png",
    "icons/plus.png": "https://raw.githubusercontent.com/S3M1TR4SH/asset-library/main/ui/kenney-game-icons/plus.png",
}

def main():
    success_count = 0
    fail_count = 0
    headers = {"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64)"}

    for rel_path, url in DOWNLOAD_MANIFEST.items():
        dest = os.path.join(BASE_DIR, rel_path.replace("/", os.sep))
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        print(f"Downloading: {rel_path}...", end=" ", flush=True)
        try:
            req = urllib.request.Request(url, headers=headers)
            with urllib.request.urlopen(req, timeout=15) as resp:
                data = resp.read()
                if len(data) == 0:
                    raise ValueError("Empty response")
                with open(dest, "wb") as f:
                    f.write(data)
            print(f"OK ({len(data)} bytes)")
            success_count += 1
        except Exception as e:
            print(f"FAILED ({e})")
            fail_count += 1

    print(f"\nDownload summary: {success_count} succeeded, {fail_count} failed.")
    return 0 if fail_count == 0 else 1

if __name__ == "__main__":
    sys.exit(main())
