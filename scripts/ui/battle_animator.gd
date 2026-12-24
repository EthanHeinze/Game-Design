class_name BattleAnimator
extends Control
## Acts out what CombatState reports. The rules resolve instantly; this queues each `happened`
## event and plays them in order, handing out unit snapshots so the bars move when the hit lands.
## It never changes the rules, and the player can keep playing cards while it catches up.

## Show these units' numbers now.
signal units_changed(units: Dictionary)
## The foe has started this move.
signal foe_moving(move: String)
## `holder`'s item has just gone off.
signal item_used(holder: String, item: String)
## Everything queued before the matching sync() call has been shown.
signal synced(what: String)
## A clue has just been seen. It is written near the foe for `time` seconds.
signal clue_seen(clue: Dictionary, time: float)
## The foe has just been reached, or an act turned out to be wrong.
signal foe_reached
signal foe_not_reached
## `id` has just been hit, this hard, from 0 to 1. Below zero, they have been healed.
signal struck(id: String, weight: float)
signal drained

const FX_SIZE := 270.0
const FX_FRAME := 240
const FX_FPS := 36.0
## Every picture of a strip.
const ALL := Vector2i(0, 99)
## Where words are written beside the foe: how wide, how far left of its middle, and how far below its top their middle is.
const WORDS_WIDE := 218
const WORDS_AWAY := 206.0
const WORDS_DOWN := 112.0

## How each member attacks. "move" is dash, hop or cast (stays put and throws "bolt").
const HERO_STYLE := {
	"warden": {"move": "dash", "fx": ["impact"], "time": 0.27},
	"striker": {"move": "dash", "fx": ["slash", "slash_up"], "time": 0.21, "trail": true},
	"mender": {"move": "hop", "fx": ["impact_rune"], "time": 0.44},
	"hexer": {"move": "cast", "fx": ["fire"], "bolt": "bolt_fire"},
	"runesmith": {"move": "hop", "fx": ["impact_rune"], "time": 0.48, "heavy": true},
	"bard": {"move": "cast", "fx": ["sparkle", "impact_arcane"], "bolt": "bolt_light"},
	"duelist": {"move": "dash", "fx": ["slash_up", "slash"], "time": 0.19, "trail": true},
	"keeper": {"move": "cast", "fx": ["claw"]},
	"sexton": {"move": "dash", "fx": ["impact"], "time": 0.30, "heavy": true},
	"echo": {"move": "echo", "fx": ["impact_arcane"]},
	"lesson": {"move": "hop", "fx": ["impact_rune"], "time": 0.44}, # done by whoever is standing
}
## Same for foes. "debris" is what flies off them when they're hit.
const FOE_STYLE := {
	"scarecrow": {"move": "hop", "fx": "claw", "debris": "straw"}, # it only has the one leg,
	"hound": {"move": "dash", "fx": "claw"},
	"bellringer": {"move": "dash", "fx": "impact", "heavy": true},
	"colossus": {"move": "dash", "fx": "impact", "debris": "stone", "heavy": true},
	"ink_wraith": {"move": "cast", "fx": "ink", "bolt": "bolt_ink", "debris": "ink"},
	"paper_moth": {"move": "cast", "fx": "paper", "bolt": "bolt_paper", "debris": "paper"},
	"chained_tome": {"move": "dash", "fx": "claw", "debris": "paper"},
	"archivist": {"move": "dash", "fx": "slash_foe", "debris": "paper"},
	"court_knight": {"move": "dash", "fx": "slash_foe"},
	"mirror_jester": {"move": "cast", "fx": "impact", "bolt": "knife"},
	"executioner": {"move": "dash", "fx": "slash_foe", "heavy": true},
	"queen": {"move": "cast", "fx": "impact_arcane", "bolt": "bolt_arcane"},
	"odile": {"move": "cast", "fx": "impact_arcane", "bolt": "bolt_arcane", "debris": "paper"},
}
const EFFECT_FX := {
	"block": "shield", "heal": "heal", "strength": "buff", "taunt": "buff", "expose": "debuff",
	"weaken": "debuff", "forget": "debuff", "burn": "fire", "cleanse": "sparkle", "revive": "sparkle",
	"draw": "sparkle", "energy": "sparkle", "unearth": "sparkle", "riposte": "shield", "companion": "buff",
}

## What each effect strip sounds like. Debris is left out: it always comes with a hit.
const FX_SOUNDS := {
	"slash": "fx_slash", "slash_up": "fx_slash", "slash_foe": "fx_slash", "claw": "fx_claw",
	"impact": "fx_impact", "impact_rune": "fx_rune", "impact_arcane": "fx_arcane", "fire": "fx_fire",
	"ink": "fx_ink", "paper": "fx_paper", "shield": "fx_shield", "heal": "fx_heal", "buff": "fx_buff",
	"debuff": "fx_debuff", "sparkle": "fx_sparkle",
}

## The light each effect throws on whoever it lands on.
const FX_LIGHT := {
	"fire": Color(1.0, 0.55, 0.20), "impact_rune": Color(0.35, 0.95, 0.90), "impact_arcane": Color(0.80, 0.45, 1.0),
	"heal": Color(0.60, 1.0, 0.50), "buff": Color(1.0, 0.80, 0.35), "debuff": Color(0.60, 0.35, 0.85),
	"sparkle": Color(1.0, 0.95, 0.65), "shield": Color(0.55, 0.85, 1.0), "ink": Color(0.25, 0.30, 0.70),
}
## The paint each kind of blow leaves in the air.
const PAINT := {
	"slash": Color(1.0, 0.74, 0.28), "slash_up": Color(1.0, 0.74, 0.28), "slash_foe": Color(0.80, 0.50, 0.95), "claw": Color(1.0, 0.52, 0.40),
	"impact": Color(1.0, 0.58, 0.24), "impact_rune": Color(0.35, 0.88, 0.82), "impact_arcane": Color(0.78, 0.50, 1.0), "fire": Color(1.0, 0.50, 0.18),
	"sparkle": Color(1.0, 0.92, 0.60), "ink": Color(0.36, 0.38, 0.72), "paper": Color(0.98, 0.92, 0.78),
}
## What comes out of the Hollowed when they are hit: the violet light where a person used to be.
const HOLLOW := Color(0.76, 0.52, 1.0)
## A blow that takes this much HP is as heavy as they come.
const HEAVIEST := 20.0
## The light a caster stands in while a spell gathers.
const CAST_LIGHT := {
	"mender": Color(0.45, 1.0, 0.80), "hexer": Color(1.0, 0.55, 0.20), "runesmith": Color(0.35, 0.95, 0.90), "bard": Color(1.0, 0.90, 0.55),
	"queen": Color(0.75, 0.45, 1.0), "odile": Color(0.75, 0.45, 1.0), "ink_wraith": Color(0.40, 0.45, 0.95),
}

var heroes := {}
var foe: Actor
var foe_id := ""
var stage: Control
var princess: Actor

var _brush := Brushwork.new()

var _queue: Array[Dictionary] = []
var _playing := false
var _begun := false
var _attacker: Actor
var _style := {}
var _swing := 0
var _foe_down := false
var _foe_gone := false
## The last thing written beside the foe, and the light on a foe who has been reached.
var _words: Control
var _warmth: TextureRect


## `p_stage` is what shakes on heavy hits.
func setup(p_heroes: Dictionary, p_foe: Actor, p_foe_id: String, p_stage: Control) -> void:
	heroes = p_heroes
	foe = p_foe
	foe_id = p_foe_id
	stage = p_stage
	top_level = true
	z_index = 20
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_brush)


func push(event: Dictionary) -> void:
	_queue.append(event)
	if not _playing:
		_playing = true
		# Start once the rules have finished, so each blow can see what follows it.
		_run.call_deferred()


func sync(what: String) -> void:
	push({"type": "sync", "what": what})


func is_busy() -> bool:
	return _playing


func has_more() -> bool:
	return not _queue.is_empty()


func _run() -> void:
	if not _begun:
		_begun = true
		await _wait(0.4) # let everybody walk on
	while not _queue.is_empty():
		var e: Dictionary = _queue.pop_front()
		match e["type"]:
			"card": await _on_card(e)
			"light": await _on_light()
			"strike": await _on_strike(e)
			"intent": await _on_intent(e)
			"hit": await _on_hit(e)
			"thorns": await _on_thorns(e)
			"bite": await _on_bite(e)
			"item": await _on_item(e)
			"burned": await _on_burned(e)
			"effect": await _on_effect(e)
			"rage": await _on_rage(e)
			"clue": await _on_clue(e)
			"reached": await _on_reached(e)
			"not_reached": await _on_not_reached(e)
			"sync":
				await _send_home()
				if _foe_down and not _foe_gone:
					await _win()
				synced.emit(e["what"])
	_playing = false
	drained.emit()


func _land(e: Dictionary) -> void:
	_foe_down = not e["units"][foe_id].is_alive()
	units_changed.emit(e["units"])


## Real seconds for a beat of `t`; hurries when the player is playing faster than we can show.
func _beat(t: float) -> float:
	var waiting := 0
	for e in _queue:
		waiting += int(e["type"] == "card")
	return t / (1.0 + 0.6 * mini(waiting, 3)) / Settings.SPEEDS[Settings.speed]


func _wait(t: float) -> void:
	# A tween dies with this node, so leaving the screen never resumes a dead coroutine.
	var tw := create_tween()
	tw.tween_interval(_beat(t))
	await tw.finished


# ------------------------------------------------------------------ the party acts

func _on_card(e: Dictionary) -> void:
	await _send_home()
	var card: CardDef = e["card"]
	_swing = 0
	_style = HERO_STYLE[card.owner_id]
	var attacks := _next_is("strike", ["effect"])
	if card.owner_id == "echo":
		await _summon(card.foe)
		return
	if card.owner_id == "lesson":
		_attacker = heroes[heroes.keys().filter(func(id): return e["units"][id].is_alive())[0]]
	else:
		_attacker = heroes[card.owner_id]
	_attacker.z_index = 5
	if not attacks:
		_attacker.set_pose("cast")
		_attacker.stretch(Vector2(1.07, 0.90)) # down, and then up with the spell
		Sfx.play_varied("cast")
		await _wait(0.2)
		return
	_attacker.set_pose("windup")
	if CAST_LIGHT.has(card.owner_id):
		_attacker.lit_by(CAST_LIGHT[card.owner_id], 0.7, 0.6)
	Sfx.play_varied("cast" if _style["move"] == "cast" else "windup")
	# Lean away first, so the lunge has something to spring from.
	var ready_time := 0.2 if _style.get("heavy", false) else 0.13
	_attacker.travel(Vector2(-12, 0), _beat(ready_time))
	await _wait(ready_time)
	if _style["move"] == "cast":
		return
	Sfx.play_varied("hop" if _style["move"] == "hop" else "dash")
	var time: float = _beat(_style["time"])
	var spot := _spot_by_foe(_attacker)
	var tw: Tween
	if _style["move"] == "hop":
		tw = _attacker.jump(spot, time, 120.0)
	else:
		_attacker.puff(0.7)
		tw = _attacker.travel(spot, time)
	if _style.get("trail", false):
		for i in 3:
			_attacker.afterimage(self)
			await _wait(_style["time"] / 3.0)
	if tw.is_running():
		await tw.finished


## Bound spirits fight as a ghost of what they were.
func _summon(id: String) -> void:
	_attacker = Actor.new().setup(id, 4)
	add_child(_attacker)
	_attacker.face_other_way()
	_attacker.is_foe = false # it recoils and stands on our side now
	_attacker.global_position = foe.global_position + Vector2(-150, foe.size.y - _attacker.size.y)
	_attacker.set_pose("windup")
	Sfx.play("summon")
	_attacker.tint(Color(0.7, 1.1, 1.6, 0.0))
	var tw := _attacker.create_tween()
	tw.tween_method(func(a: float): _attacker.tint(Color(0.7, 1.1, 1.6, a)), 0.0, 0.8, _beat(0.22))
	await _wait(0.34)


func _spot_by_foe(a: Actor) -> Vector2:
	return Vector2(foe.global_position.x + 34 - a.size.x, foe.global_position.y + foe.size.y - a.size.y) - a.global_position


func _on_strike(e: Dictionary) -> void:
	if _attacker == null:
		return
	if _swing > 0:
		_attacker.set_pose("windup")
		await _wait(0.07)
	_attacker.set_pose("strike")
	if _style["move"] == "echo":
		_attacker.travel(Vector2(36, 0), _beat(0.06))
	elif _style.has("bolt"):
		await _throw(_style["bolt"], _attacker.body_center() + Vector2(50, 0), foe.body_center(), 0.17)
	var effects: Array = _style["fx"]
	var fx: String = effects[_swing % effects.size()]
	var at := foe.body_center() + Vector2(randf_range(-26, 14), randf_range(-26, 26))
	_burst(fx, at)
	_swing += 1
	_land(e)
	await _foe_takes(e["lost"], e["blocked"], fx, at)


## `fx` is what hit them, and `at` where.
func _foe_takes(lost: int, blocked: int, fx: String, at: Vector2) -> void:
	var weight := _weight(lost) if lost > 0 else 0.0
	var held := _held(weight) if lost > 0 else 0.0
	if blocked > 0:
		_stand_guard(foe, lost > 0, blocked)
	if lost == 0:
		_number("Blocked" if blocked > 0 else "0", foe, Kit.SKY, 32)
		if blocked > 0 and _attacker != null and _style.get("move", "") in ["dash", "hop"]:
			_attacker.recoil(16.0, 0.3, 0.0, false) # it throws them off
	else:
		foe.set_pose("hurt")
		foe.recoil(12.0 + 30.0 * weight, 0.30 + 0.16 * weight, held)
		if _attacker != null and _attacker != foe:
			_attacker.hold(held)
		_brush.hit(at, 1.0, weight, PAINT.get(fx, Kit.SUNNY), PAINT["paper"] if foe_id == "odile" else HOLLOW, foe.feet().y)
		if weight >= 0.5:
			Sfx.play_varied("fx_heavy")
			foe.puff(weight)
		_number("-%d" % lost, foe, Kit.SUNNY, 44 + roundi(30 * weight))
		if FOE_STYLE[foe_id].has("debris"):
			_burst(FOE_STYLE[foe_id]["debris"], foe.body_center() + Vector2(20, -10), false, false)
		struck.emit(foe_id, weight)
		_shake(9.0 * weight, 1.0, held)
	if _foe_down:
		# The last blow. The world holds its breath, until _win lets the colour back in.
		Sfx.play("fx_last")
		Place.drain(0.75, 0.08)
		_brush.ripple(at, Color(1.0, 0.95, 0.80), 1.5, 0.6)
	if held > 0.0:
		await _pause(held)
	await _wait(0.13 + 0.11 * weight)
	if not _foe_down:
		foe.set_pose("idle")


func _on_burned(e: Dictionary) -> void:
	_burst("fire", foe.body_center() + Vector2(-24, 20))
	_burst("fire", foe.body_center() + Vector2(28, 40))
	_land(e)
	_style = {}
	await _foe_takes(e["lost"], 0, "fire", foe.body_center() + Vector2(0, 30))
	await _wait(0.2)


func _on_thorns(e: Dictionary) -> void:
	_burst("impact_rune", foe.body_center() + Vector2(-60, 0))
	_number("-%d" % e["lost"], foe, Kit.SUNNY, 42)
	_land(e)
	await _wait(0.08)


## Biscuit goes in on her own; the Keeper only points.
func _on_bite(e: Dictionary) -> void:
	var keeper: Actor = heroes[e["holder"]]
	if _attacker != keeper:
		await _send_home()
	_style = HERO_STYLE["keeper"]
	_attacker = keeper
	keeper.set_pose("strike")
	keeper.travel(Vector2(18, 0), _beat(0.08))
	Sfx.play_varied("dash")
	await _wait(0.1)
	var at := foe.body_center() + Vector2(randf_range(-26, 14), randf_range(0, 40))
	_burst("claw", at)
	_land(e)
	await _foe_takes(e["lost"], e["blocked"], "claw", at)
	keeper.set_pose("windup")
	keeper.travel(Vector2.ZERO, _beat(0.08))
	await _wait(0.06)


func _on_item(e: Dictionary) -> void:
	var holder: Actor = heroes[e["holder"]]
	item_used.emit(e["holder"], e["item"])
	_number(ItemLibrary.ITEMS[e["item"]]["name"], holder, Kit.SUNNY, 24, 1.1, 72.0) # above "Incoming"
	Sfx.play_varied("fx_sparkle")
	if _attacker == null: # nobody is mid-swing, so any blow is the holder's own
		_attacker = holder
		_style = HERO_STYLE[e["holder"]]
		_swing = 0
	await _wait(0.12)


## The princess shines, and everyone near her is lit by it.
func _on_light() -> void:
	await _send_home()
	princess.set_pose("cast")
	princess.stretch(Vector2(0.88, 1.16))
	Sfx.play("release")
	_light_up(Color(1.0, 0.80, 0.40), princess.body_center())
	for i in 3:
		_burst("sparkle" if i > 0 else "buff", princess.body_center() + Vector2(randf_range(-40, 40), randf_range(-50, 20)), false, i == 0)
		await _wait(0.12)
	for id in heroes:
		_burst("sparkle", heroes[id].body_center(), false, false)
	await _wait(0.2)
	princess.set_pose("idle")


# ------------------------------------------------------------------ the foe acts

func _on_intent(e: Dictionary) -> void:
	await _send_home()
	_swing = 0
	_style = FOE_STYLE[foe_id]
	_attacker = foe
	if e["name"] == CombatState.STILL["name"]:
		foe_moving.emit(e["name"])
		await _wait(0.7) # long enough to see that nothing is coming
		return
	foe.z_index = 5
	foe.set_pose("windup")
	foe.shiver(_beat(0.3), 3.0 if _style.get("heavy", false) else 1.5)
	if CAST_LIGHT.has(foe_id):
		foe.lit_by(CAST_LIGHT[foe_id], 0.8, 0.8)
	Sfx.play_varied("foe_windup")
	foe_moving.emit(e["name"])
	await _wait(0.5 if e["attacks"] else 0.35)


func _on_hit(e: Dictionary) -> void:
	if _attacker != foe: # something of ours went off between two of its blows
		await _send_home()
		_attacker = foe
		foe.z_index = 5
	_style = FOE_STYLE[foe_id]
	# A blow against the whole party lands on everyone at once.
	var hits := [e]
	var seen := [e["target"]]
	while not _queue.is_empty() and _queue[0]["type"] == "hit" and not _queue[0]["target"] in seen:
		seen.append(_queue[0]["target"])
		hits.append(_queue.pop_front())
	if _swing > 0:
		foe.set_pose("windup")
		await _wait(0.1)
	var first: Actor = heroes[e["target"]]
	if _style["move"] in ["dash", "hop"]:
		# Reach the target, or the front of the group.
		var right := first
		for h in hits:
			if heroes[h["target"]].global_position.x > right.global_position.x:
				right = heroes[h["target"]]
		var spot := Vector2(right.global_position.x + right.size.x - 30, right.global_position.y + right.size.y - foe.size.y) - foe.global_position
		if foe.lunge().distance_to(spot) > 4:
			if _style["move"] == "hop":
				var home := foe.lunge()
				for i in 2:
					Sfx.play_varied("hop")
					if i == 1:
						foe.set_pose("strike")
					await foe.jump(home.lerp(spot, 0.45 if i == 0 else 1.0), _beat(0.26), 62.0 if i == 0 else 96.0).finished
			else:
				foe.set_pose("strike")
				Sfx.play_varied("dash")
				foe.puff(0.7)
				await foe.travel(spot, _beat(0.28)).finished
	foe.set_pose("strike")
	if _style.has("bolt"):
		var from := foe.body_center() + Vector2(-90, 0)
		for h in hits.slice(1):
			_throw(_style["bolt"], from, heroes[h["target"]].body_center(), 0.2)
		await _throw(_style["bolt"], from, first.body_center(), 0.2)
	_swing += 1
	_land(hits[-1])
	var worst := 0
	for h in hits:
		worst = maxi(worst, h["lost"])
	# Everybody in it is held for as long as the worst of it.
	var weight := _weight(worst) if worst > 0 else 0.0
	var held := _held(weight) if worst > 0 else 0.0
	for h in hits:
		_hero_takes(h, held)
	if worst > 0:
		foe.hold(held)
		_shake(11.0 * weight, -1.0, held)
		if weight >= 0.5:
			Sfx.play_varied("fx_heavy")
	elif _style["move"] in ["dash", "hop"]:
		foe.recoil(18.0, 0.3, 0.0, false) # nobody gave way
	if held > 0.0:
		await _pause(held)
	await _wait(0.20 + 0.14 * weight)
	for h in hits:
		var u: Unit = h["units"][h["target"]]
		if not u.is_alive():
			_falls(heroes[h["target"]])
		heroes[h["target"]].set_pose("idle" if u.is_alive() else "down")


func _hero_takes(h: Dictionary, held: float) -> void:
	var a: Actor = heroes[h["target"]]
	var at := a.body_center() + Vector2(randf_range(-8, 8), randf_range(-8, 8))
	_burst(_style["fx"], at, true)
	if h["blocked"] > 0:
		_stand_guard(a, h["lost"] > 0, h["blocked"])
	if h["lost"] == 0:
		_number("Blocked", a, Kit.SKY, 28)
		return
	var weight := _weight(h["lost"])
	Sfx.play_varied("hero_hurt")
	a.set_pose("hurt")
	a.recoil(10.0 + 18.0 * weight, 0.30 + 0.16 * weight, held)
	_brush.hit(at, -1.0, weight * 0.8, PAINT.get(_style["fx"], Kit.CORAL), Kit.CORAL, a.feet().y)
	_number("-%d" % h["lost"], a, Kit.CORAL, 42 + roundi(22 * weight))
	struck.emit(a.id, weight)


## One of ours goes down. The colour goes with them for a moment.
func _falls(a: Actor) -> void:
	Sfx.play("hero_down")
	Place.drain(0.65, 0.12)
	create_tween().tween_callback(func(): Place.refill(a.feet(), 1.1)).set_delay(0.55)


## Behind a shield: heels dug in if it holds, bits of it everywhere if it doesn't.
func _stand_guard(a: Actor, broken: bool, blocked: int) -> void:
	var weight := clampf(blocked / HEAVIEST, 0.2, 1.0)
	_burst("shield", a.body_center(), false, false, Vector2i(7, 17) if broken else Vector2i(4, 6))
	_brush.guard(_shield_spot(a), -1.0 if a.is_foe else 1.0, broken, weight)
	Sfx.play_varied("fx_break" if broken else "fx_blocked")
	if broken:
		return
	a.stretch(Vector2(1.10, 0.90))
	a.recoil(6.0 + 8.0 * weight, 0.32, 0.0, false)
	a.puff(0.4 + 0.5 * weight)


func _shield_spot(a: Actor) -> Vector2:
	return a.body_center() + Vector2(a.size.x * (-0.20 if a.is_foe else 0.36), 0)


## How heavy a blow is, from 0 to 1.
func _weight(lost: int) -> float:
	return clampf(lost / HEAVIEST + (0.25 if _style.get("heavy", false) else 0.0), 0.12, 1.0)


## How long everybody is held still in it. Light taps don't stop anything.
func _held(weight: float) -> float:
	return _beat(0.17 if _foe_down else 0.10 * smoothstep(0.12, 0.8, weight))


## Real seconds, for keeping step with something that has already been timed.
func _pause(seconds: float) -> void:
	var tw := create_tween()
	tw.tween_interval(seconds)
	await tw.finished


func _on_rage(e: Dictionary) -> void:
	await _send_home()
	_land(e)
	foe.set_pose("windup")
	foe.shiver(0.7, 4.0)
	Sfx.play("rage")
	_shake(6.0)
	for i in 3:
		_burst("impact_arcane", foe.body_center() + Vector2(randf_range(-80, 80), randf_range(-90, 60)))
		await _wait(0.2)
	foe.set_pose("idle")


# ------------------------------------------------------------------ who they were

## Something to notice about the foe. The blows go on while it is read.
func _on_clue(e: Dictionary) -> void:
	if _attacker == foe:
		await _send_home()
	var time: float = (1.8 + e["line"].length() * 0.022) / Settings.SPEEDS[Settings.speed]
	var v := _write(e["line"], Kit.CREAM, 18, time)
	if e["by"] != "":
		var row := Kit.hbox(6, true)
		row.add_child(ClueFace.new().setup(e["by"], 34))
		var who := Kit.painted(ClueFace.saw(e["by"]), 17, PartyLibrary.MEMBERS[e["by"]]["color"].lerp(Color.WHITE, 0.45))
		row.add_child(who)
		v.add_child(row)
		v.move_child(row, 0)
	Sfx.play("page")
	clue_seen.emit(e, time)
	# Two at once are read one after the other.
	await _wait(time if _next_is("clue", []) else 0.35)


## They come back to themselves. No blow and no flash: a warm light finds them, and stays.
func _on_reached(e: Dictionary) -> void:
	await _send_home()
	await _say_act(e["act"], false)
	foe.set_pose("idle")
	# Everything goes quiet, and then the colour comes back into the world from where they stand.
	Place.drain(0.9, _beat(0.35))
	await _wait(0.45)
	_warm()
	Sfx.play("fx_wake")
	Place.refill(foe.feet(), _beat(2.2))
	foe.light_climbs(Color(1.0, 0.82, 0.42), 0.6, 1.5)
	_flower_field()
	await _wait(0.45)
	_land(e)
	foe_reached.emit()
	_write(e["line"], Kit.SUNNY, 20, (2.6 + e["line"].length() * 0.026) / Settings.SPEEDS[Settings.speed])
	for i in 3:
		_burst("sparkle", foe.body_center() + Vector2([-50, 46, 0][i], [10, -30, -70][i]), false, i == 0)
		await _wait(0.3)
	await _wait(0.5)


## It doesn't know what that was for, and it hits a little harder.
func _on_not_reached(e: Dictionary) -> void:
	await _send_home()
	await _say_act(e["act"], true)
	foe.stretch(Vector2(1.05, 0.95))
	foe.shiver(_beat(0.3), 2.5)
	Sfx.play("card_cancel")
	await _wait(0.25)
	_land(e)
	foe_not_reached.emit()
	_burst("buff", foe.body_center() + Vector2(0, -6))
	_number("+1 Strength", foe, Kit.CORAL, 32, 1.2)
	await _wait(0.5)


## What the party does, written over the foe's head. If it was wrong, it is crossed out.
func _say_act(act: String, wrong: bool) -> void:
	hush()
	var l := Kit.painted(act, 21)
	add_child(l)
	l.reset_size()
	var middle := foe.global_position.x + foe.size.x / 2
	l.position = Vector2(clampf(middle - l.size.x / 2, 0.0, 1268.0 - l.size.x), foe.global_position.y - 2)
	Motion.enter(l, 0.0, Vector2(-26, 0))
	Sfx.play_varied("cast")
	await _wait(0.75)
	if wrong:
		var line := ColorRect.new()
		line.color = Color(Kit.DANGER.lightened(0.15))
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.position = Vector2(-6, l.size.y / 2)
		line.size = Vector2(0, 4)
		l.add_child(line)
		line.create_tween().tween_property(line, "size:x", l.size.x + 12, _beat(0.2)).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		await _wait(0.2)
	l.create_tween().tween_callback(_dismiss.bind(l, 0.3)).set_delay(_beat(0.9 if wrong else 0.35))


## Writes a few lines on the scenery beside the foe, for `time` seconds. They take the place of the last ones.
func _write(text: String, color: Color, font_size: int, time: float) -> VBoxContainer:
	hush()
	var v := Kit.vbox(0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Kit.outlined(Kit.prose(text, font_size, WORDS_WIDE, color, true), 7)
	v.add_child(l)
	add_child(v)
	v.z_index = 1
	v.position.x = foe.global_position.x + foe.size.x / 2 - WORDS_AWAY - WORDS_WIDE / 2.0
	var center := func(): v.position.y = foe.global_position.y + WORDS_DOWN - v.size.y / 2
	v.resized.connect(center) # lines are counted later
	center.call()
	Motion.enter(v, 0.0, Vector2(18, 0))
	v.create_tween().tween_callback(_dismiss.bind(v, 0.4)).set_delay(time)
	_words = v
	return v


## Takes away whatever is written beside the foe.
func hush() -> void:
	if is_instance_valid(_words):
		_dismiss(_words, 0.12)


func _dismiss(c: Control, time: float) -> void:
	if not c.has_meta("going"):
		c.set_meta("going", true)
		Motion.fade_out(c, time).finished.connect(c.queue_free)


## Marigolds come up around them, and then around everybody, as the colour gets there.
func _flower_field() -> void:
	var from := foe.feet()
	_brush.bloom(from, 120.0, 1.0, 3.0)
	_brush.bloom(from + Vector2(0, 4), 70.0, 0.6, 2.8, 0.25)
	for id in heroes:
		var a: Actor = heroes[id]
		if a.pose == "down":
			continue
		var delay := 0.35 + absf(a.feet().x - from.x) / 900.0
		_brush.bloom(a.feet(), 44.0, 0.4, 2.0, delay)
		a.create_tween().tween_callback(a.light_climbs.bind(Color(1.0, 0.82, 0.42), 0.6, 0.9)).set_delay(delay)
	for i in 14:
		_brush.petal(from + Vector2(randf_range(-150, 130), randf_range(-90, 0)), randf_range(0.2, 1.8))


## The light that stays on them from now on, wherever they go.
func _warm() -> void:
	foe.lit_by(Color(1.0, 0.82, 0.45), 0.5, 2.4)
	foe.create_tween().tween_method(foe.tint, Color.WHITE, Color(1.18, 1.06, 0.86), 1.4)
	_warmth = TextureRect.new()
	_warmth.texture = preload("res://assets/ui/glow.png")
	_warmth.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_warmth.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_warmth.show_behind_parent = true
	_warmth.material = CanvasItemMaterial.new()
	_warmth.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_warmth.size = Vector2(430, 460)
	_warmth.modulate = Color(1.0, 0.76, 0.38, 0.0)
	foe.add_child(_warmth)
	foe.move_child(_warmth, 0)
	_follow_foe()
	_warmth.create_tween().tween_property(_warmth, "modulate:a", 1.0, 1.4).set_trans(Tween.TRANS_SINE)


func _follow_foe() -> void:
	_warmth.global_position = foe.body_center() - _warmth.size / 2


func _process(_delta: float) -> void:
	if _warmth != null:
		_follow_foe()


# ------------------------------------------------------------------ everything else

func _on_effect(e: Dictionary) -> void:
	if not _next_is("strike", ["effect"]) and not _next_is("hit", ["effect"]):
		if _attacker != null and _attacker.lunge().length() > 40:
			await _send_home()
	_land(e)
	var kind: String = e["kind"]
	for id in e["targets"]:
		var a: Actor = foe if id == foe_id else heroes[id]
		# A shield going up comes together. Only a broken one flies apart.
		_burst(EFFECT_FX.get(kind, "sparkle"), a.body_center() + Vector2(0, -6), false, true, Vector2i(0, 6) if kind == "block" else ALL)
		match kind:
			"heal" when e["amount"] > 0: _heal(a, e["amount"])
			"block":
				_number("+%d" % e["amount"], a, Kit.SKY, 34)
				_brush.raise_guard(_shield_spot(a), -1.0 if a.is_foe else 1.0)
				a.stretch(Vector2(1.06, 0.94))
			"strength": a.light_climbs(Color(1.0, 0.72, 0.28), 0.8, 0.5)
			"lose_hp":
				Sfx.play_varied("hero_hurt")
				a.set_pose("hurt")
				a.recoil(6.0)
			"revive":
				a.set_pose("cast")
				a.light_climbs(Color(1.0, 0.86, 0.50), 1.0, 0.9)
				_brush.bloom(a.feet(), 56.0, 1.0, 1.1)
				Sfx.play("fx_bloom")
			"expose", "weaken", "burn": a.shiver(_beat(0.2))
	await _wait(0.2)
	for id in e["targets"]:
		if kind in ["lose_hp", "revive"]:
			heroes[id].set_pose("idle")


## Light comes up through them, and marigolds open at their feet. The more was healed, the more of both.
func _heal(a: Actor, amount: int) -> void:
	var much := clampf(amount / 14.0, 0.15, 1.0)
	_number("+%d" % amount, a, Kit.LEAF, 36 + roundi(18 * much))
	struck.emit(a.id, -much)
	a.stretch(Vector2(0.94, 1.06 + 0.05 * much))
	if a == foe and _warmth == null: # nothing grows for the Hollowed
		a.light_climbs(HOLLOW, 0.8, 0.7)
		return
	a.light_climbs(Color(0.80, 1.0, 0.45), 0.6 + 0.4 * much, 0.75)
	_brush.bloom(a.feet(), 40.0 + 20.0 * much, much)
	if much >= 0.5:
		Sfx.play_varied("fx_bloom")


func _send_home() -> void:
	if _attacker == null:
		return
	var a := _attacker
	_attacker = null
	if a.get_parent() == self: # a summoned echo
		var tw := a.create_tween()
		tw.tween_method(func(v: float): a.tint(Color(0.7, 1.1, 1.6, v)), 0.8, 0.0, _beat(0.2))
		tw.tween_callback(a.queue_free)
		return
	if a == foe and _foe_down:
		return
	if a.pose != "down":
		a.set_pose("idle")
	if a.lunge().length() > 4:
		if Poses.FLOATS.has(a.id):
			await a.travel(Vector2.ZERO, _beat(0.30)).finished
		else:
			await a.jump(Vector2.ZERO, _beat(0.34), 14.0 if a == foe and _style.get("heavy", false) else 42.0).finished
	a.set_lunge(Vector2.ZERO)
	a.z_index = 0


func _win() -> void:
	_foe_gone = true
	if _warmth != null:
		Motion.fade_out(_warmth, 0.7)
	Sfx.play("foe_defeat")
	_burst("impact_arcane", foe.body_center(), false, false)
	Place.refill(foe.body_center(), 1.0)
	for i in 4:
		_burst("buff" if i == 0 else "sparkle", foe.body_center() + Vector2(randf_range(-70, 70), randf_range(-60, 40)), false, false)
	var tw := foe.fade_away(0.9)
	create_tween().tween_callback(Sfx.play.bind("victory")).set_delay(0.55)
	for id in heroes:
		var a: Actor = heroes[id]
		if a.pose != "down":
			a.set_pose("cast")
			_cheer(a, randf_range(0.0, 0.22))
	await tw.finished


## Two jumps for joy, the second one smaller.
func _cheer(a: Actor, delay: float) -> void:
	var tw := a.create_tween()
	for height in [38.0, 22.0]:
		tw.tween_callback(func(): a.jump(Vector2.ZERO, 0.26 + height * 0.004, height)).set_delay(delay)
		delay = 0.50


## True if a `type` event comes up before anything not in `past`.
func _next_is(type: String, past: Array) -> bool:
	for e in _queue:
		if e["type"] == type:
			return true
		if not e["type"] in past:
			return false
	return false


# ------------------------------------------------------------------ effects

func _strip(path: String) -> TextureRect:
	var t := TextureRect.new()
	var atlas := AtlasTexture.new()
	atlas.atlas = load("res://assets/fx/%s.webp" % path)
	atlas.region = Rect2(0, 0, FX_FRAME, FX_FRAME)
	t.texture = atlas
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.size = Vector2.ONE * FX_SIZE
	t.pivot_offset = t.size / 2
	add_child(t)
	return t


## The pictures of a strip are in rows, read like a page.
func _frames(atlas: AtlasTexture) -> int:
	return int(atlas.atlas.get_size().x / FX_FRAME) * int(atlas.atlas.get_size().y / FX_FRAME)


func _show_frame(atlas: AtlasTexture, i: int) -> void:
	var across := int(atlas.atlas.get_size().x / FX_FRAME)
	atlas.region.position = Vector2(i % across, floori(i / float(across))) * FX_FRAME


## Plays a strip once, centred on `at`, with its sound. `span` is the first and last of its pictures to use.
func _burst(path: String, at: Vector2, mirrored := false, heard := true, span := ALL) -> void:
	if heard and FX_SOUNDS.has(path):
		Sfx.play_varied(FX_SOUNDS[path])
	if FX_LIGHT.has(path):
		_light_up(FX_LIGHT[path], at)
	var t := _strip(path)
	t.flip_h = mirrored
	t.position = at - t.size / 2
	var atlas: AtlasTexture = t.texture
	var last := mini(_frames(atlas) - 1, span.y)
	var frames := last - span.x + 1
	var tw := t.create_tween()
	for i in frames:
		tw.tween_callback(_show_frame.bind(atlas, span.x + i))
		tw.tween_interval(1.0 / FX_FPS)
	if last < _frames(atlas) - 1: # stops part way, so its last picture stays while it fades
		tw.tween_interval(7.0 / FX_FPS)
		frames += 7
	tw.tween_callback(t.queue_free)
	# The painted frames grow and fade by themselves; this only adds a little follow-through.
	var time := frames / FX_FPS
	t.scale = Vector2.ONE * 0.9
	var soft := t.create_tween()
	soft.tween_property(t, "scale", Vector2.ONE * 1.06, time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	soft.parallel().tween_property(t, "modulate:a", 0.0, time * 0.35).set_delay(time * 0.65)


## Everybody near a spell is lit by it, and those furthest away the least.
func _light_up(c: Color, at: Vector2) -> void:
	var glow := TextureRect.new()
	glow.texture = preload("res://assets/ui/glow.png")
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.size = Vector2.ONE * 420
	glow.position = at - glow.size / 2
	glow.modulate = Color(c, 0.5)
	glow.show_behind_parent = true
	glow.material = CanvasItemMaterial.new()
	glow.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add_child(glow)
	var tw := glow.create_tween()
	tw.tween_property(glow, "modulate:a", 0.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(glow.queue_free)
	for a in heroes.values() + [foe]:
		var near := 1.0 - smoothstep(60.0, 420.0, a.body_center().distance_to(at))
		if near > 0.05:
			a.lit_by(c, near * 0.75, 0.5)


func _throw(path: String, from: Vector2, to: Vector2, time: float) -> void:
	var t := _strip(path)
	Sfx.play_varied("throw")
	t.position = from - t.size / 2
	t.rotation = (to - from).angle()
	t.flip_v = to.x < from.x # keeps its lit side up
	var atlas: AtlasTexture = t.texture
	var frames := _frames(atlas)
	var tw := t.create_tween()
	tw.tween_property(t, "position", to - t.size / 2, _beat(time))
	tw.parallel().tween_method(func(f: float): _show_frame(atlas, int(f) % frames), 0.0, float(frames), _beat(time))
	await tw.finished
	t.queue_free()


func _number(text: String, over: Actor, color: Color, font_size: int, time := 0.7, raised := 0.0) -> void:
	var l := Kit.painted(text, font_size, color)
	l.size = Vector2(300, 50)
	l.z_index = 1 # over the bursts
	l.position = over.body_center() + Vector2(-150 + randf_range(-14, 14), -over.size.y * (0.25 if over == foe else 0.6) - raised)
	add_child(l)
	l.pivot_offset = l.size / 2
	l.scale = Vector2.ONE * 1.5
	l.create_tween().tween_property(l, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y - 34, time).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(l, "modulate:a", 0.0, time * 0.4).set_delay(time * 0.6)
	tw.tween_callback(l.queue_free)


## The field is knocked the way the blow went, once everybody lets go of it, and rocks back.
func _shake(amount: float, way := 1.0, after := 0.0) -> void:
	if not Settings.shake or Settings.still or amount < 2.5:
		return
	if after > 0.0:
		await _pause(after + Actor.SINK_IN)
	Place.jolt(Vector2(amount * 1.6 * way, amount * 0.5))
	var rest: Vector2 = stage.get_meta("rest", stage.position)
	stage.set_meta("rest", rest) # a second blow may land while it is still moving
	var tw := stage.create_tween()
	tw.tween_method(func(t: float):
		stage.position = rest + Vector2(cos(t * 21) * way, sin(t * 33) * 0.45) * amount * pow(1.0 - t, 2), 0.0, 1.0, 0.34)
