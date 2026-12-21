class_name Unit
extends RefCounted
## A combatant: a party member or an enemy.

var id: String
var display_name: String
var role: String
var max_hp: int
var hp: int
var block: int = 0
var strength: int = 0
var taunting: bool = false


func _init(p_id: String, p_name: String, p_max_hp: int, p_role: String = "") -> void:
	id = p_id
	display_name = p_name
	max_hp = p_max_hp
	hp = p_max_hp
	role = p_role


func is_alive() -> bool:
	return hp > 0


## Applies damage after block. Returns the HP actually lost.
func take_damage(amount: int) -> int:
	var absorbed: int = min(block, amount)
	block -= absorbed
	var lost: int = min(hp, amount - absorbed)
	hp -= lost
	return lost


func heal(amount: int) -> int:
	if not is_alive():
		return 0
	var gained: int = min(max_hp - hp, amount)
	hp += gained
	return gained


func gain_block(amount: int) -> void:
	if is_alive():
		block += amount
