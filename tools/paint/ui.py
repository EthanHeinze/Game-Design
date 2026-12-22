"""Paper, card faces and portraits."""
import math
import os

import numpy as np
import skia
from PIL import Image, ImageFilter
from scipy import ndimage

from ink import INK, Pen, both, col, curve, light_of, linear, minus, mix, moved, oval, paint, pixels, poly, rrect, shadow_of, surface
from rig import ROOT

PAPER = (250, 241, 218)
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


def grain(w, h, seed, soft=1.2):
    r = np.random.default_rng(seed)
    n = ndimage.gaussian_filter(r.normal(0, 1, (h, w)), soft) + 0.6 * ndimage.gaussian_filter(r.normal(0, 1, (h, w)), (0.5, 5))
    return n / n.std()


def washed(a, seed, amount=4.0, blotch=5.0):
    """Paper tooth and the uneven pooling of watercolour."""
    h, w = a.shape[:2]
    r = np.random.default_rng(seed)
    pool = ndimage.gaussian_filter(r.normal(0, 1, (h, w)), max(6, min(h, w) / 9)); pool /= pool.std()
    k = grain(w, h, seed + 1) * amount + pool * blotch
    out = a.astype(np.float32); out[..., :3] = np.clip(out[..., :3] + k[..., None], 0, 255)
    return out.astype(np.uint8)


def wobbly(x, y, w, h, r, seed, amp):
    """A rectangle cut out by hand."""
    g = np.random.default_rng(seed); pts = []
    def edge(ax, ay, bx, by, n):
        for i in range(1, n):
            t = i / n; pts.append((ax + (bx - ax) * t + g.normal(0, amp), ay + (by - ay) * t + g.normal(0, amp)))
    def corner(cx, cy, a0):
        for k in range(4):
            a = math.radians(a0 + 30 * k); pts.append((cx + math.cos(a) * r, cy + math.sin(a) * r))
    corner(x + r, y + r, 180); edge(x + r, y, x + w - r, y, 6); corner(x + w - r, y + r, 270); edge(x + w, y + r, x + w, y + h - r, 7)
    corner(x + w - r, y + h - r, 0); edge(x + w - r, y + h, x + r, y + h, 6); corner(x + r, y + h - r, 90); edge(x, y + h - r, x, y + r, 7)
    return curve(pts)


def panel(edge, seed, fill=PAPER, alpha=244, inner=True):
    """A 96 px nine-slice: soft shadow, cream paper, a line of colour laid on with a brush."""
    s = surface(96, 96); c = s.getCanvas(); p = Pen(c, 1.2)
    b = rrect(5, 4, 86, 86, 11)
    p.flat(moved(b, 0, 2.6), (70, 48, 60), 95, blur=2.6)
    p.flat(b, fill, alpha)
    c.drawPath(rrect(6.4, 5.4, 83.2, 83.2, 10), paint(edge, 235, 2.6))
    c.drawPath(b, paint(mix(edge, INK, 0.75), 230, 1.1))
    if inner:
        c.drawPath(rrect(10.5, 9.5, 75, 75, 7), paint(edge, 90, 0.9))
    return pixels(s)


def button(fill, seed, down=0):
    s = surface(96, 72); c = s.getCanvas(); p = Pen(c, 1.3)
    b = rrect(5, 4 + down, 86, 58, 17)
    p.flat(moved(b, 0, 5 - down), mix(fill, INK, 0.62), 255); p.flat(moved(b, 0, 7 - down), (60, 40, 50), 70, blur=2)
    p.flat(b, fill)
    c.save(); c.clipPath(b, skia.ClipOp.kIntersect, True)
    pa = skia.Paint(AntiAlias=True, Shader=linear((0, 4), (0, 62), [(light_of(fill, 1.2), 210), (fill, 0), (shadow_of(fill), 80)], [0, 0.5, 1])); c.drawPaint(pa)
    c.drawPath(rrect(8.5, 7.5 + down, 79, 51, 14), paint((255, 250, 226), 120, 1.4)); c.restore()
    c.drawPath(b, paint(mix(fill, INK, 0.75), 255, 1.6))
    return pixels(s)


def card(member):
    """304x416, shown at half size. The window is left clear for the portrait behind it."""
    main = MEMBERS[member]
    w, h = 304, 416
    s = surface(w, h); c = s.getCanvas(); p = Pen(c, 2.4)
    outer = wobbly(5, 4, w - 10, h - 11, 20, 3, 0.5)
    p.flat(moved(outer, 0, 4), (60, 40, 50), 90, blur=3)
    p.flat(outer, main)
    c.save(); c.clipPath(outer, skia.ClipOp.kIntersect, True)
    c.drawPaint(skia.Paint(AntiAlias=True, Shader=linear((0, 0), (w, h), [(light_of(main, 1.2), 170), (main, 0), (shadow_of(main), 170)], [0, 0.5, 1]))); c.restore()
    p.flat(wobbly(17, 16, w - 34, h - 35, 12, 5, 0.6), PAPER)
    a = washed(pixels(s), 9, 3.0, 3.5)
    s2 = surface(w, h); c = s2.getCanvas(); c.drawImage(skia.Image.fromarray(a, colorType=skia.kRGBA_8888_ColorType), 0, 0); p = Pen(c, 2.4)
    c.drawPath(outer, paint(mix(main, INK, 0.7), 255, 2.6)); c.drawPath(wobbly(17, 16, w - 34, h - 35, 12, 5, 0.6), paint(mix(main, INK, 0.5), 150, 1.6))
    # a sprig in each bottom corner
    for d, x in ((1, 28), (-1, w - 28)):
        y = h - 34
        c.drawPath(curve([(x, y), (x + d * 10, y - 5), (x + d * 22, y - 4)], False), paint(mix(main, INK, 0.25), 190, 1.8))
        for k in range(3):
            p.flat(oval(x + d * (6 + k * 7), y - 8 + k * 0.6, 4, 2.4, -d * 38), main, 200); p.flat(oval(x + d * (9 + k * 7), y + 1 - k, 3.6, 2.1, d * 34), light_of(main), 200)
    window = wobbly(27, 26, w - 54, 142, 10, 7, 0.7)
    c.drawPath(window, skia.Paint(AntiAlias=True, BlendMode=skia.BlendMode.kClear)); c.drawPath(window, paint(mix(main, INK, 0.6), 255, 3))
    return pixels(s2)


def backing(member, w=512, h=296):
    """The little painted sky behind a portrait."""
    main = MEMBERS[member]
    s = surface(w, h); c = s.getCanvas(); p = Pen(c, 1)
    top, low = mix(main, (92, 128, 170), 0.35), mix(main, (255, 242, 204), 0.68)
    c.drawPaint(skia.Paint(Shader=linear((0, 0), (0, h), [mix(top, (255, 255, 255), 0.1), low])))
    r = np.random.default_rng(sum(map(ord, member)))
    for _ in range(5):
        cx, cy, k = r.uniform(0, w), r.uniform(h * 0.3, h * 0.72), r.uniform(26, 54)
        for _ in range(16):
            p.flat(oval(cx + r.normal(0, k), cy + abs(r.normal(0, k * 0.2)) - r.uniform(0, k * 0.5), k * r.uniform(0.3, 0.6)), mix((255, 252, 238), low, r.uniform(0, 0.5)), 120, blur=2)
    p.flat(curve([(-20, h * 0.84), (w * 0.3, h * 0.74), (w * 0.7, h * 0.83), (w + 20, h * 0.72), (w + 20, h + 20, 0), (-20, h + 20, 0)]), mix(main, (108, 136, 88), 0.5))
    import scenes
    return scenes.gouache(pixels(s), 5, (22, 10), 0.9, 6, 0.6)


# Where each face is, as (x, y, half width) in the figure's own units.
FACES = {
    "warden": (6, -114, 50), "striker": (4, -118, 52), "mender": (8, -106, 52), "hexer": (2, -120, 56), "runesmith": (6, -112, 54),
    "bard": (4, -118, 54), "duelist": (6, -112, 50), "keeper": (4, -104, 54), "sexton": (4, -128, 52),
    "scarecrow": (0, -204, 86), "hound": (-78, -146, 76), "bellringer": (0, -188, 88), "colossus": (-8, -216, 96), "ink_wraith": (-6, -202, 86),
    "paper_moth": (0, -186, 110), "chained_tome": (0, -150, 124), "archivist": (-4, -210, 84), "court_knight": (4, -212, 86),
    "mirror_jester": (-2, -204, 92), "executioner": (-4, -200, 90), "queen": (0, -216, 82), "odile": (-2, -186, 92),
}


def portraits(name, im, fig, is_foe):
    """portraits/<name>.png: the face, painted in, for cards."""
    x, y, half = FACES[name]
    sx, sy, mx, my = fig._shape("head", None)
    x, y, half = x * sx + mx, y * sy + my, half * sx
    s = fig.scale
    w, h = 512, 296
    cx, cy = (x + fig.half) * s, (y + fig.up) * s
    r = half * s
    crop = im.crop((round(cx - r), round(cy - r * h / w * 0.92), round(cx + r), round(cy + r * h / w * 1.08))).resize((w, h), Image.LANCZOS)
    back = Image.fromarray(backing("echo" if is_foe else name)).convert("RGBA")
    a = crop.getchannel("A").filter(ImageFilter.GaussianBlur(7)).point(lambda v: v * 0.45)
    back.paste(Image.new("RGBA", (w, h), (52, 40, 66, 255)), (6, 8), a)
    back.alpha_composite(crop)
    save(back.convert("RGB").resize((384, 222), Image.LANCZOS), "portraits", f"{name}.png")


def build(_):
    for m in MEMBERS:
        save(card(m), "ui", f"card_{m}.png")
    save(Image.fromarray(backing("curse")).convert("RGB").resize((384, 222)), "portraits", "curse.png")
    save(panel((170, 146, 112), 1), "ui", "panel.png")
    save(panel((222, 158, 62), 2, (255, 247, 222), 252), "ui", "panel_lit.png")
    save(panel((170, 146, 112), 3, PAPER, 205, inner=False), "ui", "panel_thin.png")
    for n, c, d in (("normal", (236, 174, 88), 0), ("hover", (248, 196, 108), 0), ("pressed", (216, 150, 72), 4), ("disabled", (206, 194, 176), 0)):
        save(button(c, 4, d), "ui", f"button_{n}.png")
    # the cost: a drop of sun
    s = surface(96, 96); c = s.getCanvas(); p = Pen(c, 3)
    p.flat(oval(48, 51, 38), (60, 40, 50), 100, blur=3); p.fill(oval(48, 47, 37), (244, 190, 84), 0.12, lit=0.07); c.drawPath(oval(48, 47, 29), paint((255, 240, 190), 170, 2.4)); save(pixels(s), "ui", "cost_gem.png")
    # soft things the lighting uses
    yy, xx = np.mgrid[0:128, 0:128]; d = np.hypot(xx - 63.5, yy - 63.5) / 63.5
    g = np.zeros((128, 128, 4), np.uint8); g[..., :3] = 255; g[..., 3] = (np.clip(1 - d, 0, 1) ** 2.2 * 255).astype(np.uint8); save(g, "ui", "glow.png")
    s = surface(24, 24); Pen(s.getCanvas()).flat(curve([(3, 13), (9, 6), (21, 9, 0), (13, 17)]), (255, 255, 255)); save(pixels(s), "ui", "petal.png")
    return "ui"
