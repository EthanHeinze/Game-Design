class_name CardView
extends Control
## One card: its own painting behind a paper frame, with its cost, icon and rules.
## Lifts on hover or when selected; dims when it can't be picked.

## Room for the rules, in pixels.
const RULES_TALL := 74
## And for the name, across.
const TITLE_WIDE := 122.0

signal picked
## The pointer has come over it, or gone.
signal pointed(on: bool)

const SIZE := Vector2(76, 104) * 2
const LIFT := 14.0
const CHOSEN_Z := 22 # above the shade that falls while an ally is being chosen
const INK := Kit.INK

var _body: Control
var _enabled := true
var _selected := false
var _hovered := false
var _relay := false
var _tag: Label
var _rules: RichTextLabel
var _plain := ""
## All the damage the card would do, on a wax seal.
var _seal: PanelContainer
var _moving: Tween
var _bobbing: Tween


## `reason` says why the card can't be picked ("" if it can).
func setup(card: CardDef, reason := "", relay_ready := false, selected := false) -> CardView:
	custom_minimum_size = SIZE + Vector2(0, LIFT)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_PASS

	_body = Control.new()
	_body.size = SIZE
	_body.pivot_offset = Vector2(SIZE.x / 2, SIZE.y)
	_body.position = Vector2(0, 0.0 if selected else LIFT)
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_body)
	_add_picture("cards/%s.webp" % card.id, Vector2(10, 9), Vector2(132, 78))
	_add_picture("ui/card_%s" % card.owner_id, Vector2.ZERO, SIZE)
	if card.owner_id != "curse":
		_add_picture("icons/%s" % card.icon(), Vector2(104, 50), Vector2(32, 32))

	if card.owner_id != "curse":
		_add_picture("icons/coin", Vector2(-7, -7), Vector2(42, 42))
		_add_text(str(card.cost), 24, INK, Rect2(-6, -7, 38, 38))
	var title := _add_text(card.name, 16, Color(0.10, 0.38, 0.18) if card.upgraded else INK, Rect2(6, 89, SIZE.x - 12, 20))
	title.ready.connect(_fit_title.bind(title))
	_add_rules(card.text)

	_tag = _add_text("", 12, INK, Rect2(8, SIZE.y - 30, SIZE.x - 16, 14))
	_set_state(card, reason, relay_ready, selected)
	_body.modulate = _shade()
	mouse_entered.connect(_on_hover.bind(true))
	mouse_exited.connect(_on_hover.bind(false))
	return self


## Shows a card already on screen in a new state, easing into it.
func update_state(card: CardDef, reason: String, relay_ready: bool, selected: bool) -> void:
	var was_relay := _relay
	_set_state(card, reason, relay_ready, selected)
	create_tween().tween_property(_body, "modulate", _shade(), 0.15)
	_rest()
	if _relay and not was_relay and _enabled:
		_bounce(1.04)


func _set_state(card: CardDef, reason: String, relay_ready: bool, selected: bool) -> void:
	_enabled = reason == ""
	_selected = selected
	_relay = relay_ready and card.has_relay()
	tooltip_text = "\n".join(PackedStringArray([reason, card.glossary()])).strip_edges()
	_tag.text = "RELAY READY" if _relay else PartyLibrary.member_name(card.owner_id).to_upper() + ("  RARE" if card.rare else "")
	_tag.add_theme_font_size_override("font_size", 13 if _relay else 11)
	_tag.add_theme_color_override("font_color", Color(0.72, 0.20, 0.10) if _relay else Color(0.45, 0.38, 0.33))
	if _bobbing != null:
		_bobbing.kill()
		_bobbing = null
	if selected and is_inside_tree():
		# A chosen card floats while it waits for its target.
		_bobbing = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		_bobbing.tween_property(_body, "position:y", -5.0, 0.45)
		_bobbing.tween_property(_body, "position:y", 1.0, 0.45)


func _shade() -> Color:
	return Color.WHITE if _enabled else Color(0.66, 0.62, 0.66)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _enabled:
			_bounce(0.93)
			picked.emit()
		else:
			Sfx.play("denied")
			var tw := create_tween()
			tw.tween_method(func(t: float): _body.position.x = sin(t * 18.0) * 6.0 * (1.0 - t), 0.0, 1.0, 0.25)


func _on_hover(on: bool) -> void:
	pointed.emit(on)
	_hovered = on and not Sfx.on_touch() # a finger leaves its last position behind, on whichever card slides there
	if not _enabled or _selected:
		return
	_rest()
	if _hovered:
		_bounce(1.04)
		Sfx.hover("card_hover")


## Eases to where the card should sit: up if hovered or selected, down otherwise.
func _rest() -> void:
	var up := _selected or (_hovered and _enabled)
	z_index = CHOSEN_Z if _selected else 1 if up else 0
	if _moving != null:
		_moving.kill()
	if _bobbing != null:
		return
	_moving = create_tween()
	_moving.tween_property(_body, "position:y", 0.0 if up else LIFT, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _bounce(from: float) -> void:
	_body.scale = Vector2.ONE * from
	create_tween().tween_property(_body, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Makes a long name smaller, so it stays on the paper.
func _fit_title(title: Label) -> void:
	var font := title.get_theme_font("font")
	var size_now := title.get_theme_font_size("font_size")
	while size_now > 12 and font.get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_now).x > TITLE_WIDE:
		size_now -= 1
	title.add_theme_font_size_override("font_size", size_now)


func _add_picture(path: String, pos: Vector2, sz: Vector2) -> void:
	var t := Kit.picture(path, sz.y)
	t.custom_minimum_size = Vector2.ZERO
	t.position = pos
	t.size = sz
	_body.add_child(t)


## Rules text, with its numbers larger and in red so they read at a glance.
func _add_rules(text: String) -> void:
	var r := RichTextLabel.new()
	_rules = r
	r.bbcode_enabled = true
	r.scroll_active = false
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_font_size_override("normal_font_size", 15)
	r.add_theme_color_override("default_color", INK.lightened(0.1))
	r.add_theme_constant_override("line_separation", -4)
	r.position = Vector2(15, 108)
	r.size = Vector2(SIZE.x - 30, 80)
	_body.add_child(r)
	_write_rules(text)
	ready.connect(_fit_rules)


func _write_rules(text: String) -> void:
	_plain = text
	if is_inside_tree():
		_fit_rules()


## Writes the rules as large as they will go without running into the owner's name below.
func _fit_rules() -> void:
	# A number stays on the same line as the word before it.
	var text := RegEx.create_from_string(" (?=[(]?[+x↑↓]?\\d)").sub(_plain, "\u00a0", true)
	for smaller in 4:
		_rules.add_theme_font_size_override("normal_font_size", 15 - smaller)
		var number := 20 - 2 * smaller
		var t := RegEx.create_from_string("(^|[^↑↓\\d])([+x]?\\d+)").sub(text, "$1[font_size=%d][color=#a3172b]$2[/color][/font_size]" % number, true)
		# Numbers that something in the fight has raised are green, and lowered ones are violet.
		t = RegEx.create_from_string("↑(\\d+)").sub(t, "[font_size=%d][color=#14752f]$1[/color][/font_size]" % (number + 2), true)
		t = RegEx.create_from_string("↓(\\d+)").sub(t, "[font_size=%d][color=#6a4c9c]$1[/color][/font_size]" % number, true)
		_rules.text = "[center]%s[/center]" % t
		if _rules.get_content_height() <= RULES_TALL:
			break


## Shows what the card would do in the fight as it stands. `now` comes from CombatState.preview_card().
func show_damage(card: CardDef, now: Dictionary) -> void:
	_write_rules(CardDef.describe(card.effects, PartyLibrary.member_name(card.owner_id), card.fades, now["hits"]) if card.owner_id != "curse" else card.text)
	var total: int = now["total"]
	if total == 0:
		if _seal != null:
			_seal.visible = false
		return
	if _seal == null:
		_seal = PanelContainer.new()
		_seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var row := Kit.hbox(1, true)
		_seal.add_child(row)
		row.add_child(Kit.picture("icons/sword", 24))
		row.add_child(Kit.outlined(Kit.label("", 25, Color.WHITE), 7))
		_body.add_child(_seal)
	_seal.visible = true
	var words: Label = _seal.get_child(0).get_child(1)
	var before := words.text
	words.text = str(total)
	var wax := StyleBoxFlat.new()
	wax.bg_color = Color(0.93, 0.62, 0.12) if now["kills"] else Color(0.74, 0.18, 0.17)
	wax.border_color = Color(1.0, 0.95, 0.80)
	wax.set_border_width_all(2)
	wax.set_corner_radius_all(15)
	wax.content_margin_left = 5
	wax.content_margin_right = 8
	wax.shadow_color = Color(0.1, 0.05, 0.1, 0.35)
	wax.shadow_size = 3
	_seal.add_theme_stylebox_override("panel", wax)
	_seal.reset_size()
	_seal.position = Vector2(-8, 46) # on the left, where the next card in the hand never covers it
	if before != "" and before != words.text:
		Motion.pop(_seal, 1.25)
	if now["kills"]:
		tooltip_text = "This would finish the fight.\n" + tooltip_text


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
