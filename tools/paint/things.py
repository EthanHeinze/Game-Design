"""Icons and passive items, cut from painted sheets of nine."""
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

import sheets
from ui import save

# In the order they are on the sheets, along each row in turn.
ICONS = {
    "icons_a": ["sword", "skull", "scroll", "fire_camp", "coins", "crown", "shield", "heart", "flame"],
    "icons_b": ["bolt", "star", "eye", "cards", "down", "coin", "sound_on", "sound_off", "boot"],
}
ITEMS = {
    "items_a": ["blanket", "gate_key", "whistle", "feather", "loaded_dice", "whetstone", "spectacles", "bandages", "pressed_flower"],
    "items_b": ["diary", "cats_tooth", "black_candle", "drawing", "pocket_anvil", "chalk", "lute", "tuning_fork", "dancing_shoes"],
    "items_c": ["glove", "love_letter", "silver_buttons", "collar", "treats", "old_horn", "spade", "coffin_nail", "grave_lantern"],
}
HOLLOW = ["cats_tooth", "collar", "gate_key", "grave_lantern", "old_horn", "whistle", "skull", "crown", "sound_on", "sound_off"]  # seen through
SIZE = 256


def cut(sheet, i, name):
    a = sheets.trimmed(sheets.off_paper(sheets.cell(sheets.rgb(sheet), i % 3, i // 3), hollow=120 if name in HOLLOW else 0))
    side = max(a.shape[:2])
    im = Image.new("RGBa", (side, side))
    im.paste(Image.fromarray(a).convert("RGBa"), ((side - a.shape[1]) // 2, (side - a.shape[0]) // 2))
    return im.resize((SIZE, SIZE), Image.LANCZOS).convert("RGBA")


def gear():
    """The settings cog, in the same gold and ink as the coin and the star."""
    big = SIZE * 4
    def wheel(tooth, root, hole, shift=0):
        im = Image.new("L", (big, big))
        d = ImageDraw.Draw(im)
        c = big / 2
        points = []
        for i in range(8):
            for at, r in ((-0.30, root), (-0.19, tooth), (0.19, tooth), (0.30, root)):
                a = (i + at) * np.pi / 4 + np.pi / 8
                points.append((c + shift + np.cos(a) * r * big, c + shift + np.sin(a) * r * big))
        d.polygon(points, fill=255)
        for r, fill in ((root, 255), (hole, 0)):
            d.ellipse([c + shift - r * big, c + shift - r * big, c + shift + r * big, c + shift + r * big], fill=fill)
        soft = im.filter(ImageFilter.GaussianBlur(big * 0.008))
        return soft.point(lambda v: 255 if v > 127 else 0)
    out = Image.new("RGBA", (big, big))
    out.paste((92, 50, 24, 255), (0, 0), wheel(0.485, 0.375, 0.125))
    face = wheel(0.462, 0.352, 0.150)
    out.paste((203, 134, 38, 255), (0, 0), face)
    out.paste((240, 182, 62, 255), (0, 0), ImageChops.multiply(face, ImageChops.offset(face, -int(big * 0.018), -int(big * 0.018))))
    ring = Image.new("L", (big, big))
    d = ImageDraw.Draw(ring)
    c = big / 2
    for r, fill in ((0.285, 255), (0.268, 0)):
        d.ellipse([c - r * big, c - r * big, c + r * big, c + r * big], fill=fill)
    out.paste((160, 96, 30, 255), (0, 0), ring)
    # Light from the upper left.
    yy, xx = np.mgrid[0:big, 0:big] / big
    glow = Image.fromarray((np.clip(0.9 - (xx + yy), 0, 1) * 235).astype(np.uint8))
    out.paste((255, 226, 130, 255), (0, 0), ImageChops.multiply(face, glow))
    return out.resize((SIZE, SIZE), Image.LANCZOS)


def build(_):
    save(gear(), "icons", "gear.png")
    for folder, sets in (("icons", ICONS), ("items", ITEMS)):
        for sheet, names in sets.items():
            for i, name in enumerate(names):
                save(cut(sheet, i, name), folder, f"{name}.png")
    return "icons and items"
