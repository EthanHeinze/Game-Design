"""Jointed figures. A character is drawn once, whole, in its resting pose, one part at a time.

Units: the feet stand at (0, 0), y goes down, and a hero is about 150 tall. Parts are listed back to
front. Each hangs from `parent` at `pivot`. A part with a `tip` can bend along the line from pivot to
tip like a drawn curve, which is what keeps limbs, cloth and hair from looking like cardboard.
scripts/ui/rig.gd does the bending; the numbers it needs are written next to the picture.
"""
import json
import os

import numpy as np
import skia
from PIL import Image

from ink import Pen, pixels, surface

ROOT = os.path.join(os.path.dirname(__file__), "..", "..", "assets")
PAD = 3


class Figure:
    def __init__(self, name, scale=3.0, ink=1.15, extent=(170, 230, 60), build=None):
        self.name, self.scale, self.ink = name, scale, ink
        self.half, self.up, self.down = extent
        self.build = build  # (how much longer the body is than drawn, how big the head is, the neck), or None
        self.parts = []

    def _shape(self, name, parent):
        """Turns the body drawn into the body wanted: (scale x, scale y, move x, move y)."""
        if not self.build:
            return (1, 1, 0, 0)
        chain = [name]
        while parent:
            chain.append(parent)
            parent = next(p["parent"] for p in self.parts + [{"name": parent, "parent": None}] if p["name"] == parent)
        if any(n.startswith("pet") for n in chain):
            return (1, 1, 0, 0)
        long, head, (x, y) = self.build
        if "head" not in chain:
            return (1, long, 0, 0)
        return (head, head, x - x * head, y * long - y * head)

    def part(self, name, parent=None, pivot=(0, 0), tip=None, sway=0.0, face=None, wind=1.0):
        """Starts a part and returns the pen to draw it with.

        sway: how loosely it trails behind movement (0 is stiff). face: "eyes:open" and the like,
        shown only while the face is in that state.
        """
        s = surface(self.half * 2 * self.scale, (self.up + self.down) * self.scale)
        c = s.getCanvas()
        c.scale(self.scale, self.scale)
        c.translate(self.half, self.up)
        sx, sy, mx, my = self._shape(name, parent)
        c.translate(mx, my)
        c.scale(sx, sy)
        pivot = (round(pivot[0] * sx + mx, 2), round(pivot[1] * sy + my, 2))
        tip = tip and (round(tip[0] * sx + mx, 2), round(tip[1] * sy + my, 2))
        self.parts.append({"name": name, "parent": parent, "pivot": pivot, "tip": tip, "sway": sway,
                           "face": face, "wind": wind, "surface": s})
        return Pen(c, self.ink)

    # -------------------------------------------------------------- output

    def _crop(self):
        for p in self.parts:
            if "img" in p:
                continue
            a = pixels(p.pop("surface"))
            ys, xs = np.nonzero(a[..., 3])
            if len(xs) == 0:
                raise ValueError(f"{self.name}: part {p['name']} is empty")
            x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
            if x0 == 0 or y0 == 0 or x1 == a.shape[1] or y1 == a.shape[0]:
                print(f"  warning: {self.name}.{p['name']} touches the edge of its sheet")
            p["img"] = a[y0:y1, x0:x1]
            p["at"] = (x0 / self.scale - self.half, y0 / self.scale - self.up)

    def picture(self, states=("eyes:open", "mouth:calm")):
        """The resting pose, flattened. Returns (image, left, top) in units."""
        self._crop()
        w, h = int(self.half * 2 * self.scale), int((self.up + self.down) * self.scale)
        im = Image.new("RGBA", (w, h))
        for p in self.parts:
            if p["face"] and p["face"] not in states:
                continue
            piece = Image.fromarray(p["img"])
            im.alpha_composite(piece, (round((p["at"][0] + self.half) * self.scale), round((p["at"][1] + self.up) * self.scale)))
        return im

    def save(self):
        self._crop()
        # Shelf packing, tallest first.
        order = sorted(self.parts, key=lambda p: -p["img"].shape[0])
        area = sum((p["img"].shape[0] + PAD * 2) * (p["img"].shape[1] + PAD * 2) for p in order)
        width = max(int(area ** 0.5 * 1.12), max(p["img"].shape[1] for p in order) + PAD * 2)
        x = y = row = 0
        for p in order:
            h, w = p["img"].shape[:2]
            if x + w + PAD * 2 > width:
                x, y, row = 0, y + row, 0
            p["uv"] = (x + PAD, y + PAD, w, h)
            x += w + PAD * 2
            row = max(row, h + PAD * 2)
        sheet = Image.new("RGBA", (width, y + row))
        for p in order:
            sheet.paste(Image.fromarray(p["img"]), p["uv"][:2])
        os.makedirs(os.path.join(ROOT, "rigs"), exist_ok=True)
        sheet.save(os.path.join(ROOT, "rigs", f"{self.name}.png"))
        names = [p["name"] for p in self.parts]
        assert len(set(names)) == len(names), f"{self.name}: two parts share a name"
        data = []
        for p in self.parts:
            d = {"name": p["name"], "parent": p["parent"] or "", "pivot": p["pivot"], "uv": p["uv"],
                 "at": [round(float(v), 2) for v in p["at"]]}
            assert not p["parent"] or p["parent"] in names, f"{self.name}: {p['name']} hangs from nothing"
            if p["tip"]:
                d["tip"] = p["tip"]
            if p["sway"]:
                d["sway"], d["wind"] = p["sway"], p["wind"]
            if p["face"]:
                d["face"] = p["face"]
            data.append(d)
        with open(os.path.join(ROOT, "rigs", f"{self.name}.json"), "w") as f:
            json.dump({"scale": self.scale, "size": sheet.size, "parts": data}, f, separators=(",", ":"))
        return sheet.size
