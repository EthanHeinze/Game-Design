extends Control
## Runs the whole game: title, story, map, fights and everything between them.
## Each screen is a function that builds itself and awaits `chosen`, so the
## campaign reads top to bottom in _play_run().

signal chosen(value)

const SWIRL := preload("res://shaders/swirl_background.gdshader")
const TITLE_FONT := preload("res://assets/fonts/PixelifySans.ttf") # pretty, but its digits are hard to tell apart
const CRT := preload("res://shaders/crt_overlay.gdshader")

const HOW_TO := "Your whole party shares one deck. Every card belongs to somebody, and if they go down you can't play their cards.\n\nYou get 3 Energy and 5 cards a turn. The enemy always shows its next move, so decide who to protect and when to hit back.\n\nRelay parts of a card only happen if the last card you played belonged to someone else. Passing the turn around the party is stronger than letting one person do everything.\n\nWounds carry over between fights. Hover over any card to see what its keywords mean."

var run: RunState
var _host: Control
var _overlay: Control


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = Kit.tooltip_theme()
	add_child(_shader_rect(SWIRL))
	_host = _layer()
	_overlay = _layer()
	# CRT pass on top of everything
	var crt_layer := CanvasLayer.new()
	crt_layer.layer = 10
	add_child(crt_layer)
	crt_layer.add_child(_shader_rect(CRT))
	while true:
		await _title_screen()
		await _play_run()


func _shader_rect(shader: Shader) -> ColorRect:
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = shader
	r.material = mat
	return r


func _layer() -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	return c


# ------------------------------------------------------------------ campaign

func _play_run() -> void:
	while true:
		run.save()
		var lane: int = await _map_screen()
		var room := run.enter(lane)
		match room["type"]:
			"fight", "elite", "boss":
				if not await _fight(room):
					RunState.delete_save()
					await _story(Story.DEFEAT, "Forgotten", "icons/skull", "Try again")
					return
				if room["id"] == "queen":
					await _finale()
					return
				if room["type"] == "boss":
					await _end_act()
			"rest": await _rest_screen()
			"shop": await _shop_screen()
			"event": await _event_screen(room["id"])


func _fight(room: Dictionary) -> bool:
	var ui := CombatUI.new()
	Kit.clear(_host)
	_host.add_child(ui)
	var combat := run.make_combat(room["id"])
	ui.start(combat)
	if not await ui.finished:
		return false
	if room["id"] == "queen":
		return true
	var earned := run.finish_fight(combat, room["type"])
	if await _spirit_screen(room["id"], earned) == "release":
		run.release_spirit()
		await _card_reward("Someone in the party is changed by it. Choose a card.", run.card_choices())
	else:
		run.bind_spirit(room["id"])
	if room["type"] != "fight":
		await _trait_screen()
	return true


func _end_act() -> void:
	await _story(Story.ACTS[run.act]["after"], "The road goes on", "")
	run.next_act()
	if run.act == 1:
		await _recruit_screen()


func _finale() -> void:
	RunState.delete_save()
	var ending: Dictionary = Story.ENDINGS[run.ending()]
	await _story(ending["text"], ending["name"], "sprites/queen")
	await _story("%s\n\nSpirits released: %d\nSpirits bound: %d\nCards in your deck: %d" % [
		ending["tail"], run.released, run.bound, run.deck.size()], ending["name"], "icons/star", "Back to the title")


# ------------------------------------------------------------------ frame

## Standard screen: top bar, a centred column for content, and the party below.
func _frame(show_party := true) -> VBoxContainer:
	Kit.clear(_host)
	Kit.clear(_overlay)
	var margin := Kit.screen()
	_host.add_child(margin)
	var v := Kit.vbox(8)
	margin.add_child(v)
	v.add_child(_top_bar())
	var content := Kit.vbox(14, true)
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(content)
	if show_party:
		v.add_child(_party_strip())
	return content


func _top_bar() -> Control:
	var p := Kit.panel()
	var h := Kit.hbox(22)
	p.add_child(h)
	var act: Dictionary = Story.ACTS[run.act]
	h.add_child(Kit.label("Act %d: %s" % [run.act + 1, act["name"]], 24, Kit.GOLD))
	var goal := Kit.label(act["goal"], 18, Kit.DIM)
	goal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(goal)
	h.add_child(Kit.label("Released %d" % run.released, 20, Kit.BLUE))
	h.add_child(Kit.label("Bound %d" % run.bound, 20, Kit.ARCANE))
	h.add_child(Kit.label("Silver %d" % run.silver, 20, Kit.GOLD))
	var deck_button := Kit.button("Deck (%d)" % run.deck.size(), _show_deck, 130)
	deck_button.custom_minimum_size.y = 36
	h.add_child(deck_button)
	return p


func _party_strip() -> Control:
	var h := Kit.hbox(10, true)
	for m in run.members:
		var info: Dictionary = PartyLibrary.MEMBERS[m["id"]]
		var p := Kit.panel()
		p.custom_minimum_size = Vector2(304, 0)
		h.add_child(p)
		var row := Kit.hbox(12)
		p.add_child(row)
		row.add_child(Kit.picture("sprites/%s" % m["id"], 3))
		var v := Kit.vbox(3, true)
		row.add_child(v)
		v.add_child(Kit.label("%s, the %s" % [info["person"], info["name"]], 19))
		var bar := Kit.hp_bar(m["hp"], m["max_hp"], info["color"], 160)
		bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		v.add_child(bar)
		var traits := PackedStringArray()
		var tips := PackedStringArray()
		for t in m["traits"]:
			traits.append(PartyLibrary.TRAITS[t]["name"])
			tips.append("%s: %s" % [PartyLibrary.TRAITS[t]["name"], PartyLibrary.TRAITS[t]["text"]])
		v.add_child(Kit.prose(", ".join(traits) if not traits.is_empty() else "No traits yet", 16, 172, Kit.DIM))
		p.tooltip_text = "\n".join(tips)
	return h


func _choose(value) -> Callable:
	return func(): chosen.emit(value)


# ------------------------------------------------------------------ title and story

func _title_screen() -> void:
	var saved := RunState.load_run()
	while true:
		Kit.clear(_host)
		Kit.clear(_overlay)
		var v := Kit.vbox(16, true)
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		_host.add_child(v)
		var title := Kit.label(Story.TITLE, 88, Kit.GOLD, true)
		title.add_theme_font_override("font", TITLE_FONT)
		v.add_child(title)
		v.add_child(Kit.label("A grieving queen is erasing her kingdom. Three people still remember it.", 24, Kit.TEXT, true))
		var row := Kit.hbox(24, true)
		row.custom_minimum_size.y = 250
		for id in ["sprites/warden", "sprites/striker", "sprites/mender", "sprites/queen"]:
			var pic := Kit.picture(id, 5)
			pic.size_flags_vertical = Control.SIZE_SHRINK_END
			row.add_child(pic)
		v.add_child(row)
		var buttons := Kit.hbox(16, true)
		v.add_child(buttons)
		if saved != null:
			buttons.add_child(Kit.button("Continue", _choose("continue"), 200))
		buttons.add_child(Kit.button("New campaign", _choose("new"), 200))
		buttons.add_child(Kit.button("How to play", _choose("help"), 200))
		match await chosen:
			"continue":
				run = saved
				return
			"new":
				run = RunState.new_run()
				for i in Story.INTRO.size():
					await _story(Story.INTRO[i], Story.TITLE, Story.INTRO_ART[i])
				return
			"help":
				await _story(HOW_TO, "How to play", "icons/cards", "Got it")


## One page of story. With no picture, the party stands beside the text.
func _story(text: String, title: String, art := "", button := "Continue") -> void:
	Kit.clear(_host)
	Kit.clear(_overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_host.add_child(center)
	var p := Kit.panel(Kit.PANEL_ARCANE, 28)
	center.add_child(p)
	var h := Kit.hbox(36)
	p.add_child(h)
	if art != "":
		var pic := Kit.picture(art, 6 if art.begins_with("sprites") else 14)
		h.add_child(pic)
	else:
		var col := Kit.vbox(4, true)
		var ids: Array = run.member_ids() if run != null else PartyLibrary.STARTING_PARTY
		for id in ids:
			col.add_child(Kit.picture("sprites/%s" % id, 5 if ids.size() < 4 else 4))
		h.add_child(col)
	var v := Kit.vbox(18, true)
	h.add_child(v)
	v.add_child(Kit.label(title, 38, Kit.GOLD))
	v.add_child(Kit.prose(text, 23, 620))
	var b := Kit.button(button, _choose(true), 200)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(b)
	await chosen


# ------------------------------------------------------------------ map

func _map_screen() -> int:
	var content := _frame()
	var p := Kit.panel()
	content.add_child(p)
	var map := MapView.new().setup(run)
	map.room_picked.connect(func(lane): chosen.emit(lane))
	p.add_child(map)
	return await chosen


# ------------------------------------------------------------------ after a fight

func _spirit_screen(foe_id: String, earned: int) -> String:
	var foe: Dictionary = FoeLibrary.FOES[foe_id]
	var content := _frame()
	var top := Kit.hbox(30, true)
	content.add_child(top)
	var ghost := Kit.picture("sprites/%s" % foe_id, 3)
	ghost.modulate = Color(0.75, 0.85, 1.4, 0.75)
	top.add_child(ghost)
	var v := Kit.vbox(8, true)
	top.add_child(v)
	v.add_child(Kit.label("%s is still. You find %d silver." % [foe["name"], earned], 20, Kit.DIM))
	v.add_child(Kit.prose(foe["memory"], 25, 720))
	var options := Kit.hbox(24, true)
	content.add_child(options)
	options.add_child(Kit.choice("Release them",
		"They're free. The party heals %d and you choose a card for one of your own. This spirit will stand with you against the Queen." % RunState.RELEASE_HEAL,
		_choose("release"), 460))
	var echo_side := Kit.hbox(14)
	options.add_child(echo_side)
	echo_side.add_child(Kit.choice("Bind them",
		"Keep their power as this Echo, a card nobody has to be standing to play. The Queen grows stronger with every spirit you hold.",
		_choose("bind"), 400))
	echo_side.add_child(CardView.new().setup(CardLibrary.make(foe["echo"])))
	return await chosen


func _card_reward(text: String, choices: Array) -> void:
	var content := _frame()
	content.add_child(Kit.label(text, 29, Kit.GOLD, true))
	var row := Kit.hbox(26, true)
	content.add_child(row)
	for c in choices:
		var view := CardView.new().setup(CardLibrary.make(c["id"], c["up"]))
		view.picked.connect(_choose(c))
		row.add_child(view)
	content.add_child(Kit.button("Skip", _choose({})))
	var pick: Dictionary = await chosen
	if not pick.is_empty():
		run.add_card(pick["id"], pick["up"])


func _trait_screen() -> void:
	var choices := run.trait_choices()
	if choices.is_empty():
		return
	var content := _frame()
	content.add_child(Kit.label("One of you has grown. Who?", 29, Kit.GOLD, true))
	var row := Kit.hbox(20, true)
	content.add_child(row)
	for c in choices:
		var info: Dictionary = PartyLibrary.MEMBERS[c["member"]]
		var t: Dictionary = PartyLibrary.TRAITS[c["trait"]]
		var v := Kit.vbox(8)
		v.add_child(Kit.picture("sprites/%s" % c["member"], 5))
		v.add_child(Kit.choice("%s: %s" % [info["person"], t["name"]], t["text"], _choose(c), 340))
		row.add_child(v)
	run.learn_trait(await chosen)


func _recruit_screen() -> void:
	var content := _frame()
	content.add_child(Kit.prose(Story.RECRUIT_TEXT, 23, 900, Kit.TEXT, true))
	content.get_child(-1).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var row := Kit.hbox(24, true)
	content.add_child(row)
	for id in run.recruits_available():
		var info: Dictionary = PartyLibrary.MEMBERS[id]
		var h := Kit.hbox(10)
		h.add_child(Kit.picture("sprites/%s" % id, 5))
		h.add_child(Kit.choice("%s, the %s" % [info["person"], info["name"]],
			"%s\n\n%s" % [info["pitch"], info["style"]], _choose(id), 420))
		row.add_child(h)
	run.recruit(await chosen)


# ------------------------------------------------------------------ rest, shop, events

func _rest_screen() -> void:
	var content := _frame()
	content.add_child(Kit.picture("icons/fire_camp", 9))
	content.add_child(Kit.label("A fire, and nobody hunting you for a few hours.", 26, Kit.TEXT, true))
	var row := Kit.hbox(24, true)
	content.add_child(row)
	row.add_child(Kit.choice("Sleep", "Everyone heals %d%% of their max HP." % int(RunState.REST_HEAL * 100), _choose("sleep"), 380))
	row.add_child(Kit.choice("Practise", "Upgrade a card in your deck.", _choose("practise"), 380, not run.upgradable().is_empty()))
	if await chosen == "sleep":
		run.rest()
	elif not await _pick_upgrade(true):
		await _rest_screen()


func _shop_screen() -> void:
	var stock := run.make_shop()
	while true:
		var content := _frame()
		content.add_child(Kit.label("\"Silver's silver. I write down who I am every night, so mind you don't cheat me.\"", 22, Kit.TEXT, true))
		var row := Kit.hbox(20, true)
		content.add_child(row)
		for item in stock:
			var afford: bool = run.silver >= item["price"]
			var v := Kit.vbox(4)
			var view := CardView.new().setup(CardLibrary.make(item["id"], item["up"]), "" if afford else "Not enough silver")
			view.picked.connect(_choose(item))
			v.add_child(view)
			v.add_child(Kit.label("%d silver" % item["price"], 20, Kit.GOLD if afford else Kit.DANGER, true))
			row.add_child(v)
		var extras := Kit.hbox(16, true)
		content.add_child(extras)
		var remove := Kit.button("Remove a card (%d)" % run.remove_price(), _choose("remove"), 240)
		remove.disabled = run.silver < run.remove_price()
		extras.add_child(remove)
		var supper := Kit.button("Hot meal, all heal 8 (%d)" % RunState.PRICE_SUPPER, _choose("supper"), 280)
		supper.disabled = run.silver < RunState.PRICE_SUPPER
		extras.add_child(supper)
		extras.add_child(Kit.button("Leave", _choose("leave")))
		var pick = await chosen
		if pick is Dictionary:
			run.silver -= pick["price"]
			run.add_card(pick["id"], pick["up"])
			stock.erase(pick)
		elif pick == "remove":
			var price := run.remove_price()
			if await _pick_remove(true):
				run.silver -= price
				run.removals += 1
		elif pick == "supper":
			run.silver -= RunState.PRICE_SUPPER
			run.heal_all(8)
		else:
			return


func _event_screen(id: String) -> void:
	var event: Dictionary = Story.EVENTS[id]
	var v := _event_frame(id, event["text"])
	for option in event["options"]:
		v.add_child(Kit.choice(option["label"], option["hint"], _choose(option), 700,
			run.silver >= option.get("needs_silver", 0)))
	var option: Dictionary = await chosen
	var screens := run.apply_ops(option["ops"])
	v = _event_frame(id, option["result"])
	var next := Kit.button("Continue", _choose(true))
	next.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(next)
	await chosen
	for s in screens:
		match s:
			"pick_upgrade": await _pick_upgrade(false)
			"pick_remove": await _pick_remove(false)
			"rare_reward": await _card_reward("Choose a rare card.", run.card_choices(true))
			"trait": await _trait_screen()


func _event_frame(id: String, text: String) -> VBoxContainer:
	var content := _frame()
	var h := Kit.hbox(36, true)
	content.add_child(h)
	var art: String = Story.EVENT_ART[id]
	h.add_child(Kit.picture(art, 12 if art.begins_with("icons") else (4 if art.ends_with("jester") else 6)))
	var v := Kit.vbox(12, true)
	h.add_child(v)
	v.add_child(Kit.label(Story.EVENTS[id]["name"], 34, Kit.GOLD))
	v.add_child(Kit.prose(text, 22, 700))
	return v


# ------------------------------------------------------------------ deck

func _pick_upgrade(can_cancel: bool) -> bool:
	var indices := run.upgradable()
	if indices.is_empty():
		return true
	var pick: int = await _pick_card("Choose a card to upgrade. Each is shown as it will be.", indices, true, can_cancel)
	if pick >= 0:
		run.upgrade_card(pick)
	return pick >= 0


func _pick_remove(can_cancel: bool) -> bool:
	var pick: int = await _pick_card("Choose a card to remove for good.", range(run.deck.size()), false, can_cancel)
	if pick >= 0:
		run.remove_card(pick)
	return pick >= 0


## Shows deck cards by index and returns the one picked, or -1.
func _pick_card(title: String, indices: Array, as_upgraded: bool, can_cancel: bool) -> int:
	var content := _frame(false)
	content.add_child(Kit.label(title, 26, Kit.GOLD, true))
	content.add_child(_card_grid(indices, as_upgraded, func(i): chosen.emit(i)))
	if can_cancel:
		content.add_child(Kit.button("Back", _choose(-1)))
	return await chosen


func _card_grid(indices: Array, as_upgraded: bool, on_pick: Callable) -> Control:
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var flow := HFlowContainer.new()
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 14)
	flow.add_theme_constant_override("v_separation", 8)
	scroll.add_child(flow)
	for i in indices:
		var view := CardView.new().setup(CardLibrary.make(run.deck[i]["id"], run.deck[i]["up"] or as_upgraded))
		view.picked.connect(on_pick.bind(i))
		flow.add_child(view)
	return scroll


## Look-only view of the deck, laid over whatever screen is showing.
func _show_deck() -> void:
	Kit.clear(_overlay)
	var shade := ColorRect.new()
	shade.color = Color(0.06, 0.03, 0.10, 0.94)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(shade)
	var margin := Kit.screen(24)
	_overlay.add_child(margin)
	var v := Kit.vbox(12)
	margin.add_child(v)
	v.add_child(Kit.label("Your deck: %d cards" % run.deck.size(), 29, Kit.GOLD, true))
	var order := range(run.deck.size())
	order.sort_custom(func(a, b):
		var ca: Dictionary = run.deck[a]
		var cb: Dictionary = run.deck[b]
		var ids := CardLibrary.CARDS.keys()
		return ids.find(ca["id"]) < ids.find(cb["id"]))
	v.add_child(_card_grid(order, false, func(_i): pass))
	v.add_child(Kit.button("Close", func(): Kit.clear(_overlay)))
