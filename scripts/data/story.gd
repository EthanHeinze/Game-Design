class_name Story
extends RefCounted
## The campaign: why the party is fighting, who they meet, and how it can end. It is told like a fairy
## tale: in the past tense, in whole sentences, and in words that are easy to say aloud.
## Event options run the ops listed in RunState.apply_ops().

const TITLE := "The Hollowing"
const TAGLINE := "A grieving queen is forgetting her kingdom.\nHelp her lost daughter find the way home."

## "PARTY" and "CHOICE" are pages of their own in main.gd: the heroes in a row, and what releasing and
## binding a spirit do.
const INTRO := [
	{"art": "people/queen", "place": "crown", "text": "Once upon a time, in the kingdom of Rosemere, there lived a queen named Eleanor and her only daughter. The princess laughed at everything, and wore her mother's crown whenever nobody was looking.\n\nThen one spring the princess fell ill, and no medicine could save her. That very night, or so the story goes, the Queen asked for a spell to take away her grief."},
	{"art": "people/princess", "place": "crown", "text": "The spell began with the princess. It took her name, and then her face, and then every song she had ever sung, until nobody in the palace could say whose chair stood empty at the table.\n\nBut one small light slipped away, and out in the dark it remembered the shape of her. She had no name, and hardly any past. All she knew was that she wanted to go home."},
	{"art": "people/scarecrow", "place": "fields", "text": "The spell was still hungry. It crept out of the palace and across the kingdom, eating memories as it went. Farmers forgot their fields, and mothers forgot their children.\n\nThey all went on with their work, but there was nobody left inside to do it. People call them the Hollowed."},
	{"art": "PARTY", "place": "camp", "text": "In all of Rosemere, only three people still remembered. One night the lost princess knocked at their door, with a light in her hand, and they promised to take her home."},
	{"art": "CHOICE", "place": "fields", "text": "When one of the Hollowed falls, a spirit comes loose. What becomes of it is up to you."},
]
## Under everybody's feet on the "PARTY" page.
const CAST := {
	"warden": "He stood guard at the princess's door.",
	"striker": "Robin's brother has been Hollowed.",
	"mender": "She wrote the spell, and hopes to undo it.",
	"princess": "She has forgotten her own name.",
}

const ACTS := [
	{"name": "The Empty Fields", "goal": "Get past the Stone Giant at the end of the valley.",
		"after": "The Stone Giant came apart, one stone at a time, and the valley road lay open. In the quiet that followed, somebody laughed. It was the princess. She had remembered how.\n\nBeyond the valley, the river had burst its banks and swallowed the old royal library.\n\n\"My book of spells is in there,\" said Hazel. \"If there is a way to undo this, I will have written it down.\" She did not say what she was afraid of finding."},
	{"name": "The Drowned Library", "goal": "Find out how the spell can be undone.",
		"after": "On the last shelf they found the last page, written in Hazel's own secret shorthand. She read it through twice, and then she told them what it said.\n\n\"The spell will end when the one who asked for it is willing to grieve. Nobody can do it for her.\"\n\n\"Then we don't have to hurt the Queen,\" said Robin.\n\n\"No,\" said Bram. \"We have to bring her daughter home, and make her look.\"\n\nThe princess had begun to hum an old lullaby. Hazel folded the page up very small, and put it in her apron."},
	{"name": "The Castle of Rosemere", "goal": "Bring the princess home to the Queen."},
]

## Said by every campfire, by how much the princess has remembered.
const CAMPFIRE := [
	"The princess stood close to the fire, and the light in her hand burned a little warmer.",
	"The princess laughed at the sparks until everyone else was laughing too.",
	"The princess hummed her mother's lullaby, and that night nobody had bad dreams.",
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
const LAST_PAGE_TEXT := "That night, Robin spoke in a whisper. \"Hazel read that page twice, but she only told us about it once. And haven't you noticed? The princess never sits beside her.\"\n\nAcross the fire sat {who}, who had been left behind on the library steps, and had walked the long way round to find you. But there were only four places in the party."
const LAST_PAGE_LEAVE_CAMP := "Hazel goes for good, and takes her cards. {who} waits at your camp with 4 cards and as many traits and items as Hazel had."
const LAST_PAGE_KEEP := {"label": "Trust Hazel", "hint": "Your party and deck stay as they are.",
	"result": "\"She wrote the spell,\" said Bram. \"She ought to be there when it ends.\"\n\nHazel had heard every word. She only smiled, and mended the hole in your sleeve, and said nothing at all."}
const LAST_PAGE_LEAVE := {"label": "Leave Hazel by the river", "hint": "Hazel goes, and her cards leave your deck. {who} joins with 4 cards and as many traits and items as Hazel had.",
	"result": "She did not argue. That was the part you could not stop thinking about.\n\n\"Then you had better take these,\" she said, and gave you her second-best bandages. When you looked back from the top of the hill, there was nobody by the river at all."}

const REVEAL_QUEEN := "The Queen fell to her knees. The princess ran to her, and for the first time in a year Eleanor's eyes were clear.\n\n\"Marigold,\" she said. \"Oh, my Marigold.\" And the princess remembered that it was hers.\n\n\"I never asked for a spell,\" said the Queen. \"I wanted to miss her. I have been holding this shut with both hands, so that it could not take any more of you. I was told it was medicine.\"\n\nA violet light rolled out of her fingers, and away across the floor."
const REVEAL_KEPT := "It came to rest against Hazel's shoe. She picked it up as though she had only dropped it.\n\n\"Thank you,\" she said to you. \"I could never have taken it from her on my own.\"\n\nAnd Marigold took her mother's hand, and stepped back."
const REVEAL_LEFT := "It came to rest against somebody's shoe. Hazel picked it up as though she had only dropped it.\n\n\"You were right to leave me by the river,\" she said. \"It made no difference. I only needed somebody to take this from her.\"\n\nAnd Marigold took her mother's hand, and stepped back."
const REVEAL_WHY := "\"The princess was in my care,\" said Hazel. \"Bram had gone to fetch a blanket, and I was the one in the chair. I gave her the wrong medicine, and then there was nothing to do but watch.\n\n\"So I cast the spell. It was never for the Queen. It was for me. I only wanted to forget one night.\"\n\nThe violet light climbed up her staff.\n\n\"It worked on everyone but me. But if there is nobody left who remembers her, then it never happened, and nobody need ever be sad again. Give me the princess, and it will all be over.\""
const REVEAL_TEAM_KEPT := "She had been one of you. She was not any more.\n\nBut boots came hammering up the stairs, for {who} had never stopped following you, and everything Hazel had taught you was still yours. Then Marigold let go of her mother's hand and stood beside you, and she shone so brightly that it hurt to look."
const REVEAL_TEAM_KEPT_RULES := "{who} joins with 4 upgraded cards and as many traits and items as Hazel had. Hazel's cards stay in your deck as Lessons, which nobody has to be standing to play. Everyone is fully healed, and Marigold's help now gives Strength too."
const REVEAL_TEAM_LEFT := "\"I knew it,\" said Robin, and did not sound at all pleased.\n\nThere were four of you, and only one of her. Then Marigold let go of her mother's hand and stood beside you, and she shone so brightly that it hurt to look."
const REVEAL_TEAM_LEFT_RULES := "Everyone is fully healed, and Marigold's help now gives Strength too."

const EVENTS := {
	# ------------------------------------------------ Act 1
	"set_table": {"act": 0, "name": "The Supper Table",
		"text": "A family of four sat at supper. All of them were Hollowed, and they lifted empty spoons to their mouths and put them down again. Somehow, the stew on the stove was still warm.",
		"options": [
			{"label": "Eat with them", "hint": "Everyone heals 8.", "ops": [["heal_all", 8]],
				"result": "You pulled up some stools, and Hazel asked them all about their day. Nobody answered. But for a moment, the spoons went more slowly."},
			{"label": "Search the house", "hint": "Gain 45 silver. Add a Forgotten to your deck.", "ops": [["silver", 45], ["card", "forgotten"]],
				"result": "There was silver under a loose floorboard. Somebody had been saving it for something. You used to know the sort of thing that people save for."},
		]},
	"familiar_hood": {"act": 0, "name": "The Boy at the Well",
		"text": "Robin stopped short. Beside the well stood a boy in a red hood. He drew up the bucket, tipped it out, and drew it up again.\n\n\"That's my brother,\" said Robin. \"That's Wren.\"",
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
		"text": "On a low shelf lay Hazel's old notebooks, full of the spell. The neater the handwriting became, the worse the ideas were.\n\n\"I was so proud of it,\" said Hazel.",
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
		"text": "At the end of the passage was a plain door, and beside it a worn patch of floor where a guard would stand.\n\n\"She was cold,\" said Bram. \"I went to fetch her a blanket. I was only gone two minutes.\" The princess slipped her hand into his.",
		"options": [
			{"label": "Stand watch with him", "hint": "Bram gains 10 max HP and heals fully.", "ops": [["max_hp", "warden", 10], ["heal", "warden", 999]],
				"result": "Nobody told him it was not his fault. You stood there with him, all of you, until the candle burned out."},
			{"label": "Tell him to be angry", "hint": "Bram learns Shattering Blow+.", "ops": [["card_up", "shattering_blow"]],
				"result": "The door did not survive. Afterwards Bram laughed, for the first time since the fields, but it was not a happy sound."},
		]},
	"princess_room": {"act": 2, "name": "The Princess's Room",
		"text": "There was an old rocking horse, and a row of pencil marks climbing the door frame, one for every birthday. The Queen had walled the room up, and no longer knew what was in it.\n\nThe princess went straight to the bed, and picked up a cloth rabbit with one flat ear. She did not know why she was crying.",
		"options": [
			{"label": "Take the rabbit to the Queen", "hint": "The Queen starts her fight with 25 less HP.", "ops": [["queen_hp", -25]],
				"result": "Robin carried it inside their coat, as if it might catch cold. The princess held on to one of its paws the whole way."},
			{"label": "Leave it, and take the jewels", "hint": "Gain 90 silver.", "ops": [["silver", 90]],
				"result": "Nobody would miss them, you said to yourselves. It was a long time before the princess came out of the room."},
		]},
	"sickroom": {"act": 2, "name": "The Sickroom",
		"text": "There was a narrow bed, a hard chair, and a row of brown bottles in a perfectly straight line. The chart on the wall was written in a neat, kind hand that you had seen before.\n\nThe last night had been cut out of it with something very sharp. The princess would not come in.",
		"options": [
			{"label": "Take the medicines", "hint": "Everyone heals 14.", "ops": [["heal_all", 14]],
				"result": "Every bottle was marked with how much to give. On one of them the number had been scratched out, and written again, and scratched out."},
			{"label": "Study the chart", "hint": "Upgrade a card of your choice.", "ops": [["pick_upgrade"]],
				"result": "Somebody had sat in that chair for nine days, and written down every breath. You learned a great deal from it, but you did not learn who."},
		]},
	"empty_court": {"act": 2, "name": "The Silent Ball",
		"text": "A hundred Hollowed courtiers were dancing, though there was no music. Each of them had a faint glow in their chest, just where you could reach it.",
		"options": [
			{"label": "Reach in", "hint": "Gain the Echoes Cruel Joke and Empty Armour. Counts as binding 2 spirits.", "ops": [["card", "echo_mirror_jester"], ["card", "echo_court_knight"], ["bound", 2]],
				"result": "Two of the dancers stopped. The other ninety-eight stepped neatly round them."},
			{"label": "Dance with them", "hint": "Everyone heals 10. Upgrade a card of your choice.", "ops": [["heal_all", 10], ["pick_upgrade"]],
				"result": "It was a slow dance. Bram bowed, and the princess took his arm, and for the length of one song she remembered every step."},
		]},
}

const ENDINGS := {
	"dawn": {"name": "The Long Morning", "place": "dawn",
		"text": "The staff went dark. Hazel sat down on the steps of the throne, a small old woman in an apron. Behind you the hall was full, for everyone you had set free had come to stand there, as faint as breath on a window.\n\nOne by one they told her their names, and she wrote them all down.\n\n\"And hers?\" said Bram.\n\nThe pen stopped. \"Marigold,\" said Hazel, and at last she let it hurt.\n\nThe Queen sang the lullaby through to the end, and the light in Marigold's hand went out, as softly as a candle at bedtime. And all over Rosemere people stopped in the road, and looked at one another, and knew who they were.",
		"tail": "It hurt, as it was meant to. And they remembered her ever after."},
	"road": {"name": "The Road Home", "place": "dawn",
		"text": "The staff went dark, and Hazel lay down like somebody who had finally been allowed to sleep. The Queen tucked her own cloak around her, and nobody knew what to say.\n\nThe spell broke badly. Some people came back, and some came back in pieces, and some were only a warm chair and an open door. Marigold stayed until her mother had stopped crying. Then she kissed her goodnight.\n\nYou still carried the spirits you had bound. All the way home you tried to work out who they had been, so that you could tell somebody.",
		"tail": "You remembered most of it. Set more spirits free to find another ending."},
	"crown": {"name": "The New Crown", "place": "rite",
		"text": "Hazel looked at everything you were carrying: all those voices, pressed small and made useful.\n\n\"Oh,\" she said, almost kindly. \"You too.\"\n\nWhen she fell, the violet light had to go somewhere, and it knew you already. It was quiet after that, and nothing hurt. A girl with a light in her hand was pulling at your sleeve and saying a name, over and over, but you could not think whose it was.\n\nThe throne was very comfortable.",
		"tail": "You won. Bind fewer spirits to find another ending."},
}

const DEFEAT := "The last of you sat down in the road. It did not hurt. It was only hard to say, now, where you had been going.\n\nThe princess waited beside you until morning. Then she went on alone, to look for somebody else who remembered."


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
