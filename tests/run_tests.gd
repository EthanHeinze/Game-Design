extends SceneTree
## Headless rules tests + a quick balance sim.
## Run: godot --headless --path . -s tests/run_tests.gd

var failures := 0


func _init() -> void:
	test_setup()
	test_strike_and_energy()
	test_block_absorbs()
	test_downed_cards_unplayable()
	test_taunt_redirects()
	test_win_and_loss()
	balance_sim(500)
	print("\n%s (%d failures)" % ["ALL PASSED" if failures == 0 else "FAILED", failures])
	quit(1 if failures > 0 else 0)


func check(cond: bool, msg: String) -> void:
	if cond:
		print("  ok   ", msg)
	else:
		failures += 1
		print("  FAIL ", msg)


func new_combat(seed_value: int = 1) -> CombatState:
	var c := CombatState.new()
	c.setup(StarterContent.make_party(), StarterContent.make_starter_deck(),
		StarterContent.make_enemy(), StarterContent.make_enemy_pattern(), seed_value)
	c.start()
	return c


func find_in_hand(c: CombatState, id: String) -> int:
	for i in c.hand.size():
		if c.hand[i].id == id:
			return i
	return -1


func force_card(c: CombatState, id: String) -> int:
	for card in StarterContent.make_starter_deck():
		if card.id == id:
			c.hand.append(card)
			return c.hand.size() - 1
	return -1


func test_setup() -> void:
	print("setup")
	var c := new_combat()
	check(c.hand.size() == 5, "draws 5")
	check(c.draw_pile.size() == 7, "7 left in draw pile")
	check(c.energy == 3, "3 energy")
	check(c.phase == CombatState.Phase.PLAYER_TURN, "player turn")


func test_strike_and_energy() -> void:
	print("strike")
	var c := new_combat()
	var i := force_card(c, "strike")
	var hp := c.enemy.hp
	check(c.play_card(i), "strike playable")
	check(c.enemy.hp == hp - 6, "enemy took 6")
	check(c.energy == 2, "energy spent")


func test_block_absorbs() -> void:
	print("block")
	var u := Unit.new("x", "X", 20)
	u.gain_block(5)
	var lost := u.take_damage(8)
	check(lost == 3 and u.hp == 17 and u.block == 0, "5 block absorbs 5 of 8")


func test_downed_cards_unplayable() -> void:
	print("downed")
	var c := new_combat()
	c.get_member("striker").hp = 0
	var i := force_card(c, "strike")
	check(not c.can_play(i), "downed member's card unplayable")
	check(c.why_unplayable(i).contains("down"), "reason mentions down")


func test_taunt_redirects() -> void:
	print("taunt")
	var c := new_combat()
	# Intent 0 is Slam (single target).
	c.intent_target_id = "mender"
	c.energy = 10
	c.play_card(force_card(c, "challenge"))
	check(c.threatened_member().id == "warden", "taunt makes warden the target")
	var mender_hp := c.get_member("mender").hp
	c.end_turn()
	check(c.get_member("mender").hp == mender_hp, "mender untouched")
	check(c.get_member("warden").hp == 30 - (11 - 4), "warden took 9 minus 4 block")


func test_win_and_loss() -> void:
	print("win/loss")
	var c := new_combat()
	var won := [null]
	c.combat_ended.connect(func(w): won[0] = w)
	c.enemy.hp = 3
	c.play_card(force_card(c, "strike"))
	check(c.phase == CombatState.Phase.WON and won[0] == true, "win when enemy hits 0")
	check(not c.can_play(0), "no plays after win")

	var d := new_combat()
	for u in d.party:
		u.hp = 1
	d.intent_index = 1 # Sweep
	d.end_turn()
	check(d.phase == CombatState.Phase.LOST, "lose when all party down")


## Greedy autoplayer: protect the threatened ally if it would drop low,
## otherwise deal damage. Just to sanity-check numbers, not a real AI.
func balance_sim(games: int) -> void:
	print("balance sim (%d games, greedy bot)" % games)
	var wins := 0
	var turns_total := 0
	var survivors_total := 0
	for g in games:
		var c := new_combat(1000 + g)
		var guard := 0
		while c.phase == CombatState.Phase.PLAYER_TURN and guard < 200:
			guard += 1
			var best := -1
			var best_score := -1.0
			for i in c.hand.size():
				if not c.can_play(i):
					continue
				var s := score(c, c.hand[i])
				if s > best_score:
					best_score = s
					best = i
			if best == -1:
				c.end_turn()
			else:
				c.play_card(best)
		if c.phase == CombatState.Phase.WON:
			wins += 1
			survivors_total += c.living_party().size()
		turns_total += c.turn
	print("  win rate %.0f%%, avg turns %.1f, avg survivors on win %.2f" % [
		100.0 * wins / games, float(turns_total) / games,
		float(survivors_total) / max(wins, 1)])


func score(c: CombatState, card: CardDef) -> float:
	var s := 0.0
	var incoming := c.intent_damage()
	var t := c.threatened_member()
	var at_risk := t != null and t.hp + t.block <= incoming + 4
	for e in card.effects:
		match e["type"]:
			"damage": s += e["amount"]
			"block":
				if c.current_intent()["type"] == "attack":
					s += e["amount"] * (2.0 if at_risk else 0.7)
			"heal":
				var hurt := 0
				for u in c.living_party():
					hurt = max(hurt, u.max_hp - u.hp)
				s += min(hurt, e["amount"])
			"draw": s += 10
			"taunt":
				if at_risk and t.id != "warden": s += 8
	return s / max(card.cost, 0.5)
