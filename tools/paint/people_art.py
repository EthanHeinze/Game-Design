"""assets/people/<person>.webp, everyone who was Hollowed, awake at home, and assets/people/faces/<person>.webp,
the same picture closer up. Cut from the sheets of nine in pictures/people/."""
import os

import numpy as np
from PIL import Image

from card_art import _bands
from cutout import PICTURES
from rig import ROOT

SCENE = (480, 308)
FACE = 176
# Left to right, then top to bottom, with where the face is: across, down, and how much of the scene's height
# to show around it. "asleep" is anybody who is home but not awake, and "away" is anybody still on the road.
SHEETS = {
    66: {"tom": (0.47, 0.34, 0.66), "peter": (0.45, 0.33, 0.52), "will": (0.52, 0.32, 0.56),
         "nell": (0.45, 0.32, 0.60), "bess": (0.44, 0.36, 0.60), "nipper": (0.57, 0.58, 0.62),
         "duke": (0.49, 0.50, 0.74), "captain": (0.63, 0.43, 0.62), "grandfather": (0.58, 0.32, 0.62)},
    67: {"alice": (0.44, 0.37, 0.62), "hugh": (0.47, 0.32, 0.56), "martha": (0.51, 0.36, 0.62),
         "walter": (0.50, 0.33, 0.62), "simon": (0.44, 0.31, 0.58), "clara": (0.53, 0.32, 0.60),
         "arthur": (0.49, 0.31, 0.60), "edith": (0.46, 0.38, 0.72), "leonard": (0.60, 0.28, 0.56)},
    68: {"lucy": (0.49, 0.37, 0.62), "ned": (0.36, 0.36, 0.62), "ruth": (0.59, 0.36, 0.62),
         "henry": (0.46, 0.37, 0.66), "roland": (0.63, 0.29, 0.56), "philip": (0.47, 0.29, 0.52),
         "edmund": (0.51, 0.31, 0.62), "harriet": (0.44, 0.24, 0.44), "asleep": (0.41, 0.52, 0.66)},
    69: {"oliver": (0.49, 0.34, 0.66), "kate": (0.52, 0.29, 0.56), "rosalind": (0.53, 0.33, 0.66),
         "felix": (0.48, 0.29, 0.56), "martin": (0.51, 0.33, 0.64), "joseph": (0.57, 0.34, 0.62),
         "stephen": (0.44, 0.29, 0.60), "george": (0.67, 0.33, 0.56), "away": (0.42, 0.52, 0.80)},
}


def build(sheet):
    im = Image.open(os.path.join(PICTURES, "people", f"{sheet}.webp")).convert("RGB")
    white = np.asarray(im).min(axis=2) > 236
    columns, rows = _bands(white.mean(axis=0) > 0.97), _bands(white.mean(axis=1) > 0.97)
    folder = os.path.join(ROOT, "people")
    os.makedirs(os.path.join(folder, "faces"), exist_ok=True)
    for i, (name, (x, y, tall)) in enumerate(SHEETS[int(sheet)].items()):
        (x0, x1), (y0, y1) = columns[i % 3], rows[i // 3]
        x0, x1, y0, y1 = x0 + 5, x1 - 5, y0 + 5, y1 - 5  # inside the soft edge of the painting
        w, h = x1 - x0, y1 - y0
        cw = min(w, h * SCENE[0] / SCENE[1])
        ch = cw * SCENE[1] / SCENE[0]
        left, top = x0 + (w - cw) / 2, y0 + (h - ch) * 0.3
        im.resize(SCENE, Image.LANCZOS, box=(left, top, left + cw, top + ch)).save(
            os.path.join(folder, f"{name}.webp"), quality=92, method=6)
        side = h * tall
        left = x0 + np.clip(x * w - side / 2, 0, w - side)
        top = y0 + np.clip(y * h - side / 2, 0, h - side)
        im.resize((FACE, FACE), Image.LANCZOS, box=(left, top, left + side, top + side)).save(
            os.path.join(folder, "faces", f"{name}.webp"), quality=92, method=6)
    return f"people {sheet}: {[b - a for a, b in columns]} x {[b - a for a, b in rows]}"
