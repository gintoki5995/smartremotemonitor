#!/usr/bin/env python3
"""Rebuild every Windows/Android/macOS icon from res/icon.png (1024x1024). Needs Pillow.

The vector copies (flutter/assets/icon.svg, res/logo.svg, res/scalable.svg) are replaced by hand.
"""
from pathlib import Path

from PIL import Image

root = Path(__file__).resolve().parent.parent
src = Image.open(root / "res/icon.png").convert("RGBA")
assert src.width == src.height >= 432, "res/icon.png must be square and at least 432px"


def save(path, size, scale=1.0, white=False):
    inner = src.resize((round(size * scale),) * 2, Image.LANCZOS)
    if white:  # Android status bar icons only keep the alpha channel
        light = inner.convert("L").point(lambda v: 255 if v > 200 else 0)
        mask = Image.new("L", inner.size)
        mask.paste(light, mask=inner.getchannel("A"))
        inner = Image.new("RGBA", inner.size, "white")
        inner.putalpha(mask)
    out = Image.new("RGBA", (size, size))
    out.paste(inner, ((size - inner.width) // 2,) * 2)
    out.save(root / path)


for name, size in {"32x32": 32, "64x64": 64, "128x128": 128, "128x128@2x": 256}.items():
    save(f"res/{name}.png", size)
save("fastlane/metadata/android/en-US/images/icon.png", 256)

ico = [(s, s) for s in (16, 20, 24, 32, 40, 48, 64, 128, 256)]
src.save(root / "res/icon.ico", sizes=ico)
src.save(root / "flutter/windows/runner/resources/app_icon.ico", sizes=ico)
src.save(root / "res/tray-icon.ico", sizes=[(32, 32)], bitmap_format="bmp")

for dpi, k in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
    d = f"flutter/android/app/src/main/res/mipmap-{dpi}"
    save(f"{d}/ic_launcher.png", int(48 * k))
    save(f"{d}/ic_launcher_round.png", int(48 * k))
    save(f"{d}/ic_launcher_foreground.png", int(108 * k), scale=0.6)  # adaptive icon safe zone
    save(f"{d}/ic_stat_logo.png", int(24 * k), white=True)

save("res/mac-icon.png", 1024, scale=0.86)  # Apple leaves a margin around the tile
Image.open(root / "res/mac-icon.png").save(root / "flutter/macos/Runner/AppIcon.icns")
save("res/mac-tray-dark-x2.png", 60, scale=1.3, white=True)  # template image, only alpha counts
