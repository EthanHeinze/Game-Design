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

- **Sound:** one level for everything, one for fights and one for cards and menus. `Sfx.FIGHTS` says which is which.
- **Full screen:** a browser only allows it after a click, some pages don't allow it, and an iPhone never does. The
  panel says so when that is the case. The desktop game remembers it, and F11 works there too.
- **Fight speed** divides every beat in `BattleAnimator`. New animations must time themselves with `_beat()` or `_wait()`.
- **Reduced motion** (`Settings.still`) turns off gusts, habits, screen shake, flying paint and the scenery following the pointer.
