class_name CardView
extends Control
## One card: pixel frame (drawn at 2x), owner art, cost gem, text.
## Lifts on hover; dims when it can't be picked.

signal picked

const SIZE := Vector2(76, 104) * 2
const LIFT := 14.0
const INK := Color(0.16, 0.10, 0.20)

var _body: Control
var _enabled := true
var _selected := false


## `reason` says why the card can't be picked ("" if it can).
func setup(card: CardDef, reason := "", relay_ready := false, selected := false) -> CardView:
	custom_minimum_size = SIZE + Vector2(0, LIFT)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_PASS
	_enabled = reason == ""
	_selected = selected
	z_index = 1 if selected else 0
	tooltip_text = "\n".join(PackedStringArray([reason, card.glossary()])).strip_edges()

	_body = Control.new()
	_body.size = SIZE
	_body.position = Vector2(0, 0.0 if selected else LIFT)
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_body)
	_add_picture("ui/card_%s" % card.owner_id, Vector2.ZERO, SIZE)

	# Echoes show the foe they came from; everyone else shows the owner.
	var portrait := card.owner_id
	if card.owner_id == "echo":
		portrait = card.id.trim_prefix("echo_")
	if card.owner_id == "curse":
		_add_picture("icons/skull", Vector2(48, 21), Vector2(56, 56))
	else:
		_add_picture("sprites/%s" % portrait, Vector2(28, 17), Vector2(64, 64))
		_add_picture("icons/%s" % card.icon(), Vector2(97, 40), Vector2(42, 42))

	if card.owner_id != "curse":
		_add_picture("ui/cost_gem", Vector2(-4, -4), Vector2(30, 30))
		_add_text(str(card.cost), 25, INK, Rect2(-4, -5, 30, 30))
	_add_text(card.name, 19, Color(0.12, 0.42, 0.24) if card.upgraded else INK, Rect2(6, 87, SIZE.x - 12, 20))
	var desc := _add_text(card.text, 20, INK.lightened(0.1), Rect2(11, 107, SIZE.x - 22, 78), true)
	desc.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	desc.add_theme_constant_override("line_spacing", -3)

	if relay_ready and card.has_relay():
		_add_text("RELAY READY", 14, Color(0.72, 0.20, 0.10), Rect2(8, SIZE.y - 24, SIZE.x - 16, 14))
	else:
		var tag := PartyLibrary.member_name(card.owner_id).to_upper()
		_add_text(tag + ("  RARE" if card.rare else ""), 12, Color(0.45, 0.38, 0.33), Rect2(8, SIZE.y - 24, SIZE.x - 16, 14))

	if not _enabled:
		_body.modulate = Color(0.5, 0.48, 0.58)
	mouse_entered.connect(_on_hover.bind(true))
	mouse_exited.connect(_on_hover.bind(false))
	return self


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _enabled:
			picked.emit()


func _on_hover(on: bool) -> void:
	if not _enabled or _selected:
		return
	z_index = 1 if on else 0
	create_tween().tween_property(_body, "position:y", 0.0 if on else LIFT, 0.08)


func _add_picture(path: String, pos: Vector2, sz: Vector2) -> void:
	var t := Kit.picture(path, 1)
	t.position = pos
	t.size = sz
	_body.add_child(t)


func _add_text(text: String, font_size: int, color: Color, rect: Rect2, wrap := false) -> Label:
	var l := Label.new()
	# Must come before the text, or the label sizes itself to one long line.
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.position = rect.position
	l.size = rect.size
	_body.add_child(l)
	return l
