# Art direction (first pass)

**Goal:** a fantasy party roguelike that borrows the *feel* of the reference image (chunky pixel
cards, a moody swirling purple backdrop, a soft CRT glow) while every character, card, frame and
layout is our own. We don't copy or trace anything from any existing game.

## What's in this pass

- **Party sprites (32x32):** Warden (helmed knight, kite shield), Striker (red-hooded dual-dagger
  rogue), Mender (white-haired healer, crystal staff).
- **Enemy (48x48):** Hollow Colossus, a cracked, moss-covered stone golem with an arcane core
  glowing in its hollow chest.
- **Recruits (32x32):** Hexer (violet hat, lit match, burned diary), Runesmith (goggles, rune hammer).
- **Foes (48x48):** eleven more, in `tools/foes.py`. Every hollowed foe has the same violet glow
  where a person used to be. Keep that for any new one.
- **Icons (12x12 plus outline):** card effects and map rooms.
- **Cards (76x104, shown at 2x):** cream face, thick border in the owner's colour (one per member,
  teal for Echoes), rounded pixel corners, a dark art window, and a gold cost gem.
- **Backdrop:** a slow, banded, posterised swirl shader in deep purple and teal
  (`shaders/swirl_background.gdshader`).
- **CRT pass:** light scanlines, colour fringing, vignette and glow over the whole screen
  (`shaders/crt_overlay.gdshader`). Keep it subtle so text stays readable.
- **Fonts:** Jersey 15 for everything with numbers in it, because its digits are easy to tell apart.
  Pixelify Sans for the title only (its 5 looks like an S). Both SIL Open Font License, in `assets/fonts/`.

## Palette

Outline `#1B1426`. Card cream `#F3E9D2`. Gold `#F6C452`. Arcane purple `#CC6EFF`.
Member colours: Warden blue `#3E70D6`, Striker red `#D64240`, Mender green `#4EBA6E`.
The full palette is in `tools/gen_art.py`.

## Editing the art

Sprites are text grids in `tools/gen_art.py`, one character per pixel. Outlines are added
automatically. Edit a grid, run `python3 tools/gen_art.py`, and Godot reimports the PNGs. Once
real hand-drawn art exists, replace the PNGs and retire the generator.
