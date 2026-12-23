#!/usr/bin/env python3
"""Plays the score in tools/music/songs.py and writes each layer to assets/music/<song>_<layer>.ogg.

Needs numpy, scipy, soundfile, pyloudnorm and ffmpeg, and a copy of the VSCO 2 orchestra (CC0, 2 GB):
    git clone --depth 1 https://github.com/sgossner/VSCO-2-CE vsco
    VSCO=vsco python3 tools/gen_music.py [--mix folder] [song ...]
--mix also writes every song with all its layers together, to listen to."""
import os
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor

import numpy as np
import pyloudnorm
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "music"))
import songs  # noqa: E402
from orchestra import RATE  # noqa: E402

OUT = os.path.join(HERE, "..", "assets", "music")
LOUDNESS = -18.0  # LUFS, with every layer playing
PEAK = 0.89
QUALITY = "2"


def ogg(path, sound):
    raw = sound.astype("<f4").tobytes()
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", "2", "-i", "-", "-map_metadata", "-1", "-fflags", "+bitexact",
                    "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", QUALITY, path], input=raw, check=True)


def make(name, mix):
    song, balance = getattr(songs, name)()
    stems = song.render(songs.band(), balance)
    whole = sum(stems.values())
    gain = 10 ** ((LOUDNESS - pyloudnorm.Meter(RATE).integrated_loudness(whole)) / 20)
    gain = min(gain, PEAK / np.abs(whole).max())
    for stem, sound in stems.items():
        ogg(os.path.join(OUT, f"{name}_{stem}.ogg"), sound * gain)
    if mix:
        ogg(os.path.join(mix, f"{name}.ogg"), whole * gain)
    heard = {k: round(float(pyloudnorm.Meter(RATE).integrated_loudness(v * gain)), 1) for k, v in stems.items()}
    return f"{name}: {len(whole) / RATE:.1f} s, peak {np.abs(whole * gain).max():.2f}, LUFS {heard}"


if __name__ == "__main__":
    args = sys.argv[1:]
    folder = args.pop(args.index("--mix") + 1) if "--mix" in args else None
    names = [a for a in args if a != "--mix"] or [f.__name__ for f in songs.SONGS]
    os.makedirs(OUT, exist_ok=True)
    if folder:
        os.makedirs(folder, exist_ok=True)
    with ProcessPoolExecutor(4) as pool:
        for line in pool.map(make, names, [folder] * len(names)):
            print(line, flush=True)
