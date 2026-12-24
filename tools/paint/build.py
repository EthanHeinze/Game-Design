#!/usr/bin/env python3
"""Paints everything in assets/ except the sounds and fonts.

    python3 tools/paint/build.py              all of it (a few minutes)
    python3 tools/paint/build.py rigs scenes  only those sets
    python3 tools/paint/build.py warden queen only those characters

Needs: pip install skia-python numpy scipy pillow scikit-image
"""
import os
import sys
from concurrent.futures import ProcessPoolExecutor

sys.path.insert(0, os.path.dirname(__file__))
from PIL import Image

from rig import ROOT


def character(name):
    import pictures
    fig = getattr(pictures, name)()
    if fig.plan:
        fig.finish()
    size = fig.save()
    return f"{name}: rig {size[0]}x{size[1]}, {len(fig.parts)} parts"


def jobs():
    import brush
    import card_art
    import fx
    import people_art
    import pictures
    import scenes
    import things
    import ui
    sets = {
        "rigs": [(character, f.__name__) for f in pictures.HEROES + pictures.FOES] + [(character, "princess")],
        "scenes": [(scenes.build, n) for n in scenes.SCENES],
        "fx": [(fx.build, n) for n in fx.EFFECTS],
        "brush": [(brush.build, "")],
        "things": [(things.build, "")],
        "ui": [(ui.build, "")],
        "cards": [(card_art.build, str(n)) for n in card_art.SHEETS],
        "people": [(people_art.build, str(n)) for n in people_art.SHEETS],
    }
    return sets


def call(job):
    return job[0](job[1])


def main():
    sets = jobs()
    want = sys.argv[1:]
    todo = []
    for name, items in sets.items():
        for j in items:
            if not want or name in want or j[1] in want:
                todo.append(j)
    with ProcessPoolExecutor(max_workers=3) as pool:
        for line in pool.map(call, todo):
            print(line)


if __name__ == "__main__":
    main()
