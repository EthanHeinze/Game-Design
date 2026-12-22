# Art direction (first pass)

**Goal:** a fantasy party roguelike that borrows the *feel* of the reference image (chunky pixel
cards, a moody swirling purple backdrop, a soft CRT glow) while every character, card, frame and
layout is our own. We don't copy or trace anything from any existing game.

## What's in this pass

- **Party (32x32 box, facing right), in `tools/heroes.py`.** Personality comes from the story:
  - *Bram, Warden:* old and broad, white moustache out of a pushed-up visor, broken plume, dented oak shield.
  - *Kestrel, Striker:* crouched and smirking, hawk-beak hood, stolen feather, long scarf.
  - *Odile, Mender:* bent and clever, round glasses, untidy bun with a pen in it, the notebook on her belt.
  - *Vesper, Hexer:* scowl, smudged eyes, crooked hat, a diary that never quite stops burning.
  - *Toma, Runesmith:* big, bald and kind, goggles up, a child's drawing in his apron pocket.
  - *Linnet, Bard:* small and loud, pink coat, too many ribbons, a cracked lute.
  - *Ansel, Duelist:* perfect coat and posture, thin moustache, one glove.
  - *Hob, Keeper:* white whiskers and a leaf in his hat, standing behind Biscuit the badger.
  - *Morrow, Sexton:* tall and muddy, flat hat, long grey plait, a spade and a lantern.
- **Foes (48x48 box, facing left), in `tools/foes.py`.** Every hollowed foe has the same violet glow
  where a person used to be, and keeps one thing from who they were: the scarecrow's crow, the hound's
  wagging tail, the bird nesting on the Colossus, the notches in the Executioner's axe. Keep both for any new one.
  *Odile* as the last boss is the exception: she isn't hollowed. She keeps her bun, pen and kind smile, but
  she floats, her notebook has come apart round her, and the glow is in her glasses and staff.
- **Poses:** idle, breathe, blink, windup, strike, hurt, plus cast and down for the party. Weapons may
  leave the box. `assets/sprites/poses/` has the strips; `assets/sprites/` has the idle portrait.
- **Effects (32x32 strips), in `tools/fx.py`:** slashes, claws, fire, ink, shields, projectiles.
- **Items (12x12 plus outline), in `tools/items.py`.**
- **Numbers** are bigger than the words around them: red on cards, white with a dark outline on health bars.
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

## How attacks play

`CombatState` resolves a card at once and reports each blow (`happened`). `BattleAnimator` queues those
and acts them out; it never changes the rules. How each fighter attacks (dash, hop or cast, which
effect, what flies off them) is in `HERO_STYLE` and `FOE_STYLE` at the top of
`scripts/ui/battle_animator.gd`. Playing cards quickly speeds the animations up.

## Editing the art

Characters are drawn by one function each, called once per pose; cards and icons are text grids, one
character per pixel. Outlines are added automatically. Edit, run `python3 tools/gen_art.py`, and Godot
reimports the PNGs. Once real hand-drawn art exists, replace the PNGs and retire the generator.
