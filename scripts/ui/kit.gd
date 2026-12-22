class_name Kit
extends RefCounted
## Shared look: colours and small widget builders used by every screen.

const PANEL_ARCANE := preload("res://assets/ui/panel_arcane.png")
const PANEL_GOLD := preload("res://assets/ui/panel_gold.png")

const TEXT := Color(0.95, 0.91, 0.84)
const DIM := Color(0.74, 0.69, 0.76)
const GOLD := Color(0.96, 0.77, 0.32)
const DANGER := Color(1.0, 0.42, 0.42)
const BLUE := Color(0.55, 0.78, 1.0)
const ARCANE := Color(0.82, 0.52, 1.0)
const INK := Color(0.16, 0.08, 0.06)


static func panel(tex: Texture2D = PANEL_ARCANE, padding := 10) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", panel_box(tex, padding))
	return p


static func panel_box(tex: Texture2D, padding := 10) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.set_texture_margin_all(3)
	sb.set_content_margin_all(padding)
	return sb


static func label(text: String, font_size: int, color: Color = TEXT, centered := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if centered:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


## A label that wraps at `width`.
static func prose(text: String, font_size: int, width: int, color: Color = TEXT, centered := false) -> Label:
	var l := label(text, font_size, color, centered)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = width
	l.add_theme_constant_override("line_spacing", 4)
	return l


static func button(text: String, pressed: Callable, width := 170, sound := "click") -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 46)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 24)
	var fills := {
		"normal": Color(0.85, 0.55, 0.16), "hover": Color(0.96, 0.68, 0.22),
		"pressed": Color(0.70, 0.42, 0.10), "disabled": Color(0.35, 0.30, 0.36),
	}
	for state in fills:
		var sb := StyleBoxFlat.new()
		sb.bg_color = fills[state]
		sb.border_color = Color(0.11, 0.08, 0.15)
		sb.set_border_width_all(3)
		sb.border_width_bottom = 6
		sb.set_corner_radius_all(4)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		b.add_theme_stylebox_override(state, sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, INK)
	b.add_theme_color_override("font_disabled_color", Color(0.62, 0.58, 0.66))
	Motion.liven(b, sound)
	b.pressed.connect(pressed)
	return b


## Turns all sound off and on.
static func sound_button() -> Button:
	var b := button("", func(): pass, 44)
	b.custom_minimum_size.y = 36
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for state in ["normal", "hover", "pressed"]:
		var sb: StyleBox = b.get_theme_stylebox(state).duplicate()
		sb.set_content_margin_all(5)
		b.add_theme_stylebox_override(state, sb)
	var show_state := func():
		b.icon = load("res://assets/icons/sound_%s.png" % ("off" if Sfx.muted else "on"))
		b.tooltip_text = "Sound is %s" % ("off" if Sfx.muted else "on")
	show_state.call()
	b.pressed.connect(func():
		Sfx.set_muted(not Sfx.muted)
		show_state.call()
		Sfx.play("confirm"))
	return b


## A wide choice: bold title, and what it does underneath.
static func choice(title: String, detail: String, pressed: Callable, width: int, enabled := true, sound := "confirm") -> Control:
	var b := Button.new()
	b.disabled = not enabled
	b.custom_minimum_size = Vector2(width, 0)
	Motion.liven(b, sound, 1.025)
	b.pressed.connect(pressed)
	var normal := panel_box(PANEL_ARCANE)
	var hover := panel_box(PANEL_GOLD)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("disabled", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var v := vbox(4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.position = Vector2(16, 11)
	v.add_child(label(title, 24, GOLD))
	v.add_child(prose(detail, 21, width - 32))
	b.add_child(v)
	v.resized.connect(func(): b.custom_minimum_size.y = v.size.y + 22)
	if not enabled:
		b.modulate = Color(0.55, 0.52, 0.6)
	return b


static func picture(path: String, scale_factor: int) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://assets/%s.png" % path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = t.texture.get_size() * scale_factor
	t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## A passive item's picture. Hovering over it says what the item does.
static func item_icon(id: String, scale_factor: int) -> TextureRect:
	var t := picture("items/%s" % id, scale_factor)
	t.mouse_filter = Control.MOUSE_FILTER_PASS # clicks still reach the panel behind
	t.tooltip_text = "%s\n%s\n\"%s\"" % [ItemLibrary.ITEMS[id]["name"], ItemLibrary.describe(id), ItemLibrary.ITEMS[id]["lore"].replace("\"", "")]
	return t


static func hp_bar(hp: int, max_hp: int, fill: Color, width: int) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(width, 24)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.05, 0.12)
	bg.border_color = Color(0.11, 0.08, 0.15)
	bg.set_border_width_all(2)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill
	fg.border_color = fill.darkened(0.4)
	fg.border_width_bottom = 3
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fg)
	bar.max_value = max_hp
	bar.value = hp
	var l := label("%d / %d" % [hp, max_hp], 22, Color.WHITE, true)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.12))
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(l)
	return bar


## Slides a bar made by hp_bar() to a new value.
static func set_hp(bar: ProgressBar, hp: int) -> void:
	if bar.get_meta("hp", int(bar.value)) == hp:
		return # already there, or on its way
	bar.set_meta("hp", hp)
	bar.get_child(0).text = "%d / %d" % [hp, int(bar.max_value)]
	bar.step = 0.01 # so it slides instead of ticking
	if bar.is_inside_tree():
		bar.create_tween().tween_property(bar, "value", hp, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		bar.value = hp


## Counts a label's number up or down. `text` holds one %d.
static func count(l: Label, text: String, from: int, to: int) -> void:
	l.text = text % from
	l.create_tween().tween_method(func(n: float): l.text = text % roundi(n), float(from), float(to), 0.5) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


static func vbox(gap := 8, centered := false) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	if centered:
		v.alignment = BoxContainer.ALIGNMENT_CENTER
	return v


static func hbox(gap := 10, centered := false) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	if centered:
		h.alignment = BoxContainer.ALIGNMENT_CENTER
	return h


static func spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


## Fills the screen with an even margin.
static func screen(margin := 14) -> MarginContainer:
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, margin)
	return m


static func clear(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()


static func tooltip_theme() -> Theme:
	var t := Theme.new()
	t.set_stylebox("panel", "TooltipPanel", panel_box(PANEL_GOLD, 8))
	t.set_font_size("font_size", "TooltipLabel", 18)
	t.set_color("font_color", "TooltipLabel", TEXT)
	return t
