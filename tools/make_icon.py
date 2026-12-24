#!/usr/bin/env python3
"""Generator ikon aplikasi RPG Mancing (1024 -> semua ukuran Android & Web)."""
import math
import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

S = 1024
OUT = os.path.join(os.path.dirname(__file__), "..")
FONT_B = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def make_icon(size=S, maskable=False):
    img = Image.new("RGBA", (S, S), (6, 27, 45, 255))
    d = ImageDraw.Draw(img)
    # gradient laut
    top, bot = (6, 27, 45), (12, 118, 150)
    for y in range(S):
        t = y / (S - 1)
        d.line([(0, y), (S, y)], fill=lerp(top, bot, t ** 1.2))

    # cahaya matahari / glow kanan atas
    glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((620, 40, 1000, 420), fill=(120, 240, 220, 70))
    glow = glow.filter(ImageFilter.GaussianBlur(80))
    img.alpha_composite(glow)

    d = ImageDraw.Draw(img)
    # bingkai rounded
    if not maskable:
        d.rounded_rectangle((28, 28, S - 28, S - 28), radius=210,
                            outline=(127, 240, 224, 150), width=10)

    # gelombang laut
    for k, (y0, alpha, amp) in enumerate([(700, 90, 26), (790, 110, 22), (880, 150, 18)]):
        pts = []
        for x in range(0, S + 1, 8):
            y = y0 + math.sin((x / S) * math.pi * 4 + k * 1.3) * amp
            pts.append((x, y))
        layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        ImageDraw.Draw(layer).line(pts, fill=(53, 208, 186, alpha), width=16, joint="curve")
        img.alpha_composite(layer)

    d = ImageDraw.Draw(img)
    scale = 0.78 if maskable else 1.0
    cx, cy = S // 2, int(S * 0.46)

    def P(x, y):
        return (cx + (x - 512) * scale, cy + (y - 470) * scale)

    # ekor ikan (kiri)
    tail = [P(250, 470), P(110, 350), P(150, 470), P(110, 590)]
    d.polygon(tail, fill=(255, 148, 38, 255))
    d.line([P(250, 470), P(110, 350)], fill=(255, 200, 90, 255), width=6)
    d.line([P(250, 470), P(110, 590)], fill=(255, 200, 90, 255), width=6)

    # sirip atas
    d.polygon([P(430, 335), P(500, 230), P(590, 330)], fill=(255, 170, 60, 255))
    d.polygon([P(470, 570), P(520, 660), P(590, 575)], fill=(255, 150, 40, 255))

    # badan ikan
    body_box = [P(240, 320), P(800, 620)]
    d.ellipse(body_box, fill=(255, 160, 45, 255))
    # belly terang
    d.ellipse([P(330, 470), P(770, 600)], fill=(255, 226, 160, 255))
    # highlight punggung
    hl = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(hl).ellipse([P(330, 345), P(700, 440)], fill=(255, 235, 180, 140))
    hl = hl.filter(ImageFilter.GaussianBlur(24))
    img.alpha_composite(hl)
    d = ImageDraw.Draw(img)

    # sisik
    for i in range(4):
        for j in range(3):
            x = 360 + i * 86 + (j % 2) * 26
            y = 430 + j * 44
            p = P(x, y)
            r = 22 * scale
            d.arc([p[0] - r, p[1] - r, p[0] + r, p[1] + r], 20, 160,
                  fill=(255, 200, 110, 160), width=5)

    # mata
    ex, ey = P(680, 430)
    r = 34 * scale
    d.ellipse([ex - r, ey - r, ex + r, ey + r], fill=(255, 255, 255, 255))
    r2 = 18 * scale
    d.ellipse([ex - r2 + 6 * scale, ey - r2, ex + r2 + 6 * scale, ey + r2],
              fill=(10, 25, 40, 255))
    r3 = 7 * scale
    d.ellipse([ex - r3 + 12 * scale, ey - r3 - 6 * scale, ex + r3 + 12 * scale, ey + r3 - 6 * scale],
              fill=(255, 255, 255, 255))

    # mulut
    mx, my = P(770, 505)
    d.arc([mx - 34 * scale, my - 26 * scale, mx + 34 * scale, my + 26 * scale],
          20, 150, fill=(140, 60, 10, 255), width=int(8 * scale))

    # gelembung
    for (bx, by, br) in [(800, 320, 16), (850, 250, 22), (790, 200, 12)]:
        p = P(bx, by)
        d.ellipse([p[0] - br, p[1] - br, p[0] + br, p[1] + br],
                  outline=(210, 250, 245, 200), width=5)

    # kail / hook membentang dari atas
    hx, hy = P(600, 190)
    hx, hy = hx, hy
    d.line([(S // 2 + 40, 20), (hx, hy)], fill=(240, 250, 255, 230), width=7)
    hook_r = 34 * scale
    d.arc([hx - hook_r, hy, hx + hook_r, hy + 2 * hook_r], 300, 170,
          fill=(240, 250, 255, 240), width=int(10 * scale))
    d.line([(hx - hook_r, hy + hook_r), (hx - hook_r - 6, hy + hook_r + 20 * scale)],
           fill=(240, 250, 255, 240), width=int(10 * scale))

    # sparkle
    for (sx, sy, sr) in [(260, 220, 10), (920, 600, 9), (150, 640, 7), (880, 430, 6)]:
        d.ellipse([sx - sr, sy - sr, sx + sr, sy + sr], fill=(255, 255, 255, 190))

    # teks
    try:
        fs = int(112 * scale)
        font = ImageFont.truetype(FONT_B, fs)
        text = "RPG MANCING"
        tb = d.textbbox((0, 0), text, font=font)
        tw = tb[2] - tb[0]
        ty = int(S * 0.855) if not maskable else int(S * 0.80)
        tx = (S - tw) // 2
        d.text((tx + 4, ty + 6), text, font=font, fill=(0, 0, 0, 180))
        d.text((tx, ty), text, font=font, fill=(255, 255, 255, 255))
    except Exception as e:
        print("font err", e)
    return img


def save_all():
    icon = make_icon()
    assets = os.path.join(OUT, "assets", "icon")
    os.makedirs(assets, exist_ok=True)
    icon.resize((512, 512), Image.LANCZOS).save(os.path.join(assets, "icon.png"))

    mips = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    for d, px in mips.items():
        p = os.path.join(OUT, "android", "app", "src", "main", "res", f"mipmap-{d}", "ic_launcher.png")
        icon.resize((px, px), Image.LANCZOS).save(p)

    # web
    icon.resize((192, 192), Image.LANCZOS).save(os.path.join(OUT, "web", "icons", "Icon-192.png"))
    icon.resize((512, 512), Image.LANCZOS).save(os.path.join(OUT, "web", "icons", "Icon-512.png"))
    mask = make_icon(maskable=True)
    mask.resize((192, 192), Image.LANCZOS).save(os.path.join(OUT, "web", "icons", "Icon-maskable-192.png"))
    mask.resize((512, 512), Image.LANCZOS).save(os.path.join(OUT, "web", "icons", "Icon-maskable-512.png"))
    icon.resize((64, 64), Image.LANCZOS).save(os.path.join(OUT, "web", "favicon.png"))
    print("ikon dibuat")


if __name__ == "__main__":
    save_all()
