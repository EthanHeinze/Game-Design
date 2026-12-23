class_name Rosemere
extends Control
## The terrace at home, between campaigns. Everybody who was Hollowed has a hook on the strings across it:
## empty while they are away, a dim picture of a bed while they are asleep, and a bright one of them once they
## are awake. Clicking on one says who it is. After a campaign, whoever came home is hung up one at a time.

## Everybody who came home has been shown.
signal told

## How much of the kingdom has to be awake for sunset, and then for morning.
const DUSK := 0.3
const DAWN := 0.85
## Where the strings are, and how many pictures one can hold before there has to be another.
const TOP := 20.0
const BOTTOM := 452.0
const EDGE := 62.0
const TO_A_STRING := 12.0
const SAG := 26.0
const TALLEST := 92.0
const SLIP_WIDE := 760
## The picture in the slip, and the space it takes from the words.
const SLIP_PICTURE := 136.0
const BESIDE := 238
## How long each new picture has to itself.
const BEAT := {"awake": 3.0, "asleep": 1.9}

## To the right of the slip, for whoever opens this screen to fill.
var buttons: VBoxContainer

var _kingdom: Kingdom
## What each hook is showing, by person. Behind the kingdom while the news is told.
var _shown := {}
var _pictures := {}
var _news: Array = []
var _next := 0
var _waiting: Tween
var _count: Label
var _slip: VBoxContainer
var _brush := Brushwork.new()
var _strings: Array[PackedVector2Array] = []


## Which light the terrace stands in, by how many are awake. See Place.FINE.
static func light(awake: int, total: int) -> String:
	var part := float(awake) / maxi(total, 1)
	return "rosemere_dawn" if part >= DAWN else ("rosemere_dusk" if part >= DUSK else "rosemere_night")


## What friends call them.
static func short_name(person: Dictionary) -> String:
	var words: PackedStringArray = person["name"].split(" ")
	return " ".join(words.slice(0, 2)) if words[0] == "Sir" else words[0]


## `news` is Kingdom.news, or [] to show everybody as they are. Call tell() to go through it.
func setup(kingdom: Kingdom, news := []) -> Rosemere:
	_kingdom = kingdom
	_news = news.duplicate()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var everybody := PeopleLibrary.everybody()
	for p in everybody:
		_shown[p["person"]["id"]] = kingdom.state(p["person"]["id"])
	for n in _news:
		_shown[n["person"]["id"]] = "asleep" if n["awake"] else "away"
	_hang(everybody)
	_furnish()
	add_child(_brush)
	return self


## The light to open in: as it was before the news.
func light_now() -> String:
	return light(_shown.values().count("awake"), _shown.size())


# ---------------------------------------------------------------- pictures

func _hang(everybody: Array) -> void:
	# Each has a place of their own, always the same. It gives nothing away about who is missing.
	everybody.sort_custom(func(a, b): return a["person"]["id"].md5_text() < b["person"]["id"].md5_text())
	var rows := clampi(ceili(everybody.size() / TO_A_STRING), 1, 5)
	var pitch := (BOTTOM - TOP) / rows if rows > 2 else 170.0
	var at := 0
	for r in rows:
		var many := everybody.size() / rows + int(r < everybody.size() % rows)
		var y := TOP + pitch * r
		var line := PackedVector2Array()
		for i in 49:
			line.append(_on_string(i / 48.0, y))
		_strings.append(line)
		var slot := (1280.0 - 2 * EDGE) / maxi(many, 1)
		var tall := minf(minf(TALLEST, pitch - SAG - 34.0), slot * 0.84)
		for i in many:
			var p: Dictionary = everybody[at]["person"]
			at += 1
			var spot := _on_string((EDGE + slot * (i + 0.5)) / 1280.0, y)
			var l := RosemerePicture.new().setup(p["id"], short_name(p), _shown[p["id"]], tall, minf(slot, 120.0))
			l.position = spot - Vector2(l.size.x / 2, 0)
			l.pressed.connect(_on_picked.bind(p))
			add_child(l)
			_pictures[p["id"]] = l


func _on_string(t: float, y: float) -> Vector2:
	return Vector2(1280.0 * t, y + SAG * (1.0 - pow(2.0 * t - 1.0, 2)))


func _draw() -> void:
	for line in _strings:
		var under := PackedVector2Array()
		for p in line:
			under.append(p + Vector2(0, 1.6))
		draw_polyline(under, Color(0.16, 0.10, 0.12, 0.9), 4.6, true)
		draw_polyline(line, Color(0.62, 0.47, 0.32), 2.0, true)


# ---------------------------------------------------------------- the slip, the count and the buttons

func _furnish() -> void:
	var left := Kit.vbox(0)
	left.position = Vector2(26, 612)
	left.size = Vector2(218, 90)
	add_child(left)
	var title := Kit.title("Rosemere", 40)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	left.add_child(title)
	_count = Kit.painted("", 21, Kit.SUNNY, false)
	left.add_child(_count)
	_show_count()
	# The slip grows upwards from the bottom, by as much as there is to say.
	var column := Kit.vbox(0)
	column.position = Vector2(640 - SLIP_WIDE / 2.0 - 27, 440)
	column.size = Vector2(SLIP_WIDE + 54, 266)
	column.alignment = BoxContainer.ALIGNMENT_END
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)
	var sheet := Kit.panel(Kit.FRAME, 10)
	sheet.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(sheet)
	_slip = Kit.vbox(3)
	sheet.add_child(_slip)
	buttons = Kit.vbox(8)
	buttons.position = Vector2(1062, 440)
	buttons.size = Vector2(192, 266)
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(buttons)
	if _kingdom.home_count() == 0:
		say("", [Story.ROSEMERE_EMPTY])
	else:
		say("", [Story.ROSEMERE_FULL if _kingdom.awake_count() == _kingdom.total() else Story.ROSEMERE_HINT])


func _show_count() -> void:
	var states := _shown.values()
	Music.play("town", Music.town_layers(float(states.count("awake")) / states.size()))
	_count.text = "%d home, %d awake" % [states.size() - states.count("away"), states.count("awake")]


## `picture` is somebody's id, "asleep" or "away", or "" for words alone.
func say(title: String, lines: Array, picture := "") -> void:
	Kit.clear(_slip)
	var column := _slip
	var wide := SLIP_WIDE
	if picture != "":
		var row := Kit.hbox(18)
		_slip.add_child(row)
		row.add_child(Painting.new().setup(picture, SLIP_PICTURE))
		column = Kit.vbox(3)
		column.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(column)
		wide -= BESIDE
	if title != "":
		column.add_child(Kit.title(title, 25, true))
	for i in lines.size():
		var words := Kit.prose(lines[i], 18, wide, Kit.TEXT if i == 0 else Kit.DIM, title == "")
		column.add_child(words)
	Motion.enter(_slip, 0.0, Vector2(0, 8))


## Whose hook this is.
func _on_picked(person: Dictionary) -> void:
	hurry()
	for id in _pictures:
		_pictures[id].choose(id == person["id"])
	var who := {"who": person["name"], "short": short_name(person)}
	match _shown[person["id"]]:
		"awake": say(person["name"], [person["home"], person["memory"]], person["id"])
		"asleep": say(person["name"], [Story.ROSEMERE_ASLEEP.format(who)], "asleep")
		_: say(Story.ROSEMERE_HOOK_NAME, [Story.ROSEMERE_HOOK], "away")


# ---------------------------------------------------------------- news

## Hangs up everybody in the news, one after another, and then emits `told`.
func tell() -> void:
	if _news.is_empty():
		say("", [Story.ROSEMERE_NO_NEWS])
		told.emit()
		return
	_waiting = create_tween()
	_waiting.tween_interval(0.9)
	_waiting.tween_callback(_tell_next)


func _tell_next() -> void:
	if _next >= _news.size():
		_finish()
		return
	var n: Dictionary = _news[_next]
	var state := "awake" if n["awake"] else "asleep"
	_hang_up(n, state)
	Sfx.play("fx_wake" if n["awake"] else "fx_sparkle")
	if n["awake"]: # a few petals from under their picture, and never over the face
		var p: Control = _pictures[n["person"]["id"]]
		for i in 9:
			_brush.petal(p.global_position + Vector2(randf() * p.size.x, p.size.y - 16.0), 0.15 + i * 0.08)
	var who := {"who": n["person"]["name"]}
	if n["awake"]:
		say(Story.ROSEMERE_WOKE.format(who), [n["person"]["home"]], n["person"]["id"])
	else:
		say(Story.ROSEMERE_CAME.format(who), [Story.ROSEMERE_CAME_TEXT], "asleep")
	_next += 1
	_waiting = create_tween()
	_waiting.tween_interval(BEAT[state])
	_waiting.tween_callback(_tell_next)


func _hang_up(n: Dictionary, state: String) -> void:
	_shown[n["person"]["id"]] = state
	_pictures[n["person"]["id"]].show_state(state)
	_show_count()


## Hangs up everybody who is left at once.
func hurry() -> void:
	if _waiting == null:
		return
	_waiting.kill()
	while _next < _news.size():
		_hang_up(_news[_next], "awake" if _news[_next]["awake"] else "asleep")
		_next += 1
	_finish()


func _finish() -> void:
	_waiting = null
	var woke := _news.filter(func(n): return n["awake"]).size()
	var slept := _news.size() - woke
	var title := ""
	if woke > 0 and slept > 0:
		title = "%d woke up, and %d came home asleep" % [woke, slept]
	elif woke > 0:
		title = "%s woke up" % (str(woke) if woke > 1 else _news[0]["person"]["name"])
	else:
		title = "%d came home asleep" % slept if slept > 1 else "%s came home, asleep" % _news[0]["person"]["name"]
	say(title, [Story.STAYS_HOME])
	told.emit()
