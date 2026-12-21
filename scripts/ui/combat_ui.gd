extends Control
## Gray-box combat screen. Everything is plain Controls built in code so the
## layout is easy to throw away once real art and UX exist.

const MEMBER_TINT := {
	"warden": Color(0.45, 0.45, 0.50),
	"striker": Color(0.55, 0.45, 0.45),
	"mender": Color(0.45, 0.52, 0.45),
}

var combat: CombatState

var _enemy_label: Label
var _intent_label: Label
var _party_box: HBoxContainer
var _hand_box: HBoxContainer
var _info_label: Label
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
	bg.color = Color(0.13, 0.13, 0.15)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 12)
	add_child(margin)
	var root := HBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var main := VBoxContainer.new()
	main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 12)
	root.add_child(main)

	# Enemy
	var enemy_panel := _panel(Color(0.30, 0.22, 0.30))
	enemy_panel.custom_minimum_size = Vector2(0, 140)
	main.add_child(enemy_panel)
	var enemy_v := VBoxContainer.new()
	enemy_v.alignment = BoxContainer.ALIGNMENT_CENTER
	enemy_panel.add_child(enemy_v)
	_enemy_label = _label(22)
	_enemy_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	enemy_v.add_child(_enemy_label)
	_intent_label = _label(18)
	_intent_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_intent_label.modulate = Color(1.0, 0.8, 0.5)
	enemy_v.add_child(_intent_label)

	# Party
	_party_box = HBoxContainer.new()
	_party_box.custom_minimum_size = Vector2(0, 150)
	_party_box.add_theme_constant_override("separation", 12)
	_party_box.alignment = BoxContainer.ALIGNMENT_CENTER
	main.add_child(_party_box)

	# Info row
	var info_row := HBoxContainer.new()
	main.add_child(info_row)
	_info_label = _label(18)
	_info_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_row.add_child(_info_label)
	_end_turn_button = Button.new()
	_end_turn_button.text = "End Turn"
	_end_turn_button.custom_minimum_size = Vector2(160, 44)
	_end_turn_button.pressed.connect(func(): combat.end_turn())
	info_row.add_child(_end_turn_button)

	# Hand
	_hand_box = HBoxContainer.new()
	_hand_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hand_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_hand_box.add_theme_constant_override("separation", 8)
	main.add_child(_hand_box)

	# Log
	var log_panel := _panel(Color(0.10, 0.10, 0.11))
	log_panel.custom_minimum_size = Vector2(330, 0)
	root.add_child(log_panel)
	_log_text = RichTextLabel.new()
	_log_text.scroll_following = true
	_log_text.add_theme_font_size_override("normal_font_size", 13)
	log_panel.add_child(_log_text)

	# Result overlay
	_result_panel = _panel(Color(0, 0, 0, 0.85))
	_result_panel.set_anchors_preset(Control.PRESET_CENTER)
	_result_panel.custom_minimum_size = Vector2(420, 200)
	_result_panel.position = Vector2(-210, -100)
	add_child(_result_panel)
	var rv := VBoxContainer.new()
	rv.alignment = BoxContainer.ALIGNMENT_CENTER
	_result_panel.add_child(rv)
	_result_label = _label(32)
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rv.add_child(_result_label)
	var again := Button.new()
	again.text = "Fight again"
	again.pressed.connect(_new_combat)
	rv.add_child(again)


func _panel(color: Color) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_content_margin_all(10)
	sb.set_corner_radius_all(4)
	p.add_theme_stylebox_override("panel", sb)
	return p


func _label(font_size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", font_size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


# ------------------------------------------------------------------ refresh

func _refresh() -> void:
	var e := combat.enemy
	_enemy_label.text = "%s   HP %d/%d%s" % [e.display_name, e.hp, e.max_hp,
		("   STR +%d" % e.strength) if e.strength > 0 else ""]
	_intent_label.text = "Intent: " + _intent_text()

	for c in _party_box.get_children():
		c.queue_free()
	var threatened := combat.threatened_member()
	var intent := combat.current_intent()
	var sweep: bool = intent.get("type") == "attack" and intent.get("target") == "all"
	for u in combat.party:
		var p := _panel(MEMBER_TINT.get(u.id, Color.GRAY) if u.is_alive() else Color(0.2, 0.2, 0.2))
		p.custom_minimum_size = Vector2(200, 140)
		var l := _label(16)
		var lines := PackedStringArray()
		lines.append("%s (%s)" % [u.display_name, u.role])
		lines.append("HP %d/%d" % [u.hp, u.max_hp] if u.is_alive() else "DOWN")
		if u.block > 0:
			lines.append("Block %d" % u.block)
		if u.taunting:
			lines.append("Taunting")
		if u.is_alive() and (u == threatened or sweep):
			lines.append(">> TARGETED (%d) <<" % combat.intent_damage())
		l.text = "\n".join(lines)
		p.add_child(l)
		_party_box.add_child(p)

	for c in _hand_box.get_children():
		c.queue_free()
	for i in combat.hand.size():
		var card := combat.hand[i]
		var b := Button.new()
		b.custom_minimum_size = Vector2(150, 190)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.text = "[%d] %s\n(%s)\n\n%s" % [card.cost, card.name,
			combat.get_member(card.owner_id).display_name, card.text]
		var reason := combat.why_unplayable(i)
		b.disabled = reason != ""
		b.tooltip_text = reason
		var sb := StyleBoxFlat.new()
		sb.bg_color = MEMBER_TINT.get(card.owner_id, Color.GRAY).darkened(0.3)
		sb.set_content_margin_all(8)
		b.add_theme_stylebox_override("normal", sb)
		b.pressed.connect(_on_card_pressed.bind(i))
		_hand_box.add_child(b)

	_info_label.text = "Turn %d    Energy %d/%d    Draw %d    Discard %d" % [
		combat.turn, combat.energy, CombatState.MAX_ENERGY,
		combat.draw_pile.size(), combat.discard_pile.size()]
	_end_turn_button.disabled = combat.phase != CombatState.Phase.PLAYER_TURN


func _intent_text() -> String:
	var intent := combat.current_intent()
	match intent.get("type"):
		"attack":
			if intent.get("target") == "all":
				return "%s: %d to every ally" % [intent["name"], combat.intent_damage()]
			var t := combat.threatened_member()
			return "%s: %d to %s" % [intent["name"], combat.intent_damage(), t.display_name if t else "?"]
		"buff":
			return "%s: attacks gain +%d" % [intent["name"], intent["amount"]]
	return "?"


# ------------------------------------------------------------------ events

func _on_card_pressed(index: int) -> void:
	combat.play_card(index)


func _on_log(text: String) -> void:
	_log_text.append_text(text + "\n")


func _on_combat_ended(won: bool) -> void:
	_result_label.text = "VICTORY" if won else "DEFEAT"
	_result_panel.visible = true
	_refresh()
