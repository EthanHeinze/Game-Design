extends SceneTree
## Renders the combat scene after a couple of plays and saves a PNG.
## Needs a display (e.g. xvfb-run): godot --path . -s tests/screenshot.gd -- out.png


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "user://combat.png"
	var scene: Control = load("res://scenes/combat.tscn").instantiate()
	root.add_child(scene)
	for i in 3:
		await process_frame
	# Play one card so the log and Block display have something to show.
	scene.combat.play_card(0)
	for i in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out)
	print("saved ", out)
	quit()
