class_name Story
extends RefCounted
## The campaign: why the party is fighting, who they meet, and how it can end.
## Event options run the ops listed in RunState.apply_ops().

const TITLE := "The Hollowing"

const INTRO := [
	"Queen Ysolde of Vael had one daughter, and buried her in the spring.\n\nThat night she asked for a spell that would take the grief away.",
	"It worked. But grief is made of memory, and the spell never stopped eating.\n\nFirst the palace forgot the princess. Then the towns forgot each other. Now fields and streets are full of the Hollowed: bodies still doing their work, with nobody inside.",
	"Three people are left who remember enough to care.\n\nBram, the Warden, was guarding the princess the day she died.\nKestrel, the Striker, has a brother who no longer knows that name.\nOdile, the Mender, wrote the spell.",
	"The road to the throne runs through everyone the Queen has emptied.\n\nWhen one of the Hollowed falls, a scrap of who they were comes loose. You can release it, and let them rest. Or you can bind it, and use it.\n\nThe Queen started out by keeping just one thing, too.",
]

const ACTS := [
	{"name": "The Emptied Fields", "goal": "Get past the Colossus at the valley mouth.",
		"after": "The Colossus comes apart, stone by stone. Behind it the valley road is open, and the river has risen over the old royal archive.\n\n\"The rite is in there,\" says Odile. \"The original. If there's a way to undo it, I'd have written it down.\"\n\nShe doesn't say what she's afraid of finding."},
	{"name": "The Drowned Archive", "goal": "Find how the spell can be undone.",
		"after": "The last page is still dry. Odile reads it twice, then aloud.\n\n\"It ends if the one who asked for it chooses to grieve. It can't be done for her.\"\n\n\"So we don't have to kill her,\" says Kestrel.\n\n\"No,\" says Bram. \"We have to get her to listen. That's worse.\""},
	{"name": "The Crown of Vael", "goal": "Reach the Queen, and make her remember."},
]

const RECRUIT_TEXT := "Two people are sheltering on the archive steps, and there's only room in the boat for one more.\n\nWhoever you take joins the party, and brings 4 cards with them."

const EVENTS := {
	# ------------------------------------------------ Act 1
	"set_table": {"act": 0, "name": "The Set Table",
		"text": "A family of four sits at supper, Hollowed, lifting empty spoons. The stew on the stove is somehow still warm.",
		"options": [
			{"label": "Eat with them", "hint": "Heal everyone 8.", "ops": [["heal_all", 8]],
				"result": "You take the empty chairs. Odile asks them about their day. Nobody answers, but for a moment the spoons slow down."},
			{"label": "Search the house", "hint": "Gain 45 silver. Add a Forgotten to your deck.", "ops": [["silver", 45], ["card", "forgotten"]],
				"result": "There's silver under a floorboard, saved for something. You used to know what people save for."},
		]},
	"familiar_hood": {"act": 0, "name": "A Familiar Hood",
		"text": "Kestrel stops dead. By the well stands a young man in a red hood, drawing up the bucket, tipping it out, and drawing it up again.\n\n\"That's him,\" Kestrel says. \"That's Wren.\"",
		"options": [
			{"label": "Let Kestrel talk to him", "hint": "Kestrel loses 6 HP and learns Follow Through+.", "ops": [["hurt", "striker", 6], ["card_up", "follow_through"]],
				"result": "Kestrel talks until dark. Wren doesn't turn round. But when Kestrel throws a punch at the well, a hand catches it, exactly the way they practised as children."},
			{"label": "Pull Kestrel away", "hint": "Upgrade a card of your choice.", "ops": [["pick_upgrade"]],
				"result": "\"Later,\" says Bram. \"When there's a later.\" Kestrel sharpens every blade you own that night, and doesn't speak."},
		]},
	"remembering_child": {"act": 0, "name": "The Child Who Remembers",
		"text": "A little girl is painting names on a barn wall. She has filled one side already.\n\n\"If I stop, they go,\" she says. \"Do you have any names?\"",
		"options": [
			{"label": "Give her one of yours", "hint": "Remove a card from your deck.", "ops": [["pick_remove"]],
				"result": "She paints it carefully, near the top, where the rain won't reach. You feel lighter. You try not to wonder why."},
			{"label": "Give her silver for paint", "hint": "Pay 25 silver. Everyone gains 3 max HP.", "needs_silver": 25, "ops": [["silver", -25], ["max_hp_all", 3]],
				"result": "She buys blue. By morning your own names are on the wall, and it's oddly easier to stand up straight."},
		]},
	# ------------------------------------------------ Act 2
	"margin_notes": {"act": 1, "name": "Notes in the Margin",
		"text": "A shelf of Odile's old notebooks. Page after page of the rite, the handwriting growing neater as the ideas grow worse.\n\n\"I was so proud of it,\" she says.",
		"options": [
			{"label": "Read them together", "hint": "Odile learns Circle of Care+.", "ops": [["card_up", "circle_of_care"]],
				"result": "Under the cleverness there's a girl who wanted people to stop hurting. You leave with that part."},
			{"label": "Use what works", "hint": "Gain the echo Forbidden Page. Counts as binding a spirit.", "ops": [["card", "echo_chained_tome"], ["bound", 1]],
				"result": "Odile tears the page out herself. \"Don't thank me for this one.\""},
			{"label": "Burn them", "hint": "Remove a card from your deck.", "ops": [["pick_remove"]],
				"result": "They burn green, then violet, then like any other paper."},
		]},
	"letter_k": {"act": 1, "name": "The Index of Names",
		"text": "Drawers from floor to ceiling, a card for every person in Vael. Most are blank now. Some are fading as you watch.",
		"options": [
			{"label": "Copy out as many as you can", "hint": "Everyone loses 4 HP. Counts as releasing 2 spirits.", "ops": [["hurt_all", 4], ["released", 2]],
				"result": "You write until your hands cramp. You will never meet these people. You say every name out loud."},
			{"label": "Look up the party", "hint": "One party member learns a trait.", "ops": [["trait"]],
				"result": "Your own cards are still full. Somebody has added to them recently, in handwriting nobody recognises: still going."},
		]},
	"drowned_reader": {"act": 1, "name": "The Drowned Reader",
		"text": "Under the water, a woman sits at a desk turning pages. She looks up and holds a book out to you.",
		"options": [
			{"label": "Take the book", "hint": "Choose 1 of 3 rare cards.", "ops": [["rare_reward"]],
				"result": "The pages are blank until you touch them. Then they're about you."},
			{"label": "Give her a lantern", "hint": "Pay 30 silver. Heal everyone 14.", "needs_silver": 30, "ops": [["silver", -30], ["heal_all", 14]],
				"result": "She reads by it. The whole flooded room turns gold, and for a while it is just a library."},
		]},
	# ------------------------------------------------ Act 3
	"brams_post": {"act": 2, "name": "Bram's Post",
		"text": "A plain door at the end of a corridor, and a worn patch of floor beside it where a guard would stand.\n\n\"I went to get her a blanket,\" says Bram. \"I was gone two minutes.\"",
		"options": [
			{"label": "Stand watch with him", "hint": "Bram gains 10 max HP and heals fully.", "ops": [["max_hp", "warden", 10], ["heal", "warden", 999]],
				"result": "Nobody says it wasn't his fault. You just stand there with him, all of you, until the candle's out."},
			{"label": "\"Then be angry about it.\"", "hint": "Bram learns Shattering Blow+.", "ops": [["card_up", "shattering_blow"]],
				"result": "The door doesn't survive. Afterwards he laughs, for the first time since the fields, and it isn't a nice sound."},
		]},
	"princess_room": {"act": 2, "name": "The Princess's Room",
		"text": "Dust sheets, a rocking horse, a height chart on the door frame that stops. On the bed is a stuffed rabbit, one ear worn flat.\n\nThe Queen has walled this room up. She doesn't know what's in it any more.",
		"options": [
			{"label": "Take the rabbit to her", "hint": "The Queen starts the final fight with 25 less HP.", "ops": [["queen_hp", -25]],
				"result": "Kestrel carries it inside their coat, as though it might get cold."},
			{"label": "Leave it, take the jewels", "hint": "Gain 90 silver.", "ops": [["silver", 90]],
				"result": "Nobody will miss them. That's the whole problem."},
		]},
	"empty_court": {"act": 2, "name": "The Empty Court",
		"text": "A hundred Hollowed courtiers dance to no music. Every one of them glows, faintly, at the chest. It would be so easy to reach in.",
		"options": [
			{"label": "Reach in", "hint": "Gain the echoes Cruel Joke and Empty Armour. Counts as binding 2 spirits.", "ops": [["card", "echo_mirror_jester"], ["card", "echo_court_knight"], ["bound", 2]],
				"result": "Two dancers stop. The other ninety-eight step neatly round them."},
			{"label": "Dance with them", "hint": "Heal everyone 10. Upgrade a card of your choice.", "ops": [["heal_all", 10], ["pick_upgrade"]],
				"result": "It's a slow one. Your partner is very light. By the last turn, you've almost remembered the tune."},
		]},
}

const ENDINGS := {
	"dawn": {"name": "The Long Morning",
		"text": "The Queen is on her knees, and behind you the hall is full. Everyone you released has come to stand there, faint as breath on glass.\n\nOne by one, they tell her their names.\n\n\"Her name,\" says Ysolde. \"I can't, I don't have her name.\"\n\n\"Maren,\" says Bram. \"Her name was Maren. She was funny.\"\n\nAnd the Queen, at last, begins to cry. Across Vael, people stop in the middle of the road, and look at each other, and know who they are.",
		"tail": "It hurts. It's supposed to."},
	"road": {"name": "The Road Home",
		"text": "The light goes out of the Queen's hands, and she folds up quietly, like someone finally allowed to sleep.\n\nThe spell breaks badly. Some people come back. Some come back in pieces. Some are only a warm chair and an open door.\n\nYou still carry the ones you bound. On the way home you try to work out who they were, so that you can tell somebody.",
		"tail": "You remember most of it. Release more spirits to find another ending."},
	"crown": {"name": "The New Crown",
		"text": "The Queen looks at everything you're carrying: all those voices, pressed small and useful.\n\n\"Oh,\" she says, almost kindly. \"You too.\"\n\nWhen she falls, the violet light has to go somewhere. It knows you already. It's quiet in here, and nothing hurts, and there are three strangers standing next to you who seem upset about something.\n\nThe throne is very comfortable.",
		"tail": "You won. Bind fewer spirits to find another ending."},
}

const DEFEAT := "The last of you sits down in the road. It's fine. It doesn't hurt. It's hard to say, now, where you were going.\n\nSomewhere in the fields, someone new starts lifting an empty spoon."


static func event_ids(act: int) -> Array[String]:
	var out: Array[String] = []
	for id in EVENTS:
		if EVENTS[id]["act"] == act:
			out.append(id)
	return out


## Picture shown beside each event.
const EVENT_ART := {
	"set_table": "icons/fire_camp", "familiar_hood": "sprites/striker", "remembering_child": "icons/scroll",
	"margin_notes": "sprites/mender", "letter_k": "icons/cards", "drowned_reader": "icons/eye",
	"brams_post": "sprites/warden", "princess_room": "icons/heart", "empty_court": "sprites/mirror_jester",
}
const INTRO_ART := ["sprites/queen", "sprites/scarecrow", "", "icons/skull"]
