extends SceneTree
## Headless rules tests, content checks and a full-campaign balance sim.
## Run: godot --headless --path . -s tests/run_tests.gd
## Add "-- rules" for the rules alone, or "-- sim 0" to "-- sim 3" for one part of the sim, so the
## parts can run side by side.

const Bot := preload("res://tests/bot.gd")
const SIM_RUNS := 300

var failures := 0


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if not "sim" in args:
		_rules()
	if not "rules" in args:
		balance_sim(range(4) if args.is_empty() else [int(args[-1])])
	print("\n%s (%d failures)" % ["ALL PASSED" if failures == 0 else "FAILED", failures])
	quit(1 if failures > 0 else 0)


func _rules() -> void:
	test_setup()
	test_damage_and_ailments()
	test_relay()
	test_ally_targeting()
	test_downed_and_revive()
	test_dead_hand()
	test_taunt_redirects()
	test_burn_and_forget()
	test_enemy_ailments_last()
	test_fades()
	test_win_and_loss()
	test_boss_phases()
	test_traitor()
	test_told_events()
	test_art()
	test_content()
	test_map()
	test_run_flow()
	test_endings()
	test_events()
	test_new_mechanics()
	test_items()
	test_camp()
	test_meetings()
	test_princess()
	test_previews()
	test_save()


func check(cond: bool, msg: String) -> void:
	if cond:
		print("  ok   ", msg)
	else:
		failures += 1
		print("  FAIL ", msg)


func new_combat(foe := "colossus", extra_members := []) -> CombatState:
	var run := RunState.new_run(1)
	for id in extra_members:
		run.recruit(id)
	var c := run.make_combat(foe, 1)
	for u in c.party:
		u.items = [] # plain numbers; items have a test of their own
	c.start()
	c.energy = 20
	return c


## Puts a card in hand and plays it.
func play(c: CombatState, id: String, target := "", up := false) -> bool:
	c.hand.append(CardLibrary.make(id, up))
	return c.play_card(c.hand.size() - 1, target)


func test_setup() -> void:
	print("setup")
	var c := RunState.new_run(1).make_combat("colossus", 1)
	for u in c.party:
		u.items = []
	c.start()
	check(c.hand.size() == 5 and c.draw_pile.size() == 7, "draws 5 of 12")
	check(c.energy == 3, "3 energy")


func test_damage_and_ailments() -> void:
	print("damage and ailments")
	var c := new_combat()
	play(c, "strike")
	check(c.enemy.hp == c.enemy.max_hp - 6 and c.energy == 19, "strike deals 6 and costs 1")
	var hp := c.enemy.hp
	c.enemy.exposed = 1
	play(c, "strike")
	check(c.enemy.hp == hp - 9, "exposed takes 50% more")
	hp = c.enemy.hp
	c.enemy.exposed = 0
	c.get_member("striker").weakened = 1
	play(c, "strike")
	check(c.enemy.hp == hp - 4, "weakened deals 25% less")
	hp = c.enemy.hp
	c.enemy.block = 5
	c.get_member("striker").weakened = 0
	play(c, "strike")
	check(c.enemy.hp == hp - 1, "enemy block absorbs")
	c.get_member("warden").block = 0
	play(c, "challenge")
	hp = c.enemy.hp
	play(c, "shield_slam")
	check(c.enemy.hp == hp - 6, "shield slam hits for the Warden's block")


func test_relay() -> void:
	print("relay")
	var c := new_combat()
	var hp := c.enemy.hp
	play(c, "follow_through")
	check(c.enemy.hp == hp - 5, "no relay as the first card")
	hp = c.enemy.hp
	play(c, "follow_through")
	check(c.enemy.hp == hp - 5, "no relay after the same member")
	play(c, "insight")
	hp = c.enemy.hp
	play(c, "follow_through")
	check(c.enemy.hp == hp - 11, "relay after someone else")


func test_ally_targeting() -> void:
	print("choosing an ally")
	var c := new_combat()
	check(CardLibrary.make("ward").needs_ally() and not CardLibrary.make("strike").needs_ally(), "only ally cards ask")
	play(c, "ward", "striker")
	check(c.get_member("striker").block == 7, "block goes to the chosen ally")
	c.get_member("mender").hp = 5
	c.get_member("warden").hp = 5
	play(c, "mend", "mender")
	check(c.get_member("mender").hp == 11 and c.get_member("warden").hp == 5, "heal goes to the chosen ally")


func test_downed_and_revive() -> void:
	print("downed")
	var c := new_combat()
	check(not play(c, "second_dawn"), "can't revive when nobody is down")
	c.get_member("striker").hp = 0
	check(not play(c, "strike"), "downed member's cards unplayable")
	check(play(c, "echo_hound"), "echoes always playable")
	check(play(c, "second_dawn") and c.get_member("striker").hp == 8, "revive brings them back")


func test_dead_hand() -> void:
	print("dead hands")
	# Only the Mender stands. Her card is at the bottom of the draw pile, under everybody else's.
	var deal := func(forgotten: int, hers: Array, discarded := []) -> CombatState:
		var c := new_combat()
		c.get_member("warden").hp = 0
		c.get_member("striker").hp = 0
		c.hand.clear()
		c.draw_pile.clear()
		c.discard_pile.clear()
		for id in hers:
			c.draw_pile.append(CardLibrary.make(id))
		for id in discarded:
			c.discard_pile.append(CardLibrary.make(id))
		for i in 8 - forgotten:
			c.draw_pile.append(CardLibrary.make("strike"))
		for i in forgotten:
			c.draw_pile.append(CardLibrary.make("forgotten"))
		c._start_player_turn()
		return c
	var ready := func(c: CombatState) -> Array: return range(c.hand.size()).filter(c.can_play)
	var c: CombatState = deal.call(0, ["mend"])
	check(ready.call(c).size() == 1 and c.hand.size() == 5 and c.draw_pile.size() == 4, "a dead hand is given a card from the draw pile")
	c = deal.call(0, [], ["mend"])
	check(ready.call(c).size() == 1 and c.hand.size() == 5 and c.discard_pile.size() == 1, "or from the discard pile")
	c = deal.call(0, [])
	check(ready.call(c).size() == 1 and c.hand[ready.call(c)[0]].fades, "or lent one, if they have none left")
	c = deal.call(2, ["mend"])
	check(ready.call(c).size() == 1 and c.hand.filter(func(x): return x.owner_id == "curse").size() == 2, "two Forgotten don't prevent it, and stay")
	c = deal.call(3, ["mend"])
	check(ready.call(c).is_empty(), "three Forgotten do")
	c = new_combat()
	c.get_member("warden").hp = 10
	c.hand = [CardLibrary.make("mend"), CardLibrary.make("ward")] as Array[CardDef]
	check(c.preview_ally(0, "warden")["hp"] == 6 and c.preview_ally(0, "mender")["hp"] == 0 and c.preview_ally(1, "warden")["block"] == 7
		and c.get_member("warden").hp == 10, "an ally's gain is worked out without playing the card")


func test_taunt_redirects() -> void:
	print("taunt")
	var c := new_combat()
	c.intent_target_id = "mender"
	play(c, "challenge")
	check(c.threatened_member().id == "warden", "taunt makes the Warden the target")
	c.end_turn()
	check(c.get_member("mender").hp == 22 and c.get_member("warden").hp == 32 - (11 - 6), "Warden takes the hit")


func test_burn_and_forget() -> void:
	print("burn and forgotten")
	var c := new_combat("ink_wraith", ["hexer"])
	play(c, "kindling")
	var before := c.draw_pile.size() + c.discard_pile.size() + c.hand.size()
	c.end_turn()
	check(c.enemy.hp == c.enemy.max_hp - 5 and c.enemy.burn == 4, "burn ticks then drops by 1")
	check(c.draw_pile.size() + c.discard_pile.size() + c.hand.size() == before + 1, "a Forgotten joins the deck")
	check(not play(c, "forgotten"), "Forgotten can't be played")


func test_enemy_ailments_last() -> void:
	print("ailment timing")
	var c := new_combat("paper_moth")
	c.end_turn() # Wing Dust: weaken everyone 2
	check(c.get_member("warden").weakened == 2, "fresh ailments keep full length")
	c.end_turn()
	check(c.get_member("warden").weakened == 1, "then tick down once a turn")
	c.enemy.weakened = 1
	c.end_turn()
	check(c.enemy.weakened == 0, "enemy ailments tick after it acts")


func test_fades() -> void:
	print("fades")
	var c := new_combat()
	play(c, "kindle")
	check(not c.discard_pile.any(func(card): return card.id == "kindle"), "faded card leaves the fight")


func test_win_and_loss() -> void:
	print("win/loss")
	var c := new_combat()
	var won := [null]
	c.combat_ended.connect(func(w): won[0] = w)
	c.enemy.hp = 3
	play(c, "strike")
	check(c.phase == CombatState.Phase.WON and won[0] == true, "win when the enemy hits 0")
	check(not c.can_play(0), "no plays after a win")
	var d := new_combat()
	for u in d.party:
		u.hp = 1
	d.intent_index = 1 # Sweep
	d.end_turn()
	check(d.phase == CombatState.Phase.LOST, "lose when everyone is down")


func test_boss_phases() -> void:
	print("boss phases")
	var c := new_combat("queen")
	c.enemy.hp = 60
	c.end_turn()
	check(c.second_phase and c.current_intent()["name"] == "Grief", "the Queen's second phase at half HP")
	c = new_combat("odile")
	c.enemy.hp = 60
	c.end_turn()
	check(c.second_phase and c.current_intent()["name"] == "The Spell", "and Hazel's")


## However the player treats Hazel, four people and a working deck reach the last fight.
func test_traitor() -> void:
	print("traitor")
	for kept in [true, false]:
		var how := "kept" if kept else "left behind"
		var run := RunState.new_run(1)
		run.recruit("hexer")
		run.add_card("circle_of_care", true)
		run.learn_trait({"member": "mender", "trait": "morning_rite"})
		run.member("warden")["hp"] = 1
		check(run.stand_in() == "runesmith", "%s: the recruit nobody picked is waiting" % how)
		if not kept:
			run.leave_traitor()
			check(run.member("warden")["hp"] == 1, "%s: parting heals nobody" % how)
		run.traitor_turns()
		check(run.member_ids() == ["warden", "striker", "hexer", "runesmith"], "%s: four in the last fight, Hazel not among them" % how)
		check(run.member("runesmith")["traits"].size() == 1, "%s: the newcomer has as many traits as she had" % how)
		check(run.deck.slice(-4).all(func(card): return card["up"] == kept), "%s: a latecomer's cards are upgraded" % how)
		check(run.members.all(func(m): return m["hp"] == m["max_hp"]), "%s: everyone is healed" % how)
		var c := run.make_combat("odile", 1)
		var lessons := c.draw_pile.filter(func(card): return card.owner_id == "lesson")
		check(lessons.size() == (5 if kept else 0), "%s: %d Lessons in the deck" % [how, lessons.size()])
		check(not c.draw_pile.any(func(card): return card.owner_id == "mender"), "%s: no card still needs her" % how)
		c.start()
		c.energy = 20
		if kept:
			c.get_member("warden").hp = 0
			c.get_member("striker").hp = 4
			c.hand.append(CardLibrary.make("mend", false, true))
			check(c.play_card(c.hand.size() - 1, "striker") and c.get_member("striker").hp == 10, "a Lesson works without her")
			c.hand.append(CardLibrary.make("staff_crack", false, true))
			var hp := c.enemy.hp
			check(c.play_card(c.hand.size() - 1) and c.enemy.hp == hp - 6, "even one that attacks")


func test_new_mechanics() -> void:
	print("new heroes' mechanics")
	var c := new_combat("colossus", ["bard"])
	play(c, "insight")
	var hp := c.enemy.hp
	play(c, "opening_note")
	check(c.enemy.hp == hp - 8, "Chorus counts both members who have acted")
	c = new_combat("colossus", ["duelist"])
	play(c, "en_garde")
	hp = c.enemy.hp
	c.end_turn() # Slam, 11 to the Duelist
	check(c.get_member("duelist").hp == 30 - (11 - 7) and c.enemy.hp == hp - 6, "Riposte hits back")
	check(c.get_member("duelist").riposte == 0, "and is gone next turn")
	c = new_combat("colossus", ["keeper"])
	play(c, "feed")
	hp = c.enemy.hp
	play(c, "sic_em")
	check(c.enemy.hp == hp - 4, "Biscuit bites on command")
	c.end_turn()
	check(c.enemy.hp == hp - 6 and c.get_member("keeper").companion == 2, "and again at the end of the turn, every turn")
	c = new_combat("colossus", ["sexton"])
	play(c, "strike")
	play(c, "bash")
	var before := c.hand.size()
	play(c, "exhume")
	check(c.hand.size() == before + 2 and c.discard_pile.is_empty(), "Unearth brings back discards")


func test_items() -> void:
	print("items")
	var run := RunState.new_run(1)
	run.members[0]["items"] = ["blanket", "gate_key", "whistle"]
	run.members[1]["items"] = ["feather", "loaded_dice"]
	run.members[2]["items"] = []
	var c := run.make_combat("colossus", 1)
	c.start()
	c.energy = 20
	check(c.get_member("mender").block == 3, "one that works at the start of a fight")
	var warden := c.get_member("warden")
	var block := warden.block
	play(c, "bash")
	check(warden.block == block + 3 + 3, "one for the first card each turn")
	play(c, "bash")
	check(warden.block == block + 3 + 3 + 3, "but only the first")
	var hp := c.enemy.hp
	play(c, "follow_through")
	check(c.enemy.hp == hp - 11 - 2, "one for Relay")
	play(c, "strike")
	var held := c.hand.size()
	play(c, "strike")
	check(c.hand.size() == held + 1, "one for every third card")
	c.end_turn()
	warden.hp = 20
	warden.block = 0
	c.intent_index = 0
	c.intent_target_id = "warden"
	var drawn := c.hand.size()
	c._hit(warden, 6)
	check(c.get_member("striker").block >= 8 and c.hand.size() == drawn + 1, "one for falling under half HP")
	var bad := []
	for id in PartyLibrary.MEMBERS:
		var solo := RunState.new_run(1)
		if solo.hero(id).is_empty():
			solo.recruit(id)
		for item in PartyLibrary.MEMBERS[id]["items"]:
			if not ItemLibrary.ITEMS.has(item) or not ResourceLoader.exists("res://assets/items/%s.png" % item):
				bad.append(item)
		solo.member(id)["items"] = PartyLibrary.MEMBERS[id]["items"]
		Bot.play_fight(solo.make_combat("colossus", 2))
	check(bad.is_empty(), "every item exists, has a picture and runs %s" % [bad])
	check(ItemLibrary.ITEMS.keys().all(func(i): return ItemLibrary.owner_of(i) != ""), "every item belongs to someone")
	run = RunState.new_run(4)
	check(run.item_choices().all(func(i): return ItemLibrary.owner_of(i) in run.member_ids()), "only the party's items turn up")


func test_camp() -> void:
	print("camp")
	var run := RunState.new_run(1)
	run.recruit("bard")
	run.recruit("keeper", 2, 1)
	check(run.members.size() == 4 and run.camp.size() == 1 and run.deck.size() == 16, "the fifth hero waits at camp, cards and all")
	check(run.hero("keeper")["cards"].filter(func(card): return card["up"]).size() == 2 and run.hero("keeper")["traits"].size() == 1, "having learnt a few things")
	run.add_card("flurry", true)
	run.swap("striker", "keeper")
	check("keeper" in run.member_ids() and not "striker" in run.member_ids() and run.deck.size() == 16, "swapping trades people and cards")
	check(not run.deck.any(func(card): return CardLibrary.CARDS[card["id"]]["owner"] == "striker"), "nobody's cards are left stranded")
	run.apply_ops([["hurt", "striker", 6], ["card_up", "follow_through"]])
	check(run.hero("striker")["hp"] == 18 and run.hero("striker")["cards"].size() == 6, "events still reach people at camp")
	run.swap("bard", "striker")
	check(run.deck.any(func(card): return card["id"] == "flurry" and card["up"]), "swapping back returns every card")
	run.swap("mender", "bard")
	run.traitor_turns()
	check(not run.traitor_is_here() and run.members.size() == 4 and not run.deck.any(func(card): return card.has("lesson")), "Hazel can turn from camp too")


func test_meetings() -> void:
	print("meetings")
	var counts := {}
	for s in 200:
		var run := RunState.new_run(s)
		var found := []
		for act in 3:
			for column in RunState.COLUMNS:
				run.act = act
				run.column = column
				var who := run.meeting_due()
				if who != "":
					found.append(who)
					if run.meeting_due() != "":
						found.append("twice")
		counts[found.size()] = counts.get(found.size(), 0) + 1
		if "twice" in found or found.any(func(id): return found.count(id) > 1):
			counts["repeat"] = true
	check(counts.size() == 2 and counts.has(2) and counts.has(3), "two or three different heroes a campaign %s" % counts)


## The animator relies on these: right order, and numbers frozen at the time of each blow.
func test_told_events() -> void:
	print("told events")
	var c := new_combat()
	var told := []
	c.happened.connect(func(e): told.append(e))
	var hp := c.enemy.hp
	play(c, "twin_cut")
	check(told.map(func(e): return e["type"]) == ["card", "strike", "strike"], "a card tells its play, then each hit")
	check(told[1]["units"]["colossus"].hp == hp - 4 and told[2]["units"]["colossus"].hp == hp - 8, "each hit has its own snapshot")
	told.clear()
	var victim := c.threatened_member()
	victim.hp = 1
	victim.block = 3
	c.end_turn()
	var hits := told.filter(func(e): return e["type"] == "hit")
	check(told[0]["type"] == "intent" and hits.size() == 1, "the enemy tells its move, then the hit")
	check(hits[0]["target"] == victim.id and hits[0]["lost"] == 1 and hits[0]["blocked"] == 3, "overkill isn't counted as blocked")


## Every fighter needs a jointed figure and an attack style, and every card and effect a picture.
func test_art() -> void:
	print("art")
	var ids := PartyLibrary.MEMBERS.keys() + FoeLibrary.FOES.keys() + ["princess"]
	var bad := PackedStringArray()
	for id in CardLibrary.CARDS:
		if not ResourceLoader.exists("res://assets/cards/%s.webp" % id):
			bad.append("%s: no picture for the card" % id)
	for id in ids:
		if not ResourceLoader.exists("res://assets/rigs/%s.png" % id):
			bad.append("%s: not painted" % id)
			continue
		var parts := []
		var faces := []
		for part in load("res://assets/rigs/%s.json" % id).data["parts"]:
			parts.append(part["name"])
			faces.append(part.get("face", ""))
		if parts.size() > 32:
			bad.append("%s: more parts than figure.gdshader has room for" % id)
		# A face with a gap in it would leave somebody without eyes for a moment.
		for on in ["eyes:open", "eyes:shut", "eyes:hurt", "mouth:calm", "mouth:shout", "mouth:grit"]:
			var kind: String = on.get_slice(":", 0)
			if faces.any(func(f): return f.begins_with(kind)) and not on in faces:
				bad.append("%s: no %s" % [id, on])
		for pose in Poses.SPECIAL.get(id, {}):
			for part in Poses.SPECIAL[id][pose]:
				if part != "root" and not part in parts and not part in Poses.EVERYBODY["down"]:
					bad.append("%s: %s moves a %s they haven't got" % [id, pose, part])
		if not Habits.LIST.has(id):
			bad.append("%s: nothing to do while they wait" % id)
			continue
		var stands: Dictionary = Habits.STANCE.get(id, {})
		for habit in Habits.LIST[id]:
			for key in Habits.keys(habit):
				for part in key[1].keys() + stands.keys():
					if part != "root" and not part in parts:
						bad.append("%s: a habit moves a %s they haven't got" % [id, part])
	var intro := Story.INTRO.map(func(page): return page["art"]).filter(func(a): return not a in ["PARTY", "CHOICE"])
	for art in Story.EVENT_ART.values() + intro:
		var path: String = art.replace("people/", "rigs/")
		if not ResourceLoader.exists("res://assets/%s.png" % path):
			bad.append("no picture %s" % art)
	for e in Story.ENDINGS.values():
		if not Place.FINE.has(e["place"]) or not ResourceLoader.exists("res://assets/scenes/%s.webp" % e["place"]):
			bad.append("no place for %s" % e["name"])
	check(bad.is_empty(), "everyone is painted and can move %s" % ", ".join(bad))
	check(PartyLibrary.MEMBERS.keys().all(func(id): return BattleAnimator.HERO_STYLE.has(id)), "every member has an attack style")
	check(FoeLibrary.FOES.keys().all(func(id): return BattleAnimator.FOE_STYLE.has(id)), "every foe has an attack style")
	var fx := BattleAnimator.EFFECT_FX.values()
	for style in BattleAnimator.HERO_STYLE.values():
		fx.append_array(style["fx"] + ([style["bolt"]] if style.has("bolt") else []))
	for style in BattleAnimator.FOE_STYLE.values():
		for key in ["fx", "bolt", "debris"]:
			if style.has(key):
				fx.append(style[key])
	check(fx.all(func(f): return ResourceLoader.exists("res://assets/fx/%s.webp" % f)), "every effect has a picture")


func test_content() -> void:
	print("content")
	var bad := []
	for owner in ["echo", "lesson"]:
		if not ResourceLoader.exists("res://assets/ui/card_%s.png" % owner):
			bad.append("%s: no frame" % owner)
	for id in CardLibrary.CARDS:
		var base := CardLibrary.make(id)
		var up := CardLibrary.make(id, true)
		if id != "forgotten" and base.text == up.text and base.cost == up.cost:
			bad.append("%s: upgrade changes nothing" % id)
		for e in base.effects:
			if e.get("target", "") == "" and base.owner_id == "echo" and e["type"] in ["block", "heal", "strength"]:
				bad.append("%s: echo has no owner to target" % id)
		if not ResourceLoader.exists("res://assets/ui/card_%s.png" % base.owner_id):
			bad.append("%s: no frame" % id)
		if not ResourceLoader.exists("res://assets/icons/%s.png" % base.icon()) :
			bad.append("%s: no icon" % id)
	for id in PartyLibrary.MEMBERS:
		var m: Dictionary = PartyLibrary.MEMBERS[id]
		for card in m["cards"]:
			if CardLibrary.CARDS[card]["owner"] != id:
				bad.append("%s starts with someone else's %s" % [id, card])
		for t in m["traits"]:
			if not PartyLibrary.TRAITS.has(t):
				bad.append("missing trait %s" % t)
	for id in FoeLibrary.FOES:
		var f: Dictionary = FoeLibrary.FOES[id]
		if id in ["queen", "odile"]:
			continue
		if f["echoes"].size() != 3:
			bad.append("%s: not three echoes" % id)
		for echo in f["echoes"]:
			if CardLibrary.CARDS.get(echo, {}).get("foe") != id:
				bad.append("%s: no echo %s" % [id, echo])
	for act in Story.ACTS.size():
		if FoeLibrary.ids(act, "fight").size() < 2 or FoeLibrary.ids(act, "elite").is_empty() or FoeLibrary.ids(act, "boss").is_empty():
			bad.append("act %d is short of foes" % act)
	check(bad.is_empty(), "cards, party, foes and art line up %s" % [bad])


func test_map() -> void:
	print("map")
	var dead_ends := 0
	var crossings := 0
	for s in 200:
		var map: Array = RunState.new_run(s).map
		for c in RunState.COLUMNS - 1:
			var entered := {}
			for l in RunState.LANES:
				var next: Array = map[c][l]["next"]
				if next.is_empty():
					dead_ends += 1
				for n in next:
					entered[n] = true
			if c < RunState.COLUMNS - 2:
				dead_ends += RunState.LANES - entered.size()
				for l in RunState.LANES - 1:
					if l + 1 in map[c][l]["next"] and l in map[c][l + 1]["next"]:
						crossings += 1
	check(dead_ends == 0, "every room can be reached and left")
	check(crossings == 0, "paths never cross")


func test_run_flow() -> void:
	print("run")
	var run := RunState.new_run(3)
	check(run.deck.size() == 12 and run.members.size() == 3, "starts with 3 members, 12 cards")
	var c := run.make_combat("hound", 1)
	c.start()
	c.get_member("warden").hp = 7
	c.get_member("striker").hp = 0
	run.finish_fight(c, "fight")
	check(run.member("warden")["hp"] == 7 and run.member("striker")["hp"] == 8, "wounds carry over; the downed get up")
	run.release_spirit()
	check(run.released == 1 and run.member("warden")["hp"] == 12, "releasing heals a little")
	run.bind_spirit("hound")
	check(run.bound == 1 and run.deck[-1]["id"] == "echo_hound", "binding adds an echo")
	run.bind_spirit("hound", "echo_moon_howl")
	check(run.bound == 2 and run.deck.pop_back()["id"] == "echo_moon_howl", "whichever of the three was chosen")
	var choices := run.card_choices()
	check(choices.size() == 3 and choices[0]["id"] != choices[1]["id"], "three different cards offered")
	check(choices.all(func(x): return CardLibrary.CARDS[x["id"]]["owner"] in run.member_ids()), "only cards the party can use")
	run.recruit("hexer")
	check(run.deck.size() == 17 and run.recruits_available() == ["runesmith"], "recruit brings 4 cards")
	var m := run.member("warden")
	run.learn_trait({"member": "warden", "trait": "warden_hp"})
	check(m["max_hp"] == 42 and "warden_hp" in m["traits"], "trait raises max HP")


func test_endings() -> void:
	print("endings")
	var run := RunState.new_run(1)
	run.released = 9
	run.bound = 1
	check(run.ending() == "dawn", "mostly released: dawn")
	var kind_hp := run.final_max_hp()
	run.released = 5
	run.bound = 4
	check(run.ending() == "road", "mixed: road")
	run.released = 1
	run.bound = 8
	check(run.ending() == "crown", "mostly bound: crown")
	check(run.final_max_hp() > kind_hp, "bound spirits make the last fight harder")


func test_events() -> void:
	print("events")
	var options := 0
	for id in Story.EVENTS:
		for option in Story.EVENTS[id]["options"]:
			var run := RunState.new_run(1)
			run.apply_ops(option["ops"])
			options += 1
			if run.members.any(func(m): return m["hp"] < 1) or run.silver < 0:
				check(false, "%s / %s leaves a legal state" % [id, option["label"]])
	check(options >= 18, "%d event options run" % options)


func test_princess() -> void:
	print("the princess")
	var c := new_combat()
	var held := c.hand.size()
	var spent := c.energy
	check(c.can_call_light() and c.call_light(), "she can be asked for help")
	check(c.get_member("warden").block == 3 and c.hand.size() == held + 1 and c.energy == spent, "she shields everyone, draws a card and costs nothing")
	check(not c.call_light(), "but only once a fight")
	check(Princess.help(0, 6)[0]["amount"] == 6 and Princess.help(0, 99)[0]["amount"] == 3 + Princess.BRIGHTEST, "spirits set free make her brighter, up to a point")
	c = RunState.new_run(1).make_combat("odile", 1)
	c.start()
	check(c.call_light() and c.get_member("striker").strength == 1 and c.energy == 4, "once she knows her name, everything she remembers works")


## What the screen promises has to be what happens, whatever is going on.
func test_previews() -> void:
	print("previews")
	var c := new_combat()
	c.get_member("striker").strength = 3
	c.enemy.exposed = 2
	c.hand.append(CardLibrary.make("twin_cut"))
	var p := c.preview_card(c.hand.size() - 1)
	check(p["total"] == 20 and p["hits"] == [[10, 10]] and not p["kills"], "Strength and Exposed are counted")
	check(CardDef.describe(c.hand[-1].effects, "Striker", false, p["hits"]) == "Deal ↑10 x2.", "and written on the card")
	c.enemy.hp = 20
	check(c.preview_card(c.hand.size() - 1)["kills"], "it says when a card would end the fight")
	c = new_combat("executioner") # Measure: Exposes first, then hits for 9
	var u := c.threatened_member()
	check(c.intent_damage(u) == 13 and c.preview_turn()["party"][u.id]["hit"] == 13, "a move that Exposes first and then hits")
	var wrong := []
	for s in 60:
		var run := RunState.new_run(s)
		for id in [["hexer", "bard"], ["duelist", "keeper"], ["runesmith", "sexton"]][s % 3]:
			run.recruit(id)
		run.swap("striker", run.camp[0]["id"])
		for m in run.members:
			m["traits"] = PartyLibrary.MEMBERS[m["id"]]["traits"].slice(0, 2)
			m["items"] = PartyLibrary.MEMBERS[m["id"]]["items"]
			for card in CardLibrary.reward_pool([m["id"]], false):
				run.add_card(card)
		var foes := FoeLibrary.FOES.keys()
		wrong.append_array(_fight_as_shown(run.make_combat(foes[s % foes.size()], s)))
	check(wrong.is_empty(), "sixty fights went exactly as shown %s" % [wrong.slice(0, 5)])


## Plays everything it can for a few turns, and returns whatever didn't go as the previews said.
func _fight_as_shown(c: CombatState) -> Array:
	var wrong := []
	var dealt := [0]
	var lost := {}
	c.start()
	c.happened.connect(func(e):
		if e["type"] in ["strike", "bite"]:
			dealt[0] += e["lost"] + e["blocked"]
		elif e["type"] == "hit":
			lost[e["target"]] = lost.get(e["target"], 0) + e["lost"])
	for turn in 6:
		var i := c.hand.size() - 1
		while i >= 0 and c.phase == CombatState.Phase.PLAYER_TURN:
			if i < c.hand.size() and c.can_play(i):
				var said := c.preview_card(i)
				var card := c.hand[i]
				dealt[0] = 0
				c.play_card(i)
				var won := c.phase == CombatState.Phase.WON
				if won != said["kills"] or (not won and dealt[0] != said["total"]):
					wrong.append("%s: said %s, did %d" % [card.id, said, dealt[0]])
			i -= 1
		if c.phase != CombatState.Phase.PLAYER_TURN:
			break
		var coming: Dictionary = c.preview_turn()["party"]
		lost.clear()
		c.end_turn()
		for id in coming:
			if coming[id]["lost"] != lost.get(id, 0):
				wrong.append("%s: %s was to lose %d, lost %d" % [c.enemy.id, id, coming[id]["lost"], lost.get(id, 0)])
	return wrong


func test_save() -> void:
	print("save")
	var backup := RunState.load_run()
	var run := RunState.new_run(5)
	run.enter(1)
	run.silver = 77
	run.bind_spirit("hound")
	run.save()
	var back := RunState.load_run()
	check(back != null and back.silver == 77 and back.deck == run.deck and back.map == run.map and back.column == 0, "saves and loads a run")
	# A save from before heroes and items still opens.
	var old := {"version": 1, "act": 1, "members": [{"id": "warden", "hp": 9, "max_hp": 32, "traits": []}]}
	for key in ["map", "column", "lane", "deck", "silver", "released", "bound", "queen_hp", "removals", "seen_events"]:
		old[key] = run.get(key)
	FileAccess.open(RunState.SAVE_PATH, FileAccess.WRITE).store_var(old)
	back = RunState.load_run()
	check(back.members[0]["items"] == ["blanket"] and back.camp.is_empty() and back.meetings.size() == 3, "older saves still open")
	RunState.delete_save()
	check(RunState.load_run() == null, "save can be deleted")
	if backup != null:
		backup.save()


func balance_sim(parts: Array) -> void:
	for part in parts:
		var bind_all: bool = part >= 2
		var keep_odile: bool = part % 2 == 0
		var wins := 0
		var turns := 0
		var fights := 0
		var finals := 0
		var deaths := {}
		for s in SIM_RUNS:
			var r: Dictionary = Bot.play_run(1000 + s, bind_all, keep_odile)
			turns += r["turns"]
			fights += r["fights"]
			finals += int(r["foe"] == "odile")
			if r["won"]:
				wins += 1
			else:
				deaths[r["foe"]] = deaths.get(r["foe"], 0) + 1
		print("balance sim, %s every spirit, Hazel %s: %d%% of %d runs won, last fight won %d%% of %d times, %.1f fights a run, %.1f turns a fight" % [
			"binding" if bind_all else "releasing", "kept" if keep_odile else "left behind",
			100 * wins / SIM_RUNS, SIM_RUNS, 100 * wins / maxi(finals, 1), finals,
			float(fights) / SIM_RUNS, float(turns) / fights])
		print("  lost to: ", deaths)
