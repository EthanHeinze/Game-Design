# Design notes: The Hollowing

**Spoilers:** this file gives away the ending.

Everything marked **GUESS** was picked to get something playable. It's here to be argued with.

## Why we are fighting

The rule behind everything: **a person's light is their love, and grief is the same light once somebody has
gone.** No spell can take one and leave the other.

1. Princess Marigold falls ill. Queen Eleanor keeps working and keeps telling her "soon", sure there will be
   time. Marigold dies while her mother is at her desk.
2. The Queen never wants to forget her. She only asks Hazel to make the blame stop.
3. The spell whispers "keep busy, and it won't hurt". People bury themselves in work until their lights go
   out, and their bodies carry on with the job. They are the Hollowed.
4. The dead live on in other people's lights. As those go out, Marigold loses her name, her face and herself.
5. One light is left: the Queen's own. When she felt the spell reach for it she let it go out of the window, and
   it took Marigold's shape. The Queen has been holding the spell shut with both hands ever since.

The people who still remember are the ones who stopped to grieve, or never took to work. Hazel is the odd
one out, and the opening says so: her hands are never still.

### What the player learns, and when

The opening has to be enough to stand on; the blame comes out later. Keep new story in the right act.

| When | What is told |
| --- | --- |
| Opening | The light, the spell, the Hollowed, who the party are, the way home and why the Queen matters |
| Act 1 | Each foe shows the work that swallowed them. The princess remembers the word "soon" |
| Act 2 | The princess remembers waiting under a desk. The last page: what the Queen asked for, and how it ends |
| Act 3 | The Queen's notes in the Sickroom, and Bram's month of weeping |
| The Queen falls | She let her own light go, and it became Marigold |
| Last fight | Hazel's part |

Everything the plot needs is on screens that every campaign passes through, whether or not Hazel is there.
Encounters only add to it. The Party screen has a short "story so far" for each act (`Story.SO_FAR`).

She knocks at the door of the last three people who remember, and they promise to take her home to her
mother. Each has a stake in it:

- **Bram, the Warden**, was guarding the princess the day she died.
- **Robin, the Striker**, has a brother, Wren, who has already been hollowed.
- **Hazel, the Mender**, wrote the spell, and says she can unwrite it.

The foes aren't monsters. Each one was somebody, and you find out who when it falls.

It is all told like a fairy tale: past tense, whole sentences, simple words, and names an English reader
can say at first sight. Rules text stays short and plain. Keep both for anything new.

## The princess

Marigold, about 18 when she died, walks with the party as the **Lost Princess**, with a light in her hand. She can't be hurt and isn't one of the four. Once in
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

There are two kinds of guilt about one night, and each hides the other. The Queen blames herself for not
coming. But Marigold was Hazel's patient, and died of a wrong dose. Hazel let the Queen think it was the
waiting, and when she was asked to take the Queen's blame away, she made the spell big enough to take her own.
It worked on everybody but her, so she means to put out the last light that knows Marigold: then it never happened. The Queen has been holding the spell shut, and Hazel needed the party to break her grip.
Once the Queen falls, Hazel takes the light and is the final boss.

- **Clues:** the healer whose hands are never still; the bags she packs twice; the page only she can read, and reads twice; the princess,
  who never sits beside her; Robin's doubts; the Sickroom encounter. The map and card text never name her as the last fight.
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
- **Strength** and **Fades** (one use per fight) allow bigger effects without breaking long fights.
- Each member has a job: the Warden turns Block into damage, the Striker chains off others, the
  Mender runs tempo and revives, the Hexer builds Burn, the Runesmith feeds Energy and Strength.

## Balance check

`tests/run_tests.gd` plays 300 full campaigns each way with a simple greedy bot:

| | Campaigns won | Last fight won, once reached |
| --- | --- | --- |
| Release all, trust Hazel | 52% | 84% |
| Release all, leave Hazel | 53% | 74% |
| Bind all, trust Hazel | 59% | 62% |
| Bind all, leave Hazel | 52% | 54% |

Items and new heroes made the party stronger, so foes gained 10% HP in act 1, 18% in act 2 and 25% in
act 3, and hit up to 10% harder. Among the new heroes the bot does best with Hob and worst with Jasper,
whose Counter needs planning it can't do. The princess and the choice of Echoes made the party stronger
again, so foes gained another 10%, 15% and 18% HP by act. Before the twist it was 36% releasing and 43% binding. Bind-everything runs mostly die to Hazel;
release-everything runs die all along the road, which is the trade we want. A thoughtful player
should do better. Treat this as "not broken", not as tuned.

## Not built yet (ideas, not commitments)

- Fights with more than one enemy
- Unique art per card
- Music
- Something that carries over between campaigns
