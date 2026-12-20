#!/usr/bin/env python3
"""1080x1920 @ 60fps platform guvenli alan cetvel videosu uretir."""
import os
import subprocess
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
OUT_DIR = ROOT / "TANITIM_VIDEOLARI" / "pilots"
OUT_DIR.mkdir(parents=True, exist_ok=True)
PNG_PATH = OUT_DIR / "_ruler_frame.png"
MP4_PATH = OUT_DIR / "00_guvenli_alan_cetveli_1080x1920_60fps.mp4"

W, H = 1080, 1920
BG = (15, 16, 19)
GRID_MAJOR = (90, 98, 112)
GRID_MINOR = (41, 45, 53)
ACCENT = (255, 106, 31)
GOLD = (242, 178, 51)
TEXT = (244, 241, 236)
MUTED = (180, 176, 168)

oswald_lg = ImageFont.truetype(str(ROOT / "assets/fonts/Oswald.ttf"), 42)
oswald_md = ImageFont.truetype(str(ROOT / "assets/fonts/Oswald.ttf"), 28)
rubik_sm = ImageFont.truetype(str(ROOT / "assets/fonts/Rubik.ttf"), 22)

img = Image.new("RGB", (W, H), BG)
draw = ImageDraw.Draw(img)

# 50px ve 100px izgaralar
for x in range(0, W + 1, 50):
    color = GRID_MAJOR if x % 100 == 0 else GRID_MINOR
    draw.line([(x, 0), (x, H)], fill=color, width=2 if x % 100 == 0 else 1)

for y in range(0, H + 1, 50):
    color = GRID_MAJOR if y % 100 == 0 else GRID_MINOR
    draw.line([(0, y), (W, y)], fill=color, width=2 if y % 100 == 0 else 1)

# Merkez eksenler
draw.line([(W // 2, 0), (W // 2, H)], fill=ACCENT, width=2)
draw.line([(0, H // 2), (W, H // 2)], fill=ACCENT, width=2)

# Ustten ve alttan mesafe etiketleri
for y in range(100, H, 100):
    from_bottom = H - y
    draw.rectangle([(8, y - 16), (175, y + 14)], fill=BG)
    draw.text((14, y - 14), f"Y:{y} / B:{from_bottom}", fill=TEXT if y % 200 == 0 else MUTED, font=rubik_sm)
    draw.rectangle([(W - 185, y - 16), (W - 8, y + 14)], fill=BG)
    draw.text((W - 179, y - 14), f"Y:{y} / B:{from_bottom}", fill=GOLD if from_bottom <= 500 else MUTED, font=rubik_sm)

# Soldan ve sagdan mesafe etiketleri
for x in range(100, W, 100):
    from_right = W - x
    draw.rectangle([(x - 42, 16), (x + 42, 46)], fill=BG)
    draw.text((x - 36, 18), f"X:{x}", fill=TEXT, font=rubik_sm)
    draw.rectangle([(x - 48, H - 52), (x + 48, H - 22)], fill=BG)
    draw.text((x - 42, H - 50), f"R:{from_right}", fill=GOLD if from_right <= 200 else MUTED, font=rubik_sm)

# Ortada bilgi kutusu
box = (190, 790, 890, 1130)
draw.rectangle(box, fill=(24, 26, 31), outline=ACCENT, width=3)
draw.text((230, 825), "GUVENLI ALAN CETVELI (1080x1920)", fill=TEXT, font=oswald_lg)
draw.text((230, 895), "Gizli (Unlisted / Private) yukleyip", fill=MUTED, font=oswald_md)
draw.text((230, 935), "TikTok, Reels ve Shorts arayuzunun", fill=MUTED, font=oswald_md)
draw.text((230, 975), "kapattigi Y / B / R degerlerini not edin.", fill=MUTED, font=oswald_md)
draw.text((230, 1040), "Y: ustten  |  B: alttan  |  R: sagdan (px)", fill=GOLD, font=rubik_sm)

img.save(PNG_PATH)

cmd = [
    "ffmpeg", "-y",
    "-loop", "1", "-framerate", "60", "-t", "10", "-i", str(PNG_PATH),
    "-f", "lavfi", "-t", "10", "-i", "anullsrc=r=48000:cl=stereo",
    "-c:v", "libx264", "-pix_fmt", "yuv420p", "-r", "60", "-crf", "18",
    "-c:a", "aac", "-b:a", "128k", "-shortest",
    str(MP4_PATH),
]
subprocess.run(cmd, check=True)
PNG_PATH.unlink(missing_ok=True)
print(f"OK: {MP4_PATH}")
