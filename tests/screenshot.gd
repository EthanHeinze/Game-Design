extends SceneTree
## Walks the real game through its screens and saves a PNG of each.
## Usage: godot --path . --rendering-driver opengl3 -s tests/screenshot.gd -- outdir

var main: Control
var out := "."


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	var backup := RunState.load_run()
	RunState.delete_save()
	# The real Rosemere is left alone.
	Kingdom.path = "user://screenshot_kingdom.save"
	forget_kingdom()
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await shot("01_title")
	main.chosen.emit("new")
	for page in Story.INTRO.size():
		await create_timer(1.2).timeout
		await shot("02_intro_%d" % (page + 1))
		main.chosen.emit(true)
	await shot("04_map")
	main.chosen.emit(1)
	await shot("05_fight")
	var ui := fight_ui()
	ui._on_ask()
	await create_timer(0.4).timeout
	await shot("05_little_light")
	ui.combat.hand.append(CardLibrary.make("follow_through"))
	ui.combat.hand.append(CardLibrary.make("mend"))
	ui.combat.hand.append(CardLibrary.make("passing_curse", true))
	ui.combat.hand.append(CardLibrary.make("temper", true))
	ui.combat.hand.append(CardLibrary.make("echo_bellringer", true))
	ui.combat.energy = 9
	ui.combat.play_card(5)
	await create_timer(0.35).timeout
	await shot("06_strike")
	ui._on_card_picked(5)
	await shot("06_choose_ally")
	ui.combat.enemy.hp = 1
	ui.combat.hand.append(CardLibrary.make("strike"))
	ui.combat.energy = 3
	ui.combat.play_card(ui.combat.hand.size() - 1)
	await ui.finished
	await shot("07_spirit")
	main.chosen.emit("release")
	await shot("08_card_reward")
	main.chosen.emit({})
	await process_frame
	# From here, drive single screens directly on a mid-campaign run.
	var run: RunState = main.run
	run.recruit("runesmith")
	run.learn_trait({"member": "warden", "trait": "bulwark"})
	run.learn_trait({"member": "warden", "trait": "spiked_shield"})
	run.next_act()
	run.enter(0)
	run.silver = 60
	main._map_screen()
	await shot("09_map_act2")
	main._event_screen("margin_notes")
	await shot("10_event")
	main._shop_screen()
	await shot("11_shop")
	main._rest_screen()
	await shot("12_rest")
	main._trait_screen()
	await shot("13_trait")
	run.members.pop_back()
	main._recruit_screen()
	await shot("14_recruit")
	run.recruit("hexer")
	main._pick_card("Choose a card to upgrade. Each is shown as it will be.", run.upgradable(), true, true)
	await shot("15_upgrade")
	main._place.go("dawn")
	main._story(Story.ENDINGS["dawn"]["text"], Story.ENDINGS["dawn"]["name"], main.NO_ART)
	await shot("16_ending")
	main._fight({"type": "boss", "id": "archivist"})
	await shot("17_archivist")
	main._meeting_screen("sexton")
	await shot("24_meeting")
	run.recruit_wanderer("sexton")
	main._fit_in("sexton")
	await shot("25_full")
	run.recruit_wanderer("bard")
	run.swap("striker", "bard")
	run.swap("warden", "sexton")
	run.gain_item("lute" if "lute" not in run.hero("bard")["items"] else "dancing_shoes")
	main._rest_screen()
	await shot("26_rest")
	main._camp_screen()
	await shot("27_camp")
	main._item_screen()
	await shot("28_item")
	main._shop_screen()
	await shot("29_shop")
	main._show_party()
	await shot("30_party")
	main._fight({"type": "fight", "id": "court_knight"})
	await create_timer(1.0).timeout
	for id in ["opening_note", "headstone", "everyone_sings", "procession"]:
		fight_ui().combat.hand.append(CardLibrary.make(id))
	fight_ui().combat.play_card(5)
	await create_timer(0.45).timeout
	root.get_texture().get_image().save_png("%s/31_new_fight.png" % out)
	await shot("32_new_fight")
	run.camp.clear()
	run.members.clear()
	run.deck.clear()
	for id in ["duelist", "keeper", "mender", "hexer"]:
		run.recruit(id)
	main._fight({"type": "fight", "id": "hound"})
	await create_timer(1.0).timeout
	for id in ["sic_em", "en_garde", "riposte"]:
		fight_ui().combat.hand.append(CardLibrary.make(id))
	fight_ui().combat.play_card(6)
	fight_ui().combat.play_card(5)
	await create_timer(1.3).timeout
	fight_ui()._on_end_turn()
	await create_timer(1.0).timeout
	root.get_texture().get_image().save_png("%s/33_new_fight.png" % out)
	await create_timer(4.0).timeout
	main._fight({"type": "boss", "id": "queen"})
	await shot("18_queen")
	run.members.remove_at(3)
	main._last_page_screen()
	await shot("20_last_page")
	main._reveal()
	for page in 4:
		await create_timer(1.5).timeout
		await shot("21_reveal_%d" % page)
		if page < 3:
			main.chosen.emit(true)
	main._fight({"type": "boss", "id": "odile"})
	await create_timer(1.0).timeout
	var last := fight_ui()
	last.combat.hand.append(CardLibrary.make("staff_crack", true, true))
	last.combat.hand.append(CardLibrary.make("mend", false, true))
	last.combat.play_card(5)
	await create_timer(0.35).timeout
	await shot("22_odile")
	last._on_end_turn()
	await create_timer(0.75).timeout
	root.get_texture().get_image().save_png("%s/23_odile_attacks.png" % out)
	await create_timer(3.0).timeout
	await town()
	run.deck.clear()
	for id in CardLibrary.CARDS:
		run.add_card(id, id != "forgotten")
	for page in 5:
		main._pick_card("Every card", range(page * 21, mini(page * 21 + 21, run.deck.size())), false, false)
		await shot("19_cards_%d" % page)
	RunState.delete_save()
	if backup != null:
		backup.save()
	forget_kingdom()
	quit()


func forget_kingdom() -> void:
	for file in [Kingdom.path, Kingdom.path + ".tmp"]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file))


## Rosemere with some of them home, the first few of those awake.
func kingdom(home: int, awake: int) -> Kingdom:
	forget_kingdom()
	var k := Kingdom.new()
	var everybody := PeopleLibrary.everybody()
	for i in home:
		var p: Dictionary = everybody[(i * 7) % everybody.size()]
		k.welcome(p["foe"], p["person"]["id"], i < awake)
	return k


## Everything between campaigns, and a spirit both reached and not.
func town() -> void:
	for at in [[0, 0, "40_rosemere_empty"], [9, 4, "41_rosemere_night"], [18, 14, "42_rosemere_dusk"], [34, 32, "43_rosemere_dawn"]]:
		main.kingdom = kingdom(at[0], at[1])
		main._rosemere_screen()
		await shot(at[2])
	main._host.get_child(0)._lanterns["tom"].pressed.emit()
	await shot("44_rosemere_slip")
	main.kingdom = kingdom(12, 9)
	main.kingdom.begin_campaign()
	main.kingdom.welcome("hound", "nipper", true)
	main.kingdom.welcome("paper_moth", "ned", false)
	main._homecoming()
	await create_timer(0.8).timeout
	await shot("45_homecoming")
	main._host.get_child(0).hurry()
	await shot("46_homecoming_done")
	main.kingdom = kingdom(28, 24)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	main._gate_screen(main.kingdom.at_the_gate(rng), "echo_bellringer")
	await shot("47_gate")
	main._again_page()
	await shot("48_again")
	main.kingdom = kingdom(0, 0)
	main._spirit_screen("scarecrow", 22, PeopleLibrary.person("scarecrow", "tom"), true)
	await shot("49_spirit_reached")
	main._spirit_screen("executioner", 22, PeopleLibrary.person("executioner", "stephen"), false)
	await shot("50_spirit_not_reached")
	main._event_screen("book_raft")
	await shot("51_three_options")


func fight_ui() -> CombatUI:
	return main._host.get_child(0)


func shot(name: String) -> void:
	await create_timer(1.1).timeout # let the screen finish arriving
	root.get_texture().get_image().save_png("%s/%s.png" % [out, name])
	print("saved ", name)
