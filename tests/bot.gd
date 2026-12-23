extends RefCounted
## Greedy autoplayer used to sanity-check balance. Not a real AI: it never
## plans ahead, so a thoughtful player should beat its numbers.


static func play_fight(c: CombatState) -> void:
	c.start()
	var guard := 0
	while c.phase == CombatState.Phase.PLAYER_TURN and guard < 600:
		guard += 1
		var act := sure_act(c)
		if act >= 0:
			c.reach(act)
		if c.can_call_light():
			var coming := 0
			for u in c.living_party():
				coming += incoming(c, u)
			if coming >= 9:
				c.call_light()
		var best := -1
		var best_score := 0.0
		for i in c.hand.size():
			if c.can_play(i):
				var s := score(c, c.hand[i])
				if s > best_score:
					best_score = s
					best = i
		if best == -1:
			c.end_turn()
		else:
			c.play_card(best, pick_ally(c, c.hand[best]))


## The act to reach this foe with, once the clues and wrong tries leave only one, or -1. It looks only at what
## a player can see, and works it out as they would: which people fit every clue so far?
static func sure_act(c: CombatState) -> int:
	if c.why_cant_reach() != "":
		return -1
	var fits := suspects(c.foe["id"], c.clues.map(func(clue): return clue["line"])).map(func(p): return p["act"])
	var left := c.reach_options().filter(func(o): return not o["tried"] and o["act"] in fits)
	return left[0]["index"] if left.size() == 1 else -1


## The people this foe could be, going by the lines seen.
static func suspects(foe_id: String, lines: Array) -> Array:
	var people := PeopleLibrary.people(foe_id)
	var details: Array = PeopleLibrary.FOES[foe_id]["details"]
	return range(people.size()).filter(func(who): return range(details.size()).all(func(d):
		var others: Array = details[d]["lines"][1 - PeopleLibrary.ANSWERS[who][d]]
		return not lines.any(func(line): return line in others))).map(func(who): return people[who])


static func pick_ally(c: CombatState, card: CardDef) -> String:
	if card.effects[0]["type"] == "heal":
		return c.most_hurt().id
	var t := c.threatened_member()
	return (t if t != null else c.most_hurt()).id


## Damage `u` would take from the coming move after Block.
static func incoming(c: CombatState, u: Unit) -> int:
	if u == null or not u.is_alive():
		return 0
	var act := c.intent_attack()
	if act.is_empty() or (act["target"] == "single" and c.threatened_member() != u):
		return 0
	return maxi(c.intent_damage(u) - u.block, 0)


static func score(c: CombatState, card: CardDef) -> float:
	var s := 0.0
	var owner := c.get_member(card.owner_id)
	for e in card.effects:
		if e.get("relay", false) and not c.relay_ready(card):
			continue
		var n := float(e.get("amount", 0))
		match e["type"]:
			"damage": s += _hit(c, owner, n) * int(e.get("times", 1))
			"damage_from_block": s += _hit(c, owner, owner.block)
			"damage_from_burn": s += _hit(c, owner, c.enemy.burn + n)
			"damage_chorus": s += _hit(c, owner, n * _singers(c, owner))
			"damage_from_riposte": s += _hit(c, owner, owner.riposte + n)
			"damage_from_discard": s += _hit(c, owner, c.discard_pile.size() + n)
			"companion_strike": s += (owner.companion + n) * int(e.get("times", 1)) * (1.5 if c.enemy.exposed > 0 else 1.0)
			"companion": s += n * 4.0
			"riposte":
				var act := c.intent_attack()
				if not act.is_empty() and (act["target"] == "all" or c.threatened_member() == owner or owner.taunting or card.effects[0]["type"] == "taunt"):
					s += n * int(act.get("times", 1))
			"unearth": s += mini(int(n), c.discard_pile.size()) * 3.0
			"block_chorus":
				for u in c.living_party():
					s += minf(n * _singers(c, owner), incoming(c, u)) * 1.15
			"block":
				match e.get("target", "self"):
					"all":
						for u in c.living_party():
							s += minf(n, incoming(c, u)) * 1.15
					"ally": s += minf(n, incoming(c, c.get_member(pick_ally(c, card)))) * 1.15
					_: s += minf(n, incoming(c, owner)) * 1.15
			"heal":
				var units := c.living_party() if e["target"] == "all" else ([c.most_hurt()] as Array[Unit])
				for u in units:
					s += minf(n, u.max_hp - u.hp) * 0.9
			"strength": s += n * (9.0 if e.get("target") == "all" else 6.0)
			"draw": s += n * 3.0
			"energy": s += n * 6.0
			"expose": s += 5.0 * n if c.enemy.exposed == 0 else 2.0
			"weaken": s += 5.0 * n if c.enemy.weakened == 0 else 1.0
			"burn": s += n * 1.8
			"revive": s += 30.0
			"lose_hp": s -= n
			"taunt":
				var t := c.threatened_member()
				if t != null and t != owner and owner.hp > c.intent_damage(owner):
					s += 5.0 if t.hp > incoming(c, t) else 14.0
	return s / (card.cost + 0.5)


static func _singers(c: CombatState, owner: Unit) -> int:
	return c.chorus() + int(not c.singers.has(owner.id))


static func _hit(c: CombatState, owner: Unit, n: float) -> float:
	var dmg := float(owner.attack_value(int(n), c.enemy)) if owner else n
	return dmg + (12.0 if dmg >= c.enemy.hp + c.enemy.block else 0.0)


## Plays a whole campaign. `bind_all` picks which way every spirit goes, `keep_odile` whether she
## stays in the party for act 3. `wanderers` is "none" to turn everyone away, "mixed" to take them
## along and fight with about half, or a hero's id to meet that one first and always use them.
## `gifts` are taken at the gate. "reachable" counts the fights with somebody to find out about, and "reached"
## those where it reached them.
## Returns {"won", "act", "foe", "ending", "deck", "turns", "fights", "reachable", "reached", "scenes"}.
static func play_run(seed_value: int, bind_all: bool, keep_odile := true, wanderers := "mixed", gifts := []) -> Dictionary:
	var run := RunState.new_run(seed_value)
	for id in gifts:
		answer(run, run.apply_gift(id))
	var reachable := 0
	var reached := 0
	var scenes := 0
	var fight_seed := seed_value * 100
	var turns := 0
	var fights := 0
	if PartyLibrary.WANDERERS.has(wanderers):
		run.met = PartyLibrary.WANDERERS.filter(func(id): return id != wanderers)
	while true:
		var lanes := run.open_lanes()
		var room := run.enter(best_lane(run, lanes))
		match room["type"]:
			"fight", "elite", "boss":
				fight_seed += 1
				fights += 1
				var c := run.make_combat(room["id"], fight_seed)
				play_fight(c)
				turns += c.turn
				reachable += int(not c.reach_options().is_empty())
				reached += int(c.reached)
				if room["id"] == "queen" and c.phase == CombatState.Phase.WON:
					run.traitor_turns()
					room = {"type": "boss", "id": "odile"}
					fights += 1
					c = run.make_combat("odile", fight_seed + 50)
					play_fight(c)
					turns += c.turn
				var result := {"won": c.phase == CombatState.Phase.WON, "act": run.act, "foe": room["id"],
					"ending": run.ending(), "deck": run.deck.size(), "turns": turns, "fights": fights,
					"reachable": reachable, "reached": reached, "scenes": scenes}
				if not result["won"] or room["id"] == "odile":
					return result
				run.finish_fight(c, room["type"])
				if run.finds_item(room["type"]) and not run.item_choices().is_empty():
					run.gain_item(run.item_choices()[0])
				if bind_all:
					var echoes := []
					for id in FoeLibrary.FOES[room["id"]]["echoes"]:
						echoes.append({"id": id, "up": false})
					run.bind_spirit(room["id"], best_card(echoes)["id"], room.get("who", ""), c.reached)
				else:
					run.release_spirit(room["id"], room.get("who", ""), c.reached)
					take_card(run, run.card_choices())
				if room["type"] != "fight":
					run.learn_trait(run.trait_choices()[0])
				if room["type"] == "boss":
					run.next_act()
					if run.act == 1:
						var newcomer: String = run.recruits_available()[seed_value % 2]
						run.recruit(newcomer)
						if run.member(newcomer).is_empty() and wanderers == "mixed" and seed_value % 4 < 2:
							swap_in(run, newcomer, seed_value)
					elif not keep_odile:
						run.leave_traitor()
			"rest":
				if hurt_fraction(run) > 0.3:
					run.rest()
				else:
					upgrade_something(run)
			"shop":
				if run.silver >= RunState.PRICE_ITEM and not run.item_choices().is_empty():
					run.silver -= RunState.PRICE_ITEM
					run.gain_item(run.item_choices()[0])
				for item in run.make_shop():
					if run.silver >= item["price"]:
						run.silver -= item["price"]
						run.add_card(item["id"], item["up"])
			"event":
				choose(run, room["id"], Story.EVENTS[room["id"]]["options"])
		var who := run.meeting_due()
		if who != "" and wanderers != "none":
			run.recruit_wanderer(who)
			if run.member(who).is_empty() and (wanderers == who or seed_value % 2 == 0):
				swap_in(run, who, seed_value)
		if who == "":
			var scene := Storyteller.next_scene(run)
			scenes += int(not scene.is_empty())
			if scene.has("options"):
				choose(run, scene["id"], scene["options"], bind_all)
			else:
				answer(run, run.apply_ops(scene.get("ops", [])))
	return {}


## Picks the first option it can pay for, or the last one if it means to `keep` what it has bound.
static func choose(run: RunState, id: String, options: Array, keep := false) -> void:
	var open := options.filter(func(o): return run.silver >= o.get("needs_silver", 0))
	var pick: Dictionary = open[-1 if keep else 0]
	run.choices[id] = options.find(pick)
	answer(run, run.apply_ops(pick["ops"]))


## Makes the choices that RunState.apply_ops() leaves to the player.
static func answer(run: RunState, screens: Array) -> void:
	for screen in screens:
		match screen:
			"pick_upgrade": upgrade_something(run)
			"pick_remove": run.remove_card(0)
			"rare_reward": take_card(run, run.card_choices(true))
			"trait": run.learn_trait(run.trait_choices()[0])
			"pick_copy": run.copy_card(run.copyable()[0])
			"pick_item": run.gain_item(run.item_choices()[0])
			"pick_trade": run.trade_card(run.tradable()[0])
			_: push_error("Unknown screen: %s" % screen)


## Puts someone from camp in the party, in place of anyone but Hazel.
static func swap_in(run: RunState, id: String, seed_value: int) -> void:
	var others := run.member_ids().filter(func(m): return m != RunState.TRAITOR)
	run.swap(others[seed_value % others.size()], id)


static func best_lane(run: RunState, lanes: Array) -> int:
	var best: int = lanes[0]
	var best_score := -1
	for l in lanes:
		var type: String = run.map[run.column + 1][l]["type"]
		var s: int = {"boss": 9, "event": 5, "rest": 6 if hurt_fraction(run) > 0.3 else 3, "fight": 4,
			"shop": 5 if run.silver >= 90 else 1, "elite": 5 if hurt_fraction(run) < 0.2 else 0}[type]
		if s > best_score:
			best_score = s
			best = l
	return best


static func hurt_fraction(run: RunState) -> float:
	var hp := 0.0
	var top := 0.0
	for m in run.members:
		hp += m["hp"]
		top += m["max_hp"]
	return 1.0 - hp / top


static func take_card(run: RunState, choices: Array) -> void:
	var best := best_card(choices)
	run.add_card(best["id"], best["up"])


static func best_card(choices: Array) -> Dictionary:
	# Prefers damage and Block over cards it is too simple to use well.
	var best: Dictionary = choices[0]
	var best_value := -1.0
	for c in choices:
		var value := 0.0
		var card := CardLibrary.make(c["id"], c["up"])
		for e in card.effects:
			if not e.get("relay", false):
				var n := float(e.get("amount", 5))
				match e["type"]:
					"damage_chorus", "block_chorus": value += n * 3.0
					"damage_from_riposte", "damage_from_discard": value += n + 5.0
					"companion_strike": value += (n + 3.0) * int(e.get("times", 1))
					"companion", "unearth": value += n * 4.0
					"riposte": value += n
					"damage": value += n * int(e.get("times", 1))
					"block", "heal": value += n * (2.0 if e.get("target") == "all" else 1.0)
					"burn": value += n * 1.8
					"draw", "energy", "expose", "weaken": value += n * 3.0
					"strength": value += n * 6.0
		value /= card.cost + 0.5
		if value > best_value:
			best_value = value
			best = c
	return best


static func upgrade_something(run: RunState) -> void:
	var options := run.upgradable()
	if not options.is_empty():
		run.upgrade_card(options[run.rng.randi_range(0, options.size() - 1)])
