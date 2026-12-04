"""Generate launcher icons from assets/images/app_icon.png (exported from Hisvo-Logo.pdf)."""

from __future__ import annotations

import json
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "assets" / "images" / "app_icon.png"
PDF = ROOT / "Hisvo-Logo.pdf"
RES = ROOT / "android" / "app" / "src" / "main" / "res"
IOS_SET = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
IOS_LAUNCH = ROOT / "ios" / "Runner" / "Assets.xcassets" / "LaunchImage.imageset"
SPLASH_DRAWABLE = ROOT / "android" / "app" / "src" / "main" / "res" / "drawable-nodpi" / "splash_logo.png"

SPLASH_LOGO_PX = 192
IOS_LAUNCH_SIZES = {
    "LaunchImage.png": 128,
    "LaunchImage@2x.png": 256,
    "LaunchImage@3x.png": 384,
}

LEGACY = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}

FOREGROUND = {
    "mipmap-mdpi": 108,
    "mipmap-hdpi": 162,
    "mipmap-xhdpi": 216,
    "mipmap-xxhdpi": 324,
    "mipmap-xxxhdpi": 432,
}


def resize_square(img: Image.Image, size: int) -> Image.Image:
    return img.resize((size, size), Image.Resampling.LANCZOS)


def export_pdf_to_png() -> None:
    if not PDF.exists():
        return
    try:
        import pymupdf
    except ImportError:
        return
    doc = pymupdf.open(PDF)
    page = doc[0]
    zoom = 1024 / page.rect.width
    pix = page.get_pixmap(matrix=pymupdf.Matrix(zoom, zoom), alpha=True)
    SRC.parent.mkdir(parents=True, exist_ok=True)
    pix.save(SRC)
    print("Exported", PDF, "to", SRC)


def generate_splash_assets(base: Image.Image) -> None:
    SPLASH_DRAWABLE.parent.mkdir(parents=True, exist_ok=True)
    resize_square(base, SPLASH_LOGO_PX).save(SPLASH_DRAWABLE)
    print("Android splash logo:", SPLASH_DRAWABLE)

    if not IOS_LAUNCH.exists():
        return
    flat = Image.new("RGBA", base.size, (255, 255, 255, 255))
    flat.alpha_composite(base)
    rgb = flat.convert("RGB")
    for filename, px in IOS_LAUNCH_SIZES.items():
        resize_square(rgb, px).save(IOS_LAUNCH / filename)
    print("iOS LaunchImage updated")


def generate_ios(base: Image.Image) -> None:
    contents_path = IOS_SET / "Contents.json"
    if not contents_path.exists():
        return
    data = json.loads(contents_path.read_text(encoding="utf-8"))
    flat = Image.new("RGBA", base.size, (255, 255, 255, 255))
    flat.alpha_composite(base)
    rgb = flat.convert("RGB")
    for entry in data.get("images", []):
        filename = entry.get("filename")
        if not filename:
            continue
        size = float(entry["size"].split("x")[0])
        scale = int(entry.get("scale", "1x").replace("x", ""))
        px = round(size * scale)
        resize_square(rgb, px).save(IOS_SET / filename)
    print("iOS AppIcon updated")


def main() -> None:
    if not SRC.exists():
        export_pdf_to_png()
    if not SRC.exists():
        raise SystemExit(f"Missing source icon: {SRC}")
    base = Image.open(SRC).convert("RGBA")

    for folder, px in LEGACY.items():
        out_dir = RES / folder
        out_dir.mkdir(parents=True, exist_ok=True)
        resize_square(base, px).save(out_dir / "ic_launcher.png")

    for folder, px in FOREGROUND.items():
        out_dir = RES / folder
        out_dir.mkdir(parents=True, exist_ok=True)
        resize_square(base, px).save(out_dir / "ic_launcher_foreground.png")

    anydpi = RES / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    launcher_xml = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
"""
    (anydpi / "ic_launcher.xml").write_text(launcher_xml, encoding="utf-8")
    (anydpi / "ic_launcher_round.xml").write_text(launcher_xml, encoding="utf-8")

    values = RES / "values"
    values.mkdir(parents=True, exist_ok=True)
    colors_path = values / "colors.xml"
    colors_xml = """<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#FFFFFF</color>
</resources>
"""
    colors_path.write_text(colors_xml, encoding="utf-8")
    print("Android launcher icons updated from", SRC)
    generate_splash_assets(base)
    generate_ios(base)


if __name__ == "__main__":
    main()