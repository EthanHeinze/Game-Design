"""Effects and items cut from painted sheets: pictures of three rows of three, on black, grey or white."""
import os

import numpy as np
from PIL import Image
from scipy import ndimage

SHEETS = os.path.join(os.path.dirname(__file__), "pictures", "sheets")


def rgb(name):
    return np.asarray(Image.open(os.path.join(SHEETS, f"{name}.webp")).convert("RGB")).astype(np.float32)


def off_paper(a, limit=16, hollow=0):
    """RGBA of what is on a plain light sheet. Only paper that reaches the edge goes, so white things stay.

    With `hollow`, so does flat paper inside a ring or a loop, if there are at least that many pixels of it."""
    paper = np.median(np.concatenate([a[:12].reshape(-1, 3), a[-12:].reshape(-1, 3)]), axis=0)
    off = np.abs(a - paper).max(axis=2)
    near, _ = ndimage.label(off < limit)
    gone = near == near[1, 1]
    if hollow:
        inside, _ = ndimage.label(off < 9)
        size = np.bincount(inside.ravel())
        size[0] = 0
        gone |= ndimage.binary_dilation((size >= hollow)[inside], iterations=2)
    solid = ndimage.binary_opening(~gone)
    rim = solid & ~ndimage.binary_erosion(solid, iterations=2)
    alpha = np.where(rim, np.clip(off / 100, 0.15, 1), solid.astype(np.float32))
    k = np.maximum(alpha, 0.15)[..., None]
    a = np.where(rim[..., None], np.clip((a - paper * (1 - k)) / k, 0, 255), a)
    return np.dstack([a, alpha * 255]).clip(0, 255).astype(np.uint8)


def trimmed(a, pad=4):
    ys, xs = np.nonzero(a[..., 3] > 8)
    return a[max(ys.min() - pad, 0):ys.max() + pad, max(xs.min() - pad, 0):xs.max() + pad]


def cell(a, col, row, across=3):
    h, w = a.shape[0] // across, a.shape[1] // across
    return a[row * h:(row + 1) * h, col * w:(col + 1) * w]


THINGS = {"page_a": (0, 0, 0), "page_b": (1, 0, 0), "page_c": (2, 0, 0), "straw_a": (0, 1, 0), "straw_b": (1, 1, 0), "straw_c": (2, 1, 0),
          "dagger": (0, 2, 27), "blob": (1, 2, 18), "dart": (2, 2, 20)}


def thing(name):
    """Something that gets thrown, pointing right."""
    col, row, tilt = THINGS[name]
    im = Image.fromarray(trimmed(off_paper(cell(rgb("thrown"), col, row))))
    return Image.fromarray(trimmed(np.asarray(im.convert("RGBa").rotate(-tilt, Image.BICUBIC, expand=True).convert("RGBA"))))
