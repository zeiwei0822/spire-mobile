extends Node
## Headless tests: godot --headless res://tests_battle.tscn
## 1) single-fight smoke test  2) bot plays many full runs through Game  3) every UI screen builds.

func _hextech() -> void:
	const KNOWN := ["start", "start_block", "t1_draw", "t1_energy", "max_hp", "gold", "heal_after", "enemy_start", "upgrade", "potions",
		"energy_every", "attack_dmg_all", "skill_block", "turn_draw", "turn_heal", "relic", "turn_dmg_all", "turn_energy", "hp_pct", "dmg_bonus"]
	for side in ["player", "enemy"]:
		for id in Data.hextech[side]:
			var d: Dictionary = Data.hextech[side][id]
			assert(d.tier in Game.HEX_TIERS, "tier " + id)
			assert(FileAccess.file_exists("res://assets/art/icons/%s.svg" % d.icon), "hex icon " + id)
			for k in d.fx:
				assert(k in KNOWN, "unknown hex fx %s in %s" % [k, id])
	Game.hex_mode = true
	Game.new_run(4242)
	assert(Game.needs_hex(), "hex pending at act start")
	Game.roll_hex()
	var tier: String = Game.hex_offer.tier
	assert(Game.hex_offer.options.size() == 3 and Game.enemy_hex.size() == 2)
	for o in Game.hex_offer.options:
		assert(Data.hextech.player[o].tier == tier)
	for o in Game.enemy_hex:
		assert(Data.hextech.enemy[o].tier == tier)
	Game.roll_hex(true)
	assert(int(Game.hex_offer.rerolls) == 0 and Game.hex_offer.options.size() == 3, "reroll")
	Game.choose_hex(0)
	assert(Game.hextechs.size() == 1 and not Game.needs_hex(), "hex chosen")
	# effects
	Game.hextechs = ["infinite_power", "storm", "sturdy"] as Array[String]
	Game.enemy_hex = ["undying", "bramble_e"] as Array[String]
	Game.current = {"type": "battle", "enemies": ["jaw_worm"]}
	var b := Game.build_battle()
	assert(b.energy == 4, "infinite power energy %d" % b.energy)
	assert(b.enemies[0].stacks("thorns") == 3, "enemy thorns")
	assert(b.enemies[0].max_hp >= 60 and b.enemies[0].hp == b.enemies[0].max_hp - 7, "undying hp + storm %d/%d" % [b.enemies[0].hp, b.enemies[0].max_hp])
	Game.hextechs = ["echo_strike", "tactician", "quick_start"] as Array[String]
	Game.enemy_hex = ["keen"] as Array[String]
	var b2 := Game.build_battle()
	assert(b2.hand.size() == 7 and b2.enemy_dmg_bonus == 2, "t1 draw + keen")
	b2.hand = ["strike", "defend"] as Array[String]
	var h0 := b2.enemies[0].hp
	b2.play_card(0, 0)
	assert(b2.enemies[0].hp == h0 - 8, "echo strike")
	b2.play_card(0, -1)
	assert(b2.player.block == 7, "tactician")
	var mh := Game.max_hp
	Game.hex_offer = {"tier": "silver", "options": ["sturdy"], "rerolls": 0, "act": 0}
	Game.choose_hex(0)
	assert(Game.max_hp == mh + 12, "sturdy max hp")
	Game.hextechs = [] as Array[String]
	Game.enemy_hex = [] as Array[String]
	Game.hex_mode = false

func _ready() -> void:
	Game.persist = false
	_smoke()
	_mechanics()
	_upgrades()
	_potions()
	_events()
	_hextech()
	_bot_runs(40)
	_save_load()
	await _ui_screens()
	print("ALL TESTS OK")
	get_tree().quit()

func _smoke() -> void:
	var b := Battle.new()
	var deck: Array[String] = ["strike", "strike", "strike", "defend", "defend", "bash", "cleave", "pommel", "shrug", "inflame"]
	var foes: Array[String] = ["jaw_worm"]
	b.setup(deck, foes, 42)
	assert(b.hand.size() == 5)
	var before := b.enemies[0].hp
	for i in b.hand.size():
		var d: Dictionary = Data.cards[b.hand[i]]
		if d.type == "attack" and d.target == "enemy" and b.can_play(i):
			b.play_card(i, 0)
			break
	assert(b.enemies[0].hp < before)
	b.end_player_turn()
	assert(b.turn == 2)
	print("smoke OK")

func _mechanics() -> void:
	var deck: Array[String] = []
	for k in 10:
		deck.append("strike")
	var b := Battle.new()
	b.setup(deck, ["slime"] as Array[String], 3, 80, 80)
	b.hand = ["pummel", "offering", "ghostly_armor", "protect", "wound", "footwork", "anger"] as Array[String]
	b.energy = 9
	var e := b.enemies[0]
	e.max_hp = 500
	e.hp = 500
	assert(not b.can_play(4), "wound unplayable")
	b.play_card(0, 0)
	assert(e.hp == 500 - 8 and b.exhaust_pile.has("pummel"), "pummel 4 hits + exhaust")
	var e0 := b.energy
	b.play_card(0)  # offering
	assert(b.player.hp == 74 and b.energy == e0 + 2 and b.exhaust_pile.has("offering"))
	b.play_card(3)  # footwork (index shifts: after removals hand = ghostly, protect, wound, footwork, anger)
	assert(b.player.stacks("dexterity") == 2, "dexterity")
	b.player.block = 0
	b.play_card(0)  # ghostly 10 + 2
	assert(b.player.block == 12, "dex block")
	var n := b.discard_pile.size()
	b.play_card(b.hand.find("anger"), 0)  # anger
	assert(b.discard_pile.size() == n + 2, "anger copy")
	b.end_player_turn()
	assert(b.exhaust_pile.has("ghostly_armor") == false, "ghostly played, not ethereal-exhausted")
	assert(b.hand.has("protect"), "retained")
	# poison ticks
	var c := Combatant.new("x", 20)
	c.add_status("poison", 3)
	c.start_turn()
	assert(c.hp == 17 and c.stacks("poison") == 2)
	c.add_status("frail", 1)
	assert(c.calc_block(8) == 6)
	# round 2: thorns, body slam, entrench, flex, combust, barricade, feel no pain
	var b2 := Battle.new()
	b2.setup(deck, ["spiker"] as Array[String], 5, 80, 80)
	b2.hand = ["defend", "entrench", "body_slam", "flex", "combust", "feel_no_pain", "seeing_red", "power_through"] as Array[String]
	b2.energy = 20
	b2.enemies[0].hp = 500
	b2.enemies[0].max_hp = 500
	b2.enemies[0].add_status("thorns", 3)
	b2.play_card(0)
	b2.play_card(0)  # entrench -> block 10
	assert(b2.player.block == 10, "entrench")
	b2.play_card(0, 0)  # body slam: 10 dmg, thorns 3 back
	assert(b2.enemies[0].hp == 490 and b2.player.hp == 80 and b2.player.block == 7, "body slam + thorns")
	b2.play_card(0)  # flex
	assert(b2.player.stacks("strength") == 2)
	b2.play_card(0)  # combust
	b2.play_card(0)  # feel no pain
	b2.play_card(0)  # seeing red exhausts
	assert(b2.player.block == 10, "feel no pain block")
	var w := b2.hand.size()
	b2.play_card(0)  # power through
	assert(b2.hand.count("wound") == 2, "wounds in hand")
	b2.end_player_turn()
	assert(b2.player.stacks("strength") == 0, "flex wears off")
	assert(b2.enemies[0].hp < 490, "combust hit")
	var b3 := Battle.new()
	b3.setup(deck, ["slime_boss"] as Array[String], 5, 80, 80)
	assert(b3.enemies[0].hp >= 130)
	# relics: every relic works in a battle and as a pickup
	for rid in Data.relics:
		var br := Battle.new()
		br.setup(deck, ["jaw_worm"] as Array[String], 9, 60, 80, [rid] as Array[String])
		br.end_player_turn()
		br.end_player_turn()
		assert(br.turn == 3, "relic " + rid)
		assert(Art.icon(rid) != null, "icon " + rid)
	var bv := Battle.new()
	bv.setup(deck, ["jaw_worm"] as Array[String], 9, 60, 80, ["bag_of_marbles", "bronze_scales", "oddly_smooth_stone"] as Array[String])
	assert(bv.enemies[0].stacks("vulnerable") == 1 and bv.player.stacks("thorns") == 3 and bv.player.stacks("dexterity") == 1)
	Game.new_run(11)
	var mh := Game.max_hp
	Game.add_relic("mango")
	Game.add_relic("potion_belt")
	assert(Game.max_hp == mh + 14 and Game.max_potions() == 5)
	Game.apply_option({"curse": "decay", "upgrade_random": 2})
	assert(Game.deck.has("decay"))
	var t0 := Time.get_ticks_msec()
	for kind in ["calm", "battle"]:
		var tr: AudioStreamWAV = Sfx._make_track(kind)
		assert(tr.data.size() > 100000 and tr.loop_mode == AudioStreamWAV.LOOP_FORWARD)
		var peak := 0
		for i in range(0, tr.data.size() / 2, 7):
			peak = maxi(peak, absi(tr.data.decode_s16(i * 2)))
		assert(peak > 3000 and peak < 32000, "music level %s %d" % [kind, peak])
		if OS.get_environment("DUMP_MUSIC") != "":
			tr.save_to_wav(OS.get_environment("DUMP_MUSIC") + "/" + kind + ".wav")
	assert(Time.get_ticks_msec() - t0 < 4000, "music gen slow")
	# round 5 cards
	var b5 := Battle.new()
	b5.setup(deck, ["jaw_worm", "louse"] as Array[String], 4, 80, 80)
	for en in b5.enemies:
		en.hp = 500
		en.max_hp = 500
	b5.hand = ["whirlwind", "double_tap", "strike", "second_wind", "defend", "reaper", "sword_boomerang", "spot_weakness", "perfected_strike", "armaments", "strike+"] as Array[String]
	b5.energy = 3
	b5.play_card(0)
	assert(b5.energy == 0 and b5.enemies[0].hp == 485 and b5.enemies[1].hp == 485, "whirlwind X=3")
	b5.energy = 9
	b5.play_card(0)  # double tap
	b5.play_card(0, 0)  # strike twice
	assert(b5.enemies[0].hp == 473, "double tap")
	var hp0 := b5.enemies[0].hp
	b5.player.hp = 50
	b5.play_card(b5.hand.find("reaper"))
	assert(b5.player.hp == 50 + 8 and b5.exhaust_pile.has("reaper"), "reaper lifesteal")
	var tot := b5.enemies[0].hp + b5.enemies[1].hp
	b5.play_card(b5.hand.find("sword_boomerang"))
	assert(b5.enemies[0].hp + b5.enemies[1].hp == tot - 9, "boomerang random 3x3")
	var es := b5.player.stacks("strength")
	b5.play_card(b5.hand.find("spot_weakness"), 0)
	assert(b5.player.stacks("strength") == es + (3 if b5.current_move(0).has("damage") else 0), "spot weakness")
	var h1 := b5.enemies[0].hp
	b5.play_card(b5.hand.find("perfected_strike"), 0)
	assert(b5.enemies[0].hp < h1 - 6, "perfected strike scales")
	b5.play_card(b5.hand.find("armaments"))
	assert(b5.hand.has("strike++") == false)
	b5.play_card(b5.hand.find("second_wind"))
	assert(b5.hand.count("defend") == 0 and b5.player.block >= 5, "second wind")
	b5.hand = ["strike", "strike", "defend"] as Array[String]
	b5.energy = 3
	var fh := b5.enemies[1].hp
	b5.hand.append("fiend_fire")
	b5.play_card(b5.hand.find("fiend_fire"), 1)
	assert(b5.hand.is_empty() and b5.enemies[1].hp < fh - 20, "fiend fire")
	# round 8: pick cards, berserk, rupture, corruption, artifact, dropkick
	var b6 := Battle.new()
	b6.setup(deck, ["jaw_worm"] as Array[String], 5, 80, 80)
	b6.enemies[0].hp = 500
	b6.hand = ["headbutt", "warcry", "burning_pact", "strike", "defend", "dropkick"] as Array[String]
	b6.discard_pile = ["bash"] as Array[String]
	b6.energy = 9
	b6.play_card(0, 0)
	assert(not b6.pending_pick.is_empty() and not b6.can_play(0), "headbutt pending, blocks plays")
	assert(b6.resolve_pick(0) and b6.draw_pile.back() == "bash" and b6.discard_pile == (["headbutt"] as Array[String]), "headbutt to top")
	b6.play_card(b6.hand.find("warcry"))
	assert(b6.draw_pile.size() >= 1 or b6.hand.size() > 0)
	var wi := b6.hand.find("strike")
	b6.resolve_pick(wi)
	assert(b6.draw_pile.back() == "strike" and b6.exhaust_pile.has("warcry"), "warcry puts strike on top")
	var hs := b6.hand.size()
	b6.play_card(b6.hand.find("burning_pact"))
	b6.resolve_pick(b6.hand.find("defend"))
	assert(b6.exhaust_pile.has("defend") and b6.hand.size() == hs - 1 - 1 + 2, "burning pact exhaust+draw 2")
	b6.enemies[0].add_status("vulnerable", 1)
	b6.hand = ["dropkick"] as Array[String]
	var en0 := b6.energy
	b6.play_card(0, 0)
	assert(b6.energy == en0, "dropkick refunds energy vs vulnerable")
	b6.player.add_status("rupture", 1)
	b6.hand = ["bloodletting"] as Array[String]
	var st0 := b6.player.stacks("strength")
	b6.play_card(0)
	assert(b6.player.stacks("strength") == st0 + 1, "rupture")
	b6.player.add_status("corruption", 1)
	b6.hand = ["defend", "defend"] as Array[String]
	var en1 := b6.energy
	b6.play_card(0)
	assert(b6.energy == en1 and b6.exhaust_pile.has("defend"), "corruption: skill free+exhaust")
	b6.player.add_status("artifact", 1)
	b6.player.add_status("weak", 2)
	assert(b6.player.stacks("weak") == 0 and b6.player.stacks("artifact") == 0, "artifact blocks one debuff")
	b6.player.add_status("weak", 2)
	assert(b6.player.stacks("weak") == 2)
	b6.player.add_status("berserk", 2)
	b6.start_player_turn()
	assert(b6.energy == 5, "berserk energy")
	for cid in ["headbutt", "warcry", "burning_pact", "dropkick", "berserk", "rupture", "corruption"]:
		assert(FileAccess.file_exists("res://assets/art/cards/%s.svg" % cid))
	var b9 := Battle.new()
	b9.setup(deck, ["jaw_worm", "cultist"] as Array[String], 5, 80, 80)
	b9.enemies[0].hp = 500
	b9.enemies[1].hp = 500
	b9.hand = ["reckless_charge", "thunder_roll", "quick_slash", "blood_pact", "bulwark", "execute", "ravage", "rally"] as Array[String]
	b9.energy = 20
	for k in 8:
		assert(FileAccess.file_exists("res://assets/art/cards/%s.svg" % ["reckless_charge", "thunder_roll", "quick_slash", "blood_pact", "bulwark", "execute", "ravage", "rally"][k]))
	var hp9 := b9.enemies[0].hp
	assert(b9.play_card(0, 0) and b9.enemies[0].hp == hp9 - 7 and b9.discard_pile.has("dazed"), "reckless charge")
	assert(b9.play_card(0, -1) and b9.enemies[1].stacks("vulnerable") == 1, "thunder roll")
	var h9 := b9.hand.size()
	assert(b9.play_card(0, 0) and b9.hand.size() >= h9 - 1, "quick slash draws")
	var php := b9.player.hp
	assert(b9.play_card(0, -1) and b9.player.hp == php - 3, "blood pact")
	assert(b9.play_card(0, -1) and b9.player.block >= 16, "bulwark")
	assert(b9.play_card(b9.hand.find("execute"), 0) and b9.exhaust_pile.has("execute"), "execute exhausts")
	assert(b9.play_card(b9.hand.find("ravage"), -1) and b9.enemies[0].stacks("weak") == 1, "ravage")
	assert(Data.cards.has("execute+") and Data.cards["execute+"].effects[0].amount == 40)
	var b7 := Battle.new()
	b7.setup(deck, ["sentinel"] as Array[String], 6, 80, 80)
	assert(b7.enemies[0].stacks("artifact") == 1, "enemy starts with artifact")
	b7.enemies[0].add_status("vulnerable", 2)
	assert(b7.enemies[0].stacks("vulnerable") == 0 and b7.enemies[0].stacks("artifact") == 0, "artifact negates enemy debuff")
	# ? rooms can become fights or shops
	var seen := {}
	for sd in 60:
		Game.new_run(sd)
		Game.choices = [{"type": "event", "lane": 0, "links": []}]
		seen[Game.choose_node(0)] = true
	assert(seen.has("event") and seen.has("battle") and seen.has("shop"), "? room outcomes %s" % str(seen.keys()))
	# round 10 relics
	var b8 := Battle.new()
	b8.setup(deck, ["jaw_worm"] as Array[String], 7, 80, 80, ["ornamental_fan", "mercury_hourglass", "toy_ornithopter", "red_skull"] as Array[String], ["health_potion"] as Array[String])
	b8.enemies[0].hp = 500
	b8.start_player_turn()
	assert(b8.enemies[0].hp == 497, "mercury hourglass")
	b8.hand = ["strike", "strike", "strike"] as Array[String]
	b8.energy = 9
	for i in 3:
		b8.play_card(0, 0)
	assert(b8.player.block >= 4, "fan after 3 attacks")
	b8.player.hp = 10
	b8.use_potion(0)
	assert(b8.player.hp >= 10 + 5, "ornithopter")
	b8.start_player_turn()
	assert(b8.player.stacks("strength") == 3 or b8.player.hp * 2 > b8.player.max_hp, "red skull")
	for rid in ["ornamental_fan", "nunchaku", "ink_bottle", "red_skull", "toy_ornithopter", "ring_of_the_snake", "mercury_hourglass"]:
		assert(FileAccess.file_exists("res://assets/art/icons/%s.svg" % rid) and Data.relics.has(rid))
	for ev in ["vampires", "forgotten_altar", "drug_dealer", "lab"]:
		Game.new_run(3)
		for oi in Data.events[ev].options.size():
			Game.apply_option(Data.events[ev].options[oi])
	Sfx.sfx_level = 0
	Sfx.apply_levels()
	assert(Sfx.players[0].volume_db <= -79.0, "sfx level 0 silent")
	Sfx.sfx_level = 8
	Sfx.apply_levels()
	assert(absf(Sfx.players[0].volume_db + 8.0) < 0.01 and absf(Sfx.music_player.volume_db + 17.0) < 0.01, "default levels")
	Game.ascension = 3
	Game.new_run(9)
	assert(Game.hp == 80)
	Game.choices = [{"type": "elite", "enemies": ["gremlin_nob"], "lane": 0, "links": []}]
	Game.choose_node(0)
	var ba := Game.build_battle()
	var base_hp: int = Data.enemies["gremlin_nob"].hp[1]
	assert(ba.enemies[0].max_hp >= int(Data.enemies["gremlin_nob"].hp[0] * 1.3) and ba.enemies[0].max_hp <= int(ceil(base_hp * 1.3)), "ascension elite hp")
	Game.ascension = 5
	Game.new_run(9)
	assert(Game.hp == 70 and Game.gold == 60, "ascension 5 start")
	Game.ascension = 0
	# branching map: every node reachable, every non-boss node leads somewhere
	for sd in range(1, 30):
		Game.new_run(sd)
		var reach := {0: true, 1: true, 2: true}
		var m: Array = Game.act_map
		assert(m.size() == Game.ACT_LEN)
		var cur_set := {}
		for j in m[0].size():
			cur_set[j] = true
		for lf in range(Game.ACT_LEN - 1):
			var nxt_set := {}
			for j in cur_set:
				assert(not m[lf][j].links.is_empty(), "dead end")
				for l in m[lf][j].links:
					nxt_set[int(l)] = true
			assert(nxt_set.size() == m[lf + 1].size(), "unreachable node floor %d seed %d" % [lf + 1, sd])
			cur_set = nxt_set
		assert(m[Game.ACT_LEN - 1].size() == 1 and m[Game.ACT_LEN - 1][0].type == "boss")
	# every enemy is killable and every fight terminates (bot with plenty of HP)
	for eid in Data.enemies:
		var be := Battle.new()
		be.setup(deck, [eid] as Array[String], 21, 2000, 2000)
		_fight(be)
		assert(not be.player.is_dead(), "bot with 2000hp lost to " + eid)
		assert(Art.enemy(eid) != null, "enemy art " + eid)
	print("mechanics OK")

## Simple bot: block when incoming damage would hurt, otherwise most expensive card; attacks hit the weakest enemy.
func _incoming(b: Battle) -> int:
	var total := 0
	for i in b.enemies.size():
		if b.enemies[i].is_dead():
			continue
		var m := b.current_move(i)
		if m.has("damage"):
			total += b.player.calc_damage(int(m.damage), b.enemies[i]) * int(m.get("hits", 1))
	return total

func _has_block(id: String) -> bool:
	for fx in Data.cards[id].effects:
		if fx.op == "block":
			return true
	return false

func _fight(b: Battle) -> void:
	var guard := 0
	while not b.over and guard < 400:
		guard += 1
		if not b.potions.is_empty() and b.player.hp < b.player.max_hp * 0.5:
			var tgt := 0
			for k in b.enemies.size():
				if not b.enemies[k].is_dead():
					tgt = k
					break
			b.use_potion(0, tgt)
		var need_block := _incoming(b) > b.player.block
		var best := -1
		var best_score := -1000.0
		for i in b.hand.size():
			if not b.can_play(i):
				continue
			var d: Dictionary = Data.cards[b.hand[i]]
			var score := 0.0
			var cost := maxf(float(d.cost), 0.5)
			var dmg := 0
			var blk := 0
			for fx in d.effects:
				match fx.op:
					"damage":
						dmg += int(fx.amount) * int(fx.get("hits", 1)) * (2 if d.target == "all_enemies" and b._alive_enemies().size() > 1 else 1)
					"block":
						blk += int(fx.amount)
					"energy", "draw":
						score += 6.0
					"apply":
						score += 2.5
			if d.type == "power":
				score += 9.0
			if dmg > 0:
				score += dmg / cost
			if blk > 0:
				score += (blk / cost * 0.9 + 3.0) if need_block else 0.6
			if score > best_score:
				best_score = score
				best = i
		if best < 0:
			b.end_player_turn()
			continue
		var t := -1
		if Data.cards[b.hand[best]].target == "enemy":
			for k in b.enemies.size():
				if not b.enemies[k].is_dead() and (t < 0 or b.enemies[k].hp < b.enemies[t].hp):
					t = k
		b.play_card(best, t)
	assert(b.over, "fight did not end %s hp %s turn %d hand %s" % [str(b.enemy_ids), str(b.enemies.map(func(x): return x.hp)), b.turn, str(b.hand)])

const PREF := ["offering", "impervious", "feel_no_pain", "metallicize", "barricade", "entrench", "body_slam", "hemokinesis", "pummel", "footwork", "limit_break", "flex", "protect", "disarm", "intimidate", "combust", "demon_form", "carnage", "uppercut", "inflame", "bludgeon", "iron_wave", "pommel", "shrug", "cleave", "thunderclap", "twin_strike", "true_grit", "heavy_blade", "clothesline", "battle_trance"]

func _best_card(cards: Array) -> String:
	var best := ""
	var rank := 999
	for c in cards:
		var r := PREF.find(c)
		if r >= 0 and r < rank:
			rank = r
			best = c
	return best

func _choose(choices: Array) -> int:
	var low := Game.hp < Game.max_hp * 0.5
	for want in (["rest", "shop", "battle"] if low else ["shop", "elite", "battle", "rest"]):
		for i in choices.size():
			if choices[i].type == want:
				return i
	return 0

func _upgrades() -> void:
	for id in Data.cards.keys():
		if Data.cards[id].has("upgrade"):
			assert(Data.cards.has(id + "+"), id)
			assert(Data.cards[id + "+"].name.ends_with("+"))
	Game.new_run(5)
	var n := Game.deck.size()
	assert(Game.upgrade_card("strike"))
	assert(Game.deck.size() == n and Game.deck.has("strike+") and Game.deck.count("strike") == 4)
	assert(not Game.upgrade_card("strike+"), "cannot upgrade twice")
	# upgraded strike hits harder
	var b := Battle.new()
	var deck: Array[String] = ["strike+", "strike+", "strike+", "strike+", "strike+"]
	var foes: Array[String] = ["cultist"]
	b.setup(deck, foes, 3)
	var hp := b.enemies[0].hp
	b.play_card(0, 0)
	assert(hp - b.enemies[0].hp == 9)
	print("upgrades OK")

func _potions() -> void:
	var b := Battle.new()
	var deck: Array[String] = ["strike", "strike", "strike", "strike", "strike", "strike"]
	var foes: Array[String] = ["jaw_worm", "louse"]
	var pots: Array[String] = ["fire_potion", "block_potion", "health_potion", "weak_potion"]
	b.setup(deck, foes, 9, 50, 80, [] as Array[String], pots)
	assert(not b.use_potion(0, -1), "enemy potion needs a target")
	var hp := b.enemies[1].hp
	assert(b.use_potion(0, 1))
	assert(b.enemies[1].hp == hp - 20 or b.enemies[1].is_dead())
	assert(b.use_potion(0))  # block
	assert(b.player.block == 12)
	assert(b.use_potion(0))  # heal 15
	assert(b.player.hp == 65)
	assert(b.potions.size() == 1)
	assert(not b.use_potion(5))
	# relics
	var b2 := Battle.new()
	var relics: Array[String] = ["vajra", "anchor", "lantern", "bag_of_prep"]
	b2.setup(deck, foes, 9, 80, 80, relics)
	assert(b2.player.stacks("strength") == 1)
	assert(b2.player.block == 10)
	assert(b2.energy == 4)
	assert(b2.hand.size() == 6, "deck has only 6 cards, bag_of_prep draws up to 7")
	print("potions OK")

func _events() -> void:
	Game.new_run(11)
	for id in Data.events:
		for opt in Data.events[id].options:
			Game.gold = 200
			Game.hp = 40
			var r := Game.apply_option(opt)
			assert(Game.hp >= 1 and Game.hp <= Game.max_hp)
			assert(r.pick in ["", "upgrade", "remove"])
	print("events OK")

func _save_load() -> void:
	Game.persist = true
	Game.save_path = "user://test_save.json"
	Game.meta_path = "user://test_meta.json"
	Game.new_run(21)
	Game.gold = 123
	Game.hp = 55
	Game.floor_idx = 4
	Game.make_choices()
	Game.potions = ["fire_potion"] as Array[String]
	Game.upgrade_card("strike")
	Game.save_run()
	assert(Game.has_save())
	var deck_before := Game.deck.duplicate()
	var choices_before := Game.choices.size()
	Game.new_run(22)  # clobber state
	assert(Game.load_save())
	assert(Game.gold == 123 and Game.hp == 55 and Game.floor_idx == 4)
	assert(Game.deck == deck_before and Game.potions == ["fire_potion"] and Game.choices.size() == choices_before)
	# loaded choices must be playable
	Game.choose_node(0)
	if Game.current.type in ["battle", "elite", "boss"]:
		var b := Game.build_battle()
		assert(b.enemies.size() > 0)
	# finishing a run records meta and deletes the save
	Game.won = true
	Game.run_over = true
	Game.finish_run()
	assert(not Game.has_save())
	var m := Game.load_meta()
	assert(int(m.runs) == 1 and int(m.wins) == 1 and int(m.best_floor) == 5)
	DirAccess.remove_absolute(Game.meta_path)
	Game.persist = false
	print("save/load OK")

func _bot_runs(n: int) -> void:
	var wins := 0
	var floors := 0
	var deaths: Array[String] = []
	var acts := {}
	for s in n:
		Game.new_run(1000 + s)
		while not Game.run_over:
			var i := _choose(Game.choices)
			match Game.choose_node(i):
				"battle", "elite", "boss":
					var b := Game.build_battle()
					_fight(b)
					Game.end_battle(b)
					if Game.run_over:
						if not Game.won:
							deaths.append("%s@%d" % [Game.current.enemies[0], Game.floor_idx + 1])
						break
					if not Game.reward.boss_relics.is_empty():
						Game.add_relic(Game.reward.boss_relics[0])
					var pick := _best_card(Game.reward.cards)
					if pick != "":
						Game.claim_card(pick)
					Game.advance()
				"rest":
					var up := Game.upgradable_cards()
					if Game.hp > Game.max_hp * 0.6 and not up.is_empty():
						Game.upgrade_card(up[0])
					else:
						Game.rest_heal()
					Game.advance()
				"event":
					var ev: Dictionary = Data.events[Game.event_id]
					var opt: Dictionary = ev.options[Game.rng.randi_range(0, ev.options.size() - 1)]
					if int(opt.get("cost_gold", 0)) <= Game.gold:
						var r := Game.apply_option(opt)
						if r.pick == "upgrade" and not Game.upgradable_cards().is_empty():
							Game.upgrade_card(Game.upgradable_cards()[0])
						elif r.pick == "remove":
							Game.remove_card("strike")
					Game.advance()
				"shop":
					Game.buy_relic()
					Game.buy_potion(0)
					for k in Game.shop.cards.size():
						if PREF.find(Game.shop.cards[k].id) >= 0 and PREF.find(Game.shop.cards[k].id) < 8:
							Game.buy_card(k)
					Game.advance()
		assert(Game.hp >= 0 and Game.hp <= Game.max_hp)
		if Game.won:
			wins += 1
		floors += Game.floor_idx + 1
		acts[Game.act()] = int(acts.get(Game.act(), 0)) + 1
	assert(float(floors) / n > 8.0 and acts.size() > 1, "balance off: bot never leaves act 1")
	print("act reached ", acts)
	print("bot: wins %d/%d avg floor %.1f" % [wins, n, float(floors) / n])
	var tally := {}
	for d in deaths:
		tally[d.split("@")[0]] = int(tally.get(d.split("@")[0], 0)) + 1
	print("deaths ", tally)
	print("bot runs OK: %d/%d won, avg floor %.1f deaths %s" % [wins, n, float(floors) / n, deaths])

func _ui_screens() -> void:
	var main: Control = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	Game.new_run(7)
	Game.go("title_screen")
	await get_tree().process_frame
	Game.hex_mode = true
	Game.hex_act = -1
	Game.go("map_screen")   # redirects to the hextech choice
	await get_tree().process_frame
	await get_tree().process_frame
	assert(main.current.get_script().resource_path.ends_with("hextech_screen.gd"), "map redirects to hextech")
	main.current._reroll()
	Game.choose_hex(0)
	Game.hex_mode = false
	Game.go("map_screen")
	await get_tree().process_frame
	# battle: click through real buttons
	Game.choices = [{"type": "battle", "enemies": ["louse"]}]
	Game.choose_node(0)
	Game.go("battle_ui")
	await get_tree().process_frame
	var ui: Control = main.current
	assert(ui != null and ui.battle != null, "battle ui missing")
	Game.potions = ["fire_potion", "block_potion"] as Array[String]
	ui.battle.potions = Game.potions.duplicate()
	ui.refresh()
	ui._on_potion(1)  # block potion, no target
	assert(ui.battle.player.block >= 12)
	ui._on_card(0)
	ui._on_enemy(0)
	ui.battle.end_player_turn()
	await get_tree().process_frame
	# animated path (instant off): play a card + end turn, input is locked meanwhile
	ui.instant = false
	ui.battle.enemies[0].max_hp = 999
	ui.battle.enemies[0].hp = 999
	ui.battle.player.hp = ui.battle.player.max_hp
	ui.battle.energy = 3
	ui.battle.hand.insert(0, "strike")
	ui.refresh()
	ui._on_card(0)
	assert(ui.busy)
	ui._on_card(1)  # ignored while busy
	await ui.idle
	assert(not ui.busy)
	ui._on_end_turn()
	assert(ui.busy)
	await ui.idle
	assert(not ui.busy)
	ui.instant = true
	# finish the fight to reach reward
	_fight(ui.battle)
	await get_tree().process_frame
	assert(ui.next_btn.visible)
	ui._continue()
	await get_tree().process_frame
	Game.go("map_screen")
	await get_tree().process_frame
	Game.floor_idx = 5
	Game.make_choices()
	Game.current = {"type": "shop"}
	Game._make_shop()
	for screen in ["rest_screen", "shop_screen"]:
		Game.go(screen)
		await get_tree().process_frame
	Game.event_id = "smith"
	Game.go("event_screen")
	await get_tree().process_frame
	var evs: Control = main.current
	Game.gold = 100
	evs._choose(Data.events["smith"].options[0])
	await get_tree().process_frame
	assert(evs.pending_pick == "upgrade")
	Game.won = true
	Game.go("end_screen")
	await get_tree().process_frame
	print("ui screens OK")
