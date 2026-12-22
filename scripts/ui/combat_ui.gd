class_name CombatUI
extends MarginContainer
## Combat screen: party on the left, enemy on the right, hand along the bottom,
## battle log on the side. BattleAnimator acts out the blows. Emits `finished` once the fight is decided.

signal finished(won: bool)

const FOE_COLOR := Color(0.75, 0.40, 1.0)
const HAND_WIDTH := 960
const DEAL_GAP := 0.06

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
## Each member's widgets, by id: marker, panel, actor, name, bar, status.
var _plates := {}
## True from End Turn until the enemy has finished acting on screen.
var _enemy_acting := false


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
	_enter()


## Both sides walk on; the hand deals itself.
func _enter() -> void:
	Motion.enter_each(_party_box.get_children(), 0.05, Vector2(-160, 0))
	Motion.enter(_enemy_actor.get_parent(), 0.1, Vector2(220, 0))


# ------------------------------------------------------------------ layout

func _build_layout() -> void:
	var root := Kit.hbox(14)
	add_child(root)
	var main := Kit.vbox(4)
	main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(main)

	var field := HBoxContainer.new()
	field.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_child(field)
	_shown = {combat.enemy.id: combat.enemy.copy()}
	_party_box = Kit.hbox(8)
	_party_box.size_flags_vertical = Control.SIZE_SHRINK_END
	field.add_child(_party_box)
	for u in combat.party:
		_shown[u.id] = u.copy()
		_party_box.add_child(_build_plate(u))
	field.add_child(Kit.spacer())
	field.add_child(_build_enemy())

	var info := Kit.hbox(18)
	main.add_child(info)
	_energy_label = Kit.label("", 33, Kit.GOLD)
	info.add_child(_energy_label)
	_piles_label = Kit.label("", 22, Kit.DIM)
	_piles_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(_piles_label)
	_end_turn_button = Kit.button("End Turn", _on_end_turn, 170, "end_turn")
	info.add_child(_end_turn_button)

	_hand_box = Control.new()
	_hand_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hand_box.resized.connect(_place_hand)
	_hand_box.custom_minimum_size = Vector2(0, CardView.SIZE.y + CardView.LIFT)
	main.add_child(_hand_box)

	var log_panel := Kit.panel()
	log_panel.custom_minimum_size = Vector2(270, 0)
	root.add_child(log_panel)
	var log_v := Kit.vbox()
	log_panel.add_child(log_v)
	var log_top := Kit.hbox()
	log_v.add_child(log_top)
	var log_title := Kit.label("Battle Log", 19, Kit.GOLD)
	log_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_top.add_child(log_title)
	log_top.add_child(Kit.sound_button())
	_log_text = RichTextLabel.new()
	_log_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log_text.scroll_following = true
	_log_text.add_theme_font_size_override("normal_font_size", 18)
	_log_text.add_theme_color_override("default_color", Kit.TEXT.darkened(0.1))
	log_v.add_child(_log_text)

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
	_animator.setup(actors, _enemy_actor, combat.enemy.id, root)
	_animator.units_changed.connect(func(units):
		_shown = units
		_refresh_units())
	_animator.synced.connect(_on_synced)
	_animator.item_used.connect(func(holder, item): Motion.pop(_plates[holder]["items"][item], 1.6))
	_animator.foe_moving.connect(func(move):
		_intent_name.text = "%s!" % move
		_intent_name.add_theme_color_override("font_color", Kit.DANGER)
		Motion.pop(_intent_panel, 1.1))


func _build_enemy() -> Control:
	var v := Kit.vbox(4)
	v.custom_minimum_size = Vector2(320, 0)
	v.alignment = BoxContainer.ALIGNMENT_END

	var intent_panel := Kit.panel(Kit.PANEL_GOLD, 7)
	intent_panel.z_index = 10 # stays readable over tall hats
	v.add_child(intent_panel)
	_intent_panel = intent_panel
	var iv := Kit.vbox(0)
	intent_panel.add_child(iv)
	_intent_name = Kit.label("", 20, Kit.GOLD, true)
	iv.add_child(_intent_name)
	_intent_label = Kit.prose("", 23, 300, Kit.TEXT, true)
	_intent_label.add_theme_constant_override("line_spacing", 0)
	iv.add_child(_intent_label)

	var headroom := Control.new()
	headroom.custom_minimum_size.y = 24
	v.add_child(headroom)
	_enemy_actor = Actor.new().setup(combat.enemy.id, 5)
	v.add_child(_enemy_actor)
	_enemy_name = Kit.label(combat.enemy.display_name, 24, Kit.TEXT, true)
	v.add_child(_enemy_name)
	_enemy_bar = Kit.hp_bar(combat.enemy.hp, combat.enemy.max_hp, FOE_COLOR, 290)
	v.add_child(_enemy_bar)
	_enemy_status = Kit.label("", 22, Kit.BLUE, true)
	v.add_child(_enemy_status)
	return v


func _build_plate(u: Unit) -> Control:
	var v := Kit.vbox(2)
	v.custom_minimum_size = Vector2(150, 0)
	var marker := Kit.label(" ", 23, Kit.DANGER, true)
	v.add_child(marker)
	var panel := Kit.panel()
	panel.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_on_ally_clicked(u))
	panel.tooltip_text = _trait_text(u)
	v.add_child(panel)
	var inner := Kit.vbox(4)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(inner)
	var actor := Actor.new().setup(u.id, 4)
	inner.add_child(actor)
	if not u.is_alive():
		actor.set_pose("down")
	var name_label := Kit.label(u.display_name, 19, Kit.TEXT, true)
	inner.add_child(name_label)
	var bar := Kit.hp_bar(u.hp, u.max_hp, PartyLibrary.MEMBERS[u.id]["color"], 128)
	inner.add_child(bar)
	var status := Kit.prose(" ", 20, 132, Kit.BLUE, true)
	status.custom_minimum_size.y = 42
	status.add_theme_constant_override("line_spacing", 0)
	inner.add_child(status)
	var row := Kit.hbox(6, true)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(row)
	var icons := {}
	for id in u.items:
		icons[id] = Kit.picture("items/%s" % id, 2)
		row.add_child(icons[id])
	_plates[u.id] = {"items": icons, "marker": marker, "panel": panel, "actor": actor, "name": name_label, "bar": bar, "status": status}
	return v


func _refresh_plate(u: Unit) -> void:
	var p: Dictionary = _plates[u.id]
	var shown: Unit = _shown[u.id]
	var live := combat.phase == CombatState.Phase.PLAYER_TURN and not _enemy_acting
	var attack := combat.intent_attack()
	var in_danger: bool = live and u.is_alive() and not attack.is_empty() \
		and (attack["target"] == "all" or u == combat.threatened_member())
	var choosing := _selected >= 0 and u.is_alive()

	p["marker"].text = "Choose" if choosing else ("Incoming %d" % combat.intent_damage(u) if in_danger else " ")
	p["marker"].add_theme_color_override("font_color", Kit.GOLD if choosing else Kit.DANGER)
	p["panel"].add_theme_stylebox_override("panel", Kit.panel_box(Kit.PANEL_GOLD if choosing else Kit.PANEL_ARCANE))
	p["panel"].mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if choosing else Control.CURSOR_ARROW
	p["name"].text = shown.display_name if shown.is_alive() else "%s (down)" % shown.display_name
	p["name"].add_theme_color_override("font_color", Kit.TEXT if shown.is_alive() else Kit.DIM)
	Kit.set_hp(p["bar"], shown.hp)
	p["status"].text = _status_text(shown)


func _status_text(u: Unit) -> String:
	var bits := PackedStringArray()
	if u.block > 0:
		bits.append("Block %d" % u.block)
	if u.taunting:
		bits.append("Taunt")
	if u.strength > 0:
		bits.append("Strength %d" % u.strength)
	if u.riposte > 0:
		bits.append("Riposte %d" % u.riposte)
	if u.companion > 0:
		bits.append("Biscuit %d" % u.companion)
	if u.burn > 0:
		bits.append("Burn %d" % u.burn)
	if u.exposed > 0:
		bits.append("Exposed %d" % u.exposed)
	if u.weakened > 0:
		bits.append("Weakened %d" % u.weakened)
	return "  ".join(bits) if not bits.is_empty() else " "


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
	_enemy_status.text = _status_text(e)
	if not _enemy_acting:
		_intent_name.text = "Next: %s" % combat.current_intent()["name"]
		_intent_name.add_theme_color_override("font_color", Kit.GOLD)
		_intent_label.text = _intent_text()
	for u in combat.party:
		_refresh_plate(u)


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
	_piles_label.add_theme_color_override("font_color", Kit.DIM)
	if _selected >= 0:
		_piles_label.text = "Choose an ally for %s, or click the card again to cancel." % combat.hand[_selected].name
		_piles_label.add_theme_color_override("font_color", Kit.GOLD)
	_end_turn_button.disabled = _enemy_acting or combat.phase != CombatState.Phase.PLAYER_TURN


func _refresh_hand() -> void:
	for card in _views.keys():
		if not card in combat.hand:
			_let_go(card)
	var fresh: Array[CardView] = []
	for i in combat.hand.size():
		var card := combat.hand[i]
		var reason := combat.why_unplayable(i)
		if _views.has(card):
			_views[card].update_state(card, reason, combat.relay_ready(card), i == _selected)
			continue
		var view := CardView.new().setup(card, reason, combat.relay_ready(card))
		view.size = view.custom_minimum_size
		view.picked.connect(_on_view_picked.bind(card))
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
		tw.tween_property(view, "modulate", Color(1.8, 1.7, 1.4, 0.0), 0.2).set_delay(0.12)
	tw.finished.connect(view.queue_free)


## A short banner across the field. Doesn't hold anything up.
func _announce(text: String) -> void:
	Sfx.play("your_turn")
	var l := Kit.label(text, 58, Kit.GOLD, true)
	l.add_theme_constant_override("outline_size", 12)
	l.add_theme_color_override("font_outline_color", Color(0.11, 0.08, 0.15))
	_flights.add_child(l)
	l.size = Vector2(500, 70)
	l.position = Vector2(size.x / 2 - 400, 66)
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
				var dmg := combat.enemy.attack_value(n, aimed if act["target"] == "single" else null)
				var times := int(act.get("times", 1))
				bits.append("%d%s to %s" % [dmg, " x%d" % times if times > 1 else "", who])
			"strength": bits.append("+%d Strength" % n)
			"block": bits.append("%d Block" % n)
			"heal": bits.append("heals %d" % n)
			"weaken": bits.append("Weakens %s %d" % [who, n])
			"expose": bits.append("Exposes %s %d" % [who, n])
			"forget": bits.append("adds %d Forgotten" % n)
	return ", ".join(bits)


# ------------------------------------------------------------------ events

func _on_view_picked(card: CardDef) -> void:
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


func _on_ally_clicked(u: Unit) -> void:
	if _selected < 0 or not u.is_alive():
		return
	var index := _selected
	_selected = -1
	combat.play_card(index, u.id)
	_refresh_units()


func _on_end_turn() -> void:
	if _enemy_acting:
		return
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
	var pause := create_tween()
	pause.tween_interval(0.5)
	await pause.finished
	finished.emit(won)
