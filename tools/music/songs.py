"""The score of The Hollowing. Every melody here was written for this game.

Everything grows from one small tune, Marigold's: a step up and then a long fall, as if falling asleep
(D E, down to A; C B, down to F#). Asleep, it falls. As people wake, the fall turns over and becomes a climb.
The title has it whole. The road walks to it, the fights hurry it in a minor key, and the Queen waltzes with it.
"""
from orchestra import Drum, Instrument, Song, Timpani

DRUMS = "VSCO 1 Percussion/drums/"
METAL = "VSCO 1 Percussion/varMetal/Cymbals/"


def band():
    I, S, W, B = Instrument, "Strings/", "Woodwinds/", "Brass/"
    return {
        "harp": I(S + "Harp", 0, False, gain=0.5, pan=-0.35, room=0.45, ring=5),
        "bells": I("Percussion/Glock", 12, False, gain=1.1, pan=0.3, room=0.6, ring=4),
        "marimba": I("Percussion/Marimba", 12, False, gain=0.9, pan=0.3, room=0.3, ring=2),
        "timpani": Timpani(gain=0.9, room=0.35, ring=3),
        "flute": I(W + "Flute/susvib", gain=0.7, pan=-0.12, room=0.5),
        "flute_short": I(W + "Flute/stac", held=False, gain=0.6, pan=-0.12, room=0.4),
        "oboe": I(W + "Oboe/Vib", gain=0.62, pan=0.12, room=0.45),
        "clarinet": I(W + "Clarinet/susLong", gain=0.6, pan=0.15, room=0.45),
        "bassoon": I(W + "Bassoon/vib", gain=0.55, pan=0.2, room=0.4),
        "bassoon_short": I(W + "Bassoon/stac", held=False, gain=0.6, pan=0.2, room=0.35),
        "horn": I(B + "F Horn/sus", gain=0.62, pan=-0.3, room=0.6),
        "horn_short": I(B + "F Horn/stac", held=False, gain=0.6, pan=-0.3, room=0.5),
        "trombone": I(B + "Tenor Trombone/stac", held=False, gain=0.75, pan=0.35, room=0.5),
        "tuba": I(B + "Tuba/stac", held=False, gain=0.6, pan=0.3, room=0.4),
        "solo_violin": I(S + "Solo Violin/Arco Vib", 0, gain=0.75, pan=-0.15, room=0.5),
        "violins": I(S + "Violin Section/susVib", gain=0.85, pan=-0.4, room=0.5, release=0.3),
        "violas": I(S + "Viola Section/susvib", gain=0.50, pan=0.2, room=0.5, release=0.3),
        "cellos": I(S + "Cello Section/susvib", gain=0.5, pan=0.4, room=0.45, release=0.3),
        "bass": I(S + "Solo Contrabass/SusVib", gain=0.55, pan=0.35, room=0.35, release=0.3),
        "violins_short": I(S + "Violin Section/Spic", held=False, gain=0.75, pan=-0.4, room=0.35, ring=0.8),
        "violas_short": I(S + "Viola Section/spic", held=False, gain=0.6, pan=0.15, room=0.35, ring=0.8),
        "cellos_short": I(S + "Cello Section/spic", held=False, gain=0.75, pan=0.35, room=0.3, ring=0.9),
        "bass_short": I(S + "Solo Contrabass/Spic", held=False, gain=0.7, pan=0.3, room=0.25, ring=1.0),
        "violins_pluck": I(S + "Violin Section/Pizz", held=False, gain=0.55, pan=-0.4, room=0.4),
        "violas_pluck": I(S + "Viola Section/pizz", held=False, gain=0.5, pan=0.15, room=0.4),
        "cellos_pluck": I(S + "Cello Section/pizzT", held=False, gain=0.65, pan=0.35, room=0.35),
        "bass_pluck": I(S + "Solo Contrabass/Pizz", held=False, gain=0.8, pan=0.2, room=0.3, ring=2),
        "violins_shiver": I(S + "Violin Section/Trem", gain=0.75, pan=-0.4, room=0.5, release=0.3),
        "violas_shiver": I(S + "Viola Section/trem", gain=0.62, pan=0.2, room=0.5, release=0.3),
        "big_drum": Drum(DRUMS + "bass/bdrum_p_1.wav", DRUMS + "bass/bdrum_mp_1.wav", DRUMS + "bass/bdrum_f_1.wav", DRUMS + "bass/bdrum_ff_1.wav", gain=1.0, room=0.35, ring=2),
        "drum_low": Drum(*[DRUMS + "tenor/tenor_lower/tenor_%s_1.wav" % l for l in ["pp", "mp", "mf", "f"]], gain=0.8, pan=0.25, ring=1.2),
        "drum_high": Drum(*[DRUMS + "tenor/tenor_higher/tenorH_%s_1.wav" % l for l in ["pp", "p", "mp", "mf", "f"]], gain=0.5, pan=-0.25, ring=1.2),
        "march": Drum(*[DRUMS + "snare/drum3_marching/snare3_%s_1.wav" % l for l in ["ppp", "pp", "p", "mp", "f"]], gain=0.55, pan=-0.1, room=0.35, ring=1),
        "log_low": Drum(*["Percussion/LogDrumLo_MedM_v%d_rr1_Sum.wav" % v for v in [1, 2, 3]], gain=0.75, pan=0.35, ring=1),
        "log_high": Drum(*["Percussion/LogDrumHi_MedM_v%d_rr1_Sum.wav" % v for v in [1, 2, 3]], gain=0.8, pan=-0.35, ring=1),
        "tambourine": Drum(*["Percussion/Tamb1-Hit_v%d_rr1_Sum.wav" % v for v in [1, 2]], gain=0.42, pan=0.4, ring=1),
        "triangle": Drum("Percussion/Triangle3-Hit_v1_rr1_Sum.wav", gain=0.35, pan=-0.5, room=0.6, ring=3),
        "cymbal": Drum(METAL + "susp/susp_hit_softmall_p.wav", METAL + "susp/susp_hit_softmall_mp.wav", METAL + "susp/susp_hit_softmall_f.wav", gain=0.7, pan=-0.2, room=0.5, ring=5),
        "crash": Drum(METAL + "clash/crash_hit_mp_loose.wav", METAL + "clash/crash_hit_ff_loose.wav", gain=0.6, pan=0.1, room=0.5, ring=4),
    }


def title():
    """Marigold's tune. `quiet` is harp and one voice: also what plays at the campfire. `full` is everybody."""
    s = Song("title", 80, 3, 32)
    q, f = "quiet", "full"
    # Harp: a rocking figure under everything.
    rock = {
        "G": "G2 D3 G3 B3 G3 D3", "D/F#": "F#2 D3 A3 D4 A3 D3", "Am": "A2 E3 A3 C4 A3 E3", "Bm": "B2 F#3 B3 D4 B3 F#3",
        "Em": "E2 B2 G3 B3 G3 B2", "C": "C3 G3 C4 E4 C4 G3", "G/B": "B2 G3 B3 D4 B3 G3", "D": "D3 A3 D4 F#4 D4 A3",
        "Dsus": "D3 A3 D4 G4 D4 A3", "F": "F2 C3 A3 C4 A3 C3", "AmD": "A2 E3 C4 D3 A3 F#3", "Gend": "G2 D3 G3 B3 D4 G4",
    }
    order = ("G D/F# Am Bm Em C G/B Dsus  G D/F# Am Bm C G/B AmD Gend "
             "Em Bm C G Am F Dsus D  G D/F# Am Bm C G/B AmD Gend").split()
    for i, name in enumerate(order):
        s.tune(q, "harp", i + 1, " ".join(n + "/.5" for n in rock[name].split()), 0.42 if i < 16 else 0.5)
    fall = "D5/2 E5/1 | A4/3 | C5/2 B4/1 | F#4/3 | B4/2 C5/1 | E5/3 | D5/2 B4/1 | D5/2 -/1"
    climb = "D5/2 E5/1 | A4/2 B4/1 | C5/2 E5/1 | F#5/3 | G5/2 E5/1 | D5/2 B4/1 | C5/1 B4/1 A4/1 | G4/2 -/1"
    far = "E5/1.5 F#5/.5 G5/1 | F#5/2 D5/1 | E5/1.5 D5/.5 B4/1 | D5/3 | C5/1.5 D5/.5 E5/1 | G5/2 E5/1 | E5/2 D5/1 | D5/2 -/1"
    s.tune(q, "flute", 1, fall, 0.5)
    s.tune(q, "clarinet", 9, climb, 0.5)
    s.tune(q, "oboe", 17, far, 0.5)
    s.tune(q, "flute", 25, climb, 0.6)
    s.tune(q, "bells", 25, "-/2 B5/1 | -/2 F#5/1 | -/2 E5/1 | -/2 B5/1 | -/2 C6/1 | -/2 G5/1 | -/3 | G5/1 D6/1 G6/1", 0.35, 12)
    s.tune(q, "bells", 7, "-/3 | A5/1 D6/1 -/1", 0.3, 12)
    # Strings and horns.
    s.tune(f, "cellos", 1, "G2/3 | F#2/3 | A2/3 | B2/3 | E3/3 | C3/3 | B2/3 | D3/3", 0.35)
    s.tune(f, "violas", 5, "G3/3 | G3/3 | G3/3 | A3/2 G3/1", 0.35)
    low = "G2/3 | F#2/3 | A2/3 | B2/3 | C3/3 | B2/3 | A2/1.5 D3/1.5 | G2/3"
    s.tune(f, "bass", 9, low, 0.4)
    s.tune(f, "cellos", 9, "B3/3 | A3/3 | G3/2 A3/1 | B3/2 A3/1 | G3/3 | G3/2 B3/1 | A3/1.5 F#3/1.5 | G3/3", 0.45)
    s.tune(f, "violas", 9, "D4/3 | D4/3 | E4/3 | D4/3 | E4/3 | D4/3 | C4/3 | B3/3", 0.4)
    s.tune(f, "violins", 13, "C5/2 G4/1 | G4/3 | E4/1.5 F#4/1.5 | D4/3", 0.4)
    s.tune(f, "bass", 17, "E2/3 | B2/3 | C3/3 | G2/3 | A2/3 | F2/3 | D3/3 | D3/3", 0.45)
    s.tune(f, "cellos", 17, "B3/2 E3/1 | D3/2 F#3/1 | E3/2 G3/1 | B3/3 | A3/2 G3/1 | A3/3 | A3/2 G3/1 | F#3/3", 0.5)
    s.tune(f, "violas", 17, "G4/3 | F#4/3 | E4/3 | D4/2 G4/1 | E4/3 | F4/3 | G4/3 | F#4/2 A4/1", 0.45)
    s.tune(f, "violins", 17, "B4/3 | B4/3 | G4/3 | G4/2 B4/1 | A4/3 | C5/3 | B4/3 | A4/1 B4/1 C5/1", 0.45)
    s.tune(f, "horn", 21, "E4/3 | F4/2 C4/1 | D4/3 | D4/3", 0.4)
    s.tune(f, "timpani", 24, "-/1 D3/.5 D3/.5 D3/.5 D3/.5", 0.35)
    s.beat_out(f, "cymbal", [25], [(0, 1)], 0.5)
    s.tune(f, "bass", 25, low, 0.6)
    s.tune(f, "cellos", 25, "G3/1 B3/1 D4/1 | D4/2 A3/1 | G3/1 A3/1 C4/1 | D4/2 B3/1 | C4/1 E4/1 G4/1 | D4/3 | C4/1.5 A3/1.5 | B3/3", 0.6)
    s.tune(f, "violas", 25, "B4/3 | F#4/3 | E4/2 G4/1 | F#4/3 | E4/3 | G4/3 | E4/1.5 D4/1.5 | D4/3", 0.5)
    s.tune(f, "violins", 25, climb, 0.62, 12)
    s.tune(f, "violins", 25, climb, 0.45)
    s.tune(f, "horn", 25, "D4/3 | D4/2 F#4/1 | E4/3 | F#4/3 | G4/2 E4/1 | D4/3 | C4/3 | B3/3", 0.5)
    s.tune(f, "timpani", 25, "G2/3 | -/3 | -/3 | B2/3 | C3/3 | -/3 | D3/3 | G2/3", 0.4)
    return s, {q: 1.0, f: 0.85}


def road():
    """Walking. Marigold's tune with a spring in its step."""
    s = Song("road", 100, 4, 24)
    a = "all"
    chords = "D C G D Am C Em D  Bm G Am G Bm D C A  D C G D Am C Em D".split()
    parts = {  # bass, its fifth, and two notes for the plucked strings above
        "D": ("D3", "A2", "F#4+A4"), "C": ("C3", "G2", "E4+G4"), "G": ("G2", "D3", "D4+B4"), "Am": ("A2", "E3", "E4+C5"),
        "Em": ("E3", "A2", "E4+G4"), "Bm": ("B2", "F#3", "D4+F#4"), "A": ("A2", "E3", "E4+A4"),
    }
    for i, c in enumerate(chords):
        low, fifth, top = parts[c]
        s.tune(a, "bass_pluck", i + 1, f"{low}/2 {fifth}/2", 0.55)
        s.tune(a, "violas_pluck", i + 1, f"-/1 {top}/1 -/1 {top}/.5 {top.split('+')[0]}/.5", 0.4)
        if i >= 8:
            s.tune(a, "bassoon_short", i + 1, f"{low}/1.5 {low}/.5 {fifth}/1 -/1", 0.4)
    walk = ("A4/1.5 B4/.5 E4/2 | G4/1.5 F#4/.5 E4/1 C4/1 | F#4/1 G4/.5 A4/.5 B4/1 D5/1 | A4/3 -/1 | "
            "A4/1.5 B4/.5 E5/2 | D5/1.5 C5/.5 G4/2 | B4/.5 A4/.5 G4/1 F#4/1 E4/1 | D4/3 -/1")
    hill = ("D5/1 C#5/.5 D5/.5 F#5/2 | E5/1 D5/.5 B4/.5 G4/2 | A4/1 B4/.5 C5/.5 E5/1 D5/1 | B4/3 -/1 | "
            "D5/1 C#5/.5 D5/.5 B5/2 | A5/1 F#5/.5 E5/.5 D5/2 | E5/.5 D5/.5 C5/1 B4/1 G4/1 | A4/3 -/1")
    s.tune(a, "clarinet", 1, walk, 0.55)
    s.tune(a, "oboe", 9, hill, 0.5)
    s.tune(a, "flute", 17, walk, 0.6, 12)
    s.tune(a, "clarinet", 17, walk, 0.4)
    s.tune(a, "marimba", 5, "A4/.5 C5/.5 E5/.5 C5/.5 A4/.5 C5/.5 E5/1 | G4/.5 C5/.5 E5/.5 C5/.5 G4/.5 C5/.5 E5/1 | E4/.5 G4/.5 B4/.5 G4/.5 C#5/1 A4/1 | -/1 F#5/.5 E5/.5 D5/1 -/1", 0.35)
    s.tune(a, "flute_short", 12, "-/1 B5/.5 A5/.5 G5/.5 A5/.5 B5/1", 0.4)
    s.tune(a, "flute_short", 16, "-/1 E5/.5 F#5/.5 G5/.5 A5/.5 B5/.5 C#6/.5", 0.45)
    s.tune(a, "cellos", 9, "B3/3 A3/1 | G3/4 | A3/2 F#3/2 | G3/4 | F#3/4 | F#3/2 A3/2 | G3/2 E3/2 | E3/4", 0.4)
    s.tune(a, "violins", 13, "F#4/4 | A4/4 | G4/4 | E4/2 C#4/2", 0.35)
    s.tune(a, "cellos", 17, "D3/2 F#3/2 | E3/2 G3/2 | B3/2 G3/2 | F#3/4 | C4/2 A3/2 | G3/2 E3/2 | B3/2 C#4/2 | D4/3 -/1", 0.45)
    s.tune(a, "violins_pluck", 17, "-/2 F#5/.5 A5/.5 E5/1 | -/2 E5/.5 G5/.5 C5/1 | -/2 D5/.5 G5/.5 B5/1 | -/1 D5/.5 F#5/.5 A5/1 -/1 | "
           "-/2 C5/.5 E5/.5 A5/1 | -/2 C5/.5 E5/.5 G5/1 | -/4 | D5/.5 F#5/.5 A5/.5 F#5/.5 D5/1 -/1", 0.4)
    s.beat_out(a, "log_low", range(3, 25), [(0, 1), (2.5, 0.6)], 0.4)
    s.beat_out(a, "log_high", range(3, 25), [(1, 0.7), (3, 0.9), (3.5, 0.5)], 0.35)
    s.beat_out(a, "tambourine", range(17, 25), [(1, 1), (3, 1)], 0.5)
    s.beat_out(a, "triangle", [9, 13, 17, 21], [(0, 1)], 0.5)
    return s, {a: 1.0}


def fight():
    """Four layers, from wary to desperate: `pulse` always, then `tune`, then `drive`, and `peril` when a hero may fall."""
    s = Song("fight", 138, 4, 24)
    chords = "Dm A/C# Bb C Gm Dm Eb A  Bb C Am Dm Gm Bb Eb A  Dm F C Gm Bb F/A Gm A".split()
    parts = {  # the bass, then a running figure for the short strings, then the chord
        "Dm": ("D2", "D3 A3 F3 A3", "D4+F4+A4"), "A/C#": ("C#2", "C#3 A3 E3 A3", "C#4+E4+A4"), "Bb": ("Bb1", "Bb2 F3 D3 F3", "D4+F4+Bb4"),
        "C": ("C2", "C3 G3 E3 G3", "C4+E4+G4"), "Gm": ("G2", "G2 D3 Bb2 D3", "D4+G4+Bb4"), "Eb": ("Eb2", "Eb3 Bb3 G3 Bb3", "Eb4+G4+Bb4"),
        "A": ("A1", "A2 E3 C#3 E3", "C#4+E4+A4"), "Am": ("A1", "A2 E3 C3 E3", "C4+E4+A4"), "F": ("F2", "F2 C3 A2 C3", "C4+F4+A4"),
        "F/A": ("A1", "A2 F3 C3 F3", "C4+F4+A4"),
    }
    for i, c in enumerate(chords):
        bar = i + 1
        low, run, chord = parts[c]
        a, b, m, d = run.split()
        s.tune("pulse", "cellos_short", bar, f"{a}/.5! {b}/.5 {m}/.5 {a}/.5! {b}/.5 {m}/.5 {a}/.5! {d}/.5", 0.5)
        s.tune("pulse", "bass_pluck", bar, f"{low}/1.5 {low}/1.5 {low}/1", 0.6, 12 if low in ("Bb1", "A1") else 0)
        x, y, z = chord.split("+")
        s.tune("drive", "violas_short", bar, f"{x}/.5! {y}/.25 {y}/.25 {z}/.5 {x}/.5! {y}/.25 {y}/.25 {z}/.5 {x}/.5! {y}/.5", 0.5)
        s.tune("drive", "bass_short", bar, f"{low}/1.5 {low}/1.5 {low}/1", 0.6, 12)
        s.tune("peril", "violins_shiver", bar, f"{z}/4", 0.55, 12)
        s.tune("peril", "violas_shiver", bar, f"{x}/4", 0.5)
        s.tune("peril", "trombone", bar, f"{x}/.5! -/1 {x}/.5! -/1 {x}/1!" if i % 2 else f"{x}/.5! -/2.5 -/1", 0.5, -12)
        s.tune("peril", "tuba", bar, f"{low}/1.5! {low}/1.5 {low}/1", 0.5, 12 if low in ("Bb1", "A1") else 0)
    s.beat_out("pulse", "log_low", range(1, 25), [(0, 1), (1.5, 0.7), (3, 0.8)], 0.5)
    s.beat_out("pulse", "log_high", range(1, 25), [(1, 0.5), (2.5, 0.6), (3.5, 0.5)], 0.4)
    first = ("A4/1.5 Bb4/.5 E4/2 | G4/1.5 F4/.5 C#4/2 | F4/1 G4/.5 A4/.5 Bb4/1 D5/1 | C5/3 G4/1 | "
             "Bb4/1.5 A4/.5 G4/1 Bb4/1 | A4/2 F4/1 D4/1 | Bb4/1.5 G4/.5 Eb5/2 | C#5/2 A4/2")
    second = ("D5/.75 C5/.25 Bb4/1 F5/2 | E5/1 D5/.5 C5/.5 G4/2 | C5/.75 B4/.25 A4/1 E5/2 | D5/1 C5/.5 A4/.5 F4/2 | "
              "G4/1 Bb4/1 D5/1 G5/1 | F5/1.5 D5/.5 Bb4/2 | Eb5/1 D5/.5 Bb4/.5 G4/2 | A4/3 -/1")
    third = ("D5/1.5 E5/.5 A5/2 | G5/1.5 F5/.5 C5/2 | G5/2 E5/2 | D5/3 Bb4/1 | Bb4/1.5 C5/.5 F5/2 | C5/2 A4/2 | "
             "Bb4/1 A4/.5 G4/.5 D5/2 | C#5/2 E5/1 C#5/1")
    s.tune("tune", "horn", 1, first, 0.6)
    s.tune("tune", "clarinet", 1, first, 0.45)
    s.tune("tune", "violins", 9, second, 0.6)
    s.tune("tune", "oboe", 9, second, 0.45)
    s.tune("tune", "violins", 17, third, 0.65)
    s.tune("tune", "horn", 17, third, 0.6, -12)
    s.tune("tune", "cellos", 9, "D3/2 F3/2 | E3/2 C3/2 | E3/2 A3/2 | F3/2 A3/2 | Bb3/2 G3/2 | F3/2 D3/2 | G3/2 Bb3/2 | A3/2 G3/1 E3/1", 0.5)
    s.tune("tune", "cellos", 17, "F3/2 A3/2 | A3/2 F3/2 | G3/2 C4/2 | Bb3/2 G3/2 | D3/2 F3/2 | F3/2 C4/2 | G3/2 Bb3/2 | A3/2 E3/2", 0.5)
    s.tune("drive", "violins_short", 17, " | ".join(
        "{0}/.5 {1}/.25 {1}/.25 {2}/.5 {1}/.5 {0}/.5 {1}/.25 {1}/.25 {2}/.5 {1}/.5".format(*parts[c][2].split("+")) for c in chords[16:]), 0.45, 12)
    s.beat_out("drive", "big_drum", range(1, 25), [(0, 1), (1.5, 0.7), (3, 0.85)], 0.65)
    s.beat_out("drive", "drum_low", range(1, 25), [(0.5, 0.5), (1, 0.7), (2, 0.9), (2.5, 0.6), (3.5, 0.8)], 0.6)
    s.beat_out("drive", "drum_high", range(2, 25, 2), [(2, 0.6), (2.25, 0.5), (2.5, 0.8), (3, 0.7), (3.25, 0.6), (3.5, 1), (3.75, 0.8)], 0.6)
    s.beat_out("drive", "tambourine", range(9, 25), [(1, 1), (3, 1)], 0.6)
    s.beat_out("drive", "cymbal", [1, 9, 17], [(0, 1)], 0.6)
    s.beat_out("peril", "march", range(1, 25), [(0, 1), (0.75, 0.5), (1, 0.8), (1.5, 0.6), (2, 1), (2.5, 0.5), (2.75, 0.6), (3, 0.9), (3.5, 0.8)], 0.6)
    s.beat_out("peril", "crash", [1, 9, 17], [(0, 1)], 0.6)
    s.tune("peril", "timpani", 1, " | ".join(f"{'D3' if c in ('Dm', 'Bb', 'Gm') else 'A2'}/1 -/2 {'D3' if c in ('Dm', 'Bb', 'Gm') else 'A2'}/.5 A2/.5" for c in chords), 0.6)
    return s, {"pulse": 0.95, "tune": 0.95, "drive": 0.8, "peril": 0.7}


def boss():
    """Grief, as a waltz: Marigold's tune in the minor, for the Queen and the others who can't let go."""
    s = Song("boss", 152, 3, 32)
    chords = "Em Bm Am B Em C Em/B B  Em Bm Am B Em C F#o B  Em C Am B G C F#o B  Em Bm Am D C Am B Em".split()
    parts = {
        "Em": ("E2", "G3+B3", "E4+G4+B4"), "Bm": ("B2", "F#3+D4", "D4+F#4+B4"), "Am": ("A2", "E3+C4", "C4+E4+A4"), "B": ("B2", "F#3+D#4", "D#4+F#4+B4"),
        "C": ("C3", "G3+E4", "E4+G4+C5"), "Em/B": ("B2", "G3+E4", "E4+G4+B4"), "F#o": ("F#2", "A3+C4", "C4+F#4+A4"), "G": ("G2", "B3+D4", "D4+G4+B4"),
        "D": ("D3", "F#3+A3", "D4+F#4+A4"),
    }
    for i, c in enumerate(chords):
        bar = i + 1
        low, mid, chord = parts[c]
        x, y, z = chord.split("+")
        s.tune("pulse", "bass_pluck", bar, f"{low}/3", 0.75)
        s.tune("pulse", "cellos_short", bar, f"{low}/1! -/2", 0.55)
        s.tune("pulse", "violas_short", bar, f"-/1 {mid}/1 {mid}/1", 0.42)
        s.tune("pulse", "harp", bar, f"{x}/.5 {y}/.5 {z}/.5 {y}/.5 {z}/.5 {y}/.5", 0.4)
        s.tune("fury", "violins_short", bar, f"{z}/.5! {y}/.5 {x}/.5 {y}/.5 {z}/.5! {y}/.5", 0.55, 12)
        s.tune("fury", "trombone", bar, f"{x}/1! -/1 {x}/1" if i % 2 else f"{x}/1! -/2", 0.55, -12)
        s.tune("fury", "tuba", bar, f"{low}/1! -/2", 0.55)
    fall = "B4/2 C5/1 | F#4/3 | A4/2 G4/1 | D#4/3 | "
    one = fall + "G4/2 A4/1 | C5/3 | B4/2 G4/1 | F#4/2 -/1"
    two = fall + "E4/1 G4/1 B4/1 | E5/2 C5/1 | A4/2 F#4/1 | B4/2 -/1"
    three = "E5/1 D5/1 B4/1 | C5/2 G4/1 | A4/1 B4/1 C5/1 | B4/3 | G4/1 A4/1 B4/1 | E5/2 D5/1 | C5/1 A4/1 F#4/1 | B4/3"
    four = "E5/1 F#5/1 G5/1 | F#5/2 D5/1 | E5/1 C5/1 A4/1 | D5/3 | C5/2 B4/1 | A4/2 F#4/1 | G4/1 F#4/1 D#4/1 | E4/2 -/1"
    s.tune("tune", "solo_violin", 1, one, 0.6)
    s.tune("tune", "violins", 9, two, 0.6)
    s.tune("tune", "solo_violin", 9, two, 0.45, 12)
    s.tune("tune", "horn", 17, three, 0.6)
    s.tune("tune", "clarinet", 17, three, 0.5)
    s.tune("tune", "violins", 25, four, 0.7)
    s.tune("tune", "violins", 25, four, 0.5, 12)
    s.tune("tune", "horn", 25, four, 0.6, -12)
    s.tune("tune", "cellos", 1, "E3/3 | D3/3 | C3/3 | B2/3 | E3/3 | E3/3 | G3/2 E3/1 | D#3/3 | G3/3 | F#3/3 | E3/3 | D#3/3 | E3/3 | G3/3 | A3/3 | F#3/3 | "
           "G3/2 B3/1 | G3/3 | E3/2 A3/1 | F#3/3 | B3/3 | G3/3 | A3/2 C4/1 | D#4/3 | E4/3 | D4/3 | C4/3 | A3/3 | G3/3 | E3/3 | F#3/3 | G3/3", 0.5)
    s.beat_out("pulse", "big_drum", range(1, 33), [(0, 1)], 0.5)
    s.beat_out("pulse", "triangle", range(1, 33, 4), [(0, 1)], 0.5)
    s.beat_out("fury", "drum_low", range(1, 33), [(0, 1), (1, 0.6), (1.5, 0.5), (2, 0.8), (2.5, 0.7)], 0.65)
    s.beat_out("fury", "march", range(1, 33), [(1, 0.9), (2, 0.8), (2.5, 0.6)], 0.6)
    s.beat_out("fury", "crash", [1, 17, 25], [(0, 1)], 0.65)
    s.tune("fury", "timpani", 1, " | ".join("E3/1 -/1 B2/.5 B2/.5" if c in ("Em", "C", "Am") else "B2/1 -/1 B2/1" for c in chords), 0.65)
    return s, {"pulse": 0.95, "tune": 0.95, "fury": 0.7}


def town():
    """Rosemere. `asleep` alone while everybody sleeps; `stirring` and then `awake` as they wake up, one by one."""
    s = Song("town", 198, 6, 24)  # three quick beats to a step, two steps to a bar
    z, m, w = "asleep", "stirring", "awake"
    chords = "F C/E Gm Am Dm Bb F/C C  F C/E Bb F/A Gm C F F  Dm Am Gm Bb F Bb C C7".split()
    parts = {  # bass, and three notes to rock on
        "F": ("F2", "C4 F4 A4"), "C/E": ("E2", "C4 G4 C5"), "Gm": ("G2", "D4 G4 Bb4"), "Am": ("A2", "C4 E4 A4"), "Dm": ("D3", "D4 F4 A4"),
        "Bb": ("Bb2", "D4 F4 Bb4"), "F/C": ("C3", "C4 F4 A4"), "C": ("C3", "C4 E4 G4"), "F/A": ("A2", "C4 F4 A4"), "C7": ("C3", "E4 G4 Bb4"),
    }
    for i, c in enumerate(chords):
        bar = i + 1
        low, tops = parts[c]
        x, y, t = tops.split()
        s.tune(z, "cellos", bar, f"{low}/6", 0.34)
        s.tune(z, "violas", bar, f"{x}/6", 0.28)
        s.tune(m, "harp", bar, f"{low}/1 {x}/1 {y}/1 {t}/1 {y}/1 {x}/1", 0.45)
        s.tune(w, "bass_pluck", bar, f"{low}/3 {low}/2 {low}/1", 0.6)
        s.tune(w, "violas_pluck", bar, f"-/1 {x}+{y}/1 {t}/1 -/1 {x}+{y}/1 {t}/1", 0.42)
    lull = ("C5/4 D5/2 | G4/6 | Bb4/4 A4/2 | E4/4 G4/2 | A4/2 Bb4/1 C5/2 D5/1 | F5/4 D5/2 | C5/3 A4/3 | G4/5 -/1 | "
            "C5/4 D5/2 | G5/6 | F5/2 E5/1 D5/3 | C5/4 A4/2 | Bb4/3 D5/3 | C5/3 G4/3 | F4/6 | -/6 | ")
    skip = ("A4/1 Bb4/1 C5/1 F5/3 | E5/2 C5/1 A4/3 | Bb4/1 C5/1 D5/1 G5/3 | F5/2 D5/1 Bb4/3 | C5/1 D5/1 F5/1 A5/3 | "
            "G5/2 F5/1 D5/3 | E5/2 D5/1 C5/3 | C5/3 Bb4/2 -/1")
    # Asleep: a music box that only remembers the start of each line.
    s.tune(z, "bells", 1, "C5/4 D5/2 | G4/6 | -/6 | -/6 | -/6 | F5/4 D5/2 | C5/6 | -/6 | C5/4 D5/2 | G5/6 | -/6 | -/6 | Bb4/3 D5/3 | C5/6 | F4/6 | -/6 | "
           "-/6 | E5/3 A4/3 | -/6 | F5/3 Bb4/3 | -/6 | G5/3 D5/3 | -/6 | C5/6", 0.4, 12)
    s.tune(m, "clarinet", 1, lull + "A4/6 | E4/6 | G4/6 | D4/6 | F4/6 | F4/6 | G4/6 | E4/5 -/1", 0.5)
    s.tune(m, "flute", 17, skip, 0.5)
    s.tune(m, "bassoon", 5, "D3/6 | Bb2/6 | C3/6 | E3/5 -/1", 0.4)
    s.tune(w, "solo_violin", 1, lull + skip, 0.55, 0)
    s.tune(w, "flute_short", 1, "-/3 A5/1 G5/1 F5/1 | -/3 G5/1 E5/1 C5/1 | -/3 D5/1 G5/1 Bb5/1 | -/3 A5/1 E5/1 C5/1 | -/3 F5/1 A5/1 D6/1 | -/6 | -/3 A5/1 Bb5/1 A5/1 | G5/1 A5/1 Bb5/1 C6/2 -/1 | "
           "-/3 A5/1 G5/1 F5/1 | -/3 G5/1 E5/1 C5/1 | -/3 F5/1 G5/1 Bb5/1 | -/3 A5/1 F5/1 C5/1 | -/3 Bb5/1 G5/1 D5/1 | -/3 E5/1 G5/1 C6/1 | A5/1 C6/1 A5/1 F5/1 G5/1 A5/1 | F5/2 C5/1 F5/2 -/1", 0.45)
    s.tune(w, "horn", 17, "D4/6 | C4/6 | D4/6 | F4/6 | C4/6 | D4/6 | E4/6 | E4/5 -/1", 0.45)
    s.tune(w, "violins", 17, skip, 0.45)
    s.beat_out(w, "tambourine", range(1, 25), [(0, 0.8), (2, 0.4), (3, 1), (5, 0.5)], 0.55)
    s.beat_out(w, "drum_low", range(1, 25), [(0, 0.9), (3, 0.6), (5, 0.5)], 0.45)
    s.beat_out(w, "triangle", range(1, 25, 2), [(3, 1)], 0.5)
    return s, {z: 1.5, m: 0.9, w: 0.85}


SONGS = [title, road, fight, boss, town]
