extends Control
## Runs the whole game: title, story, map, fights and everything between them.
## Each screen is a function that builds itself and awaits `chosen`, so the
## campaign reads top to bottom in _play_run().

signal chosen(value)

const FINISH := preload("res://shaders/finish.gdshader")
## Where each act happens. See Place.
const ACT_PLACES := ["fields", "archive", "crown"]
const FADE := 0.16
const NO_ART := "none"
## Only the harp and one voice of the title music, for the campfire and for remembering somebody.
const QUIET := {"quiet": 1.0}

const HOW_TO := "Your whole party shares one deck. Every card belongs to somebody, and if they fall you cannot play their cards. While anybody is down, you are always dealt at least one card you can play, unless %d or more Forgotten cards are in your hand.\n\nEach turn you get 3 Energy and 5 cards. The enemy always shows its next move. The red number over each hero is the HP they will lose if you end your turn now, and the number on a card is all the damage it will do. Strength, Exposed and everything else are already counted.\n\nThe Relay part of a card only works if somebody else played the card before it, so take turns.\n\nOnce in every fight, you can ask the princess for help.\n\nOnly four can fight at once. Anyone else waits at camp, and you can swap them in at any campfire. Wounds last from one fight to the next." % CombatState.FORGOTTEN_LIMIT

var run: RunState
var kingdom: Kingdom
var _place: Place
## The current screen. Each new screen gets a fresh one while the old one fades out beneath it.
var _host: Control
var _overlay: Control
var _overlay_fade: Tween
## Cards flying to the deck, above every screen.
var _flights: Control
## Top bar and party strip of the current screen. They stay put from one screen to the next.
var _chrome: Array[Control] = []
var _deck_button: Button
## Silver and HP as last shown, so the next screen can count from there.
var _silver_shown := 0
var _hp_shown := {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = Kit.tooltip_theme()
	# Not to see through the window: only this gives CanvasGroup, which draws the figures, smooth edges.
	get_viewport().transparent_bg = true
	Settings.read()
	if Settings.fullscreen and not OS.has_feature("web") and Settings.can_fullscreen():
		Settings.set_fullscreen(true)
	kingdom = Kingdom.load_kingdom()
	add_child(Sfx.new())
	add_child(Music.new())
	_place = Place.new()
	add_child(_place)
	_host = _layer()
	_overlay = _layer()
	_flights = _layer()
	# One last pass over the whole picture.
	var finish := CanvasLayer.new()
	finish.layer = 10
	add_child(finish)
	finish.add_child(_shader_rect(FINISH))
	var again := false
	while true:
		SettingsPanel.to_title = Callable()
		var pick := "new" if again else await _title_screen()
		SettingsPanel.to_title = func(): get_tree().reload_current_scene()
		if pick == "new":
			await _begin()
		await _play_run()
		again = await _homecoming()


## Escape opens and closes the settings, and F11 fills the screen. In a browser F11 is the browser's own.
func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.is_action("ui_cancel"):
		SettingsPanel.open(self)
	elif event.keycode == KEY_F11 and not OS.has_feature("web"):
		Settings.set_fullscreen(not Settings.is_fullscreen())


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


## Swaps in an empty screen. The old one fades away and stops taking clicks at once.
func _new_screen(keeps_chrome := false) -> void:
	_close_overlay(0.0)
	var old := _host
	_host = _layer()
	move_child(_host, old.get_index() + 1)
	if not keeps_chrome:
		_chrome.clear()
	for c in _chrome:
		c.modulate.a = 0.0 # its twin on the new screen takes over in the same spot
	_chrome.clear()
	old.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	Motion.of(old).glide(Vector2(0, -16), 1.0, 0.0, FADE)
	Motion.fade_out(old, FADE).finished.connect(old.queue_free)
	# A double tap shouldn't also pick something on the next screen.
	_host.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	var host := _host
	host.create_tween().tween_callback(func(): host.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED).set_delay(FADE)


## Brings a screen's content in piece by piece, once the caller has finished filling it.
func _arrive(content: Control) -> void:
	var delay := 0.04
	for c in content.get_children():
		if c is HBoxContainer:
			delay = Motion.enter_each(c.get_children(), delay)
		elif c is Control:
			Motion.enter(c, delay)
			delay += Motion.STAGGER


## Sends a card that was just picked down into the deck.
func _keep_card(view: CardView) -> void:
	Sfx.play("card_gain")
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.reparent(_flights)
	var to := _deck_button.get_global_rect().get_center() - view.get_global_rect().get_center()
	var m := Motion.of(view)
	var tw := m.glide(Vector2(0, -24), 1.12, 0.0, 0.16)
	tw.finished.connect(func():
		m.glide(to, 0.15, 0.3, 0.36, 0.0, Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		var fade := view.create_tween()
		fade.tween_property(view, "modulate:a", 0.0, 0.1).set_delay(0.26)
		fade.tween_callback(view.queue_free)
		fade.tween_callback(func():
			if is_instance_valid(_deck_button):
				Motion.pop(_deck_button)))


# ------------------------------------------------------------------ campaign

func _play_run() -> void:
	_note_shown()
	while true:
		run.save()
		var lane: int = await _map_screen()
		var room := run.enter(lane)
		match room["type"]:
			"fight", "elite", "boss":
				var won := await _fight(room)
				if won and room["id"] == "queen":
					await _reveal()
					room = {"type": "boss", "id": "odile"}
					won = await _fight(room)
				if not won:
					RunState.delete_save()
					kingdom.end_campaign("defeat")
					await _story("%s\n\n%s" % [Story.DEFEAT, Storyteller.lost(run)], "Forgotten", "icons/skull", "Continue", "defeat")
					return
				if room["id"] == "odile":
					await _finale()
					return
				if room["type"] == "boss":
					await _end_act()
			"rest": await _rest_screen()
			"shop": await _shop_screen()
			"event": await _event_screen(room["id"])
		var wanderer := run.meeting_due()
		if wanderer != "":
			await _meeting_screen(wanderer)
		else:
			var scene := Storyteller.next_scene(run)
			if not scene.is_empty():
				await _scene_screen(scene)


func _fight(room: Dictionary) -> bool:
	_place.go("rite" if room["id"] == "odile" else ACT_PLACES[run.act], true)
	var ui := CombatUI.new()
	_new_screen()
	_host.add_child(ui)
	Sfx.play("boss_start" if room["type"] == "boss" else "fight_start")
	var combat := run.make_combat(room["id"], -1, room if room.has("who") else {})
	ui.start(combat)
	if not await ui.finished:
		return false
	if room["id"] in ["queen", "odile"]:
		return true # neither leaves a spirit; the story goes straight on
	_note_shown()
	var earned := run.finish_fight(combat, room["type"])
	for m in run.members:
		_hp_shown[m["id"]] = m["hp"]
	var person := run.person_in(room)
	var choice := await _spirit_screen(room["id"], earned, person, combat.reached)
	if choice == "release":
		run.release_spirit(room["id"], person.get("id", ""), combat.reached)
		var wakes := combat.reached or _wakes_anyway(room["id"], person)
		await _card_reward((Story.REWARD_WOKE if wakes else Story.REWARD_HOME).format({"who": person.get("name", "")}), run.card_choices(), person.get("id", "") if wakes else "")
	else:
		run.bind_spirit(room["id"], choice, person.get("id", ""), combat.reached)
	if room["type"] != "fight":
		await _trait_screen()
	if run.finds_item(room["type"]):
		await _item_screen()
	return true


func _end_act() -> void:
	await _story(Story.ACTS[run.act]["after"], "The Road Goes On", "")
	run.next_act()
	var learnt: Dictionary = Princess.STAGES[run.light_stage()]
	await _story("%s\n\nWhen you ask the princess for help in a fight, she now does this as well:\n\n%s" % [" ".join([learnt["what"], Storyteller.light_says(run, run.act - 1)]), CardDef.describe(learnt["fx"], "", false)],
		"The Lost Princess", "people/princess", "Continue", "level_up")
	if run.act == 1:
		await _recruit_screen()
	elif run.act == 2:
		await _last_page_screen()


## The Queen is beaten, and the party finds out who cast the spell.
func _reveal() -> void:
	_place.go("rite")
	Music.play("boss", {"pulse": 0.7})
	var kept := run.traitor_is_here()
	var fought := not run.member(RunState.TRAITOR).is_empty() # not just waiting at camp
	var who := _stand_in_name() if fought else ""
	await _story(Story.REVEAL_QUEEN, "What the Queen Remembered", "people/queen")
	await _story((Story.REVEAL_KEPT if kept else Story.REVEAL_LEFT).format({"hazel": Storyteller.hazel_says(run)}), "Hazel", "people/mender", "\"Hazel?\"", "encounter")
	await _story(Story.REVEAL_WHY, "The one who cast it", "people/odile", "Continue", "rage")
	run.traitor_turns()
	var text := Story.REVEAL_TEAM_KEPT if fought else Story.REVEAL_TEAM_LEFT
	var rules := Story.REVEAL_TEAM_KEPT_RULES if fought else Story.REVEAL_TEAM_LEFT_RULES
	await _story("%s\n\n%s" % [text.format({"who": who}), rules.format({"who": who})],
		"The Last of You", "", "Stop her", "recruit" if fought else "page")


func _finale() -> void:
	RunState.delete_save()
	kingdom.end_campaign(run.ending())
	var ending: Dictionary = Story.ENDINGS[run.ending()]
	_place.go(ending["place"])
	Music.play("title", {} if ending["place"] == "dawn" else QUIET)
	await _story(ending["text"], ending["name"], NO_ART, "Continue", "release")
	if ending["place"] == "dawn":
		_place.go("valley") # the heroes are in the painting of the dawn already
	await _story("\n\n".join(Storyteller.heroes_after(run)), Story.AFTER_TITLE[run.ending()])
	var loose := Storyteller.loose_ends(run)
	if not loose.is_empty():
		await _story("\n\n".join(loose), Story.LOOSE_ENDS_TITLE, NO_ART)
	_place.go(ending["place"])
	await _story("%s\n\nSpirits released: %d\nSpirits bound: %d\nCards in your deck: %d" % [
		ending["tail"], run.released, run.bound, run.deck.size()], ending["name"], NO_ART, "Continue")


# ------------------------------------------------------------------ frame

## Standard screen: top bar, a centred column for content, and the party below.
## `refresh` redraws the screen already showing, so nothing moves in again. `place` is somewhere other
## than where the act happens.
func _frame(show_party := true, refresh := false, place := "") -> VBoxContainer:
	_place.go(place if place != "" else ACT_PLACES[run.act])
	if place == "camp":
		Music.play("title", QUIET)
	else:
		Music.play("road")
	var had_chrome := not _chrome.is_empty()
	_new_screen(true)
	if not refresh:
		Sfx.play("whoosh")
	var margin := Kit.screen()
	_host.add_child(margin)
	var v := Kit.vbox(8)
	margin.add_child(v)
	_chrome.append(_top_bar())
	v.add_child(_chrome[0])
	var content := Kit.vbox(14, true)
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(content)
	if show_party:
		_chrome.append(_party_strip())
		v.add_child(_chrome[1])
	_note_shown()
	if not had_chrome:
		Motion.enter(_chrome[0], 0.0, Vector2(0, -50))
		if show_party:
			Motion.enter(_chrome[1], 0.05, Vector2(0, 90))
	if not refresh:
		_arrive.call_deferred(content)
	return content


## Remembers the silver and HP on show, for the next screen to count from.
func _note_shown() -> void:
	_silver_shown = run.silver
	for m in run.members:
		_hp_shown[m["id"]] = m["hp"]


func _top_bar() -> Control:
	var p := Kit.panel()
	var h := Kit.hbox(15)
	p.add_child(h)
	var act: Dictionary = Story.ACTS[run.act]
	h.add_child(Kit.label("Act %d: %s" % [run.act + 1, act["name"]], 22, Kit.GOLD))
	var goal := Kit.label(act["goal"], 16, Kit.DIM)
	goal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(goal)
	h.add_child(Kit.label("Released %d" % run.released, 21, Kit.BLUE))
	h.add_child(Kit.label("Bound %d" % run.bound, 21, Kit.ARCANE))
	var silver := Kit.label("Silver %d" % run.silver, 21, Kit.GOLD)
	h.add_child(silver)
	if run.silver != _silver_shown:
		Kit.count(silver, "Silver %d", _silver_shown, run.silver)
		Motion.pop(silver)
		Sfx.play("coins")
	var deck_button := Kit.button("Deck (%d)" % run.deck.size(), _show_deck, 130, "deck_open")
	deck_button.custom_minimum_size.y = 36
	h.add_child(Kit.button("Party", _show_party, 90, "deck_open"))
	h.get_child(-1).custom_minimum_size.y = 36
	h.add_child(deck_button)
	_deck_button = deck_button
	h.add_child(Kit.settings_button())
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
		row.add_child(Actor.new().setup(m["id"], 2.6).indoors())
		var v := Kit.vbox(3, true)
		row.add_child(v)
		v.add_child(Kit.label("%s, the %s" % [info["person"], info["name"]], 17))
		var bar := Kit.hp_bar(_hp_shown.get(m["id"], m["hp"]), m["max_hp"], info["color"], 160)
		Kit.set_hp.call_deferred(bar, m["hp"])
		bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		v.add_child(bar)
		var traits := PackedStringArray()
		for t in m["traits"]:
			traits.append(PartyLibrary.TRAITS[t]["name"])
		v.add_child(Kit.prose(", ".join(traits) if not traits.is_empty() else "No traits yet", 14, 172, Kit.DIM))
		var items := Kit.hbox(6)
		for id in m["items"]:
			items.add_child(Kit.item_icon(id, 30))
		v.add_child(items)
		p.tooltip_text = _hero_notes(m)
		p.gui_input.connect(func(event):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				_show_party())
	return h


## What a hero's traits and items do, one per line.
func _hero_notes(m: Dictionary) -> String:
	var lines := PackedStringArray()
	for t in m["traits"]:
		lines.append("%s: %s" % [PartyLibrary.TRAITS[t]["name"], PartyLibrary.TRAITS[t]["text"]])
	for id in m["items"]:
		lines.append("%s: %s" % [ItemLibrary.ITEMS[id]["name"], ItemLibrary.describe(id)])
	return "\n".join(lines)


func _choose(value) -> Callable:
	return func(): chosen.emit(value)


# ------------------------------------------------------------------ title and story

## Returns "continue" with the saved campaign in `run`, or "new".
func _title_screen() -> String:
	var saved := RunState.load_run(kingdom)
	while true:
		_new_screen()
		_place.go("title")
		Music.play("title")
		# The name goes in the open sky, and the buttons on the grass below it.
		var v := Kit.vbox(4)
		v.position = Vector2(64, 54)
		_host.add_child(v)
		var title := Kit.title(Story.TITLE, 100)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		v.add_child(title)
		v.add_child(Kit.painted(Story.TAGLINE, 24, Kit.CREAM, false))
		var buttons := Kit.vbox(12)
		_host.add_child(buttons)
		if saved != null:
			buttons.add_child(Kit.button("Continue", _choose("continue"), 250, "confirm"))
		buttons.add_child(Kit.button("New campaign", _choose("new"), 250, "confirm"))
		buttons.add_child(Kit.button("Rosemere", _choose("rosemere"), 250))
		buttons.add_child(Kit.button("How to play", _choose("help"), 250))
		for b in buttons.get_children():
			b.custom_minimum_size.y = 56
			b.add_theme_font_size_override("font_size", 23)
		buttons.position = Vector2(72, 676 - 68 * buttons.get_child_count())
		_settings_corner()
		_arrive(v)
		_arrive(buttons)
		match await chosen:
			"continue":
				run = saved
				return "continue"
			"new":
				return "new"
			"rosemere":
				await _rosemere_screen()
			"help":
				await _story(HOW_TO, "How to play", "icons/cards", "Next")
				await _story(Story.HOW_TO_REACH, "Who they used to be", "items/grave_lantern", "Next")
				await _choice_page(Story.INTRO[-1]["text"], "How to play", "Got it")
	return ""


# ------------------------------------------------------------------ Rosemere

## A new campaign, up to its first map: the story, the gate, and whatever the gifts ask for.
func _begin() -> void:
	# Anybody who has got this far before has seen the story.
	var seen := kingdom.home_count() > 0 or not kingdom.endings.is_empty() or not kingdom.echoes.is_empty()
	if not seen or await _again_page():
		_place.go("valley")
		Music.play("title", QUIET)
		for page in Story.INTRO:
			await _intro_page(page)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var neighbours := kingdom.at_the_gate(rng)
	var echo := kingdom.echo_offer(rng)
	var taken := []
	if not neighbours.is_empty() or echo != "":
		taken = await _gate_screen(neighbours, echo)
	run = RunState.new_run(-1, kingdom)
	_note_shown()
	for id in taken:
		if id == RosemereGate.ECHO:
			run.apply_ops([["card", echo], ["bound", 1]])
		else:
			await _op_screens(run.apply_gift(id))


## For somebody who knows the story. Returns whether they want to hear it again.
func _again_page() -> bool:
	_place.go(Rosemere.light(kingdom.awake_count(), kingdom.total()))
	return await _story(Story.AGAIN_TEXT, Story.AGAIN_TITLE, "people/princess", "Skip the story", "page", "Hear it again") == false


func _gate_screen(neighbours: Array, echo: String) -> Array:
	_new_screen()
	_place.go(Rosemere.light(kingdom.awake_count(), kingdom.total()))
	Music.play("town", Music.town_layers(float(kingdom.awake_count()) / kingdom.total()))
	Sfx.play("whoosh")
	var gate := RosemereGate.new().setup(neighbours, echo)
	gate.set_out.connect(func(taken): chosen.emit(taken))
	_host.add_child(gate)
	_settings_corner()
	return await chosen


## Rosemere as it is, from the title screen.
func _rosemere_screen() -> void:
	var town := _open_town([])
	town.buttons.add_child(Kit.button("Back", _choose(true), 180, "back"))
	await chosen


## Rosemere after a campaign: whoever came home lights up. Returns whether to set out again at once.
func _homecoming() -> bool:
	var town := _open_town(kingdom.news)
	# Lambdas here belong to the screen, so nothing happens once it has gone.
	town.told.connect(func():
		_place.go(town.light_now())
		Kit.clear(town.buttons)
		town.buttons.add_child(Kit.button("Set out again", _choose(true), 180, "confirm"))
		town.buttons.add_child(Kit.button("Title screen", _choose(false), 180, "back"))
		# The first of a double tap may have been for the button that was here.
		town.buttons.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
		town.create_tween().tween_callback(func(): town.buttons.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED).set_delay(0.35))
	if not kingdom.news.is_empty():
		town.buttons.add_child(Kit.button("Show them all", town.hurry, 180))
	town.tell()
	return await chosen


func _open_town(news: Array) -> Rosemere:
	_new_screen()
	Sfx.play("page")
	var town := Rosemere.new().setup(kingdom, news)
	_place.go(town.light_now())
	_host.add_child(town)
	_settings_corner()
	return town


func _intro_page(page: Dictionary) -> void:
	_place.go(page["place"])
	match page["art"]:
		"PARTY": await _cast_page(page["text"])
		"CHOICE": await _choice_page(page["text"], "Release or Bind", "Set out")
		_: await _story(page["text"], page["title"], page["art"])


## The heroes, standing in the valley one beside another, and who each of them is.
func _cast_page(text: String) -> void:
	_new_screen()
	Sfx.play("page")
	var margin := Kit.screen(20)
	_host.add_child(margin)
	var v := Kit.vbox(0)
	margin.add_child(v)
	var p := Kit.panel(Kit.FRAME, 14)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(p)
	var words := Kit.prose(text, 23, 900, Kit.TEXT, true)
	p.add_child(words)
	Motion.write_out(words)
	Motion.enter(p, 0.0, Vector2(0, -26))
	v.add_child(Kit.spacer())
	var row := Kit.hbox(26, true)
	v.add_child(row)
	var delay := 0.25
	# The princess keeps close to Bram, and well away from Hazel: a clue nobody is told about yet.
	for id in ["princess"] + PartyLibrary.STARTING_PARTY:
		var one := Kit.vbox(6)
		one.size_flags_vertical = Control.SIZE_SHRINK_END
		var a := Actor.new().setup(id, 7.4)
		one.add_child(a)
		var tag := Kit.panel(Kit.PAPER, 9)
		var lines := Kit.vbox(0)
		tag.add_child(lines)
		lines.add_child(Kit.label(Princess.STAGES[0]["name"] if id == "princess" else _full_name(id), 21, Kit.GOLD, true))
		lines.add_child(Kit.prose(Story.CAST[id], 17, 236, Kit.TEXT, true))
		one.add_child(tag)
		row.add_child(one)
		# They come in one at a time, and each has a moment to be looked at.
		Motion.enter(one, delay, Vector2(-70, 0) if id != "princess" else Vector2(0, -70))
		if id != "princess":
			a.create_tween().tween_callback(func(): a.jump(Vector2.ZERO, 0.32, 16.0)).set_delay(delay + 0.22)
		delay += 0.22
	v.add_child(_gap(10))
	var b := Kit.button("Continue", _choose(true), 200)
	v.add_child(b)
	_settings_corner()
	await chosen


## What becomes of a spirit, in pictures.
func _choice_page(text: String, title: String, button: String) -> void:
	_new_screen()
	Sfx.play("page")
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_host.add_child(center)
	var p := Kit.panel(Kit.FRAME, 18)
	center.add_child(p)
	var v := Kit.vbox(12)
	p.add_child(v)
	var name_label := Kit.title(title, 36, true)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(name_label)
	v.add_child(Kit.prose(text, 21, 1000, Kit.TEXT, true))
	var row := Kit.hbox(20, true)
	v.add_child(row)
	for binds in [false, true]:
		row.add_child(SpiritDiagram.new().setup(binds))
	v.add_child(Kit.button(button, _choose(true), 200))
	Motion.enter(p, 0.0, Vector2(0, 26), 0.97)
	Motion.enter_each(row.get_children(), 0.15)
	_settings_corner()
	await chosen


## The settings, in the top right corner of a screen that has no top bar.
func _settings_corner() -> void:
	var corner := Kit.settings_button()
	_host.add_child(corner)
	corner.position = Vector2(1280 - 20 - corner.custom_minimum_size.x, 20)


func _gap(tall: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = tall
	return c


func _full_name(id: String) -> String:
	return "%s, the %s" % [PartyLibrary.MEMBERS[id]["person"], PartyLibrary.MEMBERS[id]["name"]]


## Everyone together, as they would stand for a picture: some in front, some behind, and the princess
## in the middle.
func _group() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(480, 470)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ids: Array = run.member_ids()
	var spots := [Vector2(165, 398), Vector2(335, 392), Vector2(66, 458), Vector2(430, 458)]
	if ids.size() == 3:
		spots = [Vector2(345, 392), Vector2(90, 455), Vector2(420, 455)]
	for i in ids.size():
		_stand(c, ids[i], spots[i], 5.6 if spots[i].y < 420 else 6.4)
	_stand(c, "princess", Vector2(245, 466), 6.0)
	return c


func _stand(on: Control, id: String, feet: Vector2, big: float) -> void:
	var a := Actor.new().setup(id, big)
	a.position = feet - Vector2(a.size.x / 2, a.size.y)
	on.add_child(a)


## One page of story. With no picture, the party stands beside the text. With NO_ART the place itself is
## the picture, and the page keeps to the right of it. `other` is a second button, and only that one returns false.
func _story(text: String, title: String, art := "", button := "Continue", sound := "page", other := "") -> bool:
	_new_screen()
	Sfx.play(sound)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_host.add_child(center)
	var p := Kit.panel(Kit.FRAME, 28)
	center.add_child(p)
	var h := Kit.hbox(36)
	p.add_child(h)
	if art == NO_ART:
		center.offset_left = 520
	elif art != "":
		h.add_child(Kit.illustration(art, 270))
	else:
		center.offset_left = 520
		var group := _group()
		_host.add_child(group)
		group.position = Vector2(30, 216)
		Motion.enter_each(group.get_children(), 0.1, Vector2(-60, 0))
	var v := Kit.vbox(18, true)
	h.add_child(v)
	v.add_child(Kit.title(title, 40, true))
	var words := Kit.prose(text, 21 if text.length() < 620 else 19, 620)
	v.add_child(words)
	Motion.write_out(words)
	Motion.enter(p, 0.0, Vector2(0, 26), 0.97)
	var b := Kit.button(button, _choose(true), 200)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var row := Kit.hbox(14)
	row.add_child(b)
	if other != "":
		row.add_child(Kit.button(other, _choose(false), 200))
	v.add_child(row)
	_settings_corner()
	return await chosen


# ------------------------------------------------------------------ map

func _map_screen() -> int:
	var content := _frame(true, false, "table")
	var map := MapView.new().setup(run)
	map.room_picked.connect(func(lane): chosen.emit(lane))
	content.add_child(map)
	return await chosen


# ------------------------------------------------------------------ after a fight

## Whether releasing somebody who can't be reached in a fight wakes them all the same.
func _wakes_anyway(foe_id: String, person: Dictionary) -> bool:
	return not person.is_empty() and not PeopleLibrary.can_be_reached(foe_id)


## Returns "release", or the id of the Echo to keep.
func _spirit_screen(foe_id: String, earned: int, person := {}, reached := false) -> String:
	var foe: Dictionary = FoeLibrary.FOES[foe_id]
	var content := _frame()
	Music.play("title", QUIET)
	var sheet := Kit.panel(Kit.FRAME, 14)
	sheet.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(sheet)
	var top := Kit.hbox(30, true)
	sheet.add_child(top)
	var ghost := Actor.new().setup(foe_id, 2.6).indoors().face_other_way()
	ghost.tint(Color(0.80, 0.95, 1.25, 0.72))
	top.add_child(ghost)
	var v := Kit.vbox(8, true)
	top.add_child(v)
	v.add_child(Kit.label("%s fell still, and you found %d silver.%s" % [foe["name"], earned, " You had reached %s." % person["name"] if reached else ""], 18, Kit.DIM))
	var memory: String = person.get("memory", foe["memory"])
	v.add_child(Kit.prose(memory, 22 if memory.length() < 230 else 20, 760))
	var options := Kit.hbox(24, true)
	content.add_child(options)
	var release := Kit.vbox(10, true)
	options.add_child(release)
	var glow := "She shines brighter: +1 Block when she helps." if (run.released + 1) % Princess.SPIRITS_PER_BLOCK == 0 and Princess.brightness(run.released) < Princess.BRIGHTEST \
		else "She shines a little brighter."
	var state := "" if person.is_empty() else kingdom.state(person["id"])
	var home := Story.RELEASE_NOBODY
	if state == "awake":
		home = Story.RELEASE_AWAKE
	elif state != "" and (reached or _wakes_anyway(foe_id, person)):
		home = Story.RELEASE_WAKES.format({"who": person["name"]})
	elif state != "":
		home = Story.RELEASE_STILL_ASLEEP if state == "asleep" else Story.RELEASE_ASLEEP
	release.add_child(Kit.choice("Release", "%s\n\nEveryone heals %d, you choose a card for one of your heroes, and the last fight will be easier. The princess smiles. %s" % [home, RunState.RELEASE_HEAL, glow],
		_choose("release"), 400, true, "release"))
	var bind := Kit.vbox(6)
	options.add_child(bind)
	bind.add_child(Kit.painted(Story.BIND.format({"home": Story.BIND_NOBODY if state == "" else (Story.BIND_AWAY if state == "away" else Story.BIND_HOME)}), 19, Kit.SUNNY))
	var echoes := Kit.hbox(16, true)
	bind.add_child(echoes)
	for id in foe["echoes"]:
		var view := CardView.new().setup(CardLibrary.make(id))
		view.picked.connect(func():
			Sfx.play("bind")
			_keep_card(view)
			chosen.emit(id))
		echoes.add_child(view)
	return await chosen


## `awake` is whoever has just woken up at home, or "".
func _card_reward(text: String, choices: Array, awake := "") -> void:
	var content := _frame()
	if awake != "":
		content.add_child(Painting.new().setup(awake, 112))
	content.add_child(Kit.painted(text, 26))
	var row := Kit.hbox(26, true)
	content.add_child(row)
	for c in choices:
		var view := CardView.new().setup(CardLibrary.make(c["id"], c["up"]))
		view.picked.connect(func():
			_keep_card(view)
			chosen.emit(c))
		row.add_child(view)
	content.add_child(Kit.button("Skip", _choose({}), 170, "back"))
	var pick: Dictionary = await chosen
	if not pick.is_empty():
		run.add_card(pick["id"], pick["up"])


func _trait_screen() -> void:
	var choices := run.trait_choices()
	if choices.is_empty():
		return
	var content := _frame()
	content.add_child(Kit.painted("One of you has grown. Who?", 26))
	var row := Kit.hbox(20, true)
	content.add_child(row)
	for c in choices:
		var info: Dictionary = PartyLibrary.MEMBERS[c["member"]]
		var t: Dictionary = PartyLibrary.TRAITS[c["trait"]]
		var v := Kit.vbox(8)
		v.add_child(Actor.new().setup(c["member"], 5))
		v.add_child(Kit.choice("%s: %s" % [info["person"], t["name"]], t["text"], _choose(c), 340, true, "level_up"))
		row.add_child(v)
	run.learn_trait(await chosen)


func _recruit_screen() -> void:
	var content := _frame()
	content.add_child(Kit.note(Story.RECRUIT_TEXT, 19, 900))
	var row := Kit.hbox(24, true)
	content.add_child(row)
	for id in run.recruits_available():
		var info: Dictionary = PartyLibrary.MEMBERS[id]
		var h := Kit.hbox(10)
		h.add_child(Actor.new().setup(id, 5))
		h.add_child(Kit.choice("%s, the %s" % [info["person"], info["name"]],
			"%s\n\n%s" % [info["pitch"], info["style"]], _choose(id), 420, true, "recruit"))
		row.add_child(h)
	var id: String = await chosen
	run.recruit(id)
	await _fit_in(id)


## Someone new at a full table: who fights, and who keeps the camp?
func _fit_in(id: String) -> void:
	if not run.member(id).is_empty():
		return
	var content := _frame()
	content.add_child(Kit.note(Story.MEETING_FULL, 20, 980))
	var out: String = await _pick_hero(content, run.members + [run.hero(id)])
	if out != id:
		run.swap(out, id)


## A row of heroes to choose one from. With `back`, a button to choose nobody ("").
func _pick_hero(content: Control, heroes: Array, back := false) -> String:
	var row := Kit.hbox(14, true)
	content.add_child(row)
	for m in heroes:
		var info: Dictionary = PartyLibrary.MEMBERS[m["id"]]
		var v := Kit.vbox(8)
		v.add_child(Actor.new().setup(m["id"], 4))
		v.add_child(Kit.choice(info["person"], "The %s. HP %d/%d\nTraits: %d  Items: %d" % [info["name"], m["hp"], m["max_hp"], m["traits"].size(), m["items"].size()],
			_choose(m["id"]), 220 if heroes.size() < 6 else 1200 / heroes.size() - 14, true, "click"))
		row.add_child(v)
	if back:
		content.add_child(Kit.button("Back", _choose(""), 170, "back"))
	return await chosen


## A hero met by chance: take them along, or not.
func _meeting_screen(id: String) -> void:
	var info: Dictionary = PartyLibrary.MEMBERS[id]
	var who := {"who": info["person"]}
	var item: String = info["items"][0]
	who["item"] = "%s: %s" % [ItemLibrary.ITEMS[item]["name"], ItemLibrary.describe(item)]
	var v := _tale_frame(Story.MEETING_TITLE, "people/%s" % id, info["found"])
	v.add_child(Kit.prose("%s, the %s. %s" % [info["person"], info["name"], info["style"]], 18, 700, Kit.GOLD))
	v.add_child(Kit.choice("Ask %s to come with you" % info["person"], Story.MEETING_JOIN.format(who), _choose("join"), 700, true, "recruit"))
	v.add_child(Kit.choice(Story.MEETING_PART["label"], Story.MEETING_PART["hint"].format(who), _choose("part"), 700))
	Sfx.play("encounter")
	if await chosen == "join":
		run.recruit_wanderer(id)
		await _fit_in(id)
	else:
		run.heal_all(8)
		await _tale_result(Story.MEETING_TITLE, "people/%s" % id, Story.MEETING_PART["result"].format(who))


## Swap people between the party and the camp, as often as you like.
func _camp_screen() -> void:
	while true:
		var content := _frame(true, false, "camp")
		content.add_child(Kit.painted("Who joins the party?", 26))
		var back: String = await _pick_hero(content, run.camp, true)
		if back == "":
			return
		content = _frame(true, false, "camp")
		content.add_child(Kit.painted("Who stays at camp instead of %s?" % PartyLibrary.MEMBERS[back]["person"], 26))
		var out: String = await _pick_hero(content, run.members, true)
		if out != "":
			run.swap(out, back)
			Sfx.play("recruit")
			return


func _item_screen() -> void:
	var choices := run.item_choices()
	if choices.is_empty():
		return
	var content := _frame()
	content.add_child(Kit.painted("Something was left behind. Who is it for?", 26))
	var row := Kit.hbox(20, true)
	content.add_child(row)
	for id in choices:
		var item: Dictionary = ItemLibrary.ITEMS[id]
		var v := Kit.vbox(10)
		v.add_child(Kit.item_icon(id, 120))
		v.add_child(Kit.choice("%s: %s" % [PartyLibrary.MEMBERS[ItemLibrary.owner_of(id)]["person"], item["name"]],
			"%s\n\n%s" % [ItemLibrary.describe(id), item["lore"]], _choose(id), 360, true, "level_up"))
		row.add_child(v)
	content.add_child(Kit.button("Leave it", _choose(""), 170, "back"))
	var pick: String = await chosen
	if pick != "":
		run.gain_item(pick)


func _stand_in_name() -> String:
	return PartyLibrary.MEMBERS[run.stand_in()]["person"]


## Before act 3, the player can leave Hazel behind. Either way the party has four people in the
## last fight: see RunState.leave_traitor() and traitor_turns().
func _last_page_screen() -> void:
	var who := {"who": _stand_in_name()}
	var v := _tale_frame(Story.LAST_PAGE_TITLE, "people/%s" % run.stand_in(), Story.LAST_PAGE_TEXT.format(who))
	var at_camp := run.member(RunState.TRAITOR).is_empty()
	for option in [Story.LAST_PAGE_KEEP, Story.LAST_PAGE_LEAVE]:
		var hint: String = Story.LAST_PAGE_LEAVE_CAMP if at_camp and option == Story.LAST_PAGE_LEAVE else option["hint"]
		v.add_child(Kit.choice(option["label"], hint.format(who), _choose(option), 700))
	Sfx.play("encounter")
	var pick: Dictionary = await chosen
	if pick == Story.LAST_PAGE_LEAVE:
		run.leave_traitor()
	await _tale_result(Story.LAST_PAGE_TITLE, "people/mender", pick["result"])


# ------------------------------------------------------------------ rest, shop, events

## `aside` is what else is said tonight. It stays the same when the player comes back from another screen.
func _rest_screen(aside := Storyteller.fireside(run)) -> void:
	var content := _frame(true, false, "camp")
	content.add_child(Kit.painted(Story.CAMPFIRE[run.act], 23))
	if aside != "":
		content.add_child(Kit.painted(aside, 20, Kit.SUNNY))
	var row := Kit.hbox(24, true)
	content.add_child(row)
	row.add_child(Kit.choice("Sleep", "Everyone heals %d%% of their max HP." % int(RunState.REST_HEAL * 100), _choose("sleep"), 380, true, "rest"))
	row.add_child(Kit.choice("Practise", "Upgrade a card in your deck.", _choose("practise"), 380, not run.upgradable().is_empty(), "click"))
	if not run.camp.is_empty():
		content.add_child(Kit.button("Change the party", _choose("party"), 240))
	# Last, so that they are on the ground.
	var fire := Kit.hbox(4, true)
	fire.add_child(Kit.picture("icons/fire_camp", 170))
	var light := Actor.new().setup("princess", 4.6).face_other_way()
	light.size_flags_vertical = Control.SIZE_SHRINK_END
	fire.add_child(light)
	content.add_child(fire)
	var pick: String = await chosen
	if pick == "party":
		await _camp_screen()
		await _rest_screen(aside)
	elif pick == "sleep":
		run.rest()
	elif not await _pick_upgrade(true):
		await _rest_screen(aside)


func _shop_screen() -> void:
	var stock := run.make_shop()
	var item: String = (run.item_choices() + [""])[0]
	var greeting := Storyteller.pedlar(run)
	var refresh := false
	while true:
		var content := _beside_cart(_frame(true, refresh, "pedlar"), refresh)
		refresh = true
		content.add_child(Kit.painted(greeting, 20))
		var row := Kit.hbox(16, true)
		content.add_child(row)
		for ware in stock:
			var afford: bool = run.silver >= ware["price"]
			var v := Kit.vbox(4)
			var view := CardView.new().setup(CardLibrary.make(ware["id"], ware["up"]), "" if afford else "Not enough silver")
			view.picked.connect(func():
				_keep_card(view)
				chosen.emit(ware))
			v.add_child(view)
			v.add_child(Kit.painted("%d silver" % ware["price"], 21, Kit.SUNNY if afford else Kit.CORAL))
			row.add_child(v)
		if item != "":
			var afford := run.silver >= RunState.PRICE_ITEM
			var v := Kit.hbox(14, true)
			v.add_child(Kit.item_icon(item, 84))
			v.add_child(Kit.choice("%s, for %s" % [ItemLibrary.ITEMS[item]["name"], PartyLibrary.MEMBERS[ItemLibrary.owner_of(item)]["person"]],
				ItemLibrary.describe(item), _choose("item"), 400, afford, "level_up"))
			v.add_child(Kit.painted("%d silver" % RunState.PRICE_ITEM, 21, Kit.SUNNY if afford else Kit.CORAL))
			content.add_child(v)
		var extras := Kit.hbox(16, true)
		content.add_child(extras)
		var remove := Kit.button("Remove a card (%d)" % run.remove_price(), _choose("remove"), 240)
		remove.disabled = run.silver < run.remove_price()
		extras.add_child(remove)
		var supper := Kit.button("Hot meal, all heal 8 (%d)" % RunState.PRICE_SUPPER, _choose("supper"), 280, "fx_heal")
		supper.disabled = run.silver < RunState.PRICE_SUPPER
		extras.add_child(supper)
		extras.add_child(Kit.button("Leave", _choose("leave"), 170, "back"))
		var pick = await chosen
		if pick is Dictionary:
			run.silver -= pick["price"]
			run.add_card(pick["id"], pick["up"])
			stock.erase(pick)
		elif pick == "remove":
			var price := run.remove_price()
			refresh = false # coming back from another screen
			if await _pick_remove(true):
				run.silver -= price
				run.removals += 1
		elif pick == "item":
			run.silver -= RunState.PRICE_ITEM
			run.gain_item(item)
			item = ""
		elif pick == "supper":
			run.silver -= RunState.PRICE_SUPPER
			run.heal_all(8)
		else:
			return


## The pedlar's cart fills the left of the picture, so their wares go to the right of it.
func _beside_cart(content: VBoxContainer, refresh: bool) -> VBoxContainer:
	var h := Kit.hbox(0)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(h)
	var cart := Kit.spacer()
	cart.size_flags_horizontal = Control.SIZE_FILL
	cart.custom_minimum_size.x = 470
	h.add_child(cart)
	var v := Kit.vbox(12, true)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	if not refresh:
		_arrive.call_deferred(v)
	return v


func _event_screen(id: String) -> void:
	await _tale(id, Story.EVENTS[id], Story.EVENT_ART[id])


## Something that happens because of what the player has done: see Storyteller.next_scene().
func _scene_screen(scene: Dictionary) -> void:
	if scene.has("options"):
		await _tale(scene["id"], scene, scene["art"])
		return
	var screens := run.apply_ops(scene.get("ops", []))
	Sfx.play("encounter")
	await _tale_result(scene["name"], scene["art"], scene["text"], scene.get("note", ""))
	await _op_screens(screens)


## A tale with a choice at the end of it, and what comes of that.
func _tale(id: String, event: Dictionary, art: String) -> void:
	var v := _tale_frame(event["name"], art, event["text"])
	for option in event["options"]:
		v.add_child(Kit.choice(option["label"], option["hint"], _choose(option), 700,
			run.silver >= option.get("needs_silver", 0)))
	Sfx.play("encounter")
	var option: Dictionary = await chosen
	run.choices[id] = event["options"].find(option)
	var screens := run.apply_ops(option["ops"])
	await _tale_result(event["name"], art, option["result"])
	await _op_screens(screens)


## The screens that RunState.apply_ops() and apply_gift() ask for.
func _op_screens(screens: Array) -> void:
	for s in screens:
		match s:
			"pick_upgrade": await _pick_upgrade(false)
			"pick_remove": await _pick_remove(false)
			"pick_copy": await _pick_copy()
			"pick_trade": await _pick_trade()
			"pick_item": await _item_screen()
			"rare_reward": await _card_reward("Choose a rare card.", run.card_choices(true))
			"trait": await _trait_screen()


## Something that happens on the road: a picture beside words. Returns the column for the choices.
func _tale_frame(title: String, art: String, text: String) -> VBoxContainer:
	var content := _frame()
	var sheet := Kit.panel(Kit.FRAME, 8)
	sheet.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(sheet)
	var h := Kit.hbox(36, true)
	sheet.add_child(h)
	if art.begins_with("home/"):
		h.add_child(Painting.new().setup(art.trim_prefix("home/"), 200))
	else:
		h.add_child(Kit.illustration(art, 240))
	var v := Kit.vbox(7, true)
	h.add_child(v)
	v.add_child(Kit.title(title, 30, true))
	# Half a line between paragraphs, not a whole one: three choices have to fit under them.
	var words := Kit.prose(text.replace("\n\n", "\n"), 18, 700)
	words.add_theme_constant_override("paragraph_spacing", 9)
	v.add_child(words)
	Motion.write_out(words)
	return v


## `note` is what it did, in the words of the rules.
func _tale_result(title: String, art: String, text: String, note := "") -> void:
	var v := _tale_frame(title, art, text)
	if note != "":
		v.add_child(Kit.prose(note, 18, 700, Kit.GOLD))
	var next := Kit.button("Continue", _choose(true))
	next.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(next)
	await chosen


# ------------------------------------------------------------------ deck

func _pick_upgrade(can_cancel: bool) -> bool:
	var indices := run.upgradable()
	if indices.is_empty():
		return true
	var pick: int = await _pick_card("Choose a card to upgrade. Each is shown as it will be.", indices, true, can_cancel)
	if pick >= 0:
		Sfx.play("card_upgrade")
		run.upgrade_card(pick)
	return pick >= 0


func _pick_remove(can_cancel: bool) -> bool:
	var pick: int = await _pick_card("Choose a card to remove for good.", range(run.deck.size()), false, can_cancel)
	if pick >= 0:
		Sfx.play("card_remove")
		run.remove_card(pick)
	return pick >= 0


func _pick_copy() -> void:
	var pick: int = await _pick_card("Choose a card to copy.", run.copyable(), false, false)
	Sfx.play("card_gain")
	run.copy_card(pick)


func _pick_trade() -> void:
	var pick: int = await _pick_card("Choose a card to trade. You get another of the same hero's.", run.tradable(), false, false)
	var old := run.card(pick)
	run.trade_card(pick)
	var content := _frame()
	content.add_child(Kit.painted("You gave away %s, and this is what you got." % old.name, 26))
	var row := Kit.hbox(0, true)
	content.add_child(row)
	row.add_child(CardView.new().setup(run.card(pick)))
	content.add_child(Kit.button("Continue", _choose(true), 170))
	Sfx.play("card_gain")
	await chosen


## Shows deck cards by index and returns the one picked, or -1.
func _pick_card(title: String, indices: Array, as_upgraded: bool, can_cancel: bool) -> int:
	var content := _frame(false)
	content.add_child(Kit.painted(title, 23))
	content.add_child(_card_grid(indices, as_upgraded, func(i): chosen.emit(i)))
	if can_cancel:
		content.add_child(Kit.button("Back", _choose(-1), 170, "back"))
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
		var view := CardView.new().setup(run.card(i, as_upgraded))
		view.picked.connect(on_pick.bind(i))
		flow.add_child(view)
		# Only the cards on screen need to arrive; the rest are below the fold.
		if flow.get_child_count() <= 21:
			Motion.enter(view, 0.03 + 0.018 * flow.get_child_count(), Vector2(0, 40))
	return scroll


## Everyone travelling with you, and what their traits and items do.
func _show_party() -> void:
	var v := _open_overlay("Your party")
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(grid)
	var her := Kit.hbox(14, true)
	her.add_child(Actor.new().setup("princess", 2.8))
	var words := Kit.vbox(6)
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	her.add_child(words)
	words.add_child(Kit.painted("%s. Once in every fight: %s" % [Princess.STAGES[run.light_stage()]["name"], Princess.describe(run.light_stage(), run.released)], 19, Kit.SUNNY, false))
	words.add_child(Kit.prose("The story so far: %s" % Story.SO_FAR[run.act], 17, 860, Color(0.96, 0.92, 0.84)))
	var deeds := Storyteller.so_far(run)
	if deeds != "":
		words.add_child(Kit.prose(deeds, 17, 860, Color(0.96, 0.92, 0.84)))
	v.add_child(her)
	v.move_child(her, 1)
	for m in run.members + run.camp:
		var info: Dictionary = PartyLibrary.MEMBERS[m["id"]]
		var p := Kit.panel(Kit.PAPER if m.has("cards") else Kit.FRAME)
		grid.add_child(p)
		var row := Kit.hbox(14)
		p.add_child(row)
		row.add_child(Actor.new().setup(m["id"], 3.0).indoors())
		var lines := Kit.vbox(5)
		row.add_child(lines)
		lines.add_child(Kit.label("%s, the %s%s" % [info["person"], info["name"], " (at camp)" if m.has("cards") else ""], 22, Kit.GOLD))
		lines.add_child(Kit.label("HP %d/%d" % [m["hp"], m["max_hp"]], 19))
		for t in m["traits"]:
			lines.add_child(Kit.prose("%s: %s" % [PartyLibrary.TRAITS[t]["name"], PartyLibrary.TRAITS[t]["text"]], 17, 446, Kit.DIM))
		for id in m["items"]:
			var item := Kit.hbox(8)
			item.add_child(Kit.item_icon(id, 30))
			item.add_child(Kit.prose("%s: %s" % [ItemLibrary.ITEMS[id]["name"], ItemLibrary.describe(id)], 17, 410))
			lines.add_child(item)
	v.add_child(Kit.button("Close", _close_overlay.bind(FADE), 170, "deck_close"))


## Look-only view of the deck, laid over whatever screen is showing.
func _show_deck() -> void:
	var v := _open_overlay("Your deck: %d cards" % run.deck.size())
	var order := range(run.deck.size())
	order.sort_custom(func(a, b):
		var ca: Dictionary = run.deck[a]
		var cb: Dictionary = run.deck[b]
		var ids := CardLibrary.CARDS.keys()
		return ids.find(ca["id"]) < ids.find(cb["id"]))
	v.add_child(_card_grid(order, false, func(_i): Sfx.play("card_select")))
	v.add_child(Kit.button("Close", _close_overlay.bind(FADE), 170, "deck_close"))


func _open_overlay(title: String) -> VBoxContainer:
	_close_overlay(0.0)
	_overlay.modulate.a = 0.0
	_overlay_fade = _overlay.create_tween()
	_overlay_fade.tween_property(_overlay, "modulate:a", 1.0, FADE)
	var shade := ColorRect.new()
	shade.color = Color(0.20, 0.15, 0.20, 0.86)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(shade)
	var margin := Kit.screen(24)
	_overlay.add_child(margin)
	var v := Kit.vbox(12)
	margin.add_child(v)
	v.add_child(Kit.title(title, 32))
	return v


func _close_overlay(time: float) -> void:
	if _overlay_fade != null:
		_overlay_fade.kill()
	if time == 0.0:
		Kit.clear(_overlay)
		_overlay.modulate.a = 1.0
		return
	_overlay_fade = Motion.fade_out(_overlay, time)
	_overlay_fade.finished.connect(_close_overlay.bind(0.0))
