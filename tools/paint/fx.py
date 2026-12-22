"""Spell effects: 12 drawn frames each, played at 24 a second. Written as shapes that change with t."""
import math

import numpy as np
from PIL import Image

from ink import INK, Pen, both, curve, light_of, limb, line_of, minus, mix, moved, oval, paint, pixels, poly, rrect, shadow_of, surface
from ui import save

N, SIZE, C = 12, 160, 80
FIRE, SUN, VIOLET, LEAF, SKY, INKY, PAPER, STRAW, STONE = (238, 116, 62), (255, 226, 140), (192, 126, 236), (140, 206, 120), (130, 190, 226), (62, 74, 130), (246, 234, 204), (230, 194, 112), (164, 160, 166)


def out(t, k=3): return 1 - (1 - t) ** k
def fade(t, a=0.55): return 1 if t < a else max(0, 1 - (t - a) / (1 - a))
def rng(s): return np.random.default_rng(s)


def crescent(p, t, a0, a1, r, thick, c, edge, cx=C, cy=C, squash=1.0):
    """A blade's path: it sweeps open, then the tail catches up with the tip."""
    head, tail = out(min(1, t * 1.9)), out(max(0, min(1, (t - 0.22) / 0.72)), 2)
    if head - tail < 0.02: return
    outer, inner = [], []
    for i in range(17):
        q = i / 16; a = math.radians(a0 + (a1 - a0) * (tail + (head - tail) * q)); w = thick * math.sin(math.pi * min(1, q * 0.72 + 0.16)) * (1 - tail * 0.6) * (q ** 0.5)
        outer.append((cx + math.cos(a) * r, cy + math.sin(a) * r * squash)); inner.append((cx + math.cos(a) * (r - w), cy + math.sin(a) * (r - w) * squash))
    s = curve(outer + inner[::-1]); p.flat(s, edge, 130, blur=5); p.flat(s, c, 245); p.flat(moved(s, 0, 0, 0.965, about=(cx, cy)), (255, 253, 242), 235)


def bits(p, t, seed, n, reach, draw, up=0.0, fall=34, spread=(0, 360)):
    r = rng(seed)
    for i in range(n):
        a = math.radians(r.uniform(*spread)); d = reach * r.uniform(0.45, 1) * out(t, 2.4); s = r.uniform(0.6, 1.2); spin = r.uniform(-300, 300)
        draw(p, C + math.cos(a) * d, C + math.sin(a) * d - up * t + fall * t * t, s * (1 - t * 0.55), spin * t + r.uniform(0, 360), fade(t), i)


def puff(p, x, y, r, c, a):
    if r > 0.6 and a > 0: p.flat(oval(x, y, r), shadow_of(c), int(110 * a)); p.flat(oval(x - r * 0.15, y - r * 0.2, r * 0.82), c, int(235 * a)); p.flat(oval(x - r * 0.3, y - r * 0.38, r * 0.4), light_of(c, 1.3), int(120 * a))


def smoke(p, t, seed, c, n=9, reach=46):
    r = rng(seed)
    for i in range(n):
        a = r.uniform(0, 6.28); d = reach * out(t, 2.2) * r.uniform(0.7, 1); puff(p, C + math.cos(a) * d, C + math.sin(a) * d * 0.8 - 8 * t, (21 * math.sin(math.pi * min(1, t * 0.86 + 0.14)) * r.uniform(0.6, 1.1)), c, fade(t, 0.4))


def star(p, x, y, r, c, a=255, rot=0):
    if r < 0.8: return
    s = curve([(x, y - r, 0), (x + r * 0.16, y - r * 0.16), (x + r, y, 0), (x + r * 0.16, y + r * 0.16), (x, y + r, 0), (x - r * 0.16, y + r * 0.16), (x - r, y, 0), (x - r * 0.16, y - r * 0.16)])
    if rot: s = moved(s, 0, 0, 1, rot, (x, y))
    p.halo(x, y, r * 1.3, c, int(a * 0.55)); p.flat(s, light_of(c, 1.4), a); p.flat(moved(s, 0, 0, 0.5, about=(x, y)), (255, 255, 248), a)


def ring(p, t, c, r=60, w=13, squash=1.0):
    q = out(t); rr = 8 + r * q; ww = w * (1 - t) ** 1.2
    if ww > 0.4: p.c.drawPath(oval(C, C, rr, rr * squash), paint(c, int(210 * fade(t, 0.3)), ww * 1.8, blur=4)); p.c.drawPath(oval(C, C, rr, rr * squash), paint(light_of(c, 1.6), int(255 * fade(t, 0.4)), ww * 0.7))


def burst(p, t, c, spikes=9, r=56, seed=1):
    if t > 0.62: return
    g = rng(seed); q = out(t / 0.62); pts = []
    for i in range(spikes * 2):
        a = i / (spikes * 2) * 6.283 + 0.2; d = (r * g.uniform(0.75, 1.1) if i % 2 == 0 else r * 0.42) * (0.4 + 0.6 * q); pts.append((C + math.cos(a) * d, C + math.sin(a) * d, 0))
    a = 255 * (1 - (t / 0.62) ** 2); s = curve(pts, tension=0.2); p.halo(C, C, r * 1.25, c, int(a * 0.7)); p.flat(s, c, int(a)); p.flat(moved(s, 0, 0, 0.62, about=(C, C)), (255, 252, 236), int(a))


def tongue(p, x, y, h, w, c, lean=0, a=255):
    if h > 2: p.flat(curve([(x - w, y), (x - w * 0.95, y - h * 0.38), (x - w * 0.2 + lean * 0.4, y - h * 0.7), (x + lean, y - h, 0), (x + w * 0.6 + lean * 0.3, y - h * 0.55), (x + w, y - h * 0.24), (x + w * 0.8, y), (x, y + w * 0.35)]), c, a)


def leaf(c, long=9, wide=4, ink=True):
    def d(p, x, y, s, rot, a, i):
        q = moved(oval(x, y, long * s, wide * s), 0, 0, 1, rot, (x, y)); p.flat(q, c if i % 3 else light_of(c), int(255 * a))
        if ink: p.c.drawPath(q, paint(line_of(c), int(220 * a), 1.4))
    return d


def sheet(p, x, y, s, rot, a, i):
    q = moved(rrect(x - 9 * s, y - 12 * s, 18 * s, 24 * s, 1.5), 0, 0, 1, rot, (x, y)); p.flat(q, PAPER if i % 2 else light_of(PAPER), int(255 * a)); p.c.drawPath(q, paint(line_of(PAPER), int(230 * a), 1.4))
    for k in (-5, 0, 5):
        l = moved(curve([(x - 5 * s, y + k * s), (x + 5 * s, y + k * s)], False), 0, 0, 1, rot, (x, y)); p.c.drawPath(l, paint((160, 126, 146), int(220 * a), 1.3))


def rock(p, x, y, s, rot, a, i):
    q = moved(curve([(x - 8 * s, y + 4 * s, 0), (x - 5 * s, y - 7 * s, 0), (x + 4 * s, y - 8 * s, 0), (x + 9 * s, y + 2 * s, 0), (x + 2 * s, y + 8 * s, 0)], tension=0.15), 0, 0, 1, rot, (x, y)); p.flat(q, STONE, int(255 * a)); p.c.drawPath(q, paint(line_of(STONE), int(240 * a), 1.6))


def e_slash(p, t): crescent(p, t, 150, 395, 66, 26, SUN, FIRE, squash=0.72); bits(p, t, 3, 7, 62, lambda p, x, y, s, r, a, i: star(p, x, y, 8 * s, SUN, int(255 * a)), fall=10, spread=(-70, 60))
def e_slash_up(p, t): crescent(p, t, 60, -200, 64, 24, SUN, FIRE, squash=0.84); bits(p, t, 4, 7, 62, lambda p, x, y, s, r, a, i: star(p, x, y, 8 * s, SUN, int(255 * a)), fall=-6, spread=(-120, 10))
def e_slash_foe(p, t): crescent(p, t, 20, -215, 68, 28, light_of(VIOLET), VIOLET, squash=0.78)
def e_claw(p, t):
    for i, x in enumerate((-30, 0, 30)):
        q = max(0, min(1, (t - i * 0.05) / 0.9)); h, k = out(min(1, q * 2)), out(max(0, (q - 0.3) / 0.7), 2)
        if h - k > 0.03: a, b = (C + x + 26, C - 58), (C + x - 24, C + 58); P = lambda u, w: (a[0] + (b[0] - a[0]) * u + 13 * math.sin(math.pi * u), a[1] + (b[1] - a[1]) * u, w); s = limb([P(k, 1), P((h + k) / 2, 12 * (1 - k * 0.7)), P(h, 1)]); p.flat(s, (214, 84, 92), 150, blur=4); p.flat(s, (255, 246, 230))
def e_impact(p, t): burst(p, t, SUN); smoke(p, t, 5, (226, 206, 178), 9, 54); bits(p, t, 6, 6, 64, rock)
def e_impact_arcane(p, t): burst(p, t, VIOLET, 10, 58, 2); ring(p, t, VIOLET, 62, 14); bits(p, t, 7, 9, 66, lambda p, x, y, s, r, a, i: star(p, x, y, 10 * s, VIOLET, int(255 * a), r * 0.2), up=16, fall=0)
def e_impact_rune(p, t):
    c = (120, 222, 206); burst(p, t, c, 8, 54, 3); ring(p, t, c, 60, 11); a = int(255 * fade(t, 0.5)); r = 34 + 8 * out(t)
    for i in range(6):
        q = i / 6 * 6.283 + t * 1.2; x, y = C + math.cos(q) * r * 1.4, C + math.sin(q) * r * 1.4; p.lines([[(x - 5, y + 5, 0), (x, y - 6, 0), (x + 5, y + 5, 0)], [(x - 3, y + 1), (x + 3, y + 1)]], light_of(c, 1.4), 2.6, a)
def e_fire(p, t):
    g = rng(8); k = math.sin(math.pi * min(1, t * 0.8 + 0.2)) ** 0.7; a = fade(t, 0.6); p.halo(C, C + 8, 76, FIRE, int(170 * k * a)); base = C + 48
    for c, sc in ((shadow_of(FIRE, 0.4), 1.1), (FIRE, 1.0), ((250, 176, 82), 0.68), ((255, 238, 172), 0.38)):
        for i, x in enumerate((-30, -12, 8, 27)):
            w = math.sin(t * 15 + i * 1.9); tongue(p, C + x * (0.75 + 0.25 * sc), base, (62 + 34 * math.sin(i * 2.3 + 1)) * k * sc * (1 + 0.12 * w), 17 * sc * k, c, lean=10 * w + 6 * t, a=int(255 * a))
    for i in range(9): x, s, q = g.uniform(-40, 40), g.uniform(2, 4.4), (t + g.uniform(0, 0.4)) % 1; p.dot(C + x + 8 * math.sin(q * 7 + i), base - 24 - 92 * q, s * (1 - q), SUN, int(255 * (1 - q) * a))
def e_ink(p, t):
    q = out(min(1, t * 1.7)); g = rng(9); a = int(255 * fade(t, 0.55)); pts = []
    for i in range(18): b = i / 18 * 6.283; d = (54 if i % 2 == 0 else 26) * g.uniform(0.72, 1.15) * q; pts.append((C + math.cos(b) * d, C + math.sin(b) * d + 14 * t))
    s = curve(pts); p.flat(s, INKY, a); p.c.drawPath(s, paint((36, 40, 84), a, 2)); p.flat(oval(C - 13 * q, C - 14 * q, 10 * q, 6 * q, -30), light_of(INKY, 1.2), a); bits(p, t, 10, 9, 74, leaf(INKY, 5, 5, False), fall=30)
def e_paper(p, t): bits(p, t, 11, 9, 66, sheet, up=14, fall=30)
def e_stone(p, t): smoke(p, t, 12, (206, 198, 192), 7, 40); bits(p, t, 13, 9, 66, rock, up=22, fall=62)
def e_straw(p, t): bits(p, t, 14, 15, 68, leaf(STRAW, 12, 1.8), up=20, fall=46)
def e_shield(p, t):
    q = out(min(1, t * 2.2)); a = fade(t, 0.5); k = 0.72 + 0.28 * q + 0.05 * math.sin(t * 9) * (1 - t)
    s = moved(curve([(C - 44, C - 44, 0), (C, C - 56), (C + 44, C - 44, 0), (C + 42, C + 6), (C + 22, C + 40), (C, C + 58, 0), (C - 22, C + 40), (C - 42, C + 6)]), 0, 0, k, about=(C, C)); p.flat(s, SKY, int(120 * a), blur=7); p.flat(s, SKY, int(110 * a)); p.c.drawPath(s, paint(SKY, int(255 * a), 6)); p.c.drawPath(s, paint((248, 254, 255), int(255 * a), 2.6)); x = C - 80 + 170 * out(t, 2); p.inside(s, poly([(x, 0), (x + 20, 0), (x - 20, 160), (x - 40, 160)]), (255, 255, 255), int(180 * a))
def e_heal(p, t):
    g = rng(15); p.halo(C, C + 14, 66, LEAF, int(150 * math.sin(math.pi * min(1, t + 0.12)))); ring(p, min(1, t * 1.1), LEAF, 50, 8, 0.42)
    for i in range(11): q = min(1, max(0, t * 1.35 - g.uniform(0, 0.35))); x = C + g.uniform(-44, 44) + 9 * math.sin(q * 6 + i); y = C + 48 - 96 * out(q, 1.6); s = math.sin(math.pi * q); (leaf(LEAF, 9, 4.4)(p, x, y, s, 40 * math.sin(q * 7 + i) - 40, 1, i) if i % 2 and s > 0.05 else star(p, x, y, 9 * s, (214, 246, 160)))
def e_buff(p, t):
    g = rng(16); p.halo(C, C + 18, 64, (255, 190, 96), int(160 * math.sin(math.pi * min(1, t + 0.1)))); ring(p, t, (255, 196, 104), 54, 9, 0.4)
    for i in range(8): q = min(1, max(0, t * 1.3 - g.uniform(0, 0.3))); x = C + g.uniform(-46, 46); y = C + 50 - 92 * out(q, 2); l = 34 * math.sin(math.pi * q); s = curve([(x - 3.4, y), (x, y - l, 0), (x + 3.4, y), (x, y + 5)]); (p.flat(s, (255, 214, 130), 235) if l > 1 else None)
def e_debuff(p, t):
    g = rng(17); a = fade(t, 0.55)
    for i in range(12): b = i / 12 * 6.283 + t * 3.4; d = 56 * (1 - 0.5 * out(t)) * g.uniform(0.75, 1.1); puff(p, C + math.cos(b) * d, C + math.sin(b) * d * 0.62 + 14 * t, 14 * math.sin(math.pi * min(1, t * 0.85 + 0.15)), (150, 116, 178), a)
    for i in range(3): x = C - 28 + i * 28; y = C - 26 + 54 * out(t, 2); p.flat(curve([(x - 9, y - 7, 0), (x, y - 1), (x + 9, y - 7, 0), (x, y + 13, 0)]), (110, 78, 146), int(230 * a))
def e_sparkle(p, t):
    g = rng(18); p.halo(C, C, 60, SUN, int(130 * math.sin(math.pi * min(1, t + 0.1))))
    for i in range(11): q = min(1, max(0, (t - g.uniform(0, 0.4)) / 0.6)); star(p, C + g.uniform(-52, 52), C + g.uniform(-48, 42) - 16 * q, g.uniform(9, 19) * math.sin(math.pi * q), SUN if i % 3 else (255, 250, 236), 255, 22 * q)


def flight(c, tail, core=(255, 252, 236)):
    def d(p, t):
        for i in range(9, -1, -1): q = i / 9; w = 5 * math.sin(t * 6.283 * 2 + i * 1.1) * q; p.flat(oval(C + 26 - q * 82, C + w, 17 * (1 - q * 0.8)), mix(c, tail, q), int(240 * (1 - q * 0.8)), blur=1 + 2 * q)
        p.halo(C + 26, C, 42, c, 170); p.flat(oval(C + 28, C, 12), core)
        for i in range(4): q = (t * 2 + i / 4) % 1; p.dot(C + 18 - q * 74, C + 15 * math.sin(i * 2.4 + q * 5), 3.6 * (1 - q), core, int(255 * (1 - q)))
    return d
def e_bolt_ink(p, t):
    for i in range(7, -1, -1): q = i / 7; p.flat(oval(C + 24 - q * 74, C + 7 * math.sin(t * 12.6 + i), 17 * (1 - q * 0.72)), INKY)
    p.flat(oval(C + 20, C - 6, 6, 4), light_of(INKY, 1.3))
def e_bolt_paper(p, t): a = 8 * math.sin(t * 12.6); q = moved(poly([(C + 44, C), (C - 34, C - 22), (C - 18, C)]), 0, 0, 1, a, (C, C)); w = moved(poly([(C + 44, C), (C - 34, C + 20), (C - 18, C)]), 0, 0, 1, a, (C, C)); p.fill(q, light_of(PAPER), 0, w=2); p.fill(w, PAPER, 0.2, w=2); p.lines([[(C - 44, C - 12), (C - 66, C - 14)], [(C - 40, C + 10), (C - 70, C + 9)]], (255, 252, 236), 2.4, 190)
def e_knife(p, t): a = t * 720; s = lambda q: moved(q, 0, 0, 1, a, (C, C)); p.flat(oval(C, C, 38), (255, 252, 240), 46); p.fill(s(curve([(C - 6, C - 7, 0), (C - 6, C + 7, 0), (C + 26, C + 6), (C + 42, C, 0), (C + 26, C - 6)], tension=0.2)), (224, 232, 238), 0.3, w=2); p.fill(s(rrect(C - 11, C - 11, 6, 22, 2)), (232, 182, 88), 0.2, w=2); p.fill(s(rrect(C - 32, C - 5, 22, 10, 4)), (204, 80, 72), 0.2, w=2)


EFFECTS = {n[2:]: f for n, f in list(globals().items()) if n.startswith("e_")}
EFFECTS.update(bolt_fire=flight(FIRE, (200, 70, 60)), bolt_light=flight(SUN, (240, 150, 170)), bolt_arcane=flight(VIOLET, (96, 74, 170)))


def build(name):
    strip = Image.new("RGBA", (SIZE * N, SIZE))
    for i in range(N):
        s = surface(SIZE * 2, SIZE * 2); s.getCanvas().scale(2, 2)
        EFFECTS[name](Pen(s.getCanvas(), 2), (i + 0.5) / N)
        strip.paste(Image.fromarray(pixels(s)).resize((SIZE, SIZE), Image.LANCZOS), (i * SIZE, 0))
    save(strip, "fx", f"{name}.png")
    return f"fx {name}"
