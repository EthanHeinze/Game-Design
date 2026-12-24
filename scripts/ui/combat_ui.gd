class_name CombatUI
extends MarginContainer
## Combat screen: the party and the enemy stand in the scenery with their plates at their feet, the
## hand runs along the bottom, and the battle log sits beside it. BattleAnimator acts out the blows. Emits `finished` once the fight is decided.

signal finished(won: bool)

const FOE_COLOR := Color(0.66, 0.38, 0.86)
const HAND_WIDTH := 940
const REACH_WIDE := 100
const REACHED := "You have reached them. Send their light home, and they will wake up there."
const DEAL_GAP := 0.06
## While an ally is being chosen, a shade falls over everything but the allies and the card.
const SHADE_Z := 20
const SHADE := Color(0.10, 0.06, 0.16, 0.62)
## What choosing looks like for each kind of card: the question, its color on scenery and on paper, and a picture.
const HELP := {
	"heal": ["Who should be healed?", Kit.LEAF, Color(0.13, 0.42, 0.14), "icons/heart"],
	"block": ["Who should be shielded?", Kit.SKY, Kit.BLUE, "icons/shield"],
	"strength": ["Who should be strengthened?", Kit.SUNNY, Kit.GOLD, "icons/sword"],
}

var combat: CombatState

var _party_box: HBoxContainer
var _enemy_name: Label
var _enemy_bar: ProgressBar
var _enemy_status: Label
var _enemy_actor: Actor
var _animator: BattleAnimator
var _intent_name: Label
var _intent_label: Label
var _hand_box: Control
## The CardView for each CardDef in hand. Views live as long as the card is held.
var _views := {}
## Cards on their way out of the hand, above everything.
var _flights: Control
var _intent_panel: Control
var _energy_shown := -1
var _energy_label: Label
var _piles_label: Label
var _end_turn_button: Button
var _log_text: RichTextLabel
## Index in hand of a card waiting for the player to choose an ally, or -1.
var _selected := -1
## Everyone's numbers as currently shown, by id. Lags the rules while blows are acted out.
var _shown := {}
## Each member's widgets, by id: marker, whole (what can be clicked), panel, actor, name, bar, status.
var _plates := {}
## True from End Turn until the enemy has finished acting on screen.
var _enemy_acting := false
## End Turn has been pressed once, and is waiting to be pressed again. See Settings.ask.
var _asked := false
## What happens if the turn ends now, from CombatState.preview_turn(). {} while the enemy is acting.
var _forecast := {}
## Damage of the card under the pointer, shown on the enemy's bar.
var _aimed_damage := 0
var _intent_sum: Label
var _princess: Actor
var _ask: Button
var _shade: ColorRect
var _question: Label
var _question_hint: Label
var _shade_moving: Tween
## The ally under the pointer while choosing, by id.
var _pointed_ally := ""
## Finding out who the foe was. `_seen` holds the clues shown so far, which lags the rules like `_shown`.
var _slip: ClueSlip
var _seen := []
var _reach_box: Control
var _reach_button: Button
var _reach_note: Label
var _chooser: ClueChooser
var _enemy_side: Control
var _enemy_plate: PanelContainer
var _star: Button
## True from the right answer until it has been acted out. The old move stays on show until then.
var _waking := false
## What a tap on the enemy's plate has just explained, shown in place of its status.
var _told := ""
var _telling: Tween


func start(p_combat: CombatState) -> void:
	combat = p_combat
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		add_theme_constant_override("margin_" + side, 14)
	_build_layout()
	combat.changed.connect(_on_changed)
	combat.happened.connect(_animator.push)
	combat.log_added.connect(func(text): _log_text.append_text(text + "\n"))
	combat.combat_ended.connect(_on_combat_ended)
	combat.start()
	_refresh_music()
	_enter()


## Both sides walk on; the hand deals itself.
func _enter() -> void:
	Motion.enter_each(_party_box.get_children(), 0.05, Vector2(-160, 0))
	Motion.enter(_enemy_actor.get_parent(), 0.1, Vector2(220, 0))


# ------------------------------------------------------------------ layout

func _build_layout() -> void:
	_slip = ClueSlip.new().setup(combat.party.size() > 3)
	add_child(_slip) # first, so that everybody is in front of it
	var root := Kit.vbox(8)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var field := HBoxContainer.new()
	field.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(field)
	_shown = {combat.enemy.id: combat.enemy.copy()}
	_party_box = Kit.hbox(12)
	_party_box.size_flags_vertical = Control.SIZE_SHRINK_END
	field.add_child(_party_box)
	field.add_child(_build_princess())
	for u in combat.party:
		_shown[u.id] = u.copy()
		_party_box.add_child(_build_plate(u))
	field.add_child(Kit.spacer())
	field.add_child(_build_reach())
	_enemy_side = _build_enemy()
	field.add_child(_enemy_side)

	var low := Kit.hbox(12)
	root.add_child(low)
	_hand_box = Control.new()
	_hand_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hand_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hand_box.resized.connect(_place_hand)
	_hand_box.custom_minimum_size = Vector2(0, CardView.SIZE.y + CardView.LIFT)
	low.add_child(_hand_box)

	var side := Kit.vbox(8)
	side.custom_minimum_size = Vector2(290, 0)
	low.add_child(side)
	var turn := Kit.hbox(10)
	side.add_child(turn)
	_energy_label = Kit.painted("", 24, Kit.SUNNY)
	_energy_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	turn.add_child(_energy_label)
	_end_turn_button = Kit.button("End Turn", _on_end_turn, 136, "end_turn")
	turn.add_child(_end_turn_button)
	var log_panel := Kit.panel(Kit.PAPER, 12)
	log_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(log_panel)
	_log_text = RichTextLabel.new()
	_log_text.scroll_following = true
	_log_text.add_theme_font_size_override("normal_font_size", 15)
	_log_text.add_theme_color_override("default_color", Kit.TEXT)
	log_panel.add_child(_log_text)

	# Laid over the sky, out of the field's way.
	var top := Kit.hbox(10)
	top.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)
	top.add_child(Kit.settings_button())
	_piles_label = Kit.painted("", 16, Kit.CREAM, false)
	top.add_child(_piles_label)

	_build_question()

	_flights = Control.new()
	_flights.top_level = true
	_flights.z_index = 15
	_flights.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flights)

	_animator = BattleAnimator.new()
	add_child(_animator)
	var actors := {}
	for id in _plates:
		actors[id] = _plates[id]["actor"]
	_animator.setup(actors, _enemy_actor, combat.enemy.id, field)
	_animator.princess = _princess
	_animator.units_changed.connect(func(units):
		_shown = units
		_refresh_units())
	_animator.synced.connect(_on_synced)
	_animator.item_used.connect(func(holder, item): Motion.pop(_plates[holder]["items"][item], 1.6))
	_animator.clue_seen.connect(_on_clue_seen)
	_animator.struck.connect(_on_struck)
	_animator.foe_reached.connect(_on_foe_reached)
	_animator.foe_not_reached.connect(func(): Motion.pop(_enemy_status, 1.2))
	_animator.foe_moving.connect(func(move):
		if move == CombatState.STILL["name"]:
			return
		_intent_name.text = "%s!" % move
		_intent_name.add_theme_color_override("font_color", Kit.DANGER)
		Motion.pop(_intent_panel, 1.1))


## Their plate is knocked too, or lifts a little when they are healed.
func _on_struck(id: String, weight: float) -> void:
	if Settings.still:
		return
	var ours := _plates.has(id)
	var plate: Control = _plates[id]["panel"] if ours else _enemy_plate
	if weight < 0.0:
		Motion.pop(plate, 1.05)
		return
	var way := -1.0 if ours else 1.0
	var m := Motion.of(plate)
	m.offset = Vector2(way * (4.0 + 12.0 * weight), 2.0 + 5.0 * weight)
	m.turn = way * (0.012 + 0.024 * weight)
	m.settle(0.35)


## The shade, and the question written on it.
func _build_question() -> void:
	_shade = ColorRect.new()
	_shade.color = SHADE
	_shade.top_level = true
	_shade.z_index = SHADE_Z
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.modulate.a = 0.0
	_shade.visible = false
	add_child(_shade)
	_shade.size = Vector2(1280, 720)
	var v := Kit.vbox(-6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.add_child(v)
	v.position = Vector2(140, 0) # above the tallest hat
	v.custom_minimum_size.x = 740
	_question = Kit.title("", 38)
	_question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_question)
	_question_hint = Kit.painted("", 17)
	v.add_child(_question_hint)


## "heal", "block" or "strength": what the chosen card is mostly for. "" if none is chosen.
func _help_kind() -> String:
	if _selected < 0:
		return ""
	for e in combat.hand[_selected].effects:
		if e.get("target") == "ally" and HELP.has(e["type"]):
			return e["type"]
	return "block"


func _refresh_question() -> void:
	var kind := _help_kind()
	var on := kind != ""
	_piles_label.visible = not on
	_slip.put_away(on or is_instance_valid(_chooser))
	if on:
		_question.text = HELP[kind][0]
		_question.add_theme_color_override("font_color", HELP[kind][1])
		_question_hint.text = "%s: %s" % [combat.hand[_selected].name,
			"tap a hero, or tap the card again to cancel." if Sfx.on_touch() else "click a hero, or right-click to cancel."]
	else:
		_pointed_ally = ""
	if on == (_shade.visible and _shade.modulate.a > 0.0 and _shade.get_meta("on", false)):
		return
	_shade.set_meta("on", on)
	if _shade_moving != null:
		_shade_moving.kill()
	_shade_moving = create_tween()
	_shade.visible = true
	_shade_moving.tween_property(_shade, "modulate:a", 1.0 if on else 0.0, 0.14)
	if not on:
		_shade_moving.tween_callback(_shade.hide)


func _build_enemy() -> Control:
	var v := Kit.vbox(4)
	v.custom_minimum_size = Vector2(320, 0)
	v.alignment = BoxContainer.ALIGNMENT_END

	var intent_panel := Kit.panel(Kit.PAPER, 10)
	intent_panel.z_index = 10 # stays readable over tall hats
	v.add_child(intent_panel)
	_intent_panel = intent_panel
	var iv := Kit.vbox(0)
	intent_panel.add_child(iv)
	_intent_name = Kit.label("", 18, Kit.GOLD, true)
	iv.add_child(_intent_name)
	_intent_label = Kit.prose("", 19, 296, Kit.TEXT, true)
	_intent_label.add_theme_constant_override("line_spacing", 0)
	iv.add_child(_intent_label)
	_intent_sum = Kit.prose("", 15, 296, Kit.DIM, true)
	iv.add_child(_intent_sum)

	var headroom := Control.new()
	headroom.custom_minimum_size.y = 6 # no foe fills its box to the top
	v.add_child(headroom)
	_enemy_actor = Actor.new().setup(combat.enemy.id, 5)
	v.add_child(_enemy_actor)
	var plate := Kit.panel(Kit.PAPER, 8)
	plate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(plate)
	_enemy_plate = plate
	var inner := Kit.vbox(3)
	plate.add_child(inner)
	_enemy_name = Kit.label(combat.enemy.display_name, 20, Kit.TEXT, true)
	var row := Kit.hbox(8, true)
	inner.add_child(row)
	row.add_child(_enemy_name)
	_star = _tag("", REACHED)
	_star.icon = load("res://assets/icons/star.png")
	_star.expand_icon = true
	_star.custom_minimum_size = Vector2(26, 26)
	_star.visible = combat.reached
	row.add_child(_star)
	if combat.mood != "":
		row.add_child(_tag(FoeLibrary.MOODS[combat.mood]["name"], FoeLibrary.MOODS[combat.mood]["text"]))
	_enemy_bar = Kit.hp_bar(combat.enemy.hp, combat.enemy.max_hp, FOE_COLOR, 290)
	inner.add_child(_enemy_bar)
	_enemy_status = Kit.prose(" ", 17, 290, Kit.BLUE, true)
	_enemy_status.add_theme_constant_override("line_spacing", -4)
	inner.add_child(_enemy_status)
	return v


## A word on the enemy's plate that explains itself when it is pointed at, or tapped.
func _tag(text: String, meaning: String) -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = meaning
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 16)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, Kit.ARCANE)
	for state in ["normal", "hover", "pressed", "focus"]:
		var pill := StyleBoxFlat.new()
		pill.bg_color = Color(Kit.ARCANE, 0.0 if text == "" or state == "focus" else (0.24 if state == "hover" else 0.13))
		pill.set_corner_radius_all(11)
		pill.content_margin_left = 0 if text == "" else 9
		pill.content_margin_right = pill.content_margin_left
		pill.content_margin_top = 1
		pill.content_margin_bottom = 2
		b.add_theme_stylebox_override(state, pill)
	b.pressed.connect(_tell_about.bind(meaning))
	return b


## Shows what a tag means where the enemy's status is, for as long as it takes to read.
func _tell_about(meaning: String) -> void:
	Sfx.play("click")
	if _telling != null:
		_telling.kill()
	_enemy_status.custom_minimum_size.y = _enemy_status.size.y # so that nobody moves
	_told = meaning
	_enemy_status.text = meaning
	_telling = create_tween()
	_telling.tween_interval(3.0)
	_telling.tween_callback(func():
		_told = ""
		_enemy_status.custom_minimum_size.y = 0
		_refresh_units())


## The way to reach the foe, in the gap between everybody's plates.
func _build_reach() -> Control:
	var v := Kit.vbox(0)
	v.size_flags_vertical = Control.SIZE_SHRINK_END
	_reach_button = Kit.button("Reach them", _open_chooser, REACH_WIDE, "click")
	_reach_button.add_theme_font_size_override("font_size", 16)
	Kit.wear(_reach_button, "button", 8)
	v.add_child(_reach_button)
	_reach_note = Kit.outlined(Kit.prose("", 15, REACH_WIDE, Kit.SUNNY, true), 6)
	_reach_note.custom_minimum_size.y = 42
	v.add_child(_reach_note)
	_reach_box = v
	return v


func _build_plate(u: Unit) -> Control:
	var v := Kit.vbox(24) # keeps the marker clear of tall hats
	v.custom_minimum_size = Vector2(150, 0)
	v.size_flags_vertical = Control.SIZE_SHRINK_END
	var warning := Kit.vbox(-6)
	warning.z_index = 10 # stays readable over feathers
	v.add_child(warning)
	var marker := Kit.painted(" ", 28, Kit.CORAL)
	warning.add_child(marker)
	var sum := Kit.painted(" ", 15, Kit.CREAM)
	warning.add_child(sum)
	# While choosing, a slip of paper takes their place, saying what the card would do.
	var badge := Kit.panel(Kit.PAPER_LIT, 7)
	badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.visible = false
	warning.add_child(badge)
	var lines := Kit.vbox(-2)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(lines)
	# The whole of them can be clicked, from hat to plate.
	var whole := Kit.vbox(9)
	whole.mouse_filter = Control.MOUSE_FILTER_STOP
	whole.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_on_ally_clicked(u))
	whole.mouse_entered.connect(_on_ally_pointed.bind(u, true))
	whole.mouse_exited.connect(_on_ally_pointed.bind(u, false))
	whole.tooltip_text = _trait_text(u)
	v.add_child(whole)
	var actor := Actor.new().setup(u.id, 4)
	whole.add_child(actor)
	var glow := TextureRect.new()
	glow.texture = preload("res://assets/ui/glow.png")
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.show_behind_parent = true
	glow.visible = false
	actor.add_child(glow)
	if not u.is_alive():
		actor.set_pose("down")
	var panel := Kit.panel(Kit.PAPER, 8)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	whole.add_child(panel)
	var edge := StyleBoxFlat.new()
	edge.draw_center = false
	edge.set_border_width_all(4)
	edge.set_corner_radius_all(9)
	panel.draw.connect(func():
		if _selected >= 0 and u.is_alive():
			panel.draw_style_box(edge, Rect2(Vector2.ZERO, panel.size).grow(3)))
	var inner := Kit.vbox(3)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(inner)
	var name_label := Kit.label(u.display_name, 17, Kit.TEXT, true)
	inner.add_child(name_label)
	var bar := Kit.hp_bar(u.hp, u.max_hp, PartyLibrary.MEMBERS[u.id]["color"], 128)
	inner.add_child(bar)
	var status := Kit.prose(" ", 16, 128, Kit.BLUE, true)
	status.add_theme_constant_override("line_spacing", -4)
	inner.add_child(status)
	var row := Kit.hbox(6, true)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(row)
	var icons := {}
	for id in u.items:
		icons[id] = Kit.item_icon(id, 30)
		row.add_child(icons[id])
	_plates[u.id] = {"items": icons, "root": v, "badge": badge, "lines": lines, "glow": glow, "edge": edge, "marker": marker, "sum": sum, "whole": whole, "panel": panel, "actor": actor, "name": name_label, "bar": bar, "status": status}
	return v


## The princess floats beside the party. She can't be hurt, and once a fight she can be asked for help.
func _build_princess() -> Control:
	var v := Kit.vbox(6)
	v.custom_minimum_size = Vector2(150, 0)
	v.size_flags_vertical = Control.SIZE_SHRINK_END
	_princess = Actor.new().setup("princess", 4)
	v.add_child(_princess)
	var stage := combat.light_stage
	var p := Kit.panel(Kit.PAPER, 7)
	v.add_child(p)
	var inner := Kit.vbox(2)
	p.add_child(inner)
	inner.add_child(Kit.label(Princess.STAGES[stage]["name"], 17, Kit.GOLD, true))
	var words := Kit.prose(CardDef.describe(combat.light, "", false), 14, 130, Kit.TEXT, true)
	words.add_theme_constant_override("line_spacing", -4)
	inner.add_child(words)
	_ask = Kit.button("Ask for help", _on_ask, 132, "confirm")
	_ask.custom_minimum_size.y = 36
	_ask.add_theme_font_size_override("font_size", 16)
	_ask.tooltip_text = "Once in every fight. It costs no Energy."
	inner.add_child(_ask)
	return v


func _refresh_plate(u: Unit) -> void:
	var p: Dictionary = _plates[u.id]
	var shown: Unit = _shown[u.id]
	var choosing := _selected >= 0 and u.is_alive()
	var coming: Dictionary = _forecast["party"][u.id] if not _forecast.is_empty() and u.is_alive() else {"hit": 0, "blocked": 0, "lost": 0}
	var say := " "
	var sum := " "
	var color := Kit.CORAL
	if coming["hit"] > 0:
		say = "−%d HP" % coming["lost"]
		sum = "hit for %d" % coming["hit"]
		if coming["blocked"] > 0:
			sum += ", %d blocked" % coming["blocked"]
		if coming["lost"] == 0:
			say = "Safe"
			color = Kit.SKY
		elif coming["lost"] >= u.hp:
			say = "Will fall!"
	p["marker"].text = say
	p["marker"].add_theme_color_override("font_color", color)
	p["sum"].text = sum
	Kit.warn_hp(p["bar"], shown.hp, coming["lost"])
	p["panel"].add_theme_stylebox_override("panel", Kit.panel_box(Kit.PAPER_LIT if choosing else Kit.PAPER, 8))
	_offer(u, choosing)
	p["whole"].mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if choosing else Control.CURSOR_ARROW
	p["name"].text = shown.display_name if shown.is_alive() else "%s (down)" % shown.display_name
	p["name"].add_theme_color_override("font_color", Kit.TEXT if shown.is_alive() else Kit.DIM)
	Kit.set_hp(p["bar"], shown.hp)
	p["status"].text = _status_text(shown)


## Lifts a hero out of the shade and says what the chosen card would do for them, or puts them back.
func _offer(u: Unit, choosing: bool) -> void:
	var p: Dictionary = _plates[u.id]
	p["root"].z_index = SHADE_Z + 1 if choosing else 0
	p["badge"].visible = choosing
	p["glow"].visible = choosing
	p["marker"].visible = not choosing
	p["sum"].visible = not choosing
	p["panel"].queue_redraw()
	p["whole"].tooltip_text = "" if choosing else _trait_text(u)
	if not choosing:
		return
	var look: Array = HELP[_help_kind()]
	var pointed: bool = _pointed_ally == u.id
	p["edge"].border_color = look[1]
	p["badge"].modulate = Color.WHITE if pointed or _pointed_ally == "" else Color(0.86, 0.84, 0.88)
	var actor: Actor = p["actor"]
	p["glow"].size = Vector2(230, 270)
	p["glow"].position = actor.size / 2 - p["glow"].size / 2
	p["glow"].modulate = Color(look[1], 1.0 if pointed else 0.6)
	Kit.clear(p["lines"])
	var gains := combat.preview_ally(_selected, u.id)
	var said := []
	if gains["hp"] > 0:
		said.append(["heal", "+%d HP" % gains["hp"]])
	if gains["block"] > 0:
		said.append(["block", "+%d Block" % gains["block"]])
	if gains["strength"] > 0:
		said.append(["strength", "+%d Strength" % gains["strength"]])
	if said.is_empty() and not gains["cures"]:
		p["lines"].add_child(Kit.label("Full health", 18, Kit.DIM, true))
	for s in said:
		var row := Kit.hbox(5, true)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(Kit.picture(HELP[s[0]][3], 26))
		row.add_child(Kit.label(s[1], 22 if s[1].length() < 10 else 18, HELP[s[0]][2]))
		p["lines"].add_child(row)
	if gains["cures"]:
		p["lines"].add_child(Kit.label("Cured", 18, HELP["heal"][2], true))
	if gains["hit"] > 0:
		var then := "Safe this turn"
		if gains["lost"] >= u.hp + gains["hp"]:
			then = "Will still fall!"
		elif gains["lost"] > 0:
			then = "Will lose %d" % gains["lost"]
		p["lines"].add_child(Kit.label(then, 15, Kit.DANGER if gains["lost"] > 0 else Kit.DIM, true))


## Whoever has the room gets told what each word is worth.
func _status_text(u: Unit, spelt_out := false) -> String:
	var bits := PackedStringArray()
	if u.block > 0:
		bits.append("Block %d" % u.block)
	if u.taunting:
		bits.append("Taunt")
	if u.strength != 0:
		bits.append("Strength %s" % _signed(u.strength) + (" to every hit" if spelt_out else ""))
	if u.riposte > 0:
		bits.append("Counter %d" % u.riposte)
	if u.companion > 0:
		bits.append("Biscuit %d" % u.companion)
	if u.burn > 0:
		bits.append("Burn %d" % u.burn)
	if u.exposed > 0:
		bits.append("Exposed %d" % u.exposed + (" (takes +50%)" if spelt_out else ""))
	if u.weakened > 0:
		bits.append("Weakened %d" % u.weakened + (" (deals −25%)" if spelt_out else ""))
	# A line may break between two of them, never inside one.
	for i in bits.size():
		bits[i] = bits[i].replace(" ", "\u00a0")
	return ("   " if spelt_out else "  ").join(bits) if not bits.is_empty() else " "


## "+2", or "−2" with a real minus sign.
func _signed(n: int) -> String:
	return "%s%d" % ["+" if n >= 0 else "−", absi(n)]


func _trait_text(u: Unit) -> String:
	var lines := PackedStringArray()
	for t in u.traits:
		lines.append("%s: %s" % [PartyLibrary.TRAITS[t]["name"], PartyLibrary.TRAITS[t]["text"]])
	for id in u.items:
		lines.append("%s: %s" % [ItemLibrary.ITEMS[id]["name"], ItemLibrary.describe(id)])
	return "\n".join(lines)


# ------------------------------------------------------------------ refresh

## The rules moved on. Cards and Energy update at once; people wait until the blows have landed.
func _on_changed() -> void:
	if not _enemy_acting:
		_refresh_controls()
	_animator.sync("turn" if _enemy_acting else "card")


func _on_synced(what: String) -> void:
	if what == "turn":
		_enemy_acting = false
		_refresh_controls()
		if combat.phase == CombatState.Phase.PLAYER_TURN:
			_announce("Your turn")
			Motion.pop(_intent_panel, 1.08)
	elif _animator.has_more():
		return # a later sync will bring the newest numbers
	_shown = {combat.enemy.id: combat.enemy.copy()}
	for u in combat.party:
		_shown[u.id] = u.copy()
	_refresh_units()


func _refresh_units() -> void:
	var e: Unit = _shown[combat.enemy.id]
	Kit.set_hp(_enemy_bar, e.hp)
	var at_once := [e.block, e.strength, e.burn, e.exposed, e.weakened].filter(func(n): return n != 0).size()
	_enemy_status.text = _status_text(e, at_once < 3) # any more, spelt out, would push the cards down
	_enemy_plate.tooltip_text = _status_text(e, true).replace("   ", "\n") if at_once >= 3 else ""
	if not _waking:
		_forecast = {}
	if not _waking and combat.phase == CombatState.Phase.PLAYER_TURN and not _enemy_acting:
		_forecast = combat.preview_turn()
		if _forecast["enemy"] > 0:
			_enemy_status.text = ("%s   " % _enemy_status.text).lstrip(" ") + ("Loses %d HP when you end the turn" if at_once < 3 else "Will lose %d HP") % _forecast["enemy"]
	if _told != "":
		_enemy_status.text = _told
	_warn_enemy()
	if not _enemy_acting and not _waking:
		_intent_sum.text = _intent_working()
		_intent_sum.visible = _intent_sum.text != ""
		_intent_name.text = "Next: %s" % combat.current_intent()["name"]
		_intent_name.add_theme_color_override("font_color", Kit.GOLD)
		_intent_label.text = _intent_text()
		if combat.current_intent() == CombatState.STILL:
			_show_still()
	for u in combat.party:
		_refresh_plate(u)
	_refresh_music()


## The music follows what is on screen, not the rules, which may be ahead of it.
func _refresh_music() -> void:
	if combat.reached and not _waking and combat.current_intent() == CombatState.STILL:
		Music.play("title", {"quiet": 1.0}) # they have remembered who they are
		return
	var e: Unit = _shown[combat.enemy.id]
	var worst := 1.0
	for u in combat.party:
		worst = minf(worst, float(_shown[u.id].hp) / _shown[u.id].max_hp)
	var boss: bool = combat.foe["tier"] in ["boss", "final"]
	Music.play("boss" if boss else "fight",
		Music.fight_layers(boss, combat.turn, 1.0 - float(e.hp) / e.max_hp, worst, worst <= 0.0, combat.second_phase))


func _refresh_controls() -> void:
	_refresh_hand()
	_energy_label.text = "Energy %d/%d" % [combat.energy, CombatState.MAX_ENERGY]
	if _energy_shown >= 0 and combat.energy != _energy_shown:
		Motion.pop(_energy_label)
	_energy_shown = combat.energy
	var last := ""
	if combat.last_owner_id != "":
		last = "     Last played: %s" % PartyLibrary.member_name(combat.last_owner_id)
	_piles_label.text = "Turn %d     Draw %d     Discard %d%s" % [
		combat.turn, combat.draw_pile.size(), combat.discard_pile.size(), last]
	_piles_label.add_theme_color_override("font_color", Kit.CREAM)
	_refresh_question()
	_ask.disabled = _enemy_acting or not combat.can_call_light()
	_ask.text = "Resting" if combat.light_used else "Ask for help"
	_princess.modulate.a = 0.55 if combat.light_used else 1.0
	_end_turn_button.disabled = _enemy_acting or combat.phase != CombatState.Phase.PLAYER_TURN
	_refresh_reach()


func _refresh_reach() -> void:
	# It keeps its place when it goes, so that nobody moves.
	_reach_box.modulate.a = 0.0 if combat.reached or combat.reach_options().is_empty() else 1.0
	_reach_button.mouse_filter = Control.MOUSE_FILTER_IGNORE if _reach_box.modulate.a == 0.0 else Control.MOUSE_FILTER_STOP
	var reason := "Not your turn" if _enemy_acting else combat.why_cant_reach()
	_reach_button.disabled = reason != ""
	_reach_button.tooltip_text = reason
	_reach_note.text = "%d Energy" % CombatState.REACH_COST if reason == "" else reason
	_reach_note.add_theme_color_override("font_color", Kit.SUNNY if reason == "" else Kit.CREAM)


func _refresh_hand() -> void:
	if _asked:
		_dont_ask() # they have done something else instead
	for card in _views.keys():
		if not card in combat.hand:
			_let_go(card)
	var fresh: Array[CardView] = []
	for i in combat.hand.size():
		var card := combat.hand[i]
		var reason := combat.why_unplayable(i)
		var now := combat.preview_card(i) if combat.phase == CombatState.Phase.PLAYER_TURN else {"total": 0, "kills": false, "hits": []}
		if _views.has(card):
			_views[card].update_state(card, reason, combat.relay_ready(card), i == _selected)
			_views[card].show_damage(card, now)
			continue
		var view := CardView.new().setup(card, reason, combat.relay_ready(card))
		view.size = view.custom_minimum_size
		view.show_damage(card, now)
		view.picked.connect(_on_view_picked.bind(card))
		view.pointed.connect(_on_view_pointed.bind(card))
		_views[card] = view
		_hand_box.add_child(view)
		fresh.append(view)
	_place_hand()
	for i in fresh.size():
		_deal(fresh[i], i)


## Puts every card in its slot at once, but draws it gliding there from where it was.
func _place_hand() -> void:
	var n := _views.size()
	if n == 0:
		return
	var width := _hand_box.size.x if _hand_box.size.x > 0.0 else float(HAND_WIDTH)
	# Overlap the cards once they no longer fit side by side.
	var gap := 8.0
	if n > 1:
		gap = minf(8.0, floorf((HAND_WIDTH - n * CardView.SIZE.x) / (n - 1)))
	var x := floorf((width - n * CardView.SIZE.x - (n - 1) * gap) / 2)
	for i in n:
		var view: CardView = _views[combat.hand[i]]
		_hand_box.move_child(view, i)
		var moved := view.position - Vector2(x, 0)
		x += CardView.SIZE.x + gap
		view.position -= moved
		if moved.length() > 12.0: # less than that is only the layout settling
			var m := Motion.of(view)
			m.offset += moved
			m.settle(0.24, 0.0, Tween.TRANS_CUBIC)


## A new card flies in from the draw pile.
func _deal(view: CardView, nth: int) -> void:
	var m := Motion.of(view)
	var delay := nth * DEAL_GAP
	view.modulate.a = 0.0
	m.offset = Vector2(-260, 70)
	m.zoom = 0.5
	m.turn = -0.35
	m.settle(0.3, delay, Tween.TRANS_CUBIC)
	var tw := view.create_tween()
	tw.tween_interval(delay)
	tw.tween_callback(Sfx.play.bind("card_deal", 1.0 + 0.04 * nth))
	tw.tween_property(view, "modulate:a", 1.0, 0.1)


## A card leaves the hand: thrown to whoever plays it, or swept onto the discard pile.
func _let_go(card: CardDef) -> void:
	var view: CardView = _views[card]
	_views.erase(card)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.reparent(_flights)
	var m := Motion.of(view)
	var tw: Tween
	if _enemy_acting:
		var delay := view.get_index() * 0.03
		tw = m.glide(Vector2(300, 120), 0.4, 0.4, 0.28, delay)
		tw.set_ease(Tween.EASE_IN).tween_property(view, "modulate:a", 0.0, 0.12).set_delay(delay + 0.12)
	else:
		Sfx.play_varied("card_play")
		var actor: Actor = _enemy_actor
		if _plates.has(card.owner_id):
			actor = _plates[card.owner_id]["actor"]
		elif card.owner_id == "lesson" and not combat.living_party().is_empty():
			actor = _plates[combat.living_party()[0].id]["actor"]
		var to := actor.global_position + actor.size / 2 - view.global_position - view.size / 2
		tw = m.glide(to, 0.25, 0.0, 0.34)
		tw.tween_property(view, "modulate", Color(1.4, 1.35, 1.2, 0.0), 0.2).set_delay(0.12)
	tw.finished.connect(view.queue_free)


## A short banner across the field. Doesn't hold anything up.
func _announce(text: String) -> void:
	Sfx.play("your_turn")
	var l := Kit.title(text, 62)
	_flights.add_child(l)
	l.size = Vector2(500, 90)
	l.position = Vector2(170, 90) # clear of what has been seen
	Motion.enter(l, 0.0, Vector2(-120, 0))
	var tw := l.create_tween()
	tw.tween_interval(0.65)
	tw.tween_callback(func(): Motion.of(l).glide(Vector2(120, 0), 1.0, 0.0, 0.25))
	tw.tween_property(l, "modulate:a", 0.0, 0.2)
	tw.tween_callback(l.queue_free)


func _intent_text() -> String:
	var bits := PackedStringArray()
	var aimed := combat.threatened_member()
	for act in combat.current_intent()["acts"]:
		var n := int(act.get("amount", 0))
		var who := "everyone"
		if act.get("target") == "single":
			who = aimed.display_name if aimed else "someone"
		match act["type"]:
			"attack":
				var times := int(act.get("times", 1))
				var dmg: int = combat.intent_damage(aimed) / times if act["target"] == "single" and aimed else combat.enemy.attack_value(n, null)
				bits.append("%d%s to %s" % [dmg, " x%d" % times if times > 1 else "", who])
			"strength": bits.append("+%d Strength" % n)
			"block": bits.append("%d Block" % n)
			"heal": bits.append("heals %d" % n)
			"weaken": bits.append("Weakens %s %d" % [who, n])
			"expose": bits.append("Exposes %s %d" % [who, n])
			"forget": bits.append("adds %d Forgotten" % n)
	return ", ".join(bits)


## How the enemy's number came about, if anything has changed it: "9, +4 Strength, +50% Exposed".
func _intent_working() -> String:
	var act := combat.intent_attack()
	if act.is_empty():
		return ""
	var bits := PackedStringArray()
	if combat.enemy.strength != 0:
		bits.append("%s Strength" % _signed(combat.enemy.strength))
	if combat.enemy.weakened > 0:
		bits.append("−25% Weakened")
	var aimed := combat.threatened_member()
	if act["target"] == "single" and aimed != null and combat.intent_damage(aimed) != combat.enemy.attack_value(act["amount"], null) * int(act.get("times", 1)):
		bits.append("+50% Exposed")
	return "" if bits.is_empty() else "(%d, %s)" % [act["amount"], ", ".join(bits)]


## The enemy's bar shows what the card under the pointer would take, or else what ending the turn would.
func _warn_enemy() -> void:
	Kit.warn_hp(_enemy_bar, _shown[combat.enemy.id].hp, _aimed_damage if _aimed_damage > 0 else _forecast.get("enemy", 0))


# ------------------------------------------------------------------ who they were

func _on_clue_seen(clue: Dictionary, time: float) -> void:
	_seen.append(clue)
	_slip.add(clue, time)
	if is_instance_valid(_chooser):
		_chooser.show_clues(_seen)


func _open_chooser() -> void:
	if _enemy_acting or combat.why_cant_reach() != "" or is_instance_valid(_chooser):
		return
	_selected = -1
	_refresh_controls()
	_refresh_units()
	_chooser = ClueChooser.new().setup(combat.reach_options(), _seen, SHADE, SHADE_Z)
	_chooser.picked.connect(_on_act_picked)
	_chooser.closed.connect(_on_chooser_closed)
	add_child(_chooser)
	_slip.put_away(true) # it is all on the sheet
	_animator.hush()
	_enemy_side.z_index = SHADE_Z + 1 # they are who this is about


func _on_chooser_closed() -> void:
	_enemy_side.z_index = 0
	_slip.put_away(false)
	_chooser = null


func _on_act_picked(index: int) -> void:
	_on_chooser_closed()
	if _enemy_acting:
		return
	_waking = true
	_waking = combat.reach(index)
	_refresh_controls()


## What they were about to do fades from the paper, and nothing takes its place.
func _on_foe_reached() -> void:
	var words := _intent_name.get_parent() as Control
	var tw := create_tween()
	tw.tween_property(words, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func():
		_waking = false
		_refresh_units()
		_show_still() # the turn may have been ended already
		_star.visible = true
		Motion.pop(_star, 1.8)
		_enemy_plate.add_theme_stylebox_override("panel", Kit.panel_box(Kit.PAPER_LIT, 8)))
	tw.tween_property(words, "modulate:a", 1.0, 0.45)


func _show_still() -> void:
	_intent_name.text = "Next: %s" % CombatState.STILL["name"]
	_intent_name.add_theme_color_override("font_color", Kit.GOLD)
	_intent_label.text = "Does nothing this turn"
	_intent_sum.visible = false


# ------------------------------------------------------------------ events

func _on_view_pointed(on: bool, card: CardDef) -> void:
	_aimed_damage = 0
	var index := combat.hand.find(card)
	if on and index >= 0 and combat.phase == CombatState.Phase.PLAYER_TURN and not Sfx.on_touch():
		_aimed_damage = maxi(combat.preview_card(index)["total"] - combat.enemy.block, 0)
	_warn_enemy()


func _on_ask() -> void:
	if not _enemy_acting:
		_selected = -1
		combat.call_light()


func _on_view_picked(card: CardDef) -> void:
	_aimed_damage = 0
	_on_card_picked(combat.hand.find(card))


func _on_card_picked(index: int) -> void:
	if _enemy_acting:
		return
	if index == _selected or (combat.hand[index].needs_ally() and combat.living_party().size() > 1):
		Sfx.play("card_cancel" if index == _selected else "card_select")
		_selected = -1 if index == _selected else index
		_refresh_controls()
		_refresh_units()
	else:
		_selected = -1
		combat.play_card(index)
		_refresh_units()


## A right-click or Escape takes back whatever was being chosen. Escape opens the settings only when nothing is.
func _input(event: InputEvent) -> void:
	var back: bool = event.is_action_pressed("ui_cancel") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT)
	if not back:
		return
	if is_instance_valid(_chooser):
		get_viewport().set_input_as_handled()
		Sfx.play("back")
		_chooser.close()
	elif _selected >= 0:
		get_viewport().set_input_as_handled()
		_on_card_picked(_selected)


func _on_ally_pointed(u: Unit, on: bool) -> void:
	if on:
		_pointed_ally = u.id
	elif _pointed_ally == u.id:
		_pointed_ally = ""
	if _selected < 0 or not u.is_alive():
		return
	if on and not Sfx.on_touch():
		Sfx.hover("card_hover")
		Motion.pop(_plates[u.id]["badge"], 1.12)
	for ally in combat.party:
		_offer(ally, ally.is_alive())


func _on_ally_clicked(u: Unit) -> void:
	if _selected < 0 or not u.is_alive():
		return
	var index := _selected
	_selected = -1
	combat.play_card(index, u.id)
	_refresh_units()


## True while there is a card that could still be paid for.
func _could_still_play() -> bool:
	return range(combat.hand.size()).any(combat.can_play)


func _dont_ask() -> void:
	_asked = false
	_end_turn_button.text = "End Turn"


func _on_end_turn() -> void:
	if _enemy_acting:
		return
	if Settings.ask and not _asked and _could_still_play():
		_asked = true
		_end_turn_button.text = "Sure?"
		return
	_dont_ask()
	_selected = -1
	_enemy_acting = true
	if not _views.is_empty():
		Sfx.play("card_discard")
	for card in _views.keys():
		_let_go(card)
	_end_turn_button.disabled = true
	combat.end_turn()
	_refresh_units()


func _on_combat_ended(won: bool) -> void:
	if _animator.is_busy():
		await _animator.drained
	if Music.song() != "title":
		Music.hush()
	var pause := create_tween()
	pause.tween_interval(0.5)
	await pause.finished
	finished.emit(won)
