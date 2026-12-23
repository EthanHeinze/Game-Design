class_name RunState
extends RefCounted
## One campaign from the first field to the throne: the party, the deck, the map
## and the count of spirits released and bound. Pure rules; the UI drives it.

const SAVE_PATH := "user://run.save"
const COLUMNS := 6 # five choices, then the boss
const LANES := 3
const REST_HEAL := 0.35
const DOWNED_RECOVERY := 0.3
const RELEASE_HEAL := 5
const FINAL_HP_PER_SPIRIT := 8
const FINAL_HP_MIN := 190
const QUEEN_HP_MIN := 60
const TRAITOR := "mender"
const PRICE_CARD := 45
const PRICE_RARE := 70
const PRICE_REMOVE := 50
const PRICE_SUPPER := 30
const PRICE_ITEM := 65
## The rare cards' chance goes up by this much for every card offered that isn't one, until one is.
const RARE_LUCK := 0.015
## How many foes are in a mood, outside the first fight and the boss's.
const MOOD_CHANCE := 0.4
## The column where a signpost turns the pedlar into an encounter.
const SIGNPOST_COLUMN := 2
const LANTERN_OIL := 5
const BANDAGED_RECOVERY := 0.6
## Chance that a fight leaves a passive item behind.
const ITEM_CHANCE := {"fight": 0.35, "elite": 1.0, "boss": 0.0}
const SILVER := {"fight": [18, 26], "elite": [34, 44], "boss": [50, 60]}

## Which rooms each map column can hold. Repeats are weights.
const ROOMS := [
	["fight"],
	["event", "event", "fight"],
	["elite", "fight", "shop"],
	["event", "fight", "rest"],
	["rest", "shop"],
]

var act := 0
## map[column][lane] is null or {"type", "id", "next": [lanes]}. Fights also have "who" (an id from
## PeopleLibrary), if there is a story to them, and sometimes a "mood".
var map: Array = []
var column := -1
var lane := 0
## {"id", "hp", "max_hp", "traits", "items"} per member.
var members: Array = []
## Heroes who wait at camp. The same, plus "cards": what they take out of the deck with them.
var camp: Array = []
## Per act, the column after which a wanderer turns up, or -1. Two or three a campaign.
var meetings: Array = []
## Wanderers already met, whether or not they joined.
var met: Array = []
## {"id", "up"} per card.
var deck: Array = []
var silver := 40
var released := 0
var bound := 0
var queen_hp := 0
var removals := 0
var seen_events: Array = []
## Cards offered since the last rare one.
var rare_misses := 0
## Gifts taken at the gate, and the lasting changes they made: "signpost", "lantern", "bandages".
var gifts: Array = []
var rules: Array = []
## Rosemere, or null for a campaign that leaves nothing behind (the tests).
var kingdom: Kingdom = null
## Every spirit that has been dealt with, in order, for Storyteller: {"what", "foe", "who", "echo", "reached"}.
## "what" is "woke", "freed" (gone home, but still asleep) or "bound". "echo" is the card kept, or "".
## One that was bound and then let go also has "given_back".
var deeds: Array = []
## Which option was picked, from 0, in each encounter and scene.
var choices := {}
## Scenes and campfire lines already told, and where the scenes were: [act, column].
var told: Array = []
var scenes_at: Array = []
var rng := RandomNumberGenerator.new()


static func new_run(seed_value: int = -1, p_kingdom: Kingdom = null) -> RunState:
	var r := RunState.new()
	r.kingdom = p_kingdom
	if p_kingdom != null:
		p_kingdom.begin_campaign()
	if seed_value >= 0:
		r.rng.seed = seed_value
	else:
		r.rng.randomize()
	for id in PartyLibrary.STARTING_PARTY:
		r.recruit(id)
	r._build_map()
	r._plan_meetings()
	return r


# ---------------------------------------------------------------- party

## Adds a hero to the party, or to the camp if the party is full. `up` of their cards come upgraded,
## and `traits` says how many traits they have already learnt.
func recruit(id: String, up := 0, traits := 0) -> void:
	var info: Dictionary = PartyLibrary.MEMBERS[id]
	var m := {"id": id, "hp": info["hp"], "max_hp": info["hp"], "traits": [], "items": [info["items"][0]]}
	if is_full():
		m["cards"] = []
		camp.append(m)
	else:
		members.append(m)
	for i in info["cards"].size():
		add_card(info["cards"][i], i < up)
	for t in info["traits"].slice(0, traits):
		learn_trait({"member": id, "trait": t})


func is_full() -> bool:
	return members.size() >= PartyLibrary.PARTY_SIZE


## `out` goes to camp and `back` takes their place. Each brings their own cards.
func swap(out: String, back: String) -> void:
	var leaving := member(out)
	var joining := hero(back)
	leaving["cards"] = deck.filter(func(c): return CardLibrary.CARDS[c["id"]]["owner"] == out)
	deck = deck.filter(func(c): return CardLibrary.CARDS[c["id"]]["owner"] != out)
	deck.append_array(joining["cards"])
	joining.erase("cards")
	camp[camp.find(joining)] = leaving
	members[members.find(leaving)] = joining


func recruits_available() -> Array:
	return PartyLibrary.RECRUITS.filter(func(id): return hero(id).is_empty())


## The recruit nobody picked. They take Hazel's place, whenever that comes.
func stand_in() -> String:
	return recruits_available()[0]


## Whether Hazel is still travelling with the party, at camp or not.
func traitor_is_here() -> bool:
	return not hero(TRAITOR).is_empty()


## Before act 3: the party leaves Hazel behind, and her cards go with her.
func leave_traitor() -> void:
	deck = deck.filter(func(c): return CardLibrary.CARDS[c["id"]]["owner"] != TRAITOR)
	_replace_traitor(false)


## Before the last fight: Hazel turns on the party. If she was in it, what she taught them
## stays, so a player who built around her isn't left with a broken deck.
func traitor_turns() -> void:
	if not member(TRAITOR).is_empty():
		for c in deck:
			if CardLibrary.CARDS[c["id"]]["owner"] == TRAITOR:
				c["lesson"] = true
		_replace_traitor(true)
	else:
		camp.erase(hero(TRAITOR))
	heal_all(999)


## Whoever steps in has grown as much as Hazel had, so no trait or item is wasted. Someone who
## joins `late` has been on the road alone since act 2, and brings better cards for it.
func _replace_traitor(late: bool) -> void:
	var gone := hero(TRAITOR)
	var id := stand_in()
	members.erase(gone)
	camp.erase(gone)
	recruit(id, 4 if late else 0, gone["traits"].size())
	hero(id)["items"] = PartyLibrary.MEMBERS[id]["items"].slice(0, gone["items"].size())


## Someone in the party, or {}.
func member(id: String) -> Dictionary:
	for m in members:
		if m["id"] == id:
			return m
	return {}


## Someone in the party or at camp, or {}.
func hero(id: String) -> Dictionary:
	for m in members + camp:
		if m["id"] == id:
			return m
	return {}


func member_ids() -> Array:
	return members.map(func(m): return m["id"])


## Heals everyone, camp included.
func heal_all(amount: int) -> void:
	for m in members + camp:
		_heal(m, amount)


func _heal(m: Dictionary, amount: int) -> void:
	m["hp"] = clampi(m["hp"] + amount, 1, m["max_hp"])


## Up to three traits to choose from, from different members where possible.
func trait_choices() -> Array:
	var by_member := []
	for m in members:
		var open: Array = PartyLibrary.MEMBERS[m["id"]]["traits"].filter(
			func(t): return t not in m["traits"])
		_shuffle(open)
		if not open.is_empty():
			by_member.append([m["id"], open])
	_shuffle(by_member)
	var out := []
	for entry in by_member.slice(0, 3):
		out.append({"member": entry[0], "trait": entry[1][0]})
	return out


func learn_trait(choice: Dictionary) -> void:
	var m := hero(choice["member"])
	m["traits"].append(choice["trait"])
	var hp: int = PartyLibrary.TRAITS[choice["trait"]].get("hp", 0)
	m["max_hp"] += hp
	m["hp"] += hp


# ---------------------------------------------------------------- items

## Up to three items to choose from, each for a different party member.
func item_choices() -> Array:
	var out := []
	for m in members:
		var left: Array = PartyLibrary.MEMBERS[m["id"]]["items"].filter(func(i): return i not in m["items"])
		if not left.is_empty():
			out.append(left[rng.randi_range(0, left.size() - 1)])
	_shuffle(out)
	return out.slice(0, 3)


func gain_item(id: String) -> void:
	hero(ItemLibrary.owner_of(id))["items"].append(id)


func finds_item(tier: String) -> bool:
	return rng.randf() < ITEM_CHANCE[tier]


# ---------------------------------------------------------------- meetings

## One in each of the first two acts, and an even chance of another in the last.
func _plan_meetings() -> void:
	meetings = [rng.randi_range(1, 3), rng.randi_range(1, 3), rng.randi_range(1, 3) if rng.randf() < 0.5 else -1]


## Who turns up on the road now, or "". Asking uses the meeting up.
func meeting_due() -> String:
	if act >= meetings.size() or column < 0 or column != meetings[act]:
		return ""
	meetings[act] = -1
	var who := PartyLibrary.WANDERERS.filter(func(id): return id not in met)
	if who.is_empty():
		return ""
	var id: String = who[rng.randi_range(0, who.size() - 1)]
	met.append(id)
	return id


## Wanderers met later have been through more, so they can keep up with the party.
func recruit_wanderer(id: String) -> void:
	recruit(id, 1 + act * 2, act)
	hero(id)["items"] = PartyLibrary.MEMBERS[id]["items"].slice(0, 1 + act)


# ---------------------------------------------------------------- deck

## A card for someone at camp waits there with them.
func add_card(id: String, up := false) -> void:
	var owner := hero(CardLibrary.CARDS[id]["owner"])
	(owner["cards"] if owner.has("cards") else deck).append({"id": id, "up": up})


func upgradable() -> Array:
	return range(deck.size()).filter(func(i): return not deck[i]["up"] and deck[i]["id"] != "forgotten")


func upgrade_card(index: int) -> void:
	deck[index]["up"] = true


func remove_card(index: int) -> void:
	deck.remove_at(index)


## The deck's card at `index`, ready to show or play.
func card(index: int, as_upgraded := false) -> CardDef:
	var c: Dictionary = deck[index]
	return CardLibrary.make(c["id"], c["up"] or as_upgraded, c.get("lesson", false))


## Cards that can be copied.
func copyable() -> Array:
	return range(deck.size()).filter(func(i): return deck[i]["id"] != "forgotten")


func copy_card(index: int) -> void:
	deck.append(deck[index].duplicate())


## Cards that can be traded: the ones that belong to somebody in the party.
func tradable() -> Array:
	return range(deck.size()).filter(func(i): return CardLibrary.CARDS[deck[i]["id"]]["owner"] in member_ids())


## Swaps a card for a random one of the same hero's, upgraded if the old one was. Returns the new one.
func trade_card(index: int) -> Dictionary:
	var old: String = deck[index]["id"]
	var pool := CardLibrary.reward_pool([CardLibrary.CARDS[old]["owner"]], false).filter(func(id): return id != old)
	deck[index] = {"id": pool[rng.randi_range(0, pool.size() - 1)], "up": deck[index]["up"]}
	return deck[index]


## Three different cards. Later acts offer rares and upgraded cards more often, and a rare gets
## likelier the longer it is since the last.
func card_choices(rare_only := false) -> Array:
	var out := []
	var picked := []
	while out.size() < 3:
		var rare := rare_only or rng.randf() < 0.12 + 0.06 * act + RARE_LUCK * rare_misses
		var pool := CardLibrary.reward_pool(member_ids(), rare).filter(func(id): return id not in picked)
		if pool.is_empty():
			pool = CardLibrary.reward_pool(member_ids(), false).filter(func(id): return id not in picked)
		var id: String = pool[rng.randi_range(0, pool.size() - 1)]
		picked.append(id)
		if not rare_only:
			rare_misses = 0 if CardLibrary.CARDS[id].get("rare", false) else rare_misses + 1
		out.append({"id": id, "up": rng.randf() < 0.15 * act})
	return out


# ---------------------------------------------------------------- map

func _build_map() -> void:
	map = []
	column = -1
	lane = 0
	var events := Story.event_ids(act).filter(func(id): return id not in seen_events)
	_shuffle(events)
	for c in COLUMNS - 1:
		var col := []
		var rooms: Array = ROOMS[c].duplicate()
		if c == SIGNPOST_COLUMN and "signpost" in rules:
			rooms[rooms.find("shop")] = "event"
		_shuffle(rooms)
		for l in LANES:
			# Dealing from a shuffled list keeps neighbouring choices different.
			var type: String = rooms[l % rooms.size()]
			if type == "event" and events.is_empty():
				type = "fight"
			col.append({"type": type, "id": events.pop_back() if type == "event" else "", "next": []})
		map.append(col)
	map.append([null, {"type": "boss", "id": "", "next": []}, null])
	for c in COLUMNS - 1:
		for l in LANES:
			map[c][l]["next"] = [1] if c == COLUMNS - 2 else [l]
		if c < COLUMNS - 2:
			# One extra path between each pair of lanes, going one way only so
			# that paths never cross.
			for l in LANES - 1:
				if rng.randf() < 0.5:
					map[c][l]["next"].append(l + 1)
				else:
					map[c][l + 1]["next"].append(l)
	_place_foes()
	_place_people()


func _is_fight(room) -> bool:
	return room != null and room["type"] in ["fight", "elite", "boss"]


## Every room of the map with somebody to fight in it, as [column, lane], in the order they could be entered.
func _fight_rooms() -> Array:
	var out := []
	for c in map.size():
		for l in LANES:
			if _is_fight(map[c][l]):
				out.append([c, l])
	return out


## The fights somebody could have come through on the way to this room.
func _fights_before(c: int, l: int) -> Array:
	var out := []
	var here := [l]
	for back in range(c - 1, -1, -1):
		here = range(LANES).filter(func(i): return map[back][i] != null and map[back][i]["next"].any(func(n): return n in here))
		for i in here:
			if _is_fight(map[back][i]):
				out.append(map[back][i])
	return out


## Foes come from a shuffled queue, and whoever is used goes to the back of it. The first in the queue who is
## least often on the way here gets the room, so a route meets the same foe twice only when it has to.
func _place_foes() -> void:
	var queues := {}
	for at in _fight_rooms():
		var room: Dictionary = map[at[0]][at[1]]
		var tier: String = room["type"]
		if not queues.has(tier):
			queues[tier] = FoeLibrary.ids(act, tier)
			_shuffle(queues[tier])
		var before := _fights_before(at[0], at[1])
		room["id"] = _least(queues[tier], func(id): return before.filter(func(r): return r["id"] == id).size())
		queues[tier].erase(room["id"])
		queues[tier].append(room["id"])
		var opening: bool = act == 0 and at[0] == 0
		var moods := FoeLibrary.moods(room["id"])
		if not opening and not moods.is_empty() and rng.randf() < MOOD_CHANCE:
			room["mood"] = moods[rng.randi_range(0, moods.size() - 1)]


## Settles who each foe used to be. Somebody not on this map yet comes first, then somebody who isn't home yet,
## then somebody asleep at home. A foe belongs to one act, so one map is all there is to look at.
func _place_people() -> void:
	var placed := []
	for at in _fight_rooms():
		var room: Dictionary = map[at[0]][at[1]]
		if room.has("who"):
			placed.append(room["who"])
			continue
		var ids := PeopleLibrary.people(room["id"]).map(func(p): return p["id"])
		if ids.is_empty():
			continue
		_shuffle(ids)
		var before := _fights_before(at[0], at[1])
		room["who"] = _least(ids, func(id):
			var met_before := before.filter(func(r): return r.get("who") == id).size()
			var home := 0 if kingdom == null else ["away", "asleep", "awake"].find(kingdom.state(id))
			return placed.count(id) * 100 + met_before * 10 + home)
		placed.append(room["who"])


## Whichever of `options` gets the lowest number from `cost`. The first of them, if several do.
func _least(options: Array, cost: Callable):
	var best = options[0]
	var lowest: int = cost.call(best)
	for option in options.slice(1):
		var n: int = cost.call(option)
		if n < lowest:
			lowest = n
			best = option
	return best


## Who the foe in this room used to be: an entry from PeopleLibrary, or {} if nobody has written about them.
func person_in(room: Dictionary) -> Dictionary:
	var people := PeopleLibrary.people(room.get("id", ""))
	if people.size() == 1:
		return people[0]
	return PeopleLibrary.person(room.get("id", ""), room.get("who", ""))


## The room the party is in, or {} before the first of an act.
func current_room() -> Dictionary:
	return map[column][lane] if column >= 0 else {}


## Lanes that can be entered in the next column.
func open_lanes() -> Array:
	if column < 0:
		return range(LANES)
	return map[column][lane]["next"]


func enter(p_lane: int) -> Dictionary:
	assert(p_lane in open_lanes())
	column += 1
	lane = p_lane
	var room: Dictionary = map[column][lane]
	if room["type"] == "event":
		seen_events.append(room["id"])
	return room


func next_act() -> void:
	act += 1
	heal_all(999)
	_build_map()


func is_final_act() -> bool:
	return act == Story.ACTS.size() - 1


# ---------------------------------------------------------------- fights

## `room` says who the foe is and what mood it is in. Left empty, it is the room the party is in, if that is
## where this foe is. Without a seed the fight takes one from the campaign, so opening a save again
## doesn't change what is waiting.
func make_combat(foe_id: String, seed_value: int = -1, room := {}) -> CombatState:
	if room.is_empty() and current_room().get("id") == foe_id:
		room = current_room()
	if seed_value < 0:
		seed_value = rng.randi()
	var party: Array[Unit] = []
	for m in members:
		var u := Unit.new(m["id"], PartyLibrary.member_name(m["id"]), m["max_hp"])
		u.hp = m["hp"]
		u.traits = m["traits"]
		u.items = m["items"]
		party.append(u)
	var cards: Array[CardDef] = []
	for i in deck.size():
		cards.append(card(i))
	var foe := FoeLibrary.get_foe(foe_id)
	if foe_id == "queen":
		foe["hp"] = maxi(foe["hp"] + queen_hp, QUEEN_HP_MIN)
	elif foe_id == "odile":
		foe["hp"] = final_max_hp()
	var combat := CombatState.new()
	combat.setup(party, cards, foe, seed_value, person_in({"id": foe_id, "who": room.get("who", "")}), room.get("mood", ""))
	if "lantern" in rules:
		combat.first_clues = 2
	combat.light_stage = light_stage(foe_id == "odile")
	combat.light = Princess.help(combat.light_stage, released)
	return combat


## Released spirits stand with you in the last fight; bound ones feed the spell.
func final_max_hp() -> int:
	var base: int = FoeLibrary.FOES["odile"]["hp"]
	return maxi(base + (bound - released) * FINAL_HP_PER_SPIRIT, FINAL_HP_MIN)


## Copies wounds back and pays out. Returns the silver earned.
func finish_fight(combat: CombatState, tier: String) -> int:
	var recovery := BANDAGED_RECOVERY if "bandages" in rules else DOWNED_RECOVERY
	for u in combat.party:
		var m := member(u.id)
		m["hp"] = u.hp if u.is_alive() else int(ceil(u.max_hp * recovery))
	var earned := rng.randi_range(SILVER[tier][0], SILVER[tier][1])
	if "lantern" in rules:
		earned -= LANTERN_OIL
	silver += earned
	return earned


## Their light goes home, whatever becomes of the campaign, and they wake up there if the party `reached`
## them. Somebody who can't be reached in a fight wakes anyway, or they would have to sleep for ever.
func release_spirit(foe_id := "", who := "", reached := false) -> void:
	released += 1
	heal_all(RELEASE_HEAL)
	var person := person_in({"id": foe_id, "who": who})
	if person.is_empty():
		return
	var wakes := reached or not PeopleLibrary.can_be_reached(foe_id)
	deeds.append({"what": "woke" if wakes else "freed", "foe": foe_id, "who": person["id"], "echo": "", "reached": wakes})
	if kingdom != null:
		kingdom.welcome(foe_id, person["id"], wakes)


## `echo` is the card to keep: one of the three in the foe's "echoes".
func bind_spirit(foe_id: String, echo := "", who := "", reached := false) -> void:
	bound += 1
	if echo == "":
		echo = FoeLibrary.FOES[foe_id]["echoes"][0]
	add_card(echo)
	var person := person_in({"id": foe_id, "who": who})
	if not person.is_empty():
		deeds.append({"what": "bound", "foe": foe_id, "who": person["id"], "echo": echo,
			"reached": reached or not PeopleLibrary.can_be_reached(foe_id)})
	if kingdom != null:
		kingdom.remember_echo(echo)


## Whether a card is in the deck.
func holds(id: String) -> bool:
	return deck.any(func(c): return c["id"] == id)


func lose_card(id: String) -> void:
	for i in deck.size():
		if deck[i]["id"] == id:
			deck.remove_at(i)
			return


## An Echo leaves the deck, and the light in it is released after all.
func give_up(echo: String) -> void:
	if not holds(echo):
		return
	lose_card(echo)
	bound -= 1
	released += 1


## The same, for somebody the party bound: they go home, and wake up there if they were reached in the fight.
func give_back(who: String) -> void:
	for d in deeds:
		if d["what"] == "bound" and d["who"] == who and holds(d["echo"]):
			give_up(d["echo"])
			d["what"] = "woke" if d["reached"] else "freed"
			d["given_back"] = true
			if kingdom != null:
				kingdom.welcome(d["foe"], who, d["reached"])
			return


## What the princess has remembered so far. Her name comes back to her just before the `last` fight.
func light_stage(last := false) -> int:
	return Princess.STAGES.size() - 1 if last else act


func ending() -> String:
	if bound == 0 or released >= bound * 3:
		return "dawn"
	return "road" if released >= bound else "crown"


# ---------------------------------------------------------------- rest and shop

func rest() -> void:
	for m in members + camp:
		_heal(m, int(ceil(m["max_hp"] * REST_HEAL)))


func make_shop() -> Array:
	var stock := []
	for c in card_choices() + card_choices(true).slice(0, 1):
		if stock.any(func(s): return s["id"] == c["id"]):
			continue
		c["price"] = PRICE_RARE if CardLibrary.CARDS[c["id"]].get("rare", false) else PRICE_CARD
		stock.append(c)
	return stock


func remove_price() -> int:
	return PRICE_REMOVE + 25 * removals


# ---------------------------------------------------------------- events and gifts

## Takes a gift from a neighbour at the gate, before the first room. Returns the screens it needs, like apply_ops().
func apply_gift(id: String) -> Array:
	if not Kingdom.GIFTS.has(id) or id in gifts:
		return []
	gifts.append(id)
	return apply_ops(Kingdom.GIFTS[id]["ops"])


## Runs the simple ops and returns the ones that need a screen, in order:
## "pick_upgrade", "pick_remove", "rare_reward", "trait", and for gifts "pick_copy", "pick_item", "pick_trade".
func apply_ops(ops: Array) -> Array:
	var screens := []
	for op in ops:
		match op[0]:
			"heal_all": heal_all(op[1])
			"heal": _heal(hero(op[1]), op[2])
			"hurt_all":
				for m in members:
					_heal(m, -op[1])
			"hurt": _heal(hero(op[1]), -op[2])
			"max_hp_all":
				for m in members + camp:
					m["max_hp"] += op[1]
					m["hp"] += op[1]
			"max_hp":
				hero(op[1])["max_hp"] += op[2]
			"silver": silver += op[1]
			"card": add_card(op[1])
			"card_up": add_card(op[1], true)
			"released": released += op[1]
			"bound": bound += op[1]
			"queen_hp": queen_hp += op[1]
			"give_back": give_back(op[1])
			"give_up": give_up(op[1])
			"lose_card": lose_card(op[1])
			"rule":
				rules.append(op[1])
				if op[1] == "signpost" and column < 0:
					_build_map() # nobody has set foot on this one yet
			"pick_upgrade", "pick_remove", "rare_reward", "trait", "pick_copy", "pick_item", "pick_trade": screens.append(op[0])
			_: push_error("Unknown event op: %s" % op[0])
	return screens


# ---------------------------------------------------------------- saving

const SAVED := ["act", "map", "column", "lane", "members", "deck", "silver", "released",
	"bound", "queen_hp", "removals", "seen_events", "camp", "meetings", "met", "rare_misses", "gifts", "rules",
	"deeds", "choices", "told", "scenes_at"]


func save() -> void:
	var data := {"version": 1}
	for key in SAVED:
		data[key] = get(key)
	data["rng_seed"] = rng.seed
	data["rng_state"] = rng.state
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_var(data)


static func load_run(p_kingdom: Kingdom = null) -> RunState:
	if not FileAccess.file_exists(SAVE_PATH):
		return null
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return null
	var data = f.get_var()
	if not data is Dictionary or data.get("version") != 1:
		return null
	var r := RunState.new()
	r.kingdom = p_kingdom
	if data.has("rng_state"):
		r.rng.seed = data["rng_seed"] # this winds the state back, so it goes first
		r.rng.state = data["rng_state"]
	else:
		r.rng.randomize()
	for key in SAVED:
		if data.has(key): # saves from before heroes and items lack some
			r.set(key, data[key])
	for m in r.members:
		if not m.has("items"):
			m["items"] = [PartyLibrary.MEMBERS[m["id"]]["items"][0]]
	if not data.has("meetings"):
		r._plan_meetings()
	r._place_people() # for a map from before foes had names
	return r


static func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))


func _shuffle(arr: Array) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp
