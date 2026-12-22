"""Drawing kit for the painted look: smooth shapes, cel shading, soft ink lines.

Light always falls from the upper left. `Pen.fill()` gives every shape one flat colour, one crisp
shadow on the far side and a line that thickens away from the light, the way a cel is painted.
"""
import colorsys
import math

import numpy as np
import skia

INK = (74, 50, 48)
LIGHT = (-0.62, -0.78)


# ------------------------------------------------------------------ colour

def hexa(c):
    if isinstance(c, str):
        c = c.lstrip("#")
        return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))
    return c


def mix(a, b, t):
    a, b = hexa(a), hexa(b)
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


## Colours whose shadow isn't the usual blue-violet (skin stays warm).
WARM = {}


def shadow_of(c, k=1.0):
    """Shadows lean to blue-violet instead of just getting darker."""
    if hexa(c) in WARM:
        return mix(c, WARM[hexa(c)], k)
    r, g, b = hexa(c)
    s = (r * 0.58 + 2, g * 0.51 + 2, b * 0.62 + 14)
    return tuple(int(max(0, min(255, o + (v - o) * k))) for o, v in zip((r, g, b), s))


def light_of(c, k=1.0):
    """Lit sides lean to warm cream."""
    return mix(c, (255, 246, 214), 0.34 * k)


def gouache(c):
    """Takes the edge off a colour, as white paint would."""
    return mix(c, (226, 208, 182), 0.05)


def line_of(c):
    """Ink takes a little of the colour it surrounds."""
    h, l, s = colorsys.rgb_to_hls(*[v / 255 for v in hexa(c)])
    r, g, b = colorsys.hls_to_rgb(h, l * 0.30, min(1, s * 0.7))
    return mix((int(r * 255), int(g * 255), int(b * 255)), (40, 26, 28), 0.72)


def col(c, a=255):
    r, g, b = hexa(c)
    return skia.Color(int(r), int(g), int(b), int(a))


def paint(c, a=255, stroke=None, blur=0, blend=None, cap=True):
    p = skia.Paint(AntiAlias=True, Color=col(c, a))
    if stroke is not None:
        p.setStyle(skia.Paint.kStroke_Style)
        p.setStrokeWidth(stroke)
        if cap:
            p.setStrokeCap(skia.Paint.kRound_Cap)
        p.setStrokeJoin(skia.Paint.kRound_Join)
    if blur:
        p.setMaskFilter(skia.MaskFilter.MakeBlur(skia.kNormal_BlurStyle, blur))
    if blend is not None:
        p.setBlendMode(blend)
    return p


def linear(p0, p1, colors, stops=None):
    return skia.GradientShader.MakeLinear([skia.Point(*p0), skia.Point(*p1)], [col(*c) if len(c) == 2 else col(c) for c in colors], stops)


def radial(c, r, colors, stops=None):
    return skia.GradientShader.MakeRadial(skia.Point(*c), r, [col(*x) if len(x) == 2 else col(x) for x in colors], stops)


# ------------------------------------------------------------------ shapes

def curve(pts, closed=True, tension=0.5):
    """A smooth line through the points. A point written (x, y, 0) is a sharp corner."""
    n = len(pts)
    path = skia.Path()
    path.moveTo(pts[0][0], pts[0][1])
    P = [(p[0], p[1]) for p in pts]
    sharp = [len(p) > 2 for p in pts]

    def tangent(i):
        if sharp[i]:
            return None
        if closed:
            a, b = P[(i - 1) % n], P[(i + 1) % n]
        else:
            a, b = P[max(0, i - 1)], P[min(n - 1, i + 1)]
        return ((b[0] - a[0]), (b[1] - a[1]))

    for i in range(n if closed else n - 1):
        j = (i + 1) % n
        a, b = P[i], P[j]
        d = math.dist(a, b)

        def ctrl(k, sign):
            t = tangent(k)
            base = P[k]
            if t is None or math.hypot(*t) == 0:
                o = b if sign > 0 else a
                return (base[0] + (o[0] - base[0]) / 3, base[1] + (o[1] - base[1]) / 3)
            m = math.hypot(*t)
            return (base[0] + sign * t[0] / m * d * tension * 0.72, base[1] + sign * t[1] / m * d * tension * 0.72)

        c1, c2 = ctrl(i, 1), ctrl(j, -1)
        path.cubicTo(*c1, *c2, *b)
    if closed:
        path.close()
    return path


def poly(pts):
    path = skia.Path()
    path.addPoly([skia.Point(p[0], p[1]) for p in pts], True)
    return path


def oval(cx, cy, rx, ry=None, rot=0):
    ry = rx if ry is None else ry
    path = skia.Path()
    path.addOval(skia.Rect.MakeLTRB(cx - rx, cy - ry, cx + rx, cy + ry))
    if rot:
        m = skia.Matrix()
        m.setRotate(rot, cx, cy)
        path.transform(m)
    return path


def rrect(x, y, w, h, r):
    path = skia.Path()
    path.addRoundRect(skia.Rect.MakeXYWH(x, y, w, h), r, r)
    return path


def limb(pts):
    """A tapering tube through (x, y, width) points."""
    pts = [tuple(map(float, p)) for p in pts]
    dense = []
    n = len(pts)
    for i in range(n - 1):
        p0, p1, p2, p3 = pts[max(0, i - 1)], pts[i], pts[i + 1], pts[min(n - 1, i + 2)]
        for k in range(8):
            t = k / 8
            dense.append(tuple(0.5 * ((2 * b) + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (-a + 3 * b - 3 * c + d) * t ** 3)
                               for a, b, c, d in zip(p0, p1, p2, p3)))
    dense.append(pts[-1])
    out = skia.Path()
    left, right = [], []
    for i, (x, y, w) in enumerate(dense):
        a, b = dense[max(0, i - 1)], dense[min(len(dense) - 1, i + 1)]
        dx, dy = b[0] - a[0], b[1] - a[1]
        m = math.hypot(dx, dy) or 1
        nx, ny = -dy / m * w / 2, dx / m * w / 2
        left.append((x + nx, y + ny))
        right.append((x - nx, y - ny))
    out = curve(left + right[::-1], True)
    for x, y, w in (dense[0], dense[-1]):
        out = union(out, oval(x, y, w / 2 * 0.98))
    return out


def union(*paths):
    out = paths[0]
    for p in paths[1:]:
        out = skia.Op(out, p, skia.PathOp.kUnion_PathOp) or out
    return out


def minus(a, b):
    return skia.Op(a, b, skia.PathOp.kDifference_PathOp) or skia.Path()


def both(a, b):
    return skia.Op(a, b, skia.PathOp.kIntersect_PathOp) or skia.Path()


def moved(path, dx, dy, scale=1.0, rot=0.0, about=(0, 0)):
    m = skia.Matrix()
    if rot:
        m.preRotate(rot, *about)
    if scale != 1.0:
        m.postScale(scale, scale, *about)
    m.postTranslate(dx, dy)
    out = skia.Path(path)
    out.transform(m)
    return out


# ------------------------------------------------------------------ pen

class Pen:
    """Draws on a skia canvas in the caller's units. `w` is the ink width."""

    def __init__(self, canvas, w=1.5):
        self.c = canvas
        self.w = w

    def fill(self, path, color, shade=0.22, line=True, glow=False, w=None, ink=None, a=255, lit=None):
        """Flat colour, one crisp shadow, then ink, like a cel. `glow` is for the few soft things."""
        dark, bright = shadow_of(color), light_of(color)
        ink = ink or line_of(color)
        color, dark = gouache(color), gouache(dark)
        b = path.computeTightBounds()
        size = min(b.width(), b.height())
        self.c.save()
        self.c.clipPath(path, skia.ClipOp.kIntersect, True)
        self.c.drawPaint(paint(color, a))
        if glow:
            p = skia.Paint(AntiAlias=True)
            p.setShader(linear((b.left(), b.top()), (b.left() + b.width() * 0.45, b.bottom()),
                               [(bright, 120), (color, 0), (dark, 55)], [0, 0.5, 1]))
            self.c.drawPaint(p)
        if shade:
            k = size * shade * 1.35
            self.c.save()
            self.c.clipPath(moved(path, LIGHT[0] * k, LIGHT[1] * k), skia.ClipOp.kDifference, True)
            self.c.drawPaint(paint(dark))
            self.c.restore()
        if lit:
            k = size * lit
            self.c.save()
            self.c.clipPath(moved(path, -LIGHT[0] * k, -LIGHT[1] * k), skia.ClipOp.kDifference, True)
            self.c.drawPaint(paint(mix(bright, (255, 250, 230), 0.4), 190))
            self.c.restore()
        self.c.restore()
        if line:
            self.outline(path, ink, w)

    def outline(self, path, ink=INK, w=None):
        w = w or self.w
        self.c.drawPath(path, paint(ink, 255, w * 0.55))
        self.c.save()
        self.c.clipPath(path, skia.ClipOp.kIntersect, True)
        self.c.clipPath(moved(path, LIGHT[0] * w * 0.6, LIGHT[1] * w * 0.6), skia.ClipOp.kDifference, True)
        self.c.drawPaint(paint(ink))
        self.c.restore()

    def flat(self, path, color, a=255, blur=0):
        self.c.drawPath(path, paint(color, a, blur=blur))

    def inside(self, clip, path, color, a=255, blur=0):
        """Paints `path` only where it lies on `clip`."""
        self.c.save()
        self.c.clipPath(clip, skia.ClipOp.kIntersect, True)
        self.c.drawPath(path, paint(color, a, blur=blur))
        self.c.restore()

    def line(self, pts, color=INK, w=None, a=255):
        self.c.drawPath(curve(pts, False), paint(color, a, w or self.w * 0.8))

    def lines(self, many, color=INK, w=None, a=255):
        for pts in many:
            self.line(pts, color, w, a)

    def dot(self, x, y, r, color, a=255, ry=None, rot=0):
        self.c.drawPath(oval(x, y, r, ry, rot), paint(color, a))

    def halo(self, x, y, r, color, a=160):
        p = skia.Paint(AntiAlias=True, Shader=radial((x, y), r, [(color, a), (color, int(a * 0.35)), (color, 0)], [0, 0.45, 1]))
        self.c.drawCircle(x, y, r, p)

    def folds(self, clip, many, color, w=1.4, a=170):
        """Cloth folds: strokes in the shadow colour, kept on the cloth."""
        self.c.save()
        self.c.clipPath(clip, skia.ClipOp.kIntersect, True)
        for pts in many:
            self.c.drawPath(curve(pts, False), paint(shadow_of(color, 1.25), a, w))
        self.c.restore()


def surface(w, h):
    s = skia.Surface(int(w), int(h))
    s.getCanvas().clear(0)
    return s


def pixels(s):
    """RGBA uint8, straight alpha."""
    return s.makeImageSnapshot().toarray(colorType=skia.kRGBA_8888_ColorType).copy()
