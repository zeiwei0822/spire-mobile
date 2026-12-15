extends Control

func _ready() -> void:
	var p := UI.page(self, "營火", "rest")
	p.add_child(UI.status_bar())
	var body := HBoxContainer.new()
	body.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 40)
	p.add_child(body)
	var fire := UI.icon("node_rest", 300)
	fire.size_flags_horizontal = SIZE_EXPAND_FILL
	body.add_child(fire)
	var opts := VBoxContainer.new()
	opts.custom_minimum_size.x = 600
	opts.alignment = BoxContainer.ALIGNMENT_CENTER
	opts.add_theme_constant_override("separation", 14)
	body.add_child(opts)
	opts.add_child(UI.button("休息：回復 30%% 最大生命（+%d）" % int(Game.max_hp * 0.3), func():
		Game.rest_heal()
		Sfx.play("heal")
		_done(), 100, Color(0.15, 0.4, 0.25)))
	var up := UI.button("鍛造：升級一張牌", func():
		UI.card_picker(self, "選擇要升級的牌", Game.upgradable_cards(), func(id: String):
			Game.upgrade_card(id)
			_done()), 100, UI.COL_GOLD)
	up.disabled = Game.upgradable_cards().is_empty()
	opts.add_child(up)
	opts.add_child(UI.button("整理：移除牌組中的一張牌", func():
		UI.card_picker(self, "選擇要移除的牌", Game.deck, func(id: String):
			Game.remove_card(id)
			_done()), 100))

func _done() -> void:
	Game.advance()
	Game.go("map_screen")
