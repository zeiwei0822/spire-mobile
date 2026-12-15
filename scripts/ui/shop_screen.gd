extends Control

var box: Control

func _ready() -> void:
	box = Control.new()
	box.set_anchors_preset(PRESET_FULL_RECT)
	add_child(box)
	_build()

func _build() -> void:
	for c in box.get_children():
		c.queue_free()
	var p := UI.page(box, "商店", "shop")
	p.add_child(UI.status_bar())
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	list.add_child(row)
	for i in Game.shop.cards.size():
		var s: Dictionary = Game.shop.cards[i]
		var cell := VBoxContainer.new()
		cell.size_flags_horizontal = SIZE_EXPAND_FILL
		var cv := CardView.make(s.id, "mid")
		cv.custom_minimum_size = Vector2(0, 270)
		cv.pressed.connect(_buy_card.bind(i))
		cv.set_playable(not s.sold and Game.gold >= int(s.price))
		cell.add_child(cv)
		var price := UI.chip("coin", "已售出" if s.sold else str(int(s.price)), 30, 24)
		price.alignment = BoxContainer.ALIGNMENT_CENTER
		cell.add_child(price)
		row.add_child(cell)
	var items := HBoxContainer.new()
	items.add_theme_constant_override("separation", 10)
	list.add_child(items)
	var r: Dictionary = Game.shop.relic
	if r.id != "":
		var rb := _item_button(r.id, Data.relics[r.id].name, Data.relics[r.id].desc, r, _buy_relic, UI.COL_GOLD)
		rb.size_flags_horizontal = SIZE_EXPAND_FILL
		items.add_child(rb)
	for i in Game.shop.potions.size():
		var s: Dictionary = Game.shop.potions[i]
		var ib := _item_button(s.id, Data.potions[s.id].name, Data.potion_text(s.id), s, _buy_potion.bind(i), UI.COL_POTION)
		ib.disabled = ib.disabled or Game.potions.size() >= Game.MAX_POTIONS
		ib.size_flags_horizontal = SIZE_EXPAND_FILL
		items.add_child(ib)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	p.add_child(foot)
	var rm := UI.button("移除一張牌（%d 金幣）%s" % [int(Game.shop.remove_price), "（已使用）" if Game.shop.remove_used else ""], _remove, 56)
	rm.disabled = Game.shop.remove_used or Game.gold < int(Game.shop.remove_price)
	rm.size_flags_horizontal = SIZE_EXPAND_FILL
	foot.add_child(rm)
	var leave := UI.button("離開商店", func():
		Game.advance()
		Game.go("map_screen"), 56, UI.COL_GOLD)
	leave.size_flags_horizontal = SIZE_EXPAND_FILL
	foot.add_child(leave)

func _item_button(icon_name: String, title: String, desc: String, s: Dictionary, cb: Callable, col: Color) -> Button:
	var b := UI.button("", cb, 92, col)
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 8
	row.offset_right = -8
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	b.add_child(row)
	row.add_child(UI.icon(icon_name, 64))
	var l := UI.label("%s\n%s" % [title, desc], 18, false)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(l)
	row.add_child(UI.chip("coin", "已售出" if s.sold else str(int(s.price)), 30, 22))
	b.disabled = s.sold or Game.gold < int(s.price)
	return b

func _buy_card(i: int) -> void:
	if Game.buy_card(i):
		Sfx.play("buy")
	_build()

func _buy_relic() -> void:
	if Game.buy_relic():
		Sfx.play("buy")
	_build()

func _buy_potion(i: int) -> void:
	if Game.buy_potion(i):
		Sfx.play("buy")
	_build()

func _remove() -> void:
	UI.card_picker(self, "選擇要移除的牌", Game.deck, func(id: String):
		if Game.buy_remove(id):
			Sfx.play("buy")
		_build())
