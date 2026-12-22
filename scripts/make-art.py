#!/usr/bin/env python3
"""Generate GreyStation PS4 package artwork without upstream DuckStation branding."""
import os
import sys
import math
from PIL import Image, ImageDraw, ImageFilter, ImageFont

out = sys.argv[1]
os.makedirs(out, exist_ok=True)

def font(size, bold=True):
    candidates = (
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/TTF/DejaVuSans-Bold.ttf" if bold else "/usr/share/fonts/TTF/DejaVuSans.ttf",
    )
    for path in candidates:
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()

def background(w, h):
    img = Image.new("RGB", (w, h))
    px = img.load()
    for y in range(h):
        t = y / max(1, h - 1)
        for x in range(w):
            glow = max(0.0, 1.0 - math.sqrt(((x / w) - .72) ** 2 + ((y / h) - .28) ** 2) * 1.25)
            px[x, y] = (int(13 + 19*t + 15*glow), int(17 + 22*t + 28*glow), int(27 + 33*t + 55*glow))
    return img

def draw_disc(draw, cx, cy, radius, scale=1.0):
    draw.ellipse((cx-radius, cy-radius, cx+radius, cy+radius), fill=(177, 190, 207), outline=(238, 243, 250), width=max(1, int(3*scale)))
    draw.ellipse((cx-radius*.78, cy-radius*.78, cx+radius*.78, cy+radius*.78), outline=(95, 117, 145), width=max(1, int(2*scale)))
    draw.ellipse((cx-radius*.48, cy-radius*.48, cx+radius*.48, cy+radius*.48), fill=(46, 60, 82), outline=(210, 220, 232), width=max(1, int(2*scale)))
    draw.ellipse((cx-radius*.12, cy-radius*.12, cx+radius*.12, cy+radius*.12), fill=(15, 20, 30), outline=(220, 228, 238), width=max(1, int(2*scale)))
    draw.arc((cx-radius*.9, cy-radius*.9, cx+radius*.9, cy+radius*.9), 205, 325, fill=(117, 181, 232), width=max(2, int(5*scale)))

def make_icon():
    im = background(512, 512).convert("RGBA")
    d = ImageDraw.Draw(im)
    draw_disc(d, 256, 210, 154, 1.0)
    # A clean G mark on the disc hub.
    d.rounded_rectangle((208, 162, 304, 258), radius=25, fill=(24, 34, 50), outline=(133, 188, 231), width=5)
    d.text((256, 209), "G", font=font(76), fill=(235, 242, 250), anchor="mm")
    d.text((256, 414), "GREYSTATION", font=font(39), fill=(245, 248, 252), anchor="mm", stroke_width=1, stroke_fill=(15, 20, 30))
    im.convert("RGB").save(os.path.join(out, "icon0.png"), quality=95)
    resource_dir = os.path.join(os.path.dirname(out), "resources", "images")
    os.makedirs(resource_dir, exist_ok=True)
    im.convert("RGB").save(os.path.join(resource_dir, "greystation.png"), quality=95)

def make_banner(path, subtitle=True):
    im = background(1920, 1080).convert("RGBA")
    d = ImageDraw.Draw(im)
    # Large restrained disc mark on the left, with a soft halo.
    halo = Image.new("RGBA", im.size, (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    hd.ellipse((210, 170, 950, 910), fill=(75, 135, 205, 48))
    halo = halo.filter(ImageFilter.GaussianBlur(75))
    im = Image.alpha_composite(im, halo)
    d = ImageDraw.Draw(im)
    draw_disc(d, 580, 535, 300, 1.7)
    d.rounded_rectangle((482, 437, 678, 633), radius=48, fill=(24, 34, 50), outline=(133, 188, 231), width=8)
    d.text((580, 535), "G", font=font(150), fill=(240, 245, 252), anchor="mm")
    d.text((1080, 455), "GreyStation", font=font(132), fill=(246, 248, 252), anchor="lm", stroke_width=2, stroke_fill=(15, 20, 30))
    if subtitle:
        d.text((1090, 600), "PLAYSTATION 1  •  PS4", font=font(43, False), fill=(164, 190, 220), anchor="lm")
        d.rounded_rectangle((1090, 690, 1575, 698), radius=4, fill=(91, 157, 211))
    im.convert("RGB").save(path, quality=94)

make_icon()
make_banner(os.path.join(out, "pic0.png"), subtitle=False)
make_banner(os.path.join(out, "pic1.png"), subtitle=True)
