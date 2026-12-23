class_name ItemLibrary
extends RefCounted
## Passive items. Each belongs to one hero and nobody else can use it, so what you find depends on
## who is travelling with you. Heroes join with the first in their "items" list (see PartyLibrary)
## and find the rest on the road. DESIGN GUESS: every number.
##
## "when" says what sets an item off, and "fx" are ordinary card effects (see CombatState):
##   fight  the first turn of a fight       turn   the start of every turn
##   card   their first card each turn      third  every third card of theirs in a fight
##   relay  their first Relay each turn     hurt   whenever a hit costs them HP
##   low    the first hit each fight that leaves them under half HP

const WHEN := {
	"fight": "Fight starts: ", "turn": "Every turn: ", "card": "First card of theirs each turn: ",
	"third": "Every 3rd card of theirs: ", "relay": "First Relay of theirs each turn: ",
	"hurt": "When they lose HP to a hit: ", "low": "First time a hit leaves them under half HP: ",
}

const ITEMS := {
	"blanket": {"name": "The Blanket", "when": "fight", "fx": [{"type": "block", "amount": 3, "target": "all"}],
		"lore": "He got back with it two minutes late."},
	"gate_key": {"name": "Gate Key", "when": "card", "fx": [{"type": "block", "amount": 3}],
		"lore": "The gate is gone. He still locks up."},
	"whistle": {"name": "Captain's Whistle", "when": "low", "fx": [{"type": "block", "amount": 8, "target": "all"}, {"type": "draw", "amount": 1}],
		"lore": "One long note means: behind me."},
	"feather": {"name": "Wren's Feather", "when": "relay", "fx": [{"type": "damage", "amount": 2}],
		"lore": "Half of a pair. Wren has the other."},
	"loaded_dice": {"name": "Loaded Dice", "when": "third", "fx": [{"type": "draw", "amount": 1}],
		"lore": "Kestrel says they aren't."},
	"whetstone": {"name": "Good Whetstone", "when": "fight", "fx": [{"type": "expose", "amount": 1}],
		"lore": "Borrowed. The owner forgot."},
	"spectacles": {"name": "Spare Spectacles", "when": "fight", "fx": [{"type": "draw", "amount": 1}],
		"lore": "For reading things nobody else should."},
	"bandages": {"name": "Best Bandages", "when": "low", "fx": [{"type": "heal", "amount": 6, "target": "all"}],
		"lore": "Boiled, rolled, and labelled."},
	"pressed_flower": {"name": "Pressed Flower", "when": "third", "fx": [{"type": "heal", "amount": 3, "target": "lowest"}],
		"lore": "Nine petals. A child picked it for her."},
	"diary": {"name": "Singed Diary", "when": "fight", "fx": [{"type": "burn", "amount": 2}],
		"lore": "What's left is mostly names."},
	"cats_tooth": {"name": "Cat's Tooth", "when": "hurt", "fx": [{"type": "burn", "amount": 2}],
		"lore": "The cat was worse."},
	"black_candle": {"name": "Black Candle", "when": "turn", "fx": [{"type": "burn", "amount": 1}],
		"lore": "It has never got any shorter."},
	"drawing": {"name": "A Child's Drawing", "when": "fight", "fx": [{"type": "strength", "amount": 1}],
		"lore": "Him, very large. Them, holding on."},
	"pocket_anvil": {"name": "Pocket Anvil", "when": "third", "fx": [{"type": "energy", "amount": 1}],
		"lore": "Only he has pockets like that."},
	"chalk": {"name": "Blue Chalk", "when": "relay", "fx": [{"type": "block", "amount": 2, "target": "all"}],
		"lore": "For marking where to stand."},
	"lute": {"name": "Cracked Lute", "when": "third", "fx": [{"type": "draw", "amount": 1}],
		"lore": "It only plays the sad ones now."},
	"tuning_fork": {"name": "Tuning Fork", "when": "fight", "fx": [{"type": "weaken", "amount": 1}],
		"lore": "Hollow things can't stand the note."},
	"dancing_shoes": {"name": "Dancing Shoes", "when": "relay", "fx": [{"type": "block", "amount": 3, "target": "all"}],
		"lore": "Worn through at both heels."},
	"glove": {"name": "Thrown Glove", "when": "fight", "fx": [{"type": "riposte", "amount": 4}],
		"lore": "Nobody has picked it up yet."},
	"love_letter": {"name": "Unsent Letter", "when": "low", "fx": [{"type": "strength", "amount": 3}],
		"lore": "Addressed to the man he meant to fight."},
	"silver_buttons": {"name": "Silver Buttons", "when": "hurt", "fx": [{"type": "block", "amount": 3}],
		"lore": "Polished every morning, in case."},
	"collar": {"name": "Biscuit's Collar", "when": "fight", "fx": [{"type": "companion", "amount": 2}],
		"lore": "\"If found, she'll find me.\""},
	"treats": {"name": "Bag of Treats", "when": "third", "fx": [{"type": "companion", "amount": 1}],
		"lore": "Mostly worms."},
	"old_horn": {"name": "Old Horn", "when": "low", "fx": [{"type": "companion", "amount": 4}],
		"lore": "Biscuit comes running. She doesn't stop."},
	"spade": {"name": "Worn Spade", "when": "third", "fx": [{"type": "unearth", "amount": 1}],
		"lore": "Four hundred graves, and every edge still straight."},
	"coffin_nail": {"name": "Coffin Nail", "when": "card", "fx": [{"type": "damage", "amount": 2}],
		"lore": "Left over. She doesn't like that it was left over."},
	"grave_lantern": {"name": "Grave Lantern", "when": "low", "fx": [{"type": "heal", "amount": 8, "target": "lowest"}, {"type": "expose", "amount": 1}],
		"lore": "Lit for whoever is still out there."},
}


static func describe(id: String) -> String:
	var d: Dictionary = ITEMS[id]
	return WHEN[d["when"]] + CardDef.describe(d["fx"], PartyLibrary.member_name(owner_of(id)), false)


static func owner_of(id: String) -> String:
	for m in PartyLibrary.MEMBERS:
		if id in PartyLibrary.MEMBERS[m]["items"]:
			return m
	return ""
