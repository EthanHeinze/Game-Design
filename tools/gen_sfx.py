"""Synthesises every sound effect into assets/sfx/. Original sounds, no samples.
Usage: python3 tools/gen_sfx.py   (needs numpy)

Each sound is one function returning a float array. The palette is wood, paper, bells and soft
chimes, with most of the energy above 200 Hz so it still reads on a phone speaker.
Which sound plays when is decided in scripts/ui/sfx.gd and the screens.
"""
import os
import wave
import zlib

import numpy as np

RATE = 32000
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "sfx")
SOUNDS = {}
rng = np.random.default_rng(1)


def sound(peak=0.5):
    """Registers a function as a sound, normalised to `peak` (0 to 1)."""
    def wrap(fn):
        SOUNDS[fn.__name__] = (fn, peak)
        return fn
    return wrap


# ------------------------------------------------------------------ building blocks

def t_(dur):
    return np.arange(int(dur * RATE)) / RATE


def env(dur, attack=0.003, curve=5.0):
    """Quick attack, exponential decay that reaches silence at `dur`."""
    t = t_(dur)
    e = np.exp(-curve * t / dur) - np.exp(-curve)
    return e / (1 - np.exp(-curve)) * np.minimum(1, t / attack)


def swell(dur, peak_at=0.5):
    """Rises to a peak part way through and falls again."""
    x = t_(dur) / dur
    return np.where(x < peak_at, x / peak_at, (1 - x) / (1 - peak_at)) ** 2


def tone(f0, dur, f1=None, shape="sine", curve=5.0, attack=0.003):
    """A note that can slide from f0 to f1."""
    t = t_(dur)
    freq = np.full(t.size, float(f0)) if f1 is None else f0 * (f1 / f0) ** (t / dur)
    phase = 2 * np.pi * np.cumsum(freq) / RATE
    wave_ = np.sin(phase)
    if shape == "tri":
        wave_ = 2 / np.pi * np.arcsin(wave_)
    elif shape == "square": # rounded off, so it isn't harsh
        wave_ = np.tanh(3 * wave_)
    return wave_ * env(dur, attack, curve)


def bell(f, dur, bright=1.0):
    """Struck metal: partials that don't line up, the high ones dying first."""
    out = np.zeros(int(dur * RATE))
    for ratio, level, life in [(1, 1, 1), (2.0, .5, .7), (2.76, .35 * bright, .5), (5.4, .2 * bright, .25)]:
        if f * ratio < RATE * .45:
            put(out, tone(f * ratio, dur * life), 0, level)
    return out


def pluck(f, dur):
    """Soft chime, for magic and menus."""
    t = t_(dur)
    return np.sin(2 * np.pi * f * t + 1.6 * env(dur, .001, 14) * np.sin(4 * np.pi * f * t)) * env(dur)


def noise(dur, low, high, sweep=None):
    """Noise between two frequencies. `sweep` = (low, high) to end on, crossfaded."""
    n = int(dur * RATE)

    def band(lo, hi):
        spec = np.fft.rfft(rng.standard_normal(n))
        f = np.fft.rfftfreq(n, 1 / RATE)
        spec *= 1 / (1 + (lo / np.maximum(f, 1)) ** 4) / (1 + (f / hi) ** 4)
        b = np.fft.irfft(spec, n)
        return b / (np.abs(b).max() + 1e-9)
    out = band(low, high)
    if sweep:
        x = np.linspace(0, 1, n)
        out = out * (1 - x) + band(*sweep) * x
    return out


def hit(dur, low, high, curve=7.0):
    return noise(dur, low, high) * env(dur, .001, curve)


def put(base, part, at=0.0, level=1.0):
    """Adds `part` into `base` in place, cutting off anything past the end."""
    i = int(at * RATE)
    n = min(part.size, base.size - i)
    if n > 0:
        base[i:i + n] += part[:n] * level


def mix(dur, *parts):
    """parts: (samples, start time, level)"""
    out = np.zeros(int(dur * RATE))
    for part, at, level in parts:
        put(out, part, at, level)
    return out


def notes(freqs, gap, dur, voice=pluck):
    return mix(gap * (len(freqs) - 1) + dur, *[(voice(f, dur), i * gap, 1) for i, f in enumerate(freqs)])


def grains(dur, count, low, high, size=.012):
    """A crackle of tiny clicks: paper, fire, rubble."""
    out = np.zeros(int(dur * RATE))
    for at in np.sort(rng.uniform(0, dur - size * 2, count)):
        put(out, hit(size, low, high), at, rng.uniform(.3, 1))
    return out


def echo(x, delay=.09, level=.3, times=3):
    out = np.zeros(x.size + int(delay * times * RATE))
    for i in range(times + 1):
        put(out, x, i * delay, level ** i)
    return out


C4, D4, E4, G4, A4 = 261.6, 293.7, 329.6, 392.0, 440.0
C5, D5, E5, F5, G5, A5, B5 = 523.3, 587.3, 659.3, 698.5, 784.0, 880.0, 987.8
C6, D6, E6, G6, A6 = 1046.5, 1174.7, 1318.5, 1568.0, 1760.0


# ------------------------------------------------------------------ menus

@sound(.12)
def hover(): return mix(.05, (tone(900, .05, 1050, "tri"), 0, 1), (hit(.015, 2000, 6000), 0, .3))

@sound(.42)
def click(): return mix(.10, (tone(520, .09, 330, "tri", 6), 0, 1), (hit(.02, 1200, 6000), 0, .7))

@sound(.42)
def confirm(): return mix(.32, (hit(.02, 1200, 6000), 0, .5), (pluck(G5, .16), 0, .8), (pluck(C6, .25), .06, 1))

@sound(.38)
def back(): return mix(.20, (hit(.02, 900, 4000), 0, .5), (tone(E5, .10, None, "tri"), 0, .9), (tone(A4, .13, None, "tri"), .06, 1))

@sound(.32)
def denied(): return mix(.20, (tone(330, .08, 300, "square"), 0, 1), (tone(277, .11, 247, "square"), .085, 1))

@sound(.22)
def whoosh(): return noise(.26, 300, 1200, (900, 4500)) * swell(.26, .45)

@sound(.34)
def page(): return mix(.30, (noise(.24, 1200, 5000, (2500, 9000)) * swell(.24, .35), 0, 1), (grains(.2, 14, 2500, 9000), .02, .6), (hit(.05, 400, 1500), .2, .5))

@sound(.38)
def deck_open(): return mix(.36, *[(hit(.035, 1200, 6000), i * .032, .5 + i * .06) for i in range(8)], (pluck(G5, .12), .24, .35))

@sound(.38)
def deck_close(): return mix(.24, *[(hit(.03, 1000, 5000), i * .024, 1 - i * .1) for i in range(5)], (tone(240, .09, 160, "tri"), .13, 1))


# ------------------------------------------------------------------ cards

@sound(.16)
def card_hover(): return mix(.07, (hit(.05, 2200, 8000), 0, 1), (tone(700, .05, 820, "tri"), 0, .3))

@sound(.40)
def card_select(): return mix(.20, (hit(.05, 1500, 7000), 0, .7), (tone(C5, .08, G5, "tri"), 0, .8), (pluck(C6, .13), .06, .6))

@sound(.36)
def card_cancel(): return mix(.16, (tone(G5, .10, C5, "tri"), 0, .8), (hit(.05, 900, 4000), .07, .8))

@sound(.46)
def card_play(): return mix(.24, (noise(.13, 900, 3500, (2500, 9000)) * swell(.13, .6), 0, .7), (hit(.05, 500, 4000), .11, 1), (tone(330, .10, 200, "tri"), .11, .9))

@sound(.26)
def card_deal(): return mix(.10, (noise(.07, 1800, 6000, (3000, 9000)) * swell(.07, .5), 0, .8), (hit(.03, 900, 5000), .05, 1))

@sound(.32)
def card_discard(): return mix(.26, *[(hit(.05, 1500 - i * 150, 6000), i * .035, 1 - i * .12) for i in range(5)])

@sound(.44)
def card_gain(): return mix(.60, (hit(.05, 1200, 6000), 0, .6), (notes([C5, E5, G5, C6], .06, .36), .03, .8))

@sound(.44)
def card_upgrade(): return mix(.80, (bell(880, .35), 0, .7), (bell(1320, .55), .15, .8), (hit(.03, 2500, 9000), 0, .8), (hit(.03, 2500, 9000), .15, .8), (notes([C6, E6, G6], .05, .25), .3, .3))

@sound(.42)
def card_remove(): return mix(.42, (noise(.3, 2500, 9000, (700, 3000)) * env(.3, .01, 3), 0, .7), (grains(.34, 40, 2000, 9000), 0, .9), (tone(300, .3, 110, "tri"), .06, .5))


# ------------------------------------------------------------------ campaign

@sound(.38)
def footsteps(): return mix(.52, *[(mix(.1, (hit(.07, 250, 1500), 0, 1), (tone(320, .07, 210, "tri"), 0, .8)), i * .13, 1 - i * .12) for i in range(4)])

@sound(.42)
def coins(): return mix(.46, *[(bell(f, .22, 1.4), at, lv) for f, at, lv in [(2100, 0, .7), (2650, .05, .8), (2350, .11, .7), (3150, .17, 1)]])

@sound(.42)
def rest(): return mix(1.1, (grains(1.0, 34, 1200, 6000), 0, .45), (notes([C5, G4, E5], .16, .6), .05, .7), (noise(1.0, 250, 900) * swell(1.0, .3), 0, .25))

@sound(.46)
def release(): return echo(mix(.9, (notes([G4, C5, E5, G5, C6, E6], .075, .5), 0, .8), (noise(.8, 1500, 5000, (4000, 11000)) * swell(.8, .4), 0, .25)), .13, .35)

@sound(.48)
def bind(): return mix(.95, *[(bell(f, .2, 1.8), at, .55) for f, at in [(620, 0), (540, .09), (660, .17), (500, .26)]], (tone(230, .6, 116, "square", 4), .30, .6), (hit(.18, 300, 2500), .30, .9), (bell(233, .6), .32, .8))

@sound(.46)
def level_up(): return echo(mix(.8, (notes([C5, E5, G5], .08, .3), 0, .8), (bell(C6, .5), .24, .8), (bell(E6, .5), .24, .5)), .1, .25, 2)

@sound(.46)
def recruit(): return mix(1.0, (notes([G4, C5], .13, .4, lambda f, d: tone(f, d, None, "square", 3, .01)), 0, .5), (tone(E5, .65, None, "square", 3, .01), .26, .4), (tone(G5, .65, None, "tri", 3, .01), .26, .5), (tone(C5, .65, None, "tri", 3, .01), .26, .5))

@sound(.36)
def encounter(): return echo(mix(.7, (pluck(E5, .4), 0, .8), (pluck(B5, .5), .13, .8), (pluck(622.3, .45), .26, .6)), .12, .35)

@sound(.48)
def fight_start(): return mix(.75, (tone(247, .35, 165, "square"), 0, .5), (hit(.2, 200, 1800), 0, 1), (tone(247, .4, 165, "square"), .2, .6), (hit(.3, 200, 2500), .2, 1), (bell(392, .5, 1.6), .22, .5))

@sound(.48)
def boss_start(): return echo(mix(1.3, (bell(196, 1.3, 1.4), 0, 1), (bell(207.6, 1.2), .02, .6), (hit(.4, 150, 1200), 0, .7), (tone(98, 1.0, 92, "square", 3), .05, .35)), .18, .3, 2)

@sound(.48)
def victory(): return echo(mix(1.1, (notes([C5, C5, E5, G5], .11, .25, lambda f, d: tone(f, d, None, "square", 4)), 0, .35), (tone(C6, .7, None, "tri", 3), .44, .7), (tone(E5, .7, None, "tri", 3), .44, .5), (bell(G5, .7), .44, .5)), .12, .22, 2)

@sound(.46)
def defeat(): return echo(mix(1.3, (tone(A4, .45, None, "tri", 3), 0, .7), (tone(349.2, .45, None, "tri", 3), .26, .7), (tone(D4, .8, 277, "tri", 3), .52, .8), (bell(146.8, .8), .52, .6)), .16, .3, 2)


# ------------------------------------------------------------------ fights: turns and reactions

@sound(.36)
def your_turn(): return mix(.42, (pluck(D5, .18), 0, .8), (pluck(A5, .32), .09, 1))

@sound(.40)
def end_turn(): return mix(.32, (tone(A4, .12, None, "tri"), 0, .8), (tone(D4, .22, None, "tri"), .08, 1), (hit(.03, 800, 4000), 0, .6))

@sound(.40)
def foe_windup(): return mix(.42, (tone(220, .42, 380, "square", 2, .12), 0, .7), (noise(.42, 200, 700, (500, 1800)) * swell(.42, .7), 0, .8))

@sound(.50)
def rage(): return mix(1.0, (tone(190, 1.0, 480, "square", 2.5, .08), 0, .6), (tone(202, 1.0, 502, "square", 2.5, .08), 0, .5), (noise(1.0, 250, 1200, (700, 4000)) * swell(1.0, .3), 0, 1))

@sound(.30)
def windup(): return noise(.14, 350, 1200, (700, 2600)) * swell(.14, .75)

@sound(.34)
def dash(): return noise(.20, 700, 2800, (1600, 7000)) * swell(.20, .35)

@sound(.32)
def hop(): return mix(.20, (tone(260, .16, 520, "tri", 3), 0, .8), (noise(.18, 500, 2200) * swell(.18, .4), 0, .5))

@sound(.42)
def cast(): return mix(.36, (tone(E5, .28, B5, "tri", 3, .03), 0, .5), (notes([E5, B5, E6], .045, .2), .02, .6), (noise(.3, 2500, 8000) * swell(.3, .4), 0, .25))

@sound(.40)
def throw(): return mix(.22, (noise(.20, 1500, 6000, (600, 2500)) * swell(.20, .3), 0, .8), (tone(760, .18, 340, "tri", 3), 0, .5))

@sound(.42)
def summon(): return echo(mix(.55, (tone(196, .5, 392, "tri", 2, .15), 0, .8), (tone(294, .5, 587, "tri", 2, .15), 0, .5), (noise(.5, 800, 3000, (2500, 8000)) * swell(.5, .7), 0, .35)), .08, .3, 2)

@sound(.44)
def hero_hurt(): return mix(.20, (tone(300, .16, 130, "square", 5), 0, .7), (hit(.08, 400, 3000), 0, .9))

@sound(.48)
def hero_down(): return mix(.75, (tone(330, .5, 82, "tri", 3), 0, .9), (hit(.16, 200, 1500), .34, 1), (tone(120, .25, 70, "tri"), .34, 1))

@sound(.48)
def foe_defeat(): return echo(mix(1.0, (tone(220, .35, 90, "square", 4), 0, .5), (hit(.25, 300, 3000), 0, .8), (notes([E5, G5, B5, E6], .1, .5), .22, .6), (noise(.8, 1200, 4000, (4000, 11000)) * swell(.8, .4), .15, .25)), .12, .3, 2)


# ------------------------------------------------------------------ fights: one per effect strip in assets/fx

@sound(.50)
def fx_impact(): return mix(.20, (tone(260, .16, 90, "tri", 6), 0, 1), (hit(.10, 300, 3500), 0, .9))

@sound(.58)
def fx_heavy(): return mix(.48, (tone(330, .40, 95, "square", 5), 0, .7), (hit(.30, 150, 1800, 6), 0, 1), (hit(.05, 1500, 7000), 0, .6), (grains(.3, 12, 400, 2500), .1, .4))

@sound(.46)
def fx_slash(): return mix(.24, (noise(.10, 1800, 7000, (3500, 11000)) * swell(.10, .5), 0, .8), (hit(.13, 2500, 10000), .06, .9), (bell(2400, .16, 1.5), .06, .25), (tone(320, .09, 130, "tri"), .06, .7))

@sound(.46)
def fx_claw(): return mix(.26, *[(hit(.09, 1400 - i * 200, 7000), i * .035, 1) for i in range(3)], (tone(240, .13, 90, "tri"), .07, .9))

@sound(.46)
def fx_fire(): return mix(.48, (noise(.44, 350, 2200, (900, 5000)) * env(.44, .03, 3.5), 0, 1), (grains(.42, 26, 1500, 7000), .03, .6))

@sound(.48)
def fx_rune(): return mix(.42, (bell(660, .38, 1.4), 0, .7), (tone(240, .14, 100, "tri"), 0, 1), (hit(.06, 500, 4000), 0, .8))

@sound(.46)
def fx_arcane(): return echo(mix(.36, (tone(1250, .3, 260, "tri", 4), 0, .7), (tone(1330, .3, 280, "sine", 4), 0, .5), (hit(.12, 400, 4000), 0, .7)), .06, .35, 2)

@sound(.46)
def fx_ink():
    drops = [(tone(f, .09, f * .45, "sine", 4), at, .8) for f, at in [(700, .03), (520, .08), (860, .13)]]
    return mix(.30, (hit(.16, 300, 1800), 0, 1), *drops)

@sound(.42)
def fx_paper(): return mix(.26, (grains(.24, 26, 2200, 9000), 0, 1), (hit(.12, 1200, 6000), 0, .8))

@sound(.44)
def fx_shield(): return mix(.34, (bell(520, .30, 1.6), 0, .8), (bell(780, .22, 1.2), .01, .5), (hit(.04, 700, 5000), 0, .9))

@sound(.42)
def fx_heal(): return echo(notes([G5, B5, D6, G6], .06, .3), .09, .25, 2)

@sound(.42)
def fx_buff(): return mix(.40, (tone(C5, .30, C6, "tri", 3, .02), 0, .5), (notes([C5, G5, C6], .07, .24), 0, .8))

@sound(.42)
def fx_debuff(): return mix(.42, (tone(E5, .38, 220, "tri", 3, .01), 0, .8), (tone(622.3, .38, 208, "tri", 3, .01), .02, .6))

@sound(.55)
def fx_blocked(): return mix(.34, (hit(.10, 260, 1500, 6), 0, 1), (tone(300, .16, 190, "tri", 6), 0, .9), (bell(392, .32, 1.3), .004, .55), (hit(.03, 1500, 6000), 0, .6))

@sound(.50)
def fx_break(): return mix(.44, (hit(.09, 300, 2400, 6), 0, 1), (tone(420, .18, 170, "tri", 5), 0, .7), (grains(.36, 26, 1500, 7000, .02), .03, .8), (bell(1240, .22, 1.6), .03, .3), (bell(930, .24, 1.6), .08, .25))

@sound(.60)
def fx_last(): return mix(1.1, (hit(.22, 220, 1600, 5), 0, 1), (tone(330, .34, 110, "tri", 4), 0, 1), (hit(.05, 1200, 7000), 0, .7), (bell(D5, 1.0, .7), .10, .35), (bell(A5, .9, .6), .13, .22))

@sound(.40)
def fx_bloom(): return mix(.80, *[(hit(.03, 700, 3200), i * .055, .35) for i in range(5)], *[(pluck(f, .42), .05 + i * .06, .8) for i, f in enumerate([D5, G5, A5, D6, 1480.0])])

@sound(.46)
def fx_wake(): return mix(3.0, *[(tone(f, 2.6, None, "tri", 2.2, .5), i * .10, .30) for i, f in enumerate([G4, D5, G5])],
    *[(bell(f, 1.5, .5), .25 + i * .21, .42) for i, f in enumerate([G5, A5, B5, D6, G6])], (noise(1.6, 1400, 5000, (3000, 9000)) * swell(1.6, .4), .1, .10))

@sound(.36)
def fx_sparkle(): return notes([E6, A6, 2093.0], .045, .22)


def main():
    os.makedirs(OUT, exist_ok=True)
    total = 0
    for name, (fn, peak) in SOUNDS.items():
        global rng
        rng = np.random.default_rng(zlib.crc32(name.encode())) # so editing one sound leaves the rest alone
        x = fn()
        x = x / np.abs(x).max() * peak
        fade = min(int(.006 * RATE), x.size)
        x[-fade:] *= np.linspace(1, 0, fade) # never end on a click
        data = (x * 32767).astype("<i2").tobytes()
        total += len(data)
        with wave.open(os.path.join(OUT, name + ".wav"), "wb") as f:
            f.setnchannels(1)
            f.setsampwidth(2)
            f.setframerate(RATE)
            f.writeframes(data)
    print("%d sounds, %d KB" % (len(SOUNDS), total // 1024))


if __name__ == "__main__":
    main()
