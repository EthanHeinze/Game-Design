class_name CardLibrary
extends RefCounted
## Every card in the game. Rules text is written by CardDef.describe().
## "up" holds what upgrading changes: amounts to add per effect, and/or a new cost.
## DESIGN GUESS: every number here is a first pass.

const CARDS := {
	# ------------------------------------------------ Warden: Block, Taunt, turning defence into offence
	"shield_wall": {"name": "Shield Wall", "owner": "warden", "cost": 1, "starter": true, "up": [2],
		"fx": [{"type": "block", "amount": 4, "target": "all"}]},
	"bash": {"name": "Bash", "owner": "warden", "cost": 1, "starter": true, "up": [3, 2],
		"fx": [{"type": "damage", "amount": 5}, {"type": "block", "amount": 3}]},
	"challenge": {"name": "Challenge", "owner": "warden", "cost": 1, "starter": true, "up": [0, 4],
		"fx": [{"type": "taunt"}, {"type": "block", "amount": 6}]},
	"shield_slam": {"name": "Shield Slam", "owner": "warden", "cost": 1, "up_cost": 0,
		"fx": [{"type": "damage_from_block"}]},
	"brace": {"name": "Brace", "owner": "warden", "cost": 1, "up": [2, 2],
		"fx": [{"type": "block", "amount": 6, "target": "ally"}, {"type": "block", "amount": 5, "target": "ally", "relay": true}]},
	"oath_strike": {"name": "Oath Strike", "owner": "warden", "cost": 2, "up": [3, 2],
		"fx": [{"type": "damage", "amount": 10}, {"type": "block", "amount": 5, "target": "all"}]},
	"intercept": {"name": "Intercept", "owner": "warden", "cost": 0, "up": [0, 1],
		"fx": [{"type": "taunt"}, {"type": "draw", "amount": 1}]},
	"shattering_blow": {"name": "Shattering Blow", "owner": "warden", "cost": 2, "up": [4, 1],
		"fx": [{"type": "damage", "amount": 10}, {"type": "expose", "amount": 2}]},
	"rally_cry": {"name": "Rally Cry", "owner": "warden", "cost": 1, "up_cost": 0, "fades": true, "rare": true,
		"fx": [{"type": "strength", "amount": 1, "target": "all"}, {"type": "draw", "amount": 1}]},
	"hold_the_line": {"name": "Hold the Line", "owner": "warden", "cost": 2, "up": [3], "rare": true,
		"fx": [{"type": "block", "amount": 9, "target": "all"}]},
	# ------------------------------------------------ Striker: damage, chaining off other people's turns
	"strike": {"name": "Strike", "owner": "striker", "cost": 1, "starter": true, "up": [3],
		"fx": [{"type": "damage", "amount": 6}]},
	"twin_cut": {"name": "Twin Cut", "owner": "striker", "cost": 1, "starter": true, "up": [2],
		"fx": [{"type": "damage", "amount": 4, "times": 2}]},
	"heavy_blow": {"name": "Heavy Blow", "owner": "striker", "cost": 2, "starter": true, "up": [5],
		"fx": [{"type": "damage", "amount": 14}]},
	"find_the_gap": {"name": "Find the Gap", "owner": "striker", "cost": 1, "up": [2, 1],
		"fx": [{"type": "damage", "amount": 4}, {"type": "expose", "amount": 1}]},
	"follow_through": {"name": "Follow Through", "owner": "striker", "cost": 1, "up": [2, 2],
		"fx": [{"type": "damage", "amount": 5}, {"type": "damage", "amount": 6, "relay": true}]},
	"from_shadow": {"name": "From Shadow", "owner": "striker", "cost": 0, "up": [2, 0],
		"fx": [{"type": "damage", "amount": 4}, {"type": "draw", "amount": 1, "relay": true}]},
	"hamstring": {"name": "Hamstring", "owner": "striker", "cost": 1, "up": [2, 1],
		"fx": [{"type": "damage", "amount": 5}, {"type": "weaken", "amount": 1}]},
	"reckless_lunge": {"name": "Reckless Lunge", "owner": "striker", "cost": 1, "up": [4, 0],
		"fx": [{"type": "damage", "amount": 13}, {"type": "lose_hp", "amount": 3}]},
	"sharpen": {"name": "Sharpen", "owner": "striker", "cost": 1, "up": [1], "fades": true,
		"fx": [{"type": "strength", "amount": 2}]},
	"flurry": {"name": "Flurry", "owner": "striker", "cost": 2, "up": [1], "rare": true,
		"fx": [{"type": "damage", "amount": 4, "times": 5}]},
	"last_word": {"name": "Last Word", "owner": "striker", "cost": 3, "up": [8], "rare": true,
		"fx": [{"type": "damage", "amount": 28}]},
	# ------------------------------------------------ Mender: healing, tempo, bringing people back
	"mend": {"name": "Mend", "owner": "mender", "cost": 1, "starter": true, "up": [3],
		"fx": [{"type": "heal", "amount": 6, "target": "ally"}]},
	"ward": {"name": "Ward", "owner": "mender", "cost": 1, "starter": true, "up": [3],
		"fx": [{"type": "block", "amount": 7, "target": "ally"}]},
	"insight": {"name": "Insight", "owner": "mender", "cost": 0, "starter": true, "up": [1],
		"fx": [{"type": "draw", "amount": 2}]},
	"staff_crack": {"name": "Staff Crack", "owner": "mender", "cost": 1, "up": [2, 2],
		"fx": [{"type": "damage", "amount": 6}, {"type": "heal", "amount": 4, "target": "lowest", "relay": true}]},
	"shelter": {"name": "Shelter", "owner": "mender", "cost": 1, "up": [2, 0],
		"fx": [{"type": "block", "amount": 3, "target": "all"}, {"type": "draw", "amount": 1}]},
	"purify": {"name": "Purify", "owner": "mender", "cost": 0, "up": [3, 0],
		"fx": [{"type": "heal", "amount": 4, "target": "ally"}, {"type": "cleanse", "target": "ally"}]},
	"gentle_light": {"name": "Gentle Light", "owner": "mender", "cost": 1, "up": [1, 2],
		"fx": [{"type": "weaken", "amount": 1}, {"type": "heal", "amount": 4, "target": "lowest"}]},
	"circle_of_care": {"name": "Circle of Care", "owner": "mender", "cost": 2, "up": [2],
		"fx": [{"type": "heal", "amount": 5, "target": "all"}]},
	"kindle": {"name": "Kindle", "owner": "mender", "cost": 0, "up": [1], "fades": true, "rare": true,
		"fx": [{"type": "energy", "amount": 2}]},
	"second_dawn": {"name": "Second Dawn", "owner": "mender", "cost": 1, "up": [6], "fades": true, "rare": true,
		"fx": [{"type": "revive", "amount": 8}]},
	# ------------------------------------------------ Hexer (recruit): Burn that builds, then pays out
	"hex_bolt": {"name": "Hex Bolt", "owner": "hexer", "cost": 1, "starter": true, "up": [2, 1],
		"fx": [{"type": "damage", "amount": 4}, {"type": "burn", "amount": 2}]},
	"wither": {"name": "Wither", "owner": "hexer", "cost": 1, "starter": true, "up": [1, 1],
		"fx": [{"type": "weaken", "amount": 1}, {"type": "burn", "amount": 3}]},
	"evil_eye": {"name": "Evil Eye", "owner": "hexer", "cost": 1, "starter": true, "up": [1, 0],
		"fx": [{"type": "expose", "amount": 2}, {"type": "draw", "amount": 1}]},
	"kindling": {"name": "Kindling", "owner": "hexer", "cost": 1, "up": [2],
		"fx": [{"type": "burn", "amount": 5}]},
	"flashpoint": {"name": "Flashpoint", "owner": "hexer", "cost": 1, "up": [5],
		"fx": [{"type": "damage_from_burn", "amount": 3}]},
	"passing_curse": {"name": "Passing Curse", "owner": "hexer", "cost": 1, "up": [1, 2],
		"fx": [{"type": "damage", "amount": 5}, {"type": "burn", "amount": 4, "relay": true}]},
	"blood_price": {"name": "Blood Price", "owner": "hexer", "cost": 0, "up": [1, 0],
		"fx": [{"type": "draw", "amount": 2}, {"type": "lose_hp", "amount": 3}]},
	"ashfall": {"name": "Ashfall", "owner": "hexer", "cost": 2, "up": [3, 1], "rare": true,
		"fx": [{"type": "burn", "amount": 8}, {"type": "weaken", "amount": 1}]},
	# ------------------------------------------------ Runesmith (recruit): Energy, making others better
	"rune_tap": {"name": "Rune Tap", "owner": "runesmith", "cost": 1, "starter": true, "up": [2, 1],
		"fx": [{"type": "damage", "amount": 5}, {"type": "block", "amount": 2, "target": "all"}]},
	"overcharge": {"name": "Overcharge", "owner": "runesmith", "cost": 0, "starter": true, "up": [1], "fades": true,
		"fx": [{"type": "energy", "amount": 1}, {"type": "draw", "amount": 1}]},
	"temper": {"name": "Temper", "owner": "runesmith", "cost": 1, "starter": true, "up": [3, 0],
		"fx": [{"type": "block", "amount": 5, "target": "ally"}, {"type": "strength", "amount": 1, "target": "ally", "relay": true}]},
	"forge_spark": {"name": "Forge Spark", "owner": "runesmith", "cost": 1, "up": [3, 0],
		"fx": [{"type": "damage", "amount": 6}, {"type": "energy", "amount": 1, "relay": true}]},
	"inscribe": {"name": "Inscribe", "owner": "runesmith", "cost": 1, "up": [1, 1],
		"fx": [{"type": "draw", "amount": 2}, {"type": "block", "amount": 3, "target": "all", "relay": true}]},
	"hammer_fall": {"name": "Hammer Fall", "owner": "runesmith", "cost": 2, "up": [4, 1],
		"fx": [{"type": "damage", "amount": 13}, {"type": "weaken", "amount": 1}]},
	"runic_dome": {"name": "Runic Dome", "owner": "runesmith", "cost": 2, "up": [2, 0],
		"fx": [{"type": "block", "amount": 7, "target": "all"}, {"type": "draw", "amount": 1}]},
	"edge_rune": {"name": "Edge Rune", "owner": "runesmith", "cost": 2, "up_cost": 1, "fades": true, "rare": true,
		"fx": [{"type": "strength", "amount": 2, "target": "all"}]},
	# ------------------------------------------------ Bard (found on the road): Chorus, stronger the more of the party has acted
	"opening_note": {"name": "Opening Note", "owner": "bard", "cost": 1, "starter": true, "up": [1],
		"fx": [{"type": "damage_chorus", "amount": 4}]},
	"soft_verse": {"name": "Soft Verse", "owner": "bard", "cost": 1, "starter": true, "up": [0, 3],
		"fx": [{"type": "weaken", "amount": 1}, {"type": "heal", "amount": 5, "target": "lowest"}]},
	"call_and_answer": {"name": "Call and Answer", "owner": "bard", "cost": 1, "starter": true, "up": [1, 0],
		"fx": [{"type": "draw", "amount": 2}, {"type": "energy", "amount": 1, "relay": true}]},
	"marching_song": {"name": "Marching Song", "owner": "bard", "cost": 1, "up": [1],
		"fx": [{"type": "block_chorus", "amount": 2}]},
	"sour_note": {"name": "Sour Note", "owner": "bard", "cost": 1, "up": [3, 0],
		"fx": [{"type": "damage", "amount": 5}, {"type": "weaken", "amount": 1}]},
	"small_names": {"name": "Small Names", "owner": "bard", "cost": 1, "up": [1, 0],
		"fx": [{"type": "heal", "amount": 3, "target": "all"}, {"type": "draw", "amount": 1}]},
	"bawdy_ballad": {"name": "Bawdy Ballad", "owner": "bard", "cost": 0, "up": [1, 0],
		"fx": [{"type": "expose", "amount": 1}, {"type": "draw", "amount": 1, "relay": true}]},
	"everyone_sings": {"name": "Everyone Sings", "owner": "bard", "cost": 2, "up": [2], "rare": true,
		"fx": [{"type": "damage_chorus", "amount": 7}]},
	"encore": {"name": "Encore", "owner": "bard", "cost": 0, "up": [0, 1], "fades": true, "rare": true,
		"fx": [{"type": "unearth", "amount": 2}, {"type": "energy", "amount": 1}]},
	# ------------------------------------------------ Duelist (found on the road): Riposte, hurting whoever hits him
	"riposte": {"name": "Riposte", "owner": "duelist", "cost": 1, "starter": true, "up": [2, 1],
		"fx": [{"type": "block", "amount": 7}, {"type": "riposte", "amount": 5}]},
	"lunge": {"name": "Lunge", "owner": "duelist", "cost": 1, "starter": true, "up": [3],
		"fx": [{"type": "damage", "amount": 9}]},
	"en_garde": {"name": "En Garde", "owner": "duelist", "cost": 1, "starter": true, "up": [0, 2, 2],
		"fx": [{"type": "taunt"}, {"type": "riposte", "amount": 6}, {"type": "block", "amount": 7}]},
	"measured_step": {"name": "Measured Step", "owner": "duelist", "cost": 0, "up": [2, 1],
		"fx": [{"type": "block", "amount": 4}, {"type": "riposte", "amount": 1}]},
	"disarm": {"name": "Disarm", "owner": "duelist", "cost": 1, "up": [3, 0],
		"fx": [{"type": "damage", "amount": 4}, {"type": "weaken", "amount": 2}]},
	"answer_in_kind": {"name": "Answer in Kind", "owner": "duelist", "cost": 1, "up": [4],
		"fx": [{"type": "damage_from_riposte", "amount": 5}]},
	"quick_words": {"name": "Quick Words", "owner": "duelist", "cost": 1, "up": [0, 2, 0],
		"fx": [{"type": "taunt"}, {"type": "riposte", "amount": 3}, {"type": "draw", "amount": 2}]},
	"perfect_form": {"name": "Perfect Form", "owner": "duelist", "cost": 2, "up": [3, 3], "rare": true,
		"fx": [{"type": "block", "amount": 10}, {"type": "riposte", "amount": 9}]},
	"thousand_cuts": {"name": "Thousand Cuts", "owner": "duelist", "cost": 2, "up": [1], "rare": true,
		"fx": [{"type": "damage", "amount": 3, "times": 6}]},
	# ------------------------------------------------ Keeper (found on the road): Biscuit the badger, who grows all fight
	"sic_em": {"name": "Sic 'Em", "owner": "keeper", "cost": 1, "starter": true, "up": [2],
		"fx": [{"type": "companion_strike", "amount": 2}]},
	"feed": {"name": "Feed", "owner": "keeper", "cost": 1, "starter": true, "up": [1],
		"fx": [{"type": "companion", "amount": 2}]},
	"stay_close": {"name": "Stay Close", "owner": "keeper", "cost": 1, "starter": true, "up": [3, 0],
		"fx": [{"type": "block", "amount": 6, "target": "ally"}, {"type": "companion", "amount": 1, "relay": true}]},
	"growl": {"name": "Growl", "owner": "keeper", "cost": 1, "up": [1, 0],
		"fx": [{"type": "weaken", "amount": 1}, {"type": "companion", "amount": 1}]},
	"fetch": {"name": "Fetch", "owner": "keeper", "cost": 0, "up": [1, 0],
		"fx": [{"type": "draw", "amount": 1}, {"type": "companion", "amount": 1, "relay": true}]},
	"thick_fur": {"name": "Thick Fur", "owner": "keeper", "cost": 1, "up": [2, 0],
		"fx": [{"type": "block", "amount": 3, "target": "all"}, {"type": "companion", "amount": 1}]},
	"pack_hunt": {"name": "Pack Hunt", "owner": "keeper", "cost": 2, "up": [2],
		"fx": [{"type": "companion_strike", "amount": 3, "times": 2}]},
	"best_friend": {"name": "Best Friend", "owner": "keeper", "cost": 2, "up": [2], "fades": true, "rare": true,
		"fx": [{"type": "companion", "amount": 5}]},
	"off_the_leash": {"name": "Off the Leash", "owner": "keeper", "cost": 3, "up": [2], "rare": true,
		"fx": [{"type": "companion_strike", "amount": 2, "times": 4}]},
	# ------------------------------------------------ Sexton (found on the road): the discard pile
	"dig": {"name": "Dig", "owner": "sexton", "cost": 1, "starter": true, "up": [3, 0],
		"fx": [{"type": "damage", "amount": 5}, {"type": "unearth", "amount": 1, "relay": true}]},
	"shallow_grave": {"name": "Shallow Grave", "owner": "sexton", "cost": 1, "starter": true, "up": [4],
		"fx": [{"type": "damage_from_discard", "amount": 3}]},
	"last_rites": {"name": "Last Rites", "owner": "sexton", "cost": 1, "starter": true, "up": [2, 0],
		"fx": [{"type": "heal", "amount": 4, "target": "lowest"}, {"type": "draw", "amount": 1}]},
	"headstone": {"name": "Headstone", "owner": "sexton", "cost": 1, "up": [4],
		"fx": [{"type": "block", "amount": 9, "target": "ally"}]},
	"cold_earth": {"name": "Cold Earth", "owner": "sexton", "cost": 1, "up": [2, 1],
		"fx": [{"type": "damage", "amount": 5}, {"type": "expose", "amount": 1}]},
	"exhume": {"name": "Exhume", "owner": "sexton", "cost": 0, "up": [1], "fades": true,
		"fx": [{"type": "unearth", "amount": 2}]},
	"procession": {"name": "Procession", "owner": "sexton", "cost": 2, "up": [5, 0],
		"fx": [{"type": "damage_from_discard", "amount": 5}, {"type": "weaken", "amount": 1}]},
	"every_grave": {"name": "Open Every Grave", "owner": "sexton", "cost": 2, "up": [0, 1], "fades": true, "rare": true,
		"fx": [{"type": "unearth", "amount": 4}, {"type": "energy", "amount": 1}]},
	"nobody_forgotten": {"name": "Nobody Forgotten", "owner": "sexton", "cost": 1, "up": [4, 1], "rare": true,
		"fx": [{"type": "damage_from_discard", "amount": 6}, {"type": "block", "amount": 3, "target": "all"}]},
	# ------------------------------------------------ Echoes: what you keep if you bind a spirit
	"echo_scarecrow": {"name": "Last Harvest", "owner": "echo", "cost": 1, "up": [3, 2],
		"fx": [{"type": "damage", "amount": 9}, {"type": "heal", "amount": 5, "target": "lowest"}]},
	"echo_hound": {"name": "Loyal Fangs", "owner": "echo", "cost": 1, "up": [1],
		"fx": [{"type": "damage", "amount": 4, "times": 3}]},
	"echo_bellringer": {"name": "The Toll", "owner": "echo", "cost": 2, "up": [4, 1, 1],
		"fx": [{"type": "damage", "amount": 12}, {"type": "expose", "amount": 2}, {"type": "weaken", "amount": 2}]},
	"echo_colossus": {"name": "Heart of Stone", "owner": "echo", "cost": 2, "up": [4],
		"fx": [{"type": "block", "amount": 13, "target": "all"}]},
	"echo_ink_wraith": {"name": "Spilled Ink", "owner": "echo", "cost": 0, "up": [1, 0],
		"fx": [{"type": "draw", "amount": 2}, {"type": "weaken", "amount": 1}]},
	"echo_paper_moth": {"name": "Moth Dust", "owner": "echo", "cost": 1, "up": [1, 1],
		"fx": [{"type": "expose", "amount": 2}, {"type": "weaken", "amount": 2}]},
	"echo_chained_tome": {"name": "Forbidden Page", "owner": "echo", "cost": 0, "up": [1, 0], "fades": true,
		"fx": [{"type": "energy", "amount": 2}, {"type": "draw", "amount": 2}]},
	"echo_archivist": {"name": "Total Recall", "owner": "echo", "cost": 1, "up_cost": 0,
		"fx": [{"type": "draw", "amount": 4}]},
	"echo_court_knight": {"name": "Empty Armour", "owner": "echo", "cost": 1, "up": [2],
		"fx": [{"type": "block", "amount": 7, "target": "all"}]},
	"echo_mirror_jester": {"name": "Cruel Joke", "owner": "echo", "cost": 1, "up": [3],
		"fx": [{"type": "burn", "amount": 8}]},
	"echo_executioner": {"name": "Final Verdict", "owner": "echo", "cost": 2, "up": [8],
		"fx": [{"type": "damage", "amount": 26}]},
	# ------------------------------------------------ Curse
	"forgotten": {"name": "Forgotten", "owner": "curse", "cost": 0, "fx": []},
}


## A `lesson` is a card Odile taught the party before she turned on them. It no longer needs her.
static func make(id: String, upgraded := false, lesson := false) -> CardDef:
	var d: Dictionary = CARDS[id]
	var c := CardDef.new()
	c.id = id
	c.owner_id = "lesson" if lesson else d["owner"]
	c.upgraded = upgraded
	c.name = d["name"] + ("+" if upgraded else "")
	c.cost = d["up_cost"] if upgraded and d.has("up_cost") else d["cost"]
	c.fades = d.get("fades", false)
	c.rare = d.get("rare", false)
	c.effects = d["fx"].duplicate(true)
	if upgraded and d.has("up"):
		for i in d["up"].size():
			if d["up"][i] != 0:
				c.effects[i]["amount"] += d["up"][i]
	if id == "forgotten":
		c.text = "Something you used to know. Can't be played."
	else:
		c.text = CardDef.describe(c.effects, PartyLibrary.member_name(c.owner_id), c.fades)
	return c


## Cards a member can be offered as rewards or in the shop.
static func reward_pool(owner_ids: Array, rare: bool) -> Array[String]:
	var out: Array[String] = []
	for id in CARDS:
		var d: Dictionary = CARDS[id]
		if d["owner"] in owner_ids and not d.get("starter", false) and d.get("rare", false) == rare:
			out.append(id)
	return out
