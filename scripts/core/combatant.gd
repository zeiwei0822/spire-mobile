class_name Combatant
extends RefCounted
## Player or enemy: HP, block and status effects.

signal changed

var name: String
var max_hp: int
var hp: int
var block: int = 0
var statuses: Dictionary = {}  # status id -> stacks

func _init(p_name: String, p_max_hp: int) -> void:
	name = p_name
	max_hp = p_max_hp
	hp = p_max_hp

func is_dead() -> bool:
	return hp <= 0

func stacks(id: String) -> int:
	return statuses.get(id, 0)

const DEBUFFS := ["weak", "vulnerable", "frail", "poison", "strength_down"]

func add_status(id: String, amount: int) -> void:
	if stacks("artifact") > 0 and (id in DEBUFFS or ((id == "strength" or id == "dexterity") and amount < 0)) and amount != 0:
		statuses["artifact"] -= 1
		if statuses["artifact"] <= 0:
			statuses.erase("artifact")
		changed.emit()
		return
	statuses[id] = stacks(id) + amount
	changed.emit()

## Damage a card/attack would deal from `source` to `self` (strength, weak, vulnerable).
func calc_damage(base: int, source: Combatant) -> int:
	var d := float(base + source.stacks("strength"))
	if source.stacks("weak") > 0:
		d *= 0.75
	if stacks("vulnerable") > 0:
		d *= 1.5
	return maxi(0, int(d))

## Block a card/effect would give (dexterity, frail).
func calc_block(base: int) -> int:
	var d := float(base + stacks("dexterity"))
	if stacks("frail") > 0:
		d *= 0.75
	return maxi(0, int(d))

func take_damage(amount: int) -> void:
	var absorbed := mini(block, amount)
	block -= absorbed
	hp = maxi(0, hp - (amount - absorbed))
	changed.emit()

func gain_block(amount: int) -> void:
	block += amount
	changed.emit()

## Called at the start of this combatant's turn.
func start_turn() -> void:
	if stacks("barricade") == 0:
		block = 0
	if stacks("poison") > 0:
		hp = maxi(0, hp - stacks("poison"))
		statuses["poison"] -= 1
		if statuses["poison"] <= 0:
			statuses.erase("poison")
	changed.emit()

## Called at the end of this combatant's turn: tick down debuffs.
func end_turn() -> void:
	for id in ["weak", "vulnerable", "frail"]:
		if stacks(id) > 0:
			statuses[id] -= 1
			if statuses[id] <= 0:
				statuses.erase(id)
	if stacks("strength_down") > 0:
		add_status("strength", -stacks("strength_down"))
		statuses.erase("strength_down")
	if stacks("ritual") > 0:
		add_status("strength", stacks("ritual"))
	changed.emit()
