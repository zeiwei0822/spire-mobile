extends Control
## Portrait battle screen. Tap a card (or potion), then tap an enemy (auto-targets if only one alive).

var battle: Battle
var selected := -1         # selected hand index
var selected_potion := -1  # selected potion slot
var prev: Dictionary = {}  # "e0"/"p" -> [hp, block], to spot changes for effects

var top_box: HBoxContainer
var relic_box: HBoxContainer
var info_label: Label
var enemy_row: HBoxContainer
var enemy_sprites: Array[Control] = []
var player_art: TextureRect
var player_stats: VBoxContainer
var energy_label: Label
var pile_label: Label
var potion_row: HBoxContainer
var hand_row: HBoxContainer
var log_label: Label
var end_btn: Button
var banner: Label
var next_btn: Button
var fx_layer: Control
var pile_btns: Dictionary = {}
# drag-to-play state
var drag_i := -1
var drag_start := Vector2.ZERO
var drag_active := false
var drag_ghost: Control = null
var suppress_press := false
var _drag_origin := Vector2(-1, -1)

signal idle
var busy := false                 # an animation is running: ignore input
var instant := DisplayServer.get_name() == "headless"   # skip animations (tests)
var anim_turn := -1               # last turn whose draw animation was played
var pending_finish := -1          # -1 none, 0 lost, 1 won (waiting for animation)

func _ready() -> void:
	_build_layout()
	battle = Game.build_battle()
	battle.state_changed.connect(refresh)
	battle.log.connect(func(t: String): log_label.text = t)
	battle.finished.connect(_on_finished)
	refresh()
	_vignette()
	_tutorial()

## Dark edges to focus the eye on the fighters (drawn above the backdrop, below the UI).
func _vignette() -> void:
	var v := ColorRect.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/vignette.gdshader")
	v.material = m
	add_child(v)
	move_child(v, 1)
	var gr := ColorRect.new()
	gr.set_anchors_preset(Control.PRESET_FULL_RECT)
	gr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gm := ShaderMaterial.new()
	gm.shader = load("res://assets/shaders/grain.gdshader")
	gr.material = gm
	add_child(gr)

## First fight ever: a dismissable hint card (stored in meta so it only shows once).
func _tutorial() -> void:
	if instant or not Game.persist:
		return
	var m := Game.load_meta()
	if bool(m.get("tutorial_done", false)):
		return
	var panel := PanelContainer.new()
	panel.position = Vector2(340, 110)
	panel.custom_minimum_size = Vector2(600, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.06, 0.12, 0.93)
	sb.border_color = Color(1, 0.85, 0.3)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(14)
	sb.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	panel.add_child(v)
	v.add_child(UI.label("玩法提示", 28))
	var t := UI.label("・點選手牌再點敵人，或直接把牌拖到敵人身上\n・藍色數字是能量，打牌要花能量\n・敵人頭上的圖示是它下回合的行動\n・準備好了就按「結束回合」", 22, false)
	v.add_child(t)
	v.add_child(UI.button("知道了", func():
		m.tutorial_done = true
		Game.save_meta(m)
		panel.queue_free(), 56, UI.COL_GOLD))
	add_child(panel)

func _bg_name() -> String:
	match Game.current.get("type", "battle"):
		"elite":
			return "elite"
		"boss":
			return "boss"
	return "battle"

## Place a control by pixel rect on the 1280x720 design canvas, scaling with the window via anchors.
func _place(c: Control, x0: float, y0: float, x1: float, y1: float) -> void:
	c.anchor_left = x0 / 1280.0
	c.anchor_top = y0 / 720.0
	c.anchor_right = x1 / 1280.0
	c.anchor_bottom = y1 / 720.0
	c.offset_left = 0
	c.offset_top = 0
	c.offset_right = 0
	c.offset_bottom = 0

func _panel_style(col: Color, border: Color, radius: int = 10, bw: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(6)
	return sb

func _pile_button(k: String, text_col: Color) -> Button:
	var pb := Button.new()
	pb.add_theme_font_size_override("font_size", 18)
	pb.icon = Art.icon("deck")
	pb.expand_icon = true
	pb.add_theme_constant_override("icon_max_width", 34)
	pb.add_theme_color_override("font_color", text_col)
	UI.style(pb, Color(0.1, 0.11, 0.16, 0.85))
	pb.pressed.connect(_show_pile.bind(k))
	pile_btns[k] = pb
	add_child(pb)
	return pb

func _build_layout() -> void:
	add_child(SceneBg.make(Game.act(), _bg_name()))

	# --- top bar: hp / gold / floor / potions, relics underneath (like the original) ---
	var bar := PanelContainer.new()
	var bsb := _panel_style(Color(0.03, 0.04, 0.06, 0.78), Color(0.75, 0.62, 0.35, 0.8), 0, 0)
	bsb.border_width_bottom = 2
	bsb.content_margin_left = 16
	bsb.content_margin_right = 16
	bar.add_theme_stylebox_override("panel", bsb)
	_place(bar, 0, 0, 1280, 50)
	add_child(bar)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 18)
	bar.add_child(top)
	top_box = HBoxContainer.new()
	top_box.add_theme_constant_override("separation", 22)
	top.add_child(top_box)
	potion_row = HBoxContainer.new()
	potion_row.add_theme_constant_override("separation", 4)
	top.add_child(potion_row)
	info_label = UI.label("", 17, false)
	info_label.size_flags_horizontal = SIZE_EXPAND_FILL
	info_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	info_label.clip_text = true
	UI.outline(info_label, 4)
	top.add_child(info_label)
	relic_box = HBoxContainer.new()
	relic_box.add_theme_constant_override("separation", 2)
	_place(relic_box, 12, 54, 900, 92)
	add_child(relic_box)
	for r in Game.relics:
		var b := Button.new()
		b.icon = Art.icon(r)
		b.expand_icon = true
		b.flat = true
		b.custom_minimum_size = Vector2(38, 38)
		b.pressed.connect(func(): info_label.text = "%s：%s" % [Data.relics[r].name, Data.relics[r].desc])
		relic_box.add_child(b)
	for h in Game.hextechs:
		relic_box.add_child(UI.hex_badge(h, 36, func(): info_label.text = "海克斯・%s：%s" % [Data.hextech.player[h].name, Data.hextech.player[h].desc]))
	if not Game.enemy_hex.is_empty():
		var sep := UI.label("  敵：", 16, false)
		sep.autowrap_mode = TextServer.AUTOWRAP_OFF
		UI.outline(sep, 4)
		sep.add_theme_color_override("font_color", Color(1, 0.6, 0.55))
		relic_box.add_child(sep)
		for h in Game.enemy_hex:
			relic_box.add_child(UI.hex_badge(h, 36, func(): info_label.text = "敵方海克斯・%s：%s" % [Data.hextech.enemy[h].name, Data.hextech.enemy[h].desc]))

	# --- the fighters stand on the ground line ---
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 2)
	_place(left, 130, 150, 390, 478)
	add_child(left)
	player_art = TextureRect.new()
	player_art.texture = Art.enemy("player")
	player_art.material = Art.lit()
	player_art.size_flags_vertical = SIZE_EXPAND_FILL
	player_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	player_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	left.add_child(player_art)
	if not instant:
		_idle(player_art, 0.012)
	player_stats = VBoxContainer.new()
	player_stats.add_theme_constant_override("separation", 2)
	player_stats.custom_minimum_size = Vector2(0, 50)
	left.add_child(player_stats)
	enemy_row = HBoxContainer.new()
	enemy_row.alignment = BoxContainer.ALIGNMENT_CENTER
	enemy_row.add_theme_constant_override("separation", 6)
	_place(enemy_row, 440, 108, 1270, 478)
	add_child(enemy_row)

	log_label = UI.label("", 18)
	log_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UI.outline(log_label, 4)
	_place(log_label, 300, 480, 980, 506)
	add_child(log_label)

	# --- bottom-left: energy orb + draw pile ---
	var orb := PanelContainer.new()
	var osb := _panel_style(Color(0.85, 0.42, 0.12), Color(1, 0.86, 0.5), 80, 4)
	osb.shadow_color = Color(1.0, 0.55, 0.2, 0.55)
	osb.shadow_size = 16
	orb.add_theme_stylebox_override("panel", osb)
	_place(orb, 34, 528, 144, 638)
	add_child(orb)
	energy_label = UI.label("", 38)
	energy_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	energy_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UI.outline(energy_label, 7)
	orb.add_child(energy_label)
	_place(_pile_button("draw", Color(0.85, 0.9, 1)), 22, 654, 156, 708)

	# --- bottom-right: end turn + discard; exhaust tucked under the top bar ---
	pile_label = UI.label("", 17, false)
	pile_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.outline(pile_label, 4)
	_place(pile_label, 1110, 506, 1262, 530)
	add_child(pile_label)
	end_btn = UI.button("結束回合", _on_end_turn, 64, UI.COL_GOLD)
	end_btn.add_theme_font_size_override("font_size", 24)
	_place(end_btn, 1110, 536, 1262, 604)
	add_child(end_btn)
	_place(_pile_button("discard", Color(1, 0.85, 0.8)), 1124, 654, 1262, 708)
	_place(_pile_button("exhaust", Color(0.85, 0.8, 1)), 1150, 56, 1272, 92)

	# --- hand: fanned, centered, partly below the screen edge ---
	hand_row = HBoxContainer.new()
	hand_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_place(hand_row, 180, 528, 1100, 736)
	add_child(hand_row)

	fx_layer = Control.new()
	fx_layer.set_anchors_preset(PRESET_FULL_RECT)
	fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fx_layer)

	banner = UI.heading("", 84)
	banner.set_anchors_preset(PRESET_CENTER)
	banner.grow_horizontal = GROW_DIRECTION_BOTH
	banner.visible = false
	add_child(banner)
	next_btn = UI.button("繼續", _continue, 80, UI.COL_GOLD)
	next_btn.set_anchors_preset(PRESET_CENTER)
	next_btn.offset_top = 70
	next_btn.offset_bottom = 150
	next_btn.offset_left = -110
	next_btn.offset_right = 110
	next_btn.visible = false
	add_child(next_btn)

func _status_row(c: Combatant, size: int = 30) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 8)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in c.statuses:
		h.add_child(UI.chip("status_%s" % k, str(c.statuses[k]), size, 20))
	return h

func _intent_box(i: int) -> HBoxContainer:
	var m := battle.current_move(i)
	var e := battle.enemies[i]
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 8)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if m.has("damage"):
		var hits := int(m.get("hits", 1))
		var n := e.calc_damage(int(m.damage), battle.player)
		h.add_child(UI.chip("intent_attack", "%d%s" % [n, "×%d" % hits if hits > 1 else ""], 38, 28))
	if m.has("block"):
		h.add_child(UI.chip("intent_block", str(int(m.block)), 34, 24))
	if m.has("apply"):
		h.add_child(UI.icon("intent_buff", 36))
	if m.has("apply_player") or m.has("add_card"):
		h.add_child(UI.icon("intent_debuff", 36))
	return h

func _target_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 0.9, 0.3, 0.18)
	sb.border_color = Color(1, 0.9, 0.3, 0.9)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(14)
	return sb

func _enemy_unit(i: int) -> Control:
	var e := battle.enemies[i]
	var targeting := selected >= 0 or selected_potion >= 0
	if e.is_dead():
		var ghost := TextureRect.new()
		ghost.texture = Art.enemy(battle.enemy_ids[i])
		ghost.custom_minimum_size.x = minf(300.0, 800.0 / maxf(battle.enemies.size(), 1))
		ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ghost.modulate = Color(1, 1, 1, 0.12)
		if not instant and int(prev.get("e%d" % i, [0, 0])[0]) > 0:
			ghost.modulate = Color(2.5, 2.5, 2.5, 1.0)
			ghost.pivot_offset = Vector2(60, 140)
			var dt := ghost.create_tween().set_parallel(true)
			dt.tween_property(ghost, "modulate", Color(1, 0.35, 0.35, 0.12), 0.7)
			dt.tween_property(ghost, "scale", Vector2(1.12, 0.55), 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			dt.chain().tween_property(ghost, "scale", Vector2.ONE, 0.01)
		enemy_sprites.append(ghost)
		return ghost
	var b := Button.new()
	b.custom_minimum_size.x = minf(300.0, 800.0 / maxf(battle.enemies.size(), 1))
	b.size_flags_vertical = SIZE_EXPAND_FILL
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, _target_style() if targeting and st != "focus" else empty)
	b.pressed.connect(_on_enemy.bind(i))
	var v := VBoxContainer.new()
	v.set_anchors_preset(PRESET_FULL_RECT)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 2)
	b.add_child(v)
	v.add_child(_intent_box(i))
	var spr := TextureRect.new()
	spr.texture = Art.enemy(battle.enemy_ids[i])
	spr.material = Art.lit()
	spr.size_flags_vertical = SIZE_EXPAND_FILL
	spr.custom_minimum_size.y = 80
	spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	spr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(spr)
	if not instant:
		_idle(spr)
	enemy_sprites.append(spr)
	var nm := UI.label(e.name, 17)
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.outline(nm, 5)
	v.add_child(nm)
	if e.block > 0:
		var bc := UI.chip("intent_block", str(e.block), 26, 20)
		bc.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(bc)
	var hb := UI.hp_bar(e.hp, e.max_hp, Color(0.8, 0.16, 0.16), 18)
	hb.custom_minimum_size.x = 170
	hb.size_flags_horizontal = SIZE_SHRINK_CENTER
	v.add_child(hb)
	v.add_child(_status_row(e, 26))
	return b

func _player_stats(hp: int, block: int) -> void:
	for c in player_stats.get_children():
		player_stats.remove_child(c)
		c.queue_free()
	var p := battle.player
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 4)
	if block > 0:
		row.add_child(UI.chip("intent_block", str(block), 30, 20))
	var hb := UI.hp_bar(hp, p.max_hp, Color(0.8, 0.16, 0.16) if block == 0 else Color(0.3, 0.55, 0.9), 18)
	hb.custom_minimum_size.x = 190
	row.add_child(hb)
	player_stats.add_child(row)
	player_stats.add_child(_status_row(p, 28))

func refresh() -> void:
	for c in top_box.get_children():
		c.queue_free()
	top_box.add_child(UI.chip("heart", "%d/%d" % [battle.player.hp, battle.player.max_hp], 30, 22))
	top_box.add_child(UI.chip("coin", str(Game.gold), 30, 22))
	top_box.add_child(UI.chip("node_boss", Game.floor_text(), 30, 22))
	for c in enemy_row.get_children():
		enemy_row.remove_child(c)
		c.queue_free()
	enemy_sprites.clear()
	for i in battle.enemies.size():
		enemy_row.add_child(_enemy_unit(i))
	var p := battle.player
	_player_stats(p.hp, p.block)
	energy_label.text = "%d/%d" % [battle.energy, Battle.MAX_ENERGY]
	pile_btns.draw.icon = Art.icon("deck")
	pile_label.text = "第 %d 回合" % battle.turn
	pile_btns.draw.text = "抽牌 %d" % battle.draw_pile.size()
	pile_btns.discard.text = "棄牌 %d" % battle.discard_pile.size()
	pile_btns.exhaust.text = "消耗 %d" % battle.exhaust_pile.size()
	for c in potion_row.get_children():
		c.queue_free()
	for i in battle.potions.size():
		var pid := battle.potions[i]
		var pb := Button.new()
		pb.icon = Art.icon(pid)
		pb.expand_icon = true
		pb.custom_minimum_size = Vector2(42, 42)
		pb.flat = true
		pb.tooltip_text = Data.potions[pid].name
		if i == selected_potion:
			pb.modulate = Color(1.6, 1.5, 0.6)
			info_label.text = "%s：%s" % [Data.potions[pid].name, Data.potions[pid].get("desc", "")]
		pb.pressed.connect(_on_potion.bind(i))
		potion_row.add_child(pb)
	for c in hand_row.get_children():
		hand_row.remove_child(c)
		c.queue_free()
	var nh := battle.hand.size()
	var room := 920.0
	hand_row.add_theme_constant_override("separation", int(minf(-12.0, (room - nh * CARD_W) / maxf(nh - 1, 1))))
	for i in battle.hand.size():
		var cv := CardView.make(battle.hand[i], "hand")
		var holder := Control.new()
		holder.custom_minimum_size.x = CARD_W
		holder.size_flags_vertical = SIZE_EXPAND_FILL
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.set_anchors_preset(Control.PRESET_FULL_RECT)
		cv.set_selected(i == selected)
		cv.set_playable(battle.can_play(i))
		cv.pressed.connect(_on_card_pressed.bind(i))
		cv.gui_input.connect(_card_input.bind(i, cv))
		if not instant:
			cv.mouse_entered.connect(_hover_card.bind(cv, true))
			cv.mouse_exited.connect(_hover_card.bind(cv, false))
		holder.add_child(cv)
		hand_row.add_child(holder)
		_fan(cv, i, battle.hand.size())
	_effects()
	if battle.turn != anim_turn:
		anim_turn = battle.turn
		if not instant:
			_draw_anim()

## Floating numbers + sounds + shake + sprite flash, by comparing hp/block with the previous refresh.
func _effects() -> void:
	var hit := false
	var guard := false
	var n := battle.enemies.size()
	for i in n:
		var e := battle.enemies[i]
		var pos := enemy_row.global_position + Vector2((i + 0.5) * enemy_row.size.x / n, enemy_row.size.y * 0.35)
		var r := _diff("e%d" % i, e, pos)
		if r[0] and i < enemy_sprites.size():
			_flash(enemy_sprites[i])
			if not instant and is_instance_valid(enemy_sprites[i]):
				_recoil(enemy_sprites[i])
		hit = hit or r[0]
		guard = guard or r[1]
	var pr := _diff("p", battle.player, player_art.global_position + Vector2(100, 40))
	if pr[0]:
		_shake()
		_flash(player_art)
	hit = hit or pr[0]
	guard = guard or pr[1]
	if hit:
		Sfx.play("hit")
	elif guard:
		Sfx.play("block")

func _flash(node: Control) -> void:
	node.modulate = Color(1.0, 0.3, 0.3)
	node.create_tween().tween_property(node, "modulate", Color.WHITE, 0.35)

func _diff(key: String, c: Combatant, pos: Vector2) -> Array:
	var lost := false
	var gained_block := false
	if prev.has(key):
		var dh := c.hp - int(prev[key][0])
		var db := c.block - int(prev[key][1])
		if dh < 0:
			_float_text("%d" % dh, Color(1, 0.3, 0.3), pos)
			lost = true
		elif dh > 0:
			_float_text("+%d" % dh, Color(0.4, 1, 0.5), pos)
			Sfx.play("heal")
		if db > 0:
			_float_text("格擋 +%d" % db, Color(0.5, 0.75, 1), pos + Vector2(0, 34))
			gained_block = true
	prev[key] = [c.hp, c.block]
	return [lost, gained_block]

func _float_text(text: String, col: Color, pos: Vector2) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 44)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 8)
	l.position = pos - fx_layer.global_position
	fx_layer.add_child(l)
	var t := create_tween().set_parallel(true)
	t.tween_property(l, "position:y", l.position.y - 80, 0.85)
	t.tween_property(l, "modulate:a", 0.0, 0.85)
	t.chain().tween_callback(l.queue_free)

func _shake() -> void:
	var t := create_tween()
	for dx in [10, -10, 6, -4, 0]:
		t.tween_property(self, "position:x", float(dx), 0.04)

func _show_pile(kind: String) -> void:
	if busy:
		return
	var src: Array[String] = {"draw": battle.draw_pile, "discard": battle.discard_pile, "exhaust": battle.exhaust_pile}[kind]
	var title: String = {"draw": "抽牌堆（順序已隱藏）", "discard": "棄牌堆", "exhaust": "消耗堆"}[kind]
	UI.card_picker(self, title, src.duplicate())

## Gentle breathing/sway so characters are not static.
func _idle(node: Control, amp: float = 0.02) -> void:
	node.pivot_offset = Vector2(node.size.x / 2.0, node.size.y)
	node.resized.connect(func(): node.pivot_offset = Vector2(node.size.x / 2.0, node.size.y))
	var t := node.create_tween().set_loops()
	t.tween_interval(randf() * 0.8)
	t.tween_property(node, "rotation", amp, 1.1).set_trans(Tween.TRANS_SINE)
	t.tween_property(node, "rotation", -amp, 1.1).set_trans(Tween.TRANS_SINE)

func _on_end_turn() -> void:
	if busy:
		return
	selected = -1
	selected_potion = -1
	if instant or battle.over:
		battle.end_player_turn()
		return
	busy = true
	await _discard_anim()
	var p0 := [battle.player.hp, battle.player.block]
	prev["p"] = p0
	# resolve the logic now, but replay the enemy actions one by one before showing the result
	var snap_ehp: Array = []
	for e in battle.enemies:
		snap_ehp.append([e.hp, e.block])
	battle.state_changed.disconnect(refresh)
	battle.end_player_turn()
	battle.state_changed.connect(refresh)
	await _replay_enemies(p0)
	for k in battle.enemies.size():
		prev["e%d" % k] = snap_ehp[k]
	prev["p"] = [battle.player.hp, p0[1]]
	refresh()
	busy = false
	_after_idle()

func _after_idle() -> void:
	idle.emit()
	if pending_finish >= 0:
		var w := pending_finish == 1
		pending_finish = -1
		_show_result(w)

func _on_card_pressed(i: int) -> void:
	if suppress_press:
		return
	_on_card(i)

func _card_input(ev: InputEvent, i: int, cv: Control) -> void:
	if busy or instant:
		return
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			drag_i = i
			drag_start = cv.get_global_transform() * ev.position
			drag_active = false
			_start_hold(i)
		else:
			_hide_preview()
			if drag_active:
				_end_drag(cv, cv.get_global_transform() * ev.position)
			drag_i = -1
	elif ev is InputEventMouseMotion and drag_i == i and (ev.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		var m: Vector2 = cv.get_global_transform() * ev.position
		if not drag_active and m.distance_to(drag_start) > 22.0:
			_hold_token += 1
			_hide_preview()
		if not drag_active and m.distance_to(drag_start) > 22.0 and battle.can_play(i):
			drag_active = true
			selected = -1
			drag_ghost = _ghost_of(cv, battle.hand[i])
			drag_ghost.scale = Vector2(1.1, 1.1)
			cv.modulate.a = 0.25
		if drag_active and is_instance_valid(drag_ghost):
			drag_ghost.position = m - fx_layer.global_position - drag_ghost.size / 2.0
			_drag_hover(m)

var _hold_token := 0
var _preview: Control = null

const KEYWORDS := {
	"vulnerable": "易傷：承受的攻擊傷害增加 50%。",
	"weak": "虛弱：造成的攻擊傷害減少 25%。",
	"frail": "脆弱：獲得的格擋減少 25%。",
	"strength": "力量：每層使攻擊傷害 +1。",
	"dexterity": "敏捷：每層使獲得的格擋 +1。",
	"poison": "中毒：回合開始時失去等同層數的生命，之後層數 -1。",
	"thorns": "荊棘：被攻擊時對攻擊者造成傷害。",
	"artifact": "人工製品：抵銷下一個負面效果。",
	"metallicize": "金屬化：回合結束時獲得格擋。",
	"ritual": "儀式：回合結束時獲得力量。",
}

const CARD_W := 150.0

## Tilt cards around their bottom edge so the hand fans out like held cards.
func _fan(cv: Control, i: int, n: int) -> void:
	var k := float(i) - (n - 1) / 2.0
	var apply := func():
		cv.pivot_offset = Vector2(cv.size.x / 2.0, cv.size.y * 2.4)
		cv.rotation = deg_to_rad(k * minf(3.0, 14.0 / maxf(n - 1, 1)))
	apply.call()
	cv.resized.connect(apply)

func _hover_card(cv: Control, on: bool) -> void:
	if not is_instance_valid(cv) or busy or drag_active:
		return
	var idx := cv.get_parent().get_index()
	var n := hand_row.get_child_count()
	var k := float(idx) - (n - 1) / 2.0
	cv.z_index = 20 if on else 0
	var t := cv.create_tween().set_parallel(true)
	if on:
		cv.pivot_offset = Vector2(cv.size.x / 2.0, cv.size.y)
		t.tween_property(cv, "rotation", 0.0, 0.1)
		t.tween_property(cv, "scale", Vector2(1.25, 1.25), 0.1)
		t.tween_property(cv, "position:y", -46.0, 0.1)
	else:
		t.tween_property(cv, "scale", Vector2.ONE, 0.1)
		t.tween_property(cv, "position:y", 0.0, 0.1)
		t.tween_property(cv, "rotation", deg_to_rad(k * minf(3.0, 14.0 / maxf(n - 1, 1))), 0.1)
		t.chain().tween_callback(func(): if is_instance_valid(cv): cv.pivot_offset = Vector2(cv.size.x / 2.0, cv.size.y * 2.4))

func _start_hold(i: int) -> void:
	_hold_token += 1
	var tok := _hold_token
	await get_tree().create_timer(0.4).timeout
	if tok != _hold_token or drag_i != i or drag_active or i >= battle.hand.size():
		return
	_show_preview(battle.hand[i])

func _show_preview(id: String) -> void:
	_hide_preview()
	var d: Dictionary = Data.cards[id]
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.set_anchors_preset(PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(dim)
	var big := CardView.make(id, "big")
	big.mouse_filter = Control.MOUSE_FILTER_IGNORE
	big.custom_minimum_size = Vector2(260, 360)
	big.size = Vector2(260, 360)
	big.position = Vector2(size.x / 2.0 - 300, size.y / 2.0 - 190)
	root.add_child(big)
	var tips: Array[String] = []
	for fx in d.effects:
		if fx.has("status") and KEYWORDS.has(fx.status) and not KEYWORDS[fx.status] in tips:
			tips.append(KEYWORDS[fx.status])
	if d.get("exhaust", false):
		tips.append("消耗：打出後移出本場戰鬥。")
	if d.get("ethereal", false):
		tips.append("虛無：回合結束時若仍在手牌，則被消耗。")
	if d.get("retain", false):
		tips.append("保留：回合結束時不會被棄掉。")
	if tips.is_empty():
		tips.append("%s牌：%s" % [Data.TYPE_NAMES.get(d.type, ""), Data.effects_text(d.effects, d.target)])
	var pn := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.1, 0.16, 0.95)
	sb.border_color = Color(0.9, 0.8, 0.4)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(14)
	pn.add_theme_stylebox_override("panel", sb)
	pn.position = Vector2(size.x / 2.0 + 000, size.y / 2.0 - 120)
	pn.custom_minimum_size.x = 320
	var lb := UI.label("\n\n".join(tips), 20)
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lb.custom_minimum_size.x = 300
	pn.add_child(lb)
	root.add_child(pn)
	add_child(root)
	_preview = root

func _hide_preview() -> void:
	if is_instance_valid(_preview):
		_preview.queue_free()
	_preview = null

func _enemy_at(m: Vector2) -> int:
	for k in enemy_row.get_child_count():
		var c := enemy_row.get_child(k) as Control
		if c is Button and Rect2(c.global_position, c.size).has_point(m):
			return k
	return -1

func _drag_hover(m: Vector2) -> void:
	var tgt := _enemy_at(m) if Data.cards[battle.hand[drag_i]].target == "enemy" else -1
	for k in enemy_sprites.size():
		if is_instance_valid(enemy_sprites[k]):
			enemy_sprites[k].modulate = Color(1.4, 1.3, 0.6) if k == tgt else Color.WHITE

func _end_drag(cv: Control, m: Vector2) -> void:
	var i := drag_i
	drag_active = false
	suppress_press = true
	(func(): suppress_press = false).call_deferred()
	var id := battle.hand[i]
	var d: Dictionary = Data.cards[id]
	var ok := false
	var tgt := -1
	if d.target == "enemy":
		tgt = _enemy_at(m)
		ok = tgt >= 0 and not battle.enemies[tgt].is_dead()
	else:
		ok = m.y < hand_row.global_position.y - 10.0
	for s in enemy_sprites:
		if is_instance_valid(s):
			s.modulate = Color.WHITE
	if is_instance_valid(drag_ghost):
		_drag_origin = drag_ghost.position
		drag_ghost.queue_free()
	if ok:
		_play(i, tgt)
	else:
		_drag_origin = Vector2(-1, -1)
		cv.modulate.a = 1.0

func _on_card(i: int) -> void:
	if busy:
		return
	selected_potion = -1
	var d: Dictionary = Data.cards[battle.hand[i]]
	if d.target != "enemy":
		selected = -1
		_play(i, -1)
		return
	var alive := _alive()
	if alive.size() == 1:
		selected = -1
		_play(i, alive[0])
	else:
		selected = -1 if selected == i else i
		refresh()

func _on_potion(slot: int) -> void:
	if busy:
		return
	selected = -1
	var def: Dictionary = Data.potions[battle.potions[slot]]
	if def.target != "enemy":
		selected_potion = -1
		if battle.use_potion(slot) and not instant:
			_ring(_player_center(), Color(0.4, 1, 0.6))
		return
	var alive := _alive()
	if alive.size() == 1:
		selected_potion = -1
		battle.use_potion(slot, alive[0])
	else:
		selected_potion = -1 if selected_potion == slot else slot
		refresh()

func _alive() -> Array[int]:
	var alive: Array[int] = []
	for k in battle.enemies.size():
		if not battle.enemies[k].is_dead():
			alive.append(k)
	return alive

func _on_enemy(i: int) -> void:
	if busy:
		return
	if selected >= 0:
		var idx := selected
		selected = -1
		_play(idx, i)
	elif selected_potion >= 0:
		var slot := selected_potion
		selected_potion = -1
		var sp := _enemy_center(i)
		battle.use_potion(slot, i)
		if not instant:
			_slash(sp)

# ---------- animations ----------

func _player_center() -> Vector2:
	return player_art.global_position + player_art.size / 2.0

func _enemy_center(i: int) -> Vector2:
	if i < enemy_sprites.size() and is_instance_valid(enemy_sprites[i]):
		var s := enemy_sprites[i]
		return s.global_position + s.size / 2.0
	return enemy_row.global_position + enemy_row.size / 2.0

func _wait(t: float) -> void:
	if is_inside_tree():
		await get_tree().create_timer(t).timeout

func _ghost_of(src: Control, id: String) -> CardView:
	var g := CardView.make(id, "hand")
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.size = src.size
	g.custom_minimum_size = src.size
	g.pivot_offset = src.size / 2.0
	g.position = src.global_position - fx_layer.global_position
	fx_layer.add_child(g)
	return g

## Play a card: lift it out of the hand, fly it to its target, resolve it, then the hit effects.
func _play(idx: int, target: int) -> void:
	if instant or not battle.can_play(idx):
		if battle.play_card(idx, target):
			Sfx.play("card")
			_check_pick()
		return
	busy = true
	var id := battle.hand[idx]
	var d: Dictionary = Data.cards[id]
	var src := hand_row.get_child(idx) as Control
	var g := _ghost_of(src, id)
	if _drag_origin.x >= 0.0:
		g.position = _drag_origin
		_drag_origin = Vector2(-1, -1)
	src.modulate.a = 0.0
	var dest: Vector2
	match d.target:
		"enemy":
			dest = _enemy_center(target)
		"all_enemies":
			dest = enemy_row.global_position + enemy_row.size / 2.0
		_:
			dest = _player_center()
	dest -= fx_layer.global_position + src.size / 2.0
	Sfx.play("card")
	var t := create_tween().set_parallel(true)
	t.tween_property(g, "position", g.position + Vector2(0, -50), 0.1).set_ease(Tween.EASE_OUT)
	t.chain().tween_property(g, "position", dest, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(g, "scale", Vector2(0.6, 0.6), 0.2)
	await t.finished
	g.queue_free()
	var attack: bool = d.type == "attack"
	var ids: Array[int] = []
	if d.target == "enemy":
		ids.append(target)
	elif d.target == "all_enemies":
		ids = _alive()
	var spots: Array[Vector2] = []
	for k in ids:
		spots.append(_enemy_center(k))
	# resolve (this refreshes the UI and spawns the damage numbers)
	battle.play_card(idx, target)
	if attack:
		_lunge(player_art, 70.0, 1.0)
		for sp in spots:
			_slash(sp)
	elif d.type == "power":
		_ring(_player_center(), Color(1, 0.85, 0.3))
	else:
		_ring(_player_center(), Color(0.45, 0.75, 1))
		if d.target == "all_enemies" or d.target == "enemy":
			for sp in spots:
				_slash(sp)
	await _wait(0.22 if attack else 0.15)
	busy = false
	_check_pick()
	_after_idle()

## A card asked the player to choose another card (headbutt, warcry, burning pact...).
func _check_pick() -> void:
	if battle.pending_pick.is_empty() or instant:
		return
	var from_discard: bool = battle.pending_pick.from == "discard"
	var title := "選擇一張牌：%s" % ("放到抽牌堆頂" if battle.pending_pick.to == "draw_top" else "消耗")
	busy = true
	UI.card_picker(self, title, battle.pick_options(), func(id: String):
		var src: Array[String] = battle.discard_pile if from_discard else battle.hand
		battle.resolve_pick(src.find(id))
		busy = false
		refresh()
		_after_idle())

## Move a node out and back (works on container children because we use position offsets).
func _lunge(node: Control, dist: float, dir: float) -> void:
	if not is_instance_valid(node):
		return
	var x0 := node.position.x
	var t := node.create_tween()
	t.tween_property(node, "position:x", x0 + dist * dir, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(node, "position:x", x0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

## Hit reaction: knocked back, squashed, then springs back.
func _recoil(node: Control) -> void:
	if not is_instance_valid(node):
		return
	var x0 := node.position.x
	var t := node.create_tween()
	t.tween_property(node, "position:x", x0 + 26.0, 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(node, "scale", Vector2(0.88, 1.1), 0.06)
	t.tween_property(node, "position:x", x0, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(node, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

## Wind-up before an enemy attack: crouch, then the caller lunges.
func _windup(node: Control) -> void:
	if not is_instance_valid(node):
		return
	var t := node.create_tween()
	t.tween_property(node, "scale", Vector2(1.1, 0.82), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(node, "scale", Vector2(0.94, 1.08), 0.06)
	t.tween_property(node, "scale", Vector2.ONE, 0.08)

func _slash(pos: Vector2) -> void:
	for k in 2:
		var bar := ColorRect.new()
		bar.color = Color(1, 0.97, 0.85)
		bar.size = Vector2(170, 9)
		bar.pivot_offset = bar.size / 2.0
		bar.rotation = deg_to_rad(-38 + k * 76)
		bar.position = pos - fx_layer.global_position - bar.size / 2.0
		bar.scale = Vector2(0.1, 1.0)
		bar.modulate.a = 0.0
		fx_layer.add_child(bar)
		var t := create_tween()
		t.tween_interval(k * 0.07)
		t.tween_property(bar, "modulate:a", 1.0, 0.02)
		t.parallel().tween_property(bar, "scale", Vector2(1.0, 1.0), 0.09)
		t.tween_property(bar, "modulate:a", 0.0, 0.16)
		t.tween_callback(bar.queue_free)

func _ring(pos: Vector2, col: Color) -> void:
	var r := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(col, 0.18)
	sb.border_color = col
	sb.set_border_width_all(6)
	sb.set_corner_radius_all(200)
	r.add_theme_stylebox_override("panel", sb)
	r.size = Vector2(120, 120)
	r.pivot_offset = r.size / 2.0
	r.position = pos - fx_layer.global_position - r.size / 2.0
	r.scale = Vector2(0.5, 0.5)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.add_child(r)
	var t := create_tween().set_parallel(true)
	t.tween_property(r, "scale", Vector2(1.9, 1.9), 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(r, "modulate:a", 0.0, 0.4)
	t.chain().tween_callback(r.queue_free)

## New hand: cards deal in from the draw pile (bottom-left) one after another.
func _draw_anim() -> void:
	var n := hand_row.get_child_count()
	for k in n:
		var c := hand_row.get_child(k) as Control
		c.pivot_offset = c.size / 2.0
		c.modulate.a = 0.0
		c.scale = Vector2(0.5, 0.5)
		var t := c.create_tween()
		t.tween_interval(0.07 * k)
		t.tween_property(c, "modulate:a", 1.0, 0.12)
		t.parallel().tween_property(c, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## End of turn: the remaining hand sweeps to the discard pile (bottom-right).
func _discard_anim() -> void:
	var db: Control = pile_btns.discard
	var dest := db.global_position + db.size / 2.0 - fx_layer.global_position
	var n := hand_row.get_child_count()
	for k in n:
		var c := hand_row.get_child(k) as Control
		if Data.cards[battle.hand[k]].get("retain", false):
			continue
		var g := _ghost_of(c, battle.hand[k])
		c.modulate.a = 0.0
		var t := create_tween().set_parallel(true)
		t.tween_interval(0.03 * k)
		t.chain().tween_property(g, "position", dest - g.size / 2.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(g, "scale", Vector2(0.3, 0.3), 0.28)
		t.parallel().tween_property(g, "modulate:a", 0.0, 0.28)
		t.chain().tween_callback(g.queue_free)
	if n > 0:
		await _wait(0.28 + 0.03 * n)

## Replay what each enemy did during the turn: a lunge + slash per hit, with HP/block updating live.
func _replay_enemies(p0: Array) -> void:
	_player_stats(p0[0], p0[1])
	var ph: int = p0[0]
	var pb: int = p0[1]
	for rec in battle.action_log:
		var i: int = rec.i
		var m: Dictionary = rec.move
		var spr: Control = enemy_sprites[i] if i < enemy_sprites.size() else null
		if spr == null or not is_instance_valid(spr):
			continue
		if rec.hits.size() > 0:
			for h in rec.hits:
				_windup(spr)
				await _wait(0.12)
				_lunge(spr, 90.0, -1.0)
				await _wait(0.1)
				_slash(_player_center())
				Sfx.play("hit")
				var dh: int = h[0] - ph
				var db: int = h[1] - pb
				if dh < 0:
					_float_text("%d" % dh, Color(1, 0.3, 0.3), _player_center() + Vector2(-20, -60))
					_flash(player_art)
					_shake()
				elif db < 0:
					_float_text("格擋", Color(0.5, 0.75, 1), _player_center() + Vector2(-20, -60))
				ph = h[0]
				pb = h[1]
				_player_stats(ph, pb)
				await _wait(0.3)
		else:
			var t := create_tween()
			t.tween_property(spr, "scale", Vector2(1.15, 1.15), 0.12)
			t.tween_property(spr, "scale", Vector2.ONE, 0.18)
			if m.has("block"):
				_ring(_enemy_center(i), Color(0.45, 0.75, 1))
				Sfx.play("block")
			elif m.has("apply_player"):
				_ring(_player_center(), Color(0.8, 0.4, 1))
			else:
				_ring(_enemy_center(i), Color(1, 0.6, 0.2))
			await _wait(0.4)
		if m.has("damage") and m.has("block"):
			_ring(_enemy_center(i), Color(0.45, 0.75, 1))
	await _wait(0.15)

func _on_finished(won: bool) -> void:
	Game.end_battle(battle)
	if busy:
		pending_finish = 1 if won else 0
		return
	if not instant:
		await _wait(0.35)
	_show_result(won)

func _show_result(won: bool) -> void:
	Sfx.play("win" if won else "lose")
	banner.text = "勝利！" if won else "戰敗…"
	banner.visible = true
	next_btn.visible = true
	end_btn.disabled = true

func _continue() -> void:
	if Game.run_over:
		Game.go("end_screen")
	else:
		Game.go("reward_screen")
