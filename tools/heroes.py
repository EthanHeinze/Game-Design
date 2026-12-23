"""The party, drawn on a 32x32 box, facing right towards the enemy.

Every member has the same set of poses (see HERO_POSES), so the game can play them the same way.
Who each person is should show in how they stand: see docs/ART.md.
"""
from pixelgrid import Grid

HERO_POSES = ["idle", "breathe", "blink", "windup", "strike", "hurt", "cast", "down"]
SHUT = ("blink", "hurt", "down", "cast")


def _new(pose):
    return Grid(32, 14, 12, pose)


def _finish(g, waist, lean=2):
    g.shade()
    if g.pose == "breathe":
        g.sink(waist)
    elif g.pose == "windup":
        g.sink(waist)
        g.lean(-lean)
    elif g.pose == "strike":
        g.lean(lean + 1)
    elif g.pose == "hurt":
        g.lean(-lean - 2)
    elif g.pose == "down":
        g.topple()
    return g.rows()


def _eyes(g, x0, x1, y, h=2):
    if g.pose in SHUT:
        g.dots([(x0, y + h - 1), (x0 - 1, y + h - 1), (x1, y + h - 1), (x1 + 1, y + h - 1)], "K")
    else:
        g.rect(x0, y, x0, y + h - 1, "K")
        g.rect(x1, y, x1, y + h - 1, "K")


def _step(g):
    """How far the front foot is ahead, by pose."""
    return {"windup": -1, "strike": 4}.get(g.pose, 0)


def warden(pose):
    """Bram. Old, broad and tired. Moustache out of the visor, plume long since broken."""
    g = _new(pose)
    s = _step(g)
    # sword arm, behind him
    if pose == "windup":
        g.line(5, 11, -3, 3, "H", 2)
        g.line(3, 13, 7, 10, "G")
        g.line(10, 18, 5, 13, "A", 3)
    elif pose == "strike":
        g.line(9, 18, 4, 21, "A", 3)
        g.line(2, 22, -6, 17, "H", 2)
        g.line(2, 20, 4, 24, "G")
    elif pose == "cast":
        g.line(8, 15, 5, 8, "A", 3)
        g.line(6, 6, 6, -5, "H", 2)
        g.line(4, 7, 9, 7, "G")
    else:
        g.line(9, 18, 5, 22, "A", 3)
        g.line(5, 25, 1, 30, "H", 2)
        g.line(3, 23, 8, 26, "G")
    g.poly([(9, 15), (13, 15), (12, 29), (5, 30), (6, 22)], "b")        # cloak
    g.rect(10, 25, 14, 28, "a")
    g.rect(17 + s, 25, 21 + s, 28, "A")
    if s > 1:
        g.rect(16, 24, 20, 26, "A")
    g.rect(9, 29, 14, 30, "D")
    g.rect(17 + s, 29, 23 + s, 30, "D")
    g.oval(15.5, 20.5, 7.5, 6, "A")                                     # barrel chest
    g.rect(12, 16, 20, 26, "B")
    g.rect(12, 16, 12, 26, "b")
    g.rect(9, 23, 22, 24, "W")
    g.rect(15, 23, 17, 24, "G")
    g.oval(9.5, 17, 3, 2.6, "A")
    # broken plume
    g.path([(14, 2), (10, 0), (7, 2), (7, 5)], "G", 2)
    g.dot(5, 7, "g")
    g.oval(15.5, 8.5, 7, 6.8, "A")                                      # helmet, visor pushed up
    g.rect(11, 3, 12, 5, "H")
    g.poly([(12, 4), (22, 2), (25, 6), (13, 8)], "a")
    g.line(14, 5, 23, 3, "A")
    g.dots([(17, 5), (20, 5)], "K")
    g.rect(13, 8, 22, 14, "S")
    g.rect(13, 8, 13, 13, "s")
    g.rect(14, 8, 17, 8, "H")                                           # eyebrows
    g.rect(19, 8, 22, 8, "H")
    if pose in ("windup", "strike"):
        g.dots([(17, 9), (19, 9)], "H")
    _eyes(g, 16, 20, 9 if pose not in ("windup", "strike") else 10)
    g.rect(18, 10, 19, 11, "s")
    g.rect(13, 12, 22, 13, "H")                                         # moustache
    g.dots([(12, 14), (13, 14), (14, 14), (21, 14), (22, 14), (23, 14), (12, 15), (23, 15)], "H")
    g.rect(16, 14, 19, 14, "K" if pose in ("strike", "hurt") else "s")
    # the shield: an oak, for the family that isn't there to see it
    x, y = {"windup": (18, 19), "strike": (30, 17), "cast": (26, 16), "hurt": (24, 21), "down": (23, 19)}.get(pose, (24, 20))
    g.line(20, 18, x - 1, y, "A", 3)
    g.poly([(x - 5, y - 6), (x + 6, y - 6), (x + 6, y + 3), (x + 1, y + 9), (x, y + 9), (x - 5, y + 3)], "G")
    g.poly([(x - 4, y - 5), (x + 5, y - 5), (x + 5, y + 2), (x + 1, y + 7), (x, y + 7), (x - 4, y + 2)], "B")
    g.oval(x + .5, y - 1.5, 2.6, 2, "G")
    g.rect(x, y, x + 1, y + 4, "G")
    g.line(x - 4, y + 1, x - 2, y + 3, "b")                             # old dents
    g.dots([(x + 4, y - 4), (x + 3, y - 3)], "H")
    return _finish(g, 25, 2)


def striker(pose):
    """Kestrel. Never still, always about to say something. Hood like a hawk's beak."""
    g = _new(pose)
    s = _step(g) + (1 if pose == "strike" else 0)
    # scarf streaming behind
    tail = {"breathe": [(9, 15), (5, 14), (2, 16), (0, 15)], "strike": [(9, 15), (3, 13), (-3, 14), (-9, 12)],
            "windup": [(9, 15), (6, 18), (3, 22), (2, 25)], "hurt": [(12, 15), (17, 11), (23, 10), (27, 7)],
            "down": [(9, 15), (6, 18), (5, 22)]}.get(pose, [(9, 15), (5, 15), (2, 14), (1, 17)])
    g.path(tail, "G", 2)
    g.dot(tail[-1][0], tail[-1][1] + 2, "g")
    # back knife
    if pose == "windup":
        g.line(10, 18, 4, 14, "R", 2)
        g.line(2, 12, -3, 7, "H", 2)
    elif pose == "strike":
        g.line(10, 18, 5, 22, "R", 2)
        g.line(3, 23, -3, 25, "H", 2)
    elif pose == "cast":
        g.line(10, 18, 7, 21, "R", 2)
    else:
        g.line(10, 18, 6, 22, "R", 2)
        g.line(5, 24, 0, 27, "H", 2)
    # crouched legs
    g.path([(12, 23), (9, 26), (10, 28)], "D", 3)
    g.path([(17, 23), (20 + s, 25), (19 + s, 28)], "D", 3)
    g.rect(8, 29, 13, 30, "W")
    g.rect(18 + s, 29, 23 + s, 30, "W")
    g.poly([(10, 15), (20, 15), (20, 25), (18, 26), (15, 24), (11, 27), (9, 25)], "R")
    g.line(10, 17, 19, 23, "W")                                          # bandolier
    g.dots([(12, 18), (15, 20), (18, 22)], "H")
    g.rect(10, 22, 20, 23, "D")
    g.dot(16, 22, "G")
    # hood and beak
    g.oval(14, 8.5, 7.2, 6.8, "R")
    g.poly([(8, 7), (4, 3), (14, 2)], "R")
    g.poly([(16, 2), (22, 3), (27, 7), (20, 7)], "R")
    g.dots([(23, 5), (24, 6), (25, 7)], "r")
    g.path([(6, 5), (4, 3), (3, 1)], "G")                              # one stolen feather
    g.dots([(2, 2), (2, 1)], "H")
    g.rect(13, 7, 21, 13, "S")
    g.rect(12, 6, 20, 6, "r")
    g.rect(12, 7, 12, 13, "r")
    g.line(13, 8, 13, 12, "s")
    g.dots([(13, 7), (14, 7), (15, 7), (14, 8)], "W")                    # fringe
    _eyes(g, 16, 20, 8)
    if pose not in SHUT:
        g.dots([(15, 7), (16, 7)], "w")
        g.dots([(19, 6), (20, 6), (21, 6)], "w")                         # one eyebrow always up
    g.dot(18, 10, "s")
    if pose in ("hurt", "down"):
        g.rect(16, 12, 19, 12, "K")
    elif pose == "strike":
        g.rect(16, 11, 20, 12, "K")
        g.rect(17, 11, 19, 11, "H")
    else:
        g.dots([(16, 11), (17, 12), (18, 12), (19, 12), (20, 11), (21, 10)], "K")  # smirk
    g.dots([(14, 10), (15, 11)], "R")                                    # scar
    g.rect(10, 14, 20, 15, "G")
    g.rect(11, 15, 20, 15, "g")
    # front knife
    if pose == "windup":
        g.line(18, 17, 14, 20, "R", 3)
        g.rect(12, 20, 13, 21, "S")
        g.line(11, 19, 6, 17, "H", 2)
    elif pose == "strike":
        g.line(19, 17, 26, 17, "R", 3)
        g.rect(28, 17, 29, 19, "S")
        g.line(30, 15, 30, 21, "G")
        g.line(31, 17, 40, 16, "H", 2)
    elif pose == "cast":                                                 # testing the edge with a thumb
        g.line(18, 17, 23, 16, "R", 3)
        g.rect(24, 14, 25, 16, "S")
        g.line(25, 12, 28, 3, "H", 2)
        g.line(23, 12, 28, 14, "G")
    else:
        g.line(18, 17, 22, 20, "R", 3)
        g.rect(23, 20, 25, 22, "S")
        g.line(25, 19, 27, 21, "G")
        g.line(27, 18, 31, 12, "H", 2)
    return _finish(g, 23, 3)


def mender(pose):
    """Odile. Bent, clever and guilty. Round glasses, an untidy bun, a pen she forgot in it."""
    g = _new(pose)
    # crystal staff: (foot, head)
    foot, head = {"windup": ((14, 23), (2, -2)), "strike": ((15, 21), (36, 15)), "cast": ((25, 27), (25, -4)),
                  "hurt": ((26, 30), (21, 3)), "down": ((26, 30), (26, 9))}.get(pose, ((25, 30), (25, 7)))
    behind = pose == "windup"

    def staff():
        g.line(*foot, *head, "W", 2)
        hx, hy = head
        g.path([(hx - 2, hy + 1), (hx - 3, hy - 3), (hx, hy - 5)], "W", 1)
        g.path([(hx + 3, hy + 1), (hx + 4, hy - 3), (hx + 2, hy - 5)], "W", 1)
        g.poly([(hx + .5, hy - 6), (hx + 3.5, hy - 2), (hx + .5, hy + 2), (hx - 2.5, hy - 2)], "C")
        g.dots([(hx, hy - 3), (hx, hy - 2)], "H")
        if pose == "cast":
            g.dots([(hx - 6, hy - 2), (hx + 7, hy - 2), (hx - 4, hy - 6), (hx + 5, hy - 6), (hx, hy - 8), (hx - 5, hy + 2), (hx + 6, hy + 2)], "H")
    if behind:
        staff()
    g.poly([(10, 15), (19, 15), (22, 22), (24, 31), (4, 31), (6, 22)], "V")      # robe
    g.poly([(14, 17), (19, 17), (20, 31), (13, 31)], "N")                # apron
    g.rect(8, 22, 21, 23, "W")
    g.rect(9, 24, 12, 27, "r")                                           # the notebook on her belt
    g.rect(10, 24, 10, 27, "R")
    g.dots([(12, 25), (12, 26)], "N")
    g.dots([(15, 27), (16, 26), (17, 27), (18, 29), (15, 30)], "n")
    g.line(5, 29, 23, 29, "v")
    g.poly([(8, 17), (11, 13), (20, 13), (22, 17), (17, 19), (12, 19)], "V")     # shawl
    g.line(9, 17, 13, 19, "v")
    g.line(17, 19, 21, 17, "v")
    g.rect(14, 17, 16, 18, "G")
    # head, held a little forward
    g.oval(9.5, 5, 4, 3.8, "H")                                          # bun
    g.dots([(8, 5), (9, 6), (10, 6), (6, 2), (5, 7)], "A")
    g.line(5, 3, 13, 5, "W")                                             # pen
    g.dots([(4, 2), (3, 1), (4, 1)], "R")
    g.oval(15.5, 9, 6.5, 6, "H")
    g.rect(13, 7, 21, 13, "S")
    g.rect(13, 8, 13, 13, "s")
    g.dots([(13, 7), (14, 7), (20, 7), (21, 7), (22, 11), (22, 12), (11, 14)], "H")
    g.rect(14, 8, 17, 11, "G")                                           # glasses
    g.rect(19, 8, 22, 11, "G")
    g.dot(18, 9, "G")
    lens = "C" if pose in ("strike", "windup") else "H"
    g.rect(15, 9, 16, 10, lens)
    g.rect(20, 9, 21, 10, lens)
    if pose in SHUT:
        g.rect(15, 10, 16, 10, "K")
        g.rect(20, 10, 21, 10, "K")
        g.rect(15, 9, 16, 9, "S")
        g.rect(20, 9, 21, 9, "S")
    else:
        g.dots([(16, 10), (21, 10), (16, 9), (21, 9)], "K")
    g.dots([(18, 11), (15, 12), (21, 12)], "s")
    if pose == "strike":
        g.rect(17, 12, 19, 13, "K")
    elif pose in ("hurt", "down"):
        g.dots([(17, 13), (18, 12), (19, 13)], "K")
    else:
        g.dots([(17, 12), (18, 13), (19, 13), (20, 12)], "K" if pose == "cast" else "s")
    if not behind:
        staff()
    # hands
    if pose == "windup":
        g.line(11, 17, 8, 13, "V", 3)
        g.rect(8, 9, 10, 11, "S")
    elif pose == "strike":
        g.line(16, 18, 22, 18, "V", 3)
        g.rect(23, 17, 25, 19, "S")
    elif pose == "cast":
        g.line(19, 17, 23, 13, "V", 3)
        g.rect(24, 11, 26, 13, "S")
        g.line(9, 17, 4, 12, "V", 3)
        g.rect(3, 9, 5, 11, "S")
    else:
        g.line(18, 18, 22, 19, "V", 3)
        g.rect(24, 18, 26, 20, "S")
    return _finish(g, 22, 2)


def hexer(pose):
    """Vesper. Furious, singed, and enjoying it. The hat has a face's worth of attitude."""
    g = _new(pose)
    flick = pose in ("breathe", "blink")

    def flame(x, y, r):
        g.oval(x, y, r, r * 1.2, "R")
        g.poly([(x - r, y), (x + r + .5, y), (x + (1 if flick else -1), y - r * 2.4)], "R")
        g.oval(x, y + r * .3, r * .65, r * .8, "G")
        g.dot(x, y + r * .4, "H")
    # diary, always slightly on fire
    bx, by = {"windup": (1, 20), "cast": (3, 13), "hurt": (1, 22)}.get(pose, (3, 20))
    g.line(10, 17, bx + 3, by, "F", 3)
    g.poly([(9, 15), (20, 15), (22, 23), (25, 31), (21, 29), (18, 31), (14, 29), (10, 31), (7, 29), (4, 31), (7, 23)], "F")
    g.line(12, 24, 10, 29, "f")
    g.line(18, 23, 20, 29, "f")
    g.rect(8, 21, 21, 22, "D")
    g.rect(14, 21, 16, 22, "G")
    g.dots([(9, 24), (19, 27), (6, 29)], "R")                            # ember holes
    flame(bx, by - 5, 2)
    g.rect(bx - 3, by - 3, bx + 3, by + 4, "r")
    g.rect(bx - 2, by - 3, bx + 2, by + 3, "N")
    g.dots([(bx - 1, by), (bx, by), (bx + 1, by), (bx - 1, by + 2), (bx, by + 2)], "K")
    g.dots([(bx - 2, by - 3), (bx, by - 3), (bx + 1, by - 2)], "G")
    # wild hair
    g.poly([(8, 7), (22, 7), (25, 13), (22, 13), (23, 18), (19, 15), (11, 15), (7, 20), (7, 15), (3, 16)], "O")
    g.rect(12, 8, 21, 14, "S")
    g.rect(12, 9, 12, 14, "s")
    g.dots([(12, 8), (13, 8), (14, 8), (13, 9), (18, 8)], "O")
    _eyes(g, 15, 20, 10)
    if pose not in ("hurt", "down"):
        g.dots([(14, 9), (15, 9), (16, 10), (21, 9), (20, 9), (19, 10)], "K")      # that look
    g.dots([(14, 11), (14, 12)], "P")                                   # smudged eye paint
    g.dots([(21, 11), (21, 12)], "P")
    g.dot(18, 11, "s")
    if pose == "strike":
        g.rect(16, 13, 20, 14, "K")
        g.rect(16, 13, 20, 13, "H")
    elif pose in ("hurt", "down"):
        g.rect(16, 13, 19, 13, "K")
    else:
        g.dots([(16, 13), (17, 13), (18, 13), (19, 13), (20, 12)], "K")  # sneer
        g.dot(19, 14, "H")
    # crooked hat
    g.poly([(3, 7), (12, 5), (23, 5), (29, 8), (22, 8), (12, 8)], "F")
    g.poly([(10, 6), (11, 3), (8, 3), (2, 5), (0, 3), (6, 0), (14, 0), (19, 2), (22, 6)], "F")
    g.line(11, 4, 21, 4, "G", 2)
    g.rect(16, 3, 18, 6, "H")
    g.rect(17, 4, 17, 5, "K")
    g.line(8, 2, 13, 2, "f")
    g.dots([(1, 5), (1, 6), (0, 6), (2, 6), (1, 7)], "G")               # bell on the tip
    # match hand
    hx, hy = {"windup": (26, 21), "strike": (31, 16), "cast": (26, 5), "hurt": (22, 21), "down": (24, 20)}.get(pose, (26, 15))
    g.line(19, 17, hx - 3, hy + 1, "F", 3)
    g.rect(hx - 1, hy, hx + 1, hy + 2, "S")
    if pose == "strike":
        g.dots([(hx + 2, hy), (hx + 3, hy - 1), (hx + 2, hy + 2), (hx + 3, hy + 3), (hx + 2, hy + 1), (hx + 3, hy + 1)], "S")
        flame(hx + 8, hy + 1, 3)
    elif pose not in ("down", "hurt"):
        g.line(hx, hy - 1, hx, hy - 4, "W")
        flame(hx, hy - 6, 3 if pose in ("windup", "cast") else 1.6)
    return _finish(g, 22, 2)


def runesmith(pose):
    """Toma. A big man with a gentle face, somebody's dad. His children's names are on the hammer."""
    g = _new(pose)
    s = _step(g)
    grip, hd = {"windup": ((9, 14), (0, 1)), "strike": ((24, 20), (35, 23)), "cast": ((25, 14), (25, 2)),
                "hurt": ((24, 20), (27, 27)), "down": ((25, 22), (25, 12))}.get(pose, ((25, 18), (25, 27)))

    def hammer():
        dx, dy = hd[0] - grip[0], hd[1] - grip[1]
        g.line(grip[0] - dx * .4, grip[1] - dy * .4, *hd, "W", 2)
        x, y = hd
        if abs(dx) > abs(dy):
            g.rect(x - 2, y - 6, x + 4, y + 5, "A")
            g.rect(x - 2, y - 6, x + 4, y - 5, "a")
            g.rect(x, y - 3, x + 1, y + 2, "C")
            g.dot(x + 2, y - 1, "C")
        else:
            g.rect(x - 5, y - 4, x + 6, y + 2, "A")
            g.rect(x - 5, y - 4, x - 4, y + 2, "a")
            g.rect(x - 2, y - 1, x + 3, y, "C")
            g.dots([(x - 1, y - 2), (x + 2, y + 1)], "C")
            g.line(x - 3, y - 4, x + 5, y - 4, "H")
    if pose == "windup":
        hammer()
    g.rect(10, 26, 14, 28, "D")
    g.rect(17 + s, 26, 21 + s, 28, "D")
    g.rect(9, 29, 14, 30, "w")
    g.rect(17 + s, 29, 23 + s, 30, "w")
    g.oval(15.5, 21, 8, 6.5, "Y")                                        # big round shirt
    g.poly([(11, 17), (21, 17), (23, 23), (21, 28), (11, 28), (10, 23)], "W")
    g.line(11, 14, 13, 18, "w")
    g.rect(14, 22, 19, 25, "w")                                          # pocket, with a child's drawing in it
    g.rect(15, 20, 18, 22, "N")
    g.dots([(16, 21), (17, 21)], "R")
    g.dots([(8, 25), (9, 26)], "y")
    # back arm
    if pose == "cast":
        g.line(8, 17, 4, 11, "S", 3)
        g.rect(3, 7, 6, 10, "S")
    elif pose != "windup":
        g.line(8, 18, 6, 23, "S", 3)
        g.rect(5, 24, 8, 26, "D")
    # head: bald, goggles up, beard for two
    g.oval(15.5, 7.5, 6, 6, "S")
    g.dots([(12, 3), (13, 2), (14, 2)], "H")
    g.rect(9, 7, 10, 10, "O")
    g.poly([(9, 10), (23, 10), (24, 15), (20, 20), (16, 22), (12, 20), (8, 15)], "O")
    g.dots([(12, 16), (14, 18), (17, 17), (19, 15), (16, 20)], "o")
    g.line(9, 5, 22, 4, "D")
    for x in (13, 18):
        g.rect(x, 2, x + 4, 5, "G")
        g.rect(x + 1, 3, x + 3, 4, "C")
        g.dot(x + 1, 3, "H")
    g.rect(13, 7, 21, 10, "S")
    if pose in ("windup", "strike"):
        g.dots([(14, 7), (15, 7), (16, 8), (19, 8), (20, 7), (21, 7)], "o")
    else:
        g.dots([(14, 6), (15, 6), (16, 6), (19, 6), (20, 6), (21, 6)], "o")
    _eyes(g, 15, 20, 8)
    g.rect(17, 9, 19, 11, "s")
    g.dot(18, 9, "S")
    g.dots([(13, 10), (22, 10)], "R")                                    # rosy cheeks
    if pose == "strike":
        g.rect(15, 13, 20, 14, "K")
        g.rect(16, 13, 19, 13, "H")
    elif pose in ("hurt", "down"):
        g.rect(16, 13, 19, 13, "K")
    else:
        g.dots([(15, 12), (16, 13), (17, 13), (18, 13), (19, 13), (20, 12)], "K")
    if pose != "windup":
        hammer()
    # hammer arm
    if pose == "windup":
        g.line(20, 17, 14, 13, "S", 3)
        g.rect(9, 12, 13, 15, "D")
    else:
        g.line(21, 18, grip[0] - 2, grip[1] - 1, "S", 3)
        g.rect(grip[0] - 1, grip[1] - 1, grip[0] + 2, grip[1] + 2, "D")
    return _finish(g, 26, 2)


def bard(pose):
    """Linnet. Small, loud and hoarse, in a coat with too many ribbons. The lute has a crack in it."""
    g = _new(pose)
    s = _step(g)
    sway = {"breathe": 1, "strike": -3, "windup": 2, "cast": -2}.get(pose, 0)
    for i, ch in enumerate("GCR"):                                       # ribbons off one shoulder
        g.path([(9, 15), (5, 18 + i * 2 + sway), (1 - i % 2, 23 + i * 2)], ch)
    g.line(12, 25, 11, 29, "N", 2)
    g.line(18 + s * .5, 25, 19 + s, 29, "N", 2)
    g.rect(10, 29, 14, 30, "r")
    g.rect(18 + s, 29, 22 + s, 30, "r")
    g.poly([(10, 15), (20, 15), (23, 27), (18, 25), (15, 28), (11, 25), (6, 27)], "E")
    g.line(15, 16, 15, 24, "G")
    g.dots([(12, 22), (19, 23), (9, 25)], "N")
    g.oval(15, 8.5, 6.8, 6.4, "O")                                       # round cloud of curls
    for x, y in ((8, 7), (9, 12), (12, 2), (17, 2), (21, 4), (8, 4)):
        g.oval(x, y, 2.2, 2.2, "O")
    g.rect(13, 7, 21, 13, "S")
    g.dots([(13, 7), (14, 7), (17, 7), (21, 7)], "O")
    g.rect(13, 8, 13, 13, "s")
    _eyes(g, 16, 20, 8)
    g.dots([(15, 11), (21, 11)], "E")
    if pose in ("strike", "cast", "windup"):                             # mid-note
        g.rect(17, 11, 19, 13, "K")
        g.dot(18, 13, "R")
    elif pose in ("hurt", "down"):
        g.rect(17, 12, 19, 12, "K")
    else:
        g.dots([(16, 11), (17, 12), (18, 12), (19, 11)], "K")
    g.poly([(8, 4), (20, 0), (23, 4), (12, 5)], "E")                     # beret and quill
    g.path([(11, 2), (7, -2), (5, -5)], "C", 1)
    g.dots([(6, -3), (5, -4)], "H")
    # lute: body, neck
    bx, by, nx, ny = {"windup": (9, 16, -1, 7), "strike": (24, 18, 36, 12), "cast": (17, 20, 28, 10),
                      "hurt": (18, 22, 26, 27), "down": (17, 20, 27, 14)}.get(pose, (17, 21, 27, 13))
    g.line(bx, by, nx, ny, "W", 2)
    g.dots([(nx + 1, ny - 1), (nx + 2, ny + 1), (nx, ny - 2)], "G")
    g.oval(bx, by, 4.6, 4, "Y")
    g.oval(bx + 1, by, 1.4, 1.4, "K")
    g.path([(bx - 4, by - 1), (bx - 2, by), (bx - 3, by + 2)], "w")
    g.line(11, 17, bx - 2, by + 1, "E", 2)
    g.rect(bx - 1, by + 1, bx, by + 2, "S")
    g.line(19, 17, (bx + nx) / 2, (by + ny) / 2, "E", 2)
    g.rect((bx + nx) / 2, (by + ny) / 2, (bx + nx) / 2 + 2, (by + ny) / 2 + 1, "S")
    if pose in ("strike", "cast"):
        for x, y in ((nx + 1, ny - 7), (nx - 6, ny - 9)):
            g.line(x, y, x, y + 4, "H")
            g.rect(x - 2, y + 4, x, y + 5, "H")
            g.dot(x + 1, y + 1, "H")
    return _finish(g, 24, 2)


def duelist(pose):
    """Ansel. Perfect coat, perfect posture, no idea who he's waiting for. The other glove is missing."""
    g = _new(pose)
    s = _step(g)
    f = {"strike": -4, "windup": 2, "breathe": 1}.get(pose, 0)
    g.poly([(9, 15), (13, 15), (12, 24), (6, 29), (3 + f, 28), (6, 22)], "I")     # coat tails
    g.rect(11, 24, 14, 28, "N")
    g.poly([(16, 24), (19, 24), (20 + s, 28), (17 + s, 28)], "N")
    g.rect(10, 27, 14, 30, "D")
    g.rect(17 + s, 27, 22 + s, 30, "D")
    g.poly([(10, 14), (20, 14), (20, 25), (10, 25)], "A")
    g.rect(14, 14, 17, 21, "H")                                          # shirt front and cravat
    g.dots([(15, 15), (16, 15), (15, 17), (16, 17), (14, 16), (17, 16)], "N")
    g.line(10, 15, 10, 24, "I")
    g.line(20, 15, 20, 24, "I")
    g.dots([(12, 17), (12, 20), (12, 23), (19, 17), (19, 20), (19, 23)], "G")
    g.rect(10, 24, 20, 25, "R")
    g.line(8, 12, 21, 13, "I", 2)                                        # collar, turned up
    g.oval(15, 7, 5.6, 6.2, "K")
    g.rect(12, 5, 20, 12, "S")
    g.rect(12, 7, 12, 12, "s")
    g.poly([(9, 7), (10, 1), (17, -1), (22, 3), (16, 5), (12, 5), (12, 9)], "K")
    g.path([(9, 8), (6, 11), (5, 15)], "K", 2)                           # tail of hair, ribboned
    g.rect(7, 9, 8, 11, "R")
    g.line(12, 1, 17, 1, "u")
    _eyes(g, 15, 19, 7)
    g.dots([(14, 5), (15, 5), (19, 5), (20, 5)], "K")
    g.dot(17, 9, "s")
    g.dots([(15, 10), (16, 10), (18, 10), (19, 10), (14, 11), (20, 11)], "K")     # thin moustache
    if pose in ("hurt", "down", "strike"):
        g.rect(16, 12, 18, 12, "K")
    # free hand behind his back, or flung out
    if pose in ("strike", "cast"):
        g.path([(10, 16), (4, 13), (0, 8)], "A", 3)
        g.rect(-1, 5, 1, 7, "S")
    elif pose == "windup":
        g.path([(10, 16), (5, 17), (3, 12)], "A", 3)
        g.rect(2, 9, 4, 11, "S")
    else:
        g.path([(10, 16), (6, 19), (9, 22)], "A", 3)
    # rapier
    h, t = {"windup": ((15, 18), (4, 3)), "strike": ((29, 16), (43, 15)), "cast": ((24, 14), (24, -5)),
            "hurt": ((23, 22), (32, 29)), "down": ((23, 22), (30, 12))}.get(pose, ((24, 19), (33, 7)))
    g.line(19, 16, h[0] - 2, h[1], "A", 3)
    g.line(*h, *t, "H")
    g.rect(h[0] - 1, h[1] - 1, h[0] + 1, h[1] + 1, "W")                  # the one glove
    g.dots([(h[0] - 2, h[1] - 2), (h[0] + 2, h[1] - 2), (h[0] + 2, h[1] + 2), (h[0] - 2, h[1] + 2), (h[0] + 2, h[1])], "G")
    return _finish(g, 25, 2)


def keeper(pose):
    """Hob, and Biscuit, who is in charge. He looks lost; she never does."""
    g = _new(pose)
    # Hob, behind
    g.rect(6, 25, 8, 29, "D")
    g.rect(11, 25, 13, 29, "D")
    g.rect(5, 29, 9, 30, "w")
    g.rect(11, 29, 15, 30, "w")
    g.poly([(5, 13), (14, 13), (17, 26), (2, 26)], "L")
    g.line(9, 14, 9, 25, "l")
    g.dots([(5, 21), (13, 23), (6, 17)], "l")
    g.rect(4, 13, 15, 15, "R")                                           # scarf, knitted by someone
    g.dots([(5, 14), (8, 14), (11, 14), (14, 14)], "N")
    g.oval(10, 7.5, 5.2, 5.8, "S")
    g.poly([(3, 6), (17, 5), (15, 2), (11, -2), (6, -1), (4, 2)], "L")
    g.line(2, 6, 18, 5, "l", 1)
    g.dots([(5, 1), (4, -1), (3, -3)], "M")                              # leaf in the hat
    g.poly([(6, 10), (15, 10), (14, 15), (10, 17), (6, 14)], "N")        # white whiskers
    _eyes(g, 10, 14, 7)
    g.dots([(12, 9), (13, 9)], "s")
    if pose in ("strike", "cast"):
        g.rect(11, 11, 13, 12, "K")
    if pose in ("strike", "windup"):                                     # pointing the way
        up = pose == "windup"
        g.path([(13, 17), (18, 14 if up else 17), (22, 8 if up else 15)], "L", 3)
        g.rect(23, 6 if up else 14, 25, 8 if up else 16, "S")
    elif pose == "cast":
        g.path([(13, 17), (17, 12), (18, 6)], "L", 3)
        g.rect(18, 3, 20, 5, "S")
        g.path([(4, 17), (0, 12), (0, 7)], "L", 3)
        g.rect(-1, 4, 1, 6, "S")
    else:
        g.path([(13, 17), (16, 20), (18, 22)], "L", 3)
        g.rect(18, 22, 20, 23, "S")
    # Biscuit, in front
    bx, by = {"windup": (18, 25), "strike": (31, 20), "cast": (22, 23), "hurt": (20, 26)}.get(pose, (22, 25))
    for dx in (-5, -2, 3, 6):
        kick = 3 if pose == "strike" and dx > 0 else 0
        g.line(bx + dx, by + 2, bx + dx + kick, min(by + 5, 30), "K", 2)
    g.oval(bx, by, 8, 4.6, "T")
    g.oval(bx, by + 2.5, 7, 2.5, "u")
    g.path([(bx - 8, by - 1), (bx - 11, by - (3 if pose == "breathe" else 1))], "T", 2)
    hx, hy = bx + 7, by - 2
    g.poly([(hx - 4, hy - 4), (hx + 2, hy - 4), (hx + 7, hy + 1), (hx + 6, hy + 3), (hx - 3, hy + 4)], "H")
    g.line(hx - 3, hy - 1, hx + 5, hy + 1, "K", 2)                       # badger stripe
    g.dots([(hx - 3, hy - 5), (hx - 2, hy - 5)], "K")
    g.dot(hx + 7, hy + 1, "K")
    if pose not in SHUT:
        g.dot(hx + 1, hy, "H")
    if pose in ("strike", "windup"):
        g.rect(hx + 2, hy + 3, hx + 6, hy + 5, "K")
        g.dots([(hx + 3, hy + 3), (hx + 6, hy + 3), (hx + 4, hy + 5)], "H")
    g.line(hx - 4, hy - 3, hx - 4, hy + 4, "R")                          # collar
    g.dot(hx - 4, hy + 5, "G")
    return _finish(g, 24, 1)


def sexton(pose):
    """Morrow. Tall, muddy and unhurried. The lantern on her hip is for other people."""
    g = _new(pose)
    s = _step(g)
    g.rect(11, 25, 14, 28, "D")
    g.rect(16 + s, 25, 19 + s, 28, "D")
    g.rect(10, 28, 15, 30, "w")
    g.rect(16 + s, 28, 22 + s, 30, "w")
    g.poly([(10, 13), (20, 13), (23, 27), (19, 26), (15, 28), (11, 26), (6, 28), (8, 19)], "O")   # long coat
    g.poly([(14, 14), (18, 14), (19, 25), (13, 25)], "D")
    g.dots([(8, 26), (10, 25), (21, 25), (20, 23)], "w")                 # mud
    g.rect(9, 20, 21, 21, "K")
    g.rect(15, 20, 16, 21, "G")
    g.line(8, 21, 7, 23, "K")                                            # lantern
    g.rect(5, 23, 9, 27, "K")
    g.rect(6, 24, 8, 26, "Y" if pose == "blink" else "G")
    g.dot(7, 25, "H")
    g.poly([(8, 14), (11, 11), (20, 11), (22, 14), (15, 17)], "Y")       # straw-coloured shawl
    g.line(10, 14, 15, 16, "y")
    g.poly([(9, 5), (13, 4), (12, 14), (8, 19), (6, 18), (9, 12)], "T")  # one long grey plait
    g.dots([(8, 14), (7, 16), (9, 12)], "t")
    g.oval(15.5, 7, 5.4, 6, "W")
    g.rect(12, 5, 20, 12, "W")
    g.rect(12, 6, 12, 12, "w")
    _eyes(g, 15, 19, 7)
    g.dots([(14, 6), (15, 5), (16, 5), (18, 5), (19, 5), (20, 6)], "t")
    g.dots([(17, 9), (17, 10)], "w")
    if pose in ("hurt", "down"):
        g.rect(16, 11, 18, 11, "K")
    elif pose == "strike":
        g.rect(15, 11, 19, 12, "K")
        g.rect(16, 11, 18, 11, "H")
    else:
        g.rect(15, 11, 19, 11, "K")
    g.poly([(4, 4), (27, 4), (24, 2), (7, 2)], "D")                      # wide flat hat
    g.poly([(10, 2), (21, 2), (20, -4), (11, -4)], "D")
    g.rect(10, 0, 21, 1, "R")
    # spade: (handle end, blade)
    a, b = {"windup": ((16, 22), (0, 2)), "strike": ((16, 15), (34, 21)), "cast": ((26, 28), (26, 0)),
            "hurt": ((20, 14), (29, 28)), "down": ((25, 6), (25, 27))}.get(pose, ((26, 4), (26, 25)))
    g.line(*a, *b, "Y", 2)
    dx, dy = b[0] - a[0], b[1] - a[1]
    n = max((dx * dx + dy * dy) ** .5, 1)
    ux, uy = dx / n, dy / n
    p = lambda u, v: (b[0] + ux * u - uy * v, b[1] + uy * u + ux * v)
    g.poly([p(-2, -4), p(-2, 4), p(4, 4), p(7, 0), p(4, -4)], "A")
    g.line(*p(-1, -2), *p(4, -2), "H")
    for t in ((.3, .6) if pose != "cast" else (.45, .7)):
        hx, hy = a[0] + dx * t, a[1] + dy * t
        g.line(19 if t > .4 else 13, 16, hx, hy, "O", 3)
        g.rect(hx - 1, hy - 1, hx + 1, hy + 1, "W")
    return _finish(g, 25, 2)


HEROES = {"warden": warden, "striker": striker, "mender": mender, "hexer": hexer, "runesmith": runesmith,
          "bard": bard, "duelist": duelist, "keeper": keeper, "sexton": sexton}
