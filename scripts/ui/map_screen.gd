extends Control

const NODE_COL := {"battle": Color(0.22, 0.24, 0.34), "elite": Color(0.5, 0.3, 0.1), "boss": Color(0.55, 0.1, 0.1),
	"rest": Color(0.15, 0.4, 0.25), "shop": Color(0.45, 0.38, 0.1), "event": Color(0.3, 0.2, 0.45)}

func _ready() -> void:
	if Game.needs_hex() and not Game.run_over:
		Game.go.call_deferred("hextech_screen")
		return
	Game.save_run()
	var p := UI.page(self, "選擇道路", "map")
	var info := HBoxContainer.new()
	info.add_theme_constant_override("separation", 30)
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_child(UI.status_bar())
	p.add_child(info)
	p.add_child(UI.relic_row())
	if Game.choices.is_empty() or not Game.choices[0].has("idx"):
		info.add_child(_progress())
		_legacy(p)
	else:
		_build_map(p)

# ---------- branching map ----------
var area: Control
var node_btns: Dictionary = {}   # "floor:idx" -> Button
var sel := -1                    # index into Game.choices of the tapped node
var info_label: Label
var go_btn: Button

func _build_map(p: VBoxContainer) -> void:
	area = Control.new()
	area.size_flags_vertical = SIZE_EXPAND_FILL
	area.size_flags_horizontal = SIZE_EXPAND_FILL
	area.draw.connect(_draw_lines)
	area.resized.connect(_layout)
	p.add_child(area)
	var reach := {}
	for i in Game.choices.size():
		reach[int(Game.choices[i].idx)] = i
	var cur := Game.local_floor()
	for lf in Game.ACT_LEN:
		for j in Game.act_map[lf].size():
			var n: Dictionary = Game.act_map[lf][j]
			var b := Button.new()
			b.custom_minimum_size = Vector2(76, 76)
			b.size = Vector2(76, 76)
			b.icon = Art.icon("node_" + n.type)
			b.expand_icon = true
			b.add_theme_constant_override("icon_max_width", 56)
			var visited: bool = lf < cur and Game.map_path.size() > lf and int(Game.map_path[lf]) == j
			var open: bool = lf == cur and reach.has(j)
			var sb := StyleBoxFlat.new()
			sb.set_corner_radius_all(40)
			sb.bg_color = NODE_COL.get(n.type, Color(0.2, 0.2, 0.3))
			sb.set_border_width_all(5 if open else 3)
			sb.border_color = Color(1, 0.85, 0.3) if open else (Color(0.9, 0.9, 0.7) if visited else Color(0.1, 0.1, 0.15))
			for st in ["normal", "hover", "pressed", "disabled", "focus"]:
				b.add_theme_stylebox_override(st, sb)
			b.disabled = not open
			if open:
				b.pressed.connect(_tap.bind(reach[j]))
				var t := b.create_tween().set_loops()
				t.tween_property(b, "scale", Vector2(1.12, 1.12), 0.6).set_trans(Tween.TRANS_SINE)
				t.tween_property(b, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_SINE)
				b.pivot_offset = Vector2(38, 38)
			elif not visited:
				b.modulate = Color(0.62, 0.62, 0.72)
			if n.type == "boss":
				sb.set_corner_radius_all(60)
				b.custom_minimum_size = Vector2(104, 104)
				b.size = Vector2(104, 104)
				b.pivot_offset = Vector2(52, 52)
				b.add_theme_constant_override("icon_max_width", 80)
			area.add_child(b)
			node_btns["%d:%d" % [lf, j]] = b
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 12)
	p.add_child(bottom)
	info_label = UI.label("點選發亮的節點前進", 24, false)
	info_label.size_flags_horizontal = SIZE_EXPAND_FILL
	info_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	info_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UI.outline(info_label, 4)
	bottom.add_child(info_label)
	var deck := UI.button("牌組（%d）" % Game.deck.size(), func(): UI.card_picker(self, "牌組", Game.deck), 60)
	deck.icon = Art.icon("deck")
	deck.expand_icon = true
	deck.custom_minimum_size.x = 220
	bottom.add_child(deck)
	go_btn = UI.button("前往", func(): if sel >= 0: _pick(sel), 60, UI.COL_GOLD)
	go_btn.custom_minimum_size.x = 200
	go_btn.disabled = true
	bottom.add_child(go_btn)
	if Game.choices.size() == 1:
		_tap(0)
	_layout.call_deferred()

func _node_pos(lf: int, j: int) -> Vector2:
	var n: Dictionary = Game.act_map[lf][j]
	var pad := Vector2(70, 56)
	var w := maxf(area.size.x - pad.x * 2.0, 100.0)
	var h := maxf(area.size.y - pad.y * 2.0, 100.0)
	var lane: float = 1.5 if n.type == "boss" else float(n.lane)
	return pad + Vector2(w * lf / (Game.ACT_LEN - 1), h * lane / (Game.LANES - 1))

func _layout() -> void:
	if area == null:
		return
	for k in node_btns:
		var parts: PackedStringArray = k.split(":")
		var b: Button = node_btns[k]
		b.position = _node_pos(int(parts[0]), int(parts[1])) - b.size / 2.0
	area.queue_redraw()

func _draw_lines() -> void:
	var cur := Game.local_floor()
	for lf in Game.ACT_LEN - 1:
		for j in Game.act_map[lf].size():
			var a := _node_pos(lf, j)
			for l in Game.act_map[lf][j].links:
				var bpos := _node_pos(lf + 1, int(l))
				var taken: bool = lf < cur and Game.map_path.size() > lf + 1 and int(Game.map_path[lf]) == j and int(Game.map_path[lf + 1]) == int(l)
				var fresh: bool = lf + 1 == cur and Game.map_path.size() >= cur and int(Game.map_path[cur - 1]) == j
				var col := Color(1, 0.85, 0.3, 0.95) if (taken or fresh) else Color(0.55, 0.58, 0.7, 0.5)
				area.draw_line(a, bpos, Color(0, 0, 0, 0.5), 9.0, true)
				area.draw_line(a, bpos, col, 5.0 if (taken or fresh) else 3.0, true)
	if cur > 0 and Game.map_path.size() >= cur:
		area.draw_arc(_node_pos(cur - 1, int(Game.map_path[cur - 1])), 46.0, 0.0, TAU, 32, Color(1, 1, 0.8), 3.0, true)

func _tap(i: int) -> void:
	if sel == i:
		_pick(i)
		return
	sel = i
	var node: Dictionary = Game.choices[i]
	var txt: String = Game.NODE_NAMES[node.type]
	if node.has("enemies"):
		var names: Array[String] = []
		for id in node.enemies:
			names.append(Data.enemies[id].name)
		txt += "：" + "、".join(names)
	info_label.text = txt
	go_btn.disabled = false
	Sfx.play("click")

func _legacy(p: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.size_flags_vertical = SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 14)
	p.add_child(row)
	for i in Game.choices.size():
		var nb := _node_button(i)
		nb.size_flags_horizontal = SIZE_EXPAND_FILL
		row.add_child(nb)
	var deck := UI.button("  查看牌組（%d 張）" % Game.deck.size(), func(): UI.card_picker(self, "牌組", Game.deck), 56)
	deck.icon = Art.icon("deck")
	deck.expand_icon = true
	p.add_child(deck)

## Row of dots: floors passed / current / ahead, ending in the boss crown.
func _progress() -> Control:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 6)
	for f in Game.ACT_LEN:
		var cur := Game.local_floor()
		if f == Game.ACT_LEN - 1:
			var c := UI.icon("node_boss", 36)
			c.modulate = Color.WHITE if f == cur else Color(1, 1, 1, 0.45)
			h.add_child(c)
			continue
		var dot := Panel.new()
		var s := 24 if f == cur else 14
		dot.custom_minimum_size = Vector2(s, s)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(s)
		sb.bg_color = Color(0.95, 0.78, 0.3) if f <= cur else Color(0.3, 0.32, 0.4)
		sb.border_color = Color(1, 1, 0.8) if f == cur else Color(0.1, 0.1, 0.15)
		sb.set_border_width_all(3)
		dot.add_theme_stylebox_override("panel", sb)
		h.add_child(dot)
	return h

func _node_button(i: int) -> Button:
	var node: Dictionary = Game.choices[i]
	var b := UI.button("", _pick.bind(i), 200, NODE_COL.get(node.type, UI.COL_BTN))
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 6)
	b.add_child(v)
	var ic := UI.icon("node_" + node.type, 120)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(ic)
	var t := UI.label(Game.NODE_NAMES[node.type], 36)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.outline(t, 6)
	v.add_child(t)
	if node.has("enemies"):
		var names: Array[String] = []
		for id in node.enemies:
			names.append(Data.enemies[id].name)
		var nl := UI.label("、".join(names), 22)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UI.outline(nl, 4)
		v.add_child(nl)
		var faces := HBoxContainer.new()
		faces.alignment = BoxContainer.ALIGNMENT_CENTER
		faces.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for id in node.enemies:
			var f := TextureRect.new()
			f.texture = Art.enemy(id)
			f.custom_minimum_size = Vector2(84, 84)
			f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			f.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			f.mouse_filter = Control.MOUSE_FILTER_IGNORE
			faces.add_child(f)
		v.add_child(faces)
	return b

func _pick(i: int) -> void:
	match Game.choose_node(i):
		"battle", "elite", "boss":
			Game.go("battle_ui")
		"rest":
			Game.go("rest_screen")
		"shop":
			Game.go("shop_screen")
		"event":
			Game.go("event_screen")
