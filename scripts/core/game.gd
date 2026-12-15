extends Node
## Autoload "Game": state of one run (deck, hp, gold, map choices, rewards, shop). No UI here.

const ACT_LEN := 10
const ACTS := 3
const FLOORS := ACT_LEN * ACTS
const START_DECK: Array[String] = ["strike", "strike", "strike", "strike", "strike", "defend", "defend", "defend", "defend", "bash"]
const NORMAL_EARLY := [["jaw_worm"], ["cultist"], ["louse", "louse"], ["slime"]]
const NORMAL_LATE := [["spiker"], ["mad_gremlin", "mad_gremlin", "louse"], ["spiker", "mad_gremlin"], ["acid_slime", "louse"], ["looter"], ["acid_slime", "jaw_worm"], ["jaw_worm", "louse"], ["cultist", "louse"], ["slime", "louse", "louse"], ["slime", "jaw_worm"], ["jaw_worm", "slime"], ["fungi_beast", "fungi_beast"], ["fungi_beast", "cultist"]]
const NORMAL_2 := [["bandit_bear"], ["snake_plant"], ["shelled_parasite"], ["chosen"], ["slaver_blue", "slaver_red"], ["slaver_red", "bandit_bear"], ["acid_slime", "slaver_blue"], ["spiker", "shelled_parasite"], ["looter", "mad_gremlin", "mad_gremlin"]]
const NORMAL_3 := [["orb_walker"], ["darkling", "darkling"], ["writhing_mass"], ["repulsor", "repulsor", "spiker"], ["orb_walker", "repulsor"], ["darkling", "darkling", "darkling"], ["snake_plant", "darkling"], ["chosen", "repulsor"]]
const ELITES_ACT := [[["gremlin_nob"], ["sentinel"]], [["book_of_stabbing"], ["taskmaster"], ["slaver_blue", "slaver_red"]], [["nemesis"], ["giant_head"]]]
const BOSSES_ACT := [[["guardian"], ["slime_boss"]], [["bronze_automaton"], ["collector"]], [["awakened_one"], ["time_eater"]]]
const MAX_POTIONS := 3

func max_potions() -> int:
	return MAX_POTIONS + (2 if relics.has("potion_belt") else 0)
const NODE_NAMES := {"battle": "戰鬥", "elite": "精英", "rest": "休息", "shop": "商店", "event": "事件", "boss": "Boss"}

var main: Node
var rng := RandomNumberGenerator.new()
var deck: Array[String] = []
var relics: Array[String] = []
var potions: Array[String] = []
var hp: int = 80
var max_hp: int = 80
var gold: int = 99
var floor_idx: int = 0
var choices: Array = []
var current: Dictionary = {}
var reward: Dictionary = {}
var shop: Dictionary = {}
var run_over: bool = false
var won: bool = false
var ascension: int = 0  # 0..10: 1 enemies +10% hp, 2 enemies +1 dmg, 3 elites and bosses +30% hp, 4 start with 70 hp, 5 less gold
var event_id: String = ""
var persist: bool = true
# --- hextech mode: each act the player picks 1 of 3 hextechs, enemies of that act get 2 of the same tier ---
const HEX_TIERS := ["silver", "gold", "prismatic"]
const HEX_TIER_NAMES := {"silver": "銀", "gold": "金", "prismatic": "稜彩"}
var hex_mode: bool = true
var hextechs: Array[String] = []
var enemy_hex: Array[String] = []
var hex_act: int = -1          # act whose hextech choice is done
var hex_offer: Dictionary = {}  # {tier, options, rerolls}
var save_path: String = "user://save.json"
var meta_path: String = "user://meta.json"

func go(screen: String) -> void:
	if main:
		main.go(screen)

func new_run(seed_value: int = 0) -> void:
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	deck = START_DECK.duplicate()
	relics = ["burning_blood"]
	potions = []
	hp = 70 if ascension >= 4 else 80
	max_hp = hp
	gold = 60 if ascension >= 5 else 99
	floor_idx = 0
	act_map = []
	map_act = -1
	map_idx = -1
	map_path = []
	run_over = false
	won = false
	reward = {}
	shop = {}
	event_id = ""
	hextechs = []
	enemy_hex = []
	hex_act = -1
	hex_offer = {}
	make_choices()

func _to_strs(a: Array) -> Array[String]:
	var out: Array[String] = []
	for x in a:
		out.append(str(x))
	return out

func _pick(a: Array) -> Variant:
	return a[rng.randi_range(0, a.size() - 1)]

func act() -> int:
	return floor_idx / ACT_LEN

func local_floor() -> int:
	return floor_idx % ACT_LEN

func floor_text() -> String:
	return "第%d幕 %d/%d" % [act() + 1, local_floor() + 1, ACT_LEN]

func random_relics(n: int) -> Array[String]:
	var cands: Array[String] = []
	for id in Data.relics:
		if int(Data.relics[id].price) > 0 and not relics.has(id):
			cands.append(id)
	var out: Array[String] = []
	while out.size() < n and not cands.is_empty():
		var pick: String = _pick(cands)
		out.append(pick)
		cands.erase(pick)
	return out

const LANES := 4

var act_map: Array = []   # floors of nodes: {type, enemies?, lane, links:[idx in next floor]}
var map_act := -1         # which act act_map was generated for
var map_idx := -1         # index (within its floor) of the node the player last chose; -1 = none yet
var map_path: Array = []  # chosen idx per floor of this act (for drawing the trail)

func _node_type_pool(lf: int) -> Array[String]:
	var pool: Array[String] = ["battle", "battle", "battle"]
	if lf >= 2:
		pool.append_array(["rest", "shop", "event", "event"] as Array[String])
	if lf >= 3 or (act() > 0 and lf >= 2):
		pool.append_array(["elite", "elite"] as Array[String])
	return pool

func _make_node(t: String, lf: int, lane: int) -> Dictionary:
	var node := {"type": t, "lane": lane, "links": []}
	if t == "battle":
		if act() == 0:
			node["enemies"] = _pick(NORMAL_EARLY if lf < 4 else NORMAL_LATE)
		else:
			node["enemies"] = _pick(NORMAL_2 if act() == 1 else NORMAL_3)
	elif t == "elite":
		node["enemies"] = _pick(ELITES_ACT[act()])
	elif t == "boss":
		node["enemies"] = _pick(BOSSES_ACT[act()])
	return node

## Build this act's branching map: each floor has 2-3 nodes on 4 lanes, linked to nearby nodes of the next floor.
func _gen_map() -> void:
	act_map = []
	map_idx = -1
	map_path = []
	map_act = act()
	for lf in ACT_LEN:
		var floor_nodes: Array = []
		if lf == ACT_LEN - 1:
			floor_nodes.append(_make_node("boss", lf, 1))
		else:
			var lanes: Array = range(LANES)
			var n := 3 if lf == 0 else rng.randi_range(2, 3)
			if lf == ACT_LEN - 2:
				n = 2
			lanes.shuffle()
			lanes = lanes.slice(0, n)
			lanes.sort()
			for ln in lanes:
				var t := "battle"
				if lf == ACT_LEN - 2:
					t = "rest"
				elif lf > 0:
					t = str(_pick(_node_type_pool(lf)))
				floor_nodes.append(_make_node(t, lf, int(ln)))
		act_map.append(floor_nodes)
	for lf in ACT_LEN - 1:
		var cur: Array = act_map[lf]
		var nxt: Array = act_map[lf + 1]
		for node in cur:
			# link to the nearest-lane node(s) of the next floor
			var order: Array = range(nxt.size())
			order.sort_custom(func(x, y): return absi(int(nxt[x].lane) - int(node.lane)) < absi(int(nxt[y].lane) - int(node.lane)))
			node.links.append(order[0])
			if order.size() > 1 and rng.randf() < 0.45:
				node.links.append(order[1])
		# every next node needs an inbound link
		for j in nxt.size():
			var has_in := false
			for node in cur:
				if node.links.has(j):
					has_in = true
			if not has_in:
				var best: Dictionary = cur[0]
				for node in cur:
					if absi(int(node.lane) - int(nxt[j].lane)) < absi(int(best.lane) - int(nxt[j].lane)):
						best = node
				best.links.append(j)

func make_choices() -> void:
	var lf := local_floor()
	if map_act != act() or act_map.size() != ACT_LEN:
		_gen_map()
	choices = []
	var floor_nodes: Array = act_map[lf]
	var idxs: Array = range(floor_nodes.size())
	if lf > 0 and map_idx >= 0 and map_idx < act_map[lf - 1].size():
		idxs = act_map[lf - 1][map_idx].links
	for j in idxs:
		var node: Dictionary = floor_nodes[int(j)].duplicate(true)
		node["idx"] = int(j)
		choices.append(node)

func choose_node(i: int) -> String:
	current = choices[i]
	if current.has("idx"):
		map_idx = int(current.idx)
		map_path.resize(local_floor())
		map_path.append(map_idx)
	if current.type == "shop":
		_make_shop()
	elif current.type == "event":
		# ? room: mostly an event, sometimes an ambush or a hidden shop
		var roll := randf()
		if roll < 0.22:
			current = current.duplicate()
			current["type"] = "battle"
			current["enemies"] = _pick(NORMAL_EARLY if act() == 0 else (NORMAL_2 if act() == 1 else NORMAL_3))
		elif roll < 0.32:
			current = current.duplicate()
			current["type"] = "shop"
			_make_shop()
		else:
			event_id = str(_pick(Data.events.keys()))
	return current.type

## Hextech choice pending for the current act?
func needs_hex() -> bool:
	return hex_mode and hex_act != act()

func _hex_tier() -> String:
	var r := rng.randf()
	var w: Array = [[0.6, 0.3, 0.1], [0.45, 0.4, 0.15], [0.3, 0.45, 0.25]][clampi(act(), 0, 2)]
	if r < w[0]:
		return "silver"
	return "gold" if r < w[0] + w[1] else "prismatic"

func _hex_pool(side: String, tier: String, exclude: Array) -> Array:
	var out: Array = []
	for id in Data.hextech[side]:
		if Data.hextech[side][id].tier == tier and not exclude.has(id):
			out.append(id)
	return out

## Roll (or reroll) the 3 player options; the tier is kept on reroll.
func roll_hex(reroll: bool = false) -> void:
	if reroll:
		if hex_offer.is_empty() or int(hex_offer.rerolls) <= 0:
			return
		hex_offer.rerolls = int(hex_offer.rerolls) - 1
		hex_offer.options = _pick_many(_hex_pool("player", hex_offer.tier, hextechs), 3)
		return
	var tier := _hex_tier()
	hex_offer = {"tier": tier, "options": _pick_many(_hex_pool("player", tier, hextechs), 3), "rerolls": 1, "act": act()}
	enemy_hex = _to_strs(_pick_many(_hex_pool("enemy", tier, []), 2))

func hex_def(id: String) -> Dictionary:
	if Data.hextech.player.has(id):
		return Data.hextech.player[id]
	return Data.hextech.enemy.get(id, {})

## Take option i: one-off effects (max hp, gold, upgrades, relic, potions) apply now.
func choose_hex(i: int) -> Array[String]:
	var lines: Array[String] = []
	var id := str(hex_offer.options[i])
	hextechs.append(id)
	var fx: Dictionary = Data.hextech.player[id].fx
	if fx.has("max_hp"):
		max_hp += int(fx.max_hp)
		hp += int(fx.max_hp)
	if fx.has("gold"):
		gold += int(fx.gold)
	if fx.has("upgrade"):
		_upgrade_random(int(fx.upgrade))
	if fx.has("relic"):
		var r := random_relic()
		if r != "":
			add_relic(r)
			lines.append("獲得遺物：%s" % Data.relics[r].name)
	if fx.has("potions"):
		for k in int(fx.potions):
			if potions.size() < max_potions():
				potions.append(str(_pick(Data.potions.keys())))
	hex_act = act()
	hex_offer = {}
	save_run()
	return lines

## Sum of a numeric hextech field over the player's hextechs.
func hex_sum(key: String) -> int:
	var n := 0
	for id in hextechs:
		n += int(Data.hextech.player[id].fx.get(key, 0))
	return n

func build_battle() -> Battle:
	var b := Battle.new()
	b.hex = hextechs.duplicate()
	b.enemy_hex = enemy_hex.duplicate()
	b.setup(deck, _to_strs(current.enemies), 0, hp, max_hp, relics, potions)
	if ascension >= 1:
		for i in b.enemies.size():
			var m := 1.1
			if ascension >= 3 and current.type != "battle":
				m = 1.3
			b.enemies[i].max_hp = int(ceil(b.enemies[i].max_hp * m))
			b.enemies[i].hp = b.enemies[i].max_hp
	if ascension >= 2:
		b.enemy_dmg_bonus = 1
	return b

## Apply battle result to the run. Sets run_over if the player died or the boss fell.
func end_battle(b: Battle) -> void:
	hp = maxi(0, b.player.hp)
	potions = b.potions.duplicate()
	if hp <= 0:
		run_over = true
		won = false
		finish_run()
		return
	if relics.has("burning_blood"):
		hp = mini(max_hp, hp + 6)
	hp = mini(max_hp, hp + hex_sum("heal_after"))
	if relics.has("meat_on_bones") and hp <= max_hp / 2:
		hp = mini(max_hp, hp + 12)
	if current.type == "boss":
		if act() >= ACTS - 1:
			run_over = true
			won = true
			finish_run()
			return
		var bg := rng.randi_range(60, 80)
		gold += bg
		reward = {"gold": bg, "cards": reward_cards(3), "relic": "", "potion": "", "boss_relics": random_relics(3)}
		return
	var g := rng.randi_range(10, 20)
	var relic := ""
	if current.type == "elite":
		g = rng.randi_range(25, 35)
		relic = random_relic()
		if relic != "":
			add_relic(relic)
	gold += g
	var potion := ""
	if (current.type == "elite" or rng.randf() < 0.4) and potions.size() < max_potions():
		potion = str(_pick(Data.potions.keys()))
		potions.append(potion)
	reward = {"gold": g, "cards": reward_cards(3), "relic": relic, "potion": potion, "boss_relics": []}

func card_pool() -> Array[String]:
	var out: Array[String] = []
	for id in Data.cards:
		if Data.cards[id].rarity in ["common", "uncommon", "rare"] and not id.ends_with("+"):
			out.append(id)
	return out

func reward_cards(n: int) -> Array[String]:
	var pool := card_pool()
	var out: Array[String] = []
	while out.size() < n and not pool.is_empty():
		var roll := rng.randi_range(1, 100)
		var rarity := "common" if roll <= 60 else ("uncommon" if roll <= 95 else "rare")
		var cands: Array[String] = []
		for id in pool:
			if Data.cards[id].rarity == rarity:
				cands.append(id)
		if cands.is_empty():
			cands = pool
		var pick: String = _pick(cands)
		out.append(pick)
		pool.erase(pick)
	return out

func random_relic() -> String:
	var cands: Array[String] = []
	for id in Data.relics:
		if int(Data.relics[id].price) > 0 and not relics.has(id):
			cands.append(id)
	return "" if cands.is_empty() else str(_pick(cands))

func add_relic(id: String) -> void:
	relics.append(id)
	match id:
		"strawberry":
			max_hp += 7
			hp += 7
		"mango":
			max_hp += 14
			hp += 14
		"pear":
			max_hp += 10
			hp += 10
		"old_coin":
			gold += 300
		"whetstone":
			_upgrade_random(2, true)

func claim_card(id: String) -> void:
	deck.append(id)

## Move to the next floor (call after reward / rest / shop is finished).
func advance() -> void:
	floor_idx += 1
	if local_floor() == 0:
		hp = max_hp  # a new act begins: full heal
	make_choices()

func rest_heal() -> void:
	hp = mini(max_hp, hp + int(max_hp * 0.3) + (15 if relics.has("regal_pillow") else 0))

## Upgrade up to n random cards (attacks only if attacks_only).
func _upgrade_random(n: int, attacks_only: bool = false) -> void:
	for k in n:
		var c: Array[String] = []
		for id in upgradable_cards():
			if not attacks_only or Data.cards[id].type == "attack":
				c.append(id)
		if c.is_empty():
			return
		upgrade_card(str(_pick(c)))

func remove_card(id: String) -> void:
	deck.erase(id)

func card_price(id: String) -> int:
	var base: int = {"common": 50, "uncommon": 75, "rare": 150}.get(Data.cards[id].rarity, 50)
	return base + rng.randi_range(-5, 5)

func _make_shop() -> void:
	var stock: Array = []
	for id in reward_cards(5):
		stock.append({"id": id, "price": card_price(id), "sold": false})
	var rid := random_relic()
	var pstock: Array = []
	for pid in _pick_many(Data.potions.keys(), 2):
		pstock.append({"id": pid, "price": int(Data.potions[pid].price), "sold": false})
	shop = {"cards": stock, "potions": pstock, "relic": {"id": rid, "price": int(Data.relics[rid].price) if rid != "" else 0, "sold": rid == ""}, "remove_price": 75, "remove_used": false}

func _pick_many(a: Array, n: int) -> Array:
	var pool := a.duplicate()
	var out: Array = []
	while out.size() < n and not pool.is_empty():
		var x = _pick(pool)
		out.append(x)
		pool.erase(x)
	return out

func buy_potion(i: int) -> bool:
	var s: Dictionary = shop.potions[i]
	if s.sold or gold < int(s.price) or potions.size() >= max_potions():
		return false
	gold -= int(s.price)
	s.sold = true
	potions.append(s.id)
	return true

func buy_card(i: int) -> bool:
	var s: Dictionary = shop.cards[i]
	if s.sold or gold < int(s.price):
		return false
	gold -= int(s.price)
	s.sold = true
	deck.append(s.id)
	return true

func buy_relic() -> bool:
	var s: Dictionary = shop.relic
	if s.sold or gold < int(s.price):
		return false
	gold -= int(s.price)
	s.sold = true
	add_relic(s.id)
	return true

func buy_remove(id: String) -> bool:
	if shop.remove_used or gold < int(shop.remove_price):
		return false
	gold -= int(shop.remove_price)
	shop.remove_used = true
	deck.erase(id)
	return true

# ---- upgrades & events ----

func upgradable_cards() -> Array[String]:
	var out: Array[String] = []
	for id in deck:
		if Data.can_upgrade(id):
			out.append(id)
	return out

func upgrade_card(id: String) -> bool:
	var i := deck.find(id)
	if i < 0 or not Data.can_upgrade(id):
		return false
	deck[i] = id + "+"
	return true

## Apply one event option; returns {"text": result summary, "pick": "", "upgrade" or "remove"}.
func apply_option(opt: Dictionary) -> Dictionary:
	var lines: Array[String] = []
	if opt.has("cost_gold"):
		gold -= int(opt.cost_gold)
	if opt.has("gold"):
		gold += int(opt.gold)
		lines.append("獲得 %d 金幣" % int(opt.gold))
	if opt.has("max_hp"):
		max_hp += int(opt.max_hp)
		hp += int(opt.max_hp)
		lines.append("最大生命 +%d" % int(opt.max_hp))
	if opt.has("hp"):
		hp = clampi(hp + int(opt.hp), 1, max_hp)
		lines.append("失去 %d 生命" % -int(opt.hp))
	if opt.has("heal_pct"):
		var before := hp
		hp = mini(max_hp, hp + int(max_hp * float(opt.heal_pct)))
		lines.append("回復 %d 生命" % (hp - before))
	if opt.get("relic", false):
		var r := random_relic()
		if r != "":
			add_relic(r)
			lines.append("獲得遺物：%s" % Data.relics[r].name)
	if opt.has("curse"):
		deck.append(str(opt.curse))
		lines.append("獲得詛咒：%s" % Data.cards[opt.curse].name)
	if opt.has("upgrade_random"):
		_upgrade_random(int(opt.upgrade_random))
		lines.append("隨機升級了 %d 張牌" % int(opt.upgrade_random))
	if opt.get("card", false):
		var c: String = reward_cards(1)[0]
		deck.append(c)
		lines.append("獲得 %s" % Data.cards[c].name)
	return {"text": "\n".join(lines), "pick": opt.get("pick", "")}

# ---- save / meta ----

func has_save() -> bool:
	return FileAccess.file_exists(save_path)

func save_run() -> void:
	if not persist or run_over:
		return
	var d := {"v": 1, "deck": deck, "relics": relics, "potions": potions, "hp": hp, "max_hp": max_hp, "gold": gold, "floor": floor_idx, "asc": ascension, "choices": choices, "act_map": act_map, "map_act": map_act, "map_idx": map_idx, "map_path": map_path, "hex_mode": hex_mode, "hex": hextechs, "enemy_hex": enemy_hex, "hex_act": hex_act, "hex_offer": hex_offer}
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))

func load_save() -> bool:
	if not has_save():
		return false
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not (parsed is Dictionary) or int(parsed.get("v", 0)) != 1:
		return false
	var d: Dictionary = parsed
	for id in d.deck:
		if not Data.cards.has(id):
			return false
	rng.randomize()
	deck = _to_strs(d.deck)
	relics = _to_strs(d.relics)
	potions = _to_strs(d.potions)
	hp = int(d.hp)
	max_hp = int(d.max_hp)
	gold = int(d.gold)
	floor_idx = int(d.floor)
	ascension = int(d.get("asc", 0))
	choices = d.choices
	act_map = d.get("act_map", [])
	map_act = int(d.get("map_act", -1))
	map_idx = int(d.get("map_idx", -1))
	map_path = d.get("map_path", [])
	hex_mode = bool(d.get("hex_mode", false))
	hextechs = _to_strs(d.get("hex", []))
	enemy_hex = _to_strs(d.get("enemy_hex", []))
	hex_act = int(d.get("hex_act", -1 if hex_mode else 99))
	hex_offer = d.get("hex_offer", {})
	if not hex_mode:
		hex_act = 99
	if act_map.size() != ACT_LEN or map_act != act():
		act_map = []
		map_act = -1
	run_over = false
	won = false
	shop = {}
	reward = {}
	return true

func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(save_path)

func load_meta() -> Dictionary:
	var d := {"runs": 0, "wins": 0, "best_floor": 0, "muted": false}
	if FileAccess.file_exists(meta_path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
		if parsed is Dictionary:
			d.merge(parsed, true)
	return d

func save_meta(d: Dictionary) -> void:
	if not persist:
		return
	var f := FileAccess.open(meta_path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))

func finish_run() -> void:
	if not persist:
		return
	delete_save()
	var m := load_meta()
	m.runs = int(m.runs) + 1
	if won:
		m.wins = int(m.wins) + 1
	m.best_floor = maxi(int(m.best_floor), floor_idx + 1)
	if won and ascension >= int(m.get("max_ascension", 0)) and ascension < 10:
		m.max_ascension = ascension + 1
	save_meta(m)
