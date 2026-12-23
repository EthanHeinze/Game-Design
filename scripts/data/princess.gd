class_name Princess
extends RefCounted
## What is left of the princess: a golden light in the shape of her, walking with the party. Once in every fight she
## can be asked for help. She remembers a little more of herself in each act, and so she can do a little
## more. Letting spirits go makes her brighter. DESIGN GUESS: every number.

## "what" is the thing she has remembered. Each stage keeps everything from the ones before it.
const STAGES := [
	{"name": "Lost Princess", "what": "She remembers how to shine.", "fx": [{"type": "block", "amount": 3, "target": "all"}, {"type": "draw", "amount": 1}]},
	{"name": "Lost Princess", "what": "She remembers her own laugh.", "fx": [{"type": "heal", "amount": 2, "target": "all"}]},
	{"name": "Lost Princess", "what": "She remembers her mother's lullaby.", "fx": [{"type": "energy", "amount": 1}]},
	{"name": "Marigold", "what": "She remembers her name.", "fx": [{"type": "strength", "amount": 1, "target": "all"}]},
]
## One more Block for every so many spirits set free, up to a limit.
const SPIRITS_PER_BLOCK := 2
const BRIGHTEST := 6


static func help(stage: int, released: int) -> Array:
	var fx := []
	for i in stage + 1:
		fx.append_array(STAGES[i]["fx"].duplicate(true))
	fx[0]["amount"] += brightness(released)
	return fx


static func brightness(released: int) -> int:
	return mini(floori(released / float(SPIRITS_PER_BLOCK)), BRIGHTEST)


static func describe(stage: int, released: int) -> String:
	return CardDef.describe(help(stage, released), "", false)
