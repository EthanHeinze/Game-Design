# Design notes: The Hollowing

**Spoilers:** this file gives away the ending.

Everything marked **GUESS** was picked to get something playable. It's here to be argued with.

## Why we are fighting

The chain of causes, in order. Nothing in the game may contradict it:

1. Princess Marigold falls ill, and none of the healers can make her well.
2. One of them casts a great spell to save her. It goes wrong: in the morning her bed is empty.
3. The Queen is told that her daughter is dead, and loses all hope.
4. The ruler and the kingdom share one heart, so her grief spreads to everybody.
5. People work so that they won't have to feel it, until they forget who they are. They are the Hollowed.
6. But the spell half worked. Marigold is alive, as a light with no memory, and nobody knows.

**The purpose:** take Marigold home. If the Queen sees that her daughter is alive she has hope again, her
grief ends, and everyone wakes up.

### What the player learns, and when

The opening has to be enough to stand on, and says one thing on each page. Keep new story in the right act.

| When | What is told |
| --- | --- |
| Opening | All of the above, who the party are, and where they are going. Not which healer it was |
| Act 1 | Each foe shows the work that swallowed them. The princess is fading, because the spell was never finished |
| Act 2 | The healer's book: every memory brings her back a little more. Hazel keeps something to herself |
| Act 3 | The Sickroom, Bram's door, and somebody who said she was sorry |
| The Queen falls | Marigold sings the lullaby, her mother knows her, and the grief comes loose |
| Last fight | It was Hazel, and what finishing the spell would cost |

Everything the plot needs is on screens that every campaign passes through, whether or not Hazel is there.
Encounters only add to it. The Party screen has a short "story so far" for each act (`Story.SO_FAR`).

Each of the three who promise to take her home has a stake in it:

- **Bram, the Warden**, was the princess's guard, and was away from her door on the night of the spell.
- **Robin, the Striker**, has a brother, Wren, who is Hollowed.
- **Hazel, the Mender**, was one of the princess's healers.

The foes aren't monsters. Each one was somebody, and you find out who when it falls.

It is all told like a fairy tale, but plainly: past tense, short sentences, the cause before the effect, no riddles, and names an English reader
can say at first sight. Rules text stays short and plain. Keep both for anything new.

## The princess

Marigold, about 18, walks with the party as the **Lost Princess**, with a light in her hand. She can't be hurt and isn't one of the four. Once in
every fight you can ask her for help, for no Energy. She gets one memory back in each act, and with it one
more effect. Each stage keeps what came before:

| When | She remembers | Her help |
| --- | --- | --- |
| Act 1 | How to shine | All allies gain 3 Block. Draw 1 |
| Act 2 | Her laugh | Also heals everyone 2 |
| Act 3 | Her mother's lullaby | Also gives 1 Energy |
| Last fight | Her name | Also gives everyone 1 Strength |

Every 2 spirits released add 1 to the Block, up to 6 more. Taking her home is what frees the Queen, and
Hazel is after her in the last fight. The numbers are in `scripts/data/princess.gd`. **GUESS: all of them.**

## The twist

Hazel is the healer who cast the spell. It went wrong and she could not find the princess, so she told the
Queen that Marigold was dead, and let her give up hope. She has come to finish the spell. It needs more light,
and the light of all the Hollowed is caught in the Queen's grief: burn it, and Marigold lives but nobody else
ever wakes. She needed the party to get it out of the Queen's hands, and then she is the final boss.

It is the same choice the player has been making. Binding uses other people's light for a good reason. In the
best ending the people who were set free give a little of their own, and that finishes the spell.

- **Clues:** she knows which shelf the book is on; the page she reads twice; the princess, who never sits
  beside her; Robin's doubts; Willow's empty coffin; the labels in the Sickroom. The map and card text never
  name her as the last fight.
- **Keep her or not:** before act 3 the player can trust Hazel or leave her by the river. She is the
  final boss either way, and the party is four people either way.

| | Trusted Hazel | Left her behind |
| --- | --- | --- |
| Act 3 | Hazel and her cards | The recruit not picked in act 2, with 4 cards |
| At the reveal | That recruit arrives, with 4 upgraded cards | Nobody changes |
| Hazel's cards | Stay as **Lessons**: nobody has to be standing to play them | Left with her |
| Hazel's traits | The recruit gets as many as she had, and as many items | The same |
| Before the last fight | Everyone fully heals | Everyone fully heals |

## The central choice: release or bind

After every fight (except the last) you choose what happens to the spirit.

| | Release | Bind |
| --- | --- | --- |
| Now | Party heals 5, pick 1 of 3 party cards | Keep 1 of that foe's 3 Echo cards |
| Card | Tied to a member; dead weight if they're down | Strong, and always playable |
| The princess | Shines brighter (see above) | Nothing |
| Final fight | Hazel loses 8 HP | Hazel gains 8 HP |
| Ending | Towards *The Long Morning* | Towards *The New Crown* |

Releasing lets a light rest. Binding puts it back to work, which is the spell's own mistake, and Hazel's. The
ending depends on the ratio: released at least 3x bound gives the good ending, more bound than
released gives the dark one, and anything between gives the middle one. All in `RunState.ending()`.

## Who the foes were

Every ordinary foe and elite except the Chained Book is one of four people, and which one changes from
fight to fight, so nobody can learn the answer by heart. All of it is in `scripts/data/people_library.gd`.

- **Clues** are things the foe does, and nobody says what they mean. One is seen as the fight starts, one on
  turn 2 and one on turn 3. A hero with the right eye sees theirs as soon as they play a card (`EYES`).
- **One clue fits two of the four people, and any two fit only one.** A test checks this for every foe.
- **Reach them** costs 1 Energy, once a turn. The right act stops the foe's next move and Weakens it, and it
  will wake up if released. The wrong one gives it 1 Strength. Damage always wins, whatever you guess.
- **Moods:** about 40% of ordinary fights and elites after the first start Guarded, Brittle, Weary or Restless.

**GUESS: every number.** A new foe needs four people, three details and an honest fit with `ANSWERS`.

## Rosemere, between campaigns

`scripts/run/kingdom.gd`, with a save of its own. Everyone released goes home for good, even if the campaign
is lost. Those who were reached are awake, and the rest sleep until a later campaign reaches them. Each has
a hook on the terrace: empty while they are away, a bed with a light asleep in it, then a painting of them awake.
The sky goes from night to sunset to dawn as they wake. Fights choose people who aren't
home yet first. Bound spirits don't come home, but Rosemere remembers their Echo.

At the gate, up to five awake neighbours each offer a gift and you take two at most. More people means more
choice, not more power, so most gifts have a cost. A remembered Echo can be taken as one of the two, and
counts as binding a spirit. Each campaign tells the story from the beginning, but whoever is home stays home.

## Scenes that answer the player

`scripts/data/scene_library.gd` holds the words and `scripts/run/storyteller.gd` picks them. The campaign keeps a
list of what became of every spirit (`RunState.deeds`) and every choice made in an encounter (`RunState.choices`).

- **On the road:** at most two short scenes an act, never straight after an encounter, a campfire or a meeting.
  Whatever says most about this campaign goes first, and scenes that Rosemere hasn't heard before go ahead
  of ones that it has. About 60 so far: people who were bound or woken, choices that come back, and who is in the party.
- **Second thoughts:** some scenes let the player give a bound spirit back. The Echo leaves the deck, the count
  changes, and they go home (awake, if they were reached in the fight).
- **Everywhere else:** a second line at the campfire, the pedlar's greeting, what the princess says when an act
  ends, what Hazel says to the party in the reveal, the last lines of a defeat, and two pages after the ending: what became of each hero, and up to four loose ends.
- **The rules for writing one** are at the top of `scene_library.gd`. The plot never depends on a scene, nobody
  explains a clue, and a test checks that everybody who is named is really there.

**GUESS: what each scene gives.** Most heal a little or pay a few silver.

## Campaign

Three acts, each a branching map of five rooms and a boss: The Empty Fields (the Stone Giant),
The Drowned Library (the Royal Librarian), The Castle of Rosemere (Queen Eleanor, then Hazel, two phases each). Rooms are
fights, elites, encounters, campfires and pedlars. Wounds carry over. Downed members get back up
with 30% HP after a win. The party fully heals between acts. **GUESS: party of 4.**

## Ways to change the deck

- Card reward after releasing a spirit (1 of 3, can skip)
- Echo card from binding a spirit (1 of 3, different for every foe)
- Pedlar: buy cards, or pay to remove one (gets pricier each time)
- Campfire: upgrade a card instead of healing
- Encounters: story choices that add, remove or upgrade cards, sometimes at a cost
- Recruit at the start of act 2 (Hexer or Runesmith), who brings 4 cards
- Meet a hero on the road, or swap people at a campfire: everyone's cards travel with them

Elites and bosses also teach one member a **trait**, a permanent passive.

## Heroes on the road

Two or three times a campaign (once in each of the first two acts, and half the time in the third)
somebody who still remembers turns up after a room. Nothing on the map gives it away. Four heroes can
be met, never the same one twice:

| Hero | Plays around |
| --- | --- |
| **Melody, the Bard** | Chorus: stronger for each member who has acted this turn |
| **Jasper, the Duelist** | Counter: draws attacks and hurts whoever hits him |
| **Hob, the Keeper** | Biscuit the badger, who bites every turn and grows all fight |
| **Willow, the Gravedigger** | Unearth: brings back discards, and hits harder with a full discard pile |

Four people fight. Anyone beyond that waits **at camp**, with their cards, and can be swapped in at any
campfire. They never leave the story, so scenes and events still work with anyone on the bench. Heroes
met later arrive with more upgraded cards, traits and items. Willow is also a clue to the twist.

## Passive items

Each hero has three items nobody else can use: they start with one and find the rest. What turns up
depends on who is in the party. Elites always leave one behind, ordinary fights leave one about a third
of the time, and pedlars sell one. An item is a trigger plus ordinary card effects, all in
`scripts/data/item_library.gd`, so new ones need no code. They need a picture in `tools/items.py`.

## Seeing what will happen

Nobody should have to do sums. `CombatState` answers two questions by playing the move out on a copy of
the fight, so the answers count Strength, Exposed, Weakened, Block, items and traits, and can't disagree
with the rules (a test checks them over 60 fights):

- `preview_card()`: the total damage a card will do, shown on a red seal on the card. The seal turns gold
  when it would finish the fight. Numbers in the card's text are green when raised and violet when lowered.
- `preview_turn()`: what each hero loses if you end the turn now. It is written over their head ("−5 HP, hit
  for 8, 3 blocked") and blinks on their HP bar. The enemy's bar does the same for Burn and the like.

The enemy's panel shows its final number, with the working under it when something changed it.

## Nuance in the fights

- **Relay:** part of a card only works if the last card you played belonged to someone else. This
  rewards passing the turn around the party, and makes card order matter.
- **Choosing an ally:** heals and single-target Block now ask who they're for.
- **Ailments:** Exposed (takes 50% more), Weakened (deals 25% less), Burn. Both sides use the first two.
- **Forgotten:** dead cards some foes shuffle into your deck for that fight.
- **No dead hands:** with somebody down, a hand with nothing playable swaps one card for one a survivor can
  play. Three or more Forgotten in the hand prevent it (`FORGOTTEN_LIMIT`). **GUESS: three.**
- **Strength** and **Fades** (one use per fight) allow bigger effects without breaking long fights.
- Each member has a job: the Warden turns Block into damage, the Striker chains off others, the
  Mender runs tempo and revives, the Hexer builds Burn, the Runesmith feeds Energy and Strength.

## Balance check

`tests/run_tests.gd` plays 300 full campaigns each way with a simple greedy bot:

| | Campaigns won | Last fight won, once reached |
| --- | --- | --- |
| Release all, trust Hazel | 60% | 81% |
| Release all, leave Hazel | 61% | 77% |
| Bind all, trust Hazel | 53% | 57% |
| Bind all, leave Hazel | 47% | 50% |

The bot reaches every foe it can, because it reasons from the clues without mistakes. Turning that off hardly
changes how often it wins. In a sweep of 500 campaigns for each gift, all but one landed within 5 points of
taking none. The basket was 9 points better, so it was cut from 3 max HP to 2. A lesson and a copy together
were 9 worse, so a lesson now adds one Forgotten instead of two.

Items and new heroes made the party stronger, so foes gained 10% HP in act 1, 18% in act 2 and 25% in
act 3, and hit up to 10% harder. Among the new heroes the bot does best with Hob and worst with Jasper,
whose Counter needs planning it can't do. The princess and the choice of Echoes made the party stronger
again, so foes gained another 10%, 15% and 18% HP by act. Before the twist it was 36% releasing and 43% binding. Bind-everything runs mostly die to Hazel;
release-everything runs die all along the road, which is the trade we want. A thoughtful player
should do better. Treat this as "not broken", not as tuned.

## Not built yet (ideas, not commitments)

- Fights with more than one enemy
- Music
