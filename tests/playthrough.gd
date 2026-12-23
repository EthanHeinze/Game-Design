extends SceneTree
## Plays campaigns through the real screens by pressing whatever is on offer,
## to catch dead ends and script errors that rules tests can't see.
## Usage: godot --headless --path . -s tests/playthrough.gd

const Bot := preload("res://tests/bot.gd")
const CAMPAIGNS := 6
## Every one of these has to turn up.
var SCREENS := {"Rosemere": Rosemere, "gate": RosemereGate}

var main: Control
var endings := {}
var seen := {}


func _initialize() -> void:
	var backup := RunState.load_run()
	RunState.delete_save()
	Kingdom.path = "user://playthrough_kingdom.save"
	forget_kingdom()
	Engine.time_scale = 50.0
	seed(7)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	var idle := 0
	var steps := 0
	var done := 0
	while done < CAMPAIGNS and steps < 20000:
		steps += 1
		await process_frame
		var ui = main._host.get_child(0) if main._host.get_child_count() > 0 else null
		if ui is CombatUI:
			if ui.combat.phase == CombatState.Phase.PLAYER_TURN:
				# Win most fights so that later acts get seen too.
				if ui.combat.turn == 3 and randf() < 0.9:
					ui.combat.enemy.hp = 1
				press_in_fight(ui)
			continue
		for screen in SCREENS:
			if is_instance_of(ui, SCREENS[screen]):
				seen[screen] = seen.get(screen, 0) + 1
		var options := pressable(main._host)
		if options.is_empty():
			idle += 1
			if idle > 200:
				print("STUCK with nothing to press")
				finish(backup, 1)
				return
			continue
		idle = 0
		var pick = options[randi_range(0, options.size() - 1)]
		if pick is CardView:
			pick.picked.emit()
		else:
			pick.pressed.emit()
		endings = main.kingdom.endings
		done = endings.values().reduce(func(sum, n): return sum + n, 0)
	print("%d campaigns finished in %d steps: %s" % [done, steps, endings])
	var saved := Kingdom.load_kingdom()
	print("%d home, %d awake, of %d. Echoes: %d. Presses on each screen: %s" % [saved.home_count(), saved.awake_count(), saved.total(), saved.echoes.size(), seen])
	var bad: bool = done < CAMPAIGNS or seen.size() < SCREENS.size() or saved.awake_count() == 0 or saved.awake_count() == saved.home_count() or saved.home_count() != main.kingdom.home_count()
	finish(backup, int(bad))


## Leaves both saves as they were before.
func finish(backup: RunState, code: int) -> void:
	RunState.delete_save()
	if backup != null:
		backup.save()
	forget_kingdom()
	quit(code)


func forget_kingdom() -> void:
	for file in [Kingdom.path, Kingdom.path + ".tmp"]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file))


func press_in_fight(ui: CombatUI) -> void:
	# Reach about half of them, so that some wake up and some come home asleep.
	if not ui.has_meta("reaches"):
		ui.set_meta("reaches", randf() < 0.5)
	if ui.get_meta("reaches") and ui.combat.why_cant_reach() == "":
		for option in ui.combat.reach_options():
			if option["act"] == ui.combat.person["act"]:
				ui.combat.reach(option["index"])
	for i in ui.combat.hand.size():
		if ui.combat.can_play(i):
			ui._on_card_picked(i)
			if ui._selected >= 0:
				ui._on_ally_clicked(ui.combat.living_party()[0])
			return
	if randf() < 0.5:
		ui._on_ask()
	ui._on_end_turn()


func pressable(node: Node) -> Array:
	var out := []
	for c in node.get_children():
		if (c is Button and not c.disabled) or (c is CardView and c._enabled and c.picked.has_connections()):
			if not (c is Button and (c.text.begins_with("Deck") or c.text == "Party" or c.tooltip_text == "Settings" or c.tooltip_text.begins_with("Sound"))):
				out.append(c)
		out.append_array(pressable(c))
	return out
