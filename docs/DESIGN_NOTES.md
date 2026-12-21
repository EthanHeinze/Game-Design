# Design notes: combat prototype

Everything marked **GUESS** is a placeholder picked to get something playable. None of it is
decided; it's here to be argued with.

## The loop

- Party of 3 fights one enemy. Each member has their own HP and Block.
- **GUESS: one shared deck.** Each member brings 4 cards (12 total). Every card names its
  owner. Recruiting a member later would add their cards; upgrading a member would upgrade
  their cards. The alternative is a hand per member, which is more to track.
- 3 energy and 5 cards per turn. Unplayed cards are discarded. Discard reshuffles when the
  draw pile runs out.
- **GUESS: a downed member's cards stay in the deck but can't be played.** This makes losing
  a member hurt twice (fewer bodies, clogged draws) and gives healing/protection real value.
- **GUESS: Block resets at the start of each of your turns.**

## The party (GUESS)

| Member | HP | Cards |
| --- | --- | --- |
| Warden (protector) | 30 | Shield Wall x2 (all allies +4 Block), Bash (5 dmg, +3 Block), Challenge (taunt, +4 Block) |
| Striker (damage) | 22 | Strike x2 (6), Twin Cut (4 x2), Heavy Blow (2 energy, 14) |
| Mender (support) | 20 | Mend x2 (heal most-hurt ally 6), Ward (+7 Block to the threatened ally), Insight (0 energy, draw 2) |

## The enemy (GUESS)

Hollow Colossus, 110 HP. Fixed, telegraphed 4-step cycle:

1. Slam: 11 to one ally
2. Sweep: 6 to every ally
3. Gather: +3 to all its future attacks (stacks)
4. Crush: 18 to one ally

**GUESS: single-target attacks pick a random living ally when the intent is shown**, so you
always know who is about to be hit. That's the core party decision: shield them, taunt with
the Warden, or race the damage. Gather stacking gives the fight a clock.

## Balance check

A greedy bot (`tests/run_tests.gd`) wins about **67%** of 500 seeded games, taking about 9.5
turns, with about 1.9 of 3 members alive at the end. A thoughtful player should do better.
Treat this as "the numbers aren't broken", not as tuned.

## Not built yet (ideas, not commitments)

- Clicking to choose targets (heal/Block targets are automatic right now)
- Multiple enemies, enemy variety, status effects (weak, vulnerable, poison)
- Reviving downed members
- Rewards after a fight, recruiting, upgrades, map, run structure
- Unique art per card (cards currently show their owner's portrait)
- Hit, block and death animations; sound
