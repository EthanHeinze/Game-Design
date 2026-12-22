"""Painted places. Each is a stack of layers that main.gd slides past each other and lights.

  sky    the whole picture's backdrop          far   hills, towers, shelves
  cloud  tiles sideways and drifts             near  the ground the fighters stand on
  front  grass and leaves along the bottom edge, swayed by the wind

Everything is laid out on the game's 1280x720 screen and painted at 1.5 times that. Fighters stand at
about y=395, so the horizon sits near y=255. Shapes come first; `gouache()` then goes over each
layer with brush strokes that follow the forms, which is where the hand-painted look comes from.
"""
import math
import os

import numpy as np
import skia
from PIL import Image
from scipy import ndimage

from ink import both, col, curve, hexa, light_of, limb, linear, mix, moved, oval, paint, pixels, poly, radial, rrect, shadow_of, surface, union
from rig import ROOT

S = 1.5
W, H = 1280, 720
GROUND = 262


class Layer:
    def __init__(self, seed, w=W, h=H):
        self.w, self.h = w, h
        self.s = surface(w * S, h * S)
        self.c = self.s.getCanvas()
        self.c.scale(S, S)
        self.r = np.random.default_rng(seed)
        self.crisp = []  # (x, y, radius) of leaves the brush pass must not smear

    def u(self, a, b):
        return float(self.r.uniform(a, b))

    def fill(self, path, c, a=255, blur=0):
        self.c.drawPath(path, paint(c, a, blur=blur))

    def shade(self, path, p0, p1, colors, stops=None):
        p = skia.Paint(AntiAlias=True, Shader=linear(p0, p1, colors, stops))
        self.c.drawPath(path, p)

    def wash(self, p0, p1, colors, stops=None):
        self.shade(poly([(-9, -9), (self.w + 9, -9), (self.w + 9, self.h + 9), (-9, self.h + 9)]), p0, p1, colors, stops)

    def glow(self, x, y, r, c, a=160, blend=None):
        p = skia.Paint(AntiAlias=True, Shader=radial((x, y), r, [(c, a), (c, int(a * 0.45)), (c, int(a * 0.12)), (c, 0)], [0, 0.3, 0.62, 1]))
        if blend:
            p.setBlendMode(blend)
        self.c.drawCircle(x, y, r, p)

    def image(self):
        return pixels(self.s)


def gouache(a, seed, sizes=(26, 13, 6), density=1.0, jitter=7, strength=0.8, keep=None):
    """Repaints a layer in brush strokes, large to small, each following the shapes beneath it."""
    r = np.random.default_rng(seed)
    h, w = a.shape[:2]
    out = surface(w, h)
    c = out.getCanvas()
    base = skia.Image.fromarray(a, colorType=skia.kRGBA_8888_ColorType)
    c.drawImage(base, 0, 0)
    rgb = a[..., :3].astype(np.float32)
    alpha = a[..., 3]
    lum = rgb @ np.array([0.3, 0.6, 0.1], np.float32)
    for n, size in enumerate(sizes):
        soft = np.stack([ndimage.uniform_filter(rgb[..., k], max(2, size // 3)) for k in range(3)], -1)
        smooth = ndimage.gaussian_filter(lum, size * 0.45)
        gy, gx = np.gradient(smooth)
        count = int(w * h / (size * size) * 1.5 * density)
        xs = r.integers(0, w, count)
        ys = r.integers(0, h, count)
        ok = alpha[ys, xs] > 200
        xs, ys = xs[ok], ys[ok]
        ang = np.arctan2(gx[ys, xs], -gy[ys, xs])
        flat = np.hypot(gx[ys, xs], gy[ys, xs]) < 0.10
        ang[flat] = r.normal(0.05, 0.3, flat.sum())
        ang += r.normal(0, 0.16, len(xs))
        cols = np.clip(soft[ys, xs] + r.normal(0, jitter, (len(xs), 1)) + r.normal(0, jitter * 0.45, (len(xs), 3)), 0, 255).astype(int)
        lens = size * r.uniform(0.8, 2.0, len(xs))
        p = skia.Paint(AntiAlias=True, BlendMode=skia.BlendMode.kSrcATop)
        p.setStyle(skia.Paint.kStroke_Style)
        p.setStrokeCap(skia.Paint.kRound_Cap)
        al = int(255 * strength * (0.55 if n == 0 else 0.7))
        for x, y, t, q, l in zip(xs.tolist(), ys.tolist(), ang.tolist(), cols.tolist(), lens.tolist()):
            p.setColor(skia.Color(q[0], q[1], q[2], al))
            p.setStrokeWidth(size * 0.42)
            dx, dy = math.cos(t) * l / 2, math.sin(t) * l / 2
            c.drawLine(x - dx, y - dy, x + dx, y + dy, p)
    img = pixels(out)
    if keep is not None:  # 0..1 mask of fine detail to leave alone
        img = (img * (1 - keep[..., None]) + a * keep[..., None]).astype(np.uint8)
    return img


def crisp_mask(L):
    if not L.crisp:
        return None
    s = surface(L.w * S, L.h * S)
    s.getCanvas().scale(S, S)
    for x, y, r in L.crisp:
        s.getCanvas().drawPath(oval(x, y, r), paint((255, 255, 255)))
    return pixels(s)[..., 3].astype(np.float32) / 255


# ------------------------------------------------------------------ things in a landscape

def cumulus(L, cx, base, w, h, lit, mid, dark, n=150, lean=0.0):
    """A summer cloud: crisp where the sun hits, dissolving underneath."""
    r = L.r
    bumps = [(r.uniform(-0.75, 0.75), r.uniform(0.45, 1.0), r.uniform(0.18, 0.42)) for _ in range(6)]
    bumps.append((lean, 1.0, 0.34))

    def top(x):
        return max((k * math.exp(-((x - m) / s) ** 2) for m, k, s in bumps), default=0) * (1 - abs(x) ** 3.5) + 0.06

    body = curve([(cx - w * 0.5, base, 0)] + [(cx + x * w / 2, base - top(x) * h * 0.86) for x in np.linspace(-0.94, 0.94, 26).tolist()] + [(cx + w * 0.5, base, 0)])
    L.shade(body, (0, base - h), (0, base), [mix(mid, lit, 0.6), mid, dark])
    puffs = []
    for i in range(int(n * 1.5)):
        x = float(np.clip(r.uniform(-1, 1) if i % 3 else r.normal(0, 0.4), -0.97, 0.97))
        t = top(x)
        rim = i % 2 == 0                 # half of them crown the edge, close together
        y = t * (r.uniform(0.80, 0.93) if rim else r.uniform(0.0, 0.86))
        size = h * (r.uniform(0.045, 0.10) if rim else r.uniform(0.09, 0.19)) * (0.55 + 0.45 * t)
        puffs.append((x, y, size, t))
    puffs.sort(key=lambda p: -p[1])
    for x, y, size, t in puffs:
        px, py = cx + x * w / 2, base - y * h
        k = min(1, max(0, y / 0.9))      # higher puffs are whiter
        side = max(0, x - lean) * 0.5
        hi = mix(mid, lit, min(1, 0.35 + k * 0.9 - side * 0.5))
        md = mix(dark, mid, min(1, 0.25 + k * 0.8))
        p = skia.Paint(AntiAlias=True, Shader=radial((px - size * 0.42, py - size * 0.55), size * 1.62,
                       [(hi, 255), (hi, 250), (md, 225), (mix(dark, md, 0.4), 90), (dark, 0)], [0, 0.36, 0.62, 0.84, 1]))
        L.c.drawOval(skia.Rect.MakeXYWH(px - size * 1.06, py - size * 0.92, size * 2.12, size * 1.84), p)
    for i in range(16):                  # a soft flat floor
        x = r.uniform(-0.9, 0.9)
        L.c.drawOval(skia.Rect.MakeXYWH(cx + x * w / 2 - w * 0.10, base - h * 0.05 + r.uniform(-3, 5), w * 0.2, h * 0.09), paint(mix(dark, mid, r.uniform(0, 0.6)), 80, blur=5))


def wisps(L, y0, y1, c, n=20, a=90):
    for _ in range(n):
        x, y, w = L.u(0, L.w), L.u(y0, y1), L.u(60, 260)
        L.fill(curve([(x - w / 2, y), (x - w * 0.1, y - L.u(2, 6)), (x + w / 2, y - L.u(0, 5)), (x, y + L.u(1, 4))]), c, int(L.u(0.4, 1) * a), blur=2.5)


def ridge(L, y, amp, seed, rough=1.0):
    r = np.random.default_rng(seed)
    k = [(r.uniform(0.5, 1.6), r.uniform(0, 6.3), 1.0), (r.uniform(2, 4), r.uniform(0, 6.3), 0.4), (r.uniform(6, 10), r.uniform(0, 6.3), 0.13 * rough)]
    return lambda x: y - amp * sum(w * math.sin(f * x / W * 6.28 + p) for f, p, w in k)


def hill(L, f, top, bottom, y1=H, light=None, step=16):
    pts = [(x, f(x)) for x in range(-step, L.w + step * 2, step)]
    path = curve(pts, False)
    path.lineTo(L.w + step * 2, y1); path.lineTo(-step, y1); path.close()
    ys = [p[1] for p in pts]
    L.shade(path, (0, min(ys)), (0, y1), [top, bottom])
    if light:
        for x0 in range(-60, L.w, 70):
            x = x0 + L.u(-30, 30)
            L.c.save(); L.c.clipPath(path, skia.ClipOp.kIntersect, True)
            L.fill(oval(x, f(x) + L.u(6, 26), L.u(40, 110), L.u(4, 12), L.u(-6, 6)), light, 90, blur=7)
            L.c.restore()
    return path


def leaf_shape(x, y, size, turn):
    """One brush dab in the shape of a leaf."""
    a = math.radians(turn)
    ux, uy = math.cos(a) * size, math.sin(a) * size
    path = skia.Path()
    path.moveTo(x - ux, y - uy)
    path.quadTo(x - uy * 0.62, y + ux * 0.62, x + ux, y + uy)
    path.quadTo(x + uy * 0.62, y - ux * 0.62, x - ux, y - uy)
    return path


def tree(L, x, y, r, leaf, trunk=(92, 64, 52), light=(255, 240, 130), n=9, dabs=1.0, lean=0.0):
    """Sprays of separate leaves in four flat greens: almost black inside, sunlit on the upper left."""
    deep, dark = mix(leaf, (10, 30, 44), 0.72), mix(leaf, (14, 46, 50), 0.46)
    sunny = mix(leaf, light, 0.46)
    if trunk:
        t = limb([(x - r * 0.04, y + 3, r * 0.24), (x + lean * r * 0.3, y - r * 0.6, r * 0.15), (x + lean * r, y - r * 1.4, r * 0.09)])
        L.fill(t, shadow_of(trunk))
        L.fill(limb([(x - r * 0.10, y + 2, r * 0.09), (x - r * 0.04 + lean * r * 0.3, y - r * 0.6, r * 0.06), (x - r * 0.02 + lean * r, y - r * 1.3, r * 0.03)]), light_of(trunk, 0.7))
        for k in (-1, 1):
            L.fill(limb([(x + lean * r * 0.5, y - r * 0.8, r * 0.08), (x + k * r * 0.35 + lean * r, y - r * 1.35, r * 0.04)]), shadow_of(trunk))
    clumps = []
    for i in range(n):
        a = i / n * 6.28 + L.u(-0.3, 0.3)
        d = L.u(0.35, 0.80)
        clumps.append((x + lean * r + math.cos(a) * r * d * 1.1, y - r * 1.75 + math.sin(a) * r * d * 0.8, r * L.u(0.34, 0.5)))
    clumps.append((x + lean * r, y - r * 1.8, r * 0.6))
    clumps.sort(key=lambda c: c[1])
    L.crisp += [(cx, cy, cr * 1.2) for cx, cy, cr in clumps]
    size = max(1.6, r * 0.062)
    many = min(420, 60 + r * 2.6) * dabs
    for cx, cy, cr in clumps:
        for _ in range(int(many * 0.5)):   # the ragged dark mass behind
            a, d = L.u(0, 6.28), math.sqrt(L.u(0, 1)) * cr * 1.08
            L.fill(leaf_shape(cx + math.cos(a) * d, cy + math.sin(a) * d * 0.88, size * 1.5, L.u(0, 180)), deep)
        L.fill(oval(cx, cy, cr * 0.9, cr * 0.76), deep)
    for cx, cy, cr in clumps:
        spots = []
        for _ in range(int(many)):
            a, d = L.u(0, 6.28), math.sqrt(L.u(0, 1)) * cr
            px, py = math.cos(a) * d, math.sin(a) * d * 0.88
            spots.append((px, py, (-px * 0.62 - py * 0.78) / cr + L.u(-0.24, 0.24)))
        spots.sort(key=lambda q: q[2])     # sunlit leaves lie on top
        for px, py, lit in spots:
            c = sunny if lit > 0.62 else leaf if lit > 0.12 else dark if lit > -0.38 else None
            if c:                           # leaves hang outwards and down
                L.fill(leaf_shape(cx + px, cy + py, size * L.u(0.8, 1.25), math.degrees(math.atan2(py + cr * 0.55, px)) + L.u(-28, 28)), c)


def grass(L, y0, y1, lo, hi, n=2600, tall=(8, 26), lean=0.25, x0=0, x1=None, tip=None):
    """Blades from back to front, taller and brighter as they come nearer."""
    ys = np.sort(L.r.uniform(0, 1, n) ** 0.8)
    x1 = x1 or L.w
    for t in ys.tolist():
        x, y = L.u(x0 - 10, x1 + 10), y0 + (y1 - y0) * t
        h = (tall[0] + (tall[1] - tall[0]) * t) * L.u(0.6, 1.3)
        d = L.u(-0.5, 1.0) * h * lean
        c = mix(lo, hi, L.u(0, 1))
        w = 0.8 + 1.8 * t
        path = skia.Path(); path.moveTo(x - w, y); path.quadTo(x + d * 0.2, y - h * 0.6, x + d, y - h); path.quadTo(x + d * 0.3 + w, y - h * 0.5, x + w, y); path.close()
        L.fill(path, c)
        if tip and L.r.random() < 0.55:
            L.fill(oval(x + d, y - h, 1.3 + 1.4 * t, 2.8 + 4.2 * t, 14), mix(tip, (255, 244, 200), L.u(0, 0.5)))


def flowers(L, y0, y1, colors, n=160, size=(1.2, 4.2)):
    for t in np.sort(L.r.uniform(0, 1, n)).tolist():
        x, y = L.u(0, L.w), y0 + (y1 - y0) * t
        s = size[0] + (size[1] - size[0]) * t
        c = colors[int(L.r.integers(len(colors)))]
        for a in range(5):
            q = a / 5 * 6.28
            L.fill(oval(x + math.cos(q) * s * 0.75, y + math.sin(q) * s * 0.55, s * 0.62, s * 0.5), c)
        L.fill(oval(x, y, s * 0.4), (246, 204, 98))


def tower(L, x, y, w, h, wall, roof, lit=None, windows=2):
    L.shade(poly([(x - w / 2, y), (x - w * 0.46, y - h), (x + w * 0.46, y - h), (x + w / 2, y)]), (x - w / 2, 0), (x + w / 2, 0), [light_of(wall, 0.8), wall, shadow_of(wall)], [0, 0.45, 1])
    L.shade(curve([(x - w * 0.66, y - h, 0), (x - w * 0.18, y - h - w * 0.9), (x, y - h - w * 1.9, 0), (x + w * 0.18, y - h - w * 0.9), (x + w * 0.66, y - h, 0)]), (x - w / 2, 0), (x + w / 2, 0), [light_of(roof), roof, shadow_of(roof)], [0, 0.4, 1])
    for i in range(windows):
        L.fill(rrect(x - w * 0.10, y - h * (0.8 - i * 0.3), w * 0.2, w * 0.34, w * 0.1), lit or shadow_of(wall, 1.6))


def castle(L, x, y, k, wall, roof, lit=None):
    for dx, w, h in ((-58, 15, 44), (52, 16, 50), (-30, 17, 70), (30, 18, 82), (-8, 14, 96), (8, 24, 112)):
        tower(L, x + dx * k, y, w * k, h * k, wall, roof, lit)
    L.shade(poly([(x - 70 * k, y + 4), (x - 70 * k, y - 26 * k), (x + 66 * k, y - 26 * k), (x + 66 * k, y + 4)]), (x - 70 * k, 0), (x + 66 * k, 0), [light_of(wall, 0.7), wall, shadow_of(wall, 0.8)])
    for i in range(12):
        L.fill(rrect(x - 70 * k + i * 11.6 * k, y - 31 * k, 6 * k, 7 * k, 0.5), wall)
        if lit and i % 2:
            L.fill(rrect(x - 66 * k + i * 11 * k, y - 17 * k, 3.4 * k, 6 * k, 1.5 * k), lit)


# ------------------------------------------------------------------ the scenes

def tiled_clouds(seed, spec, colors, w=1920, sizes=(13, 7)):
    """A band of clouds that repeats seamlessly: each cloud is drawn on both sides of the seam."""
    out = None
    L = Layer(seed, w + 1200, H)
    for cx, base, cw, ch, n, lean in spec:
        k = Layer(seed + int(cx), 1200, H)
        cumulus(k, 600, base, cw, ch, *colors, n=n, lean=lean)
        img = skia.Image.fromarray(k.image(), colorType=skia.kRGBA_8888_ColorType)
        for shift in (0, w):
            L.c.drawImageRect(img, skia.Rect.MakeXYWH(cx - 600 + shift, 0, 1200, H), skia.SamplingOptions(skia.FilterMode.kLinear))
            L.c.drawImageRect(img, skia.Rect.MakeXYWH(cx - 600 + shift - w, 0, 1200, H), skia.SamplingOptions(skia.FilterMode.kLinear))
    a = np.ascontiguousarray(L.image()[:, :int(w * S)])
    return a


def valley():
    """The title: high summer, before anybody forgot anything."""
    sky = Layer(1)
    sky.wash((0, 0), (0, 470), [(58, 128, 190), (104, 172, 212), (172, 212, 222), (232, 236, 214)], [0, 0.4, 0.75, 1])
    wisps(sky, 30, 210, (244, 248, 246), 26, 110)
    clouds = tiled_clouds(11, [(330, 420, 760, 330, 330, -0.1), (1010, 410, 560, 200, 190, 0.1), (1520, 425, 860, 380, 360, 0.15)],
                          ((255, 253, 244), (226, 234, 238), (142, 172, 202)))
    far = Layer(3)
    hill(far, ridge(far, 408, 20, 5), (138, 176, 196), (160, 198, 194))
    hill(far, ridge(far, 430, 18, 8), (128, 176, 168), (156, 196, 160), light=(196, 220, 176))
    castle(far, 905, 418, 1.0, (232, 222, 206), (112, 128, 158))
    for i in range(70):
        x = far.u(0, W); y = 428 + far.u(4, 18); far.fill(oval(x, y, far.u(5, 12), far.u(4, 8)), mix((88, 140, 118), (128, 172, 130), far.u(0, 1)))
    hill(far, ridge(far, 470, 22, 14), (142, 188, 122), (120, 172, 104), light=(206, 222, 138))
    for i in range(16):
        x = far.u(0, W); tree(far, x, 478 + far.u(-6, 12), far.u(8, 15), (84, 138, 86), n=6)
    # a road, winding up to the castle
    road = curve([(640, 720, 0), (560, 640), (700, 575), (640, 530), (770, 497), (850, 462, 0), (858, 462, 0), (790, 500), (672, 532), (750, 578), (640, 640), (760, 720, 0)])
    near = Layer(4)
    hill(near, ridge(near, 552, 16, 21), (134, 184, 92), (88, 146, 74), light=(214, 222, 118))
    near.c.save(); near.fill(road, (228, 210, 166), 235); near.c.restore()
    for i in range(7):
        x = near.u(0, W); tree(near, x, 560 + near.u(-4, 14), near.u(18, 30), (74, 132, 76), n=8)
    grass(near, 590, 740, (72, 132, 66), (164, 198, 92), 2600, (5, 22))
    flowers(near, 600, 716, [(255, 252, 240), (246, 186, 178), (250, 222, 130)], 260)
    tree(near, 96, 640, 150, (82, 140, 74), n=14, dabs=1.3, lean=0.15)
    front = Layer(5, W + 80, 150)
    grass(front, 110, 158, (52, 108, 58), (142, 184, 80), 760, (30, 86), 0.3)
    flowers(front, 60, 140, [(255, 252, 240), (246, 178, 168), (250, 218, 120)], 46, (3, 6.5))
    return {"sky": sky, "cloud": clouds, "far": far, "near": near, "front": front}


def fields():
    """Act 1: late gold afternoon over wheat that nobody has come to cut."""
    sky = Layer(21)
    sky.wash((0, 0), (0, 300), [(92, 150, 188), (152, 192, 200), (236, 220, 178), (252, 226, 168)], [0, 0.42, 0.82, 1])
    sky.glow(250, 210, 420, (255, 240, 190), 190)
    wisps(sky, 20, 170, (255, 246, 224), 24, 120)
    clouds = tiled_clouds(31, [(260, 252, 640, 190, 240, -0.2), (900, 246, 420, 110, 130, 0.1), (1440, 256, 780, 226, 280, 0.1)],
                          ((255, 249, 228), (246, 224, 198), (174, 176, 194)))
    far = Layer(23)
    hill(far, ridge(far, 236, 16, 35), (156, 176, 178), (188, 192, 164))
    hill(far, ridge(far, 254, 11, 38), (150, 172, 124), (196, 186, 118), light=(236, 216, 140))
    for i in range(46):
        x = far.u(0, W); far.fill(oval(x, 256 + far.u(-2, 8), far.u(5, 13), far.u(4, 8)), mix((98, 128, 90), (150, 158, 96), far.u(0, 1)))
    for x, k in ((560, 1.0), (620, 0.8), (1030, 0.9)):   # empty farmhouses
        far.shade(poly([(x - 16 * k, 266), (x - 16 * k, 252 - 4 * k), (x + 16 * k, 252 - 4 * k), (x + 16 * k, 266)]), (x - 16, 0), (x + 16, 0), [(250, 234, 204), (196, 176, 166)])
        far.shade(poly([(x - 20 * k, 252 - 3 * k), (x - 9 * k, 238 - 5 * k), (x + 11 * k, 238 - 5 * k), (x + 20 * k, 252 - 3 * k)]), (x - 20, 0), (x + 20, 0), [(206, 126, 88), (146, 84, 76)])
        far.fill(rrect(x - 3 * k, 256, 5 * k, 7 * k, 1), (92, 72, 76))
    near = Layer(24)
    hill(near, lambda x: GROUND + 6 + 5 * math.sin(x / 190), (226, 192, 104), (196, 158, 82), 420)
    for i in range(9):      # rows the plough left
        near.c.drawPath(curve([(640 + (i - 4) * 40, 268), (640 + (i - 4) * 120, 320), (640 + (i - 4) * 330, 420)], False), paint((180, 140, 78), 60, 5))
    grass(near, 272, 372, (184, 142, 70), (244, 210, 118), 3400, (8, 30), 0.35, tip=(232, 188, 96))
    # the trodden clearing where they fight
    path = curve([(-20, 372, 0), (240, 356), (640, 350), (1040, 356), (1300, 370, 0), (1300, 740, 0), (-20, 740, 0)])
    near.shade(path, (0, 350), (0, 560), [(222, 198, 134), (178, 168, 100), (124, 142, 82)], [0, 0.28, 1])
    for i in range(130):
        near.fill(oval(near.u(0, W), near.u(368, 470), near.u(14, 70), near.u(2, 6)), mix((238, 212, 146), (164, 142, 88), near.u(0, 1)), 110, blur=1.5)
    grass(near, 362, 384, (160, 146, 78), (226, 200, 112), 520, (6, 16), 0.3)
    grass(near, 440, 760, (92, 128, 70), (182, 184, 96), 3000, (8, 34), 0.3)
    flowers(near, 440, 720, [(255, 250, 232), (222, 98, 76), (246, 206, 110)], 190, (1.6, 5))
    for i, x in enumerate(range(860, 1330, 74)):     # a leaning fence
        near.fill(limb([(x, 366, 8), (x + near.u(-4, 5), 318, 7)]), (150, 118, 92)); near.fill(limb([(x - 2, 364, 2.4), (x - 1, 322, 2.2)]), (206, 176, 136))
    for yy in (332, 350):
        near.fill(limb([(846, yy + 3, 5), (1060, yy - 3, 5), (1300, yy + 2, 5)]), (164, 130, 100)); near.fill(limb([(846, yy + 1.4, 1.6), (1060, yy - 4.6, 1.6), (1300, yy, 1.6)]), (222, 192, 150))
    tree(near, 40, 366, 92, (126, 146, 72), n=12, light=(255, 232, 140), lean=0.1)
    front = Layer(25, W + 80, 150)
    grass(front, 116, 160, (122, 112, 56), (228, 188, 96), 620, (34, 92), 0.34, tip=(238, 196, 104))
    return {"sky": sky, "cloud": clouds, "far": far, "near": near, "front": front}


def archive():
    """Act 2: a library the river moved into. Green light, and pages going by."""
    sky = Layer(41)
    sky.wash((0, 0), (0, 420), [(48, 92, 104), (92, 150, 148), (168, 206, 180)], [0, 0.5, 1])
    # tall windows with the sun behind them, and an open roof
    for i, x in enumerate((170, 405, 640, 875, 1110)):
        w = 104 if i == 2 else 84
        top = 6 if i == 2 else 30
        arch = curve([(x - w / 2, 280, 0), (x - w / 2, top + 60), (x, top, 0), (x + w / 2, top + 60), (x + w / 2, 280, 0)])
        sky.glow(x, 130, 190, (232, 246, 200), 150)
        sky.shade(arch, (0, top), (0, 280), [(250, 252, 222), (206, 236, 204), (158, 208, 186)])
        sky.c.save(); sky.c.clipPath(arch, skia.ClipOp.kIntersect, True)
        for k in range(5):   # leaves outside
            tree(sky, x + sky.u(-60, 60), 300, sky.u(26, 44), (134, 184, 126), None, n=6)
        for dx in (-w / 4, 0, w / 4):
            sky.c.drawLine(x + dx, top, x + dx, 290, paint((70, 104, 104), 230, 3.4))
        for yy in range(80, 280, 40):
            sky.c.drawLine(x - w, yy, x + w, yy, paint((70, 104, 104), 210, 2.2))
        sky.c.restore()
        sky.c.drawPath(arch, paint((58, 88, 92), 255, 9)); sky.c.drawPath(moved(arch, -2, -1), paint((132, 164, 150), 200, 3))
    far = Layer(43)
    books = [(154, 86, 78), (188, 148, 88), (84, 120, 118), (112, 92, 126), (206, 186, 142), (74, 100, 128), (128, 146, 98)]
    for x, w, top, tone in ((52, 150, 34, 0.0), (288, 118, 62, 0.25), (523, 96, 84, 0.42), (757, 96, 84, 0.42), (992, 118, 62, 0.25), (1228, 150, 34, 0.0)):
        haze = (142, 184, 170)
        wood = mix((92, 80, 76), haze, tone)
        far.fill(rrect(x - w / 2 - 7, top - 12, w + 14, 300, 3), shadow_of(wood, 0.8)); far.fill(rrect(x - w / 2 - 11, top - 16, w + 22, 11, 3), light_of(wood, 0.6))
        for yy in range(top + 2, 290, 32):
            far.fill(rrect(x - w / 2, yy, w, 27, 1), mix((44, 52, 60), haze, tone))
            bx = x - w / 2 + 2
            while bx < x + w / 2 - 6:
                bw, bh = far.u(4, 9), far.u(16, 25)
                if far.r.random() < 0.86:
                    c = mix(books[int(far.r.integers(len(books)))], haze, tone + 0.08)
                    far.fill(rrect(bx, yy + 27 - bh, bw, bh, 0.8), c); far.fill(rrect(bx, yy + 27 - bh, bw * 0.3, bh, 0.8), light_of(c, 0.8), 150)
                bx += bw + 0.6
        for k in range(16):     # moss and creepers over the top
            a = far.u(x - w / 2 - 8, x + w / 2 + 8); d = far.u(6, 60); g = mix((92, 144, 98), haze, tone)
            far.c.drawPath(curve([(a, top - 14), (a + far.u(-5, 5), top - 14 + d * 0.5), (a + far.u(-7, 7), top - 14 + d)], False), paint(g, 230, 1.8))
            for j in range(int(d / 5)):
                far.fill(oval(a + far.u(-5, 5), top - 14 + j * 5, 3, 2, far.u(0, 180)), mix(g, (214, 232, 150), far.u(0, 0.5)))
    near = Layer(44)
    water = poly([(-5, 258), (1285, 258), (1285, 730), (-5, 730)])
    near.shade(water, (0, 258), (0, 720), [(172, 214, 190), (92, 156, 152), (40, 92, 106), (28, 66, 84)], [0, 0.2, 0.6, 1])
    for x in (170, 405, 640, 875, 1110):    # windows, broken up on the water
        for k in range(26):
            y = 262 + k * 6.2; near.fill(oval(x + near.u(-9, 9) * (1 + k * 0.12), y, near.u(18, 44), near.u(1.0, 2.4)), (238, 250, 214), int(170 - k * 5))
    for x in (52, 288, 523, 757, 992, 1228):
        for k in range(18):
            near.fill(oval(x + near.u(-8, 8), 262 + k * 6, near.u(30, 62), near.u(1.4, 3)), (52, 92, 96), int(110 - k * 5))
    # the reading-room floor, just out of the water
    slab = curve([(-20, 378, 0), (200, 362), (640, 354), (1080, 362), (1300, 376, 0), (1300, 470, 0), (1080, 452), (640, 462), (200, 454), (-20, 474, 0)], tension=0.3)
    near.fill(moved(slab, 0, 12), (38, 74, 86), 200, blur=8)
    near.fill(moved(slab, 0, 9), (72, 96, 100)); near.shade(slab, (0, 354), (0, 466), [(202, 214, 188), (150, 172, 158)])
    near.c.save(); near.c.clipPath(slab, skia.ClipOp.kIntersect, True)
    for i in range(-14, 15):
        near.c.drawLine(640 + i * 62, 350, 640 + i * 98, 474, paint((104, 128, 122), 150, 1.8))
    for yy in (374, 396, 424):
        near.c.drawPath(curve([(-20, yy + 14), (640, yy - 2), (1300, yy + 12)], False), paint((104, 128, 122), 150, 1.8))
    for i in range(80):
        near.fill(oval(near.u(0, W), near.u(356, 460), near.u(10, 40), near.u(2, 6)), mix((128, 164, 108), (214, 224, 176), near.u(0, 1)), 110, blur=1.6)
    near.c.restore()
    for x, d in ((60, 1), (1215, -1), (980, 1), (330, -1)):      # books left where they fell
        for k in range(3 if x in (60, 1215) else 1):
            c = books[(x + k * 2) % len(books)]; y = 392 - k * 9
            near.fill(rrect(x - 20 + k * 3 * d, y - 9, 40, 9, 2), c); near.fill(rrect(x - 17 + k * 3 * d, y - 6.4, 38, 4.6, 1), (240, 230, 202)); near.fill(rrect(x - 20 + k * 3 * d, y - 9, 40, 2, 1), light_of(c), 200)
    for i in range(34):
        x, y = near.u(0, W), near.u(486, 716); s = near.u(12, 30); g = mix((72, 134, 98), (142, 182, 110), near.u(0, 1))
        near.fill(oval(x + 2, y + 3, s, s * 0.34), (24, 60, 74), 150, blur=2); pad = curve([(x, y, 0), (x + s, y - s * 0.12), (x + s * 0.3, y + s * 0.34), (x - s * 0.8, y + s * 0.2), (x - s * 0.7, y - s * 0.2), (x + s * 0.3, y - s * 0.32)]); near.fill(pad, g)
        near.c.drawPath(curve([(x - s * 0.7, y - s * 0.2), (x, y - s * 0.34), (x + s * 0.5, y - s * 0.28)], False), paint((220, 236, 170), 200, 1.4))
        if i % 4 == 0:
            for a in range(7):
                q = 3.14 + a / 6 * 3.14; near.fill(oval(x + math.cos(q) * 6, y - 5 + math.sin(q) * 6, 5, 2.6, math.degrees(q)), (250, 226, 226))
            near.fill(oval(x, y - 5, 2.5), (246, 208, 110))
    front = Layer(45, W + 80, 150)
    for i in range(110):
        x = front.u(0, W + 80); h = front.u(40, 120); d = front.u(-6, 22); c = mix((36, 88, 80), (110, 156, 96), front.u(0, 1))
        path = skia.Path(); path.moveTo(x - 2.4, 156); path.quadTo(x, 150 - h * 0.6, x + d, 150 - h); path.quadTo(x + 4, 150 - h * 0.4, x + 2.8, 156); path.close(); front.fill(path, c)
    return {"sky": sky, "far": far, "near": near, "front": front}


def _terrace(night):
    """Act 3, and the last fight: the palace terrace, at sunset and then with the moon up."""
    sky = Layer(61)
    if night:
        sky.wash((0, 0), (0, 300), [(30, 32, 76), (58, 52, 116), (116, 84, 156), (170, 122, 176)], [0, 0.45, 0.85, 1])
        for i in range(260):
            s = sky.u(0.5, 1.7); sky.fill(oval(sky.u(0, W), sky.u(0, 230) ** 1.0, s), (255, 248, 226), int(sky.u(90, 255)))
        sky.glow(930, 110, 250, (232, 214, 255), 170); sky.fill(oval(930, 110, 52), (255, 246, 224)); sky.fill(oval(912, 100, 11, 9), (232, 216, 214), 150); sky.fill(oval(944, 124, 15, 12), (232, 216, 214), 130); sky.fill(oval(948, 92, 7), (232, 216, 214), 120)
        wisps(sky, 60, 230, (176, 132, 206), 30, 90)
        colors = ((214, 184, 232), (138, 108, 172), (70, 62, 122))
    else:
        sky.wash((0, 0), (0, 300), [(76, 96, 158), (156, 128, 178), (238, 158, 142), (255, 208, 140)], [0, 0.4, 0.78, 1])
        sky.glow(300, 240, 460, (255, 226, 150), 230); sky.fill(oval(300, 232, 34), (255, 246, 206))
        wisps(sky, 20, 200, (255, 206, 176), 34, 130)
        colors = ((255, 226, 184), (232, 158, 150), (134, 108, 160))
    clouds = tiled_clouds(71, [(300, 250, 720, 150, 220, -0.3), (980, 240, 460, 96, 130, 0.0), (1500, 254, 700, 176, 240, 0.0)], colors)
    haze = (150, 116, 176) if night else (236, 172, 152)
    wall = (112, 98, 152) if night else (214, 166, 150)
    roof = (72, 66, 122) if night else (134, 98, 138)
    lamp = (226, 178, 255) if night else (255, 236, 160)
    far = Layer(63)
    hill(far, ridge(far, 246, 10, 65), mix(haze, (90, 80, 140), 0.25), haze)
    for x, w, h in ((60, 40, 130), (150, 26, 90), (1218, 44, 150), (1120, 28, 104), (470, 22, 64), (800, 22, 70)):
        tower(far, x, 272, w, h, wall, roof, lamp, 3)
    castle(far, 640, 268, 1.35, mix(wall, haze, 0.35), mix(roof, haze, 0.3), lamp)
    r = far.r
    for i in range(48):       # the town below, lamps being lit
        x, y, s = far.u(0, W), far.u(256, 274), far.u(9, 17); q = mix(wall, haze, far.u(0, 0.5))
        far.fill(poly([(x - s, y + 20), (x - s, y), (x, y - s * 0.8), (x + s, y), (x + s, y + 20)]), q); far.fill(poly([(x - s * 1.15, y + 1), (x, y - s * 0.9), (x + s * 1.15, y + 1)]), mix(roof, (190, 104, 96), 0.0 if night else 0.4))
        far.fill(rrect(x - 1.6, y + 3, 3.2, 4.4, 1), lamp)
    stone = (124, 112, 164) if night else (226, 186, 164)
    near = Layer(64)
    # balustrade
    near.shade(rrect(-10, 286, 1300, 11, 2), (0, 286), (0, 297), [light_of(stone), stone])
    for x in range(6, 1290, 27):
        near.shade(curve([(x - 5, 297, 0), (x - 3, 304), (x - 7, 318), (x - 4, 332), (x - 6, 338, 0), (x + 6, 338, 0), (x + 4, 332), (x + 7, 318), (x + 3, 304), (x + 5, 297, 0)]), (x - 7, 0), (x + 7, 0), [light_of(stone, 1.2), stone, shadow_of(stone)])
    near.shade(rrect(-10, 337, 1300, 14, 2), (0, 337), (0, 351), [stone, shadow_of(stone)])
    for x in (40, 432, 850, 1240):
        near.shade(rrect(x - 17, 266, 34, 88, 3), (x - 17, 0), (x + 17, 0), [light_of(stone), stone, shadow_of(stone)]); near.fill(rrect(x - 21, 260, 42, 9, 2), light_of(stone, 0.8)); near.fill(rrect(x - 21, 344, 42, 12, 2), shadow_of(stone, 0.5))
        near.fill(rrect(x - 3, 236, 6, 24, 1), shadow_of(roof)); near.glow(x, 226, 60, lamp, 200); near.fill(rrect(x - 9, 212, 18, 25, 4), light_of(lamp)); near.fill(curve([(x - 12, 213, 0), (x, 200, 0), (x + 12, 213, 0)]), roof); near.fill(rrect(x - 11, 235, 22, 4, 1), roof)
    floor = poly([(-10, 350), (1290, 350), (1290, 730), (-10, 730)])
    near.shade(floor, (0, 350), (0, 720), [light_of(stone, 0.5), stone, shadow_of(stone, 0.9), shadow_of(shadow_of(stone))], [0, 0.2, 0.62, 1])
    near.c.save(); near.c.clipPath(floor)
    ys = [350, 362, 378, 400, 430, 472, 530, 612, 730]
    for a, b in zip(ys, ys[1:]):
        for i in range(-26, 27):
            f0, f1 = (a - 180) / 170, (b - 180) / 170
            if (i + ys.index(a)) % 2 == 0:
                near.fill(poly([(640 + i * 44 * f0, a), (640 + (i + 1) * 44 * f0, a), (640 + (i + 1) * 44 * f1, b), (640 + i * 44 * f1, b)]), mix(stone, (170, 104, 124) if not night else (84, 72, 138), 0.55), 150)
    if not night:
        near.fill(curve([(120, 350, 0), (420, 350, 0), (760, 730, 0), (200, 730, 0)]), (255, 226, 160), 70, blur=26)
    else:
        near.fill(curve([(860, 350, 0), (1000, 350, 0), (980, 730, 0), (600, 730, 0)]), (214, 196, 255), 70, blur=26)
    near.c.restore()
    rose = (150, 96, 170) if night else (214, 92, 100)
    leaf = (62, 84, 108) if night else (104, 120, 92)
    for cx in (0, 1280, 640):
        for i in range(90 if cx != 640 else 34):
            x = cx + near.r.normal(0, 72 if cx != 640 else 40); y = 352 - abs(near.r.normal(0, 20)) ; near.fill(oval(x, y, 7, 4.4, near.u(0, 180)), mix(leaf, (226, 214, 150), near.u(0, 0.35)))
        for i in range(22 if cx != 640 else 8):
            x = cx + near.r.normal(0, 66 if cx != 640 else 36); y = 348 - abs(near.r.normal(0, 18)); s = near.u(4, 7.5)
            near.fill(oval(x, y, s), shadow_of(rose, 0.7)); near.fill(oval(x - 1, y - 1, s * 0.75), rose); near.fill(oval(x - 1.6, y - 1.8, s * 0.36), light_of(rose, 1.3))
    front = Layer(65, W + 80, 150)
    for i in range(230):
        x = front.u(0, W + 80); y = 150 - abs(front.r.normal(0, 26)); front.fill(oval(x, y, front.u(9, 17), front.u(5, 9), front.u(0, 180)), mix(shadow_of(leaf, 1.2), leaf, front.u(0, 1)))
    for i in range(44):
        x = front.u(0, W + 80); y = 146 - abs(front.r.normal(0, 28)); s = front.u(8, 14)
        front.fill(oval(x, y, s), shadow_of(rose, 1.1)); front.fill(oval(x - 2, y - 2, s * 0.76), rose); front.fill(oval(x - 3, y - 4, s * 0.4), light_of(rose, 1.2)); front.c.drawPath(curve([(x - s * 0.4, y), (x, y + s * 0.4), (x + s * 0.5, y - s * 0.1)], False), paint(shadow_of(rose, 1.2), 220, 1.5))
    return {"sky": sky, "cloud": clouds, "far": far, "near": near, "front": front}


def crown():
    return _terrace(False)


def rite():
    return _terrace(True)


def camp():
    """Campfires and supper: a clear night, and somewhere soft to sit."""
    sky = Layer(81)
    sky.wash((0, 0), (0, 420), [(22, 38, 84), (40, 70, 118), (86, 124, 150), (148, 166, 160)], [0, 0.45, 0.85, 1])
    band = [(x, 120 + 60 * math.sin(x / 300) - x * 0.03) for x in range(-20, 1300, 60)]
    sky.c.drawPath(curve(band, False), paint((150, 170, 210), 46, 110, blur=34)); sky.c.drawPath(curve(band, False), paint((220, 210, 226), 40, 40, blur=16))
    for i in range(520):
        x = sky.u(0, W); y = 120 + 60 * math.sin(x / 300) - x * 0.03 + sky.r.normal(0, 60) if i < 280 else sky.u(0, 380); s = abs(sky.r.normal(0, 0.8)) + 0.45
        sky.fill(oval(x, y, s), mix((255, 246, 216), (196, 220, 255), sky.u(0, 1)), int(sky.u(90, 255)))
    far = Layer(83)
    hill(far, ridge(far, 396, 24, 85), (62, 92, 124), (74, 108, 122)); hill(far, ridge(far, 426, 16, 87), (44, 76, 96), (52, 88, 92))
    for i in range(80):
        x = far.u(0, W); h = far.u(18, 44); y = 436 + far.u(-5, 10); far.fill(curve([(x - h * 0.26, y, 0), (x - h * 0.1, y - h * 0.6), (x, y - h, 0), (x + h * 0.1, y - h * 0.6), (x + h * 0.26, y, 0)]), mix((32, 60, 78), (46, 82, 90), far.u(0, 1)))
    near = Layer(84)
    hill(near, ridge(near, 462, 9, 91), (58, 96, 84), (30, 58, 62), light=(96, 134, 100))
    near.glow(640, 520, 430, (255, 178, 92), 120)
    grass(near, 480, 750, (30, 62, 58), (92, 128, 84), 3400, (6, 28), 0.3)
    near.glow(640, 540, 330, (255, 190, 100), 80)
    flowers(near, 500, 716, [(190, 206, 226), (176, 170, 214)], 130, (1.4, 4))
    tree(near, 110, 600, 150, (46, 88, 76), (56, 50, 58), (150, 180, 130), n=14, lean=0.1); tree(near, 1200, 580, 124, (42, 82, 74), (56, 50, 58), (150, 180, 130), n=12, lean=-0.15)
    front = Layer(85, W + 80, 150)
    grass(front, 112, 158, (16, 40, 46), (52, 92, 72), 760, (30, 86), 0.3)
    return {"sky": sky, "far": far, "near": near, "front": front}


SCENES = {"valley": valley, "fields": fields, "archive": archive, "crown": crown, "rite": rite, "camp": camp}
SEEDS = {"sky": 7, "cloud": 8, "far": 9, "near": 10, "front": 11}


def build(name):
    layers = SCENES[name]()
    folder = os.path.join(ROOT, "scenes")
    os.makedirs(folder, exist_ok=True)
    for key, L in layers.items():
        a = L if isinstance(L, np.ndarray) else L.image()
        if key == "front":
            a = gouache(a, 11, (6,), 0.35, 5, 0.6)
        elif key == "cloud":
            a = gouache(a, 8, (22, 10), 0.9, 3, 0.55)
        elif key == "sky":
            a = gouache(a, 7, (44, 20), 1.0, 4, 0.7) if name in ("valley", "fields", "archive") else gouache(a, 7, (40,), 0.8, 3, 0.35)
        else:
            a = gouache(a, SEEDS[key], (18, 8, 4), 0.55, 6, 0.6, keep=crisp_mask(L))
        im = Image.fromarray(a)
        if key == "sky":
            im = im.convert("RGB")
        # WebP keeps these small in the repository; Godot reads it directly.
        im.save(os.path.join(folder, f"{name}_{key}.webp"), quality=90, method=4)
    return f"scene {name}: {', '.join(layers)}"
