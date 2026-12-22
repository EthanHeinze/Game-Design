"""Icons, drawn here with the same ink and light as the figures, and passive items, cut from painted sheets."""
import math

from PIL import Image

import sheets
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

# Cut from the three painted sheets, in the order they are on them.
ITEMS = {
    "items_a": ["blanket", "gate_key", "whistle", "feather", "loaded_dice", "whetstone", "spectacles", "bandages", "pressed_flower"],
    "items_b": ["diary", "cats_tooth", "black_candle", "drawing", "pocket_anvil", "chalk", "lute", "tuning_fork", "dancing_shoes"],
    "items_c": ["glove", "love_letter", "silver_buttons", "collar", "treats", "old_horn", "spade", "coffin_nail", "grave_lantern"],
}
HOLLOW = ["cats_tooth", "collar", "gate_key", "grave_lantern", "old_horn", "whistle"]  # seen through
ITEM_SIZE = 256


def item(sheet, i):
    hollow = 120 if ITEMS[sheet][i] in HOLLOW else 0
    cut = sheets.trimmed(sheets.off_paper(sheets.cell(sheets.rgb(sheet), i % 3, i // 3), hollow=hollow))
    side = max(cut.shape[:2])
    im = Image.new("RGBa", (side, side))
    im.paste(Image.fromarray(cut).convert("RGBa"), ((side - cut.shape[1]) // 2, (side - cut.shape[0]) // 2))
    return im.resize((ITEM_SIZE, ITEM_SIZE), Image.LANCZOS).convert("RGBA")


def build(_):
    for name, draw in ICONS.items():
        s = surface(192, 192); s.getCanvas().scale(2, 2); draw(Pen(s.getCanvas(), 2.6))
        save(Image.fromarray(pixels(s)).resize((128, 128), Image.LANCZOS), "icons", f"{name}.png")
    for sheet, names in ITEMS.items():
        for i, name in enumerate(names):
            save(item(sheet, i), "items", f"{name}.png")
    return f"things: {len(ICONS)} icons, {sum(map(len, ITEMS.values()))} items"
