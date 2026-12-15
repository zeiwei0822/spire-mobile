extends Node
## Simulates drag-to-play with synthetic mouse events and saves a mid-drag screenshot. -- <outdir>

func _mouse(btn: bool, pos: Vector2, pressed: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.position = pos
	e.global_position = pos
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	get_viewport().push_input(e)

func _move(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_viewport().push_input(e)

func _ready() -> void:
	var out := "user://drag"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	Game.persist = false
	var main: Control = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	Game.new_run(5)
	Game.choices = [{"type": "battle", "enemies": ["jaw_worm", "louse"]}]
	Game.choose_node(0)
	Game.go("battle_ui")
	await get_tree().create_timer(1.2).timeout
	var ui: Control = main.current
	ui.instant = false
	var idx := 0
	for i in ui.battle.hand.size():
		if ui.battle.hand[i] == "strike":
			idx = i
			break
	var card: Control = ui.hand_row.get_child(idx)
	var start := card.global_position + card.size / 2.0
	var target: Control = ui.enemy_row.get_child(1)
	var end := target.global_position + target.size / 2.0
	var hp0: int = ui.battle.enemies[1].hp
	_mouse(true, start, true)
	await get_tree().process_frame
	for k in 8:
		_move(start.lerp(end, (k + 1) / 8.0))
		await get_tree().process_frame
	await get_tree().create_timer(0.1).timeout
	get_viewport().get_texture().get_image().save_png(out + "/dragging.png")
	_mouse(true, end, false)
	await get_tree().create_timer(0.8).timeout
	print("DRAG RESULT hp ", hp0, " -> ", ui.battle.enemies[1].hp, " busy=", ui.busy, " energy=", ui.battle.energy)
	# cancel case: drop on empty space
	var c2: Control = ui.hand_row.get_child(0)
	var s2 := c2.global_position + c2.size / 2.0
	var e0: int = ui.battle.energy
	_mouse(true, s2, true)
	await get_tree().process_frame
	for k in 6:
		_move(s2 + Vector2(0, -30 * (k + 1)).rotated(0) * 0.0 + Vector2(10 * k, 0))
		await get_tree().process_frame
	_mouse(true, s2 + Vector2(60, 0), false)
	await get_tree().create_timer(0.5).timeout
	print("CANCEL energy ", e0, " -> ", ui.battle.energy)
	get_tree().quit()
