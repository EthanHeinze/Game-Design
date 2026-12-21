class_name CombatState
extends RefCounted
## Pure combat rules for one encounter. No nodes, no UI: the UI listens to
## `changed` / `log_added` / `combat_ended` and calls play_card() / end_turn().

signal changed
signal log_added(text: String)
signal combat_ended(won: bool)

enum Phase { PLAYER_TURN, ENEMY_TURN, WON, LOST }

const MAX_ENERGY := 3
const HAND_SIZE := 5
const MAX_HAND := 10

var party: Array[Unit] = []
var enemy: Unit
var enemy_pattern: Array = []
var intent_index: int = 0
var intent_target_id: String = ""

var draw_pile: Array[CardDef] = []
var hand: Array[CardDef] = []
var discard_pile: Array[CardDef] = []

var energy: int = 0
var turn: int = 0
var phase: Phase = Phase.PLAYER_TURN
var rng := RandomNumberGenerator.new()


func setup(p_party: Array[Unit], deck: Array[CardDef], p_enemy: Unit, pattern: Array, seed_value: int = -1) -> void:
	party = p_party
	enemy = p_enemy
	enemy_pattern = pattern
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	draw_pile = deck.duplicate()
	_shuffle(draw_pile)
	hand.clear()
	discard_pile.clear()
	intent_index = 0
	turn = 0


func start() -> void:
	_log("A %s blocks the path." % enemy.display_name)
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


func current_intent() -> Dictionary:
	return enemy_pattern[intent_index]


## Who a single-target attack would hit right now (taunt overrides the roll).
func threatened_member() -> Unit:
	var intent := current_intent()
	if intent.get("type") != "attack" or intent.get("target") != "single":
		return null
	for u in party:
		if u.is_alive() and u.taunting:
			return u
	var t := get_member(intent_target_id)
	if t != null and t.is_alive():
		return t
	return null


func intent_damage() -> int:
	var intent := current_intent()
	if intent.get("type") != "attack":
		return 0
	return int(intent.get("amount", 0)) + enemy.strength


## Returns "" if playable, otherwise the reason.
func why_unplayable(hand_index: int) -> String:
	if phase != Phase.PLAYER_TURN:
		return "Not your turn"
	if hand_index < 0 or hand_index >= hand.size():
		return "No such card"
	var card := hand[hand_index]
	var owner := get_member(card.owner_id)
	if owner == null or not owner.is_alive():
		return "%s is down" % (owner.display_name if owner else card.owner_id)
	if card.cost > energy:
		return "Not enough energy"
	return ""


func can_play(hand_index: int) -> bool:
	return why_unplayable(hand_index) == ""


# ---------------------------------------------------------------- actions

func play_card(hand_index: int) -> bool:
	if not can_play(hand_index):
		return false
	var card: CardDef = hand[hand_index]
	hand.remove_at(hand_index)
	energy -= card.cost
	_log("%s plays %s." % [get_member(card.owner_id).display_name, card.name])
	for effect in card.effects:
		_apply_effect(card, effect)
		if _check_end():
			break
	discard_pile.append(card)
	changed.emit()
	return true


func end_turn() -> void:
	if phase != Phase.PLAYER_TURN:
		return
	discard_pile.append_array(hand)
	hand.clear()
	phase = Phase.ENEMY_TURN
	_enemy_act()
	for u in party:
		u.taunting = false
	if _check_end():
		changed.emit()
		return
	intent_index = (intent_index + 1) % enemy_pattern.size()
	_reveal_intent()
	_start_player_turn()


# ---------------------------------------------------------------- internals

func _start_player_turn() -> void:
	turn += 1
	phase = Phase.PLAYER_TURN
	energy = MAX_ENERGY
	# DESIGN GUESS: block fully expires at the start of your turn (no carry-over).
	for u in party:
		u.block = 0
	_draw(HAND_SIZE)
	changed.emit()


func _reveal_intent() -> void:
	var intent := current_intent()
	intent_target_id = ""
	if intent.get("type") == "attack" and intent.get("target") == "single":
		var alive := living_party()
		if not alive.is_empty():
			intent_target_id = alive[rng.randi_range(0, alive.size() - 1)].id


func _enemy_act() -> void:
	var intent := current_intent()
	match intent.get("type"):
		"attack":
			var dmg := intent_damage()
			if intent.get("target") == "all":
				_log("%s uses %s on the whole party." % [enemy.display_name, intent["name"]])
				for u in living_party():
					_hit(u, dmg)
			else:
				var target := threatened_member()
				if target == null:
					var alive := living_party()
					if alive.is_empty():
						return
					target = alive[rng.randi_range(0, alive.size() - 1)]
				_log("%s uses %s on %s." % [enemy.display_name, intent["name"], target.display_name])
				_hit(target, dmg)
		"buff":
			enemy.strength += int(intent.get("amount", 0))
			_log("%s uses %s. Its attacks now deal +%d." % [enemy.display_name, intent["name"], enemy.strength])


func _hit(u: Unit, dmg: int) -> void:
	var lost := u.take_damage(dmg)
	_log("  %s takes %d (%d blocked)." % [u.display_name, lost, dmg - lost])
	if not u.is_alive():
		_log("  %s is down! Their cards can't be played." % u.display_name)


func _apply_effect(card: CardDef, effect: Dictionary) -> void:
	var owner := get_member(card.owner_id)
	var amount := int(effect.get("amount", 0))
	match effect.get("type"):
		"damage":
			var dmg := amount + owner.strength
			var lost := enemy.take_damage(dmg)
			_log("  %s takes %d." % [enemy.display_name, lost])
		"block":
			match effect.get("target", "self"):
				"self":
					owner.gain_block(amount)
				"all":
					for u in living_party():
						u.gain_block(amount)
				"threatened":
					var t := threatened_member()
					if t != null:
						t.gain_block(amount)
					else:
						# No single target telegraphed: spread a smaller amount.
						for u in living_party():
							u.gain_block(int(ceil(amount / 2.0)))
		"heal":
			var target: Unit = null
			for u in living_party():
				if target == null or (u.max_hp - u.hp) > (target.max_hp - target.hp):
					target = u
			if target != null:
				var gained := target.heal(amount)
				_log("  %s heals %d." % [target.display_name, gained])
		"draw":
			_draw(amount)
		"taunt":
			for u in party:
				u.taunting = false
			owner.taunting = true
		_:
			push_warning("Unknown effect type: %s" % effect.get("type"))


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
			_log("Discard pile reshuffled into draw pile.")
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
	if not enemy.is_alive():
		phase = Phase.WON
		_log("Victory! The %s falls." % enemy.display_name)
		combat_ended.emit(true)
		return true
	if living_party().is_empty():
		phase = Phase.LOST
		_log("Defeat. The whole party is down.")
		combat_ended.emit(false)
		return true
	return false


func _log(text: String) -> void:
	log_added.emit(text)
