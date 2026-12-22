"""Turns one painted picture of a character into the same jointed figure rig.py makes from shapes.

A picture in pictures/ needs a plain background. Scribble on each part (`seeds`), and the cut finds its
own way along the ink lines between them. What a part hides behind another is given as an outline
(`under`) and filled with the part's own nearest colours.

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
    def __init__(self, name, seeds, foot, per_unit, scale=4.5, extent=(170, 230, 60), background=16):
        super().__init__(name, scale=scale, extent=extent)
        self.rgb = np.asarray(Image.open(os.path.join(PICTURES, f"{name}.webp")).convert("RGB")).astype(np.float32)
        self.h, self.w = self.rgb.shape[:2]
        self.foot, self.per_unit = foot, per_unit
        self.light = self.rgb @ np.array([0.299, 0.587, 0.114], np.float32)
        self._find_edge(background)
        self._cut(seeds)

    # -------------------------------------------------------------- cutting

    def _find_edge(self, limit):
        """How much of each pixel is character rather than paper."""
        paper = np.median(np.concatenate([self.rgb[:40].reshape(-1, 3), self.rgb[-40:].reshape(-1, 3)]), axis=0)
        off = np.abs(self.rgb - paper).max(axis=2)
        near, _ = ndimage.label(off < limit)
        # Paper is whatever plain colour reaches the edge of the picture, so pale steel stays.
        outside = near == near[2, 2]
        self.solid = ndimage.binary_fill_holes(ndimage.binary_opening(~outside, iterations=1))
        soft = np.clip(off / 110.0, 0, 1)
        rim = self.solid & ~ndimage.binary_erosion(self.solid, iterations=2)
        self.alpha = np.where(rim, np.maximum(soft, 0.15), self.solid.astype(np.float32))
        # Take the paper back out of the pixels it shows through.
        a = np.maximum(self.alpha, 0.15)[..., None]
        self.rgb = np.where(rim[..., None], np.clip((self.rgb - paper * (1 - a)) / a, 0, 255), self.rgb)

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
        self.region = {}
        for i, n in enumerate(names):
            # A part can creep off along the outline as a thread one line wide. Keep what has some body.
            got = lab == i + 1
            body = ndimage.binary_opening(got, iterations=4)
            self.region[n] = got & ndimage.binary_dilation(body, iterations=7)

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
        hidden = self.outline(under) if under is not None else np.zeros_like(own)
        above = np.zeros_like(own)
        for r in over:
            above |= self.region[r]
        above = ndimage.binary_dilation(above, iterations=7) & hidden
        own &= ~above
        # The line between two parts belongs to both.
        line = (self.light < INK) & self.solid
        grown = own.copy()
        for _ in range(5):
            grown |= ndimage.binary_dilation(grown) & line
        grown &= ~above
        rgb = self.rgb.copy()
        alpha = np.where(grown, self.alpha, 0.0)
        clean = ndimage.binary_erosion(own, iterations=4) & (self.light > SHADE)
        for e in erase:
            hole = ndimage.gaussian_filter(self.outline(e).astype(np.float32), 1.5)[..., None]
            rgb = rgb * (1 - hole) + self._spread(clean & self.outline(skin)) * hole
        new = hidden & ~grown
        if new.any():
            fill = np.array(source, np.float32) if source else self._spread(clean)
            rgb = np.where(new[..., None], fill, rgb)
            alpha = np.where(new, 1.0, alpha)
            if edge and new.any():
                whole = alpha > 0.5
                rim = whole & ~ndimage.binary_erosion(whole, iterations=4) & new
                rgb = np.where(rim[..., None], np.array([44, 28, 26], np.float32), rgb)
                alpha = np.where(new, ndimage.gaussian_filter(whole.astype(np.float32), 0.8), alpha)
        self._store(name, parent, pivot, tip, sway, wind, face, rgb, alpha, ())

    def _spread(self, clean):
        """The nearest clean colour to every pixel, softened."""
        at = ndimage.distance_transform_edt(~clean, return_distances=False, return_indices=True)
        fill = self.rgb[at[0], at[1]]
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

    def _store(self, name, parent, pivot, tip, sway, wind, face, rgb, alpha, ink):
        full = np.dstack([rgb * alpha[..., None], alpha * 255]).clip(0, 255).astype(np.uint8)
        if ink:
            full = full.copy(order="C")
            s = skia.Surface.MakeRasterDirect(skia.ImageInfo.Make(self.w, self.h, skia.kRGBA_8888_ColorType, skia.kPremul_AlphaType), full)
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
                           "sway": sway, "face": face, "wind": wind, "img": small, "at": self.unit((x0, y0))})
