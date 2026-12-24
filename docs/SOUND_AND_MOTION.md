# Sound and motion

## Sound

- Every effect is original and synthesised by `tools/gen_sfx.py`, one function per sound. The palette is
  wood, paper, bells and soft chimes. Edit, run `python3 tools/gen_sfx.py`, and Godot reimports the WAVs.
- To add one: write the function, add its name to `NAMES` in `scripts/ui/sfx.gd`, call `Sfx.play("name")`.
- Buttons and choices take their sound as the last argument of `Kit.button()` and `Kit.choice()`.
  Fight effects get theirs from `FX_SOUNDS` in `battle_animator.gd`, so a new effect strip needs a line there.
- The speaker button (title, top bar, battle log) turns sound off. The choice is kept in `user://settings.cfg`.
- **Web:** browsers keep sound off until the first tap. `tools/patch_web_html.py` wakes it on every kind of
  tap, and again after a phone has suspended it. WAVs are imported uncompressed (`importer_defaults` in
  `project.godot`) because Godot plays sound through the browser on the web. Bus effects such as reverb
  don't work there, so any echo is baked into the file.
- Hover sounds are skipped on touchscreens, where every tap would otherwise play two.

## Music

- Every note is original. The score is `tools/music/songs.py`, and `tools/gen_music.py` plays it with the recordings of
  the VSCO 2 orchestra (public domain, CC0) and writes `assets/music/<song>_<layer>.ogg`. The game holds none of the
  recordings themselves. How to run it is at the top of that file.
- One tune runs through all of it: Marigold's, a step up and then a long fall. It is whole on the title screen, walks on the
  road, hurries in a minor key in fights, and becomes a waltz for the bosses.
- `Music.play("fight", {"pulse": 1.0})` picks the song and how loud each layer is. All of a song's layers play all the time;
  only their loudness changes.

| Song | Where | Layers |
|---|---|---|
| `title` | title screen, good endings; only `quiet` at the campfire, in the opening, and when somebody remembers who they were | `quiet`, `full` |
| `road` | map, shop, events, rewards | `all` |
| `fight` | fights | `pulse` always, `tune` from turn 2, `drive` as the enemy weakens or the fight drags on, `peril` when a hero may fall |
| `boss` | the three bosses and the last fight | `pulse`, `tune`, `fury` |
| `town` | Rosemere | `asleep` always, `stirring` and `awake` as more people wake up |

- **Web:** all layers go to the browser's mixer as whole sounds, started in the same frame. We tried Divisi, which mixes in the
  game: on the web it went silent for a moment whenever a frame took long, and its clock fell behind. The page unpacks the
  files in the background (`gameMusic` in `tools/patch_web_html.py`) and lets the browser loop them. Without that patch the
  music still plays, but the game pauses briefly when a song is first needed.
- The files are imported as "keep", because the game reads them itself.

## Motion

- `Motion` changes only where a control is drawn, never its layout or where it can be clicked. That is what
  lets things inside containers slide without the container pulling them back.
- Screens: `_new_screen()` in `main.gd` fades the old screen out under the new one and ignores taps for
  0.16 s, so a double tap can't pick something on the next screen. The top bar and party strip stay put.
- The hand keeps one `CardView` per card for as long as it's held, so cards glide to new slots, fly to whoever
  plays them, and sweep to the discard pile.
- Text and buttons always come to rest at scale 1, where text is sharpest.
- How characters and scenery move is in [ART.md](ART.md).

## Settings

The cog on every screen (or Escape) opens `scripts/ui/settings_panel.gd`. What was chosen is in
`scripts/ui/settings.gd` and is kept in `user://settings.cfg`.

- **Sound:** one level for everything, one for music, one for fights and one for cards and menus. `Sfx.FIGHTS` says which is which.
- **Full screen:** a browser only allows it after a click, some pages don't allow it, and an iPhone never does. The
  panel says so when that is the case. The desktop game remembers it, and F11 works there too.
- **Fight speed** divides every beat in `BattleAnimator`. New animations must time themselves with `_beat()` or `_wait()`.
- **Reduced motion** (`Settings.still`) turns off gusts, habits, screen shake, flying paint and the scenery following the pointer.
