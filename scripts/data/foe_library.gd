class_name FoeLibrary
extends RefCounted
## Every enemy. Each was somebody once: "memory" is what you see when it falls,
## just before you choose to release it or bind it.
## Patterns are fixed and shown one move ahead. DESIGN GUESS: all numbers.

const FOES := {
	# ------------------------------------------------ Act 1
	"scarecrow": {"name": "Empty Scarecrow", "act": 0, "tier": "fight", "hp": 64,
		"intro": "Something in the field turns to face you.",
		"memory": "A farmer, up before dawn, singing badly to keep the crows off. He never minded the crows much.",
		"echo": "echo_scarecrow",
		"pattern": [
			{"name": "Rake", "acts": [{"type": "attack", "amount": 9, "target": "single"}]},
			{"name": "Straw Storm", "acts": [{"type": "attack", "amount": 4, "target": "all"}, {"type": "weaken", "amount": 1, "target": "all"}]},
			{"name": "Restuff", "acts": [{"type": "block", "amount": 8}, {"type": "strength", "amount": 2}]},
		]},
	"hound": {"name": "Hollow Hound", "act": 0, "tier": "fight", "hp": 57,
		"intro": "It still wears its collar.",
		"memory": "A sheepdog waiting at a gate. Somebody is late. She decides to wait a little longer.",
		"echo": "echo_hound",
		"pattern": [
			{"name": "Snap", "acts": [{"type": "attack", "amount": 4, "times": 2, "target": "single"}]},
			{"name": "Hamper", "acts": [{"type": "attack", "amount": 5, "target": "single"}, {"type": "expose", "amount": 1, "target": "single"}]},
			{"name": "Maul", "acts": [{"type": "attack", "amount": 5, "times": 3, "target": "single"}]},
			{"name": "Howl", "acts": [{"type": "strength", "amount": 1}, {"type": "weaken", "amount": 1, "target": "all"}]},
		]},
	"bellringer": {"name": "Silent Bellringer", "act": 0, "tier": "elite", "hp": 86,
		"intro": "It swings the hammer. No sound comes out.",
		"memory": "She rang for weddings, fires and lost children. On the last night she rang until her hands bled, and no one remembered what a bell was for.",
		"echo": "echo_bellringer",
		"pattern": [
			{"name": "Mute Toll", "acts": [{"type": "attack", "amount": 6, "target": "all"}, {"type": "expose", "amount": 1, "target": "all"}]},
			{"name": "Hammer", "acts": [{"type": "attack", "amount": 14, "target": "single"}]},
			{"name": "Draw Breath", "acts": [{"type": "strength", "amount": 2}, {"type": "block", "amount": 10}]},
		]},
	"colossus": {"name": "Hollow Colossus", "act": 0, "tier": "boss", "hp": 119,
		"intro": "The guardian of the valley stands in the road, guarding nothing.",
		"memory": "Masons carving a protector out of the hillside. Each one whispers the name of someone to keep safe. There are four hundred names in the stone.",
		"echo": "echo_colossus",
		"pattern": [
			{"name": "Slam", "acts": [{"type": "attack", "amount": 11, "target": "single"}]},
			{"name": "Sweep", "acts": [{"type": "attack", "amount": 6, "target": "all"}]},
			{"name": "Gather", "acts": [{"type": "strength", "amount": 3}, {"type": "block", "amount": 8}]},
			{"name": "Crush", "acts": [{"type": "attack", "amount": 16, "target": "single"}]},
		]},
	# ------------------------------------------------ Act 2
	"ink_wraith": {"name": "Ink Wraith", "act": 1, "tier": "fight", "hp": 101,
		"intro": "The ink climbs out of the page.",
		"memory": "A clerk copying the same letter over and over: a mother's last words to her son. He wanted to get the handwriting right.",
		"echo": "echo_ink_wraith",
		"pattern": [
			{"name": "Blot", "acts": [{"type": "attack", "amount": 11, "target": "single"}, {"type": "forget", "amount": 1}]},
			{"name": "Spill", "acts": [{"type": "attack", "amount": 7, "target": "all"}]},
			{"name": "Redact", "acts": [{"type": "forget", "amount": 2}, {"type": "block", "amount": 10}, {"type": "strength", "amount": 2}]},
		]},
	"paper_moth": {"name": "Paper Moth", "act": 1, "tier": "fight", "hp": 92,
		"intro": "Its wings are covered in other people's writing.",
		"memory": "Love letters, never sent. She folded them into small wings and let them go from the tower window.",
		"echo": "echo_paper_moth",
		"pattern": [
			{"name": "Wing Dust", "acts": [{"type": "weaken", "amount": 2, "target": "all"}, {"type": "attack", "amount": 5, "target": "all"}]},
			{"name": "Paper Cuts", "acts": [{"type": "attack", "amount": 5, "times": 3, "target": "single"}]},
			{"name": "Feed", "acts": [{"type": "attack", "amount": 9, "target": "single"}, {"type": "heal", "amount": 8}]},
			{"name": "Flutter", "acts": [{"type": "strength", "amount": 2}, {"type": "expose", "amount": 1, "target": "all"}]},
		]},
	"chained_tome": {"name": "Chained Tome", "act": 1, "tier": "elite", "hp": 123,
		"intro": "Somebody chained this shut. Somebody else let go.",
		"memory": "The rite itself, in Odile's own hand. In the margin, a younger Odile has written: ask someone wiser first.",
		"echo": "echo_chained_tome",
		"pattern": [
			{"name": "Devour", "acts": [{"type": "attack", "amount": 16, "target": "single"}]},
			{"name": "Screaming Page", "acts": [{"type": "attack", "amount": 7, "target": "all"}, {"type": "forget", "amount": 1}]},
			{"name": "Chain Lash", "acts": [{"type": "attack", "amount": 6, "times": 2, "target": "all"}]},
			{"name": "Read Aloud", "acts": [{"type": "strength", "amount": 3}, {"type": "block", "amount": 12}]},
		]},
	"archivist": {"name": "The Archivist", "act": 1, "tier": "boss", "hp": 163,
		"intro": "\"Please keep your voices down. They are all in here.\"",
		"memory": "He begged the Queen to let him write everyone down before they went. He got as far as the letter K.",
		"echo": "echo_archivist",
		"pattern": [
			{"name": "Catalogue", "acts": [{"type": "forget", "amount": 1}, {"type": "attack", "amount": 6, "target": "all"}]},
			{"name": "Four Hands", "acts": [{"type": "attack", "amount": 4, "times": 4, "target": "single"}]},
			{"name": "Overdue", "acts": [{"type": "attack", "amount": 17, "target": "single"}]},
			{"name": "Hush", "acts": [{"type": "weaken", "amount": 1, "target": "all"}, {"type": "strength", "amount": 2}, {"type": "block", "amount": 12}]},
		]},
	# ------------------------------------------------ Act 3
	"court_knight": {"name": "Court Knight", "act": 2, "tier": "fight", "hp": 140,
		"intro": "The visor is up. There is nobody in there.",
		"memory": "He taught the princess to ride. When she fell he carried her four miles, telling her jokes the whole way.",
		"echo": "echo_court_knight",
		"pattern": [
			{"name": "Guarded Cut", "acts": [{"type": "attack", "amount": 14, "target": "single"}, {"type": "block", "amount": 12}]},
			{"name": "Shield Rush", "acts": [{"type": "attack", "amount": 10, "target": "all"}]},
			{"name": "Salute", "acts": [{"type": "strength", "amount": 3}, {"type": "block", "amount": 14}]},
		]},
	"mirror_jester": {"name": "Mirror Jester", "act": 2, "tier": "fight", "hp": 125,
		"intro": "It wears your face, and does an impression of you.",
		"memory": "The only person who could still make the Queen laugh. Afterwards, he couldn't remember why it mattered.",
		"echo": "echo_mirror_jester",
		"pattern": [
			{"name": "Juggle Knives", "acts": [{"type": "attack", "amount": 4, "times": 3, "target": "all"}]},
			{"name": "Punchline", "acts": [{"type": "attack", "amount": 20, "target": "single"}]},
			{"name": "Cruel Mirror", "acts": [{"type": "expose", "amount": 2, "target": "all"}, {"type": "weaken", "amount": 1, "target": "all"}, {"type": "strength", "amount": 1}]},
		]},
	"executioner": {"name": "Royal Executioner", "act": 2, "tier": "elite", "hp": 172,
		"intro": "He was told to stop everyone. He was not told why.",
		"memory": "He let eleven people go in secret, and never told a soul. Now even he doesn't know it.",
		"echo": "echo_executioner",
		"pattern": [
			{"name": "Measure", "acts": [{"type": "expose", "amount": 2, "target": "single"}, {"type": "attack", "amount": 9, "target": "single"}]},
			{"name": "Wide Arc", "acts": [{"type": "attack", "amount": 12, "target": "all"}]},
			{"name": "Verdict", "acts": [{"type": "attack", "amount": 26, "target": "single"}]},
			{"name": "Sharpen", "acts": [{"type": "strength", "amount": 3}, {"type": "block", "amount": 14}]},
		]},
	"queen": {"name": "Queen Ysolde", "act": 2, "tier": "boss", "hp": 162,
		"intro": "\"You came all this way to make me remember. Don't.\"",
		"phase_2_line": "The light in her hands flickers. \"No. No, she's in here. SHE'S IN HERE.\"",
		"pattern": [
			{"name": "Royal Decree", "acts": [{"type": "attack", "amount": 17, "target": "single"}, {"type": "weaken", "amount": 1, "target": "all"}]},
			{"name": "Take the Pain", "acts": [{"type": "attack", "amount": 9, "target": "all"}, {"type": "forget", "amount": 1}]},
			{"name": "Mourning Veil", "acts": [{"type": "block", "amount": 18}, {"type": "strength", "amount": 2}]},
		],
		"pattern_2": [
			{"name": "Grief", "acts": [{"type": "attack", "amount": 12, "target": "all"}]},
			{"name": "Hollow Everything", "acts": [{"type": "attack", "amount": 8, "times": 3, "target": "single"}, {"type": "forget", "amount": 1}]},
			{"name": "Lullaby", "acts": [{"type": "expose", "amount": 1, "target": "all"}, {"type": "strength", "amount": 3}]},
		]},
	# The real final boss: Odile, once the Queen is down. "final" keeps her off the map, so
	# nothing gives her away. Her HP depends on the spirits: see RunState.final_max_hp().
	"odile": {"name": "Odile, the Mender", "act": 2, "tier": "final", "hp": 320,
		"intro": "\"Hold still. This won't hurt. That's the whole point of it.\"",
		"phase_2_line": "Her glasses fill with violet light. \"I couldn't save her. I CAN SAVE EVERYONE ELSE.\"",
		"pattern": [
			{"name": "Bedside Manner", "acts": [{"type": "attack", "amount": 15, "target": "single"}, {"type": "weaken", "amount": 1, "target": "single"}]},
			{"name": "Strike It Out", "acts": [{"type": "attack", "amount": 8, "target": "all"}, {"type": "forget", "amount": 1}]},
			{"name": "Mend Herself", "acts": [{"type": "heal", "amount": 12}, {"type": "block", "amount": 10}, {"type": "strength", "amount": 2}]},
		],
		"pattern_2": [
			{"name": "The Rite", "acts": [{"type": "attack", "amount": 11, "target": "all"}, {"type": "forget", "amount": 1}]},
			{"name": "Unwrite", "acts": [{"type": "attack", "amount": 8, "times": 3, "target": "single"}]},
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
