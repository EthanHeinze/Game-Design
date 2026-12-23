class_name Unit
extends RefCounted
## A combatant: a party member or an enemy.

var id: String
var display_name: String
var max_hp: int
var hp: int
var block: int = 0
var strength: int = 0
var burn: int = 0
## Turns left of each ailment.
var exposed: int = 0
var weakened: int = 0
var taunting: bool = false
## Damage dealt back per hit taken, until the next player turn.
var riposte: int = 0
## How hard this unit's animal bites at the end of a turn.
var companion: int = 0
var traits: Array = []
var items: Array = []


func _init(p_id: String, p_name: String, p_max_hp: int) -> void:
	id = p_id
	display_name = p_name
	max_hp = p_max_hp
	hp = p_max_hp


## A snapshot for the screen to show while the rules have already moved on.
func copy() -> Unit:
	var u := Unit.new(id, display_name, max_hp)
	for key in ["hp", "block", "strength", "burn", "exposed", "weakened", "taunting", "riposte", "companion", "traits", "items"]:
		u.set(key, get(key))
	return u


func is_alive() -> bool:
	return hp > 0


## What one hit of `base` damage from this unit does to `target`, before Block.
func attack_value(base: int, target: Unit) -> int:
	var dmg := float(maxi(base + strength, 0))
	if weakened > 0:
		dmg *= 0.75
	if target != null and target.exposed > 0:
		dmg *= 1.5
	return int(floor(dmg))


## Applies damage after block. Returns the HP actually lost.
func take_damage(amount: int) -> int:
	var absorbed := mini(block, amount)
	block -= absorbed
	return lose_hp(amount - absorbed)


func lose_hp(amount: int) -> int:
	var lost := mini(hp, amount)
	hp -= lost
	return lost


func heal(amount: int) -> int:
	if not is_alive():
		return 0
	var gained := mini(max_hp - hp, amount)
	hp += gained
	return gained


func gain_block(amount: int) -> void:
	if is_alive():
		block += amount
