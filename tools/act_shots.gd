extends Node
## Screens from acts 2/3: map, boss battle, boss relic reward. Run under Xvfb: -- <outdir>

func _ready() -> void:
	var out := "user://acts"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	Game.persist = false
	var main: Control = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	Game.new_run(5)
	for k in 4:
		Game.choose_node(0)
		Game.advance()
	Game.go("map_screen")
	await get_tree().create_timer(0.5).timeout
	_shot(out, "map_act2")
	Game.floor_idx = 29
	Game.choices = [{"type": "boss", "enemies": ["time_eater"]}]
	Game.choose_node(0)
	Game.go("battle_ui")
	await get_tree().create_timer(1.2).timeout
	main.current.instant = true
	_shot(out, "boss_act3")
	Game.floor_idx = 19
	Game.choices = [{"type": "battle", "enemies": ["slaver_blue", "slaver_red"]}]
	Game.choose_node(0)
	Game.go("battle_ui")
	await get_tree().create_timer(1.2).timeout
	_shot(out, "battle_act2")
	Game.floor_idx = 9
	Game.choices = [{"type": "boss", "enemies": ["guardian"]}]
	Game.choose_node(0)
	var b := Game.build_battle()
	for e in b.enemies:
		e.hp = 0
	b._check_end()
	Game.end_battle(b)
	Game.go("reward_screen")
	await get_tree().create_timer(0.6).timeout
	_shot(out, "boss_reward")
	get_tree().quit()

func _shot(dir: String, name: String) -> void:
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])
