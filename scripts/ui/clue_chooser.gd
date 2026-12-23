class_name ClueChooser
extends ColorRect
## The four things to try, with everything seen so far beside them. The foe stays lit while it is open.

signal picked(index: int)
signal closed

## Sits in the space to the left of the foe.
const ROOM := Rect2(0, 0, 934, 560)
const ACTS_WIDE := 370
const SEEN_WIDE := 316

var _seen: VBoxContainer
var _done := false


## `options` are CombatState.reach_options(), and `clues` those that have been shown.
func setup(options: Array, clues: Array, shade: Color, z: int) -> ClueChooser:
	color = shade
	top_level = true
	z_index = z
	size = Vector2(1280, 720)
	gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			close())
	var center := CenterContainer.new()
	center.position = ROOM.position
	center.size = ROOM.size
	center.z_index = 5 # over a card that has been picked out
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var sheet := Kit.panel(Kit.FRAME, 16)
	center.add_child(sheet)
	var v := Kit.vbox(10)
	sheet.add_child(v)
	var title := Kit.title("How will you reach them?", 30, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	var h := Kit.hbox(20)
	v.add_child(h)
	var acts := Kit.vbox(8, true)
	h.add_child(acts)
	for option in options:
		acts.add_child(_act(option))
	var right := Kit.vbox(8)
	right.custom_minimum_size.x = SEEN_WIDE
	h.add_child(right)
	right.add_child(Kit.label("What you have seen", 17, Kit.GOLD, true))
	_seen = Kit.vbox(10)
	right.add_child(_seen)
	show_clues(clues)
	v.add_child(Kit.label("It costs 1 Energy, once a turn. If you are wrong, its hits deal 1 more.", 16, Kit.DIM, true))
	v.add_child(Kit.button("Not yet", close, 150, "back"))
	return self


func _ready() -> void:
	Sfx.play("page")
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.14)
	Motion.enter(get_child(0), 0.0, Vector2(0, 22))


func show_clues(clues: Array) -> void:
	Kit.clear(_seen)
	if clues.is_empty():
		_seen.add_child(Kit.label("Nothing yet.", 17, Kit.DIM, true))
	for clue in clues:
		var row := Kit.hbox(8)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_seen.add_child(row)
		var by: String = clue["by"]
		if by != "":
			row.add_child(ClueFace.new().setup(by, 36))
		var words := Kit.vbox(0)
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(words)
		if by != "":
			words.add_child(Kit.label(ClueFace.saw(by), 15, ClueSlip.ink(by)))
		words.add_child(Kit.prose(clue["line"], 17, SEEN_WIDE - (44 if by != "" else 0)))


func close() -> void:
	if not _done:
		closed.emit()
		_go()


func _pick(index: int) -> void:
	if not _done:
		picked.emit(index)
		_go()


func _go() -> void:
	_done = true
	mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	Motion.fade_out(self, 0.12).finished.connect(queue_free)


func _act(option: Dictionary) -> Button:
	var b := Kit.button(option["act"], _pick.bind(option["index"]), ACTS_WIDE, "confirm")
	b.disabled = option["tried"]
	if option["tried"]:
		b.tooltip_text = "You have tried this."
		b.draw.connect(func():
			var across := b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x
			var middle := b.size / 2
			b.draw_line(middle - Vector2(across / 2 + 8, -2), middle + Vector2(across / 2 + 8, -3), Color(Kit.DANGER, 0.85), 3.0, true))
	return b
