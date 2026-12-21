#!/usr/bin/env python3
"""Generates the prototype's pixel art from hand-written grids.

All art here is original. It follows broad style cues only (chunky pixel
sprites, cream card faces with thick coloured borders, dark outlines, a moody
purple palette); it copies no existing game's characters, cards or layouts.

Run from the repo root:  python3 tools/gen_art.py
Needs Pillow. Writes PNGs into assets/.
"""
import os
import random
from PIL import Image

from foes import FOES, ICONS, RECRUITS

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
}

WARDEN = """
................................
...............GG...............
..............GgGG..............
.............AAAAAA.............
............AHHAAAAa............
...........AHAAAAAAAa...........
...........AHAAAAAAAa...........
...........AKKKKKKKKa...........
...........AAAAAKAAAa...........
...........aAAAAKAAaa...........
............aaaaaaaa............
..........HAABBBBBBAAa..........
.........HAAABBGGBBAAAa.........
..GGGGGGG.AABBGGGGBBAAa.........
.GBBBBBBBG.ABBBGGBBBAAAa........
.GBBBGBBBG.ABBBGGBBBaAAa........
.GBBGGGBBG.ABBBBBBBBaaSs........
.GBBBGBBBG.aBBBBBBBBa.ss........
.GBBBGBBBG.aGGGGGGGGa...........
..GBBBBBG..aAAAgAAAAa...........
..GBBBBBG..BBBBBBBBBb...........
...GBBBG...BBBBbBBBBb...........
...GBBBG...BBBBbBBBBb...........
....GBG....BBBBbBBBBb...........
.....G.....bBBBbBBBBb...........
...........aAAa.aAAAa...........
...........aAAa.aAAAa...........
...........aAAa..aAAa...........
..........aaAAa..aAAaa..........
..........DDDDD..DDDDD..........
................................
................................
"""

STRIKER = """
................................
................................
..............RRRR..............
............RRRRRRRr............
...........RRRRRRRRRr...........
..........RRRrrrrrRRRr..........
..........RRrSSSSSrRRr..........
..........RRrSKSSKSrRr..........
..........RrrSSSSSSrRr..........
..........RrrsSSSSsrrr..........
...........rrDDDDDDrr...........
..........RRRDDDDDDRRR..........
.........RRRRRDDDDRRRRR.........
........RRRRRRDDRRRRRRRr........
.......SRRRrRRRRRRRrRRRrS.......
......SsRRrRRWWWWRRRrRRrsS......
.....HSs.RrRRRGRRRRRrRr.sSH.....
....H.s..RrRRRRRRRRRrRr..s.H....
...H.....RrRRRRRRRRRrRr.....H...
..H......rrRRRRRRRRRrrr......H..
..........rDDDDDDDDDDr..........
..........DDDDD..DDDDD..........
..........DDDD....DDDD..........
..........DDDD....DDDD..........
..........DDDd....dDDD..........
..........DDDd....dDDD..........
..........WWWW....WWWW..........
.........WWWWW....WWWWW.........
................................
................................
................................
................................
"""

MENDER = """
........................C.......
.......................CcC......
......................CcHCC.....
.......................CcC......
..............HHHH......W.......
.............HHHHHH.....W.......
............HHSSSSHH....W.......
............HSKSSKSH....W.......
............HSSSSSSH....W.......
............HHsSSsHH....W.......
............HHHssHHH....W.......
...........VVVHHHHVVV...W.......
..........VVVVVGGVVVVV..W.......
.........VVVVVVGGVVVVVVSW.......
.........VVvVVVVVVVVVvVsW.......
........VVVvVVVVVVVVVvV.W.......
........VVvVVVVVVVVVVVvV.W......
........VVvVGGGGGGGGVVvV.W......
.......VVVvVVVVVVVVVVVvVV.W.....
.......VVvVVVVVVVVVVVVVvV.W.....
.......VVvVVVVVvVVVVVVVvV.W.....
......VVVvVVVVVvVVVVVVVvVV.W....
......VVvVVVVVVvVVVVVVVVvV.W....
......VVvVVVVVVvVVVVVVVVvV.W....
.....VVVvVVVVVVvVVVVVVVVvVV.W...
.....VVvVVVVVVVvVVVVVVVVVvV.W...
.....vvvvvvvvvvvvvvvvvvvvvv.....
.......WW..............WW.......
................................
................................
................................
................................
"""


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


# ------------------------------------------------------------------ enemy
def colossus(size=48, seed=7):
    """Hollow Colossus: a stone golem with a hollow, glowing chest."""
    rnd = random.Random(seed)
    w = h = size
    grid = [["."] * w for _ in range(h)]

    def rect(x0, y0, x1, y1, ch="T"):
        for y in range(max(0, y0), min(h, y1 + 1)):
            for x in range(max(0, x0), min(w, x1 + 1)):
                grid[y][x] = ch

    rect(19, 4, 28, 12)          # head
    rect(17, 8, 18, 10)          # brow shard left
    rect(29, 8, 30, 10)          # brow shard right
    rect(10, 13, 37, 18)         # shoulders
    rect(14, 19, 33, 32)         # torso
    rect(4, 15, 11, 30)          # left arm
    rect(36, 15, 43, 30)         # right arm
    rect(2, 30, 12, 38)          # left fist
    rect(35, 30, 45, 38)         # right fist
    rect(15, 33, 21, 44)         # left leg
    rect(26, 33, 32, 44)         # right leg
    rect(13, 44, 22, 46)         # left foot
    rect(25, 44, 34, 46)         # right foot
    # crown shards
    for x, top in ((20, 1), (23, 0), (26, 1)):
        rect(x, top, x + 1, 4)
    # shading: right/bottom edges darker, with a little dither
    for y in range(h):
        for x in range(w):
            if grid[y][x] != "T":
                continue
            right_edge = x + 1 < w and grid[y][x + 1] == "."
            low_edge = y + 1 < h and grid[y + 1][x] == "."
            if right_edge or low_edge:
                grid[y][x] = "t"
            elif x + 2 < w and grid[y][x + 2] == "." and (x + y) % 2 == 0:
                grid[y][x] = "t"
            elif rnd.random() < 0.06:
                grid[y][x] = "t"
    # cracks (random walks)
    for sx, sy in ((16, 21), (30, 24), (7, 18), (40, 20), (18, 36)):
        x, y = sx, sy
        for _ in range(7):
            if grid[y][x] in "Tt":
                grid[y][x] = "u"
            x += rnd.choice((-1, 0, 1))
            y += 1
            if not (0 <= x < w and 0 <= y < h):
                break
    # moss on shoulders and head
    for x in range(10, 38):
        if rnd.random() < 0.5 and grid[13][x] in "Tt":
            grid[13][x] = "M"
    for x in range(19, 29):
        if rnd.random() < 0.4:
            grid[4][x] = "M"
    # hollow chest with an arcane core
    rect(19, 21, 28, 29, "u")
    rect(21, 23, 26, 27, "p")
    rect(22, 24, 25, 26, "P")
    grid[24][23] = "H"
    # eyes
    rect(21, 8, 22, 9, "P")
    rect(25, 8, 26, 9, "P")
    grid[8][21] = "H"
    grid[8][25] = "H"
    return render(["".join(r) for r in grid])


# ------------------------------------------------------------------ cards
CARD_W, CARD_H = 76, 104
MEMBER_COLORS = {
    "warden": (P["B"], P["b"]),
    "striker": (P["R"], P["r"]),
    "mender": (P["V"], P["v"]),
    "hexer": ((150, 92, 214), P["f"]),
    "runesmith": ((226, 150, 62), (150, 88, 36)),
    "echo": (P["c"], (28, 84, 116)),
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


def main():
    save(render(parse(WARDEN)), "sprites", "warden.png")
    save(render(parse(STRIKER)), "sprites", "striker.png")
    save(render(parse(MENDER)), "sprites", "mender.png")
    save(colossus(), "sprites", "colossus.png")
    for name, draw in FOES.items():
        save(render(draw()), "sprites", f"{name}.png")
    for name, draw in RECRUITS.items():
        save(render(draw()), "sprites", f"{name}.png")
    for name, grid in ICONS.items():
        framed = ["." * 14] + ["." + r + "." for r in parse(grid)] + ["." * 14]
        save(render(framed), "icons", f"{name}.png")
    for m in MEMBER_COLORS:
        save(card_frame(m), "ui", f"card_{m}.png")
    save(cost_gem(), "ui", "cost_gem.png")
    save(frame_9slice(P["P"], P["p"]), "ui", "panel_arcane.png")
    save(frame_9slice(P["G"], P["g"]), "ui", "panel_gold.png")


if __name__ == "__main__":
    main()
