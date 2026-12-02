"""Builds Play Store graphics from the raw screenshots.

    flutter test tool/store/screenshots_test.dart
    python tool/store/compose.py

Writes to store/android/:
  icon-512.png            512x512 app icon
  feature-graphic.png     1024x500 feature graphic
  phone/0N_*.png          1080x1920 captioned phone screenshots
  foldable/0N_*.png       foldable screenshots (1:1, 4:3, 10:16, 3:4), checked
                          against Play's foldable rules
"""
import os
from fractions import Fraction
import shutil
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
RAW = ROOT / "build/store/raw"
OUT = ROOT / "store/android"
FONTS = Path(shutil.which("flutter")).resolve().parent / "cache/artifacts/material_fonts"

TEAL_TOP = (15, 185, 160)
TEAL_BOTTOM = (10, 63, 72)
CORAL = (255, 122, 89)

SHOTS = [
    ("01_result_light", "Split any bill\nin seconds"),
    ("02_custom_tip_light", "Pick a tip or\nset your own"),
    ("03_result_dark", "Round up to\nwhole amounts"),
    ("04_currency_dark", "Works in your\ncurrency"),
]


def font(weight: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONTS / f"roboto-{weight}.ttf"), size)


def gradient(w: int, h: int, top=TEAL_TOP, bottom=TEAL_BOTTOM) -> Image.Image:
    g = Image.new("RGB", (1, h))
    for y in range(h):
        t = y / max(h - 1, 1)
        g.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)))
    return g.resize((w, h))


def rounded(img: Image.Image, radius: int) -> Image.Image:
    mask = Image.new("L", img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, *img.size), radius, fill=255)
    out = img.convert("RGBA")
    out.putalpha(mask)
    return out


def shadow(size, radius, blur=40, offset=(0, 24), alpha=110):
    w, h = size
    pad = blur * 3
    s = Image.new("RGBA", (w + pad * 2, h + pad * 2), (0, 0, 0, 0))
    ImageDraw.Draw(s).rounded_rectangle(
        (pad, pad, pad + w, pad + h), radius, fill=(0, 0, 0, alpha)
    )
    return s.filter(ImageFilter.GaussianBlur(blur)), (pad - offset[0], pad - offset[1])


def phone_shot(raw: Path, caption: str, dest: Path):
    W, H = 1080, 1920
    canvas = gradient(W, H).convert("RGBA")
    d = ImageDraw.Draw(canvas)

    title = font("black", 92)
    y = 120
    for line in caption.split("\n"):
        tw = d.textlength(line, font=title)
        d.text(((W - tw) / 2, y), line, font=title, fill="white")
        y += 108
    d.rounded_rectangle(((W - 120) / 2, y + 26, (W + 120) / 2, y + 40), 7, fill=CORAL)

    shot = Image.open(raw).convert("RGB")
    sw = 800
    shot = shot.resize((sw, round(shot.height * sw / shot.width)), Image.LANCZOS)
    top = y + 100
    shot = shot.crop((0, 0, sw, min(shot.height, H - top + 60)))
    r = 56
    sh, (ox, oy) = shadow(shot.size, r)
    x = (W - sw) // 2
    canvas.alpha_composite(sh, (x - ox, top - oy))
    canvas.alpha_composite(rounded(shot, r), (x, top))
    canvas.convert("RGB").save(dest, optimize=True)


def icon():
    src = Image.open(ROOT / "assets/icon/icon.png").convert("RGB")
    src.resize((512, 512), Image.LANCZOS).save(OUT / "icon-512.png", optimize=True)


def feature_graphic():
    W, H = 1024, 500
    canvas = gradient(W, H, top=(14, 150, 132), bottom=TEAL_BOTTOM).convert("RGBA")
    d = ImageDraw.Draw(canvas)
    # Soft decorative circles, echoing the app's hero card.
    deco = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dd = ImageDraw.Draw(deco)
    dd.ellipse((640, -160, 1140, 340), fill=(255, 255, 255, 22))
    dd.ellipse((-120, 330, 260, 710), fill=(255, 255, 255, 16))
    canvas.alpha_composite(deco)

    ic = Image.open(ROOT / "assets/icon/icon.png").convert("RGB").resize((150, 150), Image.LANCZOS)
    sh, (ox, oy) = shadow(ic.size, 36, blur=24, offset=(0, 14), alpha=120)
    canvas.alpha_composite(sh, (80 - ox, 175 - oy))
    canvas.alpha_composite(rounded(ic, 36), (80, 175))

    d.text((268, 160), "Tippora", font=font("black", 104), fill="white")
    d.text((272, 288), "Split smart, tip right.", font=font("medium", 40), fill=(220, 245, 240))
    d.rounded_rectangle((272, 352, 362, 362), 5, fill=CORAL)
    canvas.convert("RGB").save(OUT / "feature-graphic.png", optimize=True)


FOLD_ALLOWED = {Fraction(a, b) for a, b in
                [(4, 3), (3, 4), (16, 10), (10, 16), (1, 1), (16, 9), (9, 16)]}
FOLD_REQUIRED = {"1:1 unfolded": Fraction(1, 1), "4:3 unfolded": Fraction(4, 3),
                 "10:16 folded": Fraction(10, 16)}


def foldable():
    """Flattens the raw foldable renders to RGB and checks Play's rules:
    allowed ratios, each side 960-3840 px, up to 8 MB, 3-8 images, and the
    required 1:1, 4:3 and 10:16 shots."""
    src = sorted((RAW / "foldable").glob("*.png"))
    dest = OUT / "foldable"
    shutil.rmtree(dest, ignore_errors=True)
    dest.mkdir(parents=True)
    ratios = []
    for raw in src:
        im = Image.open(raw).convert("RGB")
        w, h = im.size
        ratio = Fraction(w, h)
        if ratio not in FOLD_ALLOWED:
            raise SystemExit(f"{raw.name}: ratio {w}x{h} is not allowed for foldables")
        if not all(960 <= side <= 3840 for side in (w, h)):
            raise SystemExit(f"{raw.name}: each side must be 960-3840 px (got {w}x{h})")
        out = dest / raw.name
        im.save(out, optimize=True)
        if out.stat().st_size > 8 * 1024 * 1024:
            raise SystemExit(f"{raw.name}: over 8 MB")
        ratios.append(ratio)
    if not 3 <= len(ratios) <= 8:
        raise SystemExit(f"need 3-8 foldable screenshots, found {len(ratios)}")
    missing = [name for name, r in FOLD_REQUIRED.items() if r not in ratios]
    if missing:
        raise SystemExit("missing required foldable screenshots: " + ", ".join(missing))


def main():
    (OUT / "phone").mkdir(parents=True, exist_ok=True)
    icon()
    feature_graphic()
    for name, caption in SHOTS:
        phone_shot(RAW / f"{name}.png", caption, OUT / "phone" / f"{name}.png")
    foldable()
    for p in sorted(OUT.rglob("*.png")):
        with Image.open(p) as im:
            print(f"{p.relative_to(ROOT)}  {im.size[0]}x{im.size[1]}  {os.path.getsize(p)//1024} KB")


if __name__ == "__main__":
    main()
