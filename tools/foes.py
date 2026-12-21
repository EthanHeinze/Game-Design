"""Pixel grids for the campaign's foes, recruits, and icons.

Foes are built from simple shapes on a 48x48 grid, then shaded automatically.
Every hollowed foe has the same violet glow where a person used to be: that glow
is the visual thread that ties the campaign together. All art is original.
"""
import math

SIZE = 48
# Each base colour and the shadow it falls to on its right and lower edges.
SHADOW = {"Y": "y", "N": "n", "I": "i", "W": "w", "R": "r", "A": "a", "D": "d", "T": "t",
          "G": "g", "B": "b", "V": "v", "S": "s", "O": "o", "E": "e", "F": "f", "C": "c"}


class Grid:
    def __init__(self, size=SIZE):
        self.n = size
        self.g = [["."] * size for _ in range(size)]

    def dot(self, x, y, ch):
        x, y = int(round(x)), int(round(y))
        if 0 <= x < self.n and 0 <= y < self.n:
            self.g[y][x] = ch

    def rect(self, x0, y0, x1, y1, ch):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.dot(x, y, ch)

    def oval(self, cx, cy, rx, ry, ch):
        for y in range(self.n):
            for x in range(self.n):
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1:
                    self.g[y][x] = ch

    def poly(self, pts, ch):
        for y in range(self.n):
            for x in range(self.n):
                inside = False
                j = len(pts) - 1
                for i in range(len(pts)):
                    (xi, yi), (xj, yj) = pts[i], pts[j]
                    if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi:
                        inside = not inside
                    j = i
                if inside:
                    self.g[y][x] = ch

    def line(self, x0, y0, x1, y1, ch, thick=1):
        steps = int(max(abs(x1 - x0), abs(y1 - y0), 1)) * 2
        for i in range(steps + 1):
            x = x0 + (x1 - x0) * i / steps
            y = y0 + (y1 - y0) * i / steps
            for dx in range(thick):
                for dy in range(thick):
                    self.dot(x + dx, y + dy, ch)

    def eyes(self, x0, x1, y, w=2, h=2):
        for x in (x0, x1):
            self.rect(x, y, x + w - 1, y + h - 1, "P")
            self.dot(x, y, "H")

    def core(self, cx, cy, r=3):
        self.oval(cx, cy, r + 1, r + 1, "K")
        self.oval(cx, cy, r, r, "p")
        self.oval(cx, cy, r - 1, r - 1, "P")
        self.dot(cx - 1, cy - 1, "H")

    def rows(self, shade=True):
        out = [r[:] for r in self.g]
        if shade:
            for y in range(self.n):
                for x in range(self.n):
                    ch = self.g[y][x]
                    if ch not in SHADOW:
                        continue
                    right = self.g[y][x + 1] if x + 1 < self.n else "."
                    right2 = self.g[y][x + 2] if x + 2 < self.n else "."
                    low = self.g[y + 1][x] if y + 1 < self.n else "."
                    if right == "." or low == "." or (right2 == "." and (x + y) % 2 == 0):
                        out[y][x] = SHADOW[ch]
        return ["".join(r) for r in out]


# ------------------------------------------------------------------ act 1
def scarecrow():
    g = Grid()
    g.rect(23, 20, 25, 46, "W")                      # pole
    g.line(5, 21, 43, 19, "W", 2)                    # cross arm
    g.poly([(14, 18), (35, 18), (33, 36), (36, 40), (30, 38), (27, 42), (23, 38), (18, 41), (16, 36)], "D")
    g.rect(16, 25, 20, 29, "R")                      # patches
    g.rect(28, 30, 31, 33, "V")
    for x, y in ((4, 24), (7, 25), (2, 22), (41, 22), (44, 23), (45, 20)):   # straw hands
        g.line(6 if x < 20 else 42, 21, x, y + 2, "Y")
    g.oval(24, 12, 7, 7, "Y")                        # sack head
    g.poly([(11, 9), (38, 9), (35, 6), (30, 5), (27, 0), (22, 1), (19, 5), (13, 6)], "W")
    g.rect(18, 6, 31, 7, "r")
    g.eyes(20, 26, 11, 3, 2)
    g.line(20, 16, 28, 16, "K")
    for x in (21, 24, 27):
        g.dot(x, 15, "K")
        g.dot(x, 17, "K")
    for x in (17, 21, 28, 32):
        g.line(x, 18, x + (1 if x > 24 else -1), 21, "Y")
    return g.rows()


def hound():
    g = Grid()
    g.poly([(10, 20), (32, 17), (38, 22), (37, 32), (26, 31), (12, 33), (7, 27)], "O")
    for x0, x1 in ((9, 7), (14, 15), (30, 29), (35, 37)):        # legs
        g.line(x0, 28, x1, 43, "O", 3)
        g.rect(int(x1) - 1, 43, int(x1) + 3, 44, "o")
    g.line(8, 22, 1, 13, "O", 2)                      # tail
    g.oval(37, 16, 7, 6, "O")                         # head
    g.poly([(40, 14), (47, 17), (47, 21), (38, 22)], "O")
    g.poly([(31, 12), (32, 4), (36, 10)], "O")
    g.poly([(37, 10), (41, 3), (42, 12)], "O")
    g.rect(38, 14, 40, 15, "P")
    g.dot(38, 14, "H")
    g.dot(46, 17, "K")
    for x in (40, 42, 44, 46):
        g.dot(x, 22, "H")
        g.dot(x, 23, "H")
    for x in (15, 19, 23, 27):                        # open ribs with the glow inside
        g.line(x, 21, x - 1, 29, "K", 2)
        g.line(x, 22, x - 1, 28, "P")
    g.line(31, 21, 35, 24, "R", 2)                    # collar
    g.dot(34, 26, "G")
    return g.rows()


def bellringer():
    g = Grid()
    g.poly([(15, 22), (33, 22), (39, 45), (9, 45)], "B")
    g.poly([(21, 22), (27, 22), (30, 45), (18, 45)], "b")
    g.rect(22, 30, 26, 45, "G")
    g.line(14, 25, 5, 34, "B", 4)
    g.line(32, 25, 40, 32, "B", 4)
    g.rect(4, 36, 7, 39, "S")
    g.rect(41, 34, 44, 37, "S")
    g.line(43, 12, 43, 44, "W", 2)                    # hammer
    g.rect(38, 7, 47, 13, "A")
    g.poly([(17, 5), (31, 5), (34, 16), (38, 21), (10, 21), (14, 16)], "G")   # bell for a head
    g.rect(21, 2, 27, 4, "g")
    g.rect(13, 17, 35, 17, "g")
    g.eyes(18, 27, 11, 4, 3)
    g.rect(22, 22, 26, 25, "g")
    g.line(29, 5, 31, 10, "K")
    g.line(31, 10, 29, 13, "K")
    return g.rows()


# ------------------------------------------------------------------ act 2
def ink_wraith():
    g = Grid()
    g.poly([(24, 2), (33, 8), (37, 20), (41, 34), (39, 45), (34, 39), (30, 46), (25, 40),
            (20, 46), (15, 39), (9, 45), (8, 33), (12, 20), (16, 8)], "I")
    g.line(13, 22, 3, 30, "I", 4)
    g.line(34, 22, 43, 28, "I", 4)
    for x, y in ((2, 34), (5, 36), (8, 34), (42, 32), (45, 33), (46, 29)):
        g.line(5 if x < 20 else 44, 31, x, y, "I", 2)
    g.oval(24, 14, 6, 7, "K")
    g.eyes(20, 26, 12, 3, 3)
    g.core(24, 28, 3)
    for x, y in ((18, 35), (31, 33), (14, 30), (28, 38)):
        g.rect(x, y, x + 3, y, "N")                   # stray lines of writing
    for x, y in ((4, 44), (44, 41), (40, 7), (8, 12)):
        g.oval(x, y, 1.6, 1.6, "I")
    return g.rows()


def paper_moth():
    g = Grid()
    for s in (-1, 1):
        m = lambda x: 24 + s * x
        g.poly([(m(2), 18), (m(10), 5), (m(22), 3), (m(23), 14), (m(17), 25), (m(3), 26)], "N")
        g.poly([(m(3), 25), (m(16), 26), (m(19), 36), (m(12), 43), (m(3), 34)], "N")
        for i in range(4):
            g.line(m(8), 10 + i * 4, m(18 - i), 8 + i * 4, "n")
        for i in range(3):
            g.line(m(6), 29 + i * 3, m(14 - i), 29 + i * 3, "n")
        g.oval(m(15), 15, 3.4, 3.4, "K")
        g.oval(m(15), 15, 2.3, 2.3, "P")
        g.dot(m(15), 14, "H")
        g.line(m(1), 12, m(7), 3, "W")
    g.oval(24, 25, 3, 13, "W")
    g.oval(24, 13, 4, 4, "W")
    g.eyes(21, 26, 12, 2, 2)
    for y in (22, 26, 30):
        g.rect(22, y, 26, y, "w")
    return g.rows()


def chained_tome():
    g = Grid()
    g.poly([(5, 9), (23, 13), (43, 9), (43, 36), (24, 41), (5, 36)], "R")
    g.poly([(8, 8), (23, 12), (23, 22), (8, 20)], "N")
    g.poly([(25, 12), (41, 8), (41, 20), (25, 22)], "N")
    g.poly([(8, 20), (24, 23), (41, 20), (41, 29), (24, 33), (8, 29)], "K")
    for x in range(9, 40, 4):                          # teeth
        g.poly([(x, 20), (x + 4, 20), (x + 2, 25)], "H")
        g.poly([(x, 32), (x + 4, 32), (x + 2, 26)], "H")
    g.oval(24, 27, 4.4, 4.4, "p")
    g.oval(24, 27, 3, 3, "P")
    g.rect(23, 25, 24, 29, "K")
    for y in (11, 14, 17):
        g.line(11, y, 20, y + 2, "n")
        g.line(28, y + 2, 38, y, "n")
    for i, (x, y) in enumerate(((1, 3), (3, 6), (5, 9), (46, 3), (44, 6), (42, 9), (3, 44), (6, 41), (9, 38), (45, 44), (42, 41), (39, 38))):
        g.oval(x, y, 1.9, 1.9, "A")
        g.dot(x, y, "K")
    for x, y in ((5, 34), (41, 34)):
        g.rect(x, y, x + 3, y + 3, "G")
    return g.rows()


def archivist():
    g = Grid()
    for s in (-1, 1):                                  # four thin arms
        m = lambda x: 24 + s * x
        g.line(m(7), 18, m(17), 11, "D", 2)
        g.line(m(17), 11, m(20), 4, "D", 2)
        g.line(m(8), 23, m(18), 27, "D", 2)
        g.line(m(18), 27, m(21), 35, "D", 2)
    g.poly([(18, 15), (30, 15), (35, 28), (38, 47), (10, 47), (13, 28)], "D")
    g.poly([(21, 16), (27, 16), (29, 47), (19, 47)], "N")
    for y in range(20, 45, 3):
        g.rect(22, y, 26, y, "n")
    g.rect(1, 1, 7, 5, "N")                            # scroll, lantern, quill, key
    g.rect(41, 1, 46, 7, "G")
    g.rect(42, 3, 45, 5, "C")
    g.line(2, 45, 5, 33, "H")
    g.line(3, 45, 6, 34, "N")
    g.oval(45, 37, 2.4, 2.4, "G")
    g.dot(45, 37, "K")
    g.line(45, 40, 45, 45, "G")
    g.oval(24, 9, 7, 8, "D")                           # hood and mask
    g.oval(24, 10, 5, 6, "N")
    g.eyes(20, 26, 8, 3, 2)
    g.line(24, 10, 24, 13, "n")
    g.line(21, 11, 21, 15, "p")
    g.line(27, 11, 27, 15, "p")
    return g.rows()


# ------------------------------------------------------------------ act 3
def court_knight():
    g = Grid()
    g.poly([(9, 16), (4, 44), (43, 44), (38, 16)], "r")     # cape
    g.rect(16, 32, 21, 45, "A")
    g.rect(27, 32, 32, 45, "A")
    g.rect(14, 44, 22, 46, "a")
    g.rect(26, 44, 34, 46, "a")
    g.poly([(13, 15), (35, 15), (33, 33), (15, 33)], "A")
    g.oval(12, 18, 5, 4, "G")
    g.oval(36, 18, 5, 4, "G")
    g.rect(9, 21, 13, 31, "A")
    g.rect(35, 21, 39, 31, "A")
    g.core(24, 23, 3)
    g.rect(15, 31, 33, 33, "G")
    g.rect(17, 3, 31, 14, "A")
    g.rect(18, 7, 30, 11, "K")                              # nobody in the helmet
    g.eyes(20, 26, 8, 3, 2)
    g.poly([(22, 3), (24, 0), (34, 0), (39, 7), (31, 4)], "R")
    g.line(41, 4, 41, 34, "H", 2)                           # sword
    g.rect(37, 31, 46, 32, "G")
    g.rect(41, 33, 42, 37, "W")
    g.poly([(1, 20), (13, 20), (13, 32), (7, 39), (1, 32)], "B")
    g.line(7, 22, 7, 35, "G")
    g.line(3, 26, 11, 26, "G")
    return g.rows()


def mirror_jester():
    g = Grid()
    g.rect(17, 34, 20, 44, "R")
    g.rect(27, 34, 30, 44, "G")
    g.rect(14, 44, 20, 46, "g")
    g.rect(27, 44, 33, 46, "r")
    g.poly([(15, 19), (24, 19), (24, 37), (13, 37)], "G")
    g.poly([(24, 19), (33, 19), (35, 37), (24, 37)], "R")
    for y in (23, 28, 33):
        g.rect(23, y, 25, y + 1, "H")
    g.line(15, 21, 5, 15, "R", 3)
    g.line(32, 21, 41, 28, "G", 3)
    g.oval(5, 11, 5, 6, "G")                                # hand mirror
    g.oval(5, 11, 3.4, 4.4, "C")
    g.line(4, 9, 6, 7, "H")
    for x in (40, 43, 46):
        g.rect(x - 1, 31, x + 1, 35, "N")
        g.dot(x, 33, "R")
    g.poly([(17, 9), (12, 1), (4, 3), (3, 7), (10, 6), (16, 15)], "R")     # cap
    g.poly([(31, 9), (36, 1), (44, 3), (45, 7), (38, 6), (32, 15)], "G")
    g.poly([(18, 10), (24, 0), (30, 10)], "p")
    for x, y in ((3, 8), (45, 8), (24, 1)):
        g.oval(x, y, 1.6, 1.6, "G")
    g.oval(24, 13, 6.4, 6.4, "H")                           # mirror face
    g.oval(24, 13, 5, 5, "N")
    g.eyes(20, 26, 11, 3, 2)
    g.line(20, 15, 22, 17, "K")
    g.line(22, 17, 26, 17, "K")
    g.line(26, 17, 28, 15, "K")
    return g.rows()


def executioner():
    g = Grid()
    g.rect(15, 35, 22, 45, "D")
    g.rect(26, 35, 33, 45, "D")
    g.poly([(8, 16), (39, 16), (36, 37), (12, 37)], "D")
    g.poly([(14, 16), (33, 16), (29, 30), (24, 34), (19, 30)], "S")
    g.core(24, 24, 3)
    g.rect(12, 34, 36, 37, "W")
    g.rect(22, 34, 26, 37, "G")
    g.rect(5, 17, 11, 31, "S")
    g.rect(36, 17, 42, 28, "S")
    g.rect(5, 26, 11, 29, "W")
    g.poly([(24, 1), (32, 7), (33, 17), (15, 17), (16, 7)], "K")
    g.poly([(24, 2), (31, 8), (32, 16), (16, 16), (17, 8)], "r")
    g.eyes(19, 26, 10, 3, 2)
    g.line(40, 1, 40, 46, "W", 2)                           # axe
    g.poly([(39, 3), (30, 0), (29, 14), (39, 11)], "A")
    g.poly([(42, 3), (47, 1), (47, 13), (42, 11)], "A")
    g.line(29, 1, 29, 13, "H")
    return g.rows()


def queen():
    g = Grid()
    g.poly([(24, 13), (32, 19), (38, 34), (45, 47), (3, 47), (10, 34), (16, 19)], "F")
    g.poly([(24, 18), (28, 30), (31, 47), (17, 47), (20, 30)], "N")
    for i in range(5):
        g.line(9 - i // 2 + i, 46 - i * 5, 13 + i, 45 - i * 5, "p")
        g.line(39 + i // 2 - i, 46 - i * 5, 35 - i, 45 - i * 5, "p")
    g.poly([(16, 17), (9, 11), (12, 21)], "F")
    g.poly([(32, 17), (39, 11), (36, 21)], "F")
    g.line(16, 21, 11, 30, "F", 3)
    g.line(31, 21, 36, 30, "F", 3)
    g.line(13, 31, 21, 31, "S", 2)                          # hands around the stolen light
    g.line(28, 31, 35, 31, "S", 2)
    g.core(24, 31, 4)
    g.poly([(17, 9), (31, 9), (33, 23), (29, 19), (19, 19), (15, 23)], "H")
    g.oval(24, 13, 5, 6, "S")
    g.eyes(20, 26, 12, 2, 2)
    g.dot(20, 15, "P")
    g.dot(27, 15, "P")
    g.dot(27, 17, "p")
    g.rect(23, 17, 25, 17, "r")
    g.rect(17, 6, 31, 8, "G")                               # broken crown
    for x, y in ((17, 1), (21, 3), (24, 0), (31, 2)):
        g.poly([(x - 1, 7), (x + 1, y), (x + 2, 7)], "G")
        g.dot(x, y + 1, "G")
    g.dot(24, 7, "R")
    g.dot(20, 7, "C")
    return g.rows()


FOES = {
    "scarecrow": scarecrow, "hound": hound, "bellringer": bellringer,
    "ink_wraith": ink_wraith, "paper_moth": paper_moth, "chained_tome": chained_tome,
    "archivist": archivist, "court_knight": court_knight, "mirror_jester": mirror_jester,
    "executioner": executioner, "queen": queen,
}


# ------------------------------------------------------------------ recruits (32x32)
def hexer():
    g = Grid(32)
    g.poly([(16, 12), (23, 16), (26, 29), (6, 29), (9, 16)], "F")
    g.rect(10, 22, 22, 23, "G")
    g.line(9, 17, 4, 21, "F", 3)
    g.line(22, 17, 25, 14, "F", 3)
    g.oval(16, 11, 5, 5, "O")
    g.rect(12, 8, 20, 14, "O")
    g.oval(16, 11, 3.4, 4, "S")
    g.poly([(5, 8), (28, 8), (21, 6), (19, 0), (13, 2), (11, 6)], "F")
    g.rect(11, 6, 21, 6, "G")
    g.rect(14, 11, 14, 12, "K")
    g.rect(18, 11, 18, 12, "K")
    g.rect(27, 11, 28, 14, "S")
    for x, y, ch in ((27, 9, "G"), (28, 9, "G"), (28, 8, "G"), (28, 7, "R"), (27, 8, "R"), (29, 8, "R"), (29, 9, "R"), (28, 5, "R"), (28, 6, "R")):
        g.dot(x, y, ch)
    g.rect(2, 21, 6, 26, "r")
    g.rect(3, 22, 5, 25, "N")
    return g.rows()


def runesmith():
    g = Grid(32)
    g.rect(10, 24, 14, 29, "D")
    g.rect(18, 24, 22, 29, "D")
    g.poly([(8, 13), (24, 13), (25, 25), (7, 25)], "Y")
    g.poly([(11, 15), (21, 15), (22, 26), (10, 26)], "W")
    g.rect(15, 19, 17, 22, "C")
    g.dot(16, 18, "C")
    g.dot(14, 21, "C")
    g.line(7, 15, 4, 21, "S", 3)
    g.line(23, 15, 26, 19, "S", 3)
    g.oval(16, 8, 5, 5, "S")
    g.poly([(11, 9), (21, 9), (21, 15), (16, 18), (11, 15)], "O")
    g.rect(14, 11, 18, 11, "s")
    g.rect(11, 3, 21, 6, "O")
    g.rect(12, 6, 15, 8, "C")
    g.rect(17, 6, 20, 8, "C")
    g.rect(16, 7, 16, 7, "G")
    g.line(28, 8, 28, 28, "W", 1)
    g.rect(24, 6, 31, 11, "A")
    g.rect(27, 7, 28, 10, "C")
    return g.rows()


RECRUITS = {"hexer": hexer, "runesmith": runesmith}


# ------------------------------------------------------------------ icons (12x12)
ICONS = {
    "sword": """
..........HH
.........HHA
........HHA.
.......HHA..
......HHA...
.G...HHA....
.GG.HHA.....
..GGHA......
...GG.......
..WWGG......
.WW..GG.....
WW..........""",
    "shield": """
............
.BBBBBBBBBB.
.BHBBGGBBbB.
.BHBBGGBBbB.
.BHGGGGGGbB.
.BHGGGGGGbB.
.BBBBGGBBbB.
.BBBBGGBBbB.
..BBBGGBbB..
...BBBBbB...
....BBbB....
.....BB.....""",
    "heart": """
............
..RR....RR..
.RHHR..RRRR.
RHHRRRRRRRRr
RHRRRRRRRRRr
RRRRRRRRRRRr
.RRRRRRRRRr.
..RRRRRRRr..
...RRRRRr...
....RRRr....
.....Rr.....
............""",
    "flame": """
......R.....
.....RR.....
.....RRR....
...R.RRR....
..RR.RRRR...
..RRRRRRR.R.
.RRRYYRRRRR.
.RRYYYYRRRR.
.RRYYHYYRRR.
.RRYHHHYRRr.
..RRYHHYRr..
...RRRRRr...""",
    "eye": """
............
............
...HHHHHH...
..HHPPPPHH..
.HHPPKKPPHH.
HHHPKKKKPHHH
HHHPKKHKPHHH
.HHPPKKPPHH.
..HHPPPPHH..
...HHHHHH...
............
............""",
    "down": """
....tTTt....
....tTTt....
....tTTt....
....tTTt....
....tTTt....
tTTTTTTTTTTt
.tTTTTTTTTt.
..tTTTTTTt..
...tTTTTt...
....tTTt....
.....tt.....
............""",
    "cards": """
............
...NNNNNNN..
...NnnnnnN..
.NNNNNNNnN..
.NBBBBBNnN..
.NBHHHBNnN..
.NBHBHBNnN..
.NBHHHBNnN..
.NBBBBBNNN..
.NBBBBBN....
.NNNNNNN....
............""",
    "bolt": """
......GGGG..
.....GGGG...
....GGGG....
...GGGG.....
..GGGGGGGG..
..gggGGGG...
....GGGG....
...GGGG.....
...GGG......
..GGG.......
..GG........
............""",
    "star": """
.....GG.....
.....GG.....
....GHGG....
GGGGGHGGGGGG
.GGGGHGGGGg.
..GGGGGGGg..
...GGGGGg...
..GGGGGGGg..
..GGGggGGg..
.GGGg..gGGg.
.Gg......gg.
............""",
    "skull": """
...HHHHHH...
..HHHHHHHA..
.HHHHHHHHHA.
.HKKHHHKKHA.
.HKPKHKPKHA.
.HKKKHKKKHA.
.HHHHKHHHHA.
..HHHKHHHA..
...HHHHHA...
...HKHKHA...
...HKHKHA...
............""",
    "fire_camp": """
.....R......
.....RR.....
....RRR.R...
...RRYRRR...
...RYYYRR...
..RRYHYYR...
..RYHHHYR...
..RRYHYRR...
...WWRRWW...
.WWWWWWWWWW.
WWw.wWWw.wWW
............""",
    "coins": """
............
....GGGG....
...GHGGGg...
...GGGGGg...
...gGGGgg...
.GGGGgGGGG..
GHGGGGHGGGg.
GGGGGGGGGGg.
gGGGggGGGgg.
.gggg.gggg..
............
............""",
    "scroll": """
.NNNNNNNNN..
NnNNNNNNNnN.
NnNKKKKKNNN.
.NNNNNNNNN..
.NNKKKKNNN..
.NNNNNNNNN..
.NNKKKKKNN..
.NNNNNNNNN..
.NNKKKNNNN..
NNNNNNNNNnN.
NnNNNNNNNnN.
.NNNNNNNNN..""",
    "crown": """
............
............
G....GG....G
GG...GG...GG
GGG.GGGG.GGG
GGGGGGGGGGGG
GHGGGGGGGGGg
GGGPPGRRGCCg
GGGPPGRRGCCg
gggggggggggg
.GGGGGGGGGG.
............""",
}
