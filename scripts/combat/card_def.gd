class_name CardDef
extends RefCounted
## Static definition of a card. Cards are owned by one party member; if that
## member is downed, their cards become dead weight in the shared deck.

var id: String
var name: String
var owner_id: String
var cost: int
## Each effect is a Dictionary, e.g. {"type": "damage", "amount": 6}.
## Supported types: damage, block, heal, draw, taunt. See CombatState._apply_effect.
var effects: Array
var text: String


func _init(p_id: String, p_name: String, p_owner_id: String, p_cost: int, p_effects: Array, p_text: String) -> void:
	id = p_id
	name = p_name
	owner_id = p_owner_id
	cost = p_cost
	effects = p_effects
	text = p_text
