"""Passive items, drawn on a 12x12 box. One line of shapes each; see scripts/data/item_library.gd."""
from pixelgrid import Grid


def _draw(fn):
    g = Grid(12, 0, 0)
    fn(g)
    g.shade()
    return ["." * 14] + ["." + r + "." for r in g.rows()] + ["." * 14]


def _item(name):
    def add(fn):
        ITEMS[name] = _draw(fn)
        return fn
    return add


ITEMS = {}


@_item("blanket")
def blanket(g):
    g.poly([(1, 3), (9, 1), (11, 8), (3, 11)], "B")
    g.line(2, 5, 10, 3, "H")
    g.line(3, 8, 11, 6, "H")
    g.line(5, 2, 7, 10, "b")


@_item("gate_key")
def gate_key(g):
    g.oval(3, 3, 2.6, 2.6, "G")
    g.dot(3, 3, ".")
    g.line(5, 5, 10, 10, "G", 2)
    g.dots([(10, 7), (11, 8), (8, 11), (7, 10)], "g")


@_item("whistle")
def whistle(g):
    g.oval(4, 7, 3.4, 3.4, "A")
    g.rect(4, 4, 11, 6, "A")
    g.oval(4, 7, 1.2, 1.2, "K")
    g.path([(3, 3), (5, 1), (8, 0)], "R")


@_item("feather")
def feather(g):
    g.poly([(1, 10), (3, 4), (9, 0), (11, 1), (8, 7), (3, 10)], "R")
    g.line(0, 11, 9, 2, "H")
    g.dots([(6, 8), (4, 5)], "r")


@_item("loaded_dice")
def loaded_dice(g):
    g.rect(0, 4, 6, 10, "H")
    g.dots([(1, 5), (5, 5), (3, 7), (1, 9), (5, 9)], "K")
    g.rect(6, 0, 11, 5, "R")
    g.dots([(7, 1), (10, 4), (10, 1), (7, 4)], "H")


@_item("whetstone")
def whetstone(g):
    g.poly([(0, 8), (8, 3), (12, 6), (4, 11)], "T")
    g.line(1, 8, 8, 4, "H")
    g.dots([(9, 1), (10, 0), (11, 2), (7, 1)], "G")


@_item("spectacles")
def spectacles(g):
    g.oval(2.5, 6, 2.6, 2.6, "G")
    g.oval(8.5, 6, 2.6, 2.6, "G")
    g.rect(2, 5, 3, 7, "C")
    g.rect(8, 5, 9, 7, "C")
    g.dots([(5, 5), (6, 5)], "G")
    g.dots([(2, 5), (8, 5)], "H")


@_item("bandages")
def bandages(g):
    g.oval(5, 6, 4.6, 4.6, "N")
    g.oval(5, 6, 1.4, 1.4, "n")
    g.path([(1, 4), (5, 3), (9, 5)], "n")
    g.line(9, 10, 11, 11, "N", 1)
    g.rect(4, 1, 6, 2, "R")


@_item("pressed_flower")
def pressed_flower(g):
    g.dots([(5, 1), (5, 2), (3, 3), (7, 3), (2, 4), (8, 4), (5, 6), (4, 6), (6, 6)], "E")
    g.oval(5, 4, 3, 2.8, "E")
    g.oval(5, 4, 1, 1, "G")
    g.line(5, 7, 6, 11, "V")
    g.dots([(4, 9), (3, 8), (7, 9), (8, 8)], "V")


@_item("diary")
def diary(g):
    g.rect(1, 3, 9, 11, "r")
    g.rect(3, 4, 8, 10, "N")
    g.line(4, 6, 7, 6, "K")
    g.line(4, 8, 6, 8, "K")
    g.poly([(8, 5), (12, 5), (10, 0)], "R")
    g.dots([(10, 4), (10, 3)], "G")


@_item("cats_tooth")
def cats_tooth(g):
    g.poly([(3, 3), (9, 3), (8, 7), (5, 11), (4, 7)], "N")
    g.rect(3, 2, 8, 3, "G")
    g.path([(3, 1), (1, 0)], "D")
    g.path([(8, 1), (10, 0)], "D")
    g.line(5, 4, 5, 8, "H")


@_item("black_candle")
def black_candle(g):
    g.rect(3, 5, 7, 11, "D")
    g.rect(3, 5, 3, 10, "F")
    g.dots([(2, 11), (8, 11), (8, 10)], "D")
    g.poly([(3, 4), (7, 4), (5, -1)], "P")
    g.dot(5, 3, "H")


@_item("drawing")
def drawing(g):
    g.rect(1, 1, 10, 11, "N")
    g.oval(5, 4, 1.5, 1.5, "R")
    g.line(5, 5, 5, 8, "B")
    g.line(3, 6, 8, 6, "B")
    g.dots([(4, 9), (6, 9), (9, 8), (9, 7), (2, 8), (2, 7)], "B")
    g.dot(9, 2, "G")


@_item("pocket_anvil")
def pocket_anvil(g):
    g.rect(3, 3, 10, 5, "A")
    g.poly([(0, 3), (4, 3), (4, 6)], "A")
    g.rect(5, 6, 8, 8, "a")
    g.rect(3, 9, 10, 10, "A")
    g.line(3, 3, 10, 3, "H")


@_item("chalk")
def chalk(g):
    g.line(1, 9, 7, 3, "C", 3)
    g.dots([(1, 9), (2, 9)], "H")
    g.line(5, 11, 11, 10, "C")
    g.dots([(9, 8), (11, 7)], "H")


@_item("lute")
def lute(g):
    g.oval(4, 8, 3.6, 3.2, "Y")
    g.oval(4, 8, 1, 1, "K")
    g.line(6, 6, 10, 1, "W", 2)
    g.dots([(10, 0), (11, 3), (9, 0)], "G")
    g.dots([(2, 7), (3, 6), (2, 9)], "w")


@_item("tuning_fork")
def tuning_fork(g):
    g.line(2, 0, 2, 5, "A", 2)
    g.line(8, 0, 8, 5, "A", 2)
    g.path([(2, 5), (5, 7), (8, 5)], "A", 2)
    g.line(5, 7, 5, 11, "A", 2)
    g.dots([(2, 0), (8, 0), (5, 9)], "H")


@_item("dancing_shoes")
def dancing_shoes(g):
    g.poly([(0, 5), (3, 4), (5, 7), (8, 8), (8, 10), (0, 10)], "R")
    g.poly([(4, 1), (7, 0), (9, 3), (12, 4), (12, 6), (5, 6)], "R")
    g.dots([(4, 8), (8, 4)], "G")
    g.line(0, 10, 7, 10, "r")


@_item("glove")
def glove(g):
    g.poly([(2, 11), (8, 11), (9, 5), (2, 5)], "W")
    g.line(2, 1, 2, 6, "W", 2)
    g.line(4, 0, 4, 5, "W", 2)
    g.line(6, 0, 6, 5, "W", 2)
    g.line(8, 2, 8, 6, "W", 1)
    g.line(9, 8, 11, 5, "W", 2)
    g.rect(2, 10, 8, 11, "G")


@_item("love_letter")
def love_letter(g):
    g.rect(0, 3, 11, 10, "N")
    g.path([(0, 3), (5, 7), (11, 3)], "n")
    g.oval(5.5, 7, 1.8, 1.8, "R")
    g.dot(5, 6, "H")


@_item("silver_buttons")
def silver_buttons(g):
    g.oval(3, 3, 2.6, 2.6, "A")
    g.oval(8.5, 5.5, 2.6, 2.6, "A")
    g.oval(4, 9, 2.4, 2.4, "A")
    g.dots([(2, 2), (8, 4), (3, 8)], "H")
    g.dots([(3, 3), (9, 6), (4, 9)], "K")


@_item("collar")
def collar(g):
    g.oval(5.5, 5, 5.4, 4.4, "R")
    g.oval(5.5, 4.5, 3.6, 2.6, ".")
    g.oval(5.5, 9.5, 2, 2, "G")
    g.dot(5, 9, "H")


@_item("treats")
def treats(g):
    g.poly([(2, 4), (9, 4), (11, 9), (9, 12), (2, 12), (0, 9)], "W")
    g.rect(3, 3, 8, 4, "R")
    g.path([(3, 2), (4, 0), (6, 2), (8, 0)], "E", 1)
    g.dots([(4, 8), (7, 9)], "Y")


@_item("old_horn")
def old_horn(g):
    g.path([(1, 3), (3, 7), (7, 9)], "Y", 2)
    g.poly([(6, 7), (11, 3), (12, 11), (7, 11)], "Y")
    g.line(11, 4, 11, 10, "G")
    g.dots([(1, 2), (2, 2)], "H")
    g.dots([(3, 6), (5, 8)], "y")


@_item("spade")
def spade(g):
    g.line(10, 0, 6, 5, "W", 2)
    g.poly([(3, 4), (8, 8), (5, 11), (0, 12), (0, 8)], "A")
    g.line(1, 9, 4, 6, "H")
    g.line(9, 0, 11, 2, "W")


@_item("coffin_nail")
def coffin_nail(g):
    g.rect(1, 1, 5, 2, "A")
    g.line(3, 2, 9, 9, "A", 2)
    g.dots([(10, 11), (11, 11)], "A")
    g.line(3, 3, 8, 8, "H")


@_item("grave_lantern")
def grave_lantern(g):
    g.path([(3, 2), (5, 0), (7, 2)], "D")
    g.rect(2, 2, 8, 3, "D")
    g.rect(2, 4, 8, 9, "G")
    g.oval(5, 7, 1.5, 2, "H")
    g.rect(1, 10, 9, 11, "D")
    g.dots([(2, 5), (8, 5), (2, 8), (8, 8)], "D")
