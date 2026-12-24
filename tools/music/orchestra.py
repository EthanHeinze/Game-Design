"""Turns written notes into sound, using the free VSCO 2 orchestra recordings.

An Instrument is a folder of recordings, one per pitch and loudness. A Song is a set of stems, which are layers
of equal length that the game fades in and out while they all loop together.
"""
import os
import re
import zlib
from functools import lru_cache

import numpy as np
import soundfile as sf
from scipy.signal import butter, fftconvolve, sosfilt

RATE = 44100
ROOT = os.environ.get("VSCO", "")
STEPS = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
LOUDNESS = ["ppp", "pp", "p", "mp", "mf", "f", "ff", "fff"]
LEVEL = 0.1  # every recording is brought to this loudness, and then played as loud as the note asks


def pitch(name):
    """MIDI number of a note such as F#4 or Bb3."""
    step, sign, octave = re.fullmatch(r"([A-G])([#b]?)(-?\d)", name).groups()
    return STEPS[step] + {"": 0, "#": 1, "b": -1}[sign] + 12 * (int(octave) + 1)


@lru_cache(maxsize=None)
def _recording(path, held):
    """One recording from the moment it speaks, at the common loudness."""
    x, rate = sf.read(path, always_2d=True, dtype="float32")
    assert rate == RATE, path
    x = np.repeat(x, 2, axis=1) if x.shape[1] == 1 else x[:, :2]
    block = 220
    env = np.sqrt((x[: len(x) // block * block] ** 2).mean(1).reshape(-1, block).mean(1))
    body = np.sort(env)[int(len(env) * 0.8)] if held else env.max()
    # Where it reaches half its strength, less the time a note takes to get there: so slow bows aren't late.
    start = max(0, int(np.argmax(env > body * 0.5)) * block - int((0.06 if held else 0.012) * RATE))
    x = x[start:]
    part = x[4000:48000] if held else x[: int(0.2 * RATE)]
    return x * (LEVEL / max(1e-5, float(np.sqrt((part**2).mean()))))


@lru_cache(maxsize=None)
def _tuning(path, held, note):
    """How far, in semitones, a recording is from the note it is named after."""
    x = _recording(path, held)[int(0.08 * RATE) : int(0.7 * RATE)].mean(1)
    power = np.abs(np.fft.rfft(x * np.hanning(len(x)), 1 << 18))
    hertz = np.fft.rfftfreq(1 << 18, 1 / RATE)
    best = (0.0, 0.0)
    for partial in (1, 2, 3, 4):
        want = 440 * 2 ** ((note - 69) / 12) * partial
        near = np.flatnonzero((hertz > want * 2 ** (-0.7 / 12)) & (hertz < want * 2 ** (0.7 / 12)))
        top = near[np.argmax(power[near])]
        best = max(best, (float(power[top]), float(12 * np.log2(hertz[top] / want))))
    return best[1]


class Instrument:
    """`octave` corrects folders that name their notes an octave low. `held` notes last as long as written;
    others ring for as long as they were recorded, unless `ring` seconds cuts them short."""

    tuned = True

    def __init__(self, folder, octave=12, held=True, release=0.16, ring=9.0, gain=1.0, pan=0.0, room=0.3, low=None, high=None):
        self.held, self.release, self.ring = held, release, ring
        self.gain, self.pan, self.room, self.low, self.high = gain, pan, room, low, high
        self.notes = {}
        for f in sorted(os.listdir(os.path.join(ROOT, folder))):
            found = re.findall(r"_([A-G]#?)(\d)", f)
            if not f.endswith(".wav") or not found:
                continue
            at = pitch(found[-1][0] + found[-1][1]) + octave
            layer = re.search(r"_v(\d)", f)
            word = re.search(r"_(p+|mp|mf|f+)[_.]", f)
            loud = int(layer.group(1)) if layer else LOUDNESS.index(word.group(1)) if word else 0
            self.notes.setdefault(at, {}).setdefault(loud, []).append(os.path.join(ROOT, folder, f))

    def sound(self, note, seconds, loud, turn):
        at = min(self.notes, key=lambda p: (abs(p - note), p))
        layers = sorted(self.notes[at])
        takes = self.notes[at][layers[min(len(layers) - 1, int(loud * len(layers)))]]
        take = takes[turn % len(takes)]
        x = _recording(take, self.held)
        step = 2 ** ((note - at - (_tuning(take, self.held, at) if self.tuned else 0)) / 12)
        lasts = seconds + self.release if self.held else min(self.ring, len(x) / RATE / step)
        n = min(int(lasts * RATE), int((len(x) - 2) / step))
        where = np.arange(n) * step
        i = where.astype(int)
        frac = (where - i)[:, None].astype("float32")
        y = x[i] * (1 - frac) + x[i + 1] * frac
        out = min(n, int(self.release * RATE))
        y[n - out :] *= (np.cos(np.linspace(0, np.pi, out)) * 0.5 + 0.5)[:, None]
        if self.held:
            into = min(n, int(0.035 * RATE))
            y[:into] *= np.linspace(0, 1, into)[:, None]
        return y


class Timpani(Instrument):
    """Five drums, which the recordings number rather than name. The pitches were measured."""

    tuned = False

    PITCHES = {1: 41.9, 2: 46.9, 3: 49.3, 4: 52.4, 5: 54.6}

    def __init__(self, **how):
        self.notes = {}
        super().__init__("Percussion/Timpani", held=False, **how)
        for f in sorted(os.listdir(os.path.join(ROOT, "Percussion/Timpani"))):
            found = re.match(r"Timpani(\d)_Hit_v(\d)", f)
            if found:
                at = self.PITCHES[int(found.group(1))]
                self.notes.setdefault(at, {}).setdefault(int(found.group(2)), []).append(os.path.join(ROOT, "Percussion/Timpani", f))


class Drum:
    """Hits with no pitch. `files` are takes of one hit, from soft to loud."""

    def __init__(self, *files, gain=1.0, pan=0.0, room=0.25, ring=3.0, low=None, high=None):
        self.files = [os.path.join(ROOT, f) for f in files]
        self.gain, self.pan, self.room, self.ring, self.low, self.high = gain, pan, room, ring, low, high
        self.held = False

    def sound(self, _note, _seconds, loud, _turn):
        x = _recording(self.files[min(len(self.files) - 1, int(loud * len(self.files)))], False)
        y = x[: int(self.ring * RATE)].copy()
        out = min(len(y), int(0.1 * RATE))
        y[len(y) - out :] *= np.linspace(1, 0, out)[:, None]
        return y


@lru_cache(maxsize=1)
def _hall():
    """The echo of a wooden hall: noise that dies away, the high part sooner."""
    rng = np.random.default_rng(7)
    n = int(2.4 * RATE)
    t = np.arange(n)[:, None] / RATE
    noise = rng.standard_normal((n, 2))
    out = np.zeros((n, 2))
    for lo, hi, dies in [(120, 700, 2.1), (700, 2500, 1.7), (2500, 7000, 0.9)]:
        out += sosfilt(butter(2, [lo, hi], "band", fs=RATE, output="sos"), noise, axis=0) * 10 ** (-3 * t / dies)
    out[: int(0.012 * RATE)] = 0
    out *= np.minimum(1, t / 0.03)
    return out / np.sqrt((out**2).sum(0))


class Song:
    """`beats` to a bar, at `tempo` beats a minute, `bars` long. Whatever rings on past the end is laid over the
    start, so that the loop has no seam."""

    def __init__(self, name, tempo, beats, bars, swing=0.0):
        self.name, self.beat, self.beats, self.bars, self.swing = name, 60.0 / tempo, beats, bars, swing
        self.length = round(beats * bars * self.beat * RATE)
        self.stems = {}

    def _add(self, stem, who, at, note, long, loud):
        self.stems.setdefault(stem, {}).setdefault(who, []).append((at, note, long, loud))

    def tune(self, stem, who, bar, text, loud=0.6, up=0, touch=1.0):
        """Writes a line from `bar` (the first is 1). `D5/2` is D5 for two beats, `-` a rest, `D5+G5` both at once,
        `!` a louder note. Each bar is checked for length."""
        at = (bar - 1) * self.beats
        for i, bar_text in enumerate(text.split("|")):
            total = 0.0
            for word in bar_text.split():
                names, long = word.rstrip("!").split("/")
                long = float(long)
                if names != "-":
                    for name in names.split("+"):
                        self._add(stem, who, at + total, pitch(name) + up, long * touch, min(1.0, loud * (1.3 if word.endswith("!") else 1.0)))
                total += long
            assert abs(total - self.beats) < 1e-6, f"{self.name}: bar {bar + i} has {total} beats: {bar_text}"
            at += self.beats

    def beat_out(self, stem, who, bars, hits, loud=0.6):
        """The same hits in each of `bars`. `hits` are pairs of beat and loudness."""
        for bar in bars:
            for at, much in hits:
                self._add(stem, who, (bar - 1) * self.beats + at, 60, 1, loud * much)

    def render(self, band, balance):
        """Every stem as sound. `balance` is how loud each stem is."""
        out = {}
        tail = 5 * RATE
        for stem, parts in self.stems.items():
            dry = np.zeros((self.length + tail, 2))
            wet = np.zeros((self.length + tail, 2))
            for who, notes in parts.items():
                player = band[who]
                line = np.zeros((self.length + tail, 2), "float32")
                rng = np.random.default_rng(zlib.crc32(f"{self.name}{stem}{who}".encode()))
                for turn, (at, note, long, loud) in enumerate(sorted(notes)):
                    # People are never exactly together, nor exactly as loud each time.
                    late = rng.normal(0, 0.006) - (0.045 if player.held else 0.0)
                    loud = float(np.clip(loud * rng.normal(1, 0.05), 0.05, 1))
                    y = player.sound(note, long * self.beat, loud, turn) * (loud**1.4 * player.gain)
                    start = int((at * self.beat + late) * RATE) % self.length
                    end = min(len(line), start + len(y))
                    line[start:end] += y[: end - start]
                for cut, kind in [(player.low, "highpass"), (player.high, "lowpass")]:
                    if cut:
                        line = sosfilt(butter(2, cut, kind, fs=RATE, output="sos"), line, axis=0)
                angle = (player.pan + 1) * np.pi / 4
                line = line * [np.cos(angle) * 1.414, np.sin(angle) * 1.414]
                dry += line * (1 - player.room * 0.4)
                wet += line * player.room
            both = dry + fftconvolve(wet, _hall(), axes=0)[: len(wet)]
            both[:tail] += both[self.length :]
            out[stem] = sosfilt(butter(2, 32, "highpass", fs=RATE, output="sos"), both[: self.length], axis=0) * balance[stem]
        return out
