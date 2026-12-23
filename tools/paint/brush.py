"""The brush marks that fly about when something lands: strokes, drops, splats, flowers, petals and the
arc of a shield. All drawn here. scripts/ui/brushwork.gd throws them, and CELLS there says which is where.

One sheet of 128 pixel cells, four to a row, with the two big pieces underneath. Paint is left pale, so that the
game can dye it. Flowers keep their own colours.
"""
import math
import os
import random

import skia

import ink
from rig import ROOT

CELL, ROW = 128, 4
BIG = 256
LINE = "#6b3a1e"


def pale(v=1.0, a=1.0):
    return skia.Paint(Color4f=skia.Color4f(v, v, v, a), AntiAlias=True)


def blob(c, x, y, r, rnd, rough=0.16, points=11):
    pts = []
    for i in range(points):
        a = 2 * math.pi * i / points
        k = r * (1 + rnd.uniform(-rough, rough))
        pts.append((x + math.cos(a) * k, y + math.sin(a) * k))
    return ink.curve(pts)


def streak(c, seed):
    """One flick of a loaded brush, left to right: a round wet start, and bristles that run dry."""
    rnd = random.Random(seed)
    lean = rnd.uniform(-7, 7)
    top, bottom = rnd.uniform(15, 20), rnd.uniform(15, 20)
    body = ink.curve([(8, 64), (20, 64 - top * .8), (48, 64 - top + lean * .4), (92, 58 + lean), (122, 63 + lean * 1.3), (90, 69 + lean), (46, 64 + bottom + lean * .4), (18, 64 + bottom * .7)])
    c.drawPath(body, pale(0.80))
    c.save()
    c.clipPath(body, doAntiAlias=True)
    c.drawPath(ink.curve([(12, 60), (30, 50), (70, 55 + lean * .6), (112, 61 + lean), (68, 64 + lean * .6), (26, 66)]), pale(1.0))
    c.restore()
    # Where the bristles have lifted off, the paint is missing.
    gone = skia.Paint(AntiAlias=True, BlendMode=skia.BlendMode.kClear, Style=skia.Paint.kStroke_Style, StrokeCap=skia.Paint.kRound_Cap)
    for i in range(7):
        y = 64 + (i - 3) * 5.0 + rnd.uniform(-1.5, 1.5)
        start = rnd.uniform(48, 84)
        gone.setStrokeWidth(rnd.uniform(1.0, 2.6))
        path = skia.Path()
        path.moveTo(start, y + lean * .4)
        path.quadTo((start + 126) / 2, y + (64 - y) * .3 + lean * .8, 126, 64 + (y - 64) * .25 + lean * 1.3)
        c.drawPath(path, gone)


def drop(c, seed):
    rnd = random.Random(seed)
    c.drawPath(ink.curve([(20, 64), (44, 46), (78, 42), (100, 64), (78, 86), (44, 80)]), pale(0.80))
    c.drawPath(blob(c, 80, 58, 13, rnd, 0.1), pale(1.0))


def splat(c, seed):
    rnd = random.Random(seed)
    c.drawPath(blob(c, 64, 64, 32, rnd, 0.24, 13), pale(0.80))
    for _ in range(6):
        a, d = rnd.uniform(0, 2 * math.pi), rnd.uniform(40, 54)
        c.drawPath(blob(c, 64 + math.cos(a) * d, 64 + math.sin(a) * d, rnd.uniform(3, 7), rnd), pale(0.80))
    c.drawPath(blob(c, 58, 58, 17, rnd, 0.2), pale(0.94))


def petal(cx, cy, turn, long, wide, notch=0.0):
    """A petal pointing away from (cx, cy), with a small dip in its tip."""
    pts = [(0, 0), (long * .45, -wide * .8), (long * .86, -wide), (long * (1.0 - notch), 0), (long * .86, wide), (long * .45, wide * .8)]
    co, si = math.cos(turn), math.sin(turn)
    return ink.curve([(cx + x * co - y * si, cy + x * si + y * co) for x, y in pts])


def filled(c, path, color, lit, width=3.0, line=LINE, light=None):
    c.drawPath(path, ink.paint(ink.hexa(color)))
    if light is not None:
        c.save()
        c.clipPath(path, doAntiAlias=True)
        c.drawPath(light, ink.paint(ink.hexa(lit)))
        c.restore()
    c.drawPath(path, ink.paint(ink.hexa(line), stroke=width))


def marigold(c, seed, squash=1.0):
    """Three rings of ruffled petals, darkest inside, like the ones on the princess's gown."""
    rnd = random.Random(seed)
    c.save()
    c.translate(64, 64)
    c.scale(1.0, squash)
    c.translate(-64, -64)
    for many, long, wide, color, lit in [(11, 54, 15, "#f08a1c", "#ffb02e"), (9, 40, 12, "#f79f24", "#ffc848"), (7, 26, 9, "#ffb732", "#ffe07a")]:
        off = rnd.uniform(0, 1)
        for i in range(many):
            a = 2 * math.pi * (i + off) / many + rnd.uniform(-.06, .06)
            k = long * rnd.uniform(.93, 1.05)
            filled(c, petal(64, 64, a, k, wide, .13), color, lit, 2.6, "#a5480f", petal(64, 64, a - .10, k * .92, wide * .62, .1))
    filled(c, blob(c, 64, 64, 9, rnd, .1), "#c8620f", "#ffdf7c", 2.4, "#8a3a0c", blob(c, 61, 61, 5, rnd, .1))
    c.restore()


def daisy(c, seed):
    rnd = random.Random(seed)
    for i in range(6):
        a = 2 * math.pi * i / 6 + rnd.uniform(-.08, .08)
        filled(c, petal(64, 64, a, 48, 17, .06), "#f3e6d2", "#fffdf4", 3.0, "#9a6a4a", petal(64, 64, a - .10, 45, 11, .06))
    filled(c, blob(c, 64, 64, 13, rnd, .08), "#f2a62a", "#ffd766", 3.0, "#8a4a12", blob(c, 61, 60, 7, rnd, .1))


def leaf(c, seed):
    filled(c, ink.curve([(12, 70), (40, 40), (84, 36), (118, 58), (86, 82), (42, 88)]), "#5f9b3c", "#9ccf58", 3.4, "#2f5526",
           ink.curve([(16, 68), (42, 44), (84, 40), (114, 57), (70, 62)]))
    c.drawPath(ink.curve([(14, 70), (64, 64), (112, 58)], closed=False), ink.paint(ink.hexa("#2f5526"), stroke=2.4))


def loose(color, lit, line):
    def draw(c, seed):
        filled(c, petal(20, 66, 0, 88, 27, .10), color, lit, 3.6, line, petal(20, 60, -.05, 80, 16, .06))
    return draw


def tuft(c, seed):
    """Grass, growing from the bottom of its cell."""
    rnd = random.Random(seed)
    for x, tall, bend in [(46, 58, -20), (82, 62, 22), (56, 84, -10), (73, 78, 12), (64, 100, 3)]:
        w = 6.5
        top = (x + bend, 122 - tall)
        blade = skia.Path()
        blade.moveTo(x - w, 124)
        blade.quadTo(x - w * .6 + bend * .2, 122 - tall * .55, *top)
        blade.quadTo(x + w * 1.1 + bend * .3, 122 - tall * .5, x + w, 124)
        blade.close()
        side = skia.Path()
        side.moveTo(x - w, 124)
        side.quadTo(x - w * .6 + bend * .2, 122 - tall * .55, *top)
        side.quadTo(x + bend * .25, 122 - tall * .5, x, 124)
        side.close()
        filled(c, blade, rnd.choice(["#5f9b3c", "#6fa844"]), "#a5d660", 2.8, "#2f5526", side)


def flake(c, seed):
    """A chip off a painted shield."""
    body = ink.poly([(26, 74), (52, 30), (98, 44), (92, 88), (54, 98)])
    c.drawPath(body, pale(0.74))
    c.drawPath(ink.poly([(34, 72), (54, 38), (90, 48), (66, 66)]), pale(1.0))


def arc(c, seed):
    """One heavy sweep of the brush from top to bottom, bulging to the right."""
    rnd = random.Random(seed)
    cx, cy, r = 74, 128, 126
    def sweep(inner, outer, a0, a1, wob=0.0):
        out, back = [], []
        for i in range(19):
            t = i / 18
            a = math.radians(a0 + (a1 - a0) * t)
            fat = math.sin(math.pi * min(1, t * 1.04)) ** .55
            mid = (inner + outer) / 2
            half = (outer - inner) / 2 * fat
            j = rnd.uniform(-wob, wob)
            out.append((cx + math.cos(a) * (mid + half + j) * 1.0, cy + math.sin(a) * (mid + half + j) * .96))
            back.append((cx + math.cos(a) * (mid - half + j), cy + math.sin(a) * (mid - half + j) * .96))
        return ink.curve(out + back[::-1])
    c.drawPath(sweep(r - 34, r, -66, 66, .8), pale(0.70, .92))
    c.drawPath(sweep(r - 17, r - 3, -60, 52, .6), pale(1.0))
    gone = skia.Paint(AntiAlias=True, BlendMode=skia.BlendMode.kClear, Style=skia.Paint.kStroke_Style, StrokeCap=skia.Paint.kRound_Cap)
    for i in range(9):
        k = r - rnd.uniform(5, 32)
        gone.setStrokeWidth(rnd.uniform(1.2, 3.2))
        box = skia.Rect.MakeLTRB(cx - k, cy - k * .96, cx + k, cy + k * .96)
        path = skia.Path()
        path.arcTo(box, rnd.uniform(6, 40), rnd.uniform(18, 40), True)
        c.drawPath(path, gone)


def ring(c, seed):
    """A circle in three strokes that don't quite meet."""
    rnd = random.Random(seed)
    for i in range(3):
        a0 = i * 120 + rnd.uniform(-8, 8)
        for j in range(22):
            t = j / 21
            p = skia.Paint(AntiAlias=True, Style=skia.Paint.kStroke_Style, StrokeWidth=1.5 + 11 * math.sin(math.pi * t) ** .7, Color4f=skia.Color4f(1, 1, 1, 1))
            path = skia.Path()
            path.arcTo(skia.Rect.MakeLTRB(14, 14, 242, 242), a0 + t * 104, 5.6, True)
            c.drawPath(path, p)


SMALL = [streak, streak, streak, streak, drop, drop, splat, splat, marigold, lambda c, s: marigold(c, s, .62), daisy, leaf,
         loose("#f7a027", "#ffd05a", "#a5480f"), loose("#f7e9d8", "#fffdf5", "#a87a5c"), tuft, flake]
LARGE = [arc, ring]


def build(_name=""):
    over = 3
    rows = len(SMALL) // ROW
    w, h = CELL * ROW, CELL * rows + BIG
    s = skia.Surface(w * over, h * over)
    for i, draw in enumerate(SMALL + LARGE):
        big = i - len(SMALL)
        x, y = (big * BIG, rows * CELL) if big >= 0 else (i % ROW * CELL, i // ROW * CELL)
        size = BIG if big >= 0 else CELL
        with s as c:
            c.save()
            c.scale(over, over)
            c.clipRect(skia.Rect.MakeXYWH(x, y, size, size))
            c.translate(x, y)
            c.saveLayer() # so that taking paint away only takes it from this one
            draw(c, 40 + i)
            c.restore()
            c.restore()
    from PIL import Image
    img = Image.fromarray(s.toarray(colorType=skia.kRGBA_8888_ColorType)).resize((w, h), Image.LANCZOS)
    img.save(os.path.join(ROOT, "fx", "brush.webp"), quality=92, method=6)
    return f"brush: {w}x{h}"


if __name__ == "__main__":
    print(build())
