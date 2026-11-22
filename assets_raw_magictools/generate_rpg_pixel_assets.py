import os
import math
from PIL import Image, ImageDraw

BASE_DIR = "C:/Users/WA/Documents/Patch_And_Ping_Game"
ASSETS_DIR = os.path.join(BASE_DIR, "assets")

CHAR_DIR = os.path.join(ASSETS_DIR, "sprites/characters")
ENV_DIR = os.path.join(ASSETS_DIR, "sprites/environment")
ITEMS_DIR = os.path.join(ASSETS_DIR, "sprites/items")
PORTRAITS_DIR = os.path.join(ASSETS_DIR, "sprites/portraits")

for d in [CHAR_DIR, ENV_DIR, ITEMS_DIR, PORTRAITS_DIR]:
    os.makedirs(d, exist_ok=True)

print("Directories prepared.")
