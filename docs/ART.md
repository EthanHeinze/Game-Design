# Art direction

**Goal:** a fantasy party roguelike that feels like a hand-painted animated film: gouache skies, tall
summer clouds, warm low light, soft rounded characters who are never quite still. The reference is
Studio Ghibli's *style*. Every character, place, card and layout is our own, and we don't copy or trace
anything from any film or game.

## Light and colour

- Shadows are never grey. They lean violet or blue outdoors and warm on skin. Highlights lean yellow.
- Things further away get paler and bluer. The brightest, most saturated colour belongs to the characters.
- Each place has its own light, set in `FINE` in `scripts/ui/place.gd`: the colour of the air, the colour
  of the sun and where it comes from. Everybody standing there is lit by it, with a rim of sun along
  the edge that faces it (`shaders/figure_light.gdshader`).
- Spells light up whoever is near them (`FX_LIGHT` in `battle_animator.gd`), and casters glow while a
  spell gathers (`CAST_LIGHT`).

| Place | Where | Light |
|---|---|---|
| `valley` | Title, endings | Clear summer noon |
| `fields` | Act 1 | Late golden afternoon |
| `archive` | Act 2 | Green light through tall windows, over water |
| `crown` | Act 3 | Sunset over the city |
| `rite` | The last fight | Moonlit violet |
| `camp` | Campfires | Night, lit warm from below |

## Characters

All in `tools/paint/`: party in `heroes.py`, foes in `foes.py`, faces in `heads.py`.

- **Party (facing right, about 150 units tall).** Personality comes from the story:
  - *Bram, Warden:* old and broad, white moustache out of a pushed-up visor, dented oak shield.
  - *Kestrel, Striker:* on their toes and smiling, hawk-beak hood, stolen feather, long scarf.
  - *Odile, Mender:* bent and clever, round glasses, untidy bun with a pen in it, a notebook on her belt.
  - *Vesper, Hexer:* scowl, crooked hat, a diary that never quite stops burning.
  - *Toma, Runesmith:* big, bald and kind, goggles up, a child's drawing in his apron pocket.
  - *Linnet, Bard:* small and loud, pink coat, too many ribbons, a cracked lute.
  - *Ansel, Duelist:* perfect coat and posture, thin moustache, one glove.
  - *Hob, Keeper:* white whiskers and a leaf in his hat, with Biscuit the badger.
  - *Morrow, Sexton:* muddy, flat hat, long grey plait, a spade and a lantern.
- **Foes (facing left, about 240 units tall).** Every hollowed foe has the same violet glow where a person
  used to be, and keeps one thing from who they were: the scarecrow's crow, the hound's wagging tail,
  the bird nesting on the Colossus. Keep both for any new one. *Odile* as the last boss is the exception:
  she isn't hollowed. She keeps her bun, pen and kind smile, but she floats, and her notebook has come apart.

How they're drawn:

- Shading is two flat tones with a crisp edge, like painted film cels, and lines are thin (`ink.py`).
  Keep soft gradients for things that glow.
- `Figure(id, build=(height, head, neck))` sets a hero's proportions: how far to stretch the body, how much
  to shrink the head, and the point the head shrinks towards. Portraits follow it.
- Tree leaves are separate shapes in four greens (`tree()` in `scenes.py`), and the brush pass skips them.

**Characters cut from a painted picture.** Kestrel is one full painting (`tools/paint/pictures/striker.webp`,
made by Ethan in Gemini) cut into the same joints as everyone else. `cutout.py` does the cutting, and
`pictures_striker.py` is the pattern to copy for the next one:

1. Scribble on each part (`SEEDS`). The cut finds the ink lines between the scribbles by itself.
2. Say where each joint is, and outline what each part hides (`under`), so it can be filled in.
3. Outline the eyes and mouth. They are lifted off so the face can blink, shout and wince.

## How they move

There are no animation frames. Each character is one sheet of parts (`assets/rigs/<id>.png`) and a list of
how they join (`.json`). `Rig` draws them as one bendy figure.

- `scripts/ui/poses.gd` says what each pose looks like, as angles per joint, and how everyone stands,
  breathes and fidgets. Anything a character doesn't list comes from `EVERYBODY`.
- Every joint is a spring chasing its pose, so moves overshoot and settle, and can be interrupted at any
  moment without a jump. How fast and how loose is `PACE` in `actor.gd`: windups gather, blows snap.
- Capes, hair, scarves and ribbons (parts marked `sway`) are dragged behind the body and moved by the wind.
- Running is worked out from how fast the figure is travelling, so any lunge has footsteps.

`CombatState` resolves a card at once and reports each blow (`happened`). `BattleAnimator` queues those
and acts them out; it never changes the rules. How each fighter attacks is in `HERO_STYLE` and
`FOE_STYLE` at the top of `battle_animator.gd`. Playing cards quickly speeds the animations up.

## Places

`Place` stacks five painted layers (sky, clouds, far, near, front) that slide past each other. Clouds
drift, their shadows cross the ground, water ripples, grass bends, and something is always in the air:
petals, chaff, dust or fireflies. `shaders/finish.gdshader` is the last pass: a soft bloom, slightly darker
corners and a trace of paper. Keep it subtle so text stays crisp.

## Paper and text

- Panels and cards are cream paper with brown ink. On paper use the ink colours in `kit.gd` (`TEXT`, `GOLD`,
  `DANGER`...). Straight on the scenery use `Kit.painted()` and the light colours, which have a dark outline.
- Numbers are bigger than the words around them: red on cards, white with an outline on health bars.
- **Fonts:** Overlock Black for reading, Kaisei Decol Bold for titles. Both SIL Open Font License, in
  `assets/fonts/`.

## Repainting

`python3 tools/paint/build.py` repaints everything in about half a minute. Add names to do less:
`build.py mender`, `build.py fields`, `build.py fx`, `build.py ui`, `build.py things` (icons and items). It needs
`skia-python`, `numpy`, `scipy` and `Pillow`. Godot reimports the results.

To add a character: draw them in `heroes.py` or `foes.py`, add a face crop to `FACES` in `ui.py`, a line to
`MANNER` and any special poses in `poses.gd`, and a style in `battle_animator.gd`. The tests say what is missing.
