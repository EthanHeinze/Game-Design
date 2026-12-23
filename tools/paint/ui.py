"""Paper and card faces."""
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

import sheets
from ink import Pen, curve, pixels, surface
from rig import ROOT

MEMBERS = {
    "warden": (84, 124, 178), "striker": (204, 88, 74), "mender": (112, 156, 100), "hexer": (134, 100, 168),
    "runesmith": (206, 140, 74), "bard": (222, 126, 148), "duelist": (124, 150, 184), "keeper": (150, 156, 84),
    "sexton": (166, 108, 80), "echo": (86, 150, 168), "lesson": (112, 146, 132), "curse": (124, 116, 128),
}


def save(a, *path):
    im = Image.fromarray(a) if isinstance(a, np.ndarray) else a
    full = os.path.join(ROOT, *path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    im.save(full)


MENUS = os.path.join(os.path.dirname(__file__), "pictures", "menus")


def shaded(im, pad, blur, drop, strength=110):
    """The picture with a soft shadow under it and `pad` pixels of room around it for that."""
    out = Image.new("RGBA", (im.width + pad * 2, im.height + pad * 2), (48, 30, 40, 0))
    fall = Image.new("L", out.size)
    fall.paste(im.getchannel("A").point(lambda v: v * strength // 255), (pad, pad + drop))
    out.putalpha(fall.filter(ImageFilter.GaussianBlur(blur)))
    out.alpha_composite(im, (pad, pad))
    return out


def graded(im, light=1.0, warm=0.0, colour=1.0):
    a = np.asarray(im).astype(np.float32)
    grey = a[..., :3].mean(axis=2, keepdims=True)
    a[..., :3] = (grey + (a[..., :3] - grey) * colour) * light + np.array([1.0, 0.72, 0.1]) * warm
    return Image.fromarray(a.clip(0, 255).astype(np.uint8))


# Stretched to any size by scripts/ui/framed.gd, which has to know SHADOW and where the corners end.
SHADOW = 12


def frames():
    a = np.asarray(Image.open(os.path.join(MENUS, "frames.webp")).convert("RGB")).astype(np.float32)
    n = len(a) // 2

    def cut(col, row, tall):
        im = Image.fromarray(sheets.trimmed(sheets.off_paper(a[row * n:(row + 1) * n, col * n:(col + 1) * n], 12), 0))
        return im.convert("RGBa").resize((round(im.width * tall / im.height), tall), Image.LANCZOS).convert("RGBA")

    def put(im, name, drop=5):
        save(shaded(im, SHADOW, 5, drop), "ui", f"{name}.png")

    put(cut(0, 0, 400), "frame")
    paper = cut(1, 0, 400)
    put(paper, "paper")
    # The same paper with the sun on it, and a golden edge.
    rim = np.asarray(paper.getchannel("A")).astype(np.float32) / 255
    inside = ndimage.gaussian_filter(np.pad(rim, 20), 7)[20:-20, 20:-20]
    k = (np.clip((1 - inside) * 2.2, 0, 1) * 0.85)[..., None]
    lit = np.asarray(graded(paper, 1.04, 6)).astype(np.float32)
    lit[..., :3] = lit[..., :3] * (1 - k) + np.array([240, 168, 52]) * k
    put(Image.fromarray(lit.clip(0, 255).astype(np.uint8)), "paper_lit")
    pill, disc = cut(0, 1, 100), cut(1, 1, 200)
    for state, how in {"normal": (1.0, 0, 1), "hover": (1.10, 12, 1.05), "pressed": (0.86, 0, 1), "disabled": (1.0, 0, 0.25)}.items():
        drop = 1 if state == "pressed" else 5
        put(graded(pill, *how), f"button_{state}", drop)
        put(graded(disc, *how), f"disc_{state}", drop)


def cards():
    """456x624, shown at a third of that. The window is left clear for the picture behind it."""
    im = Image.open(os.path.join(MENUS, "card.webp")).convert("RGB").crop((273, 370, 1391, 2126))
    # Our cards are wider for their height, so squeeze the plain middles of the window and the page.
    rows = [(0, 180, 180), (180, 780, 418), (780, 860, 80), (860, 1560, 654), (1560, 1756, 196)]
    tall = Image.new("RGB", (im.width, sum(r[2] for r in rows)))
    y = 0
    for top, end, now in rows:
        tall.paste(im.crop((0, top, im.width, end)).resize((im.width, now), Image.LANCZOS), (0, y))
        y += now
    a = np.asarray(tall).astype(np.float32)
    h, w = a.shape[:2]

    def flat(x, y, limit):
        """Everything of one colour around a point."""
        near, _ = ndimage.label(np.abs(a - a[y, x]).max(axis=2) < limit)
        return ndimage.binary_fill_holes(near == near[y, x])

    window = ndimage.binary_dilation(flat(w // 2, 350, 26), iterations=2)
    page = ndimage.binary_dilation(flat(w // 2, 1100, 26), iterations=3)
    edge = Image.new("L", (w * 2, h * 2))
    ImageDraw.Draw(edge).rounded_rectangle((2, 2, w * 2 - 3, h * 2 - 3), 72, fill=255)
    alpha = np.asarray(edge.resize((w, h), Image.LANCZOS)) * (1 - ndimage.gaussian_filter(window.astype(np.float32), 1))
    keep = ndimage.gaussian_filter(page.astype(np.float32), 1)[..., None]
    grey = (a @ np.array([0.3, 0.59, 0.11]))[..., None] / 236
    for member, main in MEMBERS.items():
        c = np.array(main, np.float32)
        wood = c * 1.02 * np.clip(grey, 0, 1) ** 1.25 + 34 * np.clip(grey - 0.93, 0, 1) / 0.07
        out = np.dstack([a * keep + wood * (1 - keep), alpha]).clip(0, 255).astype(np.uint8)
        small = Image.fromarray(out).convert("RGBa").resize((444, 608), Image.LANCZOS).convert("RGBA")
        full = shaded(small, 6, 3, 3, 120).crop((0, 0, 456, 624))
        # No shadow over the picture.
        b = np.asarray(full).copy()
        clear = np.zeros((624, 456), bool)
        clear[6:614, 6:450] = ndimage.binary_erosion(np.asarray(small.getchannel("A")) < 128, iterations=1)
        clear[:30] = clear[590:] = False
        b[clear, 3] = 0
        save(b, "ui", f"card_{member}.png")


def build(_):
    cards()
    frames()
    # soft things the lighting uses
    yy, xx = np.mgrid[0:128, 0:128]; d = np.hypot(xx - 63.5, yy - 63.5) / 63.5
    g = np.zeros((128, 128, 4), np.uint8); g[..., :3] = 255; g[..., 3] = (np.clip(1 - d, 0, 1) ** 2.2 * 255).astype(np.uint8); save(g, "ui", "glow.png")
    s = surface(24, 24); Pen(s.getCanvas()).flat(curve([(3, 13), (9, 6), (21, 9, 0), (13, 17)]), (255, 255, 255)); save(pixels(s), "ui", "petal.png")
    page = sheets.thing("page_b")
    save(page.resize((64, round(64 * page.height / page.width)), Image.LANCZOS), "ui", "page.png")
    return "ui"
