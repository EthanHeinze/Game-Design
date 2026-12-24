class_name Story
extends RefCounted
## The campaign: why the party is fighting, who they meet, and how it can end. It is told like a fairy
## tale, in the past tense, but plainly: short sentences, one idea at a time, and the cause before the effect.
## The chain behind all of it: a spell to save the princess goes wrong, the Queen loses hope, her grief
## spreads to the kingdom, and people work until they are Hollowed. See docs/DESIGN_NOTES.md.
## Event options run the ops listed in RunState.apply_ops().

const TITLE := "The Hollowing"
const TAGLINE := "A Queen has lost all hope, and her kingdom with it.\nBring her daughter home."

## Everything the player needs before the first fight: what happened, who they are, where they are going
## and why. Each page says one thing. Which healer cast the spell comes out at the end (REVEAL_*).
## "PARTY" and "CHOICE" are pages of their own in main.gd: the heroes in a row, and what releasing and
## binding a spirit do.
const INTRO := [
	{"title": "The Princess", "art": "people/princess", "place": "crown", "text": "Once upon a time, in the kingdom of Rosemere, Princess Marigold fell ill.\n\nHer mother, Queen Eleanor, sent for the best healers in the land. None of them could make her well, and every day she grew weaker."},
	{"title": "The Spell", "art": "people/chained_tome", "place": "rite", "text": "Late one night, one of the healers cast a great spell to save her. It went wrong.\n\nIn the morning the princess's bed was empty. None of the healers would say who had cast the spell, and the Queen was told that her daughter was dead."},
	{"title": "The Queen's Grief", "art": "people/queen", "place": "crown", "text": "The Queen lost all hope. She shut herself away in the castle, and grieved day and night.\n\nBut in Rosemere, the ruler and the kingdom share one heart. Whatever the Queen feels, everybody feels. So her grief spread to every house in the land."},
	{"title": "The Hollowed", "art": "people/scarecrow", "place": "fields", "text": "It was more than people could bear. They worked, so that they would not have to feel it. They worked all day and all night, until they forgot their families, and then their own names.\n\nTheir bodies went on working, but nobody was awake inside. They were called the Hollowed."},
	{"title": "The Lost Princess", "art": "people/princess", "place": "camp", "text": "But the spell had not failed completely. Marigold was alive.\n\nIt had turned her into light, and carried her far from home, and she could not remember who she was. The Queen did not know. Nobody did."},
	{"art": "PARTY", "place": "camp", "text": "A year later, she met three people who had not been Hollowed. Bram had once been her guard, and he knew her at once. They promised to take her home."},
	{"title": "The Way Home", "art": "people/colossus", "place": "fields", "text": "If the Queen saw that her daughter was alive, she would have hope again. And when her grief ended, everyone in Rosemere would wake up.\n\nThe way to the castle led through the empty fields and the old library. The Hollowed were on every road, and they would fight anyone who got in the way of their work."},
	{"art": "CHOICE", "place": "fields", "text": "When you beat one of the Hollowed, you can free the light that is trapped inside. Give it back, or keep it and use its power."},
]
## Under everybody's feet on the "PARTY" page.
const CAST := {
	"warden": "He was away from her door on the night of the spell.",
	"striker": "Robin's brother is Hollowed, and Robin wants him back.",
	"mender": "She was one of the princess's healers.",
	"princess": "She cannot remember who she is.",
}

const ACTS := [
	{"name": "The Empty Fields", "goal": "Take the princess home, past the Stone Giant.",
		"after": "The Stone Giant stopped at last, and the road was open. The princess laughed out loud. She had remembered how.\n\nThen her light flickered, and for a moment you could see right through her.\n\n\"The spell that saved her was never finished,\" said Hazel. \"She is fading. We must find out how it works, before it is too late. The healer's book is in the old library, on the bottom shelf.\"\n\nNobody thought to ask how she knew."},
	{"name": "The Drowned Library", "goal": "Find the healer's book, before the princess fades.",
		"after": "They found the book, and Hazel read the last page aloud.\n\n\"The spell only did half its work,\" she said. \"It saved her light, but it lost her memories. Each time she remembers something, a little more of her comes back.\"\n\n\"Then she needs her mother,\" said Bram, \"and her mother needs her.\"\n\nHazel read the page again, to herself this time. Then she folded it up very small, and put it in her apron."},
	{"name": "The Castle of Rosemere", "goal": "Show the Queen that her daughter is alive."},
]

## Said by every campfire, by how much the princess has remembered.
const CAMPFIRE := [
	"The princess held her light up to the fire.\n\"Somebody is waiting for me,\" she said. \"I wish I knew who.\"",
	"\"I was ill,\" said the princess. \"My mother sat beside me, and held my hand.\nI want to tell her that I am all right.\"",
	"The princess hummed her mother's lullaby.\n\"There was somebody else there that night,\" she said. \"She was crying. She said she was sorry.\"",
]
## What everybody knows by now, for a player who has been away. Shown with the party, one for each act.
const SO_FAR := [
	"A spell to save Princess Marigold went wrong, and the Queen believes that she is dead. The Queen's grief has Hollowed the kingdom. Take Marigold home, so that her mother can hope again and everyone can wake.",
	"Marigold is alive, but the spell that saved her was never finished, and she is fading. The healer's book in the library says how it works. Nobody knows which healer wrote it.",
	"Every memory brings Marigold back a little more. Show the Queen that her daughter is alive, and her grief will end, and the kingdom will wake.",
]
const PEDLAR := "\"I write down who I am every night,\" said the pedlar, \"so don't you try to cheat me.\""

const RECRUIT_TEXT := "Two travellers were sheltering on the library steps, but there was only room in the boat for one more.\n\nWhoever you choose will bring 4 cards."

## Meeting a wanderer. Their own words are in PartyLibrary, under "found".
const MEETING_TITLE := "Someone Who Remembers"
const MEETING_JOIN := "{who} brings 4 cards and items of their own. {item}"
const MEETING_PART := {"label": "Share supper and say goodbye", "hint": "Everyone heals 8. You will not meet {who} again.",
	"result": "You shared what food there was. By morning {who} was only a small shape on the road, walking the other way, and still remembering."}
const MEETING_FULL := "Only four can fight at once, and the rest look after the camp. Who will wait there for now? They keep their cards with them, and you can change your mind at any campfire."

# ------------------------------------------------------------------ the twist
# Hazel is the healer who cast the spell. She hid that it had gone wrong, and told the Queen that Marigold
# was dead. Now she means to finish it, with the light of everyone who is Hollowed.
# Clues on the way: she knows where the book is, the page she reads twice, the princess, who won't sit
# beside her, LAST_PAGE_TEXT, Willow's empty coffin, and the Sickroom.
# {who} is the recruit the party didn't pick in act 2. See RunState.stand_in().

const LAST_PAGE_TITLE := "The Page She Read Twice"
const LAST_PAGE_TEXT := "That night, Robin spoke in a whisper. \"Hazel knew where to find that book. She read the last page twice, and only told us about it once. And the princess will not sit beside her. What is she hiding?\"\n\nAcross the fire sat {who}, who had been left behind on the library steps, and had walked the long way round to find you. But there were only four places in the party."
const LAST_PAGE_LEAVE_CAMP := "Hazel goes for good, and takes her cards. {who} waits at your camp with 4 cards and as many traits and items as Hazel had."
const LAST_PAGE_KEEP := {"label": "Trust Hazel", "hint": "Your party and deck stay as they are.",
	"result": "\"She has looked after us all this way,\" said Bram. \"She wants to see the princess safe as much as we do.\"\n\nHazel had heard every word. \"More than you know,\" she said."}
const LAST_PAGE_LEAVE := {"label": "Leave Hazel by the river", "hint": "Hazel goes, and her cards leave your deck. {who} joins with 4 cards and as many traits and items as Hazel had.",
	"result": "She did not argue. \"Then you had better take these,\" she said, and gave you her second-best bandages.\n\nWhen you looked back from the top of the hill, she was gone. She had not taken the road home. She had taken the road to the castle."}

const REVEAL_QUEEN := "The Queen fell to her knees. The princess knelt down beside her, and began to sing. It was the lullaby that her mother had made up for her, and nobody else in the world knew the words.\n\n\"Marigold,\" said the Queen. \"You are alive.\"\n\n\"Marigold,\" said the princess. \"Yes. That is my name.\"\n\nThen the Queen let go of her grief. It rolled out of her hands, a ball of violet light, and away across the floor."
const REVEAL_KEPT := "It came to rest against Hazel's shoe, and she picked it up.\n\n\"Thank you,\" she said to you. \"I could never have taken it from her on my own.\"\n\n{hazel}\n\nMarigold stepped back. \"It was you,\" she said. \"You were there that night.\""
const REVEAL_LEFT := "It came to rest against somebody's shoe. Hazel had followed you, and she picked it up.\n\n\"You were right to leave me by the river,\" she said. \"But I needed somebody to take this from her.\"\n\n{hazel}\n\nMarigold stepped back. \"It was you,\" she said. \"You were there that night.\""
const REVEAL_WHY := "\"I cast the spell,\" said Hazel. \"It went wrong, and I could not find you. I was ashamed. So I told the Queen that you were dead, and I let her give up hope. All of this came from that.\n\n\"But I can still finish it. The spell only needs more light, and the light of everyone who is Hollowed is caught in here. If I burn it all, Marigold will live.\"\n\n\"And what about them?\" said Bram.\n\n\"They will never wake,\" said Hazel. \"But I will have saved her. Give me the princess.\""
const REVEAL_TEAM_KEPT := "\"No,\" said Marigold. \"Not like that.\" She let go of her mother's hand and stood beside you, shining.\n\nHazel was not one of you any more. But {who} had followed you all the way, and came running up the stairs to take her place. And you still knew everything that Hazel had taught you."
const REVEAL_TEAM_KEPT_RULES := "{who} joins with 4 upgraded cards and as many traits and items as Hazel had. Hazel's cards stay in your deck as Lessons, which nobody has to be standing to play. Everyone is fully healed, and Marigold's help now gives Strength too."
const REVEAL_TEAM_LEFT := "\"No,\" said Marigold. \"Not like that.\" She let go of her mother's hand and stood beside you, shining.\n\n\"I knew it,\" said Robin, and did not sound at all pleased."
const REVEAL_TEAM_LEFT_RULES := "Everyone is fully healed, and Marigold's help now gives Strength too."

const EVENTS := {
	# ------------------------------------------------ Act 1
	"set_table": {"act": 0, "name": "The Supper Table",
		"text": "A family of four sat at supper in their working aprons. All of them were Hollowed. They lifted empty spoons to their mouths and put them down again, over and over. On the stove behind them, a pot of stew was still warm.",
		"options": [
			{"label": "Eat with them", "hint": "Everyone heals 8.", "ops": [["heal_all", 8]],
				"result": "You pulled up some stools, and Hazel asked them all about their day. Nobody answered. But for a moment, the spoons went more slowly."},
			{"label": "Search the house", "hint": "Gain 45 silver. Add a Forgotten to your deck.", "ops": [["silver", 45], ["card", "forgotten"]],
				"result": "There was silver under a loose floorboard, in a jar marked: for the wedding. You took it, and tried to forget the jar."},
		]},
	"familiar_hood": {"act": 0, "name": "The Boy at the Well",
		"text": "Robin stopped short. Beside the well stood a boy in a red hood. He drew up the bucket, tipped it out, and drew it up again. The grass all round him had drowned.\n\n\"That's my brother,\" said Robin. \"That's Wren. He started working on the day the bells rang for the princess, and he never stopped.\"",
		"options": [
			{"label": "Let Robin talk to him", "hint": "Robin loses 6 HP and learns Follow Through+.", "ops": [["hurt", "striker", 6], ["card_up", "follow_through"]],
				"result": "Robin talked until it was dark, and Wren never once turned round. But when Robin gave up and threw a punch at him, he caught it, just as he used to when they were small."},
			{"label": "Lead Robin away", "hint": "Upgrade a card of your choice.", "ops": [["pick_upgrade"]],
				"result": "\"We will come back for him,\" said Bram, \"when this is over.\" Robin sharpened every blade you owned that night, and did not say a word."},
		]},
	"remembering_child": {"act": 0, "name": "The Girl Who Painted Names",
		"text": "A girl was painting names on the side of a barn. She had already filled one wall.\n\n\"If I paint them, people can find them again when they wake up,\" she said. \"Have you got any more?\"",
		"options": [
			{"label": "Give her one of yours", "hint": "Remove a card from your deck.", "ops": [["pick_remove"]],
				"result": "She painted it carefully, near the top, where the rain would not reach. You had one thing less to carry, and you felt lighter for it."},
			{"label": "Give her silver for paint", "hint": "Pay 25 silver. Everyone gains 3 max HP.", "needs_silver": 25, "ops": [["silver", -25], ["max_hp_all", 3]],
				"result": "She bought blue. By morning your own names were up on the wall, and beside them, in the biggest letters of all: Marigold.\n\nThe princess read it twice. \"It is pretty,\" she said. \"I wish I could remember it.\""},
		]},
	"horseshoe_heap": {"act": 0, "name": "The Horseshoe Heap",
		"text": "A blacksmith was making horseshoes, and he was Hollowed. The heap behind him was higher than his roof, though there was not a horse left in the village.\n\nHe had not let his fire go out for a year. It was the hottest forge that any of you had ever seen.",
		"options": [
			{"label": "Share his forge", "hint": "Everyone loses 5 HP. Upgrade 2 cards of your choice.", "ops": [["hurt_all", 5], ["pick_upgrade"], ["pick_upgrade"]],
				"result": "He never stopped, so you had to work around his hammer. It was a long night, and there were a lot of burnt fingers. But he knew his trade, and you learned by watching him."},
			{"label": "Take some horseshoes to sell", "hint": "Gain 35 silver.", "ops": [["silver", 35]],
				"result": "You filled a sack, and sold it by weight to a pedlar on the road. When you looked back, the heap was already as high as before."},
		]},
	"beekeeper": {"act": 0, "name": "The Beekeeper",
		"text": "Forty beehives stood in a row. The beekeeper was Hollowed. He lifted the lid of each hive, looked in, and put it back, and at the end of the row he turned round and began again.\n\nHe had forgotten about the honey. Nobody had taken any for a year, and it was running down the legs of the hives.",
		"options": [
			{"label": "Take a hive each", "hint": "Everyone gains 3 max HP, then loses 6 HP.", "ops": [["max_hp_all", 3], ["hurt_all", 6]],
				"result": "The bees did not like it. Everyone was stung, and Robin was stung on the nose. But there was honey on your bread for weeks, and you were all the stronger for it."},
			{"label": "Send Bram, in his armour", "hint": "Everyone heals 10, then Bram loses 8 HP.", "ops": [["heal_all", 10], ["hurt", "warden", 8]],
				"result": "Bram said that no bee could sting through steel. This was true, but there were gaps. He came back with a full bucket, and walked a long way behind the rest of you until the last bee had found its way out."},
		]},
	# ------------------------------------------------ Act 2
	"margin_notes": {"act": 1, "name": "The Healer's Notebooks",
		"text": "On a low shelf lay the notebooks of the healer who cast the spell. There was no name in them. On every page she had tried another way to save the princess, and crossed it out.\n\nOn the last page it said: I will not lose her. I do not care what it costs.\n\nHazel read it over your shoulder, and said nothing.",
		"options": [
			{"label": "Read them together", "hint": "Hazel learns Circle of Care+.", "ops": [["card_up", "circle_of_care"]],
				"result": "There was good medicine in there, as well as the spell. Hazel hardly had to look at the page. She seemed to know it by heart."},
			{"label": "Take a page", "hint": "Gain the Echo Forbidden Page. Counts as binding a spirit.", "ops": [["card", "echo_chained_tome"], ["bound", 1]],
				"result": "The page hummed in your hand. It was a strong spell, and it did not care who it hurt."},
			{"label": "Burn them", "hint": "Remove a card from your deck.", "ops": [["pick_remove"]],
				"result": "They burned violet, and then like any other paper. Hazel watched until there was nothing left."},
		]},
	"letter_k": {"act": 1, "name": "The Drawers of Names",
		"text": "There were drawers from the floor to the ceiling, with a card for everyone in Rosemere. When somebody was Hollowed and forgot their name, it faded from their card. Most of the cards were blank already.",
		"options": [
			{"label": "Copy out as many as you can", "hint": "Everyone loses 4 HP. Counts as releasing 2 spirits.", "ops": [["hurt_all", 4], ["released", 2]],
				"result": "You wrote until your fingers ached. When these people woke up, there would be somebody who could tell them their names."},
			{"label": "Look for your own", "hint": "One party member learns a trait.", "ops": [["trait"]],
				"result": "Your own names were still there, as dark as the day they were written. It was good to see them."},
		]},
	"drowned_reader": {"act": 1, "name": "The Drowned Reader",
		"text": "Deep under the water, a woman sat at a desk and turned the pages of a book. She looked up, and held it out to you.",
		"options": [
			{"label": "Take the book", "hint": "Choose 1 of 3 rare cards.", "ops": [["rare_reward"]],
				"result": "The pages were blank until you touched them. After that, they were all about you."},
			{"label": "Give her a lantern", "hint": "Pay 30 silver. Everyone heals 14.", "needs_silver": 30, "ops": [["silver", -30], ["heal_all", 14]],
				"result": "She read by the light of it. The whole drowned room turned gold, and for a little while it was only a library."},
		]},
	"book_raft": {"act": 1, "name": "The Raft of Books",
		"text": "The next room was under water from wall to wall. Two sisters had tied a hundred heavy books together to make a raft, and they had been arguing ever since about which of them was captain. It had kept them both awake for a year.\n\n\"You can pay,\" said one.\n\n\"Or you can leave something behind,\" said the other. \"You are much too heavy.\"",
		"options": [
			{"label": "Pay the fare", "hint": "Pay 40 silver. Everyone gains 5 max HP.", "needs_silver": 40, "ops": [["silver", -40], ["max_hp_all", 5]],
				"result": "The raft leaked, so the fare included a swimming lesson. By the time you reached the far side, even Bram could float."},
			{"label": "Leave something behind", "hint": "Remove a card from your deck.", "ops": [["pick_remove"]],
				"result": "They dropped it over the side, and the raft rose an inch. Each of them said that it had been her idea."},
			{"label": "Swim across", "hint": "Everyone loses 6 HP. Gain 55 silver.", "ops": [["hurt_all", 6], ["silver", 55]],
				"result": "The water was bitterly cold. Halfway over, Robin kicked something hard on the bottom. It was the box where people used to pay for their late books, and it was nearly full."},
		]},
	"clock_room": {"act": 1, "name": "The Clock Room",
		"text": "There were three hundred clocks in the clock room, and the man who looked after them was Hollowed. He wound them one at a time. By the time he reached the last, the first had run down, so he could never stop.\n\nThe smallest clock was shining. He had held it so often that his light had gone out of him and into it.",
		"options": [
			{"label": "Give him back his light", "hint": "Everyone heals 10. Counts as releasing a spirit.", "ops": [["heal_all", 10], ["released", 1]],
				"result": "You opened the little clock, and the light went back to him. He sat down with the key in his hand. One by one the clocks ran down, and when it was quiet you all slept until morning."},
			{"label": "Keep the clock", "hint": "Gain the Echo Alarm Bell. Counts as binding a spirit.", "ops": [["card", "echo_alarm_bell"], ["bound", 1]],
				"result": "It rang whenever there was danger, and it never needed winding. When you left, he was reaching for it on the shelf. His hand closed on nothing, and he went on to the next."},
		]},
	# ------------------------------------------------ Act 3
	"brams_post": {"act": 2, "name": "Bram's Door",
		"text": "At the end of the passage was a plain door, and beside it a worn patch of floor where a guard would stand.\n\n\"This was my post,\" said Bram. \"That night she was cold, and I went to fetch her a blanket. I was only gone two minutes. When I came back, there was a light under the door, and then she was gone.\"\n\nThe princess slipped her hand into his.",
		"options": [
			{"label": "Stand watch with him", "hint": "Bram gains 10 max HP and heals fully.", "ops": [["max_hp", "warden", 10], ["heal", "warden", 999]],
				"result": "Nobody told him it was not his fault. You stood there with him, all of you, until the candle burned out."},
			{"label": "Tell him to be angry", "hint": "Bram learns Shattering Blow+.", "ops": [["card_up", "shattering_blow"]],
				"result": "The door did not survive. Afterwards Bram laughed, for the first time since the fields, but it was not a happy sound."},
		]},
	"princess_room": {"act": 2, "name": "The Princess's Room",
		"text": "There was an old rocking horse, and a row of pencil marks climbing the door frame, one for every birthday. Nobody had moved a thing since she was lost.\n\nThe princess went straight to the bed, and picked up a cloth rabbit with one flat ear. She did not know why she was crying.",
		"options": [
			{"label": "Take the rabbit to the Queen", "hint": "The Queen starts her fight with 25 less HP.", "ops": [["queen_hp", -25]],
				"result": "If anything could make the Queen believe you, it was this. The princess carried it in her arms the whole way."},
			{"label": "Leave it, and take the jewels", "hint": "Gain 90 silver.", "ops": [["silver", 90]],
				"result": "You would need the money more than an empty room did. The princess put the rabbit back on the pillow, and followed you out."},
		]},
	"sickroom": {"act": 2, "name": "The Sickroom",
		"text": "There was a narrow bed, a hard chair, and a row of brown bottles in a perfectly straight line. This was where the healers had looked after the princess.\n\nOne of them had kept a chart on the wall, in small, neat handwriting. The last night had been cut out of it. The princess would not come in.",
		"options": [
			{"label": "Take the medicines", "hint": "Everyone heals 14.", "ops": [["heal_all", 14]],
				"result": "Every bottle had a label in the same small, neat handwriting. So did the bandages in your own bag. They were Hazel's."},
			{"label": "Study the chart", "hint": "Upgrade a card of your choice.", "ops": [["pick_upgrade"]],
				"result": "Somebody had sat in that chair for nine days and nights without sleep, trying to save her. You learned a great deal from it, but there was no name."},
		]},
	"empty_court": {"act": 2, "name": "The Silent Ball",
		"text": "A hundred Hollowed courtiers were dancing, though there was no music. They had not stopped for a year. Each of them had a faint light in their chest, just where you could reach it.",
		"options": [
			{"label": "Reach in", "hint": "Gain the Echoes Cruel Joke and Empty Armour. Counts as binding 2 spirits.", "ops": [["card", "echo_mirror_jester"], ["card", "echo_court_knight"], ["bound", 2]],
				"result": "Two of the dancers stopped. The other ninety-eight stepped neatly round them."},
			{"label": "Dance with them", "hint": "Everyone heals 10. Upgrade a card of your choice.", "ops": [["heal_all", 10], ["pick_upgrade"]],
				"result": "It was a slow dance. Bram bowed, and the princess took his arm, and for the length of one song she remembered every step."},
		]},
	"queens_tray": {"act": 2, "name": "The Queen's Supper",
		"text": "The cook and the footman were both Hollowed. She made the Queen's supper, and he carried it upstairs. The Queen never took more than a bite, so he carried it down again, and the cook began another.\n\nThere were nine suppers on the kitchen table, and most of them were still warm.",
		"options": [
			{"label": "Eat the suppers", "hint": "Everyone heals 14.", "ops": [["heal_all", 14]],
				"result": "You ate eight of them, and Robin put the ninth in a pocket for later. The cook cleared the plates away, and began another."},
			{"label": "Make her some toast", "hint": "The Queen starts her fight with 15 less HP.", "ops": [["queen_hp", -15]],
				"result": "Bram burned the first two slices. The princess cut the crusts off the third, and could not say why. The footman took it upstairs, and this time he came down with an empty plate."},
		]},
	"treasury": {"act": 2, "name": "The Treasury",
		"text": "Two Hollowed treasurers sat between two chests. One of them counted the silver out of the first chest and into the second. The other counted it back again.\n\nBehind them were the things that people had handed in when they left the castle. There was a great shield with a paper label, and the label said: Bram.",
		"options": [
			{"label": "Fill your pockets", "hint": "Gain 130 silver. Add 2 Forgottens to your deck.", "ops": [["silver", 130], ["card", "forgotten"], ["card", "forgotten"]],
				"result": "You counted it all the way up the stairs, so as not to lose any. By the top you knew exactly how much there was, and there were other things that you did not know any more."},
			{"label": "Ask for Bram's shield", "hint": "Bram learns Hold the Line+.", "ops": [["card_up", "hold_the_line"]],
				"result": "The treasurers would not let go of it until he had signed for it, twice. It was heavier than he remembered. He carried it on his arm for the rest of the day, to get used to it again."},
		]},
}

const ENDINGS := {
	"dawn": {"name": "The Long Morning", "place": "dawn",
		"text": "Hazel dropped her staff, and sat down on the steps of the throne. \"I only wanted to save her,\" she said.\n\nThen the hall began to fill with light. Everyone you had set free had come to help. Hazel had wanted to take their light, but they each gave a little of their own, and it was enough. The spell was finished at last.\n\nMarigold looked down at her hands. They were warm, and you could not see through them. Her mother held on to them, and laughed, and cried, and would not let go.\n\nAll over Rosemere, people put down their rakes and their buckets and their pens. They remembered their names, and they went home. At the well, a boy in a red hood looked up and said, \"Robin?\"",
		"tail": "The princess was home, and the kingdom was awake."},
	"road": {"name": "The Road Home", "place": "dawn",
		"text": "Hazel dropped her staff, and the violet light went out. The Queen had her hope back, and her grief was over.\n\nAll over Rosemere, people began to wake. But not everyone did. You had kept some of their lights for yourselves, and those people went on working.\n\nThere was not enough light to finish the spell. Marigold was home, and she knew her name, but she was still only a light in the shape of a girl. \"I am here,\" she told her mother. \"That is enough for now.\"\n\nSo you set out again, to give back every light that you had taken.",
		"tail": "The princess was home, but some of the kingdom still slept. Release more spirits to find another ending."},
	"crown": {"name": "The New Crown", "place": "rite",
		"text": "Hazel looked at all the lights that you had taken and kept.\n\n\"You did what I did,\" she said. \"You used them, because you thought you had a good reason.\"\n\nWhen she fell, the violet light came to you, because you were the strongest one left. It was heavy, and it was full of grief. You found that if you kept busy, you did not have to feel it.\n\nA girl made of light was pulling at your sleeve, and asking you to stop. You could not think who she was.",
		"tail": "You won, but the kingdom never woke. Bind fewer spirits to find another ending."},
}

## Over what became of the heroes, by ending, and over the page after it. Both come from SceneLibrary.
const AFTER_TITLE := {"dawn": "And Afterwards", "road": "And Afterwards", "crown": "And After That"}
const LOOSE_ENDS_TITLE := "Here and There"

const DEFEAT := "You could not go any further. The grief caught up with you there on the road, and it was too heavy to carry. So you began to pick up stones, and to put them in a row, because it was easier than feeling it.\n\nThe princess waited beside you until morning. Then she went on alone, to look for somebody else who could take her home."


static func event_ids(act: int) -> Array[String]:
	var out: Array[String] = []
	for id in EVENTS:
		if EVENTS[id]["act"] == act:
			out.append(id)
	return out


## Picture shown beside each event.
const EVENT_ART := {
	"set_table": "icons/fire_camp", "familiar_hood": "people/striker", "remembering_child": "icons/scroll",
	"margin_notes": "icons/scroll", "letter_k": "icons/cards", "drowned_reader": "icons/eye",
	"brams_post": "people/warden", "princess_room": "people/princess", "sickroom": "icons/heart", "empty_court": "people/mirror_jester",
	"horseshoe_heap": "icons/flame", "beekeeper": "people/warden", "book_raft": "icons/scroll",
	"clock_room": "icons/gear", "queens_tray": "icons/crown", "treasury": "icons/coins",
}


# ------------------------------------------------------------------ Rosemere, between campaigns
# Every campaign tells the story from the beginning, but whoever has been freed stays home. STAYS_HOME says so.
# {who} is a full name and {short} what friends call them.

const STAYS_HOME := "The story will start again from the beginning. But a light that has come home stays home, however the story ends."
const AGAIN_TITLE := "Once Upon a Time, Again"
const AGAIN_TEXT := "The story starts again from the beginning. The Queen is grieving, and the princess is far from home.\n\nBut a light that has come home stays home. Everyone you set free is still in Rosemere, and always will be."

const ROSEMERE_EMPTY := "There is a hook here for everyone who was Hollowed. Set them free on the road, and their pictures will hang here for good."
const ROSEMERE_HINT := "Choose a picture to see who it is."
const ROSEMERE_FULL := "Everyone is home, and everyone is awake."
const ROSEMERE_HOOK_NAME := "An empty hook"
const ROSEMERE_HOOK := "Somebody is still out there on the road. This hook is for their picture."
const ROSEMERE_ASLEEP := "The light of {who} is home, but {short} has not woken up yet. If you meet {short} on the road again, and reach them during the fight, they will wake up."
const ROSEMERE_NO_NEWS := "Nobody new came home this time. The hooks are ready for whenever they do."
const ROSEMERE_WOKE := "{who} is awake"
const ROSEMERE_CAME := "{who} is home, but asleep"
const ROSEMERE_CAME_TEXT := "Their light is in bed, fast asleep. Somebody still has to reach them."

const GATE_TITLE := "At the Gate"
const GATE_TEXT := "Your neighbours have come to see you off. Take up to two gifts, or none."
const GATE_ONE := "A neighbour has come to see you off, and brought you a gift."
const GATE_ECHO_ONLY := "Nobody is awake to see you off. But Rosemere remembers an Echo."
const GATE_ECHO_TITLE := "Or take an Echo"
const GATE_ECHO_ALONE := "Take it with you?"
const GATE_ECHO_COST := "You start with this card. It counts as binding 1 spirit, so the last fight will be harder."
const GATE_FULL := "You have two already"

# The choice after a fight, by what it means for this person. Their name is only used if you reached them.
const RELEASE_WAKES := "{who} will wake up at home, in Rosemere."
const RELEASE_ASLEEP := "Their light will go home to Rosemere, asleep. You did not reach them, so they will not wake up yet."
const RELEASE_STILL_ASLEEP := "Their light will go back to Rosemere. You did not reach them, so they will still be asleep."
const RELEASE_AWAKE := "They will go back to Rosemere, where they are awake already."
const RELEASE_NOBODY := "Give the light back, so that they can wake up when the grief ends."
const BIND := "Or Bind it: keep an Echo that anybody can play. The last fight will be harder.\n{home}"
const BIND_AWAY := "They will not come home, but Rosemere will remember the Echo."
const BIND_HOME := "They are safe at home already, and Rosemere will remember the Echo."
const BIND_NOBODY := "They stay Hollowed."
const REWARD_WOKE := "{who} is awake at home. Choose a card."
const REWARD_HOME := "The light is on its way home. Choose a card."

const HOW_TO_REACH := "Every one of the Hollowed used to be somebody. The same foe can be a different person each time you meet it.\n\nWatch what it does. You see a clue when the fight starts, and more as it goes on. Some heroes are quick to notice certain things, and they see them as soon as they play a card.\n\nWhen you think you know who it is, you can try to reach them. It costs 1 Energy, and you get one try each turn. If you are wrong, the foe gets stronger. If you are right, it stops what it was doing and is Weakened.\n\nIf you release somebody you have reached, they wake up at home in Rosemere. If you release them without reaching them, they go home asleep. Either way, they stay there for good, even if you lose. Neighbours who are awake will bring you gifts before you set out."
