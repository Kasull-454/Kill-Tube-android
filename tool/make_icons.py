# -*- coding: utf-8 -*-
"""Generate Kill-Tube's launcher icons: an engraved "K" on a candy plate.

The plate is a puffy rounded rectangle (a superellipse, whose sides bulge
slightly like a video player's logo) in a diagonal gradient: light blue at the
top left, blue in the middle, violet at the bottom right. It is lit like a
glossy sweet: a soft highlight across the top, a light rim on the upper edge,
shading toward the lower edge and a drop shadow under it. The "K" is carved
into it: filled violet fading to near black in the same diagonal, with the
inner edges shaded as if lit from the top left. There is no background plate:
the icon is the shape itself.

Files written into `apps/metube_super/assets/icons/`:
  icon.png             — the legacy icon (Android before 8 shows it as-is).
  icon_foreground.png  — the adaptive foreground; flutter_launcher_icons adds
                         a 16% inset and the background is transparent.
  icon_monochrome.png  — Android 13+ themed icons: the plate silhouette with
                         the "K" cut out, which the system tints.

Run: python tool/make_icons.py   then (in apps/metube_super)
     dart run flutter_launcher_icons
"""
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

OUT = 1024            # output size
SS = 3                # supersampling factor
N = OUT * SS

LIGHT_BLUE = np.array([96, 206, 252], dtype=float)
BLUE = np.array([38, 92, 236], dtype=float)
VIOLET = np.array([146, 80, 236], dtype=float)
K_TOP = np.array([150, 86, 240], dtype=float)     # the K's violet...
K_BOTTOM = np.array([18, 8, 34], dtype=float)     # ...fading to near black

ASPECT = 1.42         # width / height, a video player's frame
EXPONENT = 3.6        # superellipse exponent: lower is puffier


def superellipse(cx, cy, a, b, n=EXPONENT):
    """A soft-edged (supersampled) superellipse mask as floats in 0..1."""
    ys, xs = np.mgrid[0:N, 0:N] / N
    d = np.abs((xs - cx) / a) ** n + np.abs((ys - cy) / b) ** n
    return (d <= 1).astype(float)


def blur(arr, radius):
    img = Image.fromarray((np.clip(arr, 0, 1) * 255).astype(np.uint8), 'L')
    return np.asarray(img.filter(ImageFilter.GaussianBlur(radius)), dtype=float) / 255


def shift(arr, dx, dy):
    out = np.zeros_like(arr)
    h, w = arr.shape
    xs = slice(max(dx, 0), w + min(dx, 0)), slice(max(-dx, 0), w + min(-dx, 0))
    ys = slice(max(dy, 0), h + min(dy, 0)), slice(max(-dy, 0), h + min(-dy, 0))
    out[ys[0], xs[0]] = arr[ys[1], xs[1]]
    return out


def diagonal(x0, y0, w, h):
    """0 at the top left of the box, 1 at its bottom right."""
    ys, xs = np.mgrid[0:N, 0:N] / N
    return np.clip(((xs - x0) / w + (ys - y0) / h) / 2, 0, 1)[..., None]


def k_mask(cx, cy, plate_h):
    """The "K", built from a stem and two strokes clipped to its height."""
    h = plate_h * 0.56
    stem = h * 0.25
    w = h * 0.80
    cx += h * 0.03          # optically centred, a touch to the right
    left, top, bottom = cx - w / 2, cy - h / 2, cy + h / 2
    right = left + w

    def px(v):
        return int(round(v * N))

    m = Image.new('L', (N, N), 0)
    ImageDraw.Draw(m).rectangle((px(left), px(top), px(left + stem), px(bottom)), fill=255)
    arms = Image.new('L', (N, N), 0)
    a = ImageDraw.Draw(arms)
    a.line([(px(left + stem * 0.85), px(cy + h * 0.06)), (px(right + stem * 0.6), px(top - h * 0.35))],
           fill=255, width=px(stem * 1.04))
    a.line([(px(left + w * 0.34), px(cy - h * 0.06)), (px(right + stem * 0.6), px(bottom + h * 0.40))],
           fill=255, width=px(stem * 1.10))
    clip = Image.new('L', (N, N), 0)
    ImageDraw.Draw(clip).rectangle((px(left), px(top), px(right), px(bottom)), fill=255)
    m = ImageChops.lighter(m, ImageChops.multiply(arms, clip))
    # Soften the corners: a blur and threshold (a morphological opening).
    m = m.filter(ImageFilter.GaussianBlur(px(stem * 0.10))).point(lambda v: 255 if v >= 128 else 0)
    return np.asarray(m, dtype=float) / 255, (left, top, w, h)


def render(width):
    """The whole icon with the plate *width* wide (a fraction of the file)."""
    a, b = width / 2, width / ASPECT / 2
    cx, cy = 0.5, 0.48       # a little high, leaving room for the shadow
    plate = superellipse(cx, cy, a, b)
    unit = int(N * b * 2)    # the plate height in pixels, to size effects

    # Base colour along the diagonal.
    t = diagonal(cx - a, cy - b, 2 * a, 2 * b)
    first = LIGHT_BLUE + (BLUE - LIGHT_BLUE) * np.clip(t / 0.5, 0, 1)
    rgb = np.where(t < 0.5, first, BLUE + (VIOLET - BLUE) * np.clip((t - 0.5) / 0.5, 0, 1))

    ys = (np.mgrid[0:N, 0:N][0] / N)[..., None]
    rel_y = np.clip((ys - (cy - b)) / (2 * b), 0, 1)       # 0 top, 1 bottom of the plate
    # The body: brighter at the top, shaded toward the bottom.
    rgb = rgb * (1.08 - 0.22 * rel_y)
    # Inner shadow along the lower edge, so the plate reads as rounded.
    edge = blur(1 - plate, unit * 0.10)[..., None] * plate[..., None]
    rgb = rgb * (1 - 0.55 * edge * (0.3 + 0.7 * rel_y))
    # A light rim on the upper edge.
    rim = np.clip(plate - shift(plate, 0, int(unit * 0.035)), 0, 1)
    rim = blur(rim, unit * 0.02)[..., None] * plate[..., None] * (1 - rel_y)
    rgb = rgb + (255 - rgb) * 0.55 * rim
    # The candy gloss: a soft white band across the top half.
    gloss = superellipse(cx, cy - b * 0.42, a * 0.86, b * 0.50, n=3.0)
    gloss = blur(gloss, unit * 0.05) * plate
    gloss_alpha = gloss[..., None] * np.clip(0.42 - 0.55 * rel_y, 0, 1)
    rgb = rgb + (255 - rgb) * gloss_alpha

    # The carved K: violet to near black, inner edges lit from the top left.
    k, (kl, kt, kw, kh) = k_mask(cx, cy, 2 * b)
    kt_ = diagonal(kl, kt, kw, kh)
    k_rgb = K_TOP + (K_BOTTOM - K_TOP) * kt_
    d = max(2, int(unit * 0.035))
    shadow = blur(np.clip(k - shift(k, d, d), 0, 1), unit * 0.012)[..., None]   # top-left inner wall
    light = blur(np.clip(k - shift(k, -d, -d), 0, 1), unit * 0.012)[..., None]  # bottom-right inner wall
    k_rgb = k_rgb * (1 - 0.65 * shadow)
    k_rgb = k_rgb + (255 - k_rgb) * 0.35 * light
    # The plate's lip catches the light just below and right of the cut.
    lip = np.clip(shift(k, d // 2, d // 2) - k, 0, 1)
    lip = blur(lip, unit * 0.01)[..., None] * plate[..., None]
    rgb = rgb + (255 - rgb) * 0.30 * lip
    kk = k[..., None]
    rgb = rgb * (1 - kk) + k_rgb * kk

    out = np.zeros((N, N, 4))
    out[..., :3] = np.clip(rgb, 0, 255)
    out[..., 3] = plate * 255

    # Drop shadow under the plate.
    sh = blur(shift(plate, 0, int(unit * 0.07)), unit * 0.07) * 0.45
    under = np.zeros((N, N, 4))
    under[..., 3] = sh * 255
    img = Image.fromarray(under.astype(np.uint8), 'RGBA')
    img.alpha_composite(Image.fromarray(out.astype(np.uint8), 'RGBA'))
    return img.resize((OUT, OUT), Image.LANCZOS), plate, k


def main():
    base = 'apps/metube_super/assets/icons'
    # The foreground gets a 16% inset from the tool and a circular launcher
    # mask keeps about the inner 0.49 radius: 0.86 keeps the plate inside it.
    fg, plate, k = render(0.86)
    fg.save(f'{base}/icon_foreground.png')
    legacy, _, _ = render(0.92)
    legacy.save(f'{base}/icon.png')

    mono = np.clip(plate - k, 0, 1)
    mono_img = Image.new('RGBA', (N, N), (255, 255, 255, 0))
    mono_img.putalpha(Image.fromarray((mono * 255).astype(np.uint8), 'L'))
    mono_img.resize((OUT, OUT), Image.LANCZOS).save(f'{base}/icon_monochrome.png')
    print('metube_super: icon.png · icon_foreground.png · icon_monochrome.png')


if __name__ == '__main__':
    main()
