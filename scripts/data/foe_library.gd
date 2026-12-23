class_name FoeLibrary
extends RefCounted
## Every enemy. Each was somebody once: "memory" is what you see when it falls,
## just before you choose to release it or bind it, and "echoes" are the cards it can leave you.
## Patterns are fixed and shown one move ahead. DESIGN GUESS: all numbers.

const FOES := {
	# ------------------------------------------------ Act 1
	"scarecrow": {"name": "Hollow Scarecrow", "act": 0, "tier": "fight", "hp": 70,
		"intro": "Something in the field turned round to look at you.",
		"memory": "He was a farmer who sang to frighten off the crows, though he never really minded them. When the Queen's grief reached the fields he worked late, and then all night, until he was as empty as his own scarecrow.",
		"echoes": ["echo_scarecrow", "echo_straw_storm", "echo_patched_coat"],
		"pattern": [
			{"name": "Rake", "acts": [{"type": "attack", "amount": 9, "target": "single"}]},
			{"name": "Straw Storm", "acts": [{"type": "attack", "amount": 4, "target": "all"}, {"type": "weaken", "amount": 1, "target": "all"}]},
			{"name": "More Straw", "acts": [{"type": "block", "amount": 8}, {"type": "strength", "amount": 2}]},
		]},
	"hound": {"name": "Hollow Hound", "act": 0, "tier": "fight", "hp": 63,
		"intro": "It was still wearing its collar.",
		"memory": "She was a sheepdog, waiting at a gate for a shepherd who was working late. He forgot to come home, and then he forgot her. She never stopped waiting.",
		"echoes": ["echo_hound", "echo_wait_by_the_gate", "echo_moon_howl"],
		"pattern": [
			{"name": "Snap", "acts": [{"type": "attack", "amount": 4, "times": 2, "target": "single"}]},
			{"name": "Trip Up", "acts": [{"type": "attack", "amount": 5, "target": "single"}, {"type": "expose", "amount": 1, "target": "single"}]},
			{"name": "Maul", "acts": [{"type": "attack", "amount": 5, "times": 3, "target": "single"}]},
			{"name": "Howl", "acts": [{"type": "strength", "amount": 1}, {"type": "weaken", "amount": 1, "target": "all"}]},
		]},
	"bellringer": {"name": "Silent Bell Ringer", "act": 0, "tier": "elite", "hp": 95,
		"intro": "The hammer swung, and made no sound at all.",
		"memory": "She rang the bell for weddings, and fires, and lost children. Then she rang it for the princess, and found that while she was ringing she did not feel so sad. So she never stopped.",
		"echoes": ["echo_bellringer", "echo_wedding_bells", "echo_alarm_bell"],
		"pattern": [
			{"name": "Silent Bell", "acts": [{"type": "attack", "amount": 6, "target": "all"}, {"type": "expose", "amount": 1, "target": "all"}]},
			{"name": "Hammer", "acts": [{"type": "attack", "amount": 14, "target": "single"}]},
			{"name": "Draw Breath", "acts": [{"type": "strength", "amount": 2}, {"type": "block", "amount": 10}]},
		]},
	"colossus": {"name": "The Stone Giant", "act": 0, "tier": "boss", "hp": 131,
		"intro": "The giant who guarded the valley stood in the road, guarding nothing.",
		"memory": "The masons carved him to keep their families safe, and whispered four hundred names into the stone. Then the grief came, and they went on carving for a year, and forgot the families they were carving for.",
		"echoes": ["echo_colossus", "echo_giants_fist", "echo_four_hundred_names"],
		"pattern": [
			{"name": "Slam", "acts": [{"type": "attack", "amount": 11, "target": "single"}]},
			{"name": "Sweep", "acts": [{"type": "attack", "amount": 6, "target": "all"}]},
			{"name": "Gather", "acts": [{"type": "strength", "amount": 3}, {"type": "block", "amount": 8}]},
			{"name": "Crush", "acts": [{"type": "attack", "amount": 16, "target": "single"}]},
		]},
	# ------------------------------------------------ Act 2
	"ink_wraith": {"name": "Ink Ghost", "act": 1, "tier": "fight", "hp": 116,
		"intro": "The ink climbed up out of the page.",
		"memory": "He was a clerk, copying out a mother's last letter to her son. It made him so sad that he kept on copying, so that he would not have to think about it. In the end he was copying it without reading a word.",
		"echoes": ["echo_ink_wraith", "echo_blot_out", "echo_last_letter"],
		"pattern": [
			{"name": "Blot", "acts": [{"type": "attack", "amount": 11, "target": "single"}, {"type": "forget", "amount": 1}]},
			{"name": "Spill", "acts": [{"type": "attack", "amount": 7, "target": "all"}]},
			{"name": "Cross Out", "acts": [{"type": "forget", "amount": 2}, {"type": "block", "amount": 10}, {"type": "strength", "amount": 2}]},
		]},
	"paper_moth": {"name": "Paper Moth", "act": 1, "tier": "fight", "hp": 106,
		"intro": "Its wings were covered in somebody else's writing.",
		"memory": "She wrote love letters, and never sent a single one. She folded them into little wings instead. When the grief came she folded faster, until she forgot who they were for.",
		"echoes": ["echo_paper_moth", "echo_paper_cuts", "echo_love_letter"],
		"pattern": [
			{"name": "Wing Dust", "acts": [{"type": "weaken", "amount": 2, "target": "all"}, {"type": "attack", "amount": 5, "target": "all"}]},
			{"name": "Paper Cuts", "acts": [{"type": "attack", "amount": 5, "times": 3, "target": "single"}]},
			{"name": "Feed", "acts": [{"type": "attack", "amount": 9, "target": "single"}, {"type": "heal", "amount": 8}]},
			{"name": "Flutter", "acts": [{"type": "strength", "amount": 2}, {"type": "expose", "amount": 1, "target": "all"}]},
		]},
	"chained_tome": {"name": "The Chained Book", "act": 1, "tier": "elite", "hp": 141,
		"intro": "Somebody had chained this book shut. Somebody else had let it out.",
		"memory": "It was the healer's own book, with the spell that was meant to save the princess. On the page after it, in the same hand, she had written: I must try again.",
		"echoes": ["echo_chained_tome", "echo_hungry_book", "echo_loose_chains"],
		"pattern": [
			{"name": "Devour", "acts": [{"type": "attack", "amount": 16, "target": "single"}]},
			{"name": "Screaming Page", "acts": [{"type": "attack", "amount": 7, "target": "all"}, {"type": "forget", "amount": 1}]},
			{"name": "Chain Lash", "acts": [{"type": "attack", "amount": 6, "times": 2, "target": "all"}]},
			{"name": "Read Aloud", "acts": [{"type": "strength", "amount": 3}, {"type": "block", "amount": 12}]},
		]},
	"archivist": {"name": "The Royal Librarian", "act": 1, "tier": "boss", "hp": 187,
		"intro": "\"Please keep your voices down,\" said the Librarian. \"Everybody is in here.\"",
		"memory": "When people began to forget their names, he tried to write them all down. He started with A, and never slept. By the time he got to K, he could not read his own name.",
		"echoes": ["echo_archivist", "echo_overdue", "echo_quiet_please"],
		"pattern": [
			{"name": "Take Names", "acts": [{"type": "forget", "amount": 1}, {"type": "attack", "amount": 6, "target": "all"}]},
			{"name": "Four Hands", "acts": [{"type": "attack", "amount": 4, "times": 4, "target": "single"}]},
			{"name": "Overdue", "acts": [{"type": "attack", "amount": 17, "target": "single"}]},
			{"name": "Hush", "acts": [{"type": "weaken", "amount": 1, "target": "all"}, {"type": "strength", "amount": 2}, {"type": "block", "amount": 12}]},
		]},
	# ------------------------------------------------ Act 3
	"court_knight": {"name": "Court Knight", "act": 2, "tier": "fight", "hp": 165,
		"intro": "The visor was open, and there was nobody inside.",
		"memory": "He taught the princess to ride. When she fell he carried her home, four miles, and told her jokes until she laughed. When he heard that she was dead he polished his armour, and polished it, until there was nobody in it.",
		"echoes": ["echo_court_knight", "echo_knights_charge", "echo_four_miles"],
		"pattern": [
			{"name": "Guarded Cut", "acts": [{"type": "attack", "amount": 14, "target": "single"}, {"type": "block", "amount": 12}]},
			{"name": "Shield Rush", "acts": [{"type": "attack", "amount": 10, "target": "all"}]},
			{"name": "Salute", "acts": [{"type": "strength", "amount": 3}, {"type": "block", "amount": 14}]},
		]},
	"mirror_jester": {"name": "Mirror Jester", "act": 2, "tier": "fight", "hp": 148,
		"intro": "It wore your face, and did a very good impression of you.",
		"memory": "He was the only one who could still make the Queen laugh. When she stopped laughing, he practised all day and all night, until he could not remember what was funny.",
		"echoes": ["echo_mirror_jester", "echo_juggling_knives", "echo_better_joke"],
		"pattern": [
			{"name": "Juggle Knives", "acts": [{"type": "attack", "amount": 4, "times": 3, "target": "all"}]},
			{"name": "Punchline", "acts": [{"type": "attack", "amount": 20, "target": "single"}]},
			{"name": "Cruel Mirror", "acts": [{"type": "expose", "amount": 2, "target": "all"}, {"type": "weaken", "amount": 1, "target": "all"}, {"type": "strength", "amount": 1}]},
		]},
	"executioner": {"name": "The Headsman", "act": 2, "tier": "elite", "hp": 203,
		"intro": "He had been told to stop everyone. Nobody had told him he could go home.",
		"memory": "He let eleven people go in secret, and never told a soul. Then he asked for more work, so that he would not have to think about the twelfth.",
		"echoes": ["echo_executioner", "echo_eleven_let_go", "echo_sharpened_axe"],
		"pattern": [
			{"name": "Measure", "acts": [{"type": "expose", "amount": 2, "target": "single"}, {"type": "attack", "amount": 9, "target": "single"}]},
			{"name": "Wide Arc", "acts": [{"type": "attack", "amount": 12, "target": "all"}]},
			{"name": "Verdict", "acts": [{"type": "attack", "amount": 26, "target": "single"}]},
			{"name": "Sharpen", "acts": [{"type": "strength", "amount": 3}, {"type": "block", "amount": 14}]},
		]},
	"queen": {"name": "Queen Eleanor", "act": 2, "tier": "boss", "hp": 191,
		"intro": "The Queen did not look up. \"My daughter is dead,\" she said. \"How dare you bring me a ghost with her face?\"",
		"phase_2_line": "\"Mother?\" said the princess. \"Stop it!\" cried the Queen. \"She is gone! They told me she was gone!\"",
		"pattern": [
			{"name": "Royal Decree", "acts": [{"type": "attack", "amount": 17, "target": "single"}, {"type": "weaken", "amount": 1, "target": "all"}]},
			{"name": "Take the Pain", "acts": [{"type": "attack", "amount": 9, "target": "all"}, {"type": "forget", "amount": 1}]},
			{"name": "Mourning Veil", "acts": [{"type": "block", "amount": 18}, {"type": "strength", "amount": 2}]},
		],
		"pattern_2": [
			{"name": "Grief", "acts": [{"type": "attack", "amount": 12, "target": "all"}]},
			{"name": "Hollow It All", "acts": [{"type": "attack", "amount": 8, "times": 3, "target": "single"}, {"type": "forget", "amount": 1}]},
			{"name": "Lullaby", "acts": [{"type": "expose", "amount": 1, "target": "all"}, {"type": "strength", "amount": 3}]},
		]},
	# The real final boss: Hazel, once the Queen is down. "final" keeps her off the map, so
	# nothing gives her away. Her HP depends on the spirits: see RunState.final_max_hp().
	"odile": {"name": "Hazel, the Mender", "act": 2, "tier": "final", "hp": 385,
		"intro": "\"Stand aside,\" said Hazel. \"I am trying to save her life.\"",
		"phase_2_line": "Her spectacles filled with violet light. \"I failed her once,\" said Hazel. \"I will not fail her again!\"",
		"pattern": [
			{"name": "Bedside Manner", "acts": [{"type": "attack", "amount": 15, "target": "single"}, {"type": "weaken", "amount": 1, "target": "single"}]},
			{"name": "Strike It Out", "acts": [{"type": "attack", "amount": 8, "target": "all"}, {"type": "forget", "amount": 1}]},
			{"name": "Mend Herself", "acts": [{"type": "heal", "amount": 12}, {"type": "block", "amount": 10}, {"type": "strength", "amount": 2}]},
		],
		"pattern_2": [
			{"name": "The Spell", "acts": [{"type": "attack", "amount": 11, "target": "all"}, {"type": "forget", "amount": 1}]},
			{"name": "Rub Out", "acts": [{"type": "attack", "amount": 8, "times": 3, "target": "single"}]},
			{"name": "Forget Me", "acts": [{"type": "heal", "amount": 10}, {"type": "expose", "amount": 1, "target": "all"}, {"type": "strength", "amount": 3}]},
		]},
}

## How some foes are feeling when the fight starts. "text" is what the player reads. "block" and "hp" are shares
## of the foe's max HP, "strength" is added, and "ahead" starts it at a random later move of its pattern.
const MOODS := {
	"guarded": {"name": "Guarded", "text": "Starts the fight with Block.", "block": 0.1},
	"brittle": {"name": "Brittle", "text": "Has less HP, but hits 1 harder.", "hp": 0.85, "strength": 1},
	"weary": {"name": "Weary", "text": "Has more HP, but hits 1 softer.", "hp": 1.15, "strength": -1},
	"restless": {"name": "Restless", "text": "Starts further along its pattern.", "ahead": true},
}
## Moods that would spoil a foe. The Headsman could open with Verdict, and the book hits everybody hard enough
## without starting on it. Guarded nearly doubled how often those two elites beat the bot.
const NO_MOOD := {"executioner": ["restless"], "chained_tome": ["restless", "guarded"], "bellringer": ["guarded"]}


## The moods this foe can be in. None for bosses.
static func moods(id: String) -> Array:
	if not FOES[id]["tier"] in ["fight", "elite"]:
		return []
	return MOODS.keys().filter(func(m): return not m in NO_MOOD.get(id, []))


static func get_foe(id: String) -> Dictionary:
	var f: Dictionary = FOES[id].duplicate(true)
	f["id"] = id
	return f


static func ids(act: int, tier: String) -> Array[String]:
	var out: Array[String] = []
	for id in FOES:
		if FOES[id]["act"] == act and FOES[id]["tier"] == tier:
			out.append(id)
	return out
