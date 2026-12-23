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
# "low": a fight happens here. "still": a flat picture that nothing moves in. "calm": where the picture is
# made fainter, because things are drawn over it.
SCENES = {
    "title": {"horizon": 480, "sky": [(0, 0), (1000, 0), (1000, 430), (740, 440), (710, 320), (600, 320), (580, 440), (0, 460)],
              "near": [(0.7, [(300, 1000), (560, 850), (590, 680), (650, 580), (760, 530), (930, 600), (940, 830), (1000, 840), (1000, 1000)])],
              "wind": [(0.7, [(0, 860), (330, 860), (600, 880), (1000, 800), (1000, 1000), (0, 1000)]), (0.7, [(700, 700), (770, 720), (775, 775), (730, 770)]), (0.6, [(680, 590), (735, 600), (735, 640), (690, 630)]), (0.5, [(60, 630), (290, 700), (280, 780), (0, 780), (0, 680)])],
              "water": [[(340, 590), (520, 610), (545, 680), (400, 640)], [(300, 790), (440, 700), (550, 690), (480, 740), (380, 800)]]},
    "table": {"horizon": 500, "still": True, "calm": (0.55, [(200, 90), (800, 90), (830, 500), (800, 900), (200, 900), (170, 500)])},
    "pedlar": {"horizon": 520, "sky": [(400, 0), (1000, 0), (1000, 360), (840, 330), (620, 390), (410, 360)],
               "near": [(0.6, [(0, 0), (380, 0), (400, 330), (370, 830), (0, 860)])],
               "wind": [(1.0, [(0, 0), (390, 0), (380, 120), (240, 170), (60, 150), (0, 220)]), (0.8, [(860, 760), (1000, 740), (1000, 1000), (800, 1000)]), (0.5, [(830, 300), (940, 300), (940, 440), (830, 440)])]},
    "dawn": {"horizon": 420, "sky": [(0, 0), (1000, 0), (1000, 320), (470, 330), (440, 200), (345, 90), (230, 190), (190, 330), (0, 290)],
             "near": [(0.7, [(0, 780), (400, 820), (400, 1000), (0, 1000)]), (0.35, [(50, 440), (180, 440), (180, 740), (50, 740)])],
             "wind": [(0.6, [(50, 440), (180, 440), (175, 630), (50, 630)]), (0.6, [(780, 470), (880, 470), (880, 620), (780, 620)]), (0.8, [(0, 800), (380, 860), (370, 1000), (0, 1000)]), (0.8, [(660, 860), (1000, 760), (1000, 1000), (650, 1000)])],
             "water": [[(590, 610), (680, 620), (660, 680), (560, 690)]]},
    "valley": {"low": True, "horizon": 500, "sky": [(0, 0), (1000, 0), (1000, 380), (780, 440), (560, 440), (340, 440), (0, 460)],
               "near": [(0.75, [(0, 0), (420, 0), (420, 100), (380, 340), (130, 420), (170, 700), (0, 720)]), (0.45, [(830, 290), (1000, 270), (1000, 720), (840, 660)])],
               "wind": [(1.0, [(0, 0), (430, 0), (430, 160), (390, 350), (240, 370), (130, 300), (0, 420)]), (0.6, [(830, 270), (1000, 270), (1000, 700), (840, 640), (720, 720), (730, 640)]), (0.8, [(0, 780), (300, 860), (260, 1000), (0, 1000)]), (0.8, [(620, 900), (760, 800), (1000, 780), (1000, 1000), (600, 1000)])]},
    "fields": {"low": True, "horizon": 480, "sky": [(0, 0), (1000, 0), (1000, 360), (700, 390), (330, 380), (0, 400)],
               "near": [(0.75, [(0, 0), (490, 0), (490, 130), (380, 300), (150, 360), (180, 690), (0, 720)])],
               "wind": [(1.0, [(0, 0), (500, 0), (490, 170), (380, 310), (230, 250), (140, 320), (100, 200), (0, 260)]), (0.5, [(480, 580), (700, 500), (1000, 500), (1000, 640), (700, 620)]), (0.8, [(0, 780), (170, 860), (230, 1000), (0, 1000)]), (0.8, [(760, 920), (850, 780), (1000, 760), (1000, 1000), (780, 1000)])]},
    "archive": {"low": True, "horizon": 600, "near": [(0.6, [(0, 0), (215, 0), (220, 700), (0, 760)]), (0.6, [(870, 0), (1000, 0), (1000, 790), (870, 710)]), (0.25, [(320, 100), (445, 200), (445, 640), (320, 660)]), (0.25, [(785, 100), (870, 60), (870, 660), (785, 640)])],
                "wind": [(0.4, [(130, 0), (215, 0), (210, 220), (140, 240)]), (0.4, [(860, 0), (1000, 0), (980, 200), (870, 230)])],
                "water": [[(230, 640), (440, 590), (790, 590), (860, 700), (680, 685), (480, 680), (230, 690)], [(0, 850), (120, 870), (420, 880), (640, 920), (670, 850), (1000, 850), (1000, 1000), (0, 1000)]]},
    "crown": {"low": True, "horizon": 660, "sky": [(235, 0), (825, 0), (825, 330), (700, 370), (540, 380), (240, 360)],
              "near": [(0.7, [(0, 0), (240, 0), (240, 180), (150, 200), (165, 880), (0, 1000)]), (0.7, [(820, 0), (1000, 0), (1000, 1000), (840, 870)]), (0.32, [(160, 520), (850, 520), (850, 690), (160, 690)])],
              "wind": [(0.6, [(0, 0), (130, 0), (240, 130), (230, 230), (130, 250), (60, 400), (0, 700)]), (0.6, [(790, 110), (840, 60), (1000, 0), (1000, 600), (950, 420), (930, 120), (820, 240)]), (0.7, [(0, 780), (130, 860), (240, 880), (220, 1000), (0, 1000)])]},
    "rite": {"low": True, "horizon": 660, "sky": [(235, 0), (825, 0), (825, 330), (700, 350), (540, 370), (240, 340)],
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


FROM = 0.70  # above this the picture is left as it was painted


def lowered(a, low):
    """The picture with more ground below it, for a height of H + MORE.

    Where people fight, the ground is drawn out towards us, more and more the nearer it comes, the way a
    floor does. Elsewhere it is never seen, and a mirror will do.
    """
    h, w = a.shape[:2]
    more = round(h * MORE / H)
    if not low:
        return np.concatenate([a, a[::-1][:more]])
    top = round(h * FROM)
    have, want = h - top, h - top + more
    # How much larger things get at the very bottom, so that what there is fills what is wanted.
    lo, hi = 1.0001, 40.0
    for _ in range(60):
        big = (lo + hi) / 2
        lo, hi = (big, hi) if want * np.log(big) / (big - 1) > have else (lo, big)
    size = 1 + (big - 1) * np.arange(want) / want
    ys = np.minimum(top + want / (big - 1) * np.log(size), h - 1)
    out = np.empty((top + want, w, a.shape[2]), np.float32)
    out[:top] = a[:top]
    xs = (np.arange(w) - w / 2)[None, :] / size[:, None] ** 0.55 + w / 2
    at = np.stack([np.repeat(ys[:, None], w, axis=1), xs])
    for k in range(a.shape[2]):
        out[top:, :, k] = ndimage.map_coordinates(a[..., k].astype(np.float32), at, order=1, mode="nearest")
    return out


def build(name):
    d = SCENES[name]
    a = np.asarray(picture(name)).astype(np.float32)
    if "calm" in d:
        k = _mask([d["calm"]], W, H, 40)[..., None]
        plain = np.stack([ndimage.gaussian_filter(ndimage.percentile_filter(a[::4, ::4, c], 70, 25), 6).repeat(4, 0).repeat(4, 1) for c in range(3)], -1)
        a = a * (1 - k) + plain * k
    full = lowered(a, d.get("low"))
    full *= 1 - 0.30 * (np.clip((np.arange(len(full)) - H) / MORE, 0, 1) ** 1.3)[:, None, None]
    out = os.path.join(ROOT, "scenes")
    os.makedirs(out, exist_ok=True)
    Image.fromarray(full.clip(0, 255).astype(np.uint8)).save(os.path.join(out, f"{name}.webp"), quality=88, method=6)

    w, h = W // MAP, H // MAP
    top = d["horizon"] / 1000 * h
    ramp = np.clip((np.arange(h) - top) / (h - top), 0, 1)[:, None] ** 0.8
    near = np.maximum(np.repeat(ramp, w, axis=1), _mask(d.get("near", []), w, h, 5))
    wind = _mask(d.get("wind", []), w, h, 7)
    kind = 0.5 + 0.5 * _mask([(1, s) for s in d.get("water", [])], w, h, 2) - 0.5 * _mask([(1, d["sky"])] if "sky" in d else [], w, h, 12)
    if d.get("still"):
        near = near * 0
    m = lowered(np.stack([near, wind, kind], -1).astype(np.float32), d.get("low"))
    Image.fromarray((m * 255).clip(0, 255).astype(np.uint8)).save(os.path.join(out, f"{name}_map.png"))
    return name
