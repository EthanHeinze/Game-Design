#!/usr/bin/env python3
"""Generates the prototype's pixel art from hand-written grids.

All art here is original. It follows broad style cues only (chunky pixel
sprites, cream card faces with thick coloured borders, dark outlines, a moody
purple palette); it copies no existing game's characters, cards or layouts.

Run from the repo root:  python3 tools/gen_art.py
Needs Pillow. Writes PNGs into assets/.
"""
import os
from PIL import Image

from foes import FOES, FOE_POSES
from fx import EFFECTS
from heroes import HEROES, HERO_POSES
from icons import ICONS
from items import ITEMS

OUT = os.path.join(os.path.dirname(__file__), "..", "assets")

# ------------------------------------------------------------------ palette
P = {
    "K": (27, 20, 38),      # outline / darkest
    "S": (238, 186, 146),   # skin
    "s": (186, 120, 96),    # skin shadow
    "A": (150, 168, 190),   # steel
    "a": (86, 101, 128),    # steel shadow
    "H": (230, 238, 246),   # highlight / white
    "B": (62, 112, 214),    # warden blue
    "b": (36, 66, 150),     # warden blue shadow
    "G": (246, 196, 82),    # gold
    "g": (176, 126, 44),    # gold shadow
    "R": (214, 66, 64),     # striker red
    "r": (140, 36, 52),     # striker red shadow
    "D": (64, 50, 82),      # dark leather
    "d": (42, 32, 56),      # dark leather shadow
    "W": (156, 104, 58),    # wood / brown
    "w": (102, 64, 36),     # wood shadow
    "V": (78, 186, 110),    # mender green
    "v": (40, 122, 74),     # mender green shadow
    "C": (130, 242, 236),   # crystal
    "c": (54, 170, 196),    # crystal shadow
    "P": (204, 110, 255),   # arcane purple glow
    "p": (126, 54, 190),    # arcane purple shadow
    "T": (128, 118, 140),   # stone
    "t": (82, 74, 98),      # stone shadow
    "u": (56, 50, 70),      # stone deep shadow
    "M": (110, 170, 90),    # moss
    "Y": (226, 190, 104),   # straw
    "y": (164, 122, 60),    # straw shadow
    "N": (236, 224, 196),   # paper
    "n": (182, 160, 134),   # paper shadow
    "I": (52, 62, 116),     # ink
    "i": (32, 36, 76),      # ink shadow
    "O": (122, 84, 78),     # russet fur
    "o": (78, 50, 58),      # russet fur shadow
    "F": (104, 66, 158),    # violet cloth
    "f": (66, 40, 110),     # violet cloth shadow
    "E": (236, 112, 164),   # bard pink
    "e": (158, 58, 110),    # bard pink shadow
    "L": (150, 164, 70),    # keeper olive
    "l": (94, 106, 44),     # keeper olive shadow
}

def parse(grid):
    rows = [r for r in grid.strip("\n").split("\n")]
    w = max(len(r) for r in rows)
    return [r.ljust(w, ".") for r in rows]


def render(rows, outline=True):
    h, w = len(rows), len(rows[0])
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch != ".":
                px[x, y] = P[ch] + (255,)
    if outline:
        add_outline(img)
    return img


def add_outline(img):
    w, h = img.size
    px = img.load()
    solid = {(x, y) for y in range(h) for x in range(w) if px[x, y][3] > 0}
    for y in range(h):
        for x in range(w):
            if (x, y) in solid:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if (x + dx, y + dy) in solid:
                    px[x, y] = P["K"] + (255,)
                    break


# ------------------------------------------------------------------ cards
CARD_W, CARD_H = 76, 104
MEMBER_COLORS = {
    "warden": (P["B"], P["b"]),
    "striker": (P["R"], P["r"]),
    "mender": (P["V"], P["v"]),
    "hexer": ((150, 92, 214), P["f"]),
    "runesmith": ((226, 150, 62), (150, 88, 36)),
    "bard": (P["E"], P["e"]),
    "duelist": (P["A"], P["a"]),
    "keeper": (P["L"], P["l"]),
    "sexton": ((200, 120, 76), (122, 66, 44)),
    "echo": (P["c"], (28, 84, 116)),
    "lesson": (P["V"], P["p"]),
    "curse": (P["t"], P["u"]),
}
CREAM = (243, 233, 210)
CREAM_SHADOW = (214, 198, 168)
ART_BG = (46, 30, 72)
ART_BG_DARK = (30, 20, 50)


def card_frame(member):
    """Cream card face, thick coloured border, rounded corners, art window."""
    main, shadow = MEMBER_COLORS[member]
    img = Image.new("RGBA", (CARD_W, CARD_H), (0, 0, 0, 0))
    px = img.load()
    r = 4  # corner radius in pixels

    def inside(x, y, x0, y0, x1, y1, rad):
        if x < x0 or x > x1 or y < y0 or y > y1:
            return False
        cx = min(max(x, x0 + rad), x1 - rad)
        cy = min(max(y, y0 + rad), y1 - rad)
        return (x - cx) ** 2 + (y - cy) ** 2 <= rad * rad + rad

    for y in range(CARD_H):
        for x in range(CARD_W):
            if not inside(x, y, 0, 0, CARD_W - 1, CARD_H - 1, r):
                continue
            if not inside(x, y, 1, 1, CARD_W - 2, CARD_H - 2, r - 1):
                px[x, y] = P["K"] + (255,)
            elif not inside(x, y, 4, 4, CARD_W - 5, CARD_H - 5, r - 2):
                # border with a light top-left and dark bottom-right bevel
                if x <= 2 or y <= 2:
                    c = tuple(min(255, v + 40) for v in main)
                elif x >= CARD_W - 3 or y >= CARD_H - 3:
                    c = shadow
                else:
                    c = main
                px[x, y] = c + (255,)
            else:
                px[x, y] = (CREAM_SHADOW if y >= CARD_H - 7 else CREAM) + (255,)
    # art window
    ax0, ay0, ax1, ay1 = 7, 7, CARD_W - 8, 42
    for y in range(ay0, ay1 + 1):
        for x in range(ax0, ax1 + 1):
            edge = x in (ax0, ax1) or y in (ay0, ay1)
            if edge:
                px[x, y] = shadow + (255,)
            else:
                # vertical gradient with a faint diamond pattern
                t = (y - ay0) / (ay1 - ay0)
                c = tuple(int(a + (b - a) * t) for a, b in zip(ART_BG, ART_BG_DARK))
                if (x + y) % 6 == 0 and (x - y) % 6 == 0:
                    c = tuple(min(255, v + 18) for v in c)
                px[x, y] = c + (255,)
    # little gem slots at the bottom corners
    for gx in (8, CARD_W - 10):
        for dy in range(2):
            for dx in range(2):
                px[gx + dx, CARD_H - 10 + dy] = main + (255,)
    return img


def cost_gem():
    rows = parse("""
....KKKK....
..KKGGGGKK..
.KGGHHGGGgK.
.KGHGGGGGgK.
KGGGGGGGGGgK
KGGGGGGGGGgK
KGGGGGGGGGgK
KGGGGGGGGGgK
.KgGGGGGGggK.
.KggGGGGggK.
..KKggggKK..
....KKKK....
""")
    return render(rows, outline=False)


def frame_9slice(color, shadow):
    """24x24 panel used for unit plates and the log, drawn as a 9-slice."""
    s = 24
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    px = img.load()
    for y in range(s):
        for x in range(s):
            corner = (x in (0, s - 1)) and (y in (0, s - 1))
            if corner:
                continue
            if x in (0, s - 1) or y in (0, s - 1):
                px[x, y] = P["K"] + (255,)
            elif x in (1, s - 2) or y in (1, s - 2):
                px[x, y] = (shadow if (x == s - 2 or y == s - 2) else color) + (255,)
            else:
                px[x, y] = (24, 16, 38, 235)
    return img


def save(img, *path):
    full = os.path.join(OUT, *path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    img.save(full)
    print("wrote", os.path.relpath(full))


def strip(frames):
    """Lays frames side by side, left to right."""
    w, h = frames[0].size
    img = Image.new("RGBA", (w * len(frames), h), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        img.paste(f, (i * w, 0))
    return img


def save_character(name, draw, poses, box, margin=0):
    """Writes the pose strip used in fights, and the idle pose alone as the portrait.

    `margin` widens the portrait past the box, for foes whose hats and weapons stick out.
    """
    frames = [render(draw(p)) for p in poses]
    save(strip(frames), "sprites", "poses", f"{name}.png")
    w, h = frames[0].size
    size = box + margin * 2
    left = (w - size) // 2
    save(frames[0].crop((left, h - size, left + size, h)), "sprites", f"{name}.png")


def main():
    for name, draw in HEROES.items():
        save_character(name, draw, HERO_POSES, 32)
    for name, draw in FOES.items():
        save_character(name, draw, FOE_POSES, 48, margin=4)
    for name, frames in EFFECTS.items():
        save(strip([render(f, outline=False) for f in frames]), "fx", f"{name}.png")
    for name, grid in ICONS.items():
        framed = ["." * 14] + ["." + r + "." for r in parse(grid)] + ["." * 14]
        save(render(framed), "icons", f"{name}.png")
    for name, grid in ITEMS.items():
        save(render(grid), "items", f"{name}.png")
    for m in MEMBER_COLORS:
        save(card_frame(m), "ui", f"card_{m}.png")
    save(cost_gem(), "ui", "cost_gem.png")
    save(frame_9slice(P["P"], P["p"]), "ui", "panel_arcane.png")
    save(frame_9slice(P["G"], P["g"]), "ui", "panel_gold.png")


if __name__ == "__main__":
    main()
