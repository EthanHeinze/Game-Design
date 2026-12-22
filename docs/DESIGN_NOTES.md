# Design notes: The Hollowing

**Spoilers:** this file gives away the ending.

Everything marked **GUESS** was picked to get something playable. It's here to be argued with.

## Why we are fighting

This is what the player is told at the start. Queen Ysolde lost her daughter and asked for a spell to take the grief away. The spell feeds on
memory and never stopped: the whole kingdom of Vael is being hollowed out, people left walking
around with nobody inside. Three people still remember enough to walk to the throne, and each has
a stake in it:

- **Bram, the Warden**, was guarding the princess the day she died.
- **Kestrel, the Striker**, has a brother, Wren, who has already been hollowed.
- **Odile, the Mender**, wrote the spell, and says she can unwrite it.

The foes aren't monsters. Each one was somebody, and you find out who when it falls.

## The twist

Odile didn't just write the spell, she cast it, and the Queen never asked for it. The princess, Maren,
was Odile's patient and died of a wrong dose. Odile wanted to forget that night. The spell took
everyone's memory but hers, so now she means to finish it: if nobody remembers Maren, it never
happened. The Queen has been holding the spell shut, and Odile needed the party to break her grip.
Once the Queen falls, Odile takes the light and is the final boss.

- **Clues:** "so everyone says" in the intro; the page only she can read, and reads twice; Kestrel's
  doubts; the Sickroom encounter. The map and card text never name her as the last fight.
- **Keep her or not:** before act 3 the player can trust Odile or leave her by the river. She is the
  final boss either way, and the party is four people either way.

| | Trusted Odile | Left her behind |
| --- | --- | --- |
| Act 3 | Odile and her cards | The recruit not picked in act 2, with 4 cards |
| At the reveal | That recruit arrives, with 4 upgraded cards | Nobody changes |
| Odile's cards | Stay as **Lessons**: nobody has to be standing to play them | Left with her |
| Odile's traits | The recruit gets as many as she had | The same |
| Before the last fight | Everyone fully heals | Everyone fully heals |

## The central choice: release or bind

After every fight (except the last) you choose what happens to the spirit.

| | Release | Bind |
| --- | --- | --- |
| Now | Party heals 3, pick 1 of 3 party cards | Take that foe's Echo card |
| Card | Tied to a member; dead weight if they're down | Strong, and always playable |
| Final fight | Odile loses 8 HP | Odile gains 8 HP |
| Ending | Towards *The Long Morning* | Towards *The New Crown* |

Binding makes the road easier and the end harder, and it's the same mistake Odile made. The
ending depends on the ratio: released at least 3x bound gives the good ending, more bound than
released gives the dark one, and anything between gives the middle one. All in `RunState.ending()`.

## Campaign

Three acts, each a branching map of five rooms and a boss: The Emptied Fields (Hollow Colossus),
The Drowned Archive (The Archivist), The Crown of Vael (Queen Ysolde, then Odile, two phases each). Rooms are
fights, elites, encounters, campfires and pedlars. Wounds carry over. Downed members get back up
with 30% HP after a win. The party fully heals between acts. **GUESS: party cap of 4.**

## Ways to change the deck

- Card reward after releasing a spirit (1 of 3, can skip)
- Echo card from binding a spirit
- Pedlar: buy cards, or pay to remove one (gets pricier each time)
- Campfire: upgrade a card instead of healing
- Encounters: story choices that add, remove or upgrade cards, sometimes at a cost
- Recruit at the start of act 2 (Hexer or Runesmith), who brings 4 cards

Elites and bosses also teach one member a **trait**, a permanent passive.

## Nuance in the fights

- **Relay:** part of a card only works if the last card you played belonged to someone else. This
  rewards passing the turn around the party, and makes card order matter.
- **Choosing an ally:** heals and single-target Block now ask who they're for.
- **Ailments:** Exposed (takes 50% more), Weakened (deals 25% less), Burn. Both sides use the first two.
- **Forgotten:** dead cards some foes shuffle into your deck for that fight.
- **Strength** and **Fades** (one use per fight) allow bigger effects without breaking long fights.
- Each member has a job: the Warden turns Block into damage, the Striker chains off others, the
  Mender runs tempo and revives, the Hexer builds Burn, the Runesmith feeds Energy and Strength.

## Balance check

`tests/run_tests.gd` plays 300 full campaigns each way with a simple greedy bot:

| | Campaigns won | Last fight won, once reached |
| --- | --- | --- |
| Release all, trust Odile | 38% | 91% |
| Release all, leave Odile | 39% | 80% |
| Bind all, trust Odile | 48% | 57% |
| Bind all, leave Odile | 39% | 43% |

Before the twist it was 36% releasing and 43% binding. Bind-everything runs mostly die to Odile;
release-everything runs die all along the road, which is the trade we want. A thoughtful player
should do better. Treat this as "not broken", not as tuned.

## Not built yet (ideas, not commitments)

- Fights with more than one enemy
- Unique art per card
- Sound and music
- Something that carries over between campaigns
