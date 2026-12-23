"""Spell effects, from the sheets in pictures/sheets.

Bursts are nine painted frames, with a blend put between each two. They end up six to a row, 18 frames
in all, FRAME pixels square, and play at 36 a second. Things that fly have six frames and go round.
"""
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

import sheets
from rig import ROOT

FRAME, ROW = 240, 6


def lit(a):
    """Light painted on black, as light: how bright it is becomes how solid it is. Premultiplied, 0 to 1."""
    a = np.clip((a / 255 - 0.03) / 0.97, 0, 1)
    top = a.max(axis=2, keepdims=True)
    return np.concatenate([a, np.clip(top * 1.12, 0, 1)], axis=2)


def solid(a):
    b = sheets.off_paper(a, 9).astype(np.float32) / 255
    b[..., :3] *= b[..., 3:]
    return b


def frames(name, cut):
    """The nine frames, all moved by the same amount so that the biggest one is in the middle."""
    a = sheets.rgb(name)
    got = [cut(sheets.cell(a, i % 3, i // 3)) for i in range(9)]
    h, w = got[0].shape[:2]
    edge = np.minimum(np.minimum(np.arange(w), np.arange(w)[::-1])[None, :], np.minimum(np.arange(h), np.arange(h)[::-1])[:, None])
    got = [f * np.clip(edge / 14, 0, 1)[..., None] for f in got]
    big = np.maximum(got[2], got[3])[..., 3] > 0.25
    ys, xs = np.nonzero(big)
    by = (h / 2 - (ys.min() + ys.max()) / 2, w / 2 - (xs.min() + xs.max()) / 2)
    return [ndimage.shift(f, (*by, 0), order=1) for f in got]


def small(f, size=FRAME):
    return np.stack([np.asarray(Image.fromarray(f[..., k].astype(np.float32)).resize((size, size), Image.BOX if len(f) > size * 1.5 else Image.LANCZOS)) for k in range(4)], -1).clip(0, 1)


def between(fs):
    out = []
    for a, b in zip(fs, fs[1:] + [fs[-1] * 0.4]):
        out += [a, (a + b) / 2]
    return out


def dyed(fs, dark, bright):
    """The same shapes in other colours, from `dark` where they are dim to `bright` and then white."""
    out = []
    for f in fs:
        k = f[..., 3:]
        c = np.where(k > 0.01, f[..., :3] / np.maximum(k, 0.01), 0)
        v = (c @ np.array([0.3, 0.55, 0.15]))[..., None]
        d, b, w = (np.array(q, np.float32) / 255 for q in (dark, bright, (255, 250, 255)))
        c = np.where(v < 0.55, d + (b - d) * v / 0.55, b + (w - b) * np.clip((v - 0.55) / 0.4, 0, 1))
        out.append(np.concatenate([c * k, k], axis=2))
    return out


def swirl(size, turn, wide, reach):
    """Barnaby's mark, in white on black: a line that winds out from the middle."""
    im = Image.new("L", (size, size))
    t = np.linspace(0.12, 1, 120)
    pts = [(size / 2 + np.cos(a) * r, size / 2 + np.sin(a) * r) for a, r in zip(t * 4 * np.pi + turn, t * reach)]
    ImageDraw.Draw(im).line(pts, fill=255, width=wide, joint="curve")
    return im


def rune():
    """The painted burst, with our own mark in place of the one it came with."""
    fs = frames("rune", lit)
    h = len(fs[0])
    y, x = np.mgrid[0:h, 0:h]
    d = np.hypot(x - h / 2, y - h / 2) / h
    out = []
    for i, f in enumerate(fs):
        if i > 5:
            out.append(f)
            continue
        hole = np.clip((0.215 - d) / 0.03, 0, 1)[..., None]
        if i in (2, 3):  # the white heart of the burst
            k = np.clip(1.25 - d / (0.20 if i == 2 else 0.26), 0, 1)[..., None]
            heart = np.concatenate([(np.array([0.45, 0.78, 1.0]) * (1 - k) + k) * np.clip(k * 2.5, 0, 1), np.clip(k * 2.5, 0, 1)], axis=2)
        else:
            heart = np.zeros_like(f)
        f = f * (1 - hole) + heart * hole
        reach = h * (0.13, 0.145, 0.15, 0.155, 0.175, 0.2)[i]
        line = swirl(h, i * 0.35, (6, 15, 15, 15, 12, 7)[i], reach)
        if i > 3:  # it breaks up
            chips = ndimage.gaussian_filter(np.random.default_rng(4).normal(0, 1, (h, h)), 9)
            chips = chips / chips.std() > (-0.4 if i == 4 else 0.35)
            line = Image.fromarray((np.asarray(line) * chips).astype(np.uint8))
        glow = np.asarray(line.filter(ImageFilter.GaussianBlur(9))).astype(np.float32)[..., None] / 255
        core = np.asarray(line.filter(ImageFilter.GaussianBlur(0.8))).astype(np.float32)[..., None] / 255
        blue = np.array([0.16, 0.50, 0.92]) if i in (2, 3) else np.array([0.62, 0.90, 1.0])
        for m, c in ((np.clip(glow * 1.3, 0, 1), np.array([0.25, 0.60, 1.0])), (core, blue)):
            f = f * (1 - m) + np.concatenate([c * m, m], axis=2)
        out.append(f)
    return out


def heal():
    """The painter cut the glow off along the ground. Let it fade out instead."""
    out = []
    for i, f in enumerate(frames("heal", lit)):
        h = len(f)
        rows = np.nonzero((f[..., 3] > 0.05).sum(axis=1) > h * 0.12)[0]
        if i < 4 and len(rows):
            f = f * np.clip((rows.max() - np.arange(h)) / (h * 0.09), 0, 1)[:, None, None] ** 0.7
        out.append(f)
    return out


def scatter(names, count, seed, size, up=0.2, fall=0.42):
    """Pieces knocked loose, turning over as they drop."""
    g = np.random.default_rng(seed)
    pics = [sheets.thing(n) for n in names]
    bits = [(pics[i % len(pics)], g.uniform(0, 6.28), g.uniform(0.16, 0.40), g.uniform(0.7, 1.2) * size, g.uniform(0, 360), g.uniform(-260, 260)) for i in range(count)]
    out = []
    for n in range(18):
        t = (n + 0.5) / 18
        im = Image.new("RGBA", (FRAME, FRAME))
        for pic, way, far, s, a, spin in bits:
            d = far * (1 - (1 - t) ** 2.4)
            turn = abs(np.cos(a + t * 5)) * 0.65 + 0.35  # edge on, then flat
            k = s * FRAME / pic.width
            p = pic.resize((max(2, round(pic.width * k)), max(2, round(pic.height * k * turn))), Image.LANCZOS).rotate(a + spin * t, Image.BICUBIC, expand=True)
            if t > 0.6:
                p.putalpha(p.getchannel("A").point(lambda v: int(v * (1 - (t - 0.6) / 0.4))))
            x, y = 0.5 + np.cos(way) * d, 0.5 + np.sin(way) * d - up * t + fall * t * t
            im.alpha_composite(p, (max(0, round(x * FRAME - p.width / 2)), max(0, round(y * FRAME - p.height / 2))))
        a = np.asarray(im).astype(np.float32) / 255
        a[..., :3] *= a[..., 3:]
        out.append(a)
    return out


def bolt(row):
    """Three painted frames, lined up by the bright head, there and back."""
    a = sheets.rgb("shots")
    got = []
    for col in range(3):
        f = lit(sheets.cell(a, col, row))
        ys, xs = np.nonzero(f[..., 3] > 0.8)
        h, w = f.shape[:2]
        got.append(ndimage.shift(f, (h / 2 - ys.mean(), w * 0.86 - xs.max(), 0), order=1))
    x, y, z = got
    return [small(f) for f in (x, (x + y) / 2, y, (y + z) / 2, z, (z + x) / 2)]


def thrown(name, size, sway=0.0, spin=0.0):
    pic = sheets.thing(name)
    out = []
    for i in range(6):
        k = size * FRAME / pic.width
        p = pic.resize((round(pic.width * k), round(pic.height * k)), Image.LANCZOS).rotate(sway * np.sin(i / 6 * 6.283) - spin * i / 6, Image.BICUBIC, expand=True)
        im = Image.new("RGBA", (FRAME, FRAME))
        im.alpha_composite(p, ((FRAME - p.width) // 2, (FRAME - p.height) // 2))
        a = np.asarray(im).astype(np.float32) / 255
        a[..., :3] *= a[..., 3:]
        out.append(a)
    return out


def burst(fs, flip=None):
    return [small(f if flip is None else np.flip(f, flip)) for f in between(fs)]


EFFECTS = {
    "slash": lambda: burst(frames("slash", lit)),
    "slash_up": lambda: burst(frames("slash", lit), 0),
    "slash_foe": lambda: burst(dyed(frames("slash", lit), (96, 40, 190), (206, 130, 255)), 1),
    "claw": lambda: burst(frames("claw", lit)),
    "impact": lambda: burst(frames("hit", lit)),
    "impact_arcane": lambda: burst(frames("dark", lit)),
    "impact_rune": lambda: burst(rune()),
    "fire": lambda: burst(frames("fire", lit)),
    "heal": lambda: burst(heal()),
    "shield": lambda: burst(frames("guard", lit)),
    "buff": lambda: burst(frames("buff", lit)),
    # The dark burst again, run backwards so it closes in, and its stars alone in gold.
    "debuff": lambda: burst(dyed(frames("dark", lit)[:1:-1] + [0 * frames("dark", lit)[0]] * 2, (44, 20, 96), (132, 84, 210))),
    "sparkle": lambda: burst(dyed([frames("dark", lit)[i] for i in (8, 7, 6, 5, 5, 6, 6, 7, 8)], (236, 150, 40), (255, 220, 120))),
    "ink": lambda: burst(frames("ink", solid)),
    "stone": lambda: burst(frames("rubble", solid)),
    "paper": lambda: scatter(["page_a", "page_b", "page_c"], 8, 11, 0.24),
    "straw": lambda: scatter(["straw_a", "straw_b", "straw_c"], 8, 14, 0.24),
    "bolt_fire": lambda: bolt(0),
    "bolt_arcane": lambda: bolt(1),
    "bolt_light": lambda: bolt(2),
    "bolt_ink": lambda: thrown("blob", 0.62, 6),
    "bolt_paper": lambda: thrown("dart", 0.58, 7),
    "knife": lambda: thrown("dagger", 0.56, spin=360),
}


def build(name):
    fs = EFFECTS[name]()
    out = Image.new("RGBA", (FRAME * ROW, FRAME * (len(fs) // ROW)))
    for i, f in enumerate(fs):
        k = np.maximum(f[..., 3:], 1 / 255)
        a = np.concatenate([np.clip(f[..., :3] / k, 0, 1), f[..., 3:]], axis=2)
        out.paste(Image.fromarray((a * 255).round().astype(np.uint8)), (i % ROW * FRAME, i // ROW * FRAME))
    os.makedirs(os.path.join(ROOT, "fx"), exist_ok=True)
    out.save(os.path.join(ROOT, "fx", f"{name}.webp"), quality=86, method=5)
    return f"fx {name}"
