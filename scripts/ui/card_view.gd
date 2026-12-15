class_name CardView
extends Button
## A card: frame coloured by type, rarity-coloured border, cost orb, art, type and rule text.

const RARITY_COL := {"starter": Color(0.62, 0.64, 0.7), "common": Color(0.62, 0.64, 0.7), "uncommon": Color(0.35, 0.68, 1.0), "rare": Color(1.0, 0.8, 0.3)}
const BODY_COL := {"attack": Color(0.3, 0.11, 0.11), "skill": Color(0.1, 0.19, 0.33), "power": Color(0.22, 0.12, 0.33), "status": Color(0.18, 0.19, 0.22), "curse": Color(0.2, 0.1, 0.22)}

const WIN_COL := {"attack": Color(0.42, 0.17, 0.11), "skill": Color(0.13, 0.31, 0.52), "power": Color(0.4, 0.18, 0.58), "status": Color(0.34, 0.36, 0.42), "curse": Color(0.34, 0.36, 0.42)}

var card_id: String = ""
var _mode: String = "mid"  # "hand" (compact), "mid" (grids), "big" (reward)

static func make(id: String, mode: String = "mid") -> CardView:
	var c := CardView.new()
	c.card_id = id
	c._mode = mode
	c._build()
	return c

func _frame(border: Color, width: int) -> StyleBoxFlat:
	var d: Dictionary = Data.cards[card_id]
	var sb := StyleBoxFlat.new()
	sb.bg_color = BODY_COL.get(d.type, Color(0.2, 0.2, 0.25))
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(12)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 5
	return sb

func set_selected(on: bool) -> void:
	var d: Dictionary = Data.cards[card_id]
	var col: Color = Color(1, 0.95, 0.4) if on else RARITY_COL.get(d.rarity, Color.GRAY)
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(st, _frame(col, 5 if on else 3))

func set_playable(ok: bool) -> void:
	disabled = not ok
	modulate = Color.WHITE if ok else Color(0.5, 0.5, 0.55)

func _build() -> void:
	var d: Dictionary = Data.cards[card_id]
	var big := _mode == "big"
	var hand := _mode == "hand"
	var fs_name := 26 if big else (16 if hand else 18)
	var fs_desc := 20 if big else (13 if hand else 15)
	var fs_type := 16 if big else 12
	var orb_size := 50 if big else (28 if hand else 34)
	set_selected(false)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		v.set("offset_" + side, (6 if side in ["left", "top"] else -6))
	v.add_theme_constant_override("separation", 3)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(v)
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_theme_constant_override("separation", 4)
	v.add_child(head)
	var orb := PanelContainer.new()
	orb.custom_minimum_size = Vector2(orb_size, orb_size)
	orb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var osb := StyleBoxFlat.new()
	osb.bg_color = Color(0.15, 0.35, 0.75)
	osb.border_color = Color(1, 0.88, 0.5)
	osb.set_border_width_all(3)
	osb.set_corner_radius_all(orb_size)
	orb.add_theme_stylebox_override("panel", osb)
	var cost := UI.label("X" if int(d.cost) < 0 else str(int(d.cost)), fs_name, true)
	cost.autowrap_mode = TextServer.AUTOWRAP_OFF
	cost.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.outline(cost, 4)
	orb.add_child(cost)
	head.add_child(orb)
	var ribbon := PanelContainer.new()
	ribbon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rsb := StyleBoxFlat.new()
	var tint: Color = BODY_COL.get(d.type, Color(0.2, 0.2, 0.25))
	rsb.bg_color = tint.lightened(0.18)
	rsb.border_color = RARITY_COL.get(d.rarity, Color.GRAY)
	rsb.set_border_width_all(2)
	rsb.set_corner_radius_all(6)
	rsb.content_margin_left = 4
	rsb.content_margin_right = 4
	ribbon.add_theme_stylebox_override("panel", rsb)
	var nm := UI.label(d.name, fs_name, true)
	nm.autowrap_mode = TextServer.AUTOWRAP_OFF
	nm.clip_text = true
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if d.get("upgraded", false):
		nm.add_theme_color_override("font_color", Color(0.5, 1, 0.55))
	ribbon.add_child(nm)
	head.add_child(ribbon)
	var art := TextureRect.new()
	art.texture = Art.card(card_id)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	art.size_flags_stretch_ratio = 1.3 if hand else 1.7
	art.custom_minimum_size.y = 40
	art.clip_contents = true
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var window := PanelContainer.new()
	window.size_flags_vertical = Control.SIZE_EXPAND_FILL
	window.size_flags_stretch_ratio = art.size_flags_stretch_ratio
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window.clip_contents = true
	var wsb := StyleBoxFlat.new()
	wsb.bg_color = WIN_COL.get(d.type, Color(0.3, 0.33, 0.4))
	wsb.border_color = RARITY_COL.get(d.rarity, Color.GRAY).darkened(0.1)
	wsb.set_border_width_all(3)
	wsb.set_corner_radius_all(8)
	wsb.set_content_margin_all(2)
	window.add_theme_stylebox_override("panel", wsb)
	art.size_flags_stretch_ratio = 1.0
	window.add_child(art)
	v.add_child(window)
	if not hand:
		var ty := UI.label(Data.TYPE_NAMES[d.type], fs_type, true)
		ty.add_theme_color_override("font_color", RARITY_COL.get(d.rarity, Color.GRAY))
		ty.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(ty)
	var ds := UI.label(Data.card_text(card_id), fs_desc, true)
	ds.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ds.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ds.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plate := PanelContainer.new()
	plate.size_flags_vertical = Control.SIZE_EXPAND_FILL
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.1, 0.09, 0.08, 0.82)
	psb.border_color = Color(0.5, 0.42, 0.28)
	psb.set_border_width_all(2)
	psb.set_corner_radius_all(6)
	psb.set_content_margin_all(3)
	plate.add_theme_stylebox_override("panel", psb)
	plate.add_child(ds)
	v.add_child(plate)
