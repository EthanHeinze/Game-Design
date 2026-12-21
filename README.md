# Party Deckbuilder (working title)

An original deckbuilding roguelike where you lead a party you can expand and upgrade.
This repo currently holds a **gray-box combat prototype**: one encounter, no art.

![Gray-box combat screen](docs/combat-graybox.png)

## Run it

1. Install [Godot 4.6](https://godotengine.org/download) (standard build, not .NET).
2. Open Godot, choose **Import**, and pick this folder's `project.godot`.
3. Press **F5** (Run Project).

Click a card to play it, then **End Turn**. Win by bringing the enemy to 0 HP.
You lose if the whole party is down.

## Run the tests

```sh
godot --headless --path . -s tests/run_tests.gd
```

This runs rules tests plus a 500-game balance sim with a simple greedy bot.

## Layout

| Path | What it is |
| --- | --- |
| `scripts/combat/` | Pure rules: `CombatState`, `Unit`, `CardDef`. No nodes, easy to test. |
| `scripts/data/starter_content.gd` | Party, cards, enemy and every tunable number. |
| `scripts/ui/combat_ui.gd` | Throwaway gray-box UI built in code. |
| `scenes/combat.tscn` | Main scene. |
| `tests/` | Headless tests and a screenshot helper. |
| `docs/DESIGN_NOTES.md` | What's decided vs. what's a guess. |
