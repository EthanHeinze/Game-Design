class_name PartyLibrary
extends RefCounted
## Who can be in the party, what they start with and how they can grow.

const MEMBERS := {
	"warden": {"name": "Warden", "person": "Bram", "hp": 32, "color": Color(0.30, 0.50, 0.92),
		"cards": ["shield_wall", "shield_wall", "bash", "challenge"],
		"traits": ["bulwark", "spiked_shield", "warden_hp"]},
	"striker": {"name": "Striker", "person": "Kestrel", "hp": 24, "color": Color(0.88, 0.30, 0.30),
		"cards": ["strike", "strike", "twin_cut", "heavy_blow"],
		"traits": ["opening_cut", "keen_edge", "striker_hp"]},
	"mender": {"name": "Mender", "person": "Odile", "hp": 22, "color": Color(0.33, 0.78, 0.47),
		"cards": ["mend", "mend", "ward", "insight"],
		"traits": ["green_thumb", "morning_rite", "clear_mind"]},
	"hexer": {"name": "Hexer", "person": "Vesper", "hp": 22, "color": Color(0.60, 0.38, 0.86),
		"cards": ["hex_bolt", "hex_bolt", "wither", "evil_eye"],
		"traits": ["slow_match", "cruel_eye", "hexer_hp"],
		"pitch": "She burned her own diaries so the Hollowing would have nothing to take. \"I remember exactly who to be angry at. That's enough.\"",
		"style": "Sets fires that build turn after turn, and leaves the enemy Exposed for everyone else."},
	"runesmith": {"name": "Runesmith", "person": "Toma", "hp": 26, "color": Color(0.90, 0.60, 0.26),
		"cards": ["rune_tap", "rune_tap", "overcharge", "temper"],
		"traits": ["spare_battery", "tempered_plate", "runesmith_hp"],
		"pitch": "He carves his children's names into his tools every morning, in case today is the day he forgets them.",
		"style": "Gives extra Energy and Strength. Best when you pass turns between party members."},
}

const STARTING_PARTY := ["warden", "striker", "mender"]
const RECRUITS := ["hexer", "runesmith"]

## A trait with "hp" is applied once by RunState; the rest live in CombatState.
const TRAITS := {
	"bulwark": {"name": "Bulwark", "text": "Starts every fight with 10 Block."},
	"spiked_shield": {"name": "Spiked Shield", "text": "Whenever the Warden is hit, the enemy takes 4."},
	"warden_hp": {"name": "Old Oak", "text": "+10 max HP.", "hp": 10},
	"opening_cut": {"name": "Opening Cut", "text": "If your first hit of a turn is the Striker's, it deals 4 more."},
	"keen_edge": {"name": "Keen Edge", "text": "Starts every fight with 1 Strength."},
	"striker_hp": {"name": "Scar Tissue", "text": "+8 max HP.", "hp": 8},
	"green_thumb": {"name": "Green Thumb", "text": "The Mender's heals restore 2 more."},
	"morning_rite": {"name": "Morning Rite", "text": "Heals the most hurt ally 2 at the start of every turn."},
	"clear_mind": {"name": "Clear Mind", "text": "Draw 2 extra cards on the first turn of every fight."},
	"slow_match": {"name": "Slow Match", "text": "Enemies start every fight with 4 Burn."},
	"cruel_eye": {"name": "Cruel Eye", "text": "Enemies start every fight Exposed for 2 turns."},
	"hexer_hp": {"name": "Spite", "text": "+8 max HP.", "hp": 8},
	"spare_battery": {"name": "Spare Battery", "text": "+1 Energy on the first turn of every fight."},
	"tempered_plate": {"name": "Tempered Plate", "text": "All allies start every fight with 4 Block."},
	"runesmith_hp": {"name": "Thick Apron", "text": "+8 max HP.", "hp": 8},
}


## Works for the pretend owners "echo", "lesson" and "curse" too.
static func member_name(id: String) -> String:
	if MEMBERS.has(id):
		return MEMBERS[id]["name"]
	return id.capitalize()
