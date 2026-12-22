"""Turns one painted picture of a character into the same jointed figure rig.py makes from shapes.

A picture in pictures/ needs a plain background. The usual way: outline each part with `add()`, back to
front, as if nothing were in front of it, then `finish()`. Outlines can be off by a dozen pixels, because
the cut finds its own way along the ink lines. What a part hides behind another is filled with its own
nearest colours. The longer way is to scribble on each part (`seeds`) and call `piece()` for each.

All positions are pixels in the picture, which is 1500x2000.
"""
import os

import numpy as np
import skia
from PIL import Image, ImageDraw
from scipy import ndimage
from skimage.segmentation import watershed

from rig import Figure

PICTURES = os.path.join(os.path.dirname(__file__), "pictures")
INK = 55  # darker than this is ink
SHADE = 107  # darker than this is too dark to spread as a colour


class Cutout(Figure):
    def __init__(self, name, seeds=None, foot=(750, 1890), per_unit=10.8, scale=4.5, extent=(170, 230, 60), background=16, soft=(), holes=()):
        """soft: (outline, colour) of light and smoke, which has no edge to cut along, and
        perhaps the outline of what shines. holes: points in gaps
        that are closed all round but show the paper."""
        super().__init__(name, scale=scale, extent=extent)
        self.rgb = np.asarray(Image.open(os.path.join(PICTURES, f"{name}.webp")).convert("RGB")).astype(np.float32)
        self.h, self.w = self.rgb.shape[:2]
        self.foot, self.per_unit = foot, per_unit
        self.light = self.rgb @ np.array([0.299, 0.587, 0.114], np.float32)
        self.region, self.plan, self.portrait = {}, [], None
        self._find_edge(background, soft, holes)
        if seeds:
            self._cut(seeds)

    def add(self, name, parent, pivot, tip, *shapes, sway=0.0, wind=1.0, fill=None, thin=False):
        """A part, by the outline of all of it. A shape is a list of points, or ("line", points, width).
        fill: the colour of what is hidden, if not the nearest ones. thin: it has wires that must survive."""
        self.plan.append(dict(name=name, parent=parent, pivot=pivot, tip=tip, shapes=shapes, sway=sway, wind=wind, fill=fill, thin=thin))

    def finish(self):
        parts = [p for p in self.plan if "shapes" in p]
        top = np.zeros((self.h, self.w), np.int32)
        for i, p in enumerate(parts):
            p["whole"] = self._shapes(p["shapes"])
            top[p["whole"]] = i + 1
        seeds = np.zeros_like(top)
        for i, p in enumerate(parts):
            mine = top == i + 1
            sure = ndimage.binary_erosion(mine, iterations=13)
            for shape in p["shapes"]:  # narrow things have no middle left after that
                if shape[0] == "line":
                    sure |= self._shapes([("line", shape[1], max(3, shape[2] * 0.4))]) & mine
            seeds[sure] = i + 1
        lab = watershed(ndimage.gaussian_filter(255 - self.light, 1.0), seeds * self.solid, mask=self.solid)
        for i, p in enumerate(parts):
            got = lab == i + 1
            if p["thin"]:  # keep its wires, but not threads that ran off along somebody else's outline
                got &= ndimage.binary_dilation(p["whole"], iterations=9)
            self.region[p["name"]] = got if p["thin"] else self._body(got)
        for p in self.plan:
            if "sprite" in p:
                self.parts.append(p["sprite"])
                continue
            if "face" in p:
                self._face(**p["face"])
                continue
            i = parts.index(p)
            above = [q["name"] for q in parts[i + 1:] if (q["whole"] & p["whole"]).any()]
            mine = self._features if p["name"] == self._features_on else []
            self.piece(p["name"], p["parent"], p["pivot"], p["tip"], p["sway"], p["wind"], under=p["whole"], over=above, source=p["fill"], erase=mine)

    def sprite(self, name, parent, pivot, image, size):
        """Something from another picture, `size` pixels across, turning about its middle."""
        k = size / image.width
        small = image.resize([max(1, round(v * k * self.scale / self.per_unit)) for v in image.size], Image.LANCZOS)
        self.plan.append({"name": name, "sprite": {
            "name": name, "parent": parent, "pivot": self.unit(pivot), "tip": None, "sway": 0.0, "face": None, "wind": 1.0,
            "img": np.asarray(small), "at": self.unit((pivot[0] - size / 2, pivot[1] - image.height * k / 2))}})

    _features_on, _features = None, ()

    def face(self, on, eyes, mouth=None, dark=None, ink=(52, 30, 28), shout=None):
        """Eyes near then far, and the mouth, as boxes. dark: the colour of hollow eyes, which go out instead
        of closing. Call it after the part it is on, and before anything that covers it."""
        boxes = [] if dark else [self._round(b) for b in [*eyes, *([mouth] if mouth else [])]]
        self._features_on, self._features = on, boxes
        self.plan.append({"name": "face", "face": dict(on=on, eyes=eyes, mouth=mouth, dark=dark, ink=ink, shout=shout)})
        x0, y0, x1, y1 = (f(v) for f, v in zip((min, min, max, max), zip(*eyes)))
        self.portrait = self.unit(((x0 + x1) / 2, (y0 + y1) / 2))

    @staticmethod
    def _round(box, grow=0):
        x0, y0, x1, y1 = box[0] - grow, box[1] - grow, box[2] + grow, box[3] + grow
        cx, cy, rx, ry = (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2, (y1 - y0) / 2
        # Squarish, so corners of eyes stay inside.
        at = np.linspace(0, 2 * np.pi, 28, endpoint=False)
        return [(cx + rx * np.sign(np.cos(t)) * abs(np.cos(t)) ** 0.6, cy + ry * np.sign(np.sin(t)) * abs(np.sin(t)) ** 0.6) for t in at]

    def _face(self, on, eyes, mouth, dark, ink, shout):
        x0, y0, x1, y1 = eyes[0]
        at = ((x0 + x1) / 2, (y0 + y1) / 2)
        self.patch("eyes_open", on, at, "eyes:open", [self._round(b, 2) for b in eyes])
        shut, hurt = [], []
        for x0, y0, x1, y1 in eyes:
            w, h = x1 - x0, y1 - y0
            if dark:
                shut += [([(x0, y0 + h / 2), (x0 + w / 2, y0 - h * 0.3), (x1, y0 + h / 2), (x0 + w / 2, y1 + h * 0.3), (x0, y0 + h / 2)], dark, 1, True),
                         ([(x0 + 4, y0 + h * 0.5), (x0 + w / 2, y0 + h * 0.85), (x1 - 4, y0 + h * 0.5)], (190, 140, 245), 4, False)]
                hurt += [([(x0 - 6, y0 + h / 2), (x0 + w / 2, y0 - h * 0.5), (x1 + 6, y0 + h / 2), (x0 + w / 2, y1 + h * 0.5), (x0 - 6, y0 + h / 2)], (206, 150, 255), 1, True),
                         ([(x0 + 2, y0 + h / 2), (x0 + w / 2, y0), (x1 - 2, y0 + h / 2), (x0 + w / 2, y1), (x0 + 2, y0 + h / 2)], (255, 246, 255), 1, True)]
            else:
                shut.append(([(x0 + 1, y0 + h * 0.52), (x0 + w / 2, y0 + h * 1.0), (x1 - 1, y0 + h * 0.52)], ink, 4.6, False))
        if not dark:
            for (x0, y0, x1, y1), d in zip(eyes, (1, -1)):
                h, a, b = y1 - y0, *((x0 + 2, x1 - 2) if d > 0 else (x1 - 2, x0 + 2))
                hurt += [([(a, y0 + h * 0.2), ((a + b) / 2, y0 + h * 0.3), (b, y0 + h * 0.6)], ink, 4.6, False),
                         ([(b, y0 + h * 0.6), ((a + b) / 2, y0 + h * 0.7), (a, y0 + h * 0.9)], ink, 4, False)]
        self.drawn("eyes_shut", on, at, "eyes:shut", shut)
        self.drawn("eyes_hurt", on, at, "eyes:hurt", hurt)
        if not mouth:
            return
        x0, y0, x1, y1 = mouth
        c, w = (x0 + x1) / 2, (x1 - x0) / 2
        at = (c, (y0 + y1) / 2)
        self.patch("mouth_calm", on, at, "mouth:calm", [self._round(mouth, 2)])

        def opened(k, drop, color):
            return ([(c - w * k, y0 + 2), (c, y0 - 4), (c + w * k, y0 + 3), (c + w * k, y0 + drop), (c, y0 + drop + 5), (c - w * k * 0.7, y0 + drop), (c - w * k, y0 + 2)], color, 1, True)
        self.drawn("mouth_shout", on, at, "mouth:shout", shout or [
            opened(0.92, 27, ink), opened(0.76, 23, (142, 56, 52)),
            ([(c - w * 0.68, y0 + 3), (c, y0 - 2), (c + w * 0.68, y0 + 4), (c, y0 + 10), (c - w * 0.68, y0 + 3)], (250, 242, 230), 1, True)])
        self.drawn("mouth_grit", on, at, "mouth:grit", [opened(0.9, 13, ink), opened(0.76, 9, (250, 242, 230))])

    # -------------------------------------------------------------- cutting

    def _find_edge(self, limit, soft=(), holes=()):
        """How much of each pixel is character rather than paper."""
        paper = np.median(np.concatenate([self.rgb[:40].reshape(-1, 3), self.rgb[-40:].reshape(-1, 3)]), axis=0)
        off = np.abs(self.rgb - paper).max(axis=2)
        plain = off < limit
        glow = np.zeros_like(plain)
        for shape, _, *core in soft:
            # Light has no edge. What is well away from the paper's colour, and what it encloses, is solid.
            inside = self.outline(shape)
            hard = ndimage.binary_fill_holes(ndimage.binary_opening(ndimage.binary_closing(off > 88, iterations=2), iterations=2) & inside)
            if core:
                hard |= self.outline(core[0])
            glow |= inside & ~hard
        near, _ = ndimage.label(plain | glow)
        # Paper is whatever plain colour reaches the edge of the picture, so pale steel stays.
        outside = near == near[2, 2]
        for x, y in holes:
            outside |= near == near[y, x]
        self.solid = ndimage.binary_opening(ndimage.binary_fill_holes(~outside) if not holes else ~outside, iterations=1)
        for x, y in holes:
            self.solid &= near != near[y, x]
        ramp = np.clip(off / 110.0, 0, 1)
        rim = self.solid & ~ndimage.binary_erosion(self.solid, iterations=2)
        self.alpha = np.where(rim, np.maximum(ramp, 0.15), self.solid.astype(np.float32))
        # Take the paper back out of the pixels it shows through.
        a = np.maximum(self.alpha, 0.15)[..., None]
        self.rgb = np.where(rim[..., None], np.clip((self.rgb - paper * (1 - a)) / a, 0, 255), self.rgb).astype(np.float32)
        for shape, color, *_ in soft:
            if color is None:  # it is painted again as a light of its own
                self.solid &= ~(glow & self.outline(shape))
                self.alpha = self.alpha * self.solid
                continue
            here = self.outline(shape) & glow & ~self.solid
            self.alpha = np.where(here, np.clip((off - 5) / 95.0, 0, 1), self.alpha).astype(np.float32)
            self.rgb = np.where(here[..., None], np.array(color, np.float32), self.rgb)
            self.solid |= here & (off > 7)

    @staticmethod
    def _body(got):
        """Without the threads one line wide that can creep off along the outline."""
        body = ndimage.binary_opening(got, iterations=4)
        return got & ndimage.binary_dilation(body, iterations=7)

    def _shapes(self, shapes):
        im = Image.new("L", (self.w, self.h))
        d = ImageDraw.Draw(im)
        for s in shapes:
            if s[0] == "line":
                d.line(s[1], fill=255, width=round(s[2]), joint="curve")
            else:
                d.polygon(s, fill=255)
        return np.asarray(im) > 0

    def _cut(self, seeds):
        names = list(seeds)
        marks = Image.new("I", (self.w, self.h))
        d = ImageDraw.Draw(marks)
        for i, n in enumerate(names):
            for s in seeds[n]:
                if len(s) == 1:
                    x, y = s[0]
                    d.ellipse((x - 5, y - 5, x + 5, y + 5), fill=i + 1)
                else:
                    d.line(s, fill=i + 1, width=8)
        height = ndimage.gaussian_filter(255 - self.light, 1.0)
        lab = watershed(height, np.asarray(marks) * self.solid, mask=self.solid)
        self.region = {n: self._body(lab == i + 1) for i, n in enumerate(names)}

    def outline(self, points):
        """What is inside one outline, or any of several."""
        im = Image.new("L", (self.w, self.h))
        for shape in points if isinstance(points[0], list) else [points]:
            ImageDraw.Draw(im).polygon(shape, fill=255)
        return np.asarray(im) > 0

    # --------------------------------------------------------------- parts

    def unit(self, p):
        return (round((p[0] - self.foot[0]) / self.per_unit, 2), round((p[1] - self.foot[1]) / self.per_unit, 2))

    def piece(self, name, parent=None, pivot=(0, 0), tip=None, sway=0.0, wind=1.0, face=None, regions=None,
              under=None, over=(), source=None, edge=True, erase=(), skin=None):
        """regions: what it is cut from. under: outline of what is hidden. over: the parts that hide it, whose
        ink shouldn't stay behind on it. source: the hidden colour, if not the nearest ones.
        erase: patches to paint over with the colours found in the outline `skin`."""
        own = np.zeros((self.h, self.w), bool)
        for r in regions or [name]:
            own |= self.region[r]
        hidden = np.zeros_like(own) if under is None else under if isinstance(under, np.ndarray) else self.outline(under)
        ys, xs = np.nonzero(own | hidden)
        win = (slice(max(ys.min() - 40, 0), ys.max() + 40), slice(max(xs.min() - 40, 0), xs.max() + 40))
        above = np.zeros_like(own[win])
        for r in over:
            above |= self.region[r][win]
        own, hidden, rgb, light = own[win], hidden[win], self.rgb[win], self.light[win]
        above = ndimage.binary_dilation(above, iterations=7) & hidden
        own &= ~above
        # The line between two parts belongs to both.
        line = (light < INK) & self.solid[win]
        grown = own.copy()
        for _ in range(5):
            grown |= ndimage.binary_dilation(grown) & line
        grown &= ~above
        alpha = np.where(grown, self.alpha[win], 0.0)
        if source is None or erase:
            clean = ndimage.binary_erosion(own, iterations=4)
            bright = clean & (light > SHADE)
            clean = bright if bright.sum() > 400 else clean if clean.any() else own
        if erase:
            hole = np.maximum.reduce([self.outline(e)[win] for e in erase])
            around = clean & ~ndimage.binary_dilation(hole, iterations=5)
            if skin:
                around &= self.outline(skin)[win]
            hole = ndimage.gaussian_filter(hole.astype(np.float32), 1.5)[..., None]
            rgb = rgb * (1 - hole) + self._spread(rgb, around) * hole
        new = hidden & ~grown
        # Only what something covers is missing. The rest of a loose outline is just paper.
        new &= above | ndimage.binary_dilation(above, iterations=3) | (under is not None and not isinstance(under, np.ndarray))
        if new.any():
            fill = np.array(source, np.float32) if source else self._spread(rgb, clean)
            rgb = np.where(new[..., None], fill, rgb)
            alpha = np.where(new, 1.0, alpha)
            if edge:
                whole = alpha > 0.5
                rim = whole & ~ndimage.binary_erosion(whole, iterations=4) & new
                rgb = np.where(rim[..., None], np.array([44, 28, 26], np.float32), rgb)
                alpha = np.where(new, ndimage.gaussian_filter(whole.astype(np.float32), 0.8), alpha)
        self._store(name, parent, pivot, tip, sway, wind, face, rgb, alpha, (), (win[1].start, win[0].start))

    @staticmethod
    def _spread(rgb, clean):
        """The nearest clean colour to every pixel, softened."""
        at = ndimage.distance_transform_edt(~clean, return_distances=False, return_indices=True)
        fill = rgb[at[0], at[1]]
        return np.stack([ndimage.gaussian_filter(fill[..., k], 7) for k in range(3)], axis=-1)

    def patch(self, name, parent, pivot, face, outlines):
        """A piece of the picture lifted off a part that has had the same outlines erased."""
        alpha = np.zeros((self.h, self.w), np.float32)
        for o in outlines:
            alpha = np.maximum(alpha, ndimage.gaussian_filter(self.outline(o).astype(np.float32), 1.5))
        self._store(name, parent, pivot, None, 0.0, 1.0, face, self.rgb, alpha, ())

    def drawn(self, name, parent, pivot, face, ink):
        """A part that isn't in the picture at all, such as closed eyes."""
        self._store(name, parent, pivot, None, 0.0, 1.0, face, self.rgb * 0, np.zeros((self.h, self.w), np.float32), ink)

    def _store(self, name, parent, pivot, tip, sway, wind, face, rgb, alpha, ink, corner=(0, 0)):
        full = np.dstack([rgb * alpha[..., None], alpha * 255]).clip(0, 255).astype(np.uint8)
        if ink:
            full = full.copy(order="C")
            s = skia.Surface.MakeRasterDirect(skia.ImageInfo.Make(full.shape[1], full.shape[0], skia.kRGBA_8888_ColorType, skia.kPremul_AlphaType), full)
            for points, color, width, closed in ink:
                path = skia.Path()
                path.moveTo(*points[0])
                for a, b in zip(points[1::2], points[2::2]):
                    path.quadTo(*a, *b)
                p = skia.Paint(AntiAlias=True, Color=skia.Color(*color), StrokeWidth=width, StrokeCap=skia.Paint.kRound_Cap)
                p.setStyle(skia.Paint.kFill_Style if closed else skia.Paint.kStroke_Style)
                s.getCanvas().drawPath(path, p)
            s.flushAndSubmit()
        ys, xs = np.nonzero(full[..., 3])
        x0, x1, y0, y1 = max(xs.min() - 2, 0), xs.max() + 3, max(ys.min() - 2, 0), ys.max() + 3
        im = Image.fromarray(full[y0:y1, x0:x1], "RGBa")
        k = self.scale / self.per_unit
        size = (max(1, round(im.width * k)), max(1, round(im.height * k)))
        small = np.asarray(im.resize(size, Image.LANCZOS).convert("RGBA"))
        self.parts.append({"name": name, "parent": parent, "pivot": self.unit(pivot), "tip": tip and self.unit(tip),
                           "sway": sway, "face": face, "wind": wind, "img": small, "at": self.unit((x0 + corner[0], y0 + corner[1]))})
