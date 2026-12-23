extends SceneTree
## Plays campaigns through the real screens by pressing whatever is on offer,
## to catch dead ends and script errors that rules tests can't see.
## Usage: godot --headless --path . -s tests/playthrough.gd

const Bot := preload("res://tests/bot.gd")
const CAMPAIGNS := 6

var main: Control
var endings := {}


func _initialize() -> void:
	var backup := RunState.load_run()
	RunState.delete_save()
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
		var options := pressable(main._host)
		if options.is_empty():
			idle += 1
			if idle > 200:
				print("STUCK with nothing to press")
				quit(1)
				return
			continue
		idle = 0
		var pick = options[randi_range(0, options.size() - 1)]
		if pick is CardView:
			pick.picked.emit()
		else:
			if pick.text == "Back to the title":
				var e := main.run.ending() as String
				endings[e] = endings.get(e, 0) + 1
				done += 1
			elif pick.text == "Try again":
				endings["defeat"] = endings.get("defeat", 0) + 1
				done += 1
			pick.pressed.emit()
	print("%d campaigns finished in %d steps: %s" % [done, steps, endings])
	RunState.delete_save()
	if backup != null:
		backup.save()
	quit(0 if done == CAMPAIGNS else 1)


func press_in_fight(ui: CombatUI) -> void:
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
			if not (c is Button and (c.text.begins_with("Deck") or c.text == "Party" or c.tooltip_text.begins_with("Sound"))):
				out.append(c)
		out.append_array(pressable(c))
	return out
