#!/usr/bin/env python3
"""Paints everything in assets/ except the sounds and fonts.

    python3 tools/paint/build.py              all of it (about two minutes)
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
    import foes
    import heroes
    import ui
    fig = getattr(heroes if hasattr(heroes, name) and name != "odile" else foes, name)()
    is_foe = fig.half > 200
    size = fig.save()
    im = fig.picture()
    ui.portraits(name, im, fig, is_foe)
    return f"{name}: rig {size[0]}x{size[1]}, {len(fig.parts)} parts"


def jobs():
    import foes
    import heroes
    import fx
    import scenes
    import things
    import ui
    sets = {
        "rigs": [(character, f.__name__) for f in heroes.HEROES + foes.FOES],
        "scenes": [(scenes.build, n) for n in scenes.SCENES],
        "fx": [(fx.build, n) for n in fx.EFFECTS],
        "things": [(things.build, "")],
        "ui": [(ui.build, "")],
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
