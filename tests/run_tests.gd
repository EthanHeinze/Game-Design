extends SceneTree
## Headless rules tests, content checks and a full-campaign balance sim.
## Run: godot --headless --path . -s tests/run_tests.gd

const Bot := preload("res://tests/bot.gd")
const SIM_RUNS := 300

var failures := 0


func _init() -> void:
	test_setup()
	test_damage_and_ailments()
	test_relay()
	test_ally_targeting()
	test_downed_and_revive()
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
	test_save()
	balance_sim()
	print("\n%s (%d failures)" % ["ALL PASSED" if failures == 0 else "FAILED", failures])
	quit(1 if failures > 0 else 0)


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
	check(c.second_phase and c.current_intent()["name"] == "The Rite", "and Odile's")


## However the player treats Odile, four people and a working deck reach the last fight.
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
		check(run.member_ids() == ["warden", "striker", "hexer", "runesmith"], "%s: four in the last fight, Odile not among them" % how)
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


## Every fighter needs a pose strip and an attack style, and every effect a picture.
func test_art() -> void:
	print("art")
	var ids := PartyLibrary.MEMBERS.keys() + FoeLibrary.FOES.keys()
	check(ids.all(func(id): return ResourceLoader.exists("res://assets/sprites/poses/%s.png" % id)), "everyone has poses")
	check(PartyLibrary.MEMBERS.keys().all(func(id): return BattleAnimator.HERO_STYLE.has(id)), "every member has an attack style")
	check(FoeLibrary.FOES.keys().all(func(id): return BattleAnimator.FOE_STYLE.has(id)), "every foe has an attack style")
	var fx := BattleAnimator.EFFECT_FX.values()
	for style in BattleAnimator.HERO_STYLE.values():
		fx.append_array(style["fx"] + ([style["bolt"]] if style.has("bolt") else []))
	for style in BattleAnimator.FOE_STYLE.values():
		for key in ["fx", "bolt", "debris"]:
			if style.has(key):
				fx.append(style[key])
	check(fx.all(func(f): return ResourceLoader.exists("res://assets/fx/%s.png" % f)), "every effect has a picture")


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
		if not id in ["queen", "odile"] and not CardLibrary.CARDS.has(f["echo"]):
			bad.append("%s: missing echo" % id)
		if not ResourceLoader.exists("res://assets/sprites/%s.png" % id):
			bad.append("%s: no sprite" % id)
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
	check(run.released == 1 and run.member("warden")["hp"] == 10, "releasing heals a little")
	run.bind_spirit("hound")
	check(run.bound == 1 and run.deck[-1]["id"] == "echo_hound", "binding adds the echo")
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
	RunState.delete_save()
	check(RunState.load_run() == null, "save can be deleted")
	if backup != null:
		backup.save()


func balance_sim() -> void:
	for bind_all in [false, true]:
		for keep_odile in [true, false]:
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
			print("balance sim, %s every spirit, Odile %s: %d%% of %d runs won, last fight won %d%% of %d times, %.1f fights a run, %.1f turns a fight" % [
				"binding" if bind_all else "releasing", "kept" if keep_odile else "left behind",
				100 * wins / SIM_RUNS, SIM_RUNS, 100 * wins / maxi(finals, 1), finals,
				float(fights) / SIM_RUNS, float(turns) / fights])
			print("  lost to: ", deaths)
