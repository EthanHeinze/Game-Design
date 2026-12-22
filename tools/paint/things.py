"""Icons and passive items, cut from painted sheets of nine."""
from PIL import Image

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


def build(_):
    for folder, sets in (("icons", ICONS), ("items", ITEMS)):
        for sheet, names in sets.items():
            for i, name in enumerate(names):
                save(cut(sheet, i, name), folder, f"{name}.png")
    return "icons and items"
