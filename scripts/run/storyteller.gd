class_name Storyteller
extends RefCounted
## Picks the parts of the story that answer what the player has done, from SceneLibrary. Pure rules: it reads
## a RunState, and only notes down there what has been told.
##
## Of everything that fits, whatever says most about this campaign goes first: a scene about somebody the player
## bound comes before one that would suit anybody. Scenes that Rosemere hasn't heard in an earlier campaign
## are preferred, so another campaign doesn't open with the same ones.

## So that the road stays a road, and not a book.
const SCENES_AN_ACT := 2
const ROOMS_BETWEEN := 2
## No scene after these: they have words enough of their own, or somewhere else to be.
const QUIET_AFTER := ["event", "rest", "boss"]
## What a condition is worth when two scenes fit. The rest are worth 1. "act" says when, not why.
const WORTH := {"act": 0, "after": 0, "folk": 0, "did": 4, "hurt": 3}
const WORTH_NAMED := 4
const WORTH_HERO := 2
const HEARD_BEFORE := 3
## How many loose ends go on the page after the heroes.
const LOOSE_ENDS := 4
## These can't tell anybody anything.
const NOT_FOLK := ["hound", "colossus"]
const NUMBERS := ["none", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve"]


# ---------------------------------------------------------------- conditions

## Whether everything in `when` is true. `after` is how the campaign ended, if it has.
static func fits(run: RunState, when: Dictionary, after := "") -> bool:
	for key in when:
		if not _holds(run, when, key, after):
			return false
	return true


static func _holds(run: RunState, when: Dictionary, key: String, after: String) -> bool:
	var want = when[key]
	match key:
		"act": return run.act in want
		"here": return want.all(func(id): return not run.hero(id).is_empty())
		"gone": return want.all(func(id): return run.hero(id).is_empty())
		"did": return want.keys().all(func(id): return run.choices.get(id, -1) in want[id])
		"woke", "bound": return not _people(run, when, key).is_empty()
		"folk": return true # _people() sees to it
		"parted": return want != parted(run).is_empty()
		"gave_back": return want == run.deeds.any(func(d): return d.get("given_back", false))
		"holds": return run.holds(want)
		"lean": return run.released + run.bound > 0 and run.ending() in want
		"least": return want.keys().all(func(what): return count(run, what) >= want[what])
		"most": return want.keys().all(func(what): return count(run, what) <= want[what])
		"hurt": return want == _is_hurt(run)
		"after": return after in want
	push_error("Unknown condition: %s" % key)
	return false


static func count(run: RunState, what: String) -> int:
	match what:
		"released": return run.released
		"bound": return run.bound
		"woke": return run.deeds.filter(func(d): return d["what"] == "woke").size()
		"asleep": return run.deeds.filter(func(d): return d["what"] == "freed").size()
	push_error("Can't count: %s" % what)
	return 0


## The deeds that `when` could be about, the latest first. `key` is "woke" or "bound".
static func _people(run: RunState, when: Dictionary, key: String) -> Array:
	var ids: Array = when[key]
	var out := run.deeds.filter(func(d):
		return d["what"] == key and (d["who"] in ids or (ids.is_empty() and not (when.get("folk", false) and d["foe"] in NOT_FOLK))) \
			and (key != "bound" or run.holds(d["echo"])))
	out.reverse()
	return out


## Heroes who were met on the road and sent on their way.
static func parted(run: RunState) -> Array:
	return run.met.filter(func(id): return run.hero(id).is_empty())


static func _is_hurt(run: RunState) -> bool:
	var hp := 0
	var top := 0
	for m in run.members:
		hp += m["hp"]
		top += m["max_hp"]
	return hp * 2 < top


## How much a condition says about this campaign and no other.
static func worth(when: Dictionary) -> int:
	var n := 0
	for key in when:
		match key:
			"woke", "bound": n += 1 if when[key].is_empty() else WORTH_NAMED
			"here", "gone": n += WORTH_HERO * when[key].size()
			_: n += WORTH.get(key, 1)
	return n


# ---------------------------------------------------------------- words

## What {who} and the rest stand for. Somebody in `used` is only chosen when there is nobody else.
static func names(run: RunState, when: Dictionary, used := []) -> Dictionary:
	var out := {"woken": number(count(run, "woke")), "lights": number(run.bound)}
	for key in ["woke", "bound"]:
		if when.has(key):
			var people := _people(run, when, key)
			var fresh := people.filter(func(d): return d["who"] not in used)
			var deed: Dictionary = (fresh if not fresh.is_empty() else people)[0]
			var person := PeopleLibrary.person(deed["foe"], deed["who"])
			out["id"] = deed["who"]
			out["who"] = person["name"]
			out["short"] = PeopleLibrary.short_name(person)
			if deed["echo"] != "":
				out["echo"] = CardLibrary.CARDS[deed["echo"]]["name"]
	if when.has("parted"):
		out["id"] = parted(run)[0]
		out["who"] = PartyLibrary.MEMBERS[out["id"]]["person"]
		out["short"] = out["who"]
	if when.has("holds") and not out.has("echo"):
		out["echo"] = CardLibrary.CARDS[when["holds"]]["name"]
	return out


static func number(n: int) -> String:
	return NUMBERS[n] if n < NUMBERS.size() else str(n)


## Puts the names into every piece of text in `what`, however deep it is.
static func _fill(what, with: Dictionary):
	if what is String:
		return what.format(with)
	if what is Array:
		return what.map(func(x): return _fill(x, with))
	if what is Dictionary:
		var out := {}
		for key in what:
			out[key] = _fill(what[key], with)
		return out
	return what


# ---------------------------------------------------------------- telling

## The scene to tell before the map comes back, or {}. Asking counts as telling it. What comes back is an entry
## of SceneLibrary.ROAD with the names filled in, and its "id".
static func next_scene(run: RunState) -> Dictionary:
	if run.column < 0 or run.current_room()["type"] in QUIET_AFTER:
		return {}
	var this_act := run.scenes_at.filter(func(at): return at[0] == run.act)
	if this_act.size() >= SCENES_AN_ACT or this_act.any(func(at): return run.column - at[1] < ROOMS_BETWEEN):
		return {}
	var best := []
	var most := -99
	for id in SceneLibrary.ROAD:
		var when: Dictionary = SceneLibrary.ROAD[id]["when"]
		if id in run.told or not fits(run, when):
			continue
		var n := worth(when) - (HEARD_BEFORE if run.kingdom != null and id in run.kingdom.heard else 0)
		if n > most:
			most = n
			best.clear()
		if n == most:
			best.append(id)
	if best.is_empty():
		return {}
	var id: String = best[run.rng.randi_range(0, best.size() - 1)]
	var scene := scene_for(run, id)
	run.told.append(id)
	run.scenes_at.append([run.act, run.column])
	if run.kingdom != null:
		run.kingdom.hear(id)
	return scene


## One scene as this campaign would tell it. Its conditions have to fit.
static func scene_for(run: RunState, id: String) -> Dictionary:
	var scene: Dictionary = SceneLibrary.ROAD[id].duplicate(true)
	scene.erase("when")
	scene = _fill(scene, names(run, SceneLibrary.ROAD[id]["when"]))
	scene["id"] = id
	return scene


## Something more to say at tonight's campfire, or "". Nothing is said twice.
static func fireside(run: RunState) -> String:
	var open := range(SceneLibrary.FIRESIDE.size()).filter(func(i):
		return not "fireside_%d" % i in run.told and fits(run, SceneLibrary.FIRESIDE[i]["when"]))
	if open.is_empty():
		return ""
	var i: int = open[run.rng.randi_range(0, open.size() - 1)]
	run.told.append("fireside_%d" % i)
	return _say(run, SceneLibrary.FIRESIDE[i])


static func pedlar(run: RunState) -> String:
	return _first(run, SceneLibrary.PEDLAR, Story.PEDLAR)


## The last lines of a campaign that is lost, or "".
static func lost(run: RunState) -> String:
	return _first(run, SceneLibrary.LOST, "")


## The first line in the list that fits.
static func _first(run: RunState, list: Array, otherwise: String) -> String:
	for entry in list:
		if fits(run, entry["when"]):
			return _say(run, entry)
	return otherwise


static func _say(run: RunState, entry: Dictionary, used := []) -> String:
	return entry["text"].format(names(run, entry["when"], used))


## What the princess says when `won` is the act that has just been won, or "".
static func light_says(run: RunState, won: int) -> String:
	return SceneLibrary.LIGHT_SAYS.get(won, {}).get(run.ending(), "") if run.released + run.bound > 0 else ""


## What Hazel says to the party in the reveal.
static func hazel_says(run: RunState) -> String:
	return SceneLibrary.HAZEL_SAYS[run.ending()]


# ---------------------------------------------------------------- afterwards

## What became of the four who fought to the end, a paragraph each.
static func heroes_after(run: RunState) -> Array:
	return run.member_ids().map(func(id): return SceneLibrary.HEROES_AFTER[id][run.ending()])


## Whoever was at camp, and then the loose ends that say most about this campaign. At most LOOSE_ENDS of them.
static func loose_ends(run: RunState) -> Array:
	var out := run.camp.map(func(m): return SceneLibrary.HEROES_AFTER[m["id"]][run.ending()])
	var fit := SceneLibrary.AFTERWARDS.filter(func(entry): return fits(run, entry["when"], run.ending()))
	var order := range(fit.size())
	order.sort_custom(func(a, b):
		var by := worth(fit[a]["when"]) - worth(fit[b]["when"])
		return by > 0 or (by == 0 and a < b))
	var used := []
	for i in order:
		if out.size() >= LOOSE_ENDS:
			break
		var about := names(run, fit[i]["when"], used)
		if about.get("id", "") in used:
			continue # one paragraph each is enough for anybody
		out.append(fit[i]["text"].format(about))
		if about.has("id"):
			used.append(about["id"])
	return out.slice(0, LOOSE_ENDS)


## One line for the Party screen: who is awake because of the player, and whose light they still carry.
static func so_far(run: RunState) -> String:
	var parts := PackedStringArray()
	for about in [["woke", "Awake because of you: %s."], ["bound", "Still in your bag: %s."]]:
		var people := _people(run, {about[0]: []}, about[0]).map(func(d): return PeopleLibrary.person(d["foe"], d["who"])["name"])
		people.reverse()
		if not people.is_empty():
			parts.append(about[1] % ", ".join(people))
	return " ".join(parts)
