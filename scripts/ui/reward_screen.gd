extends Control

func _ready() -> void:
	var p := UI.page(self, "戰鬥勝利", "map")
	var r: Dictionary = Game.reward
	var info := HBoxContainer.new()
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation", 34)
	info.add_child(UI.status_bar())
	info.add_child(UI.chip("coin", "+%d" % int(r.gold), 36, 28))
	p.add_child(info)
	var extra := HBoxContainer.new()
	extra.alignment = BoxContainer.ALIGNMENT_CENTER
	extra.add_theme_constant_override("separation", 40)
	if r.relic != "":
		extra.add_child(UI.chip(r.relic, "遺物：%s　%s" % [Data.relics[r.relic].name, Data.relics[r.relic].desc], 44, 20))
	if r.potion != "":
		extra.add_child(UI.chip(r.potion, "藥水：%s　%s" % [Data.potions[r.potion].name, Data.potion_text(r.potion)], 44, 20))
	p.add_child(extra)
	if not r.get("boss_relics", []).is_empty():
		var rr := HBoxContainer.new()
		rr.alignment = BoxContainer.ALIGNMENT_CENTER
		rr.add_theme_constant_override("separation", 14)
		var rl := UI.label("Boss 遺物：", 24, false)
		rl.autowrap_mode = TextServer.AUTOWRAP_OFF
		rr.add_child(rl)
		for rid in r.boss_relics:
			var rb := UI.button("%s　%s" % [Data.relics[rid].name, Data.relics[rid].desc], func(): pass, 64, UI.COL_GOLD)
			rb.icon = Art.icon(rid)
			rb.expand_icon = true
			rb.add_theme_font_size_override("font_size", 16)
			rb.clip_text = true
			rb.pressed.connect(func():
				Game.add_relic(rid)
				Game.reward.boss_relics = []
				rr.queue_free())
			rb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rr.add_child(rb)
		p.add_child(rr)
	p.add_child(UI.heading("選擇一張牌", 30))
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 22)
	for id in r.cards:
		var cv := CardView.make(id, "big")
		cv.custom_minimum_size = Vector2(280, 0)
		cv.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cv.pressed.connect(_take.bind(id))
		row.add_child(cv)
	p.add_child(row)
	var skip := UI.button("跳過", _take.bind(""), 54)
	skip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	skip.custom_minimum_size.x = 300
	p.add_child(skip)

func _take(id: String) -> void:
	if id != "":
		Game.claim_card(id)
	Game.advance()
	Game.go("map_screen")
