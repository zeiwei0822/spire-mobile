class_name UI
extends RefCounted
## Helpers for building the code-made screens.

const COL_BTN := Color(0.2, 0.22, 0.3)
const COL_GOLD := Color(0.55, 0.4, 0.1)
const COL_POTION := Color(0.15, 0.4, 0.3)
const TXT_GOLD := Color(1.0, 0.88, 0.5)

static func style(b: Button, col: Color) -> void:
	for st in ["normal", "hover", "pressed", "disabled"]:
		var sb := StyleBoxFlat.new()
		var c := col
		if st == "hover":
			c = col.lightened(0.1)
		elif st == "pressed":
			c = col.darkened(0.15)
		elif st == "disabled":
			c = col.darkened(0.5)
		sb.bg_color = c
		sb.border_color = c.lightened(0.38)
		sb.set_border_width_all(2)
		sb.border_width_bottom = 2 if st == "pressed" else 6   # bevel: thick lip underneath
		sb.border_width_top = 3
		sb.set_corner_radius_all(12)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 6 if st == "pressed" else 4
		sb.content_margin_bottom = 4 if st == "pressed" else 6
		sb.shadow_color = Color(0, 0, 0, 0.5)
		sb.shadow_size = 4
		sb.shadow_offset = Vector2(0, 3)
		b.add_theme_stylebox_override(st, sb)

static func outline(l: Label, size: int = 6) -> void:
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.08))
	l.add_theme_constant_override("outline_size", size)

static func background(parent: Control, bg_name: String) -> void:
	var t := TextureRect.new()
	t.texture = Art.bg(bg_name)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)

static func page(parent: Control, title: String, bg_name: String = "plain") -> VBoxContainer:
	background(parent, bg_name)
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 28
	root.offset_right = -28
	root.offset_top = 14
	root.offset_bottom = -14
	root.add_theme_constant_override("separation", 8)
	parent.add_child(root)
	if title != "":
		root.add_child(heading(title, 38))
	return root

static func heading(text: String, size: int = 44) -> Label:
	var l := label(text, size)
	l.add_theme_color_override("font_color", TXT_GOLD)
	outline(l, 8)
	return l

static func spacer() -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c

static func label(text: String, size: int = 24, center: bool = true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if center:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

static func icon(name: String, size: int = 40) -> TextureRect:
	var t := TextureRect.new()
	t.texture = Art.icon(name)
	t.custom_minimum_size = Vector2(size, size)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

## Icon + text, e.g. coin + "180".
static func chip(icon_name: String, text: String, size: int = 30, font: int = 24) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 4)
	h.add_child(icon(icon_name, size))
	var l := label(text, font, false)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outline(l, 5)
	h.add_child(l)
	return h

static func button(text: String, cb: Callable, min_h: int = 80, col: Color = COL_BTN) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.y = min_h
	b.pressed.connect(func():
		Sfx.play("click")
		cb.call())
	style(b, col)
	return b

static func hp_bar(cur: int, mx: int, col: Color = Color(0.85, 0.22, 0.22), h: int = 24) -> ProgressBar:
	var p := ProgressBar.new()
	p.max_value = maxi(1, mx)
	p.value = cur
	p.show_percentage = false
	p.custom_minimum_size.y = h
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.12, 0.05, 0.07)
	bg.border_color = Color(0, 0, 0)
	bg.set_border_width_all(2)
	bg.set_corner_radius_all(h)
	var fill := StyleBoxFlat.new()
	fill.bg_color = col
	fill.set_corner_radius_all(h)
	p.add_theme_stylebox_override("background", bg)
	p.add_theme_stylebox_override("fill", fill)
	var l := label("%d/%d" % [cur, mx], 16)
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outline(l, 4)
	p.add_child(l)
	return p

static func status_bar() -> Control:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 22)
	h.add_child(chip("heart", "%d/%d" % [Game.hp, Game.max_hp]))
	h.add_child(chip("coin", str(Game.gold)))
	h.add_child(chip("node_boss", Game.floor_text()))
	return h

## Relic and potion icons; tapping a relic shows its description in the label below.
static func relic_row() -> Control:
	var v := VBoxContainer.new()
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 4)
	v.add_child(row)
	var info := label(" ", 18)
	for r in Game.relics:
		var b := Button.new()
		b.icon = Art.icon(r)
		b.expand_icon = true
		b.custom_minimum_size = Vector2(56, 56)
		style(b, Color(0.16, 0.16, 0.22))
		b.pressed.connect(func(): info.text = "%s：%s" % [Data.relics[r].name, Data.relics[r].desc])
		row.add_child(b)
	for p in Game.potions:
		var t := icon(p, 56)
		row.add_child(t)
	for h in Game.hextechs:
		row.add_child(hex_badge(h, 56, func(): info.text = "海克斯・%s：%s" % [Data.hextech.player[h].name, Data.hextech.player[h].desc]))
	v.add_child(info)
	return v

const HEX_COL := {"silver": Color(0.78, 0.82, 0.9), "gold": Color(1.0, 0.78, 0.3), "prismatic": Color(0.85, 0.55, 1.0)}

## Round badge for a hextech (player or enemy): tier-coloured ring around its icon.
static func hex_badge(id: String, size: int, on_press: Callable) -> Button:
	var d: Dictionary = Data.hextech.player.get(id, Data.hextech.enemy.get(id, {}))
	var col: Color = HEX_COL.get(d.get("tier", "silver"), Color.WHITE)
	var b := Button.new()
	b.icon = Art.icon(str(d.get("icon", "coin")))
	b.expand_icon = true
	b.custom_minimum_size = Vector2(size, size)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = col.darkened(0.7)
		sb.border_color = col
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(size)
		sb.set_content_margin_all(size * 0.14)
		b.add_theme_stylebox_override(st, sb)
	b.pressed.connect(on_press)
	return b

static func card_label(id: String) -> String:
	var d: Dictionary = Data.cards[id]
	return "[%s] %s（%s）\n%s" % ["X" if int(d.cost) < 0 else str(int(d.cost)), d.name, Data.TYPE_NAMES[d.type], Data.card_text(id)]

## Full-screen overlay with a grid of cards (duplicates shown once with ×N). on_pick invalid -> view only.
static func card_picker(parent: Control, title: String, cards: Array[String], on_pick: Callable = Callable()) -> void:
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(overlay)
	var inner := page(overlay, title, "plain")
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	inner.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 6
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(grid)
	var counts := {}
	for id in cards:
		counts[id] = int(counts.get(id, 0)) + 1
	var ids := counts.keys()
	ids.sort()
	for id in ids:
		var cell := VBoxContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cv := CardView.make(id, "mid")
		cv.custom_minimum_size = Vector2(0, 250)
		cv.disabled = not on_pick.is_valid()
		cv.pressed.connect(func():
			overlay.queue_free()
			if on_pick.is_valid():
				on_pick.call(id))
		cell.add_child(cv)
		if counts[id] > 1:
			cell.add_child(label("×%d" % counts[id], 20))
		grid.add_child(cell)
	if ids.is_empty():
		inner.add_child(label("沒有可選的牌" if on_pick.is_valid() else "（空）", 28))
	inner.add_child(button("關閉", func(): overlay.queue_free(), 56))
