"""Compose Claim Deck store graphics from raw simulator captures.

Usage: python3 tool/compose_store.py .   (needs Pillow; reads store_assets/raw/)
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(sys.argv[1])
RAW = ROOT / "store_assets" / "raw"
OUT = ROOT / "store_assets"
FONTS = Path.home() / "fvm/versions/stable/bin/cache/artifacts/material_fonts"

NAVY = (31, 42, 107)
NAVY_DEEP = (16, 21, 64)
INDIGO = (63, 75, 201)
VIOLET = (108, 76, 214)
GOLD = (246, 195, 68)
WHITE = (255, 255, 255)

SHOTS = [
    ("01_home", "Fresh gifts every day", "New boosters, coins and spins daily"),
    ("02_details", "Claim in one tap", "See views, shares and time left"),
    ("03_more", "Never miss a drop", "Every active reward, newest first"),
    ("04_history", "Track what you claimed", "All your claimed rewards in one list"),
    ("05_settings_dark", "Dark mode and reminders", "Plus English and Khmer"),
]


def font(name, size):
    return ImageFont.truetype(str(FONTS / f"Roboto-{name}.ttf"), size)


def gradient(w, h, top, bottom, accent=None):
    """Vertical gradient with an optional soft radial accent at the top right."""
    base = Image.new("RGB", (w, h))
    px = base.load()
    for y in range(h):
        t = y / max(h - 1, 1)
        c = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        for x in range(w):
            px[x, y] = c
    if accent:
        glow = Image.new("L", (w, h), 0)
        d = ImageDraw.Draw(glow)
        r = int(w * 0.6)
        d.ellipse((w - r, -r // 2, w + r, r + r // 2), fill=120)
        glow = glow.filter(ImageFilter.GaussianBlur(w // 6))
        base = Image.composite(Image.new("RGB", (w, h), accent), base, glow)
    return base


def rounded(img, radius):
    mask = Image.new("L", img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, *img.size), radius, fill=255)
    out = img.convert("RGBA")
    out.putalpha(mask)
    return out


def phone(shot, width):
    """Screenshot inside a thin dark bezel with rounded corners."""
    bezel = max(10, width // 60)
    sw = width - 2 * bezel
    sh = round(shot.height * sw / shot.width)
    screen = rounded(shot.resize((sw, sh), Image.LANCZOS), radius=int(sw * 0.085))
    body = Image.new("RGBA", (width, sh + 2 * bezel), (0, 0, 0, 0))
    ImageDraw.Draw(body).rounded_rectangle(
        (0, 0, body.width - 1, body.height - 1),
        int(width * 0.1),
        fill=(10, 13, 40, 255),
        outline=(90, 100, 190, 255),
        width=max(2, width // 400),
    )
    body.alpha_composite(screen, (bezel, bezel))
    return body


def paste_with_shadow(canvas, obj, xy, blur, offset=(0, 0), opacity=110):
    shadow = Image.new("RGBA", (obj.width + blur * 4, obj.height + blur * 4), (0, 0, 0, 0))
    alpha = obj.split()[-1].point(lambda a: opacity if a else 0)
    shadow.paste((5, 8, 30, 255), (blur * 2, blur * 2), alpha)
    shadow = shadow.filter(ImageFilter.GaussianBlur(blur))
    canvas.alpha_composite(
        shadow, (xy[0] - blur * 2 + offset[0], xy[1] - blur * 2 + offset[1])
    )
    canvas.alpha_composite(obj, xy)


def centered(draw, text, y, fnt, fill, width):
    w = draw.textlength(text, font=fnt)
    draw.text(((width - w) / 2, y), text, font=fnt, fill=fill)


def screenshot(raw, title, sub, size, out):
    w, h = size
    canvas = gradient(w, h, NAVY_DEEP, INDIGO, accent=VIOLET).convert("RGBA")
    d = ImageDraw.Draw(canvas)
    title_px = int(w * 0.083)
    while d.textlength(title, font=font("Black", title_px)) > w * 0.86:
        title_px -= 2
    sub_px = int(w * 0.042)
    top = int(h * 0.055)
    centered(d, title, top, font("Black", title_px), WHITE, w)
    centered(d, sub, top + int(title_px * 1.3), font("Medium", sub_px), GOLD, w)
    caption_bottom = top + int(title_px * 1.3) + int(sub_px * 1.6)
    margin = int(h * 0.035)
    avail_h = h - caption_bottom - margin - int(h * 0.02)
    shot = Image.open(raw).convert("RGB")
    # Fit the phone in the space under the caption.
    pw = int(w * 0.84)
    while True:
        dev = phone(shot, pw)
        if dev.height <= avail_h:
            break
        pw -= 8
    x = (w - dev.width) // 2
    y = caption_bottom + margin
    paste_with_shadow(canvas, dev, (x, y), blur=max(12, w // 45), offset=(0, w // 60))
    canvas.convert("RGB").save(out, optimize=True)


def feature_graphic(out):
    w, h = 1024, 500
    canvas = gradient(w, h, NAVY_DEEP, INDIGO, accent=VIOLET).convert("RGBA")
    d = ImageDraw.Draw(canvas)
    icon = Image.open(ROOT / "assets/images/app_icon.png").convert("RGB")
    icon = rounded(icon.resize((150, 150), Image.LANCZOS), 34)
    paste_with_shadow(canvas, icon, (64, 92), blur=14, offset=(0, 6))
    d.text((64, 268), "Claim Deck", font=font("Black", 76), fill=WHITE)
    d.text((66, 360), "Daily game rewards,", font=font("Medium", 34), fill=GOLD)
    d.text((66, 402), "claimed in one tap", font=font("Medium", 34), fill=GOLD)
    shot = Image.open(RAW / "01_home.png").convert("RGB")
    dev = phone(shot, 300)
    dev = dev.rotate(-8, resample=Image.BICUBIC, expand=True)
    paste_with_shadow(canvas, dev, (600, 40), blur=16, offset=(0, 8))
    dev2 = phone(Image.open(RAW / "06_home_dark.png").convert("RGB"), 260)
    dev2 = dev2.rotate(6, resample=Image.BICUBIC, expand=True)
    paste_with_shadow(canvas, dev2, (800, 110), blur=16, offset=(0, 8))
    canvas.convert("RGB").save(out, optimize=True)


def main():
    ios_dir = OUT / "ios" / "screenshots"
    play_dir = OUT / "android" / "screenshots"
    ios_dir.mkdir(parents=True, exist_ok=True)
    play_dir.mkdir(parents=True, exist_ok=True)
    for i, (name, title, sub) in enumerate(SHOTS, 1):
        raw = RAW / f"{name}.png"
        screenshot(raw, title, sub, (1320, 2868), ios_dir / f"{i:02d}_{name[3:]}_1320x2868.png")
        screenshot(raw, title, sub, (1080, 1920), play_dir / f"{i:02d}_{name[3:]}_1080x1920.png")
    feature_graphic(OUT / "android" / "feature-graphic-1024x500.png")
    icon = Image.open(ROOT / "assets/images/app_icon.png").convert("RGBA")
    icon.resize((512, 512), Image.LANCZOS).save(OUT / "android" / "icon-512.png", optimize=True)
    print("done")


if __name__ == "__main__":
    main()
