extends Node
## Captures frames of the battle animations. Run under Xvfb: -- <outdir>

func _ready() -> void:
	var out := "user://anim"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	Game.persist = false
	var main: Control = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.5).timeout
	Game.new_run(5)
	Game.choices = [{"type": "battle", "enemies": ["jaw_worm", "louse"]}]
	Game.choose_node(0)
	Game.go("battle_ui")
	await get_tree().create_timer(1.0).timeout
	var ui: Control = main.current
	ui.instant = false
	var idx := 0
	for i in ui.battle.hand.size():
		if ui.battle.hand[i] == "strike":
			idx = i
			break
	ui._on_card(idx)
	await get_tree().create_timer(0.1).timeout
	ui._on_enemy(0)
	for k in 4:
		await get_tree().create_timer(0.09).timeout
		_shot(out, "play_%d" % k)
	while ui.busy:
		await get_tree().process_frame
	ui._on_end_turn()
	for k in 7:
		await get_tree().create_timer(0.17).timeout
		_shot(out, "end_%d" % k)
	while ui.busy:
		await get_tree().process_frame
	ui._show_pile("discard")
	await get_tree().create_timer(0.4).timeout
	_shot(out, "pile")
	get_tree().quit()

func _shot(dir: String, name: String) -> void:
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
