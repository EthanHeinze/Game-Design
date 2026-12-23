class_name CardDef
extends RefCounted
## One card instance. Built by CardLibrary from an id and an upgraded flag.
## Cards belong to a party member; if that member is down their cards can't be
## played. "echo" and "lesson" cards belong to nobody and always work. "curse" cards never do.

const KEYWORDS := {
	"Relay": "Relay: this part only happens if the last card you played this turn belonged to someone else.",
	"Taunt": "Taunt: single-target attacks hit this ally until the enemy acts.",
	"Block": "Block: absorbs damage. Party Block clears at the start of your turn.",
	"Burn": "Burn: hurts the enemy when its turn starts, then drops by 1.",
	"Expose": "Exposed: takes 50% more damage from attacks.",
	"Weaken": "Weakened: deals 25% less attack damage.",
	"Strength": "Strength: adds to every hit for the rest of the fight.",
	"Chorus": "Chorus: counts the party members who have played a card this turn, including this one.",
	"Riposte": "Riposte: every hit they take deals this much back. Lasts until your next turn.",
	"Biscuit": "Biscuit: bites for her strength at the end of each of your turns, while the Keeper is standing.",
	"Unearth": "Unearth: return your latest discards to your hand.",
	"Fades": "Fades: gone for the rest of this fight once played.",
}

var id: String
var name: String
var owner_id: String
var cost: int
var upgraded: bool
var fades: bool
var rare: bool
## Each effect is a Dictionary, e.g. {"type": "damage", "amount": 6, "relay": true}.
## See CombatState._apply_effect for the supported types.
var effects: Array
var text: String


## True if the player has to pick which ally the card is for.
func needs_ally() -> bool:
	for e in effects:
		if e.get("target") == "ally":
			return true
	return false


func has_relay() -> bool:
	for e in effects:
		if e.get("relay", false):
			return true
	return false


## The picture that sums the card up, from what it does first.
func icon() -> String:
	if owner_id == "curse":
		return "skull"
	match effects[0]["type"]:
		"damage", "damage_from_block", "damage_from_burn", "damage_chorus", "damage_from_riposte", "damage_from_discard", "companion_strike", "lose_hp": return "sword"
		"block", "block_chorus", "taunt", "riposte": return "shield"
		"heal", "revive", "cleanse": return "heart"
		"burn": return "flame"
		"expose": return "eye"
		"weaken": return "down"
		"draw", "unearth": return "cards"
		"energy": return "bolt"
	return "star"


func glossary() -> String:
	var notes := PackedStringArray()
	for word in KEYWORDS:
		if text.contains(word):
			notes.append(KEYWORDS[word])
	return "\n".join(notes)


## Writes the rules text from the effects, so numbers can never drift apart.
static func describe(p_effects: Array, owner_name: String, p_fades: bool) -> String:
	var parts := PackedStringArray()
	for e in p_effects:
		var n := int(e.get("amount", 0))
		var t: String = e.get("target", "")
		var line := ""
		match e["type"]:
			"damage":
				var times := int(e.get("times", 1))
				line = "Deal %d%s." % [n, "" if times == 1 else " x%d" % times]
			"damage_from_block": line = "Deal damage equal to %s's Block." % owner_name
			"damage_from_burn": line = "Deal damage equal to the enemy's Burn%s." % (" +%d" % n if n > 0 else "")
			"damage_chorus": line = "Chorus: deal %d per member." % n
			"block_chorus": line = "Chorus: all allies gain %d Block per member." % n
			"damage_from_riposte": line = "Deal %d plus %s's Riposte." % [n, owner_name]
			"damage_from_discard": line = "Deal %d, +1 per card in your discard pile." % n
			"companion_strike":
				var bites := int(e.get("times", 1))
				line = "Biscuit bites now for +%d%s." % [n, "" if bites == 1 else ", x%d" % bites]
			"companion": line = "Biscuit gets %d stronger." % n
			"riposte": line = "Riposte %d." % n
			"unearth": line = "Unearth %d." % n
			"block":
				match t:
					"all": line = "All allies gain %d Block." % n
					"ally": line = "An ally gains %d Block." % n
					_: line = "%s gains %d Block." % [owner_name, n]
			"heal":
				match t:
					"all": line = "Heal all allies %d." % n
					"ally": line = "Heal an ally %d." % n
					_: line = "Heal the most hurt ally %d." % n
			"strength":
				match t:
					"all": line = "All allies gain %d Strength." % n
					"ally": line = "That ally gains %d Strength." % n
					_: line = "%s gains %d Strength." % [owner_name, n]
			"draw": line = "Draw %d." % n
			"energy": line = "Gain %d Energy." % n
			"taunt": line = "Taunt."
			"expose": line = "Expose %d." % n
			"weaken": line = "Weaken %d." % n
			"burn": line = "Burn %d." % n
			"cleanse": line = "Remove their ailments."
			"revive": line = "Revive a downed ally with %d HP." % n
			"lose_hp": line = "%s loses %d HP." % [owner_name, n]
		if e.get("relay", false):
			line = "Relay: " + line
		parts.append(line)
	if p_fades:
		parts.append("Fades.")
	return " ".join(parts)
