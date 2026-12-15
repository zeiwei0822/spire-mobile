class_name Battle
extends RefCounted
## Pure game logic for one fight (no UI) so it can be unit-tested headless.

signal log(text: String)
signal state_changed
signal finished(player_won: bool)

## Per-enemy record of the last end_player_turn (for UI replay): {i, move, hits:[[hp,block]], block}
var action_log: Array = []

const HAND_SIZE := 5
const MAX_ENERGY := 3
const MAX_HAND := 10

var player: Combatant
var enemies: Array[Combatant] = []
var enemy_ids: Array[String] = []
var enemy_move_idx: Array[int] = []
var relics: Array[String] = []
var hex: Array[String] = []        # player hextechs (set before setup)
var enemy_hex: Array[String] = []  # enemy hextechs for this act
var potions: Array[String] = []
var draw_pile: Array[String] = []
var hand: Array[String] = []
var discard_pile: Array[String] = []
var exhaust_pile: Array[String] = []
var _x := 0  # X-cost value of the card being played
## Card choice awaiting the player: {} or {from:"hand"|"discard", to:"draw_top"|"exhaust", count, then_draw}
var pending_pick: Dictionary = {}
var attacks_played := 0
var enemy_dmg_bonus := 0
var cards_played := 0
var _skull_on := false
var energy: int = 0
var turn: int = 0
var over: bool = false
var rng := RandomNumberGenerator.new()

func setup(deck: Array[String], p_enemy_ids: Array[String], seed_value: int = 0, p_hp: int = 80, p_max_hp: int = 80, p_relics: Array[String] = [], p_potions: Array[String] = []) -> void:
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	relics = p_relics.duplicate()
	potions = p_potions.duplicate()
	player = Combatant.new("你", p_max_hp)
	player.hp = p_hp
	if relics.has("vajra"):
		player.add_status("strength", 1)
	if relics.has("bronze_scales"):
		player.add_status("thorns", 3)
	if relics.has("oddly_smooth_stone"):
		player.add_status("dexterity", 1)
	if relics.has("blood_vial"):
		player.hp = mini(player.max_hp, player.hp + 2)
	for st in _hx_list("start"):
		player.add_status(st.status, int(st.amount))
	if _hx("start_block") > 0:
		player.gain_block(_hx("start_block"))
	enemy_dmg_bonus += _ehx("dmg_bonus")
	draw_pile = deck.duplicate()
	_shuffle(draw_pile)
	var innate: Array[String] = []
	for id in draw_pile:
		if Data.cards[id].get("innate", false):
			innate.append(id)
	for id in innate:
		draw_pile.erase(id)
		draw_pile.append(id)
	for id in p_enemy_ids:
		var def: Dictionary = Data.enemies[id]
		var hp := rng.randi_range(int(def.hp[0]), int(def.hp[1]))
		enemies.append(Combatant.new(def.name, hp))
		enemy_ids.append(id)
		enemy_move_idx.append(0)
		for st in def.get("start", []):
			enemies[-1].add_status(st.status, int(st.amount))
		if relics.has("bag_of_marbles"):
			enemies[-1].add_status("vulnerable", 1)
		if _ehx("hp_pct") > 0:
			enemies[-1].max_hp = int(ceil(enemies[-1].max_hp * (1.0 + _ehx("hp_pct") / 100.0)))
			enemies[-1].hp = enemies[-1].max_hp
		for eid in enemy_hex:
			for st in Data.hextech.enemy[eid].fx.get("start", []):
				enemies[-1].add_status(st.status, int(st.amount))
		if _ehx("start_block") > 0:
			enemies[-1].gain_block(_ehx("start_block"))
		for st in _hx_list("enemy_start"):
			enemies[-1].add_status(st.status, int(st.amount))
	start_player_turn()

## Sum of a numeric field over the player's / enemies' hextechs.
func _hx(key: String) -> int:
	var n := 0
	for id in hex:
		n += int(Data.hextech.player[id].fx.get(key, 0))
	return n

func _ehx(key: String) -> int:
	var n := 0
	for id in enemy_hex:
		n += int(Data.hextech.enemy[id].fx.get(key, 0))
	return n

func _hx_list(key: String) -> Array:
	var out: Array = []
	for id in hex:
		out.append_array(Data.hextech.player[id].fx.get(key, []))
	return out

func _shuffle(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

func draw(n: int) -> void:
	for i in n:
		if hand.size() >= MAX_HAND:
			return
		if draw_pile.is_empty():
			if discard_pile.is_empty():
				return
			draw_pile = discard_pile.duplicate()
			discard_pile.clear()
			_shuffle(draw_pile)
		hand.append(draw_pile.pop_back())

func start_player_turn() -> void:
	turn += 1
	player.start_turn()
	if player.is_dead():
		_check_end()
		state_changed.emit()
		return
	energy = MAX_ENERGY + player.stacks("berserk") + _hx("turn_energy")
	var ee := _hx("energy_every")
	if ee > 0 and turn % ee == 0:
		energy += 1
	if _hx("turn_heal") > 0:
		player.hp = mini(player.max_hp, player.hp + _hx("turn_heal"))
	if _hx("turn_dmg_all") > 0:
		for en in _alive_enemies():
			en.take_damage(_hx("turn_dmg_all"))
		if _check_end():
			state_changed.emit()
			return
	if relics.has("happy_flower") and turn % 3 == 0:
		energy += 1
	if relics.has("horn_cleat") and turn == 2:
		player.gain_block(14)
	var n := HAND_SIZE + _hx("turn_draw")
	if turn == 1:
		energy += _hx("t1_energy")
		n += _hx("t1_draw")
		if relics.has("lantern"):
			energy += 1
		if relics.has("anchor"):
			player.gain_block(10)
		if relics.has("bag_of_prep"):
			n += 2
		if relics.has("ring_of_the_snake"):
			n += 2
	if relics.has("red_skull"):
		var low: bool = player.hp * 2 <= player.max_hp
		if low and not _skull_on:
			player.add_status("strength", 3)
		elif not low and _skull_on:
			player.add_status("strength", -3)
		_skull_on = low
	if relics.has("mercury_hourglass"):
		for en in _alive_enemies():
			en.take_damage(3)
		if _check_end():
			state_changed.emit()
			return
	draw(n)
	if player.stacks("brutality") > 0:
		player.hp = maxi(0, player.hp - player.stacks("brutality"))
		draw(player.stacks("brutality"))
		if player.is_dead():
			_check_end()
	state_changed.emit()

func can_play(hand_idx: int) -> bool:
	if over or hand_idx < 0 or hand_idx >= hand.size():
		return false
	if not pending_pick.is_empty():
		return false
	var d: Dictionary = Data.cards[hand[hand_idx]]
	return not d.get("unplayable", false) and (d.cost < 0 or card_cost(hand[hand_idx]) <= energy)

## Effective energy cost of a card id right now (corruption makes skills free).
func card_cost(id: String) -> int:
	var d: Dictionary = Data.cards[id]
	if d.cost >= 0 and d.type == "skill" and player.stacks("corruption") > 0:
		return 0
	return int(d.cost)

## target_idx: index into `enemies`, or -1 for self / all-enemies cards.
func play_card(hand_idx: int, target_idx: int = -1) -> bool:
	if not can_play(hand_idx):
		return false
	var id := hand[hand_idx]
	var def: Dictionary = Data.cards[id]
	if def.target == "enemy" and (target_idx < 0 or enemies[target_idx].is_dead()):
		return false
	if def.cost < 0:
		_x = energy
		energy = 0
	else:
		_x = 0
		energy -= card_cost(id)
	hand.remove_at(hand_idx)
	var times := 1
	if def.type == "attack" and player.stacks("double_tap") > 0:
		times = 2
		player.statuses["double_tap"] -= 1
		if player.statuses["double_tap"] <= 0:
			player.statuses.erase("double_tap")
	for k in times:
		for fx in def.effects:
			_apply_effect(fx, def.target, target_idx)
	cards_played += 1
	if def.type == "attack":
		attacks_played += 1
		if relics.has("ornamental_fan") and attacks_played % 3 == 0:
			player.gain_block(4)
		if relics.has("nunchaku") and attacks_played % 10 == 0:
			energy += 1
	if relics.has("ink_bottle") and cards_played % 10 == 0:
		draw(1)
	if def.type == "attack" and _hx("attack_dmg_all") > 0:
		for en in _alive_enemies():
			en.take_damage(_hx("attack_dmg_all"))
	if def.type == "skill" and _hx("skill_block") > 0:
		player.gain_block(_hx("skill_block"))
	if def.type == "attack" and player.stacks("rage") > 0:
		player.gain_block(player.stacks("rage"))
	if def.type == "power":
		if relics.has("bird_faced_urn"):
			player.hp = mini(player.max_hp, player.hp + 2)
	elif def.get("exhaust", false) or (def.type == "skill" and player.stacks("corruption") > 0):
		_exhaust(id)
	else:
		discard_pile.append(id)
	log.emit("打出 %s" % def.name)
	_check_end()
	state_changed.emit()
	return true

## Drink potion in `slot`. target_idx as for cards (needed for "enemy" potions).
func use_potion(slot: int, target_idx: int = -1) -> bool:
	if over or slot < 0 or slot >= potions.size():
		return false
	var def: Dictionary = Data.potions[potions[slot]]
	if def.target == "enemy" and (target_idx < 0 or enemies[target_idx].is_dead()):
		return false
	for fx in def.effects:
		_apply_effect(fx, def.target, target_idx)
	log.emit("使用 %s" % def.name)
	if relics.has("toy_ornithopter"):
		player.hp = mini(player.max_hp, player.hp + 5)
		player.changed.emit()
	potions.remove_at(slot)
	_check_end()
	state_changed.emit()
	return true

## Cards the player may choose from for the current pending_pick (indices into the source pile).
func pick_options() -> Array[String]:
	if pending_pick.is_empty():
		return []
	return (discard_pile if pending_pick.from == "discard" else hand).duplicate()

## Resolve the pending pick with index `i` into the source pile.
func resolve_pick(i: int) -> bool:
	if pending_pick.is_empty():
		return false
	var src: Array[String] = discard_pile if pending_pick.from == "discard" else hand
	if i < 0 or i >= src.size():
		return false
	var id := src[i]
	src.remove_at(i)
	match pending_pick.to:
		"draw_top":
			draw_pile.append(id)
		"exhaust":
			_exhaust(id)
	var n: int = pending_pick.then_draw
	pending_pick = {}
	if n > 0:
		draw(n)
	_check_end()
	state_changed.emit()
	return true

func _exhaust(id: String) -> void:
	exhaust_pile.append(id)
	if player.stacks("dark_embrace") > 0:
		draw(player.stacks("dark_embrace"))
	if player.stacks("feel_no_pain") > 0:
		player.gain_block(player.stacks("feel_no_pain"))

func _alive_enemies() -> Array[Combatant]:
	var out: Array[Combatant] = []
	for e in enemies:
		if not e.is_dead():
			out.append(e)
	return out

func _apply_effect(fx: Dictionary, target: String, target_idx: int) -> void:
	match fx.op:
		"damage":
			var targets: Array[Combatant] = []
			if target == "all_enemies":
				targets = _alive_enemies()
			elif target_idx >= 0:
				targets.append(enemies[target_idx])
			var hits := _x if fx.get("x", false) else int(fx.get("hits", 1))
			var base := player.block if fx.get("from", "") == "block" else int(fx.amount)
			if fx.has("per_strike"):
				var n := 0
				for pile in [hand, draw_pile, discard_pile, exhaust_pile]:
					for cid in pile:
						if "strike" in str(cid):
							n += 1
				base += int(fx.per_strike) * (n + 1)  # +1: the card being played
			var dealt := 0
			for h in hits:
				var tl: Array[Combatant] = targets
				if target == "random_enemy":
					var alive := _alive_enemies()
					if alive.is_empty():
						break
					tl = [alive[rng.randi_range(0, alive.size() - 1)]] as Array[Combatant]
				for t in tl:
					var before := t.hp
					t.take_damage(t.calc_damage(base, player))
					dealt += before - t.hp
					if t.stacks("thorns") > 0:
						player.take_damage(t.stacks("thorns"))
			if fx.get("lifesteal", false):
				player.hp = mini(player.max_hp, player.hp + dealt)
		"pick":
			pending_pick = {"from": str(fx.get("from", "hand")), "to": str(fx.get("to", "draw_top")), "then_draw": int(fx.get("then_draw", 0))}
			if pick_options().is_empty():
				pending_pick = {}
		"dropkick":
			if target_idx >= 0 and enemies[target_idx].stacks("vulnerable") > 0:
				energy += 1
				draw(1)
		"upgrade_hand":
			for k in int(fx.get("count", 1)):
				var cand: Array[int] = []
				for i in hand.size():
					if Data.can_upgrade(hand[i]):
						cand.append(i)
				if cand.is_empty():
					break
				var ci: int = cand[rng.randi_range(0, cand.size() - 1)]
				hand[ci] = hand[ci] + "+"
		"second_wind":
			var keep: Array[String] = []
			for cid in hand:
				if Data.cards[cid].type == "attack":
					keep.append(cid)
				else:
					_exhaust(cid)
					player.gain_block(player.calc_block(int(fx.amount)))
			hand = keep
		"fiend_fire":
			var cards_now := hand.duplicate()
			hand.clear()
			for cid in cards_now:
				_exhaust(cid)
				if target_idx >= 0 and not enemies[target_idx].is_dead():
					enemies[target_idx].take_damage(enemies[target_idx].calc_damage(int(fx.amount), player))
		"spot_weakness":
			if target_idx >= 0 and current_move(target_idx).has("damage"):
				player.add_status("strength", int(fx.amount))
		"block":
			player.gain_block(player.calc_block(int(fx.amount)))
			if player.stacks("juggernaut") > 0:
				var alive := _alive_enemies()
				if not alive.is_empty():
					alive[rng.randi_range(0, alive.size() - 1)].take_damage(player.stacks("juggernaut"))
		"energy":
			energy += int(fx.amount)
		"double_block":
			player.gain_block(player.block)
		"double_status":
			player.add_status(fx.status, player.stacks(fx.status))
		"add_hand":
			for k in int(fx.get("count", 1)):
				if hand.size() < MAX_HAND:
					hand.append(str(fx.card))
				else:
					discard_pile.append(str(fx.card))
		"lose_hp":
			player.hp = maxi(0, player.hp - int(fx.amount))
			if player.stacks("rupture") > 0:
				player.add_status("strength", player.stacks("rupture"))
			player.changed.emit()
		"add_card":
			for k in int(fx.get("count", 1)):
				discard_pile.append(str(fx.card))
		"draw":
			draw(int(fx.amount))
		"heal":
			player.hp = mini(player.max_hp, player.hp + int(fx.amount))
			player.changed.emit()
		"apply":
			if target == "self":
				player.add_status(fx.status, int(fx.amount))
			elif target == "all_enemies":
				for e in _alive_enemies():
					e.add_status(fx.status, int(fx.amount))
			elif target_idx >= 0:
				enemies[target_idx].add_status(fx.status, int(fx.amount))

func end_player_turn() -> void:
	if over:
		return
	action_log.clear()
	if not pending_pick.is_empty():  # unanswered choice: take the first card
		if not resolve_pick(0):
			pending_pick = {}
	var kept: Array[String] = []
	for id in hand:
		var cd: Dictionary = Data.cards[id]
		if cd.get("end_turn_damage", 0) > 0:
			player.hp = maxi(0, player.hp - int(cd.end_turn_damage))
		if cd.get("retain", false):
			kept.append(id)
		elif cd.get("ethereal", false):
			_exhaust(id)
		else:
			discard_pile.append(id)
	hand = kept
	if player.stacks("metallicize") > 0:
		player.gain_block(player.stacks("metallicize"))
	player.statuses.erase("rage")
	if player.stacks("combust") > 0:
		player.hp = maxi(0, player.hp - 1)
		for en in _alive_enemies():
			en.take_damage(player.stacks("combust"))
		if _check_end():
			state_changed.emit()
			return
	if relics.has("orichalcum") and player.block == 0:
		player.gain_block(6)
	player.end_turn()
	for i in enemies.size():
		if enemies[i].is_dead():
			continue
		enemies[i].start_turn()
		if enemies[i].is_dead():
			if _check_end():
				state_changed.emit()
				return
			continue
		_enemy_act(i)
		if enemies[i].stacks("metallicize") > 0:
			enemies[i].gain_block(enemies[i].stacks("metallicize"))
		if _ehx("turn_heal") > 0 and not enemies[i].is_dead():
			enemies[i].hp = mini(enemies[i].max_hp, enemies[i].hp + _ehx("turn_heal"))
		enemies[i].end_turn()
		if _check_end():
			state_changed.emit()
			return
	start_player_turn()

func current_move(i: int) -> Dictionary:
	var moves: Array = Data.enemies[enemy_ids[i]].moves
	return moves[enemy_move_idx[i] % moves.size()]

func _enemy_act(i: int) -> void:
	var m := current_move(i)
	var e := enemies[i]
	if m.has("block"):
		e.gain_block(int(m.block))
	if m.has("apply"):
		e.add_status(m.apply.status, int(m.apply.amount))
	var rec := {"i": i, "move": m, "hits": [], "block": e.block}
	if m.has("damage"):
		for h in int(m.get("hits", 1)):
			player.take_damage(player.calc_damage(int(m.damage) + enemy_dmg_bonus, e))
			if player.stacks("thorns") > 0:
				e.take_damage(player.stacks("thorns"))
			rec.hits.append([player.hp, player.block])
	action_log.append(rec)
	if m.has("apply_player"):
		var aps: Array = m.apply_player if m.apply_player is Array else [m.apply_player]
		for ap in aps:
			player.add_status(ap.status, int(ap.amount))
	if m.has("add_card"):
		for k in int(m.add_card.get("count", 1)):
			discard_pile.append(str(m.add_card.card))
	enemy_move_idx[i] += 1
	log.emit("%s 使用 %s" % [e.name, m.id])

func _check_end() -> bool:
	if over:
		return true
	if player.is_dead():
		over = true
		finished.emit(false)
		return true
	for e in enemies:
		if not e.is_dead():
			return false
	over = true
	finished.emit(true)
	return true
