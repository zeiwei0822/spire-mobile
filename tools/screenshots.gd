extends Node
## Renders each screen and saves PNGs. Needs a real (or Xvfb) display:
##   godot --path . res://tools/screenshots.tscn -- /output/dir

var out_dir := "/tmp"

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	Game.persist = false
	var main: Control = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await _wait()
	await _shot("01_title")
	Game.new_run(4)
	Game.floor_idx = 4
	Game.gold = 180
	Game.potions = ["fire_potion", "block_potion"] as Array[String]
	Game.add_relic("vajra")
	Game.hex_mode = true
	Game.go("hextech_screen")
	await _wait()
	await _shot("02b_hextech")
	Game.choose_hex(0)
	Game.make_choices()
	Game.choices = [{"type": "battle", "enemies": ["jaw_worm", "louse"]}, {"type": "elite", "enemies": ["gremlin_nob"]}, {"type": "shop"}]
	Game.go("map_screen")
	await _wait()
	await _shot("02_map")
	Game.choices = [{"type": "battle", "enemies": ["jaw_worm", "louse", "slime"]}]
	Game.choose_node(0)
	Game.go("battle_ui")
	await _wait()
	var ui: Control = main.current
	ui.instant = true
	await _shot("03_battle")
	# select an attack card to show targeting highlight, then play a few cards
	for i in ui.battle.hand.size():
		if Data.cards[ui.battle.hand[i]].target == "enemy":
			ui._on_card(i)
			break
	await _wait()
	await _shot("04_battle_targeting")
	ui._on_enemy(0)
	await get_tree().create_timer(0.25).timeout
	await _shot("05_battle_hit")
	Game.choices = [{"type": "battle", "enemies": ["louse"]}]
	Game.choose_node(0)
	var b := Game.build_battle()
	_win(b)
	Game.end_battle(b)
	Game.go("reward_screen")
	await _wait()
	await _shot("06_reward")
	Game.go("rest_screen")
	await _wait()
	await _shot("07_rest")
	Game.current = {"type": "shop"}
	Game._make_shop()
	Game.go("shop_screen")
	await _wait()
	await _shot("08_shop")
	Game.event_id = "altar"
	Game.go("event_screen")
	await _wait()
	await _shot("09_event")
	UI.card_picker(main.current, "牌組", Game.deck)
	await _wait()
	await _shot("10_deck")
	Game.won = true
	Game.go("end_screen")
	await _wait()
	await _shot("11_end")
	Game.new_run(9)
	Game.choices = [{"type": "boss", "enemies": ["guardian"]}]
	Game.choose_node(0)
	Game.go("battle_ui")
	await _wait()
	var bui: Control = main.current
	bui.battle.player.add_status("vulnerable", 2)
	bui.battle.enemies[0].block = 15
	bui.battle.enemies[0].hp = 90
	bui.refresh()
	await get_tree().create_timer(0.45).timeout
	await _shot("12_boss")
	Game.choices = [{"type": "elite", "enemies": ["sentinel", "book_of_stabbing"]}]
	Game.choose_node(0)
	Game.go("battle_ui")
	await _wait()
	await _shot("13_elite")
	get_tree().quit()

func _win(b: Battle) -> void:
	for e in b.enemies:
		e.hp = 0
	b._check_end()

func _wait() -> void:
	await get_tree().create_timer(0.35).timeout

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/%s.png" % [out_dir, name])
	print("saved ", name, " ", img.get_size())
