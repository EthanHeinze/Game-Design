"""The campaign's foes, drawn on a 48x48 box, facing left towards the party.

Foes are built from simple shapes, then shaded automatically. Every hollowed foe has the same
violet glow where a person used to be: that glow ties the campaign together. Each also keeps one
small thing from who they were (see FoeLibrary "memory"). All art is original.
"""
from pixelgrid import Grid

FOE_POSES = ["idle", "breathe", "blink", "windup", "strike", "hurt"]


def _new(pose):
    return Grid(48, 24, 14, pose)


def _finish(g, waist, lean=3):
    g.shade()
    if g.pose == "breathe":
        g.sink(waist)
    elif g.pose == "windup":
        g.lean(lean)
    elif g.pose == "strike":
        g.lean(-lean - 1)
    elif g.pose == "hurt":
        g.sink(waist)
        g.lean(lean + 3)
    return g.rows()


# ------------------------------------------------------------------ act 1
def scarecrow(pose):
    """A farmer who never minded the crows. One still sits on his arm."""
    g = _new(pose)
    # (left hand, right hand)
    left, right = {"windup": ((8, 6), (43, 12)), "strike": ((-5, 27), (41, 27)), "hurt": ((7, 30), (42, 29))}.get(pose, ((5, 22), (43, 20)))
    g.rect(23, 20, 25, 46, "W")                                          # pole
    g.line(22, 19, *left, "W", 2)
    g.line(26, 19, *right, "W", 2)
    g.poly([(14, 18), (35, 18), (33, 36), (36, 40), (30, 38), (27, 42), (23, 38), (18, 41), (16, 36)], "D")
    g.poly([(14, 18), (20, 17), (17, 27), (10, 25)], "D")                # sleeves
    g.poly([(35, 18), (29, 17), (32, 27), (39, 24)], "D")
    g.rect(17, 26, 20, 29, "R")                                          # patches
    g.dots([(16, 26), (21, 28), (18, 30)], "H")
    g.rect(28, 30, 31, 33, "V")
    g.dots([(27, 31), (32, 32)], "H")
    g.dots([(24, 22), (24, 26), (24, 30)], "G")
    for (hx, hy), sx in ((left, -1), (right, 1)):                        # straw hands
        for dx, dy in ((3, 5), (0, 6), (5, 2), (5, -1)):
            g.line(hx, hy, hx + dx * sx, hy + dy, "Y")
    if pose == "strike":                                                 # rake-long fingers
        for dy in (-2, 1, 4):
            g.line(-5, 27, -13, 27 + dy, "Y")
    tilt = {"windup": 2, "strike": -3, "hurt": 3}.get(pose, -1)
    x = 24 + tilt
    g.oval(x, 12, 7.5, 7, "Y")                                           # sack head, lolling
    g.poly([(x - 14, 10), (x + 14, 7), (x + 11, 4), (x + 6, 4), (x + 1, -2), (x - 4, 1), (x - 6, 5), (x - 12, 7)], "W")
    g.line(x - 7, 7, x + 7, 5, "R", 2)
    g.dots([(x + 8, 3), (x + 9, 1), (x + 10, 0)], "V")                   # a wheat ear in the band
    g.eyes(x - 5, x + 2, 11, 3, 2)
    if pose == "strike":
        g.poly([(x - 6, 14), (x + 6, 14), (x + 2, 19), (x - 3, 19)], "K")
        g.dots([(x - 4, 15), (x - 1, 15), (x + 2, 15)], "Y")
    else:
        g.path([(x - 5, 14), (x - 3, 16), (x + 3, 16), (x + 5, 13)], "K")   # stitched grin
        for dx in (-3, 0, 3):
            g.dots([(x + dx, 15), (x + dx, 17)], "K")
    for dx in (-6, -3, 3, 6):
        g.line(x + dx, 18, x + dx + (1 if dx > 0 else -1), 21, "Y")
    if pose == "strike":                                                 # the crow leaves when he moves
        cx, cy = 46, 6
        g.poly([(cx - 6, cy - 6), (cx, cy - 1), (cx + 6, cy - 6), (cx + 2, cy + 3), (cx - 2, cy + 3)], "u")
    else:
        cx, cy = right[0] - 4, right[1] - 5
        g.oval(cx, cy, 3.4, 2.6, "u")
        g.line(cx + 2, cy + 1, cx + 5, cy + 3, "u")
        g.oval(cx - 2, cy - 3, 2, 2, "u")
        g.dots([(cx - 5, cy - 3), (cx - 5, cy - 2)], "G")
        g.dot(cx - 2, cy - 4, "u" if pose == "blink" else "H")
        g.dots([(cx - 1, cy + 3), (cx + 1, cy + 3)], "G")
    return _finish(g, 36)


def hound(pose):
    """A sheepdog, still waiting at the gate. The ear that listens is always up."""
    g = _new(pose)
    s = {"windup": 5, "strike": -8, "hurt": 3}.get(pose, 0)
    crouch = {"windup": 4, "strike": -3}.get(pose, 0)
    y = crouch
    tail = {"breathe": (45, 9), "windup": (47, 26), "strike": (47, 14), "hurt": (44, 32)}.get(pose, (46, 14))
    g.path([(38, 23 + y), (43, 20 + y), tail], "O", 3)
    g.dots([(tail[0], tail[1]), (tail[0] + 1, tail[1])], "N")
    front = {"windup": ((12, 40), (19, 42)), "strike": ((1, 34), (6, 39))}.get(pose, ((11, 43), (18, 43)))
    back = {"windup": ((33, 43), (40, 43)), "strike": ((38, 43), (45, 41))}.get(pose, ((32, 43), (38, 43)))
    for (x0, (x1, y1)) in zip((15, 18, 32, 36), front + back):
        g.line(x0 + s * .5, 28 + y, x1, y1, "O", 3)
        g.rect(x1 - 2, y1 + 1, x1 + 2, y1 + 2, "N")
    m = lambda px: px + s * .5
    g.poly([(m(40), 21 + y), (m(26), 18 + y), (m(13), 19 + y), (m(10), 28 + y), (m(20), 32 + y), (m(36), 33 + y), (m(41), 28 + y)], "O")
    g.poly([(m(10), 19 + y), (m(18), 18 + y), (m(17), 30 + y), (m(13), 34 + y), (m(9), 28 + y)], "N")   # shaggy chest
    for x in (21, 25, 29, 33):                                           # open ribs with the glow inside
        g.line(m(x), 21 + y, m(x) + 1, 29 + y, "K", 2)
        g.line(m(x), 22 + y, m(x) + 1, 28 + y, "P" if pose != "blink" else "p")
    hx, hy = 10 + s, {"windup": 21, "strike": 13, "hurt": 13}.get(pose, 15)
    g.oval(hx, hy, 7, 6.4, "O")
    g.poly([(hx + 3, hy - 4), (hx + 6, hy - 13), (hx - 1, hy - 5)], "O")  # the good ear
    g.dots([(hx + 4, hy - 8), (hx + 4, hy - 7)], "s")
    g.poly([(hx - 5, hy - 4), (hx - 2, hy - 7), (hx - 7, hy - 10), (hx - 11, hy - 6)], "o")   # the floppy one
    g.poly([(hx - 1, hy - 6), (hx - 3, hy - 6), (hx - 4, hy + 3), (hx - 1, hy + 3)], "N")      # blaze
    jaw = 6 if pose == "strike" else (2 if pose == "windup" else 1)
    g.rect(hx - 11, hy + 3, hx - 2, hy + 3 + jaw, "K")
    g.poly([(hx - 3, hy - 2), (hx - 12, hy), (hx - 12, hy + 4), (hx - 2, hy + 5)], "O")        # muzzle
    g.rect(hx - 13, hy - 1, hx - 11, hy + 1, "K")
    g.line(hx - 10, hy + 5 + jaw, hx - 1, hy + 4 + jaw, "O", 2)
    for i, x in enumerate((hx - 10, hx - 7, hx - 4)):
        g.rect(x, hy + 4, x, hy + 5, "H")
        if jaw > 2:
            g.rect(x + 1, hy + 3 + jaw, x + 1, hy + 4 + jaw, "H")
    if pose in ("idle", "breathe", "blink"):                             # tongue out, same as ever
        g.rect(hx - 9, hy + 6, hx - 7, hy + 9 + (pose == "breathe"), "R")
    g.eyes(hx - 7, hx - 1, hy - 3, 2, 2)
    g.line(hx + 1, hy + 7, hx + 8, hy + 5, "R", 2)                       # collar and tag
    g.rect(hx + 2, hy + 9, hx + 4, hy + 11, "G")
    g.dot(hx + 3, hy + 10, "g")
    return _finish(g, 30, 1)


def bellringer(pose):
    """She rang until her hands bled. The bandages are still on."""
    g = _new(pose)
    grip, head = {"windup": ((33, 12), (42, -4)), "strike": ((2, 26), (-9, 34)), "hurt": ((8, 36), (3, 44))}.get(pose, ((5, 27), (5, 10)))
    g.poly([(15, 22), (33, 22), (39, 45), (9, 45)], "B")
    g.poly([(21, 22), (27, 22), (30, 45), (18, 45)], "b")
    g.rect(22, 30, 26, 45, "G")                                          # stole, with little bells
    for y in (33, 37, 41):
        g.rect(23, y, 25, y + 1, "g")
        g.dot(24, y + 2, "K")
    g.line(9, 44, 38, 44, "G")
    hammer_behind = pose == "windup"

    def hammer():
        dx, dy = head[0] - grip[0], head[1] - grip[1]
        n = max(abs(dx), abs(dy))
        g.line(grip[0] - dx * 14 / n, grip[1] - dy * 14 / n, *head, "W", 2)
        hx, hy = head
        if pose == "strike":
            g.poly([(hx - 5, hy - 6), (hx + 2, hy - 8), (hx + 6, hy + 5), (hx - 1, hy + 7)], "A")
        else:
            g.rect(hx - 5, hy - 4, hx + 6, hy + 3, "A")
            g.rect(hx - 5, hy - 4, hx - 3, hy + 3, "H")
            g.rect(hx - 1, hy - 4, hx, hy + 3, "a")
    if hammer_behind:
        hammer()
    # the bell she wears for a head swings when she moves
    t = {"windup": 3, "strike": -4, "hurt": 4, "breathe": 1}.get(pose, -1)
    g.poly([(17 + t, 5), (31 + t, 5), (34 + t, 15), (39 + t * .5, 21), (9 + t * .5, 21), (14 + t, 15)], "G")
    g.rect(21 + t, 1, 27 + t, 4, "g")
    g.rect(23 + t, 2, 25 + t, 3, "K")
    g.rect(13 + t, 16, 35 + t, 16, "g")
    g.line(18 + t, 6, 16 + t, 13, "H")
    g.eyes(16 + t, 25 + t, 10, 4, 3)
    g.dots([(17 + t, 14), (26 + t, 14), (17 + t, 15)], "P")              # tears
    c = -t * 1.5
    g.line(24, 21, 24 + c, 25, "g", 3)                                   # clapper, silent
    g.oval(25 + c, 27, 2.4, 2.4, "g")
    g.path([(30 + t, 5), (32 + t, 9), (30 + t, 12), (32 + t, 15)], "K")
    if not hammer_behind:
        hammer()
    for sx in (15, 32):                                                  # both hands on the haft
        off = 0 if sx == 15 else 3
        g.line(sx, 24, grip[0] + off, grip[1] + off, "B", 4)
    g.rect(grip[0] - 1, grip[1] - 1, grip[0] + 3, grip[1] + 2, "N")
    g.rect(grip[0] + 1, grip[1] + 4, grip[0] + 5, grip[1] + 7, "N")
    g.dots([(grip[0], grip[1] + 1), (grip[0] + 3, grip[1] + 6)], "R")
    return _finish(g, 36, 2)


def colossus(pose):
    """Carved to protect four hundred names. It lets a bird nest on its head."""
    g = _new(pose)
    lx, ly = {"windup": (4, 6), "strike": (-9, 33), "hurt": (3, 36)}.get(pose, (3, 32))      # near fist
    rx, ry = {"windup": (41, 10), "strike": (39, 30), "hurt": (40, 36)}.get(pose, (39, 32))
    hy = {"windup": -1, "strike": 3, "hurt": 3}.get(pose, 0)
    g.rect(15, 33, 21, 44, "T")
    g.rect(26, 33, 32, 44, "T")
    g.rect(12, 43, 22, 46, "T")
    g.rect(24, 43, 34, 46, "T")
    g.line(36, 16, rx + 1, ry, "T", 7)
    g.poly([(8, 14), (39, 14), (35, 33), (13, 33)], "T")
    g.oval(10, 17, 6, 5, "T")
    g.oval(38, 17, 6, 5, "T")
    for x, y in ((14, 21), (33, 22), (36, 18), (17, 31), (29, 30)):      # names, cut into the stone
        g.rect(x, y, x + 3, y, "u")
        g.rect(x, y + 2, x + 2, y + 2, "u")
    g.path([(31, 15), (29, 18), (31, 21)], "u")
    g.path([(17, 34), (19, 38), (17, 42)], "u")
    g.oval(24, 25, 6, 5.5, "u")                                          # hollow chest
    g.core(24, 25, 3)
    # head
    g.rect(16, 5 + hy, 30, 15 + hy, "T")
    g.rect(14, 8 + hy, 31, 9 + hy, "T")                                  # heavy brow
    g.rect(15, 10 + hy, 30, 12 + hy, "u")
    g.eyes(17, 25, 10 + hy, 3, 2)
    g.rect(20, 10 + hy, 23, 14 + hy, "T")
    g.rect(20, 14 + hy, 23, 14 + hy, "t")
    if pose == "strike":
        g.rect(17, 15 + hy, 27, 17 + hy, "K")
    g.dots([(14, 7 + hy), (17, 5 + hy), (18, 5 + hy), (28, 5 + hy), (29, 6 + hy), (30, 7 + hy)], "M")
    g.poly([(6, 13), (15, 12), (17, 15), (12, 16), (9, 19), (6, 16)], "M")    # moss
    g.poly([(33, 13), (41, 13), (42, 16), (37, 15)], "M")
    g.dots([(8, 14), (13, 13), (39, 14)], "R")
    # nest and its owner
    g.rect(19, 3 + hy, 28, 4 + hy, "W")
    g.dots([(18, 2 + hy), (29, 2 + hy), (21, 5 + hy), (26, 5 + hy)], "W")
    by = hy - (6 if pose == "strike" else 0)
    g.oval(24, by, 2.6, 2.2, "c")
    g.oval(22, by - 2, 1.8, 1.6, "c")
    g.dots([(20, by - 2)], "G")
    g.dot(22, by - 2, "c" if pose == "blink" else "K")
    if pose in ("strike", "hurt"):
        g.poly([(24, by), (28, by - 5), (28, by)], "C")
    # near arm last, so the fist comes at you
    g.line(6, 15, lx + 1, ly - 2, "T", 7)
    for fx, fy in ((lx, ly), (rx, ry)):
        g.rect(fx - 2, fy, fx + 9, fy + 8, "T")
        for k in (1, 4, 7):
            g.line(fx + k, fy + 4, fx + k, fy + 7, "u")
    return _finish(g, 32, 1)


# ------------------------------------------------------------------ act 2
def ink_wraith(pose):
    """A clerk who wanted to get the handwriting right. He never put the quill down."""
    g = _new(pose)
    w = {"breathe": 2, "windup": 3, "strike": -4, "hurt": 4}.get(pose, 0)
    g.poly([(24, 2), (33, 8), (37, 20), (41, 34), (39 + w, 45), (34 + w, 39), (30 + w, 46), (25 + w, 40),
            (20 + w, 46), (15 + w, 39), (9 + w, 45), (8, 33), (12, 20), (16, 8)], "I")
    hand = {"windup": (2, 5), "strike": (-9, 24), "hurt": (4, 34)}.get(pose, (1, 24))
    far = {"windup": (45, 12), "strike": (44, 34)}.get(pose, (44, 29))
    g.path([(34, 21), (41, 22), far], "I", 4)
    for dx, dy in ((-2, 6), (1, 7), (3, 4)):
        g.line(far[0] + 1, far[1] + 2, far[0] + dx, far[1] + dy, "I", 2)
    g.oval(24, 13, 7.4, 8, "i")                                          # hood
    g.oval(23, 14, 6, 6.6, "K")
    g.eyes(18, 25, 12, 3, 3)
    g.rect(17, 11, 20, 11, "I")                                          # worried brow
    g.rect(25, 11, 28, 11, "I")
    if pose == "strike":
        g.oval(23, 18, 2.4, 2, "p")
    g.poly([(17, 21), (23, 23), (17, 26)], "N")                          # a proper bow tie
    g.poly([(30, 21), (23, 23), (30, 26)], "N")
    g.core(24, 31, 3)
    for x, y in ((14, 36), (31, 34), (12, 30), (29, 40)):                # stray lines of writing
        g.rect(x, y, x + 4, y, "N")
        g.rect(x, y + 2, x + 2, y + 2, "n")
    g.path([(14, 21), (7, 25), hand] if pose != "windup" else [(14, 21), (6, 16), hand], "I", 4)
    qx, qy = hand                                                        # the quill
    tip = {"windup": (-3, 12), "strike": (-7, 4)}.get(pose, (-3, 9))
    g.line(qx + 1, qy + 1, qx + tip[0], qy + tip[1], "N")
    up = (9, 1) if pose == "strike" else (3, -11)
    g.poly([(qx, qy + 1), (qx + up[0] - 3, qy + up[1] + 2), (qx + up[0] + 2, qy + up[1] - 3), (qx + up[0] + 2, qy + up[1] + 3), (qx + 3, qy + 2)], "H")
    g.line(qx + 1, qy + 1, qx + up[0], qy + up[1], "n")
    for x, y in ((6, 44), (44, 41), (40, 6 + w), (8, 10 - w)):
        g.oval(x, y, 1.6, 1.6, "I")
    if pose == "strike":
        for x, y, r in ((-15, 20, 2), (-13, 32, 1.6), (-17, 27, 1.2)):
            g.oval(x, y, r, r, "I")
    return _finish(g, 38, 2)


def paper_moth(pose):
    """Love letters that were never sent. The wax seals are unbroken."""
    g = _new(pose)
    # wing height by pose: up, level, or swept forward
    lift = {"breathe": 5, "windup": -4, "strike": 8, "hurt": 9}.get(pose, 0)
    reach = {"windup": .8, "strike": 1.15, "hurt": .75}.get(pose, 1)
    for s in (-1, 1):
        m = lambda x: 24 + s * x * reach
        g.poly([(m(2), 26), (m(16), 26 + lift * .5), (m(19), 36 + lift * .4), (m(12), 43), (m(3), 34)], "n")
        g.poly([(m(2), 18), (m(10), 5 + lift), (m(22), 2 + lift), (m(24), 13 + lift), (m(17), 25 + lift * .5), (m(3), 26)], "N")
        g.poly([(m(22), 2 + lift), (m(24), 13 + lift), (m(18), 7 + lift)], "n")                   # folded corner
        for i in range(4):                                               # handwriting
            g.line(m(8), 11 + i * 4 + lift * .6, m(17 - i), 9 + i * 4 + lift * .8, "I")
        for i in range(3):
            g.line(m(6), 30 + i * 3, m(13 - i), 30 + i * 3 + lift * .3, "I")
        g.oval(m(15), 15 + lift * .8, 3.6, 3.6, "r")                     # wax seal, with a heart
        g.dots([(m(15) - 1, 14 + lift * .8), (m(15) + 1, 14 + lift * .8), (m(15), 15 + lift * .8), (m(15) - 1, 15 + lift * .8), (m(15) + 1, 15 + lift * .8), (m(15), 16 + lift * .8)], "P")
        g.path([(m(1), 11), (m(4), 4), (m(9), 3 + s)], "W")
        g.oval(m(9), 3 + s, 1.3, 1.3, "G")
    g.oval(24, 26, 3.4, 12, "W")
    for y in (24, 28, 32):
        g.rect(22, y, 26, y, "w")
    g.oval(24, 18, 5, 3, "N")                                            # fluffy collar
    g.dots([(19, 20), (22, 21), (26, 21), (29, 20)], "N")
    g.oval(24, 12, 5.4, 4.8, "W")
    g.eyes(20, 26, 10, 3, 4)
    if pose == "strike":
        g.rect(23, 15, 25, 16, "K")
    for x in (22, 25):
        g.line(x, 17, x + (x - 23.5) * -.5, 19, "W")                     # little hands, held together
    g.rect(20, 34, 28, 34, "R")                                          # ribbon round the bundle
    g.path([(24, 34), (21, 39), (22, 42)], "R")
    g.path([(24, 34), (27, 39), (26, 42)], "R")
    return _finish(g, 44, 2)


def chained_tome(pose):
    """The rite itself, very pleased to be open."""
    g = _new(pose)
    gape = {"windup": -2, "strike": 6, "hurt": 1, "breathe": 1}.get(pose, 0)
    top = -gape * .7
    # chain ends
    loose = {"windup": [(1, 0), (-1, 4), (1, 8), (4, 12)], "strike": [(-15, 26), (-10, 27), (-5, 26), (0, 27), (4, 26)],
             "breathe": [(1, 6), (3, 9), (4, 13)]}.get(pose, [(0, 5), (2, 9), (5, 12)])
    for i, (x, y) in enumerate(((46, 3), (44, 6), (42, 9), (3, 45), (6, 42), (9, 39), (45, 45), (42, 42), (39, 39))):
        g.oval(x, y, 2.1, 2.1, "A")
        g.dot(x, y, "K")
    g.poly([(4, 9 + top), (23, 13 + top), (44, 9 + top), (44, 37 + gape), (24, 42 + gape), (4, 37 + gape)], "R")
    g.line(4, 37 + gape, 24, 41 + gape, "G")
    g.line(24, 41 + gape, 43, 37 + gape, "G")
    g.poly([(7, 7 + top), (23, 11 + top), (23, 22 + top), (7, 19 + top)], "N")
    g.poly([(25, 11 + top), (42, 7 + top), (42, 19 + top), (25, 22 + top)], "N")
    g.poly([(7, 19 + top), (24, 22 + top), (42, 19 + top), (42, 30 + gape), (24, 34 + gape), (7, 30 + gape)], "K")
    # tongue is a bookmark
    if pose == "strike":
        g.path([(26, 32 + gape), (14, 33 + gape), (4, 38 + gape), (-4, 35 + gape)], "r", 4)
        g.path([(26, 32 + gape), (14, 33 + gape), (4, 38 + gape), (-4, 35 + gape)], "R", 3)
    else:
        g.path([(24, 29 + gape), (18, 32 + gape), (15, 38 + gape), (17, 43 + gape)], "r", 4)
        g.path([(24, 29 + gape), (18, 32 + gape), (15, 38 + gape), (17, 43 + gape)], "R", 3)
    for x in range(8, 40, 4):                                            # torn-page teeth
        sag = 2 - abs(x + 2 - 24) / 9
        g.poly([(x, 19 + top + sag), (x + 5, 19 + top + sag), (x + 2, 25 + top + sag)], "H")
        g.poly([(x, 31 + gape + sag), (x + 5, 31 + gape + sag), (x + 2, 26 + gape + sag)], "H")
    # one eye on each page
    for x in (14, 33):
        if pose == "blink":
            g.line(x - 3, 14 + top, x + 3, 14 + top, "p")
            continue
        g.oval(x, 14 + top, 4.6, 3.6, "K")
        g.oval(x, 14 + top, 3.6, 2.8, "p")
        g.oval(x - 1, 14 + top, 2, 2.2, "P")
        g.rect(x - 1, 13 + top, x - 1, 15 + top, "K")
        g.dot(x - 2, 13 + top, "H")
    angry = pose in ("windup", "strike")
    g.line(9, 9 + top if angry else 10 + top, 18, 12 + top if angry else 9 + top, "I", 2)
    g.line(29, 12 + top if angry else 9 + top, 38, 9 + top if angry else 10 + top, "I", 2)
    g.rect(37, 17 + top, 40, 17 + top, "R")                              # a younger hand in the margin
    g.rect(37, 15 + top, 39, 15 + top, "R")
    for x, y in ((4, 35), (41, 35)):
        g.rect(x, y + gape, x + 3, y + 3 + gape, "G")
    for x, y in loose:
        g.oval(x, y, 2.1, 2.1, "A")
        g.dot(x, y, "K")
    if pose == "strike":
        g.poly([(-18, 23), (-14, 26), (-18, 30)], "A")
    return _finish(g, 47, 2)


def archivist(pose):
    """He tried to write everyone down. Four arms, and still behind on his work."""
    g = _new(pose)
    # elbow and hand for: upper left, lower left, upper right, lower right
    arms = {
        "windup": (((9, 4), (3, -7)), ((5, 22), (1, 13)), ((40, 8), (45, -3)), ((42, 24), (46, 15))),
        "strike": (((4, 14), (-10, 10)), ((4, 26), (-11, 29)), ((38, 8), (30, 0)), ((41, 28), (40, 38))),
        "hurt": (((9, 20), (3, 27)), ((8, 31), (4, 39)), ((39, 18), (45, 25)), ((41, 30), (44, 38))),
        "breathe": (((8, 11), (4, 4)), ((6, 28), (3, 36)), ((41, 11), (44, 4)), ((42, 27), (45, 34))),
    }.get(pose, (((7, 11), (4, 3)), ((6, 27), (3, 35)), ((41, 11), (44, 3)), ((42, 27), (45, 35))))
    for (elbow, hand), root in zip(arms, ((17, 18), (16, 23), (31, 18), (32, 23))):
        g.path([root, elbow, hand], "D", 3)
        g.rect(hand[0], hand[1] - 1, hand[0] + 2, hand[1] + 1, "n")
    g.poly([(18, 15), (30, 15), (35, 28), (38, 47), (10, 47), (13, 28)], "D")
    g.poly([(20, 16), (27, 16), (30, 47), (17, 47)], "N")                # the list, still running
    for i, y in enumerate(range(20, 45, 3)):
        g.rect(20, y, 22 + (i * 5) % 6, y, "I" if y < 33 else "n")
    g.line(12, 46, 37, 46, "G")
    (ax, ay), (bx, by), (cx, cy), (dx, dy) = (a[1] for a in arms)
    g.rect(ax - 4, ay - 5, ax + 3, ay - 1, "N")                          # rubber stamp of a scroll
    g.dots([(ax - 5, ay - 5), (ax - 5, ay - 1), (ax + 4, ay - 5), (ax + 4, ay - 1)], "n")
    g.line(ax - 2, ay - 3, ax + 1, ay - 3, "I")
    if pose == "strike":                                                 # quill, held like a knife
        g.line(bx, by, bx - 8, by + 1, "H", 2)
        g.poly([(bx, by - 1), (bx + 6, by - 4), (bx + 6, by + 1)], "N")
    else:
        g.line(bx, by, bx - 3, by + 9, "H")
        g.poly([(bx, by), (bx + 1, by - 7), (bx + 4, by - 3)], "N")
    g.rect(cx, cy - 7, cx + 5, cy - 1, "G")                              # lantern
    g.rect(cx + 1, cy - 5, cx + 4, cy - 3, "C")
    g.dot(cx + 2, cy - 8, "g")
    g.oval(dx + 1, dy + 4, 2.4, 2.4, "G")                                # key to nothing
    g.dot(dx + 1, dy + 4, "K")
    g.line(dx + 1, dy + 6, dx + 1, dy + 11, "G")
    g.dot(dx + 2, dy + 10, "G")
    t = {"strike": -3, "windup": 1, "hurt": 3}.get(pose, -1)
    x = 24 + t
    g.oval(x, 9, 8, 9, "D")                                              # hood and long mask
    g.poly([(x - 6, 6), (x + 5, 6), (x + 5, 12), (x + 1, 18), (x - 2, 18), (x - 6, 12)], "N")
    g.eyes(x - 5, x + 1, 9, 3, 2)
    g.path([(x - 6, 8), (x - 6, 11), (x - 2, 11), (x - 2, 8), (x - 6, 8)], "G")          # reading glasses
    g.path([(x, 8), (x, 11), (x + 4, 11), (x + 4, 8), (x, 8)], "G")
    g.path([(x + 5, 10), (x + 7, 14), (x + 5, 18)], "G")                 # on a chain
    g.line(x - 4, 12, x - 4, 15, "p")
    g.line(x + 2, 12, x + 2, 15, "p")
    g.rect(x - 2, 15, x, 16 if pose == "strike" else 15, "K")
    return _finish(g, 36, 2)


# ------------------------------------------------------------------ act 3
def court_knight(pose):
    """He carried her four miles, telling jokes. Her ribbon is still tied to his arm."""
    g = _new(pose)
    s = {"strike": -7, "windup": 3}.get(pose, 0)
    sweep = {"strike": 8, "hurt": -5, "breathe": 2}.get(pose, 0)
    g.poly([(16, 15), (7, 42), (43 + sweep, 44), (47 + sweep, 39), (36, 15)], "r")          # cape
    g.line(24, 32, 19 + s, 41, "A", 5)
    g.rect(28, 32, 33, 43, "A")
    g.rect(14 + s, 44, 23 + s, 46, "a")
    g.rect(26, 44, 35, 46, "a")
    # sword
    grip, tip = {"windup": ((38, 10), (47, -9)), "strike": ((1, 22), (-17, 25)), "hurt": ((42, 34), (47, 45))}.get(pose, ((40, 29), (43, 2)))
    back = pose != "strike"

    def sword():
        g.line(36, 18, grip[0], grip[1], "A", 5)
        g.line(*grip, *tip, "H", 3)
        dx, dy = tip[0] - grip[0], tip[1] - grip[1]
        n = max(abs(dx), abs(dy))
        g.line(grip[0] - dy * 5 / n, grip[1] + dx * 5 / n, grip[0] + dy * 5 / n, grip[1] - dx * 5 / n, "G", 2)
        g.line(*grip, grip[0] - dx * 5 / n, grip[1] - dy * 5 / n, "W", 2)
    if back:
        sword()
    g.poly([(13, 15), (35, 15), (33, 33), (15, 33)], "A")
    g.line(24, 16, 24, 32, "a")
    g.core(24, 23, 3)
    g.rect(15, 31, 33, 33, "G")
    g.oval(36, 18, 5, 4, "G")
    t = {"strike": -4, "windup": 1, "hurt": 4}.get(pose, -1)
    # plume, then helmet
    g.poly([(20 + t, 3), (24 + t, -5), (34 + t, -7), (43 + t, -1), (42 + t + sweep * .4, 7), (36 + t, 1), (28 + t, 1), (27 + t, 4)], "R")
    g.line(27 + t, -3, 36 + t, -3, "r")
    g.rect(16 + t, 2, 31 + t, 14, "A")
    g.poly([(14 + t, 3), (18 + t, -2), (30 + t, -1), (31 + t, 4)], "A")  # visor, up: nobody in there
    g.dots([(18 + t, 1), (21 + t, 1), (24 + t, 1)], "K")
    g.rect(16 + t, 5, 28 + t, 12, "K")
    g.eyes(17 + t, 23 + t, 7, 3, 3)
    g.rect(15 + t, 13, 31 + t, 14, "G")
    if not back:
        sword()
    g.rect(37, 21, 40, 22, "S")                        # the ribbon
    g.path([(40, 22), (44, 25), (43, 29)], "S", 2)
    # shield
    x = {"strike": 9, "windup": 3, "hurt": 9}.get(pose, 5)
    y = {"strike": 28, "windup": 22, "hurt": 30}.get(pose, 27)
    g.oval(12, 18, 5, 4, "G")
    g.line(12, 20, x, y, "A", 4)
    g.poly([(x - 7, y - 9), (x + 8, y - 9), (x + 8, y + 3), (x, y + 13), (x - 7, y + 3)], "G")
    g.poly([(x - 5, y - 7), (x + 6, y - 7), (x + 6, y + 2), (x, y + 10), (x - 5, y + 2)], "B")
    g.poly([(x - 3, y + 1), (x - 3, y - 4), (x - 1, y - 2), (x + .5, y - 5), (x + 2, y - 2), (x + 5, y - 4), (x + 5, y + 1)], "G")   # crown
    g.path([(x - 5, y + 3), (x - 2, y + 4), (x - 3, y + 7)], "K")
    return _finish(g, 32, 2)


def mirror_jester(pose):
    """The only one who could make her laugh. Now the mirror does the smiling."""
    g = _new(pose)
    hop = {"windup": 2, "strike": -2}.get(pose, 0)
    # bandy legs, up on his toes
    if pose == "strike":
        g.path([(21, 34), (12, 37), (6, 44)], "R", 4)
        g.path([(28, 34), (35, 38), (42, 37)], "G", 4)
        g.poly([(9, 43), (9, 47), (-2, 47), (-3, 42)], "g")
        g.poly([(43, 35), (47, 35), (49, 44), (44, 41)], "r")
    else:
        g.path([(20, 34), (15, 39), (18, 44)], "R", 4)
        g.path([(28, 34), (33, 39), (30, 44)], "G", 4)
        g.poly([(21, 44), (21, 47), (10, 47), (9, 42), (13, 44)], "g")
        g.poly([(29, 44), (29, 47), (40, 47), (41, 42), (37, 44)], "r")
    g.poly([(15, 19), (24, 19), (24, 37), (12, 37)], "G")
    g.poly([(24, 19), (33, 19), (36, 37), (24, 37)], "R")
    for px, py, ch in ((18, 24, "R"), (17, 31, "R"), (30, 24, "G"), (31, 31, "G")):          # motley
        g.poly([(px, py - 3), (px + 3, py), (px, py + 3), (px - 3, py)], ch)
    for y in (24, 29, 34):
        g.rect(23, y, 25, y + 1, "H")
    for x in range(13, 36, 4):                                           # ruff
        g.poly([(x, 18), (x + 5, 18), (x + 2, 23)], "H")
    # hands: one always reaching out to you
    left, right = {"windup": ((8, 8), (42, 5)), "strike": ((-6, 22), (43, 12)), "hurt": ((8, 33), (42, 32))}.get(pose, ((3, 24), (43, 21)))
    if pose == "breathe":
        left, right = (3, 22), (43, 23)
    g.path([(15, 21), ((left[0] + 15) / 2, 27 if pose != "windup" else 17), left], "R", 3)
    g.path([(32, 21), ((right[0] + 32) / 2, 27 if pose != "windup" else 17), right], "G", 3)
    for hx, hy in (left, right):
        g.oval(hx + 1, hy, 2.6, 2.6, "H")

    def knife(kx, ky, dx, dy):
        g.line(kx, ky, kx + dx, ky + dy, "A", 2)
        g.line(kx, ky, kx - dx * .5, ky - dy * .5, "W", 2)
    if pose == "strike":
        for kx, ky in ((-13, 16), (-14, 23), (-12, 30)):
            knife(kx, ky, -5, 0)
    elif pose == "windup":
        for kx, ky, dx in ((5, 4, -3), (9, 2, 0), (13, 3, 3)):
            knife(kx, ky, dx, -6)
    elif pose != "hurt":                                                 # juggling, always
        f = {"idle": 0, "breathe": 1, "blink": 2}[pose]
        spots = [(2, 14), (6, 5), (42, 11), (38, 3), (3, 9), (44, 6)]
        for i in range(3):
            kx, ky = spots[(i * 2 + f) % 6]
            knife(kx, ky, (4, 0, -4)[(i + f) % 3], (3, -5, -3)[(i + f) % 3])
    t = {"strike": -4, "windup": 2, "hurt": 4}.get(pose, -2)
    y = hop + 1
    b = 3 if pose in ("breathe", "strike") else 0
    x = 24 + t
    g.poly([(x - 6, y + 9), (x - 12, y - 1), (x - 19, y + 2 - b), (x - 20, y + 7 - b), (x - 14, y + 5), (x - 8, y + 14)], "R")   # cap
    g.poly([(x + 6, y + 9), (x + 12, y - 1), (x + 19, y + 2 - b), (x + 20, y + 7 - b), (x + 14, y + 5), (x + 8, y + 14)], "G")
    g.poly([(x - 6, y + 9), (x - 2, y - 7 + b), (x + 5, y - 9 + b), (x + 6, y + 9)], "F")
    for bx, by in ((x - 20, y + 9 - b), (x + 20, y + 9 - b), (x + 5, y - 9 + b)):
        g.oval(bx, by, 1.8, 1.8, "G")
    g.oval(x, y + 11, 8, 8, "G")                                         # mirror face
    g.oval(x, y + 11, 6.6, 6.6, "C")
    g.line(x - 5, y + 9, x - 2, y + 6, "H", 2)
    g.eyes(x - 5, x + 2, y + 9, 3, 2)
    if pose == "strike":
        g.poly([(x - 5, y + 12), (x + 6, y + 12), (x + 3, y + 17), (x - 2, y + 17)], "K")
        g.rect(x - 3, y + 12, x + 3, y + 12, "H")
    elif pose == "hurt":
        g.path([(x - 4, y + 16), (x - 2, y + 14), (x + 2, y + 14), (x + 4, y + 16)], "K")
        g.path([(x + 5, y + 5), (x + 1, y + 9), (x + 3, y + 13)], "K")
    else:
        g.path([(x - 5, y + 12), (x - 3, y + 15), (x + 3, y + 15), (x + 5, y + 12)], "K")
    return _finish(g, 36, 2)


def executioner(pose):
    """He let eleven people go. There are eleven notches in the axe."""
    g = _new(pose)
    g.rect(15, 35, 22, 45, "D")
    g.rect(26, 35, 33, 45, "D")
    g.rect(12, 44, 22, 46, "d")
    g.rect(25, 44, 34, 46, "d")
    # axe: (butt, head)
    butt, head = {"windup": ((36, 16), (46, -5)), "strike": ((10, 24), (-11, 33)), "hurt": ((8, 34), (10, 44))}.get(pose, ((6, 44), (6, 6)))
    behind = pose == "windup"

    def axe():
        g.line(*butt, *head, "W", 2)
        x, y = head
        if pose == "strike":
            g.poly([(x - 3, y - 2), (x + 5, y - 2), (x + 9, y + 9), (x + 1, y + 13), (x - 8, y + 9)], "A")
            g.path([(x - 8, y + 9), (x + 1, y + 13), (x + 9, y + 9)], "H", 2)
            g.poly([(x - 2, y - 2), (x + 4, y - 2), (x + 4, y - 8), (x - 3, y - 7)], "a")
        else:
            d = 1 if pose == "windup" else -1
            g.poly([(x + d, y - 2), (x + d * 11, y - 7), (x + d * 13, y + 2), (x + d * 10, y + 11), (x + d, y + 6)], "A")
            g.path([(x + d * 11, y - 7), (x + d * 13, y + 2), (x + d * 10, y + 11)], "H")
            g.poly([(x - d, y - 1), (x - d * 6, y - 4), (x - d * 6, y + 7), (x - d, y + 5)], "a")
            for i in range(4):
                g.dots([(x + d * 4, y - 1 + i * 2), (x + d * 6, y - 1 + i * 2), (x + d * 8, y - 1 + i * 2)][:3 if i < 3 else 2], "K")
    if behind:
        axe()
    g.poly([(8, 16), (39, 16), (36, 37), (12, 37)], "D")
    g.poly([(14, 16), (33, 16), (29, 30), (24, 34), (19, 30)], "S")
    g.dots([(19, 20), (20, 21), (29, 19), (28, 20), (27, 21)], "s")
    g.core(24, 25, 3)
    g.rect(12, 34, 36, 37, "W")
    g.rect(22, 34, 26, 37, "G")
    g.oval(33, 40, 1.6, 1.6, "G")                                        # cell keys, all of them used
    g.line(33, 41, 33, 44, "G")
    g.line(31, 38, 30, 43, "G")
    lh, rh = {"windup": ((31, 17), (37, 6)), "strike": ((4, 26), (-1, 28)), "hurt": ((7, 31), (38, 32))}.get(pose, ((6, 26), (38, 31)))
    g.path([(37, 18), rh], "S", 6)
    if rh[0] > 30:
        g.rect(rh[0], rh[1] - 1, rh[0] + 5, rh[1] + 1, "W")
    t = {"windup": 2, "strike": -4, "hurt": 3}.get(pose, -1)
    x = 24 + t
    g.poly([(x + 1, -1), (x + 8, 6), (x + 10, 18), (x - 10, 18), (x - 8, 6)], "r")            # hood
    g.poly([(x + 1, -1), (x + 5, -4), (x + 9, 0), (x + 5, 3)], "r")      # floppy point
    g.rect(x - 7, 8, x + 6, 12, "K")
    g.eyes(x - 6, x + 2, 9, 3, 2)
    g.line(x - 7, 7, x - 2, 8 if pose == "strike" else 6, "R")           # sad brow, until he swings
    g.line(x + 1, 8 if pose == "strike" else 6, x + 6, 7, "R")
    for dx in (-4, -1, 2):                                               # mouth sewn shut
        g.line(x + dx, 14, x + dx, 16, "K")
    g.line(x - 5, 15, x + 4, 15, "K")
    if not behind:
        axe()
    g.path([(10, 18), (18, 23), lh] if pose == "windup" else [(10, 18), lh], "S", 6)
    g.rect(lh[0] - 1, lh[1] - 1, lh[0] + 5, lh[1] + 1, "W")
    g.rect(lh[0], lh[1] + 2, lh[0] + 5, lh[1] + 5, "S")
    return _finish(g, 36, 2)


def queen(pose):
    """Ysolde. She holds the light as if it might wake. It is all she kept."""
    g = _new(pose)
    # hair and train float
    f = {"breathe": 2, "windup": -4, "strike": 6, "hurt": 5}.get(pose, 0)
    g.path([(31, 12), (37, 20 - f), (40, 30), (45, 34 - f)], "H", 4)
    g.path([(30, 16), (34, 26), (39, 38 - f)], "H", 3)
    g.poly([(24, 13), (32, 19), (38, 34), (47, 47), (3, 47), (10, 34), (16, 19)], "F")
    g.poly([(24, 18), (28, 30), (31, 47), (17, 47), (20, 30)], "N")
    for i in range(4):
        g.rect(22 - i % 2, 38 + i * 2, 26 + i % 2, 38 + i * 2, "n")
    for i in range(5):                                                   # embroidery, coming undone
        g.line(9 - i // 2 + i, 46 - i * 5, 13 + i, 45 - i * 5, "p")
        g.line(39 + i // 2 - i, 46 - i * 5, 35 - i, 45 - i * 5, "p")
    g.line(4, 46, 46, 46, "G")
    g.poly([(16, 18), (7, 9), (12, 22)], "F")                            # high collar
    g.poly([(32, 18), (41, 9), (36, 22)], "F")
    g.line(8, 10, 14, 18, "P")
    g.line(40, 10, 34, 18, "P")
    if pose == "strike":                                                 # one hand thrown out, one still holding on
        light = (28, 29)
        g.path([(16, 21), (6, 22), (-3, 19)], "F", 4)
        g.poly([(6, 24), (-2, 21), (0, 34)], "F")
        g.rect(-7, 18, -3, 20, "S")
        g.dots([(-8, 17), (-9, 19), (-8, 21), (-9, 16), (-10, 19), (-9, 22)], "S")
        g.path([(32, 21), (36, 28), (31, 32)], "F", 4)
    elif pose == "windup":
        light = (22, 5 - 12)
        g.path([(16, 21), (9, 12), (15, 1)], "F", 4)
        g.path([(32, 21), (38, 12), (30, 1)], "F", 4)
        g.rect(15, -3, 17, 0, "S")
        g.rect(29, -3, 31, 0, "S")
    else:
        light = (23, 30 + (2 if pose == "hurt" else 0))
        g.path([(16, 21), (11, 28), (16, 32)], "F", 4)
        g.path([(31, 21), (36, 28), (30, 32)], "F", 4)
    t = {"strike": -3, "windup": 1, "hurt": -1}.get(pose, -1)
    x = 24 + t
    g.poly([(x - 7, 8), (x + 7, 8), (x + 9, 25), (x + 5, 20), (x - 5, 20), (x - 8, 23)], "H")
    g.oval(x, 13, 5.4, 6.4, "S")
    g.poly([(x - 6, 7), (x + 1, 7), (x - 5, 13)], "H")                   # loose lock
    if pose == "strike" or pose == "windup":
        g.eyes(x - 4, x + 2, 11, 3, 3)
        g.rect(x - 1, 16, x + 1, 18, "K")
    else:                                                                # eyes lowered to the light
        g.line(x - 4, 12, x - 2, 12, "K")
        g.line(x + 2, 12, x + 4, 12, "K")
        g.eyes(x - 4, x + 2, 13, 3, 1)
        g.rect(x - 1, 17, x + 1, 17, "r")
    g.dots([(x - 4, 15), (x + 4, 15), (x + 4, 17), (x - 4, 14), (x + 4, 14)], "P")            # tears
    g.rect(x - 7, 6, x + 7, 8, "G")                                      # broken crown
    for dx, y in ((-7, 1), (-3, 3), (0, -1), (7, 2)):
        g.poly([(x + dx - 1, 7), (x + dx + 1, y), (x + dx + 2, 7)], "G")
        g.dot(x + dx, y + 1, "G")
    g.dot(x, 7, "R")
    g.dots([(x - 4, 7), (x + 4, 7)], "C")
    lx, ly = light
    g.core(lx, ly, 5 if pose == "windup" else 4)
    if pose not in ("strike", "windup"):                                 # cradled in both hands
        g.line(lx - 6, ly + 2, lx - 2, ly + 5, "S", 2)
        g.line(lx + 2, ly + 5, lx + 6, ly + 2, "S", 2)
    if pose == "windup":
        for dx, dy in ((-9, 0), (9, 0), (-6, -6), (7, -5), (0, 9)):
            g.dots([(lx + dx, ly + dy)], "P")
    return _finish(g, 36, 2)


def odile(pose):
    """The Mender, once she stops pretending. Same bun, pen and glasses as in heroes.py, but she
    has stopped stooping, her feet have left the floor, and the notebook has come apart round her."""
    g = _new(pose)
    f = {"breathe": 2, "windup": -4, "strike": 5, "hurt": 4}.get(pose, 0)
    # loose pages, circling
    for x, y in ((3, 12), (44, 8), (46, 27), (1, 31), (40, 40)):
        y += f // 2 if x > 24 else -f // 2
        g.poly([(x - 2, y - 2), (x + 3, y - 3), (x + 4, y + 2), (x - 1, y + 3)], "N")
        g.line(x, y - 1, x + 2, y - 1, "I")
        g.line(x, y + 1, x + 2, y + 1, "I")
    # robe, torn to ribbons where her feet should be
    g.poly([(17, 19), (31, 19), (36, 32), (40, 41 - f // 2), (36, 40), (34, 46), (30, 41), (26, 47),
            (22, 41), (17, 46), (15, 40), (9, 43 + f // 2), (13, 32)], "V")
    g.poly([(19, 22), (27, 22), (28, 40), (24, 43), (20, 40), (17, 38)], "N")       # apron
    for a, b in (((21, 27), (24, 26)), ((20, 30), (23, 32)), ((22, 35), (25, 34)), ((21, 38), (22, 39))):
        g.line(*a, *b, "p")                                              # the rite, soaking through
    g.rect(14, 29, 34, 30, "W")
    g.rect(29, 31, 33, 36, "r")                                          # empty notebook covers
    g.rect(29, 31, 29, 36, "R")
    g.poly([(13, 22), (18, 16), (31, 16), (36, 22), (28, 25), (20, 25)], "V")       # shawl
    g.line(15, 22, 20, 24, "v")
    g.line(28, 24, 34, 22, "v")
    g.rect(22, 21, 25, 23, "G")
    # staff: (foot, head), her crystal now holding the stolen light
    foot, head = {"windup": ((40, 34), (30, -4)), "strike": ((22, 24), (-6, 19)),
                  "hurt": ((14, 44), (6, 14))}.get(pose, ((9, 44), (9, 8)))
    g.line(*foot, *head, "W", 2)
    hx, hy = head
    g.path([(hx - 4, hy + 1), (hx - 6, hy - 4), (hx - 3, hy - 9)], "W", 2)
    g.path([(hx + 5, hy + 1), (hx + 6, hy - 4), (hx + 4, hy - 9)], "W", 2)
    # head
    x = 23 + {"windup": 2, "strike": -4, "hurt": 1}.get(pose, 0)
    g.oval(x + 9, 5, 5, 4.6, "H")                                        # bun, coming down
    g.path([(x + 10, 8), (x + 14, 14 - f), (x + 12, 20)], "H", 2)
    g.path([(x + 7, 12), (x + 11, 18 - f), (x + 8, 23)], "H", 2)
    g.dots([(x + 8, 4), (x + 9, 5), (x + 10, 5), (x + 11, 7)], "A")
    g.line(x + 4, 4, x + 15, 1, "W")                                     # the pen
    g.dots([(x + 15, 0), (x + 16, 1), (x + 16, 0)], "R")
    g.oval(x, 10, 8, 7.4, "H")
    g.rect(x - 7, 8, x + 3, 15, "S")
    g.rect(x + 3, 9, x + 3, 15, "s")
    g.dots([(x - 7, 8), (x - 6, 8), (x + 2, 8), (x + 3, 8), (x - 7, 15), (x + 5, 15), (x + 5, 14)], "H")
    g.rect(x - 9, 9, x - 4, 13, "G")                                     # glasses, full of the light
    g.rect(x - 2, 9, x + 3, 13, "G")
    g.dot(x - 3, 10, "G")
    for ex in (x - 8, x - 1):
        g.rect(ex, 10, ex + 3, 12, "p" if pose == "blink" else "P")
        if pose != "blink":
            g.dots([(ex, 10), (ex + 1, 10)], "H")
    if pose in ("strike", "windup"):
        g.rect(x - 5, 15, x - 2, 17, "K")
    elif pose == "hurt":
        g.dots([(x - 5, 16), (x - 4, 15), (x - 3, 15), (x - 2, 16)], "K")
    else:                                                                # the same kind smile
        g.dots([(x - 6, 15), (x - 5, 16), (x - 4, 16), (x - 3, 16), (x - 2, 15)], "K")
    # arms
    if pose == "windup":
        g.path([(31, 20), (37, 14), (35, 8)], "V", 4)
        g.rect(33, 5, 36, 8, "S")
        g.path([(17, 20), (10, 18), (5, 12)], "V", 4)
        g.rect(3, 9, 6, 12, "S")
    elif pose == "strike":
        g.path([(18, 20), (12, 21), (8, 20)], "V", 4)
        g.rect(4, 20, 8, 23, "S")
        g.path([(31, 20), (38, 25), (42, 22)], "V", 4)
        g.rect(43, 20, 46, 23, "S")
    else:
        sx = 9 if pose != "hurt" else 9
        g.path([(17, 20), (13, 25), (sx + 2, 25)], "V", 4)
        g.rect(sx - 1, 24, sx + 3, 27, "S")
        g.path([(31, 20), (37, 25), (39, 20 + f // 2)], "V", 4)          # the other held out, palm up
        g.rect(39, 16 + f // 2, 43, 18 + f // 2, "S")
    g.core(hx, hy - 5, 4 if pose in ("windup", "strike") else 3)
    return _finish(g, 40, 2)


FOES = {
    "scarecrow": scarecrow, "hound": hound, "bellringer": bellringer, "colossus": colossus,
    "ink_wraith": ink_wraith, "paper_moth": paper_moth, "chained_tome": chained_tome,
    "archivist": archivist, "court_knight": court_knight, "mirror_jester": mirror_jester,
    "executioner": executioner, "queen": queen, "odile": odile,
}
