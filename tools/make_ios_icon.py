from PIL import Image, ImageDraw
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(ROOT), "MultiLapTimer", "tools"))

import make_icons as art  # noqa: E402

OUT = os.path.join(ROOT, "MultiLapTimer", "Sources", "Assets.xcassets", "AppIcon.appiconset")
os.makedirs(OUT, exist_ok=True)


def render(size):
    scale = 4
    big = size * scale
    img = Image.new("RGBA", (big, big), (5, 8, 11, 255))
    draw = ImageDraw.Draw(img)
    # A soft cyan edge and the three-panel stopwatch artwork.
    draw.rounded_rectangle(
        [big * 0.02, big * 0.02, big * 0.98, big * 0.98],
        radius=big * 0.21,
        fill=(6, 12, 17, 255),
        outline=(18, 49, 58, 255),
        width=max(2, big // 180),
    )
    art.draw_art(draw, big / 2, big / 2, big * 0.64, plus=True)
    return img.resize((size, size), Image.LANCZOS).convert("RGB")


SPECS = [
    ("icon-20@2x.png", 40, "20x20", "2x", "iphone"),
    ("icon-20@3x.png", 60, "20x20", "3x", "iphone"),
    ("icon-29@2x.png", 58, "29x29", "2x", "iphone"),
    ("icon-29@3x.png", 87, "29x29", "3x", "iphone"),
    ("icon-40@2x.png", 80, "40x40", "2x", "iphone"),
    ("icon-40@3x.png", 120, "40x40", "3x", "iphone"),
    ("icon-60@2x.png", 120, "60x60", "2x", "iphone"),
    ("icon-60@3x.png", 180, "60x60", "3x", "iphone"),
    ("icon-76@1x.png", 76, "76x76", "1x", "ipad"),
    ("icon-76@2x.png", 152, "76x76", "2x", "ipad"),
    ("icon-83.5@2x.png", 167, "83.5x83.5", "2x", "ipad"),
    ("icon-1024.png", 1024, "1024x1024", "1x", "ios-marketing"),
]


def main():
    cache = {}
    images = []
    for filename, size, size_name, scale, idiom in SPECS:
        if size not in cache:
            cache[size] = render(size)
        cache[size].save(os.path.join(OUT, filename), "PNG")
        images.append({
            "filename": filename,
            "idiom": idiom,
            "scale": scale,
            "size": size_name,
        })
    contents = {"images": images, "info": {"author": "xcode", "version": 1}}
    with open(os.path.join(OUT, "Contents.json"), "w", encoding="utf-8") as handle:
        json.dump(contents, handle, indent=2)
        handle.write("\n")
    print("wrote", len(images), "icons to", OUT)


if __name__ == "__main__":
    main()
