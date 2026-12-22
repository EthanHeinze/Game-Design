"""A small character grid for drawing pixel sprites with shapes.

Each sprite is drawn once per pose. Coordinates are in the sprite's own box (32 for party members,
48 for foes); the canvas around the box leaves room for weapons and lunges.
"""

# Each base colour and the shadow it falls to on its right and lower edges.
SHADOW = {"Y": "y", "N": "n", "I": "i", "W": "w", "R": "r", "A": "a", "D": "d", "T": "t",
          "G": "g", "B": "b", "V": "v", "S": "s", "O": "o", "F": "f", "C": "c", "E": "e", "L": "l"}


class Grid:
    def __init__(self, box, pad_x, pad_top, pose="idle"):
        self.box, self.ox, self.oy = box, pad_x, pad_top
        self.w, self.h = box + pad_x * 2, box + pad_top
        self.g = [["."] * self.w for _ in range(self.h)]
        self.pose = pose

    def dot(self, x, y, ch):
        x, y = int(round(x)) + self.ox, int(round(y)) + self.oy
        if 0 <= x < self.w and 0 <= y < self.h:
            self.g[y][x] = ch

    def dots(self, points, ch):
        for x, y in points:
            self.dot(x, y, ch)

    def rect(self, x0, y0, x1, y1, ch):
        for y in range(int(y0), int(y1) + 1):
            for x in range(int(x0), int(x1) + 1):
                self.dot(x, y, ch)

    def _cells(self):
        for y in range(-self.oy, self.box):
            for x in range(-self.ox, self.box + self.ox):
                yield x, y

    def oval(self, cx, cy, rx, ry, ch):
        for x, y in self._cells():
            if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1:
                self.dot(x, y, ch)

    def poly(self, pts, ch):
        for x, y in self._cells():
            inside = False
            j = len(pts) - 1
            for i in range(len(pts)):
                (xi, yi), (xj, yj) = pts[i], pts[j]
                if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi:
                    inside = not inside
                j = i
            if inside:
                self.dot(x, y, ch)

    def line(self, x0, y0, x1, y1, ch, thick=1):
        steps = int(max(abs(x1 - x0), abs(y1 - y0), 1)) * 2
        for i in range(steps + 1):
            x = x0 + (x1 - x0) * i / steps
            y = y0 + (y1 - y0) * i / steps
            for dx in range(thick):
                for dy in range(thick):
                    self.dot(x + dx, y + dy, ch)

    def path(self, pts, ch, thick=1):
        for a, b in zip(pts, pts[1:]):
            self.line(*a, *b, ch, thick)

    def eyes(self, x0, x1, y, w=2, h=2):
        """The violet glow every hollowed foe has where a person used to be."""
        for x in (x0, x1):
            if self.pose == "blink":
                self.rect(x, y + h - 1, x + w - 1, y + h - 1, "p")
            elif self.pose == "hurt":
                self.line(x, y, x + w - 1, y + h - 1, "P")
            else:
                self.rect(x, y, x + w - 1, y + h - 1, "P")
                self.dot(x, y, "H")

    def core(self, cx, cy, r=3):
        self.oval(cx, cy, r + 1, r + 1, "K")
        self.oval(cx, cy, r, r, "p")
        self.oval(cx, cy, r - 1, r - 1, "H" if self.pose == "strike" else "P")
        self.dot(cx - 1, cy - 1, "H")

    # -------------------------------------------------------------- finishing

    def shade(self):
        src = [r[:] for r in self.g]

        def at(x, y):
            return src[y][x] if x < self.w and y < self.h else "."

        for y in range(self.h):
            for x in range(self.w):
                ch = src[y][x]
                if ch in SHADOW and (at(x + 1, y) == "." or at(x, y + 1) == "."
                                     or (at(x + 2, y) == "." and (x + y) % 2 == 0)):
                    self.g[y][x] = SHADOW[ch]

    def lean(self, amount):
        """Tilts the sprite sideways from the feet; `amount` is the shift at the top of the box."""
        for y in range(self.h):
            shift = round(amount * (self.h - 1 - y) / self.box)
            row = self.g[y]
            if shift > 0:
                self.g[y] = ["."] * shift + row[:-shift]
            elif shift < 0:
                self.g[y] = row[-shift:] + ["."] * -shift

    def sink(self, waist, amount=1):
        """Drops everything above `waist`, so the sprite breathes or crouches."""
        w = waist + self.oy
        for _ in range(amount):
            self.g[1:w + 1] = [r[:] for r in self.g[0:w]]
            self.g[0] = ["."] * self.w

    def topple(self):
        """Lays the sprite on its back, resting on the ground."""
        box = [row[self.ox:self.ox + self.box] for row in self.g[self.oy:]]
        turned = [[box[self.box - 1 - x][y] for x in range(self.box)] for y in range(self.box)]
        turned = [row[::-1] for row in turned]  # feet towards the enemy
        while all(c == "." for c in turned[-1]):
            turned = [["."] * self.box] + turned[:-1]
        turned = turned[1:] + [["."] * self.box]
        self.g = [["."] * self.w for _ in range(self.h)]
        for y, row in enumerate(turned):
            for x, ch in enumerate(row):
                self.dot(x, y, ch)

    def rows(self):
        return ["".join(r) for r in self.g]
