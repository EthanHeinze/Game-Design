class_name CombatState
extends RefCounted
## Pure combat rules for one encounter. No nodes, no UI: the UI listens to
## `changed` / `log_added` / `combat_ended` and calls play_card() / end_turn().

signal changed
signal log_added(text: String)
signal combat_ended(won: bool)
## Each thing that happens, in order, so the screen can act it out. `event` has a "type" (see
## BattleAnimator) and "units": how everyone stood right after it, by id.
signal happened(event: Dictionary)

enum Phase { PLAYER_TURN, ENEMY_TURN, WON, LOST }

const MAX_ENERGY := 3
const HAND_SIZE := 5
const MAX_HAND := 10
## With somebody down, every turn starts with a card that can be played, unless this many Forgotten are in
## the hand. GUESS: three of the five cards drawn.
const FORGOTTEN_LIMIT := 3
## What it takes to reach somebody, and what it does to them. GUESS: both.
const REACH_COST := 1
const REACH_WEAKEN := 2
## What a foe who has been reached does with the move they were about to make.
const STILL := {"name": "Standing Still", "acts": []}

var party: Array[Unit] = []
var enemy: Unit
var foe: Dictionary = {}
var enemy_pattern: Array = []
var second_phase := false
var intent_index: int = 0
var intent_target_id: String = ""

var draw_pile: Array[CardDef] = []
var hand: Array[CardDef] = []
var discard_pile: Array[CardDef] = []

var energy: int = 0
var turn: int = 0
var phase: Phase = Phase.PLAYER_TURN
## Owner of the last card played this turn; drives Relay.
var last_owner_id: String = ""
var attacked_this_turn := false
## Members who have played a card this turn; drives Chorus.
var singers := {}
## Cards each member has played this fight, and what items have already done this turn or fight.
var played := {}
var used_this_turn := {}
var used_this_fight := {}
## What the princess does when she is asked, and whether she has been. See Princess.
var light: Array = []
var light_stage := 0
var light_used := false
## Who the foe used to be, an entry from PeopleLibrary, or {} if there is nobody to find out about.
var person := {}
## Whether the player has reached them, by doing the right thing for who they are.
var reached := false
## How the foe felt when the fight started: "" or a key of FoeLibrary.MOODS.
var mood := ""
## What the party has noticed so far: {"line", "by": the hero who saw it, or ""}.
var clues: Array = []
## How many clues are seen as the fight starts.
var first_clues := 1
## Clues still to come, {"eye", "line"}, the next one first.
var _unseen: Array = []
## This fight's order of the four things to try, as places in PeopleLibrary.people(), and those that were wrong.
var _acts: Array = []
var _wrong: Array = []
var _tried_this_turn := false
## True once they are reached, until the move they would have made has passed.
var _still := false
var rng := RandomNumberGenerator.new()
## Which of the card's effects is happening now, or -1. Only the previews look at it.
var _doing := -1


## `p_foe` is an entry from FoeLibrary, `p_person` one from PeopleLibrary, and `p_mood` a key of FoeLibrary.MOODS.
func setup(p_party: Array[Unit], deck: Array[CardDef], p_foe: Dictionary, seed_value: int = -1, p_person := {}, p_mood := "") -> void:
	party = p_party
	foe = p_foe
	enemy = Unit.new(foe["id"], foe["name"], foe["hp"])
	enemy_pattern = foe["pattern"]
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	draw_pile = deck.duplicate()
	_shuffle(draw_pile)
	_set_mood(p_mood)
	_set_person(p_person)


func start() -> void:
	_log(foe["intro"])
	_reveal_intent()
	_start_player_turn()


# ---------------------------------------------------------------- queries

func get_member(id: String) -> Unit:
	for u in party:
		if u.id == id:
			return u
	return null


func living_party() -> Array[Unit]:
	var out: Array[Unit] = []
	for u in party:
		if u.is_alive():
			out.append(u)
	return out


func most_hurt() -> Unit:
	var target: Unit = null
	for u in living_party():
		if target == null or (u.max_hp - u.hp) > (target.max_hp - target.hp):
			target = u
	return target


func current_intent() -> Dictionary:
	return STILL if _still else enemy_pattern[intent_index]


## The attack inside the current intent, or {} if it has none.
func intent_attack() -> Dictionary:
	for act in current_intent()["acts"]:
		if act["type"] == "attack":
			return act
	return {}


func _intent_is_aimed() -> bool:
	for act in current_intent()["acts"]:
		if act.get("target") == "single":
			return true
	return false


## Who a single-target move would hit right now (taunt overrides the roll).
func threatened_member() -> Unit:
	if not _intent_is_aimed():
		return null
	for u in party:
		if u.is_alive() and u.taunting:
			return u
	var t := get_member(intent_target_id)
	if t != null and t.is_alive():
		return t
	return null


## Total damage the current intent would do to `target`, before Block.
func intent_damage(target: Unit) -> int:
	var then := target.copy() # some moves leave them Exposed first, and then hit
	for act in current_intent()["acts"]:
		if act["type"] == "expose":
			then.exposed += int(act["amount"])
		elif act["type"] == "attack":
			return enemy.attack_value(act["amount"], then) * int(act.get("times", 1))
	return 0


func relay_ready(card: CardDef) -> bool:
	return last_owner_id != "" and last_owner_id != card.owner_id


## Returns "" if playable, otherwise the reason.
func why_unplayable(hand_index: int) -> String:
	if phase != Phase.PLAYER_TURN:
		return "Not your turn"
	if hand_index < 0 or hand_index >= hand.size():
		return "No such card"
	var card := hand[hand_index]
	if card.owner_id == "curse":
		return "This card can't be played"
	if not card.owner_id in ["echo", "lesson"]:
		var owner := get_member(card.owner_id)
		if owner == null or not owner.is_alive():
			return "%s is down" % (owner.display_name if owner else card.owner_id)
	for e in card.effects:
		if e["type"] == "revive" and living_party().size() == party.size():
			return "Nobody is down"
	if card.cost > energy:
		return "Not enough energy"
	return ""


func can_play(hand_index: int) -> bool:
	return why_unplayable(hand_index) == ""


# ---------------------------------------------------------------- actions

## `target_id` is the chosen ally for cards that need one. Left empty, the card
## goes to whoever is threatened, or failing that whoever is most hurt.
func play_card(hand_index: int, target_id: String = "") -> bool:
	if not can_play(hand_index):
		return false
	var card: CardDef = hand[hand_index]
	var ally := get_member(target_id)
	if ally == null or not ally.is_alive():
		ally = threatened_member()
	if ally == null:
		ally = most_hurt()
	var relay := relay_ready(card)
	hand.remove_at(hand_index)
	energy -= card.cost
	_log("%s: %s." % [_source_name(card), card.name])
	_tell("card", {"card": card})
	var owner := get_member(card.owner_id) # null for echoes and lessons
	if owner != null:
		singers[owner.id] = true
	for i in card.effects.size():
		if card.effects[i].get("relay", false) and not relay:
			continue
		_doing = i
		_apply_effect(owner, card.effects[i], ally)
		if _check_end():
			break
	_doing = -1
	if owner != null and phase == Phase.PLAYER_TURN:
		_look_closely(owner.id) # once the card is done, so that the blows still follow it on the screen
	last_owner_id = card.owner_id
	if not card.fades:
		discard_pile.append(card)
	if owner != null:
		_card_items(owner, relay and card.has_relay())
	changed.emit()
	return true


func can_call_light() -> bool:
	return phase == Phase.PLAYER_TURN and not light_used and not light.is_empty()


## Asks the princess for help, once a fight.
func call_light() -> bool:
	if not can_call_light():
		return false
	light_used = true
	_log("The princess shines.")
	_tell("light")
	for effect in light:
		_apply_effect(null, effect, null)
	changed.emit()
	return true


# ---------------------------------------------------------------- who they were

## The four things to try, in this fight's order, as {"index", "act", "tried"}. "tried" ones were wrong.
## [] if this foe can't be reached.
func reach_options() -> Array:
	var people := PeopleLibrary.people(foe["id"])
	return range(_acts.size()).map(func(i): return {"index": i, "act": people[_acts[i]]["act"], "tried": i in _wrong})


## "" if the player can try to reach them now, otherwise the reason.
func why_cant_reach() -> String:
	if _acts.is_empty():
		return "Nobody to reach"
	if reached:
		return "You have reached them"
	if phase != Phase.PLAYER_TURN:
		return "Not your turn"
	if _tried_this_turn:
		return "Only once a turn"
	if energy < REACH_COST:
		return "Not enough energy"
	return ""


## Tries one of reach_options(). Returns whether it was the right one.
func reach(index: int) -> bool:
	if why_cant_reach() != "" or index < 0 or index >= _acts.size() or index in _wrong:
		return false
	var act: Dictionary = PeopleLibrary.people(foe["id"])[_acts[index]]
	energy -= REACH_COST
	_tried_this_turn = true
	_log("%s." % act["act"])
	if act["id"] == person["id"]:
		reached = true
		_still = true
		enemy.weakened += REACH_WEAKEN
		_log("  %s" % act["woke"])
		_tell("reached", {"act": act["act"], "line": act["woke"]})
	else:
		_wrong.append(index)
		enemy.strength += 1
		_log("  That was not it. Its hits now deal %+d." % enemy.strength)
		_tell("not_reached", {"act": act["act"]})
	changed.emit()
	return reached


func _set_mood(id: String) -> void:
	mood = id
	var how: Dictionary = FoeLibrary.MOODS.get(id, {})
	enemy.max_hp = roundi(enemy.max_hp * how.get("hp", 1.0))
	enemy.hp = enemy.max_hp
	enemy.strength += how.get("strength", 0)
	enemy.block += roundi(enemy.max_hp * how.get("block", 0.0))
	if how.get("ahead", false):
		intent_index = rng.randi_range(1, enemy_pattern.size() - 1)


## Settles what will be seen and in what order, so that nothing about it is left to chance later on.
func _set_person(p: Dictionary) -> void:
	person = p
	if person.is_empty() or not PeopleLibrary.can_be_reached(foe["id"]):
		return
	var people := PeopleLibrary.people(foe["id"])
	var who := people.find_custom(func(other): return other["id"] == person["id"])
	if who < 0:
		return
	var details: Array = PeopleLibrary.FOES[foe["id"]]["details"]
	for i in details.size():
		var lines: Array = details[i]["lines"][PeopleLibrary.ANSWERS[who][i]]
		_unseen.append({"eye": details[i]["eye"], "line": lines[rng.randi_range(0, lines.size() - 1)]})
	_shuffle(_unseen)
	_acts = range(people.size())
	_shuffle(_acts)


## `by` is the hero who noticed it, or "" if it was there for anyone to see. There is nothing
## more to find out about somebody who has been reached.
func _notice(at: int, by := "") -> void:
	if reached or at >= _unseen.size():
		return
	var clue := {"line": _unseen.pop_at(at)["line"], "by": by}
	clues.append(clue)
	_log("  %s" % clue["line"])
	_tell("clue", clue.duplicate())


## Everybody notices one kind of thing sooner than the others do.
func _look_closely(id: String) -> void:
	for i in _unseen.size():
		if _unseen[i]["eye"] == PeopleLibrary.EYES.get(id, ""):
			_notice(i, id)
			return


# ---------------------------------------------------------------- previews
# These play it out on a copy, so everything that would count is counted: Strength, Exposed, Weakened,
# traits, items and all.

## What playing this card now would do to the enemy:
##   total  the damage, before the enemy's Block
##   kills  whether that finishes the fight
##   hits   for each of the card's effects, the damage of every blow, counting any Relay as if it were ready
func preview_card(hand_index: int) -> Dictionary:
	var real := _imagine_card(hand_index, false)
	var total := 0
	for blow in real:
		total += blow[1]
	var hits := []
	hits.resize(hand[hand_index].effects.size())
	var card := hand[hand_index]
	var shown := _imagine_card(hand_index, true) if card.has_relay() and not relay_ready(card) else real
	for blow in shown:
		if blow[0] >= 0:
			if hits[blow[0]] == null:
				hits[blow[0]] = []
			hits[blow[0]].append(blow[1])
	return {"total": total, "kills": total > 0 and total >= enemy.hp + enemy.block, "hits": hits}


## What a card would do for the ally `id`: the "hp", "block" and "strength" they gain, whether it "cures" them,
## and the HP they would still lose ("lost") of the damage aimed at them ("hit") if the turn ended after it.
func preview_ally(hand_index: int, id: String) -> Dictionary:
	var c := _copy()
	var before := get_member(id)
	c.play_card(hand_index, id)
	var after := c.get_member(id)
	var out := {"hp": after.hp - before.hp, "block": after.block - before.block, "strength": after.strength - before.strength,
		"cures": before.exposed + before.weakened > after.exposed + after.weakened, "hit": 0, "lost": 0}
	if c.phase == Phase.PLAYER_TURN:
		var coming: Dictionary = c.preview_turn()["party"][id]
		out["hit"] = coming["hit"]
		out["lost"] = coming["lost"]
	return out


## Every blow of a card, as [which effect it came from, damage].
func _imagine_card(hand_index: int, relayed: bool) -> Array:
	var c := _copy()
	c.energy = 99
	c.enemy.hp = 99999 # so that nothing is lost by hitting too hard
	if relayed:
		c.last_owner_id = "somebody else"
	var blows := []
	var watch := func(e):
		if e["type"] in ["strike", "bite"]:
			blows.append([c._doing, e["lost"] + e["blocked"]])
	c.happened.connect(watch)
	c.play_card(hand_index)
	c.happened.disconnect(watch) # it holds on to the copy, which would never be freed
	return blows


## What ending the turn now would do, as things stand:
##   party  by id, "hit" (all the damage aimed at them), "blocked" and "lost"
##   enemy  HP the enemy loses to Burn, bites and Counters
func preview_turn() -> Dictionary:
	var c := _copy()
	var out := {"party": {}, "enemy": 0}
	for u in party:
		out["party"][u.id] = {"hit": 0, "blocked": 0, "lost": 0}
	c.happened.connect(func(e):
		if e["type"] == "hit":
			var p: Dictionary = out["party"][e["target"]]
			p["hit"] += e["damage"]
			p["blocked"] += e["blocked"]
			p["lost"] += e["lost"]
		elif e["type"] in ["bite", "burned", "thorns", "strike"]:
			out["enemy"] += e["lost"])
	c.end_turn()
	return out


func _copy() -> CombatState:
	var c := CombatState.new()
	for u in party:
		c.party.append(u.copy())
	c.enemy = enemy.copy()
	for key in ["foe", "enemy_pattern", "second_phase", "intent_index", "intent_target_id", "energy", "turn", "phase",
			"last_owner_id", "attacked_this_turn", "light", "light_stage", "light_used", "person", "reached", "mood",
			"first_clues", "_tried_this_turn", "_still"]:
		c.set(key, get(key))
	for key in ["draw_pile", "hand", "discard_pile", "singers", "played", "used_this_turn", "used_this_fight",
			"clues", "_unseen", "_acts", "_wrong"]: # what the copy notices, the real fight has still to notice
		c.set(key, get(key).duplicate())
	c.rng.state = rng.state
	return c


func _card_items(owner: Unit, relayed: bool) -> void:
	played[owner.id] = played.get(owner.id, 0) + 1
	_use_items(owner, "card", used_this_turn)
	if relayed:
		_use_items(owner, "relay", used_this_turn)
	if played[owner.id] % 3 == 0:
		_use_items(owner, "third")


func end_turn() -> void:
	if phase != Phase.PLAYER_TURN:
		return
	discard_pile.append_array(hand)
	hand.clear()
	for u in living_party():
		if u.companion > 0:
			_bite(u, u.companion)
	if _check_end():
		changed.emit()
		return
	phase = Phase.ENEMY_TURN
	enemy.block = 0
	if enemy.burn > 0:
		var burned := enemy.lose_hp(enemy.burn)
		_log("  Burn deals %d." % burned)
		enemy.burn -= 1
		_tell("burned", {"lost": burned})
	if _check_end():
		changed.emit()
		return
	# Ailments already in play tick down once the enemy has acted; ones it
	# applies during this action keep their full length.
	var ticking := []
	for u in party + [enemy]:
		ticking.append([u, u.exposed > 0, u.weakened > 0])
	_enemy_act()
	for entry in ticking:
		entry[0].exposed -= int(entry[1])
		entry[0].weakened -= int(entry[2])
	for u in party:
		u.taunting = false
	if _check_end():
		changed.emit()
		return
	_still = false
	intent_index = (intent_index + 1) % enemy_pattern.size()
	_maybe_change_phase()
	_reveal_intent()
	_start_player_turn()


# ---------------------------------------------------------------- internals

func _start_player_turn() -> void:
	turn += 1
	phase = Phase.PLAYER_TURN
	energy = MAX_ENERGY
	last_owner_id = ""
	attacked_this_turn = false
	_tried_this_turn = false
	singers.clear()
	used_this_turn.clear()
	for u in party:
		u.block = 0
		u.riposte = 0
	for i in first_clues if turn == 1 else 1:
		_notice(0)
	_draw(HAND_SIZE)
	_start_of_turn_traits()
	_save_dead_hand()
	changed.emit()


## Cards of the fallen can fill the whole hand. Then one of them is changed for a card somebody still standing
## can play: from the draw pile, or the discard pile, or, if there is none left at all, one of their first
## cards, lent for this once.
func _save_dead_hand() -> void:
	var standing := living_party()
	if phase != Phase.PLAYER_TURN or standing.is_empty() or standing.size() == party.size() or hand.is_empty():
		return
	if range(hand.size()).any(can_play):
		return
	if hand.filter(func(card): return card.owner_id == "curse").size() >= FORGOTTEN_LIMIT:
		return
	var out := 0
	for i in hand.size():
		if hand[i].owner_id != "curse":
			out = i
			break
	var dead := hand[out]
	for pile in [draw_pile, discard_pile]:
		for i in range(pile.size() - 1, -1, -1): # the top of the pile first
			hand[out] = pile[i]
			if can_play(out):
				pile[i] = dead
				_log("  %s won't give up: %s." % [_source_name(hand[out]), hand[out].name])
				return
	for id in PartyLibrary.MEMBERS[standing[0].id]["cards"]:
		hand[out] = CardLibrary.make(id)
		hand[out].fades = true
		if can_play(out):
			discard_pile.append(dead)
			_log("  %s won't give up: %s." % [_source_name(hand[out]), hand[out].name])
			return
	hand[out] = dead


## Traits are the permanent upgrades party members earn. See PartyLibrary.
func _start_of_turn_traits() -> void:
	for u in living_party():
		if turn == 1:
			if "bulwark" in u.traits:
				u.gain_block(10)
			if "keen_edge" in u.traits:
				u.strength += 1
			if "clear_mind" in u.traits:
				_draw(2)
			if "warm_up" in u.traits:
				_draw(1)
			if "first_guard" in u.traits:
				u.gain_block(8)
			if "lean_and_hungry" in u.traits:
				u.companion += 2
			if "slow_match" in u.traits:
				enemy.burn += 4
			if "cruel_eye" in u.traits:
				enemy.exposed += 2
			if "spare_battery" in u.traits:
				energy += 1
			if "tempered_plate" in u.traits:
				for ally in living_party():
					ally.gain_block(4)
		if "morning_rite" in u.traits:
			most_hurt().heal(2)
		if "deep_roots" in u.traits:
			u.heal(2)
		if "footwork" in u.traits:
			u.riposte += 3
		if turn == 1:
			_use_items(u, "fight")
		_use_items(u, "turn")


## Sets off whatever `u` carries that answers to `when`. `used`, if given, allows each item once.
func _use_items(u: Unit, when: String, used = null) -> void:
	for id in u.items:
		var item: Dictionary = ItemLibrary.ITEMS[id]
		if item["when"] != when or not u.is_alive() or not enemy.is_alive() or (used != null and used.has(id)):
			continue
		if used != null:
			used[id] = true
		_log("  %s: %s." % [u.display_name, item["name"]])
		_tell("item", {"holder": u.id, "item": id})
		for effect in item["fx"]:
			_apply_effect(u, effect, u)
			if _check_end():
				return


func _maybe_change_phase() -> void:
	if second_phase or not foe.has("pattern_2") or enemy.hp * 2 > enemy.max_hp:
		return
	second_phase = true
	enemy_pattern = foe["pattern_2"]
	intent_index = 0
	_log(foe["phase_2_line"])
	_tell("rage")


func _reveal_intent() -> void:
	intent_target_id = ""
	if _intent_is_aimed():
		var alive := living_party()
		if not alive.is_empty():
			intent_target_id = alive[rng.randi_range(0, alive.size() - 1)].id


func _enemy_act() -> void:
	var intent := current_intent()
	var aimed := threatened_member()
	_log("%s does nothing." % enemy.display_name if _still else "%s uses %s." % [enemy.display_name, intent["name"]])
	_tell("intent", {"name": intent["name"], "attacks": not intent_attack().is_empty()})
	for act in intent["acts"]:
		var amount := int(act.get("amount", 0))
		var targets: Array[Unit] = living_party()
		if act.get("target") == "single":
			targets.clear()
			if aimed != null and aimed.is_alive():
				targets.append(aimed)
		match act["type"]:
			"attack":
				for i in int(act.get("times", 1)):
					for u in targets:
						if u.is_alive() and enemy.is_alive():
							_hit(u, enemy.attack_value(amount, u))
			"strength":
				enemy.strength += amount
				_log("  Its hits now deal +%d." % enemy.strength)
				_tell_effect("strength", [enemy], amount)
			"block":
				enemy.gain_block(amount)
				_log("  It gains %d Block." % amount)
				_tell_effect("block", [enemy], amount)
			"heal":
				var healed := enemy.heal(amount)
				_log("  It heals %d." % healed)
				_tell_effect("heal", [enemy], healed)
			"weaken":
				for u in targets:
					u.weakened += amount
				_tell_effect("weaken", targets, amount)
			"expose":
				for u in targets:
					u.exposed += amount
				_tell_effect("expose", targets, amount)
			"forget":
				for i in amount:
					draw_pile.insert(rng.randi_range(0, draw_pile.size()), CardLibrary.make("forgotten"))
				_log("  %d Forgotten slipped into your deck." % amount)
				_tell_effect("forget", living_party(), amount)


func _hit(u: Unit, dmg: int) -> void:
	var blocked := mini(u.block, dmg)
	var lost := u.take_damage(dmg)
	_log("  %s takes %d%s." % [u.display_name, lost, " (%d blocked)" % blocked if blocked > 0 else ""])
	_tell("hit", {"target": u.id, "damage": dmg, "lost": lost, "blocked": blocked})
	if "spiked_shield" in u.traits:
		_tell("thorns", {"lost": enemy.take_damage(4)})
	if u.riposte > 0:
		var back := enemy.take_damage(u.riposte)
		_log("  %s strikes back for %d." % [u.display_name, back])
		_tell("thorns", {"lost": back})
	if u.is_alive():
		if "good_girl" in u.traits:
			u.companion += 1
		if lost > 0:
			_use_items(u, "hurt")
			if u.hp * 2 < u.max_hp:
				_use_items(u, "low", used_this_fight)
	else:
		u.taunting = false
		_log("  %s is down! Their cards can't be played." % u.display_name)


## `owner` is whose card or item it is, or null for echoes, lessons and the princess.
func _apply_effect(owner: Unit, effect: Dictionary, ally: Unit) -> void:
	var amount := int(effect.get("amount", 0))
	var targets: Array[Unit] = []
	match effect.get("target", "self"):
		"all": targets = living_party()
		"ally": targets.append(ally)
		"lowest": targets.append(most_hurt())
		_:
			if owner != null:
				targets.append(owner)
	match effect["type"]:
		"damage":
			for i in int(effect.get("times", 1)):
				_strike(owner, amount)
		"damage_from_block":
			_strike(owner, owner.block)
		"damage_from_burn":
			_strike(owner, enemy.burn + amount)
		"damage_chorus":
			_strike(owner, amount * chorus())
		"damage_from_riposte":
			_strike(owner, owner.riposte + amount)
		"damage_from_discard":
			_strike(owner, discard_pile.size() + amount)
		"companion_strike":
			for i in int(effect.get("times", 1)):
				_bite(owner, owner.companion + amount)
		"companion": owner.companion += amount
		"riposte": owner.riposte += amount
		"unearth":
			amount = _unearth(amount + int(owner != null and "night_shift" in owner.traits))
		"block":
			for u in targets:
				u.gain_block(amount)
		"block_chorus":
			amount *= chorus()
			targets = living_party()
			for u in targets:
				u.gain_block(amount)
		"heal":
			if owner != null and "green_thumb" in owner.traits:
				amount += 2
			for u in targets:
				var healed := u.heal(amount)
				_log("  %s heals %d." % [u.display_name, healed])
				_tell_effect("heal", [u], healed)
		"strength":
			for u in targets:
				u.strength += amount
		"cleanse":
			for u in targets:
				u.exposed = 0
				u.weakened = 0
		"revive":
			for u in party:
				if not u.is_alive():
					u.hp = mini(amount, u.max_hp)
					_log("  %s is back on their feet." % u.display_name)
					targets.assign([u])
					break
		"lose_hp":
			# Paid in blood, but it can't down the person paying.
			owner.lose_hp(mini(amount, owner.hp - 1))
		"draw": _draw(amount)
		"energy": energy += amount
		"expose": enemy.exposed += amount
		"weaken": enemy.weakened += amount
		"burn": enemy.burn += amount
		"taunt":
			for u in party:
				u.taunting = u == owner
			targets.assign([owner])
		_:
			push_error("Unknown effect type: %s" % effect["type"])
	match effect["type"]:
		"damage", "damage_from_block", "damage_from_burn", "damage_chorus", "damage_from_riposte", \
		"damage_from_discard", "companion_strike", "heal": pass # told as they landed
		"block_chorus": _tell_effect("block", targets, amount)
		"expose", "weaken", "burn": _tell_effect(effect["type"], [enemy], amount)
		"draw", "energy": _tell_effect(effect["type"], [owner] if owner != null else [], amount)
		_: _tell_effect(effect["type"], targets, amount)


func _strike(owner: Unit, amount: int) -> void:
	if not enemy.is_alive():
		return
	var dmg := amount
	if owner != null:
		if "opening_cut" in owner.traits and not attacked_this_turn:
			dmg += 4
		dmg = owner.attack_value(dmg, enemy)
	elif enemy.exposed > 0:
		dmg = int(floor(dmg * 1.5))
	attacked_this_turn = true
	var blocked := mini(enemy.block, dmg)
	var lost := enemy.take_damage(dmg)
	_log("  %s takes %d." % [enemy.display_name, lost])
	_tell("strike", {"lost": lost, "blocked": blocked})


## How many members Chorus counts.
func chorus() -> int:
	var bonus := living_party().any(func(u): return "perfect_pitch" in u.traits)
	return singers.size() + int(bonus)


## The Keeper's badger. Exposed helps her; the Keeper's Strength doesn't.
func _bite(keeper: Unit, amount: int) -> void:
	if not enemy.is_alive():
		return
	var dmg := int(floor(amount * 1.5)) if enemy.exposed > 0 else amount
	attacked_this_turn = true
	var blocked := mini(enemy.block, dmg)
	var lost := enemy.take_damage(dmg)
	_log("  Biscuit bites for %d." % lost)
	_tell("bite", {"holder": keeper.id, "lost": lost, "blocked": blocked})


## Returns how many cards came back.
func _unearth(count: int) -> int:
	var back := 0
	for i in range(discard_pile.size() - 1, -1, -1):
		if back == count or hand.size() >= MAX_HAND:
			break
		if discard_pile[i].owner_id != "curse":
			hand.append(discard_pile.pop_at(i))
			back += 1
	return back


func _source_name(card: CardDef) -> String:
	var owner := get_member(card.owner_id)
	return owner.display_name if owner != null else card.owner_id.capitalize()


func _draw(count: int) -> void:
	for i in count:
		if hand.size() >= MAX_HAND:
			return
		if draw_pile.is_empty():
			if discard_pile.is_empty():
				return
			draw_pile = discard_pile.duplicate()
			discard_pile.clear()
			_shuffle(draw_pile)
		hand.append(draw_pile.pop_back())


func _shuffle(arr: Array) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp


func _check_end() -> bool:
	if phase == Phase.WON or phase == Phase.LOST:
		return true
	if living_party().is_empty():
		phase = Phase.LOST
		_log("The whole party is down.")
		combat_ended.emit(false)
		return true
	if not enemy.is_alive():
		phase = Phase.WON
		_log("%s falls still." % enemy.display_name)
		combat_ended.emit(true)
		return true
	return false


func _log(text: String) -> void:
	log_added.emit(text)


func _tell_effect(kind: String, targets: Array, amount: int) -> void:
	_tell("effect", {"kind": kind, "targets": targets.map(func(u): return u.id), "amount": amount})


func _tell(type: String, info := {}) -> void:
	if not happened.has_connections():
		return # nobody is watching, e.g. the balance sim
	var units := {enemy.id: enemy.copy()}
	for u in party:
		units[u.id] = u.copy()
	info["type"] = type
	info["units"] = units
	happened.emit(info)
