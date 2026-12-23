class_name Kingdom
extends RefCounted
## Rosemere, between campaigns: who has come home for good, who is awake there, and which Echoes the place
## remembers. It has a save of its own, so losing or abandoning a campaign never takes anybody away again.

## What an awake neighbour can give you at the gate. A gift bends the rules more than it makes you stronger,
## and most have a cost. "ops" are the ones RunState.apply_ops() runs. No cost is over 20 silver, so that
## any two gifts can be paid for together. DESIGN GUESS: every number.
const GIFTS := {
	"basket": {"name": "A Full Basket", "text": "Your three heroes gain 2 max HP. You start with 20 less silver.",
		"ops": [["max_hp_all", 2], ["silver", -20]]},
	"purse": {"name": "A Heavy Purse", "text": "You start with 40 more silver. Your three heroes start 5 HP down.",
		"ops": [["silver", 40], ["hurt_all", 5]]},
	"signpost": {"name": "A New Signpost", "text": "Every act has one more encounter and one less pedlar.",
		"ops": [["rule", "signpost"]]},
	"mending": {"name": "A Night's Mending", "text": "Upgrade a card of your choice. You start with 15 less silver.",
		"ops": [["silver", -15], ["pick_upgrade"]]},
	"copying": {"name": "A Fair Copy", "text": "Choose a card in your deck and add a copy of it. You start with 15 less silver.",
		"ops": [["silver", -15], ["pick_copy"]]},
	"farewell": {"name": "A Proper Farewell", "text": "Remove a card of your choice from your deck. Your three heroes lose 1 max HP.",
		"ops": [["max_hp_all", -1], ["pick_remove"]]},
	"keepsake": {"name": "A Keepsake", "text": "Choose 1 of 3 items. Your three heroes lose 3 max HP.",
		"ops": [["max_hp_all", -3], ["pick_item"]]},
	"rare_page": {"name": "A Rare Page", "text": "Choose 1 of 3 rare cards. A Forgotten goes into your deck too.",
		"ops": [["card", "forgotten"], ["rare_reward"]]},
	"lantern": {"name": "A Lantern", "text": "You see 2 clues when a fight starts, not 1. Oil costs you 5 silver after every fight.",
		"ops": [["rule", "lantern"]]},
	"bandages": {"name": "Clean Bandages", "text": "After a fight, anyone who fell gets up with 60% of their HP, not 30%. Your three heroes lose 2 max HP.",
		"ops": [["max_hp_all", -2], ["rule", "bandages"]]},
	"lesson": {"name": "A Lesson", "text": "One hero learns a trait. A Forgotten goes into your deck too.",
		"ops": [["card", "forgotten"], ["trait"]]},
	"trade": {"name": "A Fair Trade", "text": "Swap a card of your choice for a random one that belongs to the same hero.",
		"ops": [["pick_trade"]]},
}
const AT_THE_GATE := 5

## Where the save is. Tests point it somewhere else.
static var path := "user://kingdom.save"

## Who came home or woke during the campaign in progress, as {"foe", "person", "awake"}, for the page at
## the end of it. "person" is the entry from PeopleLibrary.
var news: Array = []
## Echoes ever bound.
var echoes: Array = []
## Scenes from SceneLibrary.ROAD that have been told in any campaign. Others are told first.
var heard: Array = []
## How many campaigns have ended each way: a key of Story.ENDINGS, or "defeat".
var endings := {}
## Whoever is home, by id: true if they are awake.
var _home := {}


# ---------------------------------------------------------------- who is home

## "away", "asleep" or "awake".
func state(person_id: String) -> String:
	if not _home.has(person_id):
		return "away"
	return "awake" if _home[person_id] else "asleep"


func home_count() -> int:
	return _home.size()


func awake_count() -> int:
	return _home.values().count(true)


func total() -> int:
	return PeopleLibrary.everybody().size()


## Somebody's light comes home. Returns whether that changed anything: nobody who has woken goes back to
## sleep. Saved at once, so that it lasts whatever becomes of the campaign.
func welcome(foe_id: String, person_id: String, awake: bool) -> bool:
	var person := PeopleLibrary.person(foe_id, person_id)
	if person.is_empty() or state(person_id) == "awake" or (state(person_id) == "asleep" and not awake):
		return false
	_home[person_id] = awake
	news = news.filter(func(n): return n["person"]["id"] != person_id)
	news.append({"foe": foe_id, "person": person, "awake": awake})
	save()
	return true


# ---------------------------------------------------------------- the gate

## Up to five neighbours who are awake, as {"foe", "person"}. Never two with the same gift, because
## the second would be no choice at all.
func at_the_gate(rng: RandomNumberGenerator) -> Array:
	var awake := PeopleLibrary.everybody().filter(func(p): return state(p["person"]["id"]) == "awake")
	_shuffle(awake, rng)
	var out := []
	var offered := []
	for p in awake:
		var gift: String = p["person"].get("gift", "")
		if GIFTS.has(gift) and not gift in offered and out.size() < AT_THE_GATE:
			offered.append(gift)
			out.append(p)
	return out


func remember_echo(id: String) -> void:
	if id in echoes or not _is_echo(id):
		return
	echoes.append(id)
	save()


func hear(scene: String) -> void:
	if not scene in heard:
		heard.append(scene)
		save()


## An Echo to start the campaign with, or "" if none was ever bound.
func echo_offer(rng: RandomNumberGenerator) -> String:
	return "" if echoes.is_empty() else echoes[rng.randi_range(0, echoes.size() - 1)]


static func _is_echo(id) -> bool:
	return id is String and CardLibrary.CARDS.get(id, {}).get("owner") == "echo"


# ---------------------------------------------------------------- campaigns

## A new campaign has no news yet.
func begin_campaign() -> void:
	if not news.is_empty():
		news = []
		save()


## `ending` is RunState.ending(), or "defeat". The news stays until the next campaign begins.
func end_campaign(ending: String) -> void:
	endings[ending] = endings.get(ending, 0) + 1
	save()


# ---------------------------------------------------------------- saving

## Written beside the old save and then put in its place, so a crash can't leave half a kingdom.
func save() -> void:
	var data := {"version": 1, "home": _home, "echoes": echoes, "endings": endings, "heard": heard,
		"news": news.map(func(n): return {"person": n["person"]["id"], "awake": n["awake"]})}
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null:
		return
	f.store_var(data)
	var written := f.get_error() == OK
	f.close()
	if written:
		DirAccess.rename_absolute(ProjectSettings.globalize_path(path + ".tmp"), ProjectSettings.globalize_path(path))


## An empty kingdom if there is no save, or it can't be read. Anything in it that this version of the game
## doesn't know is left out.
static func load_kingdom() -> Kingdom:
	var k := Kingdom.new()
	var f := FileAccess.open(path, FileAccess.READ) if FileAccess.file_exists(path) else null
	# get_var() trusts the length written at the start of the file, so look at it first.
	if f == null or f.get_length() < 4 or f.get_32() + 4 > f.get_length():
		return k
	f.seek(0)
	var data = f.get_var()
	if not data is Dictionary or not data.get("version") is int or data["version"] != 1:
		return k
	var known := {}
	for p in PeopleLibrary.everybody():
		known[p["person"]["id"]] = p
	var home = data.get("home")
	if home is Dictionary:
		for id in home:
			if known.has(id) and home[id] is bool:
				k._home[id] = home[id]
	var remembered = data.get("echoes")
	if remembered is Array:
		for id in remembered:
			if _is_echo(id) and not id in k.echoes:
				k.echoes.append(id)
	var ended = data.get("endings")
	if ended is Dictionary:
		for id in ended:
			if id is String and ended[id] is int:
				k.endings[id] = ended[id]
	var scenes = data.get("heard")
	if scenes is Array:
		for id in scenes:
			if id is String and SceneLibrary.ROAD.has(id) and not id in k.heard:
				k.heard.append(id)
	var told = data.get("news")
	if told is Array:
		for n in told:
			if n is Dictionary and known.has(n.get("person")) and n.get("awake") is bool:
				k.news.append({"foe": known[n["person"]]["foe"], "person": known[n["person"]]["person"], "awake": n["awake"]})
	return k


static func _shuffle(arr: Array, rng: RandomNumberGenerator) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp
