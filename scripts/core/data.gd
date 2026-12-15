extends Node
## Autoload "Data": loads card/enemy/relic/potion/event definitions from JSON.
## Every card with an "upgrade" block also gets a generated "<id>+" entry.

const STATUS_NAMES := {"strength": "力量", "vulnerable": "易傷", "weak": "虛弱", "ritual": "儀式", "poison": "中毒", "dexterity": "敏捷", "frail": "脆弱", "metallicize": "金屬化", "thorns": "荊棘", "barricade": "壁壘", "feel_no_pain": "無痛", "combust": "燃燒", "brutality": "暴行", "strength_down": "力量衰退", "dark_embrace": "黑暗擁抱", "juggernaut": "勢不可擋", "double_tap": "雙發", "rage": "狂怒", "berserk": "狂暴", "rupture": "破裂", "corruption": "腐化", "artifact": "人工製品"}
const TYPE_NAMES := {"attack": "攻擊", "skill": "技能", "power": "能力", "status": "狀態", "curse": "詛咒"}

var cards: Dictionary = {}
var enemies: Dictionary = {}
var relics: Dictionary = {}
var potions: Dictionary = {}
var events: Dictionary = {}
var hextech: Dictionary = {}   # {player: {id: def}, enemy: {id: def}}

func _ready() -> void:
	cards = _load_json("res://data/cards.json")
	enemies = _load_json("res://data/enemies.json")
	relics = _load_json("res://data/relics.json")
	potions = _load_json("res://data/potions.json")
	events = _load_json("res://data/events.json")
	hextech = _load_json("res://data/hextech.json")
	_make_upgrades()

func _load_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("Cannot open %s" % path)
		return {}
	var parsed = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}

func _make_upgrades() -> void:
	for id in cards.keys():
		var def: Dictionary = cards[id]
		if not def.has("upgrade"):
			continue
		var up: Dictionary = def.duplicate(true)
		up.erase("upgrade")
		for k in def.upgrade:
			up[k] = def.upgrade[k]
		up.name = def.name + "+"
		up.upgraded = true
		cards[id + "+"] = up

func can_upgrade(id: String) -> bool:
	return cards.has(id + "+")

func status_name(id: String) -> String:
	return STATUS_NAMES.get(id, id)

func effects_text(effects: Array, target: String) -> String:
	var all: bool = target == "all_enemies"
	var parts: Array[String] = []
	for fx in effects:
		match fx.op:
			"damage":
				if fx.get("x", false):
					parts.append("對全體造成 %d 傷害 X 次" % int(fx.amount))
					continue
				if fx.has("per_strike"):
					parts.append("造成 %d 傷害，牌組每有一張打擊 +%d" % [int(fx.amount), int(fx.per_strike)])
					continue
				if target == "random_enemy":
					parts.append("隨機敵人造成 %d 傷害 ×%d" % [int(fx.amount), int(fx.get("hits", 1))])
					continue
				if fx.get("lifesteal", false):
					parts.append("對全體造成 %d 傷害，回復等量生命" % int(fx.amount))
					continue
				if fx.get("from", "") == "block":
					parts.append("造成等同格擋的傷害")
					continue
				parts.append("%s造成 %d 傷害%s" % ["對全體" if all else "", int(fx.amount), " ×%d" % int(fx.hits) if int(fx.get("hits", 1)) > 1 else ""])
			"energy":
				parts.append("獲得 %d 能量" % int(fx.amount))
			"upgrade_hand":
				parts.append("升級手牌中的 %s" % ("全部牌" if int(fx.get("count", 1)) > 1 else "一張牌"))
			"second_wind":
				parts.append("消耗手牌中所有非攻擊牌，每張獲得 %d 格擋" % int(fx.amount))
			"fiend_fire":
				parts.append("消耗全部手牌，每張造成 %d 傷害" % int(fx.amount))
			"spot_weakness":
				parts.append("若敵人意圖攻擊，獲得 %d 力量" % int(fx.amount))
			"double_block":
				parts.append("格擋翻倍")
			"pick":
				var src := "棄牌堆" if fx.get("from", "hand") == "discard" else "手牌"
				var act := "放到抽牌堆頂" if fx.get("to", "draw_top") == "draw_top" else "消耗"
				parts.append("選擇%s中的一張牌%s%s" % [src, act, "，抽 %d 張牌" % int(fx.then_draw) if int(fx.get("then_draw", 0)) > 0 else ""])
			"dropkick":
				parts.append("若敵人易傷，獲得 1 能量並抽 1 張牌")
			"double_status":
				parts.append("%s翻倍" % status_name(fx.status))
			"add_hand":
				parts.append("將 %d 張%s加入手牌" % [int(fx.get("count", 1)), cards[fx.card].name])
			"lose_hp":
				parts.append("失去 %d 生命" % int(fx.amount))
			"add_card":
				parts.append("將一張%s加入棄牌堆" % cards[fx.card].name)
			"block":
				parts.append("獲得 %d 格擋" % int(fx.amount))
			"draw":
				parts.append("抽 %d 張牌" % int(fx.amount))
			"heal":
				parts.append("回復 %d 生命" % int(fx.amount))
			"apply":
				var who := "自身" if target == "self" else ("全體" if all else "")
				parts.append("%s%s +%d" % [who, status_name(fx.status), int(fx.amount)])
	return "，".join(parts)

func card_text(id: String) -> String:
	var d: Dictionary = cards[id]
	var s := effects_text(d.effects, d.target)
	var kw: Array[String] = []
	if d.get("end_turn_damage", 0) > 0:
		kw.append("回合結束時若在手牌，受到 %d 傷害" % int(d.end_turn_damage))
	if d.get("unplayable", false):
		kw.append("無法打出")
	if d.get("innate", false):
		kw.append("固有")
	if d.get("ethereal", false):
		kw.append("虛無")
	if d.get("retain", false):
		kw.append("保留")
	if d.get("exhaust", false):
		kw.append("消耗")
	if not kw.is_empty():
		s += ("\n" if s != "" else "") + "，".join(kw)
	return s

func potion_text(id: String) -> String:
	return effects_text(potions[id].effects, potions[id].target)
