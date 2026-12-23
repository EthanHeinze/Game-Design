"""assets/cards/<card>.webp: a picture for every card, cut from sheets of nine in pictures/cards/."""
import os

import numpy as np
from PIL import Image

from cutout import PICTURES
from rig import ROOT

SIZE = (396, 234)  # three times the window on the card
# Left to right, then top to bottom.
SHEETS = {
    53: "strike twin_cut heavy_blow find_the_gap follow_through hamstring reckless_lunge flurry last_word",
    54: "shield_wall bash challenge shield_slam brace oath_strike shattering_blow rally_cry hold_the_line",
    55: "mend insight staff_crack shelter purify gentle_light circle_of_care kindle second_dawn",
    56: "hex_bolt wither evil_eye kindling flashpoint passing_curse blood_price ashfall forgotten",
    57: "rune_tap overcharge temper forge_spark inscribe hammer_fall runic_dome edge_rune sharpen",
    58: "opening_note soft_verse call_and_answer marching_song sour_note small_names bawdy_ballad everyone_sings encore",
    59: "riposte lunge en_garde measured_step disarm answer_in_kind quick_words perfect_form thousand_cuts",
    60: "sic_em feed stay_close growl fetch thick_fur pack_hunt best_friend off_the_leash",
    61: "dig shallow_grave last_rites headstone cold_earth exhume procession every_grave nobody_forgotten",
    62: "echo_scarecrow echo_straw_storm echo_patched_coat echo_hound echo_wait_by_the_gate echo_moon_howl echo_bellringer echo_wedding_bells echo_alarm_bell",
    63: "echo_colossus echo_giants_fist echo_four_hundred_names echo_ink_wraith echo_blot_out echo_last_letter echo_paper_moth echo_paper_cuts echo_love_letter",
    64: "echo_chained_tome echo_hungry_book echo_loose_chains echo_archivist echo_overdue echo_quiet_please echo_court_knight echo_knights_charge echo_four_miles",
    65: "echo_mirror_jester echo_juggling_knives echo_better_joke echo_executioner echo_eleven_let_go echo_sharpened_axe from_shadow intercept ward",
}
# Cards that show only part of their scene: the middle of it, and how much of its width.
CLOSER = {
    "shield_wall": (0.42, 0.45, 0.80),  # just Bram and the shield
    "rally_cry": (0.42, 0.38, 0.76),  # the shield is the wrong shape lower down
    "hold_the_line": (0.56, 0.46, 0.72), "marching_song": (0.52, 0.42, 0.72), "lunge": (0.50, 0.45, 0.96),
    "circle_of_care": (0.50, 0.45, 0.88), "cold_earth": (0.50, 0.42, 0.80), "echo_four_miles": (0.55, 0.48, 0.78),
    "heavy_blow": (0.52, 0.40, 0.88), "bawdy_ballad": (0.46, 0.36, 0.80), "shield_slam": (0.48, 0.52, 0.92),
}


def _bands(white):
    """Where the scenes are along one side: the three longest runs that aren't white gap."""
    edges = np.flatnonzero(np.diff(np.concatenate([[True], white, [True]]).astype(int)))
    runs = sorted(zip(edges[::2], edges[1::2]), key=lambda r: r[0] - r[1])[:3]
    return sorted(runs)


def build(sheet):
    im = Image.open(os.path.join(PICTURES, "cards", f"{sheet}.webp")).convert("RGB")
    white = np.asarray(im).min(axis=2) > 236
    columns, rows = _bands(white.mean(axis=0) > 0.97), _bands(white.mean(axis=1) > 0.97)
    names = SHEETS[int(sheet)].split()
    folder = os.path.join(ROOT, "cards")
    os.makedirs(folder, exist_ok=True)
    for i, name in enumerate(names):
        (x0, x1), (y0, y1) = columns[i % 3], rows[i // 3]
        x0, x1, y0, y1 = x0 + 5, x1 - 5, y0 + 5, y1 - 5  # inside the soft edge of the painting
        w, h = x1 - x0, y1 - y0
        x, y, wide = CLOSER.get(name, (0.5, 0.0, 1.0))
        cw = min(w * wide, h * SIZE[0] / SIZE[1])
        ch = cw * SIZE[1] / SIZE[0]
        left = np.clip(x * w - cw / 2, 0, w - cw)
        top = np.clip(y * h - ch / 2, 0, h - ch) if name in CLOSER else (h - ch) * 0.3
        box = (x0 + left, y0 + top, x0 + left + cw, y0 + top + ch)
        im.resize(SIZE, Image.LANCZOS, box=box).save(os.path.join(folder, f"{name}.webp"), quality=92, method=6)
    return f"cards {sheet}: {[b - a for a, b in columns]} x {[b - a for a, b in rows]}"
