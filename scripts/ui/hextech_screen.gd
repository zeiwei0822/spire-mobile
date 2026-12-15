extends Control
## Start of each act (hextech mode): pick 1 of 3 hextechs; shows what the enemies of this act gained.

const TIER_COL := {"silver": Color(0.78, 0.82, 0.9), "gold": Color(1.0, 0.78, 0.3), "prismatic": Color(0.85, 0.55, 1.0)}

var box: HBoxContainer
var reroll_btn: Button

func _ready() -> void:
	if Game.hex_offer.is_empty() or int(Game.hex_offer.get("act", -1)) != Game.act():
		Game.roll_hex()
		Game.save_run()
	add_child(SceneBg.make(Game.act(), "elite" if Game.hex_offer.tier == "gold" else ("boss" if Game.hex_offer.tier == "prismatic" else "battle")))
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_preset(PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var root := VBoxContainer.new()
	root.set_anchors_preset(PRESET_FULL_RECT)
	root.offset_left = 40
	root.offset_right = -40
	root.offset_top = 20
	root.offset_bottom = -20
	root.add_theme_constant_override("separation", 14)
	add_child(root)
	var tier: String = Game.hex_offer.tier
	var title := UI.heading("第 %d 幕・選擇海克斯符文" % (Game.act() + 1), 40)
	root.add_child(title)
	var sub := UI.label("本幕稀有度：%s" % Game.HEX_TIER_NAMES[tier], 26)
	sub.add_theme_color_override("font_color", TIER_COL[tier])
	UI.outline(sub, 6)
	root.add_child(sub)
	box = HBoxContainer.new()
	box.size_flags_vertical = SIZE_EXPAND_FILL
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 26)
	root.add_child(box)
	_fill()
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 20)
	root.add_child(bottom)
	var foe := UI.label(_enemy_text(), 20, false)
	foe.size_flags_horizontal = SIZE_EXPAND_FILL
	foe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	foe.add_theme_color_override("font_color", Color(1, 0.6, 0.55))
	UI.outline(foe, 5)
	bottom.add_child(foe)
	reroll_btn = UI.button("", _reroll, 64, Color(0.25, 0.3, 0.45))
	reroll_btn.custom_minimum_size.x = 220
	bottom.add_child(reroll_btn)
	_update_reroll()
	if Game.hextechs.size() > 0:
		var owned := UI.label("已擁有：" + "、".join(Game.hextechs.map(func(h): return Data.hextech.player[h].name)), 18, false)
		UI.outline(owned, 4)
		root.add_child(owned)

func _enemy_text() -> String:
	var parts: Array[String] = []
	for id in Game.enemy_hex:
		var d: Dictionary = Data.hextech.enemy[id]
		parts.append("%s（%s）" % [d.name, d.desc])
	return "本幕敵人獲得：" + "　".join(parts)

func _fill() -> void:
	for c in box.get_children():
		c.queue_free()
	var opts: Array = Game.hex_offer.options
	for i in opts.size():
		box.add_child(_option(str(opts[i]), i))

func _option(id: String, i: int) -> Control:
	var d: Dictionary = Data.hextech.player[id]
	var col: Color = TIER_COL[d.tier]
	var b := Button.new()
	b.custom_minimum_size = Vector2(320, 360)
	b.size_flags_vertical = SIZE_SHRINK_CENTER
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.07, 0.08, 0.12, 0.94) if st != "hover" else Color(0.12, 0.13, 0.2, 0.96)
		sb.border_color = col
		sb.set_border_width_all(4 if st != "hover" else 6)
		sb.set_corner_radius_all(18)
		sb.shadow_color = Color(col, 0.45)
		sb.shadow_size = 18 if st == "hover" else 10
		b.add_theme_stylebox_override(st, sb)
	var v := VBoxContainer.new()
	v.set_anchors_preset(PRESET_FULL_RECT)
	v.offset_left = 18
	v.offset_right = -18
	v.offset_top = 22
	v.offset_bottom = -18
	v.add_theme_constant_override("separation", 12)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var badge := Panel.new()
	badge.custom_minimum_size = Vector2(120, 120)
	badge.size_flags_horizontal = SIZE_SHRINK_CENTER
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = col.darkened(0.6)
	bsb.border_color = col
	bsb.set_border_width_all(5)
	bsb.set_corner_radius_all(60)
	bsb.shadow_color = Color(col, 0.6)
	bsb.shadow_size = 14
	badge.add_theme_stylebox_override("panel", bsb)
	var ic := UI.icon(str(d.icon), 80)
	ic.position = Vector2(20, 20)
	badge.add_child(ic)
	v.add_child(badge)
	var nm := UI.label(d.name, 30)
	nm.add_theme_color_override("font_color", col.lightened(0.2))
	UI.outline(nm, 6)
	v.add_child(nm)
	var ds := UI.label(d.desc, 21)
	ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ds.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(ds)
	b.pressed.connect(func():
		Sfx.play("click")
		Game.choose_hex(i)
		Game.go("map_screen"))
	return b

func _reroll() -> void:
	Game.roll_hex(true)
	Game.save_run()
	_fill()
	_update_reroll()

func _update_reroll() -> void:
	var n := int(Game.hex_offer.get("rerolls", 0))
	reroll_btn.text = "重新選擇（%d）" % n
	reroll_btn.disabled = n <= 0
