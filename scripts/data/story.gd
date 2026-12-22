class_name Story
extends RefCounted
## The campaign: why the party is fighting, who they meet, and how it can end. It is told like a fairy
## tale: in the past tense, in whole sentences, and in words that are easy to say aloud.
## The rule behind all of it: a person's light is their love, and grief is the same light once somebody has
## gone. The spell puts it out by keeping people busy, until only the work is left. See docs/DESIGN_NOTES.md.
## Event options run the ops listed in RunState.apply_ops().

const TITLE := "The Hollowing"
const TAGLINE := "A kingdom has forgotten how to grieve.\nHelp its lost princess find the way home."

## Everything the player needs before the first fight: what the light is, what became of the kingdom, who
## they are, where they are going and why. Who is to blame comes out later, an act at a time (ACTS, REVEAL_*).
## "PARTY" and "CHOICE" are pages of their own in main.gd: the heroes in a row, and what releasing and
## binding a spirit do.
const INTRO := [
	{"art": "people/queen", "place": "crown", "text": "Once upon a time, in the kingdom of Rosemere, everybody carried a small light. It was made of all the people they loved. When somebody died, the light they had lit in you did not go out. It burned instead, and that was called grief.\n\nThen one spring the Queen's only daughter fell ill, and died, and the whole kingdom burned with it."},
	{"art": "people/scarecrow", "place": "fields", "text": "Not long after, a spell came creeping out of the castle. It knocked at every door in Rosemere, and it whispered: keep busy, and it won't hurt.\n\nSo people kept busy. They worked through supper, and then through the night, until their lights went out and there was nobody left inside. But their hands knew the work by heart, and their hands went on. People call them the Hollowed."},
	{"art": "people/princess", "place": "crown", "text": "The dead live on in the lights of those who loved them, and now those lights were going out. The princess lost her name, and then her face, and then every song she had ever sung.\n\nBut there was one light that the spell never caught. It slipped away into the dark, and there it remembered the shape of her. All she knew was that she wanted to go home."},
	{"art": "PARTY", "place": "camp", "text": "Only three people still remembered her: a knight who had put down his sword to weep, a thief who had never done a day's work, and a healer whose hands were never still. They promised to take her home."},
	{"art": "people/colossus", "place": "fields", "text": "It was a long way. First came the empty fields, where the Stone Giant stood across the road. Then came the old library, where Hazel had left her book of spells. And at the end of it all was the castle.\n\nNobody had seen the Queen since the spring. But if anybody could end the spell, it was the Queen, and if anybody could reach her, it was her daughter."},
	{"art": "CHOICE", "place": "fields", "text": "When one of the Hollowed falls, their light comes loose. You can let it rest, or you can put it back to work."},
]
## Under everybody's feet on the "PARTY" page.
const CAST := {
	"warden": "He stood guard at her door, and wept there.",
	"striker": "Robin's brother worked until he was Hollowed.",
	"mender": "She wrote the spell, and hopes to undo it.",
	"princess": "Nobody says her name, so she has lost it.",
}

const ACTS := [
	{"name": "The Empty Fields", "goal": "Take the princess home, past the Stone Giant.",
		"after": "The Stone Giant came apart, one stone at a time, and four hundred small lights went up like sparks. In the quiet that followed, somebody laughed. It was the princess. She had remembered how.\n\n\"Soon,\" she said, trying the word. \"Somebody always used to say that to me.\"\n\nNobody knew who. Hazel had begun to pack the bags again, though they were packed already. \"The river has swallowed the old library,\" she said, \"and my book of spells with it. If there is a way to undo this, I will have written it down.\""},
	{"name": "The Drowned Library", "goal": "Find the book, and learn to end the spell.",
		"after": "They found the last page, written in Hazel's own secret shorthand. She read it through twice, and then she told them what it said.\n\n\"It was the Queen who asked. She never wanted to forget her daughter. But she was at her desk the night the princess died. She had kept on saying 'soon', and she only wanted the blame to stop. But love and grief and blame are all one light, and the spell put out the whole of it.\n\n\"It will end when she stops, and sits down, and lets it hurt. Nobody can do it for her.\"\n\n\"Then we bring her daughter home,\" said Bram, \"so that she can say goodbye.\"\n\nHazel folded the page up very small, and put it in her apron."},
	{"name": "The Castle of Rosemere", "goal": "Bring the princess to her mother."},
]

## Said by every campfire, by how much the princess has remembered.
const CAMPFIRE := [
	"Nobody did any work that evening, and the light in the princess's hand burned warmer.\n\"Somebody is waiting for me,\" she said. \"I wish I knew who.\"",
	"The princess laughed at the sparks, and then she was quiet.\n\"There was a desk,\" she said. \"I used to sit under it, and wait for her to finish.\"",
	"The princess hummed her mother's lullaby.\n\"She never got to the end,\" she said. \"Somebody always came to the door with a letter.\"",
]
## What everybody knows by now, for a player who has been away. Shown with the party, one for each act.
const SO_FAR := [
	"The spell keeps people too busy to grieve, until there is nobody left inside. You are taking the lost princess home to the castle, and the Stone Giant is in the way.",
	"The princess remembers somebody saying \"soon\". Hazel wrote the spell, and the way to end it is in her book, somewhere in the drowned library.",
	"The Queen was at her desk when her daughter died, and asked for the blame to be taken away. The spell took everything. It ends when she lets it hurt, so you are bringing the princess to say goodbye.",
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
# Hazel didn't just write the spell: she cast it, and not for the Queen. Marigold died in her care.
# Clues on the way: the page nobody else can read, the princess, who won't sit beside her,
# LAST_PAGE_TEXT, and the Sickroom.
# {who} is the recruit the party didn't pick in act 2. See RunState.stand_in().

const LAST_PAGE_TITLE := "The Page She Read Twice"
const LAST_PAGE_TEXT := "That night, Robin spoke in a whisper. \"Hazel read that page twice, but she only told us about it once. The princess never sits beside her. And haven't you noticed? Her hands never stop. Who else do we know like that?\"\n\nAcross the fire sat {who}, who had been left behind on the library steps, and had walked the long way round to find you. But there were only four places in the party."
const LAST_PAGE_LEAVE_CAMP := "Hazel goes for good, and takes her cards. {who} waits at your camp with 4 cards and as many traits and items as Hazel had."
const LAST_PAGE_KEEP := {"label": "Trust Hazel", "hint": "Your party and deck stay as they are.",
	"result": "\"She wrote the spell,\" said Bram. \"She ought to be there when it ends.\"\n\nHazel had heard every word. She only smiled, and went on mending the hole in your sleeve, long after it was mended."}
const LAST_PAGE_LEAVE := {"label": "Leave Hazel by the river", "hint": "Hazel goes, and her cards leave your deck. {who} joins with 4 cards and as many traits and items as Hazel had.",
	"result": "She did not argue. That was the part you could not stop thinking about.\n\n\"Then you had better take these,\" she said, and gave you her second-best bandages. When you looked back from the top of the hill, there was nobody by the river at all."}

const REVEAL_QUEEN := "The Queen fell to her knees. The princess ran to her, and for the first time in a year Eleanor's eyes were clear.\n\n\"Marigold,\" she said. \"Oh, my Marigold.\" And the princess remembered that it was hers.\n\n\"I said soon,\" said the Queen. \"I only wanted to stop hearing myself say it. I never wanted to lose a day of you. When the spell reached for my light, I opened the window and let the light go free, and it went and found you. I have been holding the spell shut with both hands ever since.\"\n\nA violet light rolled out of her fingers, and away across the floor."
const REVEAL_KEPT := "It came to rest against Hazel's shoe. She picked it up as though she had only dropped it.\n\n\"Thank you,\" she said to you. \"I could never have taken it from her on my own.\"\n\nAnd Marigold took her mother's hand, and stepped back."
const REVEAL_LEFT := "It came to rest against somebody's shoe. Hazel picked it up as though she had only dropped it.\n\n\"You were right to leave me by the river,\" she said. \"It made no difference. I only needed somebody to take this from her.\"\n\nAnd Marigold took her mother's hand, and stepped back."
const REVEAL_WHY := "\"The princess was in my care,\" said Hazel. \"Bram had gone to fetch a blanket, and I was the one in the chair. I gave her the wrong medicine.\n\n\"The Queen thought she had died of waiting, and I let her think it. She asked me to take the blame away, and I made the spell big enough to take mine too. Keep busy, and it won't hurt. I have not sat down for a year, and I still remember that night.\"\n\nThe violet light climbed up her staff.\n\n\"But the light in her hand is the last that knows her. Put it out, and it never happened, and nobody need ever be sad again. Give me the princess, and then I can rest.\""
const REVEAL_TEAM_KEPT := "She had been one of you. She was not any more.\n\nBut boots came hammering up the stairs, for {who} had never stopped following you, and everything Hazel had taught you was still yours. Then Marigold let go of her mother's hand and stood beside you, and she shone so brightly that it hurt to look."
const REVEAL_TEAM_KEPT_RULES := "{who} joins with 4 upgraded cards and as many traits and items as Hazel had. Hazel's cards stay in your deck as Lessons, which nobody has to be standing to play. Everyone is fully healed, and Marigold's help now gives Strength too."
const REVEAL_TEAM_LEFT := "\"I knew it,\" said Robin, and did not sound at all pleased.\n\nThere were four of you, and only one of her. Then Marigold let go of her mother's hand and stood beside you, and she shone so brightly that it hurt to look."
const REVEAL_TEAM_LEFT_RULES := "Everyone is fully healed, and Marigold's help now gives Strength too."

const EVENTS := {
	# ------------------------------------------------ Act 1
	"set_table": {"act": 0, "name": "The Supper Table",
		"text": "A family of four sat at supper in their working aprons. All of them were Hollowed. They lifted empty spoons to their mouths and put them down again, as if that were a job too. Somehow, the stew on the stove was still warm.",
		"options": [
			{"label": "Eat with them", "hint": "Everyone heals 8.", "ops": [["heal_all", 8]],
				"result": "You pulled up some stools, and Hazel asked them all about their day. Nobody answered. But for a moment, the spoons went more slowly."},
			{"label": "Search the house", "hint": "Gain 45 silver. Add a Forgotten to your deck.", "ops": [["silver", 45], ["card", "forgotten"]],
				"result": "There was silver under a loose floorboard. Somebody had been saving it for something. You used to know the sort of thing that people save for."},
		]},
	"familiar_hood": {"act": 0, "name": "The Boy at the Well",
		"text": "Robin stopped short. Beside the well stood a boy in a red hood. He drew up the bucket, tipped it out, and drew it up again. The grass all round him had drowned.\n\n\"That's my brother,\" said Robin. \"That's Wren. He only wanted something to do.\"",
		"options": [
			{"label": "Let Robin talk to him", "hint": "Robin loses 6 HP and learns Follow Through+.", "ops": [["hurt", "striker", 6], ["card_up", "follow_through"]],
				"result": "Robin talked until it was dark, and Wren never once turned round. But when Robin gave up and threw a punch at him, he caught it, just as he used to when they were small."},
			{"label": "Lead Robin away", "hint": "Upgrade a card of your choice.", "ops": [["pick_upgrade"]],
				"result": "\"We will come back for him,\" said Bram, \"when this is over.\" Robin sharpened every blade you owned that night, and did not say a word."},
		]},
	"remembering_child": {"act": 0, "name": "The Girl Who Painted Names",
		"text": "A girl was painting names on the side of a barn. She had already filled one wall.\n\n\"If I stop, they go away,\" she said. She looked at the princess for a long time. \"I can't think of hers. Have you got any others?\"",
		"options": [
			{"label": "Give her one of yours", "hint": "Remove a card from your deck.", "ops": [["pick_remove"]],
				"result": "She painted it carefully, near the top, where the rain would not reach. You felt lighter afterwards, and you tried not to wonder why."},
			{"label": "Give her silver for paint", "hint": "Pay 25 silver. Everyone gains 3 max HP.", "needs_silver": 25, "ops": [["silver", -25], ["max_hp_all", 3]],
				"result": "She bought blue. By morning your own names were up on the wall, and beside them she had left a space, just big enough for one more."},
		]},
	# ------------------------------------------------ Act 2
	"margin_notes": {"act": 1, "name": "Hazel's Notebooks",
		"text": "On a low shelf lay Hazel's old notebooks, full of the spell. The neater the handwriting became, the worse the ideas were. On the last page it said: keep their hands busy, and their hearts will be quiet.\n\n\"I was so proud of it,\" said Hazel.",
		"options": [
			{"label": "Read them together", "hint": "Hazel learns Circle of Care+.", "ops": [["card_up", "circle_of_care"]],
				"result": "Underneath all that cleverness was a girl who had only wanted people to stop hurting. You kept that part, and left the rest."},
			{"label": "Take a page", "hint": "Gain the Echo Forbidden Page. Counts as binding a spirit.", "ops": [["card", "echo_chained_tome"], ["bound", 1]],
				"result": "Hazel tore the page out herself. \"Don't thank me for this one,\" she said."},
			{"label": "Burn them", "hint": "Remove a card from your deck.", "ops": [["pick_remove"]],
				"result": "They burned green, and then violet, and then like any other paper."},
		]},
	"letter_k": {"act": 1, "name": "The Drawers of Names",
		"text": "There were drawers from the floor to the ceiling, with a card for everyone in Rosemere. Most of the cards were blank, and others faded as you watched. One drawer had a little crown on it, and it was empty.",
		"options": [
			{"label": "Copy out as many as you can", "hint": "Everyone loses 4 HP. Counts as releasing 2 spirits.", "ops": [["hurt_all", 4], ["released", 2]],
				"result": "You wrote until your fingers ached. You would never meet any of these people, but you said every one of their names out loud."},
			{"label": "Look for your own", "hint": "One party member learns a trait.", "ops": [["trait"]],
				"result": "Your own cards were still full. Somebody had written on them not long ago, in handwriting that nobody knew. It said: still going."},
		]},
	"drowned_reader": {"act": 1, "name": "The Drowned Reader",
		"text": "Deep under the water, a woman sat at a desk and turned the pages of a book. She looked up, and held it out to you.",
		"options": [
			{"label": "Take the book", "hint": "Choose 1 of 3 rare cards.", "ops": [["rare_reward"]],
				"result": "The pages were blank until you touched them. After that, they were all about you."},
			{"label": "Give her a lantern", "hint": "Pay 30 silver. Everyone heals 14.", "needs_silver": 30, "ops": [["silver", -30], ["heal_all", 14]],
				"result": "She read by the light of it. The whole drowned room turned gold, and for a little while it was only a library."},
		]},
	# ------------------------------------------------ Act 3
	"brams_post": {"act": 2, "name": "Bram's Door",
		"text": "At the end of the passage was a plain door, and beside it a worn patch of floor where a guard would stand.\n\n\"She was cold,\" said Bram. \"I went to fetch her a blanket. I was only gone two minutes. After that I sat down here and wept for a month. I suppose it saved me.\" The princess slipped her hand into his.",
		"options": [
			{"label": "Stand watch with him", "hint": "Bram gains 10 max HP and heals fully.", "ops": [["max_hp", "warden", 10], ["heal", "warden", 999]],
				"result": "Nobody told him it was not his fault. You stood there with him, all of you, until the candle burned out."},
			{"label": "Tell him to be angry", "hint": "Bram learns Shattering Blow+.", "ops": [["card_up", "shattering_blow"]],
				"result": "The door did not survive. Afterwards Bram laughed, for the first time since the fields, but it was not a happy sound."},
		]},
	"princess_room": {"act": 2, "name": "The Princess's Room",
		"text": "There was an old rocking horse, and a row of pencil marks climbing the door frame, one for every birthday. The Queen had walled the room up, so that the spell could not get in.\n\nThe princess went straight to the bed, and picked up a cloth rabbit with one flat ear. She did not know why she was crying.",
		"options": [
			{"label": "Take the rabbit to the Queen", "hint": "The Queen starts her fight with 25 less HP.", "ops": [["queen_hp", -25]],
				"result": "Robin carried it inside their coat, as if it might catch cold. The princess held on to one of its paws the whole way."},
			{"label": "Leave it, and take the jewels", "hint": "Gain 90 silver.", "ops": [["silver", 90]],
				"result": "Nobody would miss them, you said to yourselves. It was a long time before the princess came out of the room."},
		]},
	"sickroom": {"act": 2, "name": "The Sickroom",
		"text": "There was a narrow bed, a hard chair, and a row of brown bottles in a perfectly straight line. On the table were nine notes from the Queen, one for each day, and every one of them said: soon.\n\nThe chart on the wall was written in a neat, kind hand that you had seen before. The last night had been cut out of it with something very sharp. The princess would not come in.",
		"options": [
			{"label": "Take the medicines", "hint": "Everyone heals 14.", "ops": [["heal_all", 14]],
				"result": "Every bottle was marked with how much to give. On one of them the number had been scratched out, and written again, and scratched out."},
			{"label": "Study the chart", "hint": "Upgrade a card of your choice.", "ops": [["pick_upgrade"]],
				"result": "Somebody had sat in that chair for nine days, and written down every breath. You learned a great deal from it, but you did not learn who."},
		]},
	"empty_court": {"act": 2, "name": "The Silent Ball",
		"text": "A hundred Hollowed courtiers were dancing, though there was no music. Dancing was their work, and nobody had told them the ball was over. Each of them had a faint glow in their chest, just where you could reach it.",
		"options": [
			{"label": "Reach in", "hint": "Gain the Echoes Cruel Joke and Empty Armour. Counts as binding 2 spirits.", "ops": [["card", "echo_mirror_jester"], ["card", "echo_court_knight"], ["bound", 2]],
				"result": "Two of the dancers stopped. The other ninety-eight stepped neatly round them."},
			{"label": "Dance with them", "hint": "Everyone heals 10. Upgrade a card of your choice.", "ops": [["heal_all", 10], ["pick_upgrade"]],
				"result": "It was a slow dance. Bram bowed, and the princess took his arm, and for the length of one song she remembered every step."},
		]},
}

const ENDINGS := {
	"dawn": {"name": "The Long Morning", "place": "dawn",
		"text": "The staff went dark. Hazel sat down on the steps of the throne, a small old woman in an apron, and for once her hands were still. Behind you the hall was full, for every light you had set free had come to stand there, as faint as breath on a window.\n\nOne by one they said their names. Hazel was the last to speak. \"Marigold,\" she said, and at last she let it hurt.\n\n\"Will you sing to me?\" said Marigold. And the Queen did not say soon. She sang the lullaby through to the end. Then Marigold kissed her, and opened her hand, and her light broke softly into a thousand lights that all knew the way home.\n\nAll over Rosemere, people put down their rakes and their buckets and their pens. They sat down in the road, and wept, and knew who they were.",
		"tail": "It hurt, as it was meant to. And they carried her with them ever after."},
	"road": {"name": "The Road Home", "place": "dawn",
		"text": "The staff went dark, and Hazel lay down like somebody who had finally been allowed to sleep. The Queen tucked her own cloak around her, and nobody knew what to say.\n\nThe spell broke badly. Some people put down their work and knew themselves, and some came back in pieces, and some were only a warm chair and an open door. The Queen sat on the floor with Marigold in her arms, and would not be called away, until it was time to say goodnight.\n\nYou still carried the lights you had bound, and they were still working. All the way home you tried to find out who they had been, so that you could tell them to stop.",
		"tail": "You found most of their names. Set more spirits free to find another ending."},
	"crown": {"name": "The New Crown", "place": "rite",
		"text": "Hazel looked at everything you were carrying: all those lights, pressed small and put to work.\n\n\"Oh,\" she said, almost kindly. \"You too.\"\n\nWhen she fell, the violet light had to go somewhere, and it knew you already. It was quiet after that, and nothing hurt. There was such a lot to do. A girl with a light in her hand was pulling at your sleeve and saying a name, over and over, but you could not think whose it was.\n\nYour hands already knew the work.",
		"tail": "You won. Bind fewer spirits to find another ending."},
}

const DEFEAT := "The last of you knelt down in the road. It did not hurt. After a while you began to pick up the stones, and to put them in order, from the smallest to the largest.\n\nThe princess waited beside you until morning. Then she went on alone, to look for somebody else who remembered."


static func event_ids(act: int) -> Array[String]:
	var out: Array[String] = []
	for id in EVENTS:
		if EVENTS[id]["act"] == act:
			out.append(id)
	return out


## Picture shown beside each event.
const EVENT_ART := {
	"set_table": "icons/fire_camp", "familiar_hood": "people/striker", "remembering_child": "icons/scroll",
	"margin_notes": "people/mender", "letter_k": "icons/cards", "drowned_reader": "icons/eye",
	"brams_post": "people/warden", "princess_room": "people/princess", "sickroom": "icons/heart", "empty_court": "people/mirror_jester",
}
