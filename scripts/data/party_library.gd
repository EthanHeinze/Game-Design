class_name PartyLibrary
extends RefCounted
## Who can be in the party, what they start with and how they can grow.

const MEMBERS := {
	"warden": {"name": "Warden", "person": "Bram", "hp": 32, "color": Color(0.30, 0.50, 0.92),
		"cards": ["shield_wall", "shield_wall", "bash", "challenge"],
		"traits": ["bulwark", "spiked_shield", "warden_hp"], "items": ["blanket", "gate_key", "whistle"]},
	"striker": {"name": "Striker", "person": "Kestrel", "hp": 24, "color": Color(0.88, 0.30, 0.30),
		"cards": ["strike", "strike", "twin_cut", "heavy_blow"],
		"traits": ["opening_cut", "keen_edge", "striker_hp"], "items": ["feather", "loaded_dice", "whetstone"]},
	"mender": {"name": "Mender", "person": "Odile", "hp": 22, "color": Color(0.33, 0.78, 0.47),
		"cards": ["mend", "mend", "ward", "insight"],
		"traits": ["green_thumb", "morning_rite", "clear_mind"], "items": ["spectacles", "bandages", "pressed_flower"]},
	"hexer": {"name": "Hexer", "person": "Vesper", "hp": 22, "color": Color(0.60, 0.38, 0.86),
		"cards": ["hex_bolt", "hex_bolt", "wither", "evil_eye"],
		"traits": ["slow_match", "cruel_eye", "hexer_hp"], "items": ["diary", "cats_tooth", "black_candle"],
		"pitch": "She burned her own diaries so the Hollowing would have nothing to take. \"I remember exactly who to be angry at. That's enough.\"",
		"style": "Sets fires that build turn after turn, and leaves the enemy Exposed for everyone else."},
	"runesmith": {"name": "Runesmith", "person": "Toma", "hp": 26, "color": Color(0.90, 0.60, 0.26),
		"cards": ["rune_tap", "rune_tap", "overcharge", "temper"],
		"traits": ["spare_battery", "tempered_plate", "runesmith_hp"], "items": ["drawing", "pocket_anvil", "chalk"],
		"pitch": "He carves his children's names into his tools every morning, in case today is the day he forgets them.",
		"style": "Gives extra Energy and Strength. Best when you pass turns between party members."},
	"bard": {"name": "Bard", "person": "Linnet", "hp": 24, "color": Color(0.93, 0.44, 0.64),
		"cards": ["opening_note", "opening_note", "soft_verse", "call_and_answer"],
		"traits": ["perfect_pitch", "warm_up", "bard_hp"], "items": ["lute", "tuning_fork", "dancing_shoes"],
		"found": "Somebody is singing in the road, to a crowd that isn't listening. It's just names, one after another, set to a tune.\n\n\"If you sing it, they turn their heads,\" says Linnet. \"Only for a second. I've been at it for eleven months.\"",
		"style": "Chorus: her songs get stronger for every party member who has played a card this turn."},
	"duelist": {"name": "Duelist", "person": "Ansel", "hp": 30, "color": Color(0.70, 0.76, 0.86),
		"cards": ["riposte", "lunge", "lunge", "en_garde"],
		"traits": ["first_guard", "footwork", "duelist_hp"], "items": ["glove", "love_letter", "silver_buttons"],
		"found": "A man in a very good coat is standing in a field with his sword drawn, facing nobody.\n\n\"We said dawn,\" says Ansel. \"I expect he's forgotten. I've come every morning for a year.\" He looks at the sword. \"I don't actually remember what it was about, either.\"",
		"style": "Riposte: invites attacks, and hurts whoever hits him."},
	"keeper": {"name": "Keeper", "person": "Hob", "hp": 25, "color": Color(0.62, 0.68, 0.28),
		"cards": ["sic_em", "sic_em", "feed", "stay_close"],
		"traits": ["lean_and_hungry", "good_girl", "keeper_hp"], "items": ["collar", "treats", "old_horn"],
		"found": "A badger the size of a sheep is dragging a man along by his sleeve.\n\n\"Morning,\" says the man. \"This is Biscuit. I'm Hob, it's written on her collar. I forget most nights. She doesn't, so she comes and gets me.\"\n\nBiscuit looks you over, and sits down on your foot.",
		"style": "Companion: Biscuit bites at the end of every turn, and he makes her stronger all fight."},
	"sexton": {"name": "Sexton", "person": "Morrow", "hp": 24, "color": Color(0.78, 0.47, 0.30),
		"cards": ["dig", "dig", "shallow_grave", "last_rites"],
		"traits": ["deep_roots", "night_shift", "sexton_hp"], "items": ["spade", "coffin_nail", "grave_lantern"],
		"found": "A woman is tidying a graveyard, straightening every stone and reading each one aloud.\n\n\"Somebody should,\" says Morrow. \"I dug the princess's myself. Such a small one. The note I was given said fever.\" She wipes her spade. \"I've buried a lot of fevers. That wasn't one.\"",
		"style": "Unearth: brings back cards you've discarded, and hits harder the fuller the discard pile is."},
}

const PARTY_SIZE := 4

const STARTING_PARTY := ["warden", "striker", "mender"]
const RECRUITS := ["hexer", "runesmith"]
## Met by chance, two or three a campaign. See RunState.meeting_due().
const WANDERERS := ["bard", "duelist", "keeper", "sexton"]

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
	"perfect_pitch": {"name": "Perfect Pitch", "text": "Chorus counts one more party member."},
	"warm_up": {"name": "Warm-Up", "text": "Draw 1 extra card on the first turn of every fight."},
	"bard_hp": {"name": "Good Lungs", "text": "+8 max HP.", "hp": 8},
	"first_guard": {"name": "First Guard", "text": "Starts every fight with 8 Block."},
	"footwork": {"name": "Footwork", "text": "Gains 3 Riposte at the start of every turn."},
	"duelist_hp": {"name": "Stubborn", "text": "+8 max HP.", "hp": 8},
	"lean_and_hungry": {"name": "Lean and Hungry", "text": "Biscuit starts every fight 2 stronger."},
	"good_girl": {"name": "Good Girl", "text": "Whenever the Keeper is hit, Biscuit gets 1 stronger."},
	"keeper_hp": {"name": "Outdoor Life", "text": "+8 max HP.", "hp": 8},
	"deep_roots": {"name": "Deep Roots", "text": "Heals 2 at the start of every turn."},
	"night_shift": {"name": "Night Shift", "text": "Unearth brings back one more card."},
	"sexton_hp": {"name": "Hard Hands", "text": "+8 max HP.", "hp": 8},
	"runesmith_hp": {"name": "Thick Apron", "text": "+8 max HP.", "hp": 8},
}


## Works for the pretend owners "echo", "lesson" and "curse" too.
static func member_name(id: String) -> String:
	if MEMBERS.has(id):
		return MEMBERS[id]["name"]
	return id.capitalize()
