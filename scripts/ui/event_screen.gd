extends Control

var box: Control
var ev: Dictionary
var pending_pick := ""

func _ready() -> void:
	ev = Data.events[Game.event_id]
	box = Control.new()
	box.set_anchors_preset(PRESET_FULL_RECT)
	add_child(box)
	_show_options()

func _body(p: VBoxContainer, text: String, text_size: int) -> VBoxContainer:
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 40)
	p.add_child(body)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_child(left)
	var ic := UI.icon("node_event", 200)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	left.add_child(ic)
	var t := UI.label(text, text_size)
	UI.outline(t, 5)
	left.add_child(t)
	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 580
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_theme_constant_override("separation", 14)
	body.add_child(right)
	return right

func _show_options() -> void:
	var p := UI.page(box, ev.title, "event")
	p.add_child(UI.status_bar())
	var right := _body(p, ev.text, 28)
	for opt in ev.options:
		var b := UI.button(opt.label, _choose.bind(opt), 92, Color(0.3, 0.2, 0.45))
		b.disabled = int(opt.get("cost_gold", 0)) > Game.gold
		right.add_child(b)

func _choose(opt: Dictionary) -> void:
	var r := Game.apply_option(opt)
	pending_pick = r.pick
	_show_result(r.text)

func _show_result(text: String) -> void:
	for c in box.get_children():
		c.queue_free()
	var p := UI.page(box, ev.title, "event")
	p.add_child(UI.status_bar())
	var right := _body(p, text if text != "" else "你轉身離開。", 32)
	if pending_pick != "":
		var pool: Array[String] = Game.upgradable_cards() if pending_pick == "upgrade" else Game.deck
		var title := "選擇要升級的牌" if pending_pick == "upgrade" else "選擇要移除的牌"
		right.add_child(UI.button(title, func():
			UI.card_picker(self, title, pool, func(id: String):
				if pending_pick == "upgrade":
					Game.upgrade_card(id)
				else:
					Game.remove_card(id)
				pending_pick = ""
				_show_result("已完成。")), 92, UI.COL_GOLD))
	right.add_child(UI.button("繼續", func():
		Game.advance()
		Game.go("map_screen"), 92))
