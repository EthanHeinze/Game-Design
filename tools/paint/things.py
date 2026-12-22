"""Icons and passive items: 96 px paintings with the same ink and light as the figures."""
import math

from ink import INK, Pen, both, curve, light_of, limb, line_of, minus, mix, moved, oval, paint, pixels, poly, rrect, shadow_of, surface, union
from ui import save

GOLD, STEEL, WOOD, PAPER, RED, BLUE = (232, 182, 88), (172, 186, 200), (158, 110, 74), (246, 234, 204), (204, 80, 72), (88, 128, 182)


def flame(p, x, y, k=1.0):
    p.fill(curve([(x - 20 * k, y), (x - 23 * k, y - 20 * k), (x - 11 * k, y - 34 * k), (x - 8 * k, y - 58 * k, 0), (x + 10 * k, y - 40 * k), (x + 13 * k, y - 48 * k, 0), (x + 24 * k, y - 20 * k), (x + 18 * k, y)]), (232, 108, 62), 0.12)
    p.flat(curve([(x - 13 * k, y - 1), (x - 13 * k, y - 18 * k), (x - 2 * k, y - 38 * k, 0), (x + 12 * k, y - 20 * k), (x + 12 * k, y - 1)]), (250, 178, 84)); p.flat(curve([(x - 7 * k, y - 1), (x - 6 * k, y - 13 * k), (x + 1 * k, y - 24 * k, 0), (x + 7 * k, y - 11 * k), (x + 6 * k, y - 1)]), (255, 240, 176))


def spark(p, x, y, r, c):
    p.fill(curve([(x, y - r, 0), (x + r * 0.22, y - r * 0.22), (x + r, y, 0), (x + r * 0.22, y + r * 0.22), (x, y + r, 0), (x - r * 0.22, y + r * 0.22), (x - r, y, 0), (x - r * 0.22, y - r * 0.22)]), c, 0, w=1.6)


# ------------------------------------------------------------------ icons

def bolt(p): p.fill(poly([(56, 8), (22, 52), (44, 54), (34, 88), (74, 40), (51, 39)]), GOLD, 0.12, lit=0.05)


def cards(p):
    p.fill(moved(rrect(34, 14, 40, 58, 6), 0, 0, 1, 14, (54, 43)), mix(PAPER, (200, 170, 140), 0.3), 0.1); q = moved(rrect(20, 20, 42, 60, 6), 0, 0, 1, -6, (41, 50)); p.fill(q, PAPER, 0.08)
    p.fill(moved(rrect(27, 28, 28, 22, 3), 0, 0, 1, -6, (41, 50)), BLUE, 0.15, w=1.8); p.lines([[(29, 60), (54, 57)], [(30, 67), (50, 65)]], (176, 146, 120), 2.4)


def coins(p):
    for x, y in ((34, 66), (62, 66), (48, 42)):
        p.fill(oval(x, y, 19, 17), GOLD, 0.16, lit=0.08); p.c.drawPath(oval(x, y, 11.5, 10), paint(shadow_of(GOLD, 0.8), 255, 2.2))


def crown(p):
    p.fill(curve([(16, 72, 0), (12, 32, 0), (31, 50, 0), (48, 18, 0), (65, 50, 0), (84, 32, 0), (80, 72, 0), (48, 77)]), GOLD, 0.12, lit=0.05); p.lines([[(17, 64), (48, 68), (79, 64)]], line_of(GOLD), 1.8)
    for x, c in ((30, BLUE), (48, RED), (66, BLUE)): p.fill(oval(x, 57, 4.6), c, 0.2, w=1.6)
    for x, y in ((12, 30), (48, 16), (84, 30)): p.fill(oval(x, y, 5), GOLD, 0.25, w=1.8)


def down(p): p.fill(curve([(36, 12, 0), (60, 12, 0), (60, 48, 0), (80, 48, 0), (48, 86, 0), (16, 48, 0), (36, 48, 0)], tension=0.2), (146, 138, 164), 0.14, lit=0.05)


def eye(p):
    e = curve([(8, 50, 0), (28, 28), (48, 22), (68, 28), (88, 50, 0), (68, 70), (48, 76), (28, 70)]); p.fill(e, (255, 250, 236), 0.08); p.inside(e, oval(48, 48, 20), (146, 98, 178)); p.inside(e, oval(48, 53, 14), (188, 140, 214)); p.dot(48, 48, 9.5, (48, 32, 54)); p.dot(41, 41, 5.4, (255, 255, 255)); p.outline(e, INK, 3)
    p.lines([[(22, 28), (16, 20)], [(38, 20), (35, 11)], [(58, 20), (61, 11)], [(74, 28), (80, 20)]], INK, 2.4)


def fire_camp(p):
    p.halo(48, 50, 46, (255, 190, 100), 130); flame(p, 48, 74, 1.05)
    p.fill(limb([(16, 72, 11), (78, 84, 11)]), WOOD); p.fill(limb([(80, 72, 11), (18, 84, 11)]), light_of(WOOD, 0.4)); p.fill(oval(18, 84, 5.6, 6), PAPER, 0.2, w=1.8); p.fill(oval(78, 84, 5.6, 6), PAPER, 0.2, w=1.8)


def flame_icon(p): p.halo(48, 52, 46, (255, 190, 100), 110); flame(p, 48, 84, 1.3)


def heart(p): p.fill(curve([(48, 84, 0), (16, 54), (12, 32), (26, 16), (42, 20), (48, 32, 0), (54, 20), (70, 16), (84, 32), (80, 54)]), (222, 92, 92), 0.13); p.fill(oval(29, 33, 7, 5, -40), (255, 222, 210), 0, line=False)


def scroll(p):
    p.fill(curve([(22, 20, 0), (74, 20, 0), (71, 48), (74, 78, 0), (22, 78, 0), (25, 48)]), PAPER, 0.08)
    for y in (18, 78): p.fill(rrect(14, y - 7, 68, 14, 7), light_of(PAPER, 0.5), 0.2); p.dot(18.5, y, 3, shadow_of(PAPER, 1.5))
    p.lines([[(32, 34), (50, 33), (63, 35)], [(32, 45), (46, 44), (60, 45)], [(32, 56), (52, 55)]], (150, 116, 104), 3)


def shield(p):
    s = curve([(16, 18, 0), (48, 10), (80, 18, 0), (79, 48), (66, 72), (48, 88, 0), (30, 72), (17, 48)]); p.fill(s, BLUE, 0.1); p.inside(s, poly([(48, 0), (96, 0), (96, 96), (48, 96)]), shadow_of(BLUE, 0.5), 110); p.c.drawPath(s, paint(line_of(GOLD), 255, 8)); p.c.drawPath(s, paint(GOLD, 255, 5))
    spark(p, 48, 45, 19, light_of(GOLD, 0.7))


def skull(p):
    s = curve([(14, 42), (24, 16), (48, 9), (72, 16), (82, 42), (74, 60), (66, 64, 0), (65, 82), (48, 86), (31, 82), (30, 64, 0), (22, 60)]); p.fill(s, (244, 236, 218), 0.1); p.fill(oval(33, 44, 10, 11), (84, 60, 100), 0, w=1.6); p.fill(oval(63, 44, 10, 11), (84, 60, 100), 0, w=1.6)
    for x in (33, 63): p.halo(x, 45, 13, (206, 142, 240), 220); p.dot(x, 45, 4, (246, 226, 255))
    p.flat(curve([(48, 54, 0), (53, 63), (43, 63)]), (84, 60, 100)); p.lines([[(40, 73), (40, 84)], [(48, 74), (48, 85)], [(56, 73), (56, 84)]], INK, 2.2)


def _speaker(p): p.fill(curve([(12, 36, 0), (28, 36, 0), (48, 18, 0), (48, 78, 0), (28, 60, 0), (12, 60, 0)], tension=0.2), (120, 86, 70), 0.12)
def sound_on(p): _speaker(p); p.lines([[(58, 38), (63, 48), (58, 58)], [(67, 29), (75, 48), (67, 67)]], (120, 86, 70), 5)
def sound_off(p): _speaker(p); p.lines([[(60, 38), (80, 58)], [(80, 38), (60, 58)]], RED, 5.4)
def star(p): p.fill(curve([(48 + (38 if i % 2 == 0 else 17) * math.sin(i * math.pi / 5), 50 - (38 if i % 2 == 0 else 17) * math.cos(i * math.pi / 5), 0) for i in range(10)], tension=0.2), GOLD, 0.12, lit=0.05)


def sword(p):
    p.fill(curve([(86, 8, 0), (84, 24), (42, 66, 0), (30, 54, 0), (72, 11)], tension=0.25), (222, 232, 236), 0.2); p.line([(78, 17), (40, 56)], (160, 176, 190), 2)
    p.fill(limb([(20, 48, 8), (48, 76, 8)]), GOLD); p.fill(limb([(33, 63, 9), (17, 79, 9)]), WOOD); p.fill(oval(14, 82, 6.6), GOLD, 0.25)


ICONS = {"bolt": bolt, "cards": cards, "coins": coins, "crown": crown, "down": down, "eye": eye, "fire_camp": fire_camp, "flame": flame_icon, "heart": heart,
         "scroll": scroll, "shield": shield, "skull": skull, "sound_on": sound_on, "sound_off": sound_off, "star": star, "sword": sword}


# ------------------------------------------------------------------ items

def bandages(p): p.fill(curve([(58, 56), (84, 70), (90, 84, 0), (72, 82), (50, 74)]), PAPER, 0.12); p.fill(oval(42, 48, 31, 29), PAPER, 0.12); p.c.drawPath(oval(42, 48, 20, 18), paint(shadow_of(PAPER), 255, 2)); p.c.drawPath(oval(42, 48, 9, 8), paint(shadow_of(PAPER), 255, 2)); p.fill(rrect(35, 27, 7, 21, 2), RED, 0, w=1.2); p.fill(rrect(28, 34, 21, 7, 2), RED, 0, w=1.2); p.fill(rrect(35.4, 33, 6, 9, 1), RED, 0, line=False)
def black_candle(p): p.halo(48, 20, 26, (206, 142, 240), 210); p.fill(curve([(48, 6, 0), (55, 20), (48, 30), (41, 20)]), (206, 142, 240), 0, w=1.8); p.dot(48, 23, 3.4, (252, 236, 255)); p.line([(48, 28), (48, 36)], INK, 2.4); p.fill(curve([(33, 38), (48, 34), (63, 38), (62, 78, 0), (34, 78, 0)], tension=0.3), (86, 74, 98), 0.18); p.fill(curve([(33, 40), (40, 38), (41, 56), (36, 60), (32, 50)]), (112, 98, 126), 0.1, w=1.6); p.fill(curve([(20, 78), (76, 78), (68, 88), (28, 88)]), GOLD, 0.2)
def blanket(p):
    b = curve([(14, 34), (46, 24), (82, 30), (86, 52), (82, 74), (48, 80), (14, 74), (10, 54)]); p.fill(b, BLUE, 0.1); p.c.save(); p.c.clipPath(b)
    for x in (28, 50, 70): p.line([(x, 20), (x + 3, 84)], light_of(BLUE, 1.4), 5, 170)
    p.lines([[(8, 48), (48, 42), (90, 46)], [(8, 64), (48, 60), (90, 62)]], light_of(BLUE, 1.4), 5, 130); p.c.restore(); p.outline(b, line_of(BLUE)); p.lines([[(12, 56), (48, 52), (85, 54)]], line_of(BLUE), 2)
def cats_tooth(p): p.line([(12, 12), (32, 28), (48, 32), (64, 28), (84, 12)], WOOD, 4); p.fill(curve([(34, 36, 0), (48, 32), (62, 36, 0), (60, 62), (44, 86, 0), (38, 60)]), (248, 240, 220), 0.2); p.fill(rrect(32, 28, 32, 12, 5), GOLD, 0.2)
def chalk(p): p.lines([[(12, 82), (40, 78), (60, 82), (84, 76)]], (140, 190, 214), 6, 200); q = moved(rrect(16, 36, 62, 22, 8), 0, 0, 1, -34, (48, 48)); p.fill(q, (132, 192, 220), 0.18, lit=0.08); p.fill(oval(73, 30, 8, 11, -34), light_of((132, 192, 220)), 0.1, w=2)
def coffin_nail(p): p.fill(curve([(26, 18, 0), (40, 10, 0), (82, 84, 0), (72, 78)], tension=0.1), STEEL, 0.25); p.fill(moved(rrect(12, 10, 36, 11, 4), 0, 0, 1, -30, (30, 15)), shadow_of(STEEL, 0.5), 0.2); p.dot(52, 50, 3, (176, 112, 84), 180); p.dot(61, 66, 2.4, (176, 112, 84), 180)
def collar(p): p.c.drawPath(oval(48, 38, 30, 24), paint(line_of(RED), 255, 14)); p.c.drawPath(oval(48, 38, 30, 24), paint(RED, 255, 10)); p.c.drawPath(oval(47, 37, 30, 24), paint(light_of(RED), 180, 2)); p.fill(oval(48, 74, 13), GOLD, 0.2, lit=0.1); p.lines([[(43, 71), (53, 71)], [(44, 76), (52, 76)]], line_of(GOLD), 2)
def dancing_shoes(p):
    for dx, dy, c in ((16, -20, shadow_of(RED, 0.4)), (-2, 6, RED)): p.fill(curve([(14 + dx, 44 + dy, 0), (24 + dx, 52 + dy), (40 + dx, 50 + dy), (60 + dx, 62 + dy), (76 + dx, 70 + dy), (72 + dx, 78 + dy, 0), (34 + dx, 76 + dy), (14 + dx, 78 + dy, 0), (18 + dx, 62 + dy)]), c, 0.16); p.fill(oval(38 + dx, 52 + dy, 7, 5), GOLD, 0.2, w=1.8)
def diary(p): p.fill(moved(rrect(20, 18, 54, 66, 5), 0, 0, 1, -7, (48, 50)), (146, 66, 66), 0.1); q = moved(rrect(29, 28, 38, 46, 3), 0, 0, 1, -7, (48, 50)); p.fill(q, PAPER, 0.1, w=2); p.lines([[(35, 42), (59, 39)], [(36, 51), (58, 49)], [(37, 60), (52, 58)]], (150, 116, 104), 2.6); flame(p, 74, 32, 0.46)
def drawing(p):
    p.fill(moved(rrect(16, 12, 62, 74, 3), 0, 0, 1, 5, (48, 48)), (252, 246, 228), 0.08); R, B = (214, 92, 80), (86, 136, 184)
    p.lines([[(48, 40), (47, 62)], [(47, 62), (39, 76)], [(47, 62), (56, 76)], [(30, 50), (48, 47), (66, 48)]], R, 4); p.dot(49, 30, 9, (240, 190, 140)); p.lines([[(28, 56), (27, 68)], [(68, 54), (68, 68)]], B, 4); p.dot(28, 51, 5, (240, 190, 140)); p.dot(68, 49, 5, (240, 190, 140)); p.dot(24, 24, 6, (246, 206, 100))
def feather(p): q = curve([(16, 84, 0), (24, 56), (46, 28), (84, 10, 0), (80, 38), (58, 62), (32, 76)]); p.fill(q, (122, 162, 176), 0.18); p.line([(14, 88), (44, 50), (80, 15)], (248, 244, 226), 3); p.lines([[(52, 60), (46, 52)], [(66, 46), (58, 38)], [(36, 46), (40, 54)]], shadow_of((122, 162, 176)), 2)
def gate_key(p): p.c.drawPath(oval(28, 28, 14), paint(line_of(GOLD), 255, 13)); p.c.drawPath(oval(28, 28, 14), paint(GOLD, 255, 8)); k = union(limb([(38, 38, 9), (80, 80, 9)]), moved(rrect(62, 74, 9, 15, 1), 0, 0, 1, -45, (66, 72)), moved(rrect(74, 84, 9, 13, 1), -2, -4, 1, -45, (76, 82))); p.fill(k, GOLD, 0.12)
def glove(p): p.fill(curve([(28, 78, 0), (26, 50), (16, 36), (22, 30), (32, 40), (32, 18), (40, 16), (43, 34), (46, 12), (54, 12), (55, 34), (60, 16), (67, 18), (66, 38), (74, 28), (79, 33), (70, 56), (66, 78, 0)]), (240, 232, 214), 0.12); p.fill(rrect(24, 72, 46, 14, 4), GOLD, 0.2); p.lines([[(42, 46), (43, 58)], [(51, 45), (51, 58)], [(60, 47), (59, 58)]], (182, 160, 146), 2)
def grave_lantern(p): p.halo(48, 52, 44, (255, 208, 120), 170); p.c.drawPath(curve([(32, 24), (48, 6), (64, 24)], False), paint(INK, 255, 3.4)); p.fill(rrect(28, 28, 40, 48, 7), (255, 226, 146), 0, w=3); flame(p, 48, 70, 0.55); p.fill(rrect(22, 20, 52, 12, 4), (96, 84, 92), 0.2); p.fill(rrect(22, 74, 52, 12, 4), (96, 84, 92), 0.2); p.lines([[(28, 32), (28, 74)], [(68, 32), (68, 74)]], (96, 84, 92), 3.6)
def loaded_dice(p):
    p.fill(moved(rrect(44, 14, 36, 36, 7), 0, 0, 1, 16, (62, 32)), RED, 0.15)
    for x, y in ((56, 24), (68, 40)): p.dot(x, y, 3.6, (255, 248, 230))
    p.fill(moved(rrect(12, 38, 42, 42, 8), 0, 0, 1, -8, (33, 59)), (252, 246, 230), 0.14)
    for x, y in ((23, 51), (43, 49), (33, 59), (24, 70), (45, 68)): p.dot(x, y, 4, (90, 66, 64))
def love_letter(p): p.fill(rrect(10, 24, 76, 52, 5), PAPER, 0.08); p.lines([[(11, 74), (38, 50)], [(85, 74), (58, 50)]], shadow_of(PAPER), 2.4); p.fill(curve([(11, 26, 0), (48, 54, 0), (85, 26, 0)], tension=0.2), light_of(PAPER), 0, w=2.4); p.fill(curve([(48, 68, 0), (37, 55), (41, 47), (48, 52, 0), (55, 47), (59, 55)]), RED, 0.15, w=2)
def lute(p): p.fill(limb([(48, 48, 8), (78, 16, 8)]), shadow_of(WOOD, 0.6)); p.fill(limb([(72, 8, 9), (86, 20, 9)]), shadow_of(WOOD, 0.6)); p.fill(curve([(54, 34), (64, 48), (54, 72), (32, 84), (14, 72), (14, 50), (32, 36)]), (212, 152, 88), 0.14, lit=0.05); p.dot(42, 54, 8, (96, 58, 48)); p.lines([[(24, 70), (76, 15)], [(28, 73), (79, 19)]], PAPER, 1.5); p.line([(17, 60), (24, 63), (22, 70), (30, 74)], INK, 2)
def old_horn(p): p.fill(curve([(82, 18, 0), (90, 52), (70, 78), (40, 78), (16, 58), (10, 38), (16, 34), (30, 50), (46, 56), (54, 48), (56, 26, 0)]), (224, 190, 136), 0.16); p.fill(oval(69, 21, 14, 7, -14), shadow_of((224, 190, 136), 1.3), 0, w=2.4); p.fill(moved(rrect(46, 52, 9, 30, 3), 0, 0, 1, -24, (50, 66)), GOLD, 0.2, w=2); p.fill(oval(13, 35, 5.4), GOLD, 0.2, w=2)
def pocket_anvil(p): p.fill(curve([(6, 28, 0), (32, 24, 0), (86, 24, 0), (84, 40, 0), (60, 48), (58, 62), (70, 78, 0), (26, 78, 0), (38, 62), (36, 48), (22, 42)], tension=0.35), STEEL, 0.13, lit=0.05); p.line([(34, 31), (80, 31)], (240, 246, 248), 2.4, 180)
def pressed_flower(p):
    p.line([(48, 48), (50, 70), (44, 90)], (110, 146, 88), 4); p.fill(oval(61, 74, 11, 5, -34), (134, 170, 100), 0.2, w=2)
    for i in range(9): a = i / 9 * 360; r = math.radians(a); p.fill(oval(48 + math.sin(r) * 20, 36 - math.cos(r) * 20, 7, 12, a), (232, 142, 162), 0.18, w=1.9)
    p.fill(oval(48, 36, 9), GOLD, 0.2, w=2)
def silver_buttons(p):
    for x, y in ((32, 32), (66, 44), (38, 70)):
        p.fill(oval(x, y, 18, 17), STEEL, 0.15, lit=0.1); p.c.drawPath(oval(x, y, 12, 11), paint(shadow_of(STEEL, 0.8), 255, 2))
        for dx, dy in ((-3.4, -3.4), (3.4, -3.4), (-3.4, 3.4), (3.4, 3.4)): p.dot(x + dx, y + dy, 1.8, (84, 88, 110))
def spade(p): p.fill(limb([(78, 14, 8), (44, 50, 8)]), WOOD); p.fill(limb([(68, 8, 7), (86, 24, 7)]), WOOD); p.fill(curve([(36, 40, 0), (56, 58, 0), (44, 76), (14, 86, 0), (20, 54)]), STEEL, 0.16, lit=0.08); p.dot(24, 74, 6, (134, 96, 72), 190)
def spectacles(p):
    p.line([(8, 40), (18, 46)], GOLD, 5); p.line([(88, 40), (78, 46)], GOLD, 5); p.line([(42, 46), (48, 42), (54, 46)], line_of(GOLD), 6); p.line([(42, 46), (48, 42), (54, 46)], GOLD, 3.4)
    for x in (30, 66): p.dot(x, 52, 15, (206, 236, 234), 210); p.c.drawPath(oval(x, 52, 15), paint(line_of(GOLD), 255, 7)); p.c.drawPath(oval(x, 52, 15), paint(GOLD, 255, 4)); p.line([(x - 7, 50), (x, 43)], (255, 255, 255), 3)
def treats(p):
    for x, d in ((34, -1), (50, 1), (60, 1)): p.c.drawPath(curve([(x, 34), (x + d * 5, 24), (x, 16), (x + d * 6, 8)], False), paint(line_of((226, 132, 130)), 255, 8)); p.c.drawPath(curve([(x, 34), (x + d * 5, 24), (x, 16), (x + d * 6, 8)], False), paint((226, 132, 130), 255, 5))
    p.fill(curve([(28, 30, 0), (68, 30, 0), (64, 42), (82, 62), (76, 86), (48, 89), (20, 86), (14, 62), (32, 42)]), (178, 132, 92), 0.14); p.fill(rrect(28, 38, 40, 8, 4), RED, 0.2, w=2)
def tuning_fork(p):
    for w, c in ((14, line_of(STEEL)), (9, STEEL)): p.c.drawPath(curve([(28, 10), (28, 40), (48, 56), (68, 40), (68, 10)], False), paint(c, 255, w)); p.c.drawPath(curve([(48, 56), (48, 86)], False), paint(c, 255, w))
    p.line([(26, 14), (26, 38)], (244, 250, 250), 2.4); p.lines([[(14, 14), (11, 24), (14, 34)], [(82, 14), (85, 24), (82, 34)]], GOLD, 3)
def whetstone(p): p.fill(curve([(10, 62, 0), (58, 34, 0), (86, 46, 0), (84, 58, 0), (38, 86, 0), (12, 74, 0)], tension=0.15), (142, 140, 156), 0.1); p.fill(curve([(10, 62, 0), (58, 34, 0), (86, 46, 0), (38, 74, 0)], tension=0.1), (182, 180, 190), 0, w=2); spark(p, 72, 20, 13, GOLD); spark(p, 48, 16, 7, GOLD); p.lines([[(34, 60), (56, 47)], [(44, 63), (62, 52)]], (142, 140, 156), 2)
def whistle(p): p.line([(26, 36), (14, 20), (30, 8), (50, 12)], RED, 4); p.fill(curve([(40, 34, 0), (88, 30, 0), (88, 48, 0), (62, 50), (56, 70), (38, 80), (20, 70), (16, 52), (26, 38)], tension=0.4), STEEL, 0.14, lit=0.06); p.dot(37, 58, 8.5, (84, 88, 110)); p.dot(39, 60, 4, (214, 160, 100)); p.fill(rrect(54, 30, 12, 8, 1), (84, 88, 110), 0, line=False)


ITEMS = [bandages, black_candle, blanket, cats_tooth, chalk, coffin_nail, collar, dancing_shoes, diary, drawing, feather, gate_key, glove, grave_lantern, loaded_dice, love_letter, lute,
         old_horn, pocket_anvil, pressed_flower, silver_buttons, spade, spectacles, treats, tuning_fork, whetstone, whistle]


def build(_):
    for folder, items in (("icons", ICONS.items()), ("items", [(f.__name__, f) for f in ITEMS])):
        for name, draw in items:
            s = surface(192, 192); s.getCanvas().scale(2, 2); draw(Pen(s.getCanvas(), 2.6))
            from PIL import Image
            save(Image.fromarray(pixels(s)).resize((128, 128), Image.LANCZOS), folder, f"{name}.png")
    return f"things: {len(ICONS)} icons, {len(ITEMS)} items"
