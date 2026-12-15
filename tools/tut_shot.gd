extends Node
## Renders the first-fight tutorial card (needs a display; uses HOME-isolated meta):  -- <out.png>
func _ready() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	Game.new_run(4)
	Game.choices = [{"type": "battle", "enemies": ["jaw_worm", "louse"], "lane": 0, "links": []}]
	Game.choose_node(0)
	var main: Control = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	Game.go("battle_ui")
	for i in 20:
		await get_tree().process_frame
	await get_tree().create_timer(1.5).timeout
	get_viewport().get_texture().get_image().save_png(out)
	get_tree().quit()
