"""Faces. Everyone looks a little to one side, with big quiet eyes and very few lines."""
from ink import INK, WARM, both, curve, hexa, limb, line_of, mix, moved, oval, paint, shadow_of, union

SKIN = {
    "fair": (250, 214, 184), "rosy": (246, 200, 168), "tan": (226, 172, 128),
    "brown": (176, 118, 84), "deep": (138, 92, 70), "pale": (240, 226, 220),
}
BLUSH = (236, 122, 104)
WARM.update({c: mix(c, (168, 84, 78), 0.46) for c in SKIN.values()})


def head_shape(x, y, r, jaw=0.95, d=1):
    """d is 1 facing right, -1 facing left. (x, y) is the middle of the skull."""
    return curve([(x - d * r * 0.92, y - r * 0.22), (x - d * r * 0.30, y - r * 1.02), (x + d * r * 0.55, y - r * 0.88),
                  (x + d * r * 0.93, y - r * 0.10), (x + d * r * 0.86, y + r * 0.42), (x + d * r * 0.42, y + r * jaw),
                  (x - d * r * 0.12, y + r * jaw * 0.90), (x - d * r * 0.70, y + r * 0.42)])


def ear(pen, x, y, r, skin, d=1):
    pen.fill(oval(x - d * r * 0.58, y + r * 0.14, r * 0.20, r * 0.27, -d * 12), skin, 0.2)
    pen.line([(x - d * r * 0.64, y + r * 0.04), (x - d * r * 0.53, y + r * 0.12), (x - d * r * 0.60, y + r * 0.24)], shadow_of(skin), pen.w * 0.6)


def nose(pen, x, y, r, skin, d=1, big=1.0):
    ink = mix(line_of(skin), skin, 0.15)
    nx, ny = x + d * r * 0.50, y + r * 0.25
    if big > 1.2:
        pen.fill(oval(nx, ny, r * 0.17 * big, r * 0.14 * big), mix(skin, BLUSH, 0.28), 0.25, w=pen.w * 0.7)
    else:
        pen.line([(nx + d * r * 0.02, ny - r * 0.10), (nx + d * r * 0.11, ny + r * 0.02), (nx - d * r * 0.01, ny + r * 0.05)], ink, pen.w * 0.75)


def blush(pen, x, y, r, d=1, a=80):
    for k, s in ((0.02, 1.0), (0.78, 0.6)):
        pen.dot(x + d * r * k, y + r * 0.42, r * 0.19 * s, BLUSH, a, r * 0.12)


def eyes(fig, x, y, r, d=1, iris=(88, 60, 44), size=1.0, brow=None, slant=0.0, parent="head", gap=0.0, old=False, glow=None, lash=False):
    """Adds the eye states: open, shut (blink) and hurt. (x, y, r) is the head."""
    spots = [(x + d * r * (0.13 - gap), 1.0), (x + d * r * (0.73 + gap * 0.3), 0.80)]
    ey = y + r * 0.08
    w, h = r * 0.135 * size, r * 0.205 * size
    brow = brow or INK
    open_ = fig.part("eyes_open", parent, (x, y), face="eyes:open")
    shut = fig.part("eyes_shut", parent, (x, y), face="eyes:shut")
    hurt = fig.part("eyes_hurt", parent, (x, y), face="eyes:hurt")
    for i, (ex, k) in enumerate(spots):
        lid = [(ex - d * w * 1.35 * k, ey - h * 0.55), (ex, ey - h * 1.12), (ex + d * w * 1.3 * k, ey - h * 0.62)]
        if glow:
            for p in (open_, hurt):
                p.halo(ex, ey, r * 0.55, glow, 150)
                p.dot(ex, ey, w * 1.15 * k, glow, 255, h * (1.0 if p is open_ else 0.45))
                p.dot(ex, ey, w * 0.6 * k, (255, 246, 255), 240, h * (0.55 if p is open_ else 0.2))
            shut.line([(ex - w * k, ey), (ex, ey + h * 0.2), (ex + w * k, ey)], glow, open_.w * 0.9)
            continue
        white = oval(ex, ey, w * 1.28 * k, h * 1.05)
        open_.flat(white, (255, 252, 244))
        pupil = oval(ex + d * w * 0.16, ey + h * 0.04, w * 0.98 * k, h * 0.98)
        open_.inside(white, pupil, iris)
        open_.inside(white, oval(ex + d * w * 0.16, ey - h * 0.12, w * 0.80 * k, h * 0.74), mix(iris, (20, 12, 16), 0.72))
        open_.inside(white, oval(ex + d * w * 0.2, ey + h * 0.55, w * 0.6 * k, h * 0.34), mix(iris, (255, 236, 190), 0.4), 170)
        open_.dot(ex - w * 0.24, ey - h * 0.38, w * 0.36, (255, 255, 255))
        open_.line(lid, INK, open_.w * (1.15 if lash else 0.95))
        if lash:
            e = lid[0] if i == 0 else lid[2]
            open_.line([e, (e[0] + (-d if i == 0 else d) * w * 0.55, e[1] - h * 0.18)], INK, open_.w * 0.8)
        if old:
            open_.line([(ex - w, ey + h * 1.35), (ex, ey + h * 1.55), (ex + w, ey + h * 1.35)], INK, open_.w * 0.45, 120)
        shut.line([(ex - w * 1.2 * k, ey + h * 0.05), (ex, ey + h * 0.42), (ex + w * 1.2 * k, ey + h * 0.05)], INK, open_.w)
        s = 1 if i == 0 else -1
        hurt.line([(ex - s * d * w * 1.1 * k, ey - h * 0.55, 0), (ex + s * d * w * 0.9 * k, ey + h * 0.05, 0), (ex - s * d * w * 1.1 * k, ey + h * 0.6, 0)], INK, open_.w)
        # Brows: slant above 0 pulls the inner ends down (cross), below 0 lifts them (worried).
        inner = d if i == 0 else -d
        for p, lift, extra in ((open_, 0.0, 0.0), (shut, 0.12, 0.0), (hurt, 0.05, 0.35)):
            by = ey - h * (1.72 - lift)
            s = slant + extra
            p.c.drawPath(limb([(ex - inner * w * 1.35 * k, by + h * (0.16 - s * 0.45), p.w * 0.8), (ex, by - h * 0.14, p.w * 1.7),
                               (ex + inner * w * 1.2 * k, by + h * (0.08 + s * 0.95), p.w * 1.3)]), paint(brow))


def mouth(fig, x, y, r, d=1, smile=0.5, parent="head", at=0.66, width=1.0, skin=(250, 214, 184)):
    """Adds the mouth states: calm, shout and grit."""
    mx, my = x + d * r * 0.42, y + r * at
    w = r * 0.20 * width
    ink = mix(INK, skin, 0.05)
    p = fig.part("mouth_calm", parent, (x, y), face="mouth:calm")
    p.line([(mx - w, my - w * smile * 0.7), (mx, my + w * smile * 0.35), (mx + w * 0.9, my - w * smile)], ink, p.w * 0.85)
    p = fig.part("mouth_shout", parent, (x, y), face="mouth:shout")
    o = curve([(mx - w, my - w * 0.5), (mx + w * 0.1, my - w * 0.7), (mx + w, my - w * 0.6), (mx + w * 0.75, my + w * 0.75), (mx - w * 0.2, my + w * 1.0)])
    p.flat(o, (132, 44, 44))
    p.inside(o, oval(mx + w * 0.1, my + w * 0.85, w * 0.7, w * 0.5), (226, 116, 104))
    p.outline(o, ink, p.w * 0.7)
    p = fig.part("mouth_grit", parent, (x, y), face="mouth:grit")
    p.line([(mx - w * 0.9, my + w * 0.1), (mx - w * 0.3, my - w * 0.25), (mx + w * 0.25, my + w * 0.1), (mx + w * 0.8, my - w * 0.2)], ink, p.w * 0.85)
