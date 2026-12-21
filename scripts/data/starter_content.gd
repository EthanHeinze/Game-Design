class_name StarterContent
extends RefCounted
## All tunable numbers for the prototype live here.
## DESIGN GUESS: every value in this file is a first-pass guess, not a decision.


static func make_party() -> Array[Unit]:
	var party: Array[Unit] = []
	party.append(Unit.new("warden", "Warden", 30, "Protector"))
	party.append(Unit.new("striker", "Striker", 22, "Damage"))
	party.append(Unit.new("mender", "Mender", 20, "Support"))
	return party


## DESIGN GUESS: one shared deck built from each member's 4 starter cards.
## Recruiting a new member later would shuffle their cards into the deck.
static func make_starter_deck() -> Array[CardDef]:
	var deck: Array[CardDef] = []
	# Warden
	deck.append(_shield_wall())
	deck.append(_shield_wall())
	deck.append(CardDef.new("bash", "Bash", "warden", 1,
		[{"type": "damage", "amount": 5}, {"type": "block", "amount": 3, "target": "self"}],
		"Deal 5. Warden gains 3 Block."))
	deck.append(CardDef.new("challenge", "Challenge", "warden", 1,
		[{"type": "taunt"}, {"type": "block", "amount": 4, "target": "self"}],
		"Taunt: single-target attacks hit Warden this round. Warden gains 4 Block."))
	# Striker
	deck.append(_strike())
	deck.append(_strike())
	deck.append(CardDef.new("twin_cut", "Twin Cut", "striker", 1,
		[{"type": "damage", "amount": 4}, {"type": "damage", "amount": 4}],
		"Deal 4 twice."))
	deck.append(CardDef.new("heavy_blow", "Heavy Blow", "striker", 2,
		[{"type": "damage", "amount": 14}],
		"Deal 14."))
	# Mender
	deck.append(_mend())
	deck.append(_mend())
	deck.append(CardDef.new("ward", "Ward", "mender", 1,
		[{"type": "block", "amount": 7, "target": "threatened"}],
		"The ally the enemy is targeting gains 7 Block (all allies get 3 vs. a sweep)."))
	deck.append(CardDef.new("insight", "Insight", "mender", 0,
		[{"type": "draw", "amount": 2}],
		"Draw 2."))
	return deck


static func _shield_wall() -> CardDef:
	return CardDef.new("shield_wall", "Shield Wall", "warden", 1,
		[{"type": "block", "amount": 4, "target": "all"}],
		"All allies gain 4 Block.")


static func _strike() -> CardDef:
	return CardDef.new("strike", "Strike", "striker", 1,
		[{"type": "damage", "amount": 6}],
		"Deal 6.")


static func _mend() -> CardDef:
	return CardDef.new("mend", "Mend", "mender", 1,
		[{"type": "heal", "amount": 6, "target": "lowest"}],
		"Heal the most-hurt living ally 6.")


static func make_enemy() -> Unit:
	return Unit.new("colossus", "Hollow Colossus", 110, "Enemy")


## DESIGN GUESS: a fixed, telegraphed cycle. Single-target attacks pick a random
## living ally when the intent is revealed, so the player can protect them.
static func make_enemy_pattern() -> Array:
	return [
		{"name": "Slam", "type": "attack", "amount": 11, "target": "single"},
		{"name": "Sweep", "type": "attack", "amount": 6, "target": "all"},
		{"name": "Gather", "type": "buff", "amount": 3},
		{"name": "Crush", "type": "attack", "amount": 18, "target": "single"},
	]
