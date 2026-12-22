"""The princess: her mother's picture made small, turned to light, and given a child's face.

There is no picture of her own yet. If one is painted, cut it in pictures.py like everybody else and
delete this file.
"""
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

import pictures

SCALE = 5.0  # pixels to a unit
# What the queen's height becomes, from her chin down: her units, then the princess's.
BODY = [(-196, -65), (-170, -58), (-126, -36), (-60, -16), (8, 1)]
ACROSS = 0.58  # and her width
HEAD = 0.78  # her head shrinks much less
CHIN = (0.0, -181.0)  # where the head is fixed, in the queen's units
GOLD = [(0, (120, 62, 26)), (55, (176, 98, 38)), (110, (232, 158, 66)), (165, (255, 206, 112)), (215, (255, 238, 178)), (255, (255, 252, 232))]
KEEP = ["hem", "arm_b", "torso", "arm_f", "crown"]
CHILD = 1.24  # the size of the bard's head on her, and where its chin goes
CHILD_CHIN, CHILD_AT = (4.9, -128.2), (4.0, -60.5)
CROWN_AT = (-17.0, -98.6)


def _body(y):
    return np.interp(y, [a for a, _ in BODY], [b for _, b in BODY])


def _place(x, y, head):
    """Where a point of the queen's goes. She faces left and the princess right."""
    if head:
        return -(x - CHIN[0]) * HEAD, _body(CHIN[1]) + (y - CHIN[1]) * HEAD + 4
    return -x * ACROSS, float(_body(y))


def _golden(img, bottom, top_y, plain=False):
    a = img.astype(np.float32)
    light = a[..., :3] @ np.array([0.30, 0.55, 0.15], np.float32)
    if not plain:
        light = np.clip((light - 30) * 1.25 + 18, 0, 255)
    at, colors = zip(*GOLD)
    out = np.stack([np.interp(light, at, [c[k] for c in colors]) for k in range(3)], axis=-1)
    # Her skirt goes out like the end of a candle flame.
    ys = top_y + np.arange(img.shape[0]) / SCALE
    fade = np.clip((bottom - ys) / 20.0, 0, 1) ** 0.8
    return np.dstack([out, a[..., 3] * fade[:, None]]).clip(0, 255).astype(np.uint8)


def _warp(p, scale, head):
    h, w = p["img"].shape[:2]
    corners = [_place(p["at"][0] + dx, p["at"][1] + dy, head) for dx in (0, w / scale) for dy in (0, h / scale)]
    x0, x1 = min(c[0] for c in corners), max(c[0] for c in corners)
    y0, y1 = min(c[1] for c in corners), max(c[1] for c in corners)
    nx, ny = int((x1 - x0) * SCALE) + 2, int((y1 - y0) * SCALE) + 2
    X, Y = np.meshgrid(x0 + np.arange(nx) / SCALE, y0 + np.arange(ny) / SCALE)
    if head:
        sx, sy = CHIN[0] - X / HEAD, CHIN[1] + (Y - _body(CHIN[1]) - 4) / HEAD
    else:
        sx, sy = -X / ACROSS, np.interp(Y, [b for _, b in BODY], [a for a, _ in BODY])
    at = [(sy - p["at"][1]) * scale, (sx - p["at"][0]) * scale]
    pre = p["img"].astype(np.float32)
    pre[..., :3] *= pre[..., 3:] / 255
    out = np.stack([ndimage.map_coordinates(pre[..., k], at, order=1, cval=0.0) for k in range(4)], axis=-1)
    out[..., :3] /= np.maximum(out[..., 3:] / 255, 1e-3)
    return out.clip(0, 255), (x0, y0)


def _tilted(crown):
    """It is too big for her, and never sits straight."""
    im = Image.fromarray(crown["img"]).resize((round(crown["img"].shape[1] * 1.12), round(crown["img"].shape[0] * 1.12)), Image.LANCZOS).convert("RGBa").rotate(13, Image.BICUBIC, expand=True).convert("RGBA")
    return dict(crown, img=np.asarray(im), at=CROWN_AT)


def _child():
    """A child's head: the bard's curls and smile with the beret taken off, for the crown to sit on."""
    b = pictures.bard()
    b.finish()
    (cx, cy), (tx, ty) = CHILD_CHIN, CHILD_AT

    def put(x, y):
        return (tx + (x - cx) * CHILD, ty + (y - cy) * CHILD)
    out = []
    for p in b.parts:
        if p["name"] != "head" and p["parent"] != "head" or p["name"] == "feather":
            continue
        a = p["img"].astype(np.float32)
        r, g, blue = a[..., 0], a[..., 1], a[..., 2]
        if p["name"] == "head":
            beret = (r - g > 34) & (r - blue < (r - g) * 1.35) & (r > 90)
            beret = ndimage.binary_fill_holes(ndimage.binary_closing(beret, iterations=3))
            ys = np.arange(a.shape[0])[:, None] / b.scale + p["at"][1]
            gone = ndimage.binary_dilation(beret, iterations=3) | (ys < cy - 25)
            keep = ndimage.binary_opening(~gone & (a[..., 3] > 60), iterations=2)
            lab, n = ndimage.label(ndimage.binary_dilation(keep, iterations=2))
            big = 1 + int(np.argmax(ndimage.sum(np.ones_like(lab), lab, range(1, n + 1))))
            solid = (lab == big) & (a[..., 3] > 20)
            whole = ndimage.binary_fill_holes(solid)
            a[whole & ~solid] = (190, 140, 100, 255)  # a gap in the cutting, and it is skin behind
            a[..., 3] *= ndimage.gaussian_filter(whole.astype(np.float32), 0.7)
        light = np.interp(a[..., :3] @ np.array([0.30, 0.55, 0.15], np.float32), [15, 45, 80, 120, 150, 190, 230], [20, 92, 150, 218, 246, 253, 255])
        gold = np.dstack([light] * 3 + [a[..., 3]])
        k = CHILD * SCALE / b.scale
        size = (max(1, round(a.shape[1] * k)), max(1, round(a.shape[0] * k)))
        im = Image.fromarray(_golden(gold, 1e4, 0, plain=True)).convert("RGBa").resize(size, Image.LANCZOS).convert("RGBA")
        out.append(dict(p, img=np.asarray(im), at=put(*p["at"]), pivot=put(*p["pivot"]), tip=p["tip"] and put(*p["tip"])))
    neck = Image.new("RGBA", (round(9 * SCALE), round(11 * SCALE)), (0, 0, 0, 0))
    ImageDraw.Draw(neck).rounded_rectangle((0, 0, neck.width - 1, neck.height - 1), 12, fill=(250, 214, 146, 255))
    out.insert(0, {"name": "neck", "parent": "torso", "pivot": (0.0, -56.0), "tip": None, "sway": 0.0, "wind": 1.0, "face": None, "img": np.asarray(neck), "at": (-5.0, -67.0)})
    return out, put(*b.portrait)


def princess():
    f = pictures.queen()
    f.finish()
    was = f.scale
    parts = {p["name"]: p for p in f.parts}
    f.name, f.scale, f.half, f.up, f.down, f.plan = "princess", SCALE, 90, 130, 20, []
    f.parts = []
    for name in KEEP:
        p = parts[name]
        head = name in ("head", "crown")
        img, at = _warp(p, was, head)
        q = dict(p, img=_golden(img, 2.0, at[1]), at=at, pivot=tuple(round(v, 2) for v in _place(*p["pivot"], head)),
                 tip=p["tip"] and tuple(round(v, 2) for v in _place(*p["tip"], head)))
        q["sway"] = {"hem": 0.35}.get(name, p["sway"])
        f.parts.append(q)
    head, f.portrait = _child()
    f.parts[-1:] = [*head[1:], _tilted(f.parts[-1])]  # the crown sits on top of it all
    f.parts.insert(3, head[0])
    glow = pictures.orb((255, 190, 90)).resize((round(26 * SCALE),) * 2, Image.LANCZOS)
    f.parts.append({"name": "light", "parent": "torso", "pivot": (19.0, -53.0), "tip": None, "sway": 0.0, "wind": 1.0, "face": None, "img": np.asarray(glow), "at": (6.0, -66.0)})
    return f


if __name__ == "__main__":
    f = princess()
    im = f.picture()
    bg = Image.new("RGBA", im.size, (92, 120, 110, 255))
    bg.alpha_composite(im)
    bg.save("/tmp/pv/pr.png")
    for p in f.parts:
        print(p["name"], p["at"], p["pivot"], p["img"].shape)
