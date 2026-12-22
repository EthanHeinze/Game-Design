class_name MapView
extends Control
## The act map: rooms in columns from left to right, joined by paths.

signal room_picked(lane: int)

const ICONS := {"fight": "sword", "elite": "skull", "event": "scroll", "rest": "fire_camp", "shop": "coins", "boss": "crown"}
const NAMES := {"event": "Encounter", "rest": "Campfire", "shop": "Pedlar"}
const HINTS := {
	"fight": "A fight. Win silver, then release or bind the spirit.",
	"elite": "A hard fight. A party member also learns a trait.",
	"event": "Something on the road. There's always a choice.",
	"rest": "Heal the party, or upgrade a card.",
	"shop": "Buy cards, remove cards, or pay for a hot meal.",
	"boss": "The end of this act. A party member also learns a trait.",
}
const ROOM := Vector2(68, 62)
const COLUMN_TIME := 0.07
const WALK_TIME := 0.42

var _run: RunState
## How many columns of paths have been drawn in so far.
var _revealed := 0.0
## Lane being walked to, or -1, and how far along we are.
var _heading := -1
var _walked := 0.0


func setup(run: RunState) -> MapView:
	_run = run
	custom_minimum_size = Vector2(1220, 360)
	var open := run.open_lanes()
	for c in RunState.COLUMNS:
		for l in RunState.LANES:
			var room = run.map[c][l]
			if room == null:
				continue
			var can_enter: bool = c == run.column + 1 and l in open
			var here: bool = c == run.column and l == run.lane
			_add_room(room, c, l, can_enter, here)
	var tw := create_tween()
	tw.tween_method(func(v: float):
		_revealed = v
		queue_redraw(), 0.0, float(RunState.COLUMNS), COLUMN_TIME * RunState.COLUMNS).set_delay(0.1)
	return self


## Walks the party to the room, then enters it.
func _walk(lane: int) -> void:
	if _heading >= 0:
		return
	_heading = lane
	Sfx.play("footsteps")
	var tw := create_tween()
	tw.tween_method(func(v: float):
		_walked = v
		queue_redraw(), 0.0, 1.0, WALK_TIME).set_trans(Tween.TRANS_SINE)
	await tw.finished
	room_picked.emit(lane)


func _center(c: int, l: int) -> Vector2:
	return Vector2(100 + c * 204, 52 + l * 118)


func _add_room(room: Dictionary, c: int, l: int, can_enter: bool, here: bool) -> void:
	var b := Button.new()
	b.icon = load("res://assets/icons/%s.png" % ICONS[room["type"]])
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.size = ROOM
	b.position = _center(c, l) - ROOM / 2
	b.disabled = not can_enter
	b.tooltip_text = HINTS[room["type"]]
	var normal := Kit.panel_box(Kit.PAPER_LIT if can_enter or here else Kit.PAPER_THIN, 7)
	var hover := Kit.panel_box(Kit.PAPER_LIT, 3)
	for state in ["normal", "disabled"]:
		b.add_theme_stylebox_override(state, normal)
	for state in ["hover", "pressed"]:
		b.add_theme_stylebox_override(state, hover)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("icon_disabled_color", Color.WHITE)
	Motion.liven(b, "click", 1.12)
	b.pressed.connect(_walk.bind(l))
	add_child(b)
	var m := Motion.of(b)
	m.zoom = 0.0
	m.settle(0.3, 0.1 + c * COLUMN_TIME)

	var title: String = NAMES.get(room["type"], "")
	if title == "":
		title = FoeLibrary.FOES[room["id"]]["name"]
	var name_l := Kit.label("You are here" if here else title, 16, Kit.GOLD if can_enter or here else Kit.DIM, true)
	name_l.size = Vector2(196, 20)
	name_l.position = _center(c, l) + Vector2(-98, ROOM.y / 2 + 2)
	add_child(name_l)
	name_l.modulate.a = 0.0
	name_l.create_tween().tween_property(name_l, "modulate:a", 1.0, 0.2).set_delay(0.2 + c * COLUMN_TIME)
	if not can_enter and not here:
		b.modulate = Color(1, 1, 1, 0.45) if c <= _run.column else Color(1, 1, 1, 0.88)
	if can_enter:
		var tw := b.create_tween().set_loops()
		tw.tween_property(b, "modulate", Color(1.12, 1.10, 1.02), 0.7)
		tw.tween_property(b, "modulate", Color.WHITE, 0.7)


func _draw() -> void:
	for c in RunState.COLUMNS - 1:
		var drawn := clampf(_revealed - c, 0.0, 1.0)
		if drawn == 0.0:
			break
		for l in RunState.LANES:
			for n in _run.map[c][l]["next"]:
				var on_path: bool = c == _run.column and l == _run.lane
				var color := Kit.GOLD if on_path else Color(0.50, 0.36, 0.24, 0.22 if c < _run.column else 0.6)
				var from := _center(c, l) + Vector2(ROOM.x / 2 + 6, 0)
				var to := _center(c + 1, n) - Vector2(ROOM.x / 2 + 6, 0)
				_draw_trail(from, to, drawn, color)
	if _heading >= 0:
		var to := _center(_run.column + 1, _heading) - Vector2(ROOM.x / 2, 0)
		var from := Vector2(0, to.y) if _run.column < 0 else _center(_run.column, _run.lane) + Vector2(ROOM.x / 2, 0)
		var at := from.lerp(to, _walked)
		var step := Vector2(0, -absf(sin(_walked * PI * 4.0)) * 9.0)
		_draw_trail(from, to, _walked, Kit.DANGER, 5.0)
		draw_circle(at + Vector2(0, 7), 7.0, Color(Kit.INK, 0.25))
		draw_circle(at + step, 11.0, Kit.INK, true, -1.0, true)
		draw_circle(at + step, 8.5, Kit.SUNNY, true, -1.0, true)


## A line of brush dabs that wanders a little on its way, like a path on a hand-drawn map.
func _draw_trail(from: Vector2, to: Vector2, drawn: float, color: Color, width := 4.0) -> void:
	var across := (to - from).normalized().orthogonal() * (7.0 if to.y >= from.y else -7.0)
	var dabs := int(from.distance_to(to) / 15.0)
	for i in dabs + 1:
		var t := float(i) / dabs
		if t > drawn:
			break
		var along := from.lerp(to, t) + across * sin(t * TAU)
		draw_circle(along, width * (0.75 + 0.25 * sin(i * 2.7)), color, true, -1.0, true)
