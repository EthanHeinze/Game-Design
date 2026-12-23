class_name SettingsPanel
extends CanvasLayer
## The settings, laid over whatever screen is showing. Every change is kept at once.

const LAYER := 5 # over the game, and under the last pass in Main
const WIDE := 300 # the column of switches and sliders

## Leaves the campaign for the title screen. Not set while there is nothing to leave.
static var to_title := Callable()
static var _open: SettingsPanel

var _sheet: VBoxContainer


## Opens over the scene that `from` is in, or closes if it is open already.
static func open(from: Node) -> void:
	if is_instance_valid(_open):
		_open._close()
		return
	_open = SettingsPanel.new()
	_open.layer = LAYER
	from.get_tree().root.add_child(_open)


func _ready() -> void:
	Sfx.play("deck_open")
	var shade := ColorRect.new()
	shade.color = Color(0.20, 0.15, 0.20, 0.72)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed:
			_close())
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var p := Kit.panel(Kit.FRAME, 20)
	center.add_child(p)
	_sheet = Kit.vbox(9)
	p.add_child(_sheet)
	_fill()
	shade.modulate.a = 0.0
	shade.create_tween().tween_property(shade, "modulate:a", 1.0, 0.15)
	Motion.enter(p, 0.0, Vector2(0, 26))
	get_viewport().size_changed.connect(_fill)


func _exit_tree() -> void:
	if _open == self:
		_open = null


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	Sfx.play("deck_close")
	queue_free()


func _fill() -> void:
	Kit.clear(_sheet)
	_sheet.add_child(Kit.title("Settings", 34, true))
	if Settings.can_fullscreen():
		_row("Full screen", "", _switch(Settings.is_fullscreen(), _go_full))
	else:
		_row("Full screen", "This page doesn't allow it. Pressing F11 may, on a computer.", null)
	_row("Sound", "", _slider(Settings.volume, func(v): Settings.volume = v, "confirm"))
	_row("Music", "", _slider(Settings.volume_music, func(v): Settings.volume_music = v))
	_row("Fights", "", _slider(Settings.volume_fights, func(v): Settings.volume_fights = v, "fx_slash"))
	_row("Cards and menus", "", _slider(Settings.volume_menus, func(v): Settings.volume_menus = v, "card_play"))
	_row("Fight speed", "", _pick(Settings.SPEEDS.keys(), Settings.speed, func(to): Settings.speed = to))
	_row("Screen shake", "On heavy hits.", _switch(Settings.shake, func(on): Settings.shake = on))
	_row("Reduced motion", "No wind, no shaking, and everybody stands still.", _switch(Settings.still, func(on): Settings.still = on))
	_row("Check before ending a turn", "If you could still play a card.", _switch(Settings.ask, func(on): Settings.ask = on))
	var foot := Kit.hbox(12, true)
	_sheet.add_child(foot)
	foot.add_child(Kit.button("Reset", func():
		Settings.reset()
		_fill.call_deferred(), 130))
	if to_title.is_valid():
		var leave := Kit.button("Save and quit to title", func():
			var go := to_title
			_close()
			go.call(), 260)
		leave.tooltip_text = "You will carry on from the last time you saw the map."
		foot.add_child(leave)
	foot.add_child(Kit.button("Done", _close, 130, "deck_close"))


## A browser takes a moment to answer, and may say no. Then the switch goes back to how things are.
func _go_full(on: bool) -> void:
	Settings.set_fullscreen(on)
	create_tween().tween_callback(_fill).set_delay(0.8)


func _row(title: String, detail: String, control: Control) -> void:
	var h := Kit.hbox(24)
	h.custom_minimum_size.y = 44
	_sheet.add_child(h)
	var words := Kit.vbox(0)
	words.custom_minimum_size.x = 390 if control != null else 390 + 24 + WIDE
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(words)
	words.add_child(Kit.label(title, 20))
	if detail != "":
		words.add_child(Kit.label(detail, 15, Kit.DIM))
	if control != null:
		control.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(control)


func _switch(on: bool, change: Callable) -> Control:
	return _pick(["Off", "On"], "On" if on else "Off", func(to: String): change.call(to == "On"))


## A few buttons side by side, with the chosen one pressed in.
func _pick(names: Array, chosen: String, change: Callable) -> Control:
	var row := Kit.hbox(6)
	row.custom_minimum_size.x = WIDE
	for n in names:
		var b := Kit.button(n, func():
			change.call(n)
			Settings.write()
			_fill.call_deferred(), 10)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 40
		b.add_theme_font_size_override("font_size", 17)
		if n != chosen:
			b.modulate = Color(1.0, 1.0, 1.0, 0.45)
		row.add_child(b)
	return row


## `sample` is a sound to judge the level by. Music needs none, because it is already playing.
func _slider(at: float, change: Callable, sample := "") -> Control:
	var row := Kit.hbox(12)
	row.custom_minimum_size.x = WIDE
	var s := HSlider.new()
	s.min_value = 0
	s.max_value = 100
	s.step = 5
	s.value = roundf(at * 100.0)
	s.custom_minimum_size = Vector2(230, 34)
	s.focus_mode = Control.FOCUS_NONE
	var groove := StyleBoxFlat.new()
	groove.bg_color = Color(0.80, 0.70, 0.55)
	groove.set_corner_radius_all(6)
	groove.content_margin_top = 6
	groove.content_margin_bottom = 6
	var full: StyleBoxFlat = groove.duplicate()
	full.bg_color = Color(0.86, 0.55, 0.16)
	s.add_theme_stylebox_override("slider", groove)
	s.add_theme_stylebox_override("grabber_area", full)
	s.add_theme_stylebox_override("grabber_area_highlight", full)
	var coin: Image = load("res://assets/icons/coin.png").get_image()
	if coin.is_compressed():
		coin.decompress()
	coin.resize(30, 30, Image.INTERPOLATE_LANCZOS)
	for state in ["grabber", "grabber_highlight", "grabber_disabled"]:
		s.add_theme_icon_override(state, ImageTexture.create_from_image(coin))
	var number := Kit.label("%d" % s.value, 19)
	number.custom_minimum_size.x = 44
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	s.value_changed.connect(func(v: float):
		number.text = "%d" % v
		change.call(v / 100.0))
	# Hear it once it is let go, not at every step on the way.
	s.drag_ended.connect(func(_moved):
		Settings.write()
		if sample != "":
			Sfx.play(sample))
	row.add_child(s)
	row.add_child(number)
	return row
