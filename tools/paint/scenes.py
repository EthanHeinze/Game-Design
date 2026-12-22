"""Painted places, from the pictures in pictures/places.

Each becomes two files in assets/scenes. <name>.webp is the picture with some more ground added below it,
because in a fight the view tips down until the ground reaches the fighters' feet. <name>_map.png tells
picture.gdshader what everything in it is:

  red    how near it is, so that near things slide further when the view moves
  green  how much the wind moves it
  blue   the middle is neither; brighter is water, darker is sky

Outlines are in thousandths of the picture's width and height, from the top left, and may be rough.
"""
import os

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

from rig import ROOT

PICTURES = os.path.join(os.path.dirname(__file__), "pictures", "places")
W, H, MORE = 1920, 1080, 285  # the game shows 1280x720 of it
MAP = 4  # how much smaller the map is

# horizon: where the ground starts to come nearer. sky: its lower edge. near: (how near, outline).
SCENES = {
    "valley": {"horizon": 500, "sky": [(0, 0), (1000, 0), (1000, 380), (780, 440), (560, 440), (340, 440), (0, 460)],
               "near": [(0.75, [(0, 0), (420, 0), (420, 100), (380, 340), (130, 420), (170, 700), (0, 720)]), (0.45, [(830, 290), (1000, 270), (1000, 720), (840, 660)])],
               "wind": [(1.0, [(0, 0), (430, 0), (430, 160), (390, 350), (240, 370), (130, 300), (0, 420)]), (0.6, [(830, 270), (1000, 270), (1000, 700), (840, 640), (720, 720), (730, 640)]), (0.8, [(0, 780), (300, 860), (260, 1000), (0, 1000)]), (0.8, [(620, 900), (760, 800), (1000, 780), (1000, 1000), (600, 1000)])]},
    "fields": {"horizon": 480, "sky": [(0, 0), (1000, 0), (1000, 360), (700, 390), (330, 380), (0, 400)],
               "near": [(0.75, [(0, 0), (490, 0), (490, 130), (380, 300), (150, 360), (180, 690), (0, 720)])],
               "wind": [(1.0, [(0, 0), (500, 0), (490, 170), (380, 310), (230, 250), (140, 320), (100, 200), (0, 260)]), (0.5, [(480, 580), (700, 500), (1000, 500), (1000, 640), (700, 620)]), (0.8, [(0, 780), (170, 860), (230, 1000), (0, 1000)]), (0.8, [(760, 920), (850, 780), (1000, 760), (1000, 1000), (780, 1000)])]},
    "archive": {"horizon": 600, "near": [(0.6, [(0, 0), (215, 0), (220, 700), (0, 760)]), (0.6, [(870, 0), (1000, 0), (1000, 790), (870, 710)]), (0.25, [(320, 100), (445, 200), (445, 640), (320, 660)]), (0.25, [(785, 100), (870, 60), (870, 660), (785, 640)])],
                "wind": [(0.4, [(130, 0), (215, 0), (210, 220), (140, 240)]), (0.4, [(860, 0), (1000, 0), (980, 200), (870, 230)])],
                "water": [[(230, 640), (440, 590), (790, 590), (860, 700), (680, 685), (480, 680), (230, 690)], [(0, 850), (120, 870), (420, 880), (640, 920), (670, 850), (1000, 850), (1000, 1000), (0, 1000)]]},
    "crown": {"horizon": 660, "sky": [(235, 0), (825, 0), (825, 330), (700, 370), (540, 380), (240, 360)],
              "near": [(0.7, [(0, 0), (240, 0), (240, 180), (150, 200), (165, 880), (0, 1000)]), (0.7, [(820, 0), (1000, 0), (1000, 1000), (840, 870)]), (0.32, [(160, 520), (850, 520), (850, 690), (160, 690)])],
              "wind": [(0.6, [(0, 0), (130, 0), (240, 130), (230, 230), (130, 250), (60, 400), (0, 700)]), (0.6, [(790, 110), (840, 60), (1000, 0), (1000, 600), (950, 420), (930, 120), (820, 240)]), (0.7, [(0, 780), (130, 860), (240, 880), (220, 1000), (0, 1000)])]},
    "rite": {"horizon": 660, "sky": [(235, 0), (825, 0), (825, 330), (700, 350), (540, 370), (240, 340)],
             "near": [(0.7, [(0, 0), (240, 0), (240, 180), (150, 200), (165, 880), (0, 1000)]), (0.7, [(820, 0), (1000, 0), (1000, 1000), (840, 870)]), (0.32, [(160, 520), (850, 520), (850, 690), (160, 690)])],
             "wind": [(0.6, [(0, 0), (130, 0), (240, 130), (230, 230), (130, 250), (60, 400), (0, 700)]), (0.6, [(790, 110), (840, 60), (1000, 0), (1000, 600), (950, 420), (930, 120), (820, 240)]), (0.7, [(0, 780), (130, 860), (240, 880), (220, 1000), (0, 1000)])]},
    "camp": {"horizon": 620, "near": [(0.7, [(0, 0), (430, 0), (400, 100), (160, 220), (140, 600), (210, 760), (0, 800)]), (0.7, [(560, 0), (1000, 0), (1000, 800), (820, 760), (890, 500), (860, 200)]), (0.35, [(140, 150), (440, 260), (440, 560), (140, 640)])],
             "wind": [(0.8, [(0, 0), (430, 0), (420, 110), (250, 170), (160, 160), (0, 200)]), (0.8, [(550, 0), (1000, 0), (1000, 220), (860, 170), (590, 130)]), (0.6, [(0, 860), (200, 880), (220, 1000), (0, 1000)]), (0.6, [(780, 900), (1000, 820), (1000, 1000), (780, 1000)]), (0.5, [(130, 640), (270, 600), (260, 740), (130, 720)]), (0.5, [(780, 620), (900, 620), (880, 780), (780, 730)])]},
}


def _mask(shapes, w, h, blur):
    """The strongest of several (strength, outline)."""
    out = np.zeros((h, w), np.float32)
    for k, shape in shapes:
        im = Image.new("L", (w, h))
        ImageDraw.Draw(im).polygon([(x * w / 1000, y * h / 1000) for x, y in shape], fill=255)
        out = np.maximum(out, ndimage.gaussian_filter(np.asarray(im).astype(np.float32) / 255, blur) * k)
    return out


def picture(name, size=(W, H)):
    return Image.open(os.path.join(PICTURES, f"{name}.webp")).convert("RGB").resize(size, Image.LANCZOS)


def build(name):
    d = SCENES[name]
    a = np.asarray(picture(name)).astype(np.float32)
    # More ground: the last of it again, upside down, falling into shadow.
    more = a[::-1][:MORE].copy()
    down = np.linspace(0, 1, MORE)[:, None, None]
    soft = np.stack([ndimage.gaussian_filter(more[..., k], 5) for k in range(3)], -1)
    more = (more * (1 - down) + soft * down) * (1 - 0.45 * down)
    full = np.concatenate([a, more])
    # The seam is a mirror, which the eye finds at once. Darken towards it from above as well.
    y = np.arange(len(full))[:, None, None]
    full *= 1 - 0.16 * np.exp(-((y - H) / 90.0) ** 2)
    out = os.path.join(ROOT, "scenes")
    os.makedirs(out, exist_ok=True)
    Image.fromarray(full.clip(0, 255).astype(np.uint8)).save(os.path.join(out, f"{name}.webp"), quality=88, method=6)

    w, h, below = W // MAP, H // MAP, MORE // MAP
    top = d["horizon"] / 1000 * h
    ramp = np.clip((np.arange(h) - top) / (h - top), 0, 1)[:, None] ** 0.8
    near = np.maximum(np.repeat(ramp, w, axis=1), _mask(d["near"], w, h, 5))
    wind = _mask(d["wind"], w, h, 7)
    kind = 0.5 + 0.5 * _mask([(1, s) for s in d.get("water", [])], w, h, 2) - 0.5 * _mask([(1, d["sky"])] if "sky" in d else [], w, h, 12)
    m = np.stack([near, wind, kind], -1)
    m = np.concatenate([m, m[::-1][:below]])
    m[h:, :, 0] = 1
    Image.fromarray((m * 255).clip(0, 255).astype(np.uint8)).save(os.path.join(out, f"{name}_map.png"))
    return name
