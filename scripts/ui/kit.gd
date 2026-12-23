class_name Kit
extends RefCounted
## Shared look: colours and small widget builders used by every screen.

const PAPER := preload("res://assets/ui/paper.png")
const PAPER_LIT := preload("res://assets/ui/paper_lit.png")
const FRAME := preload("res://assets/ui/frame.png") # for the one sheet a screen is about
const TITLE_FONT := preload("res://assets/fonts/KaiseiDecol-Bold.ttf")

# Inks, for writing on paper.
const TEXT := Color(0.24, 0.16, 0.12)
const DIM := Color(0.46, 0.37, 0.30)
const GOLD := Color(0.62, 0.31, 0.07)
const DANGER := Color(0.72, 0.13, 0.12)
const BLUE := Color(0.12, 0.35, 0.58)
const ARCANE := Color(0.46, 0.22, 0.60)
const INK := Color(0.22, 0.13, 0.10)
# Paints, for writing straight onto the scenery. These always get a dark outline.
const CREAM := Color(1.0, 0.97, 0.88)
const SUNNY := Color(1.0, 0.85, 0.42)
const CORAL := Color(1.0, 0.60, 0.50)
const SKY := Color(0.70, 0.90, 1.0)
const LEAF := Color(0.70, 0.96, 0.58)


static func panel(tex: Texture2D = PAPER, padding := 14) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", panel_box(tex, padding))
	return p


static func panel_box(tex: Texture2D, padding := 14) -> StyleBox:
	var sb := Framed.new().setup(tex, 62.0)
	if tex == FRAME:
		padding += 8 # inside the wood
	sb.set_content_margin_all(padding)
	sb.content_margin_left = padding + 5
	sb.content_margin_right = padding + 5
	return sb


## The four looks of something round-ended: "button", or "disc" for a round one with a picture in it.
static func wear(b: Button, shape: String, padding: float) -> void:
	for state in ["normal", "hover", "pressed", "disabled"]:
		var sb := Framed.new().setup(load("res://assets/ui/%s_%s.png" % [shape, state]))
		sb.set_content_margin_all(padding)
		if shape == "button":
			sb.content_margin_top = 6 if state != "pressed" else 9
			sb.content_margin_bottom = 9 if state != "pressed" else 6
		b.add_theme_stylebox_override(state, sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


## Writing that sits on the scenery instead of on paper.
static func painted(text: String, font_size: int, color: Color = CREAM, centered := true) -> Label:
	return outlined(label(text, font_size, color, centered), maxi(6, int(font_size * 0.32)))


static func outlined(l: Label, width: int) -> Label:
	l.add_theme_constant_override("outline_size", width)
	l.add_theme_color_override("font_outline_color", Color(0.20, 0.12, 0.16, 0.92))
	return l


## A title in the storybook hand. On scenery it is painted, on paper it is inked.
static func title(text: String, font_size: int, on_paper := false) -> Label:
	var l := label(text, font_size, GOLD) if on_paper else painted(text, font_size)
	l.add_theme_font_override("font", TITLE_FONT)
	return l


## A slip of paper with a few lines on it.
static func note(text: String, font_size: int, width: int) -> Control:
	var p := panel(FRAME, 14)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.add_child(prose(text, font_size, width, TEXT, true))
	return p


static func label(text: String, font_size: int, color: Color = TEXT, centered := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if centered:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


## A label that wraps at `width`.
static func prose(text: String, font_size: int, width: int, color: Color = TEXT, centered := false) -> Label:
	var l := label(text, font_size, color, centered)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = width
	l.add_theme_constant_override("line_spacing", -1)
	return l


static func button(text: String, pressed: Callable, width := 170, sound := "click") -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 46)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 20)
	wear(b, "button", 18)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, INK)
	b.add_theme_color_override("font_disabled_color", Color(0.45, 0.40, 0.38))
	Motion.liven(b, sound)
	b.pressed.connect(pressed)
	return b


## Opens the settings, from any screen.
static func settings_button() -> Button:
	var b := button("", func(): pass, 44)
	b.pressed.connect(func(): SettingsPanel.open(b))
	b.custom_minimum_size.y = 44
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wear(b, "disc", 9)
	b.icon = load("res://assets/icons/gear.png")
	b.tooltip_text = "Settings"
	return b


## A wide choice: bold title, and what it does underneath.
static func choice(title: String, detail: String, pressed: Callable, width: int, enabled := true, sound := "confirm") -> Control:
	var b := Button.new()
	b.disabled = not enabled
	b.custom_minimum_size = Vector2(width, 0)
	Motion.liven(b, sound, 1.025)
	b.pressed.connect(pressed)
	var normal := panel_box(PAPER)
	var hover := panel_box(PAPER_LIT)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("disabled", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var v := vbox(4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.position = Vector2(18, 12)
	v.add_child(label(title, 21, GOLD))
	v.add_child(prose(detail, 18, width - 36))
	b.add_child(v)
	v.resized.connect(func(): b.custom_minimum_size.y = v.size.y + 25)
	if not enabled:
		b.modulate = Color(0.80, 0.76, 0.78, 0.92)
	return b


## A picture `tall` pixels high.
static func picture(path: String, tall: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://assets/%s" % (path if path.get_extension() != "" else path + ".png"))
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = t.texture.get_size() * (tall / t.texture.get_height())
	t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## The picture beside a page of story. Anybody in it is alive, and looks towards the words.
static func illustration(path: String, tall: float) -> Control:
	if not path.begins_with("people/"):
		return picture(path, tall * 0.7)
	var id := path.trim_prefix("people/")
	var hero := not FoeLibrary.FOES.has(id)
	var a := Actor.new().setup(id, tall / (42.0 if hero else 52.0)).indoors()
	return a if hero else a.face_other_way()


## A passive item's picture. Hovering over it says what the item does.
static func item_icon(id: String, tall: float) -> TextureRect:
	var t := picture("items/%s" % id, tall)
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
	fill = fill.lerp(Color(0.80, 0.62, 0.42), 0.22) # mixed on the same palette as everything else
	bg.bg_color = Color(0.36, 0.27, 0.24)
	bg.border_color = INK
	bg.set_border_width_all(2)
	bg.set_corner_radius_all(9)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill
	fg.border_color = INK
	fg.set_border_width_all(2)
	fg.set_corner_radius_all(9)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fg)
	bar.max_value = max_hp
	bar.value = hp
	# The part about to be lost: see warn_hp().
	var loss := Panel.new()
	var chunk := StyleBoxFlat.new()
	chunk.bg_color = Color(1.0, 0.93, 0.80)
	chunk.set_corner_radius_all(6)
	loss.add_theme_stylebox_override("panel", chunk)
	loss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loss.offset_top = 4
	loss.offset_bottom = -4
	loss.anchor_bottom = 1.0
	loss.visible = false
	bar.add_child(loss)
	var l := outlined(label("%d / %d" % [hp, max_hp], 19, Color.WHITE, true), 7)
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.set_meta("words", l)
	# What has just been lost, for a moment: see set_hp().
	var gone := Panel.new()
	gone.add_theme_stylebox_override("panel", chunk)
	gone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gone.offset_top = 4
	gone.offset_bottom = -4
	gone.anchor_bottom = 1.0
	gone.visible = false
	bar.set_meta("gone", gone)
	bar.add_child(gone)
	bar.add_child(l)
	return bar


## Slides a bar made by hp_bar() to a new value.
static func set_hp(bar: ProgressBar, hp: int) -> void:
	if bar.get_meta("hp", int(bar.value)) == hp:
		return # already there, or on its way
	var before: int = bar.get_meta("hp", int(bar.value))
	bar.set_meta("hp", hp)
	bar.get_meta("words").text = "%d / %d" % [hp, int(bar.max_value)]
	bar.step = 0.01 # so it slides instead of ticking
	if bar.is_inside_tree():
		if hp < before:
			_leave_gone(bar, hp, before)
		# A blow takes it at once. Healing fills it.
		bar.create_tween().tween_property(bar, "value", hp, 0.12 if hp < before else 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		bar.value = hp


## The piece of the bar that was just lost stays pale for a moment, and then drains away. Blows in a row add up.
static func _leave_gone(bar: ProgressBar, hp: int, before: int) -> void:
	var gone: Panel = bar.get_meta("gone")
	if gone.has_meta("going"):
		gone.get_meta("going").kill()
	gone.anchor_right = maxf(before / bar.max_value, gone.anchor_right if gone.visible else 0.0)
	gone.anchor_left = hp / bar.max_value
	gone.offset_left = 0
	gone.offset_right = -3
	gone.visible = true
	var tw := gone.create_tween()
	tw.tween_interval(0.35)
	tw.tween_property(gone, "anchor_right", gone.anchor_left, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_callback(gone.hide)
	gone.set_meta("going", tw)


## Makes the last `loss` of the HP on a bar blink, because it is about to go.
static func warn_hp(bar: ProgressBar, hp: int, loss: int) -> void:
	var chunk: Panel = bar.get_child(0)
	if bar.has_meta("blink"):
		bar.get_meta("blink").kill()
		bar.remove_meta("blink")
	chunk.visible = loss > 0 and hp > 0
	if not chunk.visible:
		return
	chunk.anchor_left = maxf(hp - loss, 0.0) / bar.max_value
	chunk.anchor_right = hp / bar.max_value
	chunk.offset_left = 3 if loss >= hp else 0
	chunk.offset_right = -3 if hp >= bar.max_value else 0
	chunk.modulate.a = 0.85
	var tw := chunk.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	tw.tween_property(chunk, "modulate:a", 0.25, 0.5)
	tw.tween_property(chunk, "modulate:a", 0.85, 0.5)
	bar.set_meta("blink", tw)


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
	t.set_stylebox("panel", "TooltipPanel", panel_box(PAPER, 12))
	t.set_font_size("font_size", "TooltipLabel", 17)
	t.set_color("font_color", "TooltipLabel", TEXT)
	return t
