extends Control

func _ready() -> void:
	Sfx.play("win" if Game.won else "lose")
	var m := Game.load_meta()
	var p := UI.page(self, "通關！" if Game.won else "你倒下了…", "menu")
	var body := HBoxContainer.new()
	body.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 40)
	p.add_child(body)
	var hero := TextureRect.new()
	hero.texture = Art.enemy("player")
	hero.size_flags_horizontal = SIZE_EXPAND_FILL
	hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero.modulate = Color.WHITE if Game.won else Color(0.45, 0.45, 0.5)
	body.add_child(hero)
	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 600
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_theme_constant_override("separation", 14)
	body.add_child(right)
	var stat := UI.label("抵達第 %d 層\n牌組 %d 張　遺物 %d 件　金幣 %d" % [Game.floor_idx + 1, Game.deck.size(), Game.relics.size(), Game.gold], 30)
	UI.outline(stat, 5)
	right.add_child(stat)
	var tot := UI.label("總計 %d 局　勝 %d 次　最高第 %d 層" % [int(m.runs), int(m.wins), int(m.best_floor)], 20)
	UI.outline(tot, 4)
	right.add_child(tot)
	right.add_child(UI.button("再來一局", func():
		Game.new_run()
		Game.go("map_screen"), 88, UI.COL_GOLD))
	right.add_child(UI.button("回標題", func(): Game.go("title_screen"), 64))
