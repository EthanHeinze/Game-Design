class_name FoeLibrary
extends RefCounted
## Every enemy. Each was somebody once: "memory" is what you see when it falls,
## just before you choose to release it or bind it, and "echoes" are the cards it can leave you.
## Patterns are fixed and shown one move ahead. DESIGN GUESS: all numbers.

const FOES := {
	# ------------------------------------------------ Act 1
	"scarecrow": {"name": "Hollow Scarecrow", "act": 0, "tier": "fight", "hp": 70,
		"intro": "Something in the field turned round to look at you.",
		"memory": "He was a farmer who sang to frighten off the crows, though he never really minded them. When the grief came he worked late, and then all night, until the field could not tell him from his own scarecrow.",
		"echoes": ["echo_scarecrow", "echo_straw_storm", "echo_patched_coat"],
		"pattern": [
			{"name": "Rake", "acts": [{"type": "attack", "amount": 9, "target": "single"}]},
			{"name": "Straw Storm", "acts": [{"type": "attack", "amount": 4, "target": "all"}, {"type": "weaken", "amount": 1, "target": "all"}]},
			{"name": "More Straw", "acts": [{"type": "block", "amount": 8}, {"type": "strength", "amount": 2}]},
		]},
	"hound": {"name": "Hollow Hound", "act": 0, "tier": "fight", "hp": 63,
		"intro": "It was still wearing its collar.",
		"memory": "She was a sheepdog, waiting at a gate for a shepherd who was working late. He never did come home, and she never did stop waiting.",
		"echoes": ["echo_hound", "echo_wait_by_the_gate", "echo_moon_howl"],
		"pattern": [
			{"name": "Snap", "acts": [{"type": "attack", "amount": 4, "times": 2, "target": "single"}]},
			{"name": "Trip Up", "acts": [{"type": "attack", "amount": 5, "target": "single"}, {"type": "expose", "amount": 1, "target": "single"}]},
			{"name": "Maul", "acts": [{"type": "attack", "amount": 5, "times": 3, "target": "single"}]},
			{"name": "Howl", "acts": [{"type": "strength", "amount": 1}, {"type": "weaken", "amount": 1, "target": "all"}]},
		]},
	"bellringer": {"name": "Silent Bell Ringer", "act": 0, "tier": "elite", "hp": 95,
		"intro": "The hammer swung, and made no sound at all.",
		"memory": "She rang the bell for weddings, and fires, and lost children. Then she rang it for the princess, and found that while she was ringing she did not have to think. So she never stopped.",
		"echoes": ["echo_bellringer", "echo_wedding_bells", "echo_alarm_bell"],
		"pattern": [
			{"name": "Silent Bell", "acts": [{"type": "attack", "amount": 6, "target": "all"}, {"type": "expose", "amount": 1, "target": "all"}]},
			{"name": "Hammer", "acts": [{"type": "attack", "amount": 14, "target": "single"}]},
			{"name": "Draw Breath", "acts": [{"type": "strength", "amount": 2}, {"type": "block", "amount": 10}]},
		]},
	"colossus": {"name": "The Stone Giant", "act": 0, "tier": "boss", "hp": 131,
		"intro": "The giant who guarded the valley stood in the road, guarding nothing.",
		"memory": "The masons carved him to keep their families safe, and whispered four hundred names into the stone. They meant to go home when he was finished, but there was always one more thing to do.",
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
		"memory": "He was a clerk, copying out a mother's last letter to her son. He copied it again and again, until his hand knew every word of it and he did not know one.",
		"echoes": ["echo_ink_wraith", "echo_blot_out", "echo_last_letter"],
		"pattern": [
			{"name": "Blot", "acts": [{"type": "attack", "amount": 11, "target": "single"}, {"type": "forget", "amount": 1}]},
			{"name": "Spill", "acts": [{"type": "attack", "amount": 7, "target": "all"}]},
			{"name": "Cross Out", "acts": [{"type": "forget", "amount": 2}, {"type": "block", "amount": 10}, {"type": "strength", "amount": 2}]},
		]},
	"paper_moth": {"name": "Paper Moth", "act": 1, "tier": "fight", "hp": 106,
		"intro": "Its wings were covered in somebody else's writing.",
		"memory": "She wrote love letters, and never sent a single one. She folded them into little wings instead. Long after she forgot who they were for, she went on folding.",
		"echoes": ["echo_paper_moth", "echo_paper_cuts", "echo_love_letter"],
		"pattern": [
			{"name": "Wing Dust", "acts": [{"type": "weaken", "amount": 2, "target": "all"}, {"type": "attack", "amount": 5, "target": "all"}]},
			{"name": "Paper Cuts", "acts": [{"type": "attack", "amount": 5, "times": 3, "target": "single"}]},
			{"name": "Feed", "acts": [{"type": "attack", "amount": 9, "target": "single"}, {"type": "heal", "amount": 8}]},
			{"name": "Flutter", "acts": [{"type": "strength", "amount": 2}, {"type": "expose", "amount": 1, "target": "all"}]},
		]},
	"chained_tome": {"name": "The Chained Book", "act": 1, "tier": "elite", "hp": 141,
		"intro": "Somebody had chained this book shut. Somebody else had let it out.",
		"memory": "It was the spell itself, in Hazel's own handwriting: how to keep a kingdom too busy to cry. In the margin, when she was very young, she had written: ask somebody wiser first.",
		"echoes": ["echo_chained_tome", "echo_hungry_book", "echo_loose_chains"],
		"pattern": [
			{"name": "Devour", "acts": [{"type": "attack", "amount": 16, "target": "single"}]},
			{"name": "Screaming Page", "acts": [{"type": "attack", "amount": 7, "target": "all"}, {"type": "forget", "amount": 1}]},
			{"name": "Chain Lash", "acts": [{"type": "attack", "amount": 6, "times": 2, "target": "all"}]},
			{"name": "Read Aloud", "acts": [{"type": "strength", "amount": 3}, {"type": "block", "amount": 12}]},
		]},
	"archivist": {"name": "The Royal Librarian", "act": 1, "tier": "boss", "hp": 187,
		"intro": "\"Please keep your voices down,\" said the Librarian. \"Everybody is in here.\"",
		"memory": "He begged to be allowed to write everyone down before they were forgotten. He started with A, and never slept, and got as far as K. He did not notice that the name was his own.",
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
		"memory": "He taught the princess to ride. When she fell he carried her home, four miles, and told her jokes until she laughed. After she died he polished his armour every night, until there was nobody in it.",
		"echoes": ["echo_court_knight", "echo_knights_charge", "echo_four_miles"],
		"pattern": [
			{"name": "Guarded Cut", "acts": [{"type": "attack", "amount": 14, "target": "single"}, {"type": "block", "amount": 12}]},
			{"name": "Shield Rush", "acts": [{"type": "attack", "amount": 10, "target": "all"}]},
			{"name": "Salute", "acts": [{"type": "strength", "amount": 3}, {"type": "block", "amount": 14}]},
		]},
	"mirror_jester": {"name": "Mirror Jester", "act": 2, "tier": "fight", "hp": 148,
		"intro": "It wore your face, and did a very good impression of you.",
		"memory": "He was the only one who could still make the Queen laugh. When she stopped, he practised all day and all night, until he could not remember what was funny.",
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
		"intro": "\"Come no closer,\" said the Queen. \"I have it shut in my hands, and I cannot hold it and you.\"",
		"phase_2_line": "The light in her hands flickered. \"No!\" cried the Queen. \"She is in here! She is still in here!\"",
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
		"intro": "\"Hold still,\" said Hazel. \"This won't hurt. That is the whole idea.\"",
		"phase_2_line": "Her spectacles filled with violet light. \"I could not save her,\" said Hazel. \"But I can save everyone else!\"",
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
