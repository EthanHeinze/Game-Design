class_name CardView
extends Control
## One card in hand: pixel frame (drawn at 2x), owner art, cost gem, text.
## Lifts on hover; dims when it can't be played.

signal played

const SCALE := 2
const SIZE := Vector2(64, 88) * SCALE
const INK := Color(0.16, 0.10, 0.20)

var _body: Control
var _playable := true


func setup(card: CardDef, owner_name: String, reason: String) -> void:
	custom_minimum_size = SIZE + Vector2(0, 16)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_STOP
	_playable = reason == ""
	tooltip_text = reason if reason != "" else _glossary(card.text)

	_body = Control.new()
	_body.size = SIZE
	_body.position = Vector2(0, 16)
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_body)

	_body.add_child(_tex("res://assets/ui/card_%s.png" % card.owner_id, Vector2.ZERO, SIZE))
	var art := _tex("res://assets/sprites/%s.png" % card.owner_id, Vector2(32, 18), Vector2(64, 64))
	_body.add_child(art)

	_body.add_child(_tex("res://assets/ui/cost_gem.png", Vector2(-4, -4), Vector2(24, 24)))
	var cost := _label(str(card.cost), 18, INK)
	cost.position = Vector2(-4, -5)
	cost.size = Vector2(24, 24)
	cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cost.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_body.add_child(cost)

	var title := _label(card.name, 15, INK)
	title.position = Vector2(8, 91)
	title.size = Vector2(SIZE.x - 16, 18)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(title)

	var desc := _label(card.text, 12, INK.lightened(0.12))
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(SIZE.x - 22, 0)
	desc.max_lines_visible = 3
	_body.add_child(desc)
	desc.position = Vector2(11, 110)
	desc.size = Vector2(SIZE.x - 22, 50)

	var who := _label(owner_name.to_upper(), 9, Color(0.45, 0.38, 0.33))
	who.position = Vector2(8, SIZE.y - 15)
	who.size = Vector2(SIZE.x - 16, 10)
	who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(who)

	if not _playable:
		_body.modulate = Color(0.5, 0.48, 0.58)
	mouse_entered.connect(_on_hover.bind(true))
	mouse_exited.connect(_on_hover.bind(false))


func _glossary(text: String) -> String:
	var notes := PackedStringArray()
	if text.contains("Taunt"):
		notes.append("Taunt: single-target attacks hit this ally until the enemy acts.")
	if text.contains("Block"):
		notes.append("Block: absorbs damage. Clears at the start of your turn.")
	if text.contains("Targeted"):
		notes.append("Targeted ally: whoever the enemy's next attack is aimed at.")
	return "\n".join(notes)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _playable:
			played.emit()


func _on_hover(on: bool) -> void:
	if not _playable:
		return
	var tw := create_tween()
	tw.tween_property(_body, "position:y", 0.0 if on else 16.0, 0.08)


func _tex(path: String, pos: Vector2, sz: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.position = pos
	t.size = sz
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _label(text: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
