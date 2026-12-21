extends Control
## Combat screen: swirling backdrop, party on the left, enemy on the right,
## hand along the bottom, battle log on the side, CRT pass over everything.
## Built in code so the layout stays easy to change while the design moves.

const SWIRL := preload("res://shaders/swirl_background.gdshader")
const CRT := preload("res://shaders/crt_overlay.gdshader")
const PANEL_ARCANE := preload("res://assets/ui/panel_arcane.png")
const PANEL_GOLD := preload("res://assets/ui/panel_gold.png")

const TEXT := Color(0.95, 0.91, 0.84)
const GOLD := Color(0.96, 0.77, 0.32)
const DANGER := Color(1.0, 0.36, 0.36)
const BLOCK_BLUE := Color(0.55, 0.78, 1.0)
const HP_COLORS := {
	"warden": Color(0.30, 0.50, 0.92),
	"striker": Color(0.88, 0.30, 0.30),
	"mender": Color(0.33, 0.78, 0.47),
	"colossus": Color(0.75, 0.40, 1.0),
}

var combat: CombatState

var _party_box: HBoxContainer
var _enemy_name: Label
var _enemy_hp: ProgressBar
var _enemy_hp_label: Label
var _intent_label: Label
var _hand_box: HBoxContainer
var _energy_label: Label
var _piles_label: Label
var _end_turn_button: Button
var _log_text: RichTextLabel
var _result_panel: PanelContainer
var _result_label: Label


func _ready() -> void:
	_build_layout()
	_new_combat()


func _new_combat() -> void:
	combat = CombatState.new()
	combat.changed.connect(_refresh)
	combat.log_added.connect(_on_log)
	combat.combat_ended.connect(_on_combat_ended)
	combat.setup(
		StarterContent.make_party(),
		StarterContent.make_starter_deck(),
		StarterContent.make_enemy(),
		StarterContent.make_enemy_pattern())
	_log_text.clear()
	_result_panel.visible = false
	combat.start()


# ------------------------------------------------------------------ layout

func _build_layout() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg_mat := ShaderMaterial.new()
	bg_mat.shader = SWIRL
	bg.material = bg_mat
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	add_child(margin)
	var root := HBoxContainer.new()
	root.add_theme_constant_override("separation", 14)
	margin.add_child(root)

	var main := VBoxContainer.new()
	main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 8)
	root.add_child(main)

	# Battlefield: party left, enemy right
	var field := HBoxContainer.new()
	field.custom_minimum_size = Vector2(0, 300)
	main.add_child(field)
	_party_box = HBoxContainer.new()
	_party_box.add_theme_constant_override("separation", 10)
	_party_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_party_box.size_flags_vertical = Control.SIZE_SHRINK_END
	field.add_child(_party_box)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field.add_child(spacer)
	field.add_child(_build_enemy())

	# Info row
	var info := HBoxContainer.new()
	info.add_theme_constant_override("separation", 18)
	main.add_child(info)
	_energy_label = _label(24, GOLD)
	info.add_child(_energy_label)
	_piles_label = _label(16, TEXT.darkened(0.2))
	_piles_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_piles_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.add_child(_piles_label)
	_end_turn_button = _gold_button("End Turn")
	_end_turn_button.pressed.connect(func(): combat.end_turn())
	info.add_child(_end_turn_button)

	# Hand
	_hand_box = HBoxContainer.new()
	_hand_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hand_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_hand_box.add_theme_constant_override("separation", 10)
	main.add_child(_hand_box)

	# Log
	var log_panel := _panel(PANEL_ARCANE)
	log_panel.custom_minimum_size = Vector2(270, 0)
	root.add_child(log_panel)
	var log_v := VBoxContainer.new()
	log_panel.add_child(log_v)
	var log_title := _label(16, GOLD)
	log_title.text = "Battle Log"
	log_v.add_child(log_title)
	_log_text = RichTextLabel.new()
	_log_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log_text.scroll_following = true
	_log_text.add_theme_font_size_override("normal_font_size", 13)
	_log_text.add_theme_color_override("default_color", TEXT.darkened(0.1))
	log_v.add_child(_log_text)

	# Result overlay
	_result_panel = _panel(PANEL_GOLD)
	_result_panel.custom_minimum_size = Vector2(420, 200)
	_result_panel.set_anchors_preset(Control.PRESET_CENTER)
	_result_panel.position = Vector2(-210, -100)
	add_child(_result_panel)
	var rv := VBoxContainer.new()
	rv.alignment = BoxContainer.ALIGNMENT_CENTER
	rv.add_theme_constant_override("separation", 16)
	_result_panel.add_child(rv)
	_result_label = _label(44, GOLD)
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rv.add_child(_result_label)
	var again := _gold_button("Fight again")
	again.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	again.pressed.connect(_new_combat)
	rv.add_child(again)

	# CRT pass on top of everything
	var crt_layer := CanvasLayer.new()
	crt_layer.layer = 10
	add_child(crt_layer)
	var crt := ColorRect.new()
	crt.set_anchors_preset(Control.PRESET_FULL_RECT)
	crt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var crt_mat := ShaderMaterial.new()
	crt_mat.shader = CRT
	crt.material = crt_mat
	crt_layer.add_child(crt)


func _build_enemy() -> Control:
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(300, 0)
	v.alignment = BoxContainer.ALIGNMENT_END
	v.add_theme_constant_override("separation", 6)

	var intent_panel := _panel(PANEL_GOLD)
	v.add_child(intent_panel)
	_intent_label = _label(17, GOLD)
	_intent_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intent_panel.add_child(_intent_label)

	var sprite := _sprite("res://assets/sprites/colossus.png", 5)
	sprite.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(sprite)

	_enemy_name = _label(20, TEXT)
	_enemy_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_enemy_name)
	var hp := _hp_bar(HP_COLORS["colossus"], 280)
	_enemy_hp = hp[0]
	_enemy_hp_label = hp[1]
	_enemy_hp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(_enemy_hp)
	return v


# ------------------------------------------------------------------ widgets

func _panel(tex: Texture2D) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.set_texture_margin_all(3)
	sb.set_content_margin_all(10)
	p.add_theme_stylebox_override("panel", sb)
	return p


func _label(font_size: int, color: Color = TEXT) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l


func _gold_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(170, 46)
	b.add_theme_font_size_override("font_size", 20)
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
		b.add_theme_stylebox_override(state, sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", Color(0.16, 0.08, 0.06))
	b.add_theme_color_override("font_hover_color", Color(0.16, 0.08, 0.06))
	b.add_theme_color_override("font_pressed_color", Color(0.16, 0.08, 0.06))
	b.add_theme_color_override("font_disabled_color", Color(0.6, 0.56, 0.62))
	return b


func _sprite(path: String, scale_factor: int) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.custom_minimum_size = t.texture.get_size() * scale_factor
	return t


## Returns [ProgressBar, Label].
func _hp_bar(fill: Color, width: int) -> Array:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(width, 18)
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
	var l := _label(13, TEXT)
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(l)
	return [bar, l]


func _unit_plate(u: Unit, targeted: bool) -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.custom_minimum_size = Vector2(150, 0)

	var marker := _label(16, DANGER)
	marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marker.text = ("TARGET  %d" % combat.intent_damage()) if targeted else " "
	v.add_child(marker)

	var plate := _panel(PANEL_ARCANE)
	v.add_child(plate)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 4)
	plate.add_child(inner)

	var sprite := _sprite("res://assets/sprites/%s.png" % u.id, 4)
	sprite.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if not u.is_alive():
		sprite.modulate = Color(0.25, 0.22, 0.3)
	inner.add_child(sprite)

	var name_l := _label(16, TEXT)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_l.text = u.display_name if u.is_alive() else "%s (down)" % u.display_name
	inner.add_child(name_l)

	var hp: Array = _hp_bar(HP_COLORS.get(u.id, Color.GRAY), 128)
	hp[0].max_value = u.max_hp
	hp[0].value = u.hp
	hp[1].text = "%d / %d" % [u.hp, u.max_hp]
	hp[0].size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	inner.add_child(hp[0])

	var status := _label(14, BLOCK_BLUE)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var bits := PackedStringArray()
	if u.block > 0:
		bits.append("Block %d" % u.block)
	if u.taunting:
		bits.append("Taunt")
	status.text = "  ".join(bits) if not bits.is_empty() else " "
	inner.add_child(status)
	return v


# ------------------------------------------------------------------ refresh

func _refresh() -> void:
	var e := combat.enemy
	_enemy_name.text = e.display_name + (("   +%d STR" % e.strength) if e.strength > 0 else "")
	_enemy_hp.max_value = e.max_hp
	_enemy_hp.value = e.hp
	_enemy_hp_label.text = "%d / %d" % [e.hp, e.max_hp]
	_intent_label.text = _intent_text()

	for c in _party_box.get_children():
		c.queue_free()
	var threatened := combat.threatened_member()
	var intent := combat.current_intent()
	var sweep: bool = intent.get("type") == "attack" and intent.get("target") == "all"
	var live := combat.phase == CombatState.Phase.PLAYER_TURN
	for u in combat.party:
		var targeted := live and u.is_alive() and (u == threatened or sweep)
		_party_box.add_child(_unit_plate(u, targeted))

	for c in _hand_box.get_children():
		c.queue_free()
	for i in combat.hand.size():
		var card := combat.hand[i]
		var view := CardView.new()
		view.setup(card, combat.get_member(card.owner_id).display_name, combat.why_unplayable(i))
		view.played.connect(_on_card_played.bind(i))
		_hand_box.add_child(view)

	_energy_label.text = "Energy %d/%d" % [combat.energy, CombatState.MAX_ENERGY]
	_piles_label.text = "Turn %d     Draw %d     Discard %d" % [
		combat.turn, combat.draw_pile.size(), combat.discard_pile.size()]
	_end_turn_button.disabled = combat.phase != CombatState.Phase.PLAYER_TURN


func _intent_text() -> String:
	var intent := combat.current_intent()
	match intent.get("type"):
		"attack":
			if intent.get("target") == "all":
				return "Next: %s, %d to everyone" % [intent["name"], combat.intent_damage()]
			var t := combat.threatened_member()
			return "Next: %s, %d to %s" % [intent["name"], combat.intent_damage(), t.display_name if t else "?"]
		"buff":
			return "Next: %s, attacks +%d" % [intent["name"], intent["amount"]]
	return "?"


# ------------------------------------------------------------------ events

func _on_card_played(index: int) -> void:
	combat.play_card(index)


func _on_log(text: String) -> void:
	_log_text.append_text(text + "\n")


func _on_combat_ended(won: bool) -> void:
	_result_label.text = "VICTORY" if won else "DEFEAT"
	_result_panel.visible = true
	_refresh()
