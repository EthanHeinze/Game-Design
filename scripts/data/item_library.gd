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
		"lore": "He came back with it two minutes late."},
	"gate_key": {"name": "Gate Key", "when": "card", "fx": [{"type": "block", "amount": 3}],
		"lore": "The gate is long gone. Bram still locks up every night."},
	"whistle": {"name": "Captain's Whistle", "when": "low", "fx": [{"type": "block", "amount": 8, "target": "all"}, {"type": "draw", "amount": 1}],
		"lore": "One long note means: get behind me."},
	"feather": {"name": "Wren's Feather", "when": "relay", "fx": [{"type": "damage", "amount": 2}],
		"lore": "It is half of a pair. Wren has the other one."},
	"loaded_dice": {"name": "Loaded Dice", "when": "third", "fx": [{"type": "draw", "amount": 1}],
		"lore": "Robin swears that they aren't."},
	"whetstone": {"name": "Good Whetstone", "when": "fight", "fx": [{"type": "expose", "amount": 1}],
		"lore": "Robin borrowed it. The owner forgot."},
	"spectacles": {"name": "Spare Spectacles", "when": "fight", "fx": [{"type": "draw", "amount": 1}],
		"lore": "For reading things that nobody else should."},
	"bandages": {"name": "Best Bandages", "when": "low", "fx": [{"type": "heal", "amount": 6, "target": "all"}],
		"lore": "Boiled, rolled, and neatly labelled."},
	"pressed_flower": {"name": "Pressed Flower", "when": "third", "fx": [{"type": "heal", "amount": 3, "target": "lowest"}],
		"lore": "A marigold. A little girl once picked it for her."},
	"diary": {"name": "Singed Diary", "when": "fight", "fx": [{"type": "burn", "amount": 2}],
		"lore": "What is left of it is mostly names."},
	"cats_tooth": {"name": "Cat's Tooth", "when": "hurt", "fx": [{"type": "burn", "amount": 2}],
		"lore": "The cat was even worse."},
	"black_candle": {"name": "Black Candle", "when": "turn", "fx": [{"type": "burn", "amount": 1}],
		"lore": "It has never burned any shorter."},
	"drawing": {"name": "A Child's Drawing", "when": "fight", "fx": [{"type": "strength", "amount": 1}],
		"lore": "Barnaby is very large in it. His children are holding on."},
	"pocket_anvil": {"name": "Pocket Anvil", "when": "third", "fx": [{"type": "energy", "amount": 1}],
		"lore": "Only Barnaby has pockets as big as that."},
	"chalk": {"name": "Blue Chalk", "when": "relay", "fx": [{"type": "block", "amount": 2, "target": "all"}],
		"lore": "For marking the safest place to stand."},
	"lute": {"name": "Cracked Lute", "when": "third", "fx": [{"type": "draw", "amount": 1}],
		"lore": "These days it only plays the sad songs."},
	"tuning_fork": {"name": "Tuning Fork", "when": "fight", "fx": [{"type": "weaken", "amount": 1}],
		"lore": "Hollow things cannot bear the sound of it."},
	"dancing_shoes": {"name": "Dancing Shoes", "when": "relay", "fx": [{"type": "block", "amount": 3, "target": "all"}],
		"lore": "Both of the heels have been danced right through."},
	"glove": {"name": "Thrown Glove", "when": "fight", "fx": [{"type": "riposte", "amount": 4}],
		"lore": "Nobody has picked it up yet."},
	"love_letter": {"name": "Unsent Letter", "when": "low", "fx": [{"type": "strength", "amount": 3}],
		"lore": "It is addressed to the man he meant to fight."},
	"silver_buttons": {"name": "Silver Buttons", "when": "hurt", "fx": [{"type": "block", "amount": 3}],
		"lore": "He polishes them every morning, just in case."},
	"collar": {"name": "Biscuit's Collar", "when": "fight", "fx": [{"type": "companion", "amount": 2}],
		"lore": "\"If I am lost, wait. She will find me.\""},
	"treats": {"name": "Bag of Treats", "when": "third", "fx": [{"type": "companion", "amount": 1}],
		"lore": "They are mostly worms."},
	"old_horn": {"name": "Old Horn", "when": "low", "fx": [{"type": "companion", "amount": 4}],
		"lore": "Biscuit comes running, and she does not stop."},
	"spade": {"name": "Worn Spade", "when": "third", "fx": [{"type": "unearth", "amount": 1}],
		"lore": "It has dug four hundred graves, and every one was straight."},
	"coffin_nail": {"name": "Coffin Nail", "when": "card", "fx": [{"type": "damage", "amount": 2}],
		"lore": "There was one left over. Willow does not like that."},
	"grave_lantern": {"name": "Grave Lantern", "when": "low", "fx": [{"type": "heal", "amount": 8, "target": "lowest"}, {"type": "expose", "amount": 1}],
		"lore": "She keeps it lit for whoever is still out there."},
}


static func describe(id: String) -> String:
	var d: Dictionary = ITEMS[id]
	return WHEN[d["when"]] + CardDef.describe(d["fx"], PartyLibrary.member_name(owner_of(id)), false)


static func owner_of(id: String) -> String:
	for m in PartyLibrary.MEMBERS:
		if id in PartyLibrary.MEMBERS[m]["items"]:
			return m
	return ""
