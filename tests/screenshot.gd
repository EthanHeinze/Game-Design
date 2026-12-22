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
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await shot("01_title")
	main.chosen.emit("new")
	await shot("02_intro")
	for i in 2:
		main.chosen.emit(true)
	await shot("03_intro_party")
	main.chosen.emit(true)
	await process_frame
	main.chosen.emit(true)
	await shot("04_map")
	main.chosen.emit(1)
	await shot("05_fight")
	var ui := fight_ui()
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
	main._story(Story.ENDINGS["dawn"]["text"], Story.ENDINGS["dawn"]["name"], "sprites/queen")
	await shot("16_ending")
	main._fight({"type": "boss", "id": "archivist"})
	await shot("17_archivist")
	main._fight({"type": "boss", "id": "queen"})
	await shot("18_queen")
	run.deck.clear()
	for id in CardLibrary.CARDS:
		run.add_card(id, id != "forgotten")
	for page in 3:
		main._pick_card("Every card", range(page * 21, mini(page * 21 + 21, run.deck.size())), false, false)
		await shot("19_cards_%d" % page)
	RunState.delete_save()
	if backup != null:
		backup.save()
	quit()


func fight_ui() -> CombatUI:
	return main._host.get_child(0)


func shot(name: String) -> void:
	await create_timer(1.1).timeout # let the screen finish arriving
	root.get_texture().get_image().save_png("%s/%s.png" % [out, name])
	print("saved ", name)
