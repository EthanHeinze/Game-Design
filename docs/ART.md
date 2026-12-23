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
| `title` | Title | Soft early evening, pages on the wind |
| `valley` | The story at the start | Clear summer noon |
| `table` | The act map | Lamplight on parchment |
| `pedlar` | The shop | Dusk, with lanterns |
| `dawn` | The good endings | Sunrise |
| `fields` | Act 1 | Late golden afternoon |
| `archive` | Act 2 | Green light through tall windows, over water |
| `crown` | Act 3 | Sunset over the city |
| `rite` | The last fight, the bad ending | Moonlit violet |
| `rosemere_night`, `_dusk`, `_dawn` | Between campaigns | The castle terrace, brighter as people wake |
| `camp` | Campfires | Night, lit warm from below |

## Characters

Each one is a full painting that Ethan made in Gemini (`tools/paint/pictures/<id>.webp`), cut into joints by
`pictures.py`.

- **Party (facing right, about 150 units tall).** Personality comes from the story:
  - *Bram, Warden:* old and broad, white moustache out of a pushed-up visor, dented oak shield.
  - *Robin, Striker:* on their toes and smiling, hawk-beak hood, stolen feather, long scarf.
  - *Hazel, Mender:* bent and clever, round glasses, untidy bun with a pen in it, a notebook on her belt.
  - *Ember, Hexer:* scowl, crooked hat, a diary that never quite stops burning.
  - *Barnaby, Runesmith:* big, bald and kind, goggles up, a child's drawing in his apron pocket.
  - *Melody, Bard:* small and loud, pink coat, too many ribbons, a cracked lute.
  - *Jasper, Duelist:* perfect coat and posture, thin moustache, one glove.
  - *Hob, Keeper:* white whiskers and a leaf in his hat, with Biscuit the badger.
  - *Willow, Gravedigger:* muddy, flat hat, long grey plait, a spade and a lantern.
- **The princess** is a painting too: long black hair with curtain bangs, brown eyes, a black gown with gold
  marigolds and a gold cape. The light over her palm and the glow around her are added in the game.
- **Foes (facing left, about 240 units tall).** Every hollowed foe has the same violet glow where a person
  used to be, and keeps one thing from who they were: the scarecrow's crow, the hound's wagging tail,
  the bird nesting on the Stone Giant. Keep both for any new one. *Hazel* as the last boss is the exception:
  she isn't hollowed. She keeps her bun, pen and kind smile, but she floats, and her notebook has come apart.

How a painting becomes a figure (`cutout.py` does the cutting):

1. Scribble on each part. The cut finds the ink lines between the scribbles by itself.
2. Say where each joint is, and outline what each part hides, so it can be filled in.
3. Outline the eyes and mouth. They are lifted off so the face can blink, shout and wince.
4. Name the `holes`, where paper shows between an arm and the body, and the `soft` shapes, which glow.

To add a character: paint them whole, in a plain standing pose on light grey, arms and weapon clear of the
body and every line closed. Then add them to `pictures.py`, two or three habits in
`habits.gd`, any special poses in `poses.gd`, and a style in `battle_animator.gd`. The tests say what is missing.

## How they move

There are no animation frames. Each character is one sheet of parts (`assets/rigs/<id>.png`) and a list of
how they join (`.json`). `Rig` draws them as one bendy figure.

- `scripts/ui/poses.gd` says what each pose looks like, as angles per joint. Anything a character doesn't
  list comes from `EVERYBODY`.
- **Nobody sways while they wait.** They hold still, and now and then act out a habit from
  `scripts/ui/habits.gd`: a few key poses, each reached quickly and held, that only they would do. Bram nods
  off, Robin spins a dagger, the Headsman cracks his neck. They take turns, so one figure moves at a time.
  Keep new ones like that: no sine waves, except for what floats, flies, burns or is being juggled.
- Every joint is a spring chasing its pose, so moves overshoot and settle, and can be interrupted at any
  moment without a jump. How fast and how loose is `PACE` in `actor.gd`: windups gather, blows snap.
- Capes, hair, scarves and ribbons (parts marked `sway`) are dragged behind the body.
  Otherwise they hang still, until a gust (`Place.gust`, three seconds in every thirteen) goes through
  everybody and the leaves at once.
- Jumps go through `Actor.jump()`: crouch, stretch on the way up, a real arc, then a squash and a puff of
  dust. Never slide a figure upwards with a plain tween.
- The scarecrow's crow is its own little figure with painted wings. It looks about, hops twice, flies
  to the other arm, and takes off when the scarecrow is hit.
- Running is worked out from how fast the figure is travelling, so any lunge has footsteps.

`CombatState` resolves a card at once and reports each blow (`happened`). `BattleAnimator` queues those
and acts them out; it never changes the rules. How each fighter attacks is in `HERO_STYLE` and
`FOE_STYLE` at the top of `battle_animator.gd`. Playing cards quickly speeds the animations up.

## When something lands

The drawn effect strips say what kind of blow it was. These say how heavy it was, and all of them grow with the
number (`_weight()` in `battle_animator.gd`, where `HEAVIEST` is a blow as heavy as they come).

- **A held moment.** Whoever hit and whoever was hit stop dead for up to a tenth of a second (`Actor.hold()`),
  and only then is the one who was hit thrown back. Light taps don't stop anything, so quick cards stay quick.
- **Paint.** `Brushwork` (`scripts/ui/brushwork.gd`) flicks brush strokes the way the blow went, in the colour of
  what did it (`PAINT`). Drops of violet light come out of the Hollowed and splash on the ground. Never blood.
- **Shields.** One that holds is a single sweep of the brush: heels dig in, and the attacker is thrown off. One
  that doesn't hold flies to pieces. A shield going up never breaks, so the three can't be mistaken.
- **Heals.** Light climbs them from the ground and marigolds, the princess's flower, open at their feet. More HP,
  more flowers. Nothing grows for the Hollowed.
- **Colour leaves the world** (`Place.drain()`) at the last blow, when a hero falls, and before somebody wakes. Then
  it soaks back in from where it happened (`Place.refill()`). Keep it for those three, or it will mean nothing.
- **Health bars** leave what was just lost pale for a moment, and plates are knocked with their owners.

The strokes, flowers and petals are our own, drawn by `tools/paint/brush.py`. Reduced motion keeps the strokes, the
held moment and the flowers, but nothing flies, tilts, shakes or spreads.

## Places

Each place is one painting (`tools/paint/pictures/places/`), moved by `shaders/picture.gdshader`. `scenes.py`
makes a small map beside it that says how near each spot is, what bends in the wind, and what is sky or water.
From that the shader slides near things past far ones, drifts the clouds, rocks the leaves in a gust and ripples the
water. The places people fight in (`"low"`) are taller than the screen, their ground drawn out towards us, and in a fight
the view tips down so there is something to stand on.
Something is always in the air: petals, chaff, dust or fireflies. `shaders/finish.gdshader` is the last pass:
a soft bloom, slightly darker corners and a trace of paper. Keep it subtle so text stays crisp.

## Effects and items

- Effects (`fx.py`) come from sheets of nine painted frames in `pictures/sheets/`. A blend goes between each two,
  and `BattleAnimator` plays them at 36 a second. Light painted on black becomes see-through light.
- Some are made from others: the slash is flipped and dyed for foes, and the debuff is the dark burst closing in.
- Barnaby's mark is our own spiral. The painted sheet and hammer had a real rune on them, so it is painted over.
  Don't bring real runes back.
- The 27 passive items are cut from three sheets in `things.py`.

## Paper and text

- Menus are paintings too (`tools/paint/pictures/menus/`), cut up by `ui.py`. `Framed` stretches them to size without
  distorting their corners. `Kit.FRAME`, the wooden one, is for the one sheet a screen is about. Everything else is
  plain `Kit.PAPER`, and `PAPER_LIT` is what you're pointing at.
- Every card has its own painting, `assets/cards/<card id>.webp`. `card_art.py` cuts them from 13 sheets of nine
  (`pictures/cards/`), and `CLOSER` there zooms in on some. A new card needs one, or the rules tests fail.
- The hound came back grey on sheet 62, so it was dyed brown and white to match the one you fight.
- Everyone who was Hollowed is painted once more, awake at home: `assets/people/<person>.webp`, and closer up in
  `faces/`. `people_art.py` cuts both from four sheets of nine (`pictures/people/`, 66 to 69), and says where each
  face is. The last two scenes are for anybody asleep and anybody still away. A new person needs one, or the rules
  tests fail. `Painting` puts the wooden frame round them.
- Every card uses the same painted frame, dyed in its owner's colour (`MEMBERS` in `ui.py`).
- Icons are cut from two sheets, like the items.
- Panels and cards are cream paper with brown ink. On paper use the ink colours in `kit.gd` (`TEXT`, `GOLD`,
  `DANGER`...). Straight on the scenery use `Kit.painted()` and the light colours, which have a dark outline.
- Numbers are bigger than the words around them: red on cards, white with an outline on health bars.
- **Fonts:** Overlock Black for reading, Kaisei Decol Bold for titles. Both SIL Open Font License, in
  `assets/fonts/`.

## Repainting

`python3 tools/paint/build.py` rebuilds everything from the paintings in a few minutes. Add names to do less:
`build.py mender`, `build.py fields`, `build.py fx`, `build.py ui`, `build.py things` (icons and items),
`build.py brush`, `build.py people`. It needs
`skia-python`, `numpy`, `scipy`, `scikit-image` and `Pillow`. Godot reimports the results.
