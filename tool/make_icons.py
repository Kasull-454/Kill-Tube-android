# -*- coding: utf-8 -*-
"""Generate Kill-Tube's launcher icons: a "K" on a blue rounded plate.

A wide rounded rectangle in a diagonal gradient (light blue at the top left,
blue in the middle, violet at the bottom right) with a white "K" in it, sitting
on a white icon background.

Files written into `apps/metube_super/assets/icons/`:
  icon.png             — the complete legacy icon, clipped to a squircle,
                         because Android before 8 shows it as-is with no mask.
  icon_foreground.png  — the adaptive foreground (flutter_launcher_icons adds
                         a 16% inset on top, and the background is white in
                         pubspec).
  icon_monochrome.png  — Android 13+ themed icons: the plate as a white
                         silhouette with the "K" cut out, which the system
                         tints.

The "K" is built from a stem and two thick strokes clipped to the letter's
height, so its terminals are flat; corners are then softened by a blur and
threshold (a morphological opening) rather than by moving vertices.

Run: python tool/make_icons.py   then (in apps/metube_super)
     dart run flutter_launcher_icons
"""
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

OUT = 1024            # output size
SS = 3                # supersampling factor
N = OUT * SS

LIGHT_BLUE = np.array([92, 200, 250], dtype=float)
BLUE = np.array([40, 96, 235], dtype=float)
VIOLET = np.array([142, 82, 232], dtype=float)
WHITE = (255, 255, 255, 255)

# Plate size as a fraction of the file. The foreground gets a 16% inset from
# the tool, and a circular launcher mask must not reach the plate's corners.
PLATE_W = 0.70
PLATE_H = PLATE_W / 1.42      # the proportions of a video player's frame
PLATE_R = 0.20                # corner radius, as a fraction of the height


def px(v):
    return int(round(v * N))


def plate_mask():
    m = Image.new('L', (N, N), 0)
    x0, y0 = (1 - PLATE_W) / 2, (1 - PLATE_H) / 2
    ImageDraw.Draw(m).rounded_rectangle(
        (px(x0), px(y0), px(x0 + PLATE_W), px(y0 + PLATE_H)),
        radius=px(PLATE_H * PLATE_R), fill=255)
    return m


def k_mask():
    """The "K", centred in the plate (optically, a touch to the right)."""
    h = PLATE_H * 0.56                  # letter height
    stem = h * 0.24                     # stroke thickness
    w = h * 0.78                        # letter width
    cx, cy = 0.5 + h * 0.03, 0.5
    left, top, bottom = cx - w / 2, cy - h / 2, cy + h / 2
    right = left + w

    m = Image.new('L', (N, N), 0)
    d = ImageDraw.Draw(m)
    d.rectangle((px(left), px(top), px(left + stem), px(bottom)), fill=255)

    arms = Image.new('L', (N, N), 0)
    a = ImageDraw.Draw(arms)
    join = (left + stem * 0.85, cy + h * 0.06)
    # Strokes run past the letter's box; the clip below gives flat ends.
    a.line([(px(join[0]), px(join[1])), (px(right + stem * 0.6), px(top - h * 0.35))],
           fill=255, width=px(stem * 1.04))
    lower_from = (left + w * 0.34, cy - h * 0.06)
    a.line([(px(lower_from[0]), px(lower_from[1])), (px(right + stem * 0.6), px(bottom + h * 0.40))],
           fill=255, width=px(stem * 1.10))
    clip = Image.new('L', (N, N), 0)
    ImageDraw.Draw(clip).rectangle((px(left), px(top), px(right), px(bottom)), fill=255)
    m = ImageChops.lighter(m, ImageChops.multiply(arms, clip))
    return soften(m, px(stem * 0.10))


def soften(mask, radius):
    blurred = mask.filter(ImageFilter.GaussianBlur(radius))
    return blurred.point(lambda v: 255 if v >= 128 else 0)


def gradient():
    """Light blue at the top left, blue across the middle, violet at the
    bottom right, measured along the plate's diagonal."""
    x0, y0 = (1 - PLATE_W) / 2, (1 - PLATE_H) / 2
    ys, xs = np.mgrid[0:N, 0:N] / N
    t = ((xs - x0) / PLATE_W + (ys - y0) / PLATE_H) / 2
    t = np.clip(t, 0, 1)[..., None]
    first = LIGHT_BLUE + (BLUE - LIGHT_BLUE) * np.clip(t / 0.5, 0, 1)
    rgb = np.where(t < 0.5, first, BLUE + (VIOLET - BLUE) * np.clip((t - 0.5) / 0.5, 0, 1))
    alpha = np.full((N, N, 1), 255.0)
    return Image.fromarray(np.concatenate([rgb, alpha], axis=2).astype(np.uint8), 'RGBA')


def squircle(size, n=4.2):
    ys, xs = np.mgrid[0:size, 0:size]
    u = np.abs((xs + 0.5) / size * 2 - 1)
    v = np.abs((ys + 0.5) / size * 2 - 1)
    inside = (u ** n + v ** n) <= 1
    return Image.fromarray((inside * 255).astype(np.uint8), 'L')


def shrink(img):
    return img.resize((OUT, OUT), Image.LANCZOS)


def main():
    plate, k = plate_mask(), k_mask()

    art = Image.new('RGBA', (N, N), (0, 0, 0, 0))
    art.paste(gradient(), mask=plate)
    art.paste(Image.new('RGBA', (N, N), WHITE), mask=ImageChops.multiply(k, plate))
    art = shrink(art)

    base = 'apps/metube_super/assets/icons'
    full = Image.new('RGBA', (OUT, OUT), WHITE)
    # The legacy icon has no inset from the tool: scale the plate up to the
    # same share of the visible icon as the adaptive one.
    big = art.resize((int(OUT * 1.18),) * 2, Image.LANCZOS)
    off = (OUT - big.width) // 2
    full.alpha_composite(big.crop((-off, -off, -off + OUT, -off + OUT)))
    full.putalpha(squircle(OUT))
    full.save(f'{base}/icon.png')
    art.save(f'{base}/icon_foreground.png')

    mono = Image.new('RGBA', (N, N), (0, 0, 0, 0))
    mono.paste(Image.new('RGBA', (N, N), WHITE), mask=ImageChops.subtract(plate, k))
    shrink(mono).save(f'{base}/icon_monochrome.png')
    print('metube_super: icon.png · icon_foreground.png · icon_monochrome.png')


if __name__ == '__main__':
    main()
