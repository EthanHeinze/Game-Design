"""Hit and spell effects: short strips of 32x32 frames, drawn from simple maths."""
import math
import random

N = 32
MID = 15.5


def _frame(fn):
    """Builds one frame from fn(dx, dy, x, y) -> palette letter or None."""
    return ["".join(fn(x - MID, y - MID, x, y) or "." for x in range(N)) for y in range(N)]


def _dots(points):
    grid = [["."] * N for _ in range(N)]
    for x, y, ch in points:
        x, y = int(round(x)), int(round(y))
        if 0 <= x < N and 0 <= y < N:
            grid[y][x] = ch
    return ["".join(r) for r in grid]


def _square(x, y, size, ch):
    return [(x + i, y + j, ch) for i in range(size) for j in range(size)]


def slash(edge="H", mid="C", tail="c", flip=False):
    """A crescent that sweeps from top to bottom and thins out."""
    out = []
    for head, length in ((-60, 30), (0, 90), (50, 130), (75, 90), (85, 40)):
        def px(dx, dy, x, y):
            r = math.hypot(dx + 8, dy)
            a = math.degrees(math.atan2(dy, (dx + 8)))
            back = (head - a) / length
            if not 0 <= back <= 1:
                return None
            width = 6.5 * math.sin(math.pi * min(1, back * .85 + .12))
            depth = 20 - r
            if not 0 <= depth <= width:
                return None
            return edge if depth < width * .45 else (mid if back < .6 else tail)
        f = _frame(px)
        out.append([row for row in f[::-1]] if flip else f)
    return out


def claw():
    out = []
    for lo, hi in ((0, .4), (0, .8), (.1, 1), (.4, 1), (.75, 1)):
        pts = []
        for lane in (-8, 0, 8):
            for i in range(60):
                t = i / 59
                if lo <= t <= hi:
                    x, y = 25 - t * 18 + lane * .5, 4 + t * 23 + lane * .3
                    w = 1 + 2 * math.sin(math.pi * t)
                    for k in range(int(w) + 1):
                        pts.append((x + k, y, "H" if k < w - 1 else "R"))
        out.append(_dots(pts))
    return out


def impact(core="H", mid="G", edge="R"):
    """A spiky pop that hollows out from the middle."""
    out = []
    for size, hole in ((5, 0), (12, 0), (15, 7), (16, 12)):
        def px(dx, dy, x, y):
            r = math.hypot(dx, dy)
            spike = .55 + .45 * abs(math.cos(math.atan2(dy, dx) * 4)) ** 3
            if r > size * spike or r < hole:
                return None
            k = r / (size * spike)
            return core if k < .5 else (mid if k < .8 else edge)
        out.append(_frame(px))
    return out


def fire():
    rnd = random.Random(4)
    out = []
    for size in (5, 10, 13, 11, 7):
        blobs = [(MID + rnd.uniform(-.5, .5) * size, 24 - rnd.random() * size * 1.4, rnd.uniform(.25, .5) * size) for _ in range(7)]

        def px(dx, dy, x, y):
            k = min(math.hypot(x - bx, (y - by) * .8) / r for bx, by, r in blobs)
            return "H" if k < .3 else "G" if k < .6 else "R" if k < .85 else "r" if k < 1 else None
        out.append(_frame(px))
    return out


def splash(main, light, seed):
    """Blobs thrown outwards."""
    rnd = random.Random(seed)
    drops = [(rnd.uniform(0, math.tau), rnd.uniform(.5, 1), rnd.uniform(1.4, 3.4)) for _ in range(13)]
    out = []
    for t, shrink in ((.2, 1.5), (.55, 1.3), (.85, 1), (1, .6)):
        def px(dx, dy, x, y):
            for a, far, r in drops:
                d = math.hypot(dx - math.cos(a) * far * 14 * t, dy - math.sin(a) * far * 14 * t)
                if d <= r * shrink:
                    return light if d < r * shrink * .45 else main
            return None
        out.append(_frame(px))
    return out


def shield():
    out = []
    for size, alpha in ((.6, 3), (1.08, 2), (1, 2), (1, 1)):
        def px(dx, dy, x, y):
            half = 11 * size * (1 if dy < 2 else max(0, 1 - ((dy - 2) / (12 * size)) ** 2))
            if abs(dy + 0) > 13 * size or abs(dx) > half:
                return None
            rim = abs(dx) > half - 2 or dy < -13 * size + 2
            if rim:
                return "H" if size != 1 else "C"
            if alpha == 3 or (alpha == 2 and (x + y) % 2 == 0):
                return "B" if (dx + dy) % 9 > 3 else "C"
            return None
        out.append(_frame(px))
    return out


def rising(shape, colours, seed):
    """Small shapes floating up: heals, buffs."""
    rnd = random.Random(seed)
    spots = [(rnd.uniform(3, 25), rnd.uniform(14, 30), rnd.uniform(.8, 1.4)) for _ in range(7)]
    out = []
    for t in range(6):
        pts = []
        for i, (x, y, v) in enumerate(spots):
            if t < i % 3 or t > 3 + i % 3:
                continue
            for dx, dy in shape:
                pts.append((x + dx, y - t * 3.2 * v + dy, colours[(i + t) % len(colours)]))
        out.append(_dots(pts))
    return out


def falling(shape, colours, seed):
    return [f[::-1] for f in rising(shape, colours, seed)]


def bolt(core, mid, edge):
    """A projectile that wobbles; it flies left to right."""
    out = []
    for w in (0, 1, 2):
        def px(dx, dy, x, y):
            tail = max(0, -dx) / 12
            wob = math.sin(dx * .7 + w * 2.1) * tail * 2.5
            r = math.hypot(max(dx, 0), 0) + abs(dy - wob) + tail * 4.2
            return core if r < 2.4 else mid if r < 4.2 else edge if r < 6 and dx > -13 else None
        out.append(_frame(px))
    return out


def knife():
    """A spinning throwing knife, quarter turn per frame."""
    blade = [(d, -d + w, "H" if w else "A") for d in range(-1, 8) for w in (0, 1)]
    grip = [(-d, d + w, "W") for d in range(1, 6) for w in (0, 1)]
    out, pts = [], blade + grip
    for _ in range(4):
        out.append(_dots([(MID + x, MID + y, ch) for x, y, ch in pts]))
        pts = [(-y, x, ch) for x, y, ch in pts]
    return out


PLUS = [(1, 0), (0, 1), (1, 1), (2, 1), (1, 2)]
ARROW = [(2, 0), (1, 1), (2, 1), (3, 1), (0, 2), (1, 2), (2, 2), (3, 2), (4, 2), (2, 3), (2, 4)]
SPARK = [(1, 0), (0, 1), (2, 1), (1, 2), (1, 1)]

EFFECTS = {
    "slash": slash(),
    "slash_up": slash(flip=True),
    "slash_foe": slash("H", "P", "p"),
    "claw": claw(),
    "impact": impact(),
    "impact_arcane": impact("H", "P", "p"),
    "impact_rune": impact("H", "C", "c"),
    "fire": fire(),
    "ink": splash("i", "I", 3),
    "paper": splash("n", "N", 5),
    "stone": splash("t", "T", 8),
    "straw": splash("y", "Y", 9),
    "shield": shield(),
    "heal": rising(PLUS, "VHV", 1),
    "buff": rising(ARROW, "GGH", 2),
    "debuff": falling(ARROW, "Ppp", 3),
    "sparkle": rising(SPARK, "CHG", 6),
    "bolt_fire": bolt("H", "G", "R"),
    "bolt_arcane": bolt("H", "P", "p"),
    "bolt_ink": bolt("I", "I", "i"),
    "bolt_paper": bolt("H", "N", "n"),
    "knife": knife(),
}
