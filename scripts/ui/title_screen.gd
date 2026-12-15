extends Control

func _ready() -> void:
	var p := UI.page(self, "", "menu")
	var body := HBoxContainer.new()
	body.size_flags_vertical = SIZE_EXPAND_FILL
	p.add_child(body)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 520
	left.add_theme_constant_override("separation", 12)
	body.add_child(left)
	left.add_child(UI.spacer())
	left.add_child(UI.heading("尖塔", 130))
	var sub := UI.label("SPIRE MOBILE", 28)
	sub.add_theme_color_override("font_color", Color(0.75, 0.8, 1.0))
	UI.outline(sub, 5)
	left.add_child(sub)
	left.add_child(UI.spacer())
	var m := Game.load_meta()
	var rec := UI.label("紀錄：%d 局　勝 %d 次　最高第 %d 層" % [int(m.runs), int(m.wins), int(m.best_floor)], 20)
	UI.outline(rec, 4)
	left.add_child(rec)
	if Game.has_save():
		left.add_child(UI.button("繼續上次的遊戲", func():
			if Game.load_save():
				Game.go("map_screen"), 78, UI.COL_GOLD))
	var max_asc := int(m.get("max_ascension", 0))
	if max_asc > 0:
		Game.ascension = clampi(Game.ascension, 0, max_asc)
		var asc := UI.button("", func(): pass, 56)
		asc.text = "進階難度：%d" % Game.ascension
		asc.pressed.connect(func():
			Game.ascension = (Game.ascension + 1) % (max_asc + 1)
			asc.text = "進階難度：%d" % Game.ascension)
		left.add_child(asc)
	left.add_child(UI.button("開始新的一局", func():
		Game.new_run()
		Game.go("map_screen"), 78, Color(0.45, 0.15, 0.15) if Game.has_save() else UI.COL_GOLD))
	Game.hex_mode = bool(m.get("hex_mode", true))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	left.add_child(row)
	var hexb := UI.button("", func(): pass, 56, Color(0.35, 0.22, 0.5))
	hexb.size_flags_horizontal = SIZE_EXPAND_FILL
	hexb.text = "海克斯模式：%s" % ("開" if Game.hex_mode else "關")
	hexb.pressed.connect(func():
		Game.hex_mode = not Game.hex_mode
		var d := Game.load_meta()
		d.hex_mode = Game.hex_mode
		Game.save_meta(d)
		hexb.text = "海克斯模式：%s" % ("開" if Game.hex_mode else "關"))
	row.add_child(hexb)
	var snd := UI.button("", func(): pass, 56)
	snd.size_flags_horizontal = SIZE_EXPAND_FILL
	snd.text = _snd_text()
	snd.pressed.connect(func():
		Sfx.set_muted(not Sfx.muted)
		var d := Game.load_meta()
		d.muted = Sfx.muted
		Game.save_meta(d)
		snd.text = _snd_text())
	row.add_child(snd)
	for kind in ["sfx", "music"]:
		left.add_child(_volume_row(kind))
	body.add_child(Control.new())
	body.get_child(1).size_flags_horizontal = SIZE_EXPAND_FILL

func _snd_text() -> String:
	return "音效／音樂：關" if Sfx.muted else "音效／音樂：開"

## "音效 [-] 8 [+]" row; saves to meta.
func _volume_row(kind: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var name := UI.label("音效" if kind == "sfx" else "音樂", 24)
	name.custom_minimum_size.x = 90
	UI.outline(name, 4)
	var val := UI.label("", 26)
	val.custom_minimum_size.x = 50
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.outline(val, 4)
	var change := func(d: int):
		var v: int = clampi((Sfx.sfx_level if kind == "sfx" else Sfx.music_level) + d, 0, 10)
		if kind == "sfx":
			Sfx.sfx_level = v
		else:
			Sfx.music_level = v
		Sfx.apply_levels()
		val.text = str(v)
		var m := Game.load_meta()
		m[kind + "_level"] = v
		Game.save_meta(m)
		Sfx.play("click")
	h.add_child(name)
	h.add_child(UI.button("－", func(): change.call(-1), 56))
	h.add_child(val)
	h.add_child(UI.button("＋", func(): change.call(1), 56))
	val.text = str(Sfx.sfx_level if kind == "sfx" else Sfx.music_level)
	return h
