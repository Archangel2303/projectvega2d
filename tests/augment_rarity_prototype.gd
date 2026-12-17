extends SceneTree

const FloorData = preload("res://scripts/floor_one_data.gd")

const COMMON_ONLY_CAPS := {"Common": 1}
const TIERED_CAPS := {"Common": 1, "Uncommon": 2, "Rare": 3}


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var catalog_counts := {"Common": 0, "Uncommon": 0, "Rare": 0}
	var current_total := 0
	for augment in FloorData.augments():
		var rarity := String(augment.get("rarity", ""))
		if not catalog_counts.has(rarity):
			push_error("Unexpected augment rarity in prototype: %s." % rarity)
			quit(1)
			return
		var ability_count: int = augment.get("abilities", []).size()
		catalog_counts[rarity] += ability_count
		current_total += ability_count

	var common_only_total := _prototype_total(COMMON_ONLY_CAPS)
	var tiered_total := _prototype_total(TIERED_CAPS)
	print("Augment rarity ability-count prototype (regular abilities capped; Herculean/Overdrive additive)")
	print("Rarity     Current   Common-only cap   Tiered cap")
	for rarity in ["Common", "Uncommon", "Rare"]:
		var current_count: int = catalog_counts[rarity]
		var common_only_count := _prototype_rarity_total(rarity, COMMON_ONLY_CAPS)
		var tiered_count := _prototype_rarity_total(rarity, TIERED_CAPS)
		print("%-10s %-9d %-16d %d" % [rarity, current_count, common_only_count, tiered_count])
	print("TOTAL      %-9d %-16d %d" % [current_total, common_only_total, tiered_total])
	print("Three acquired Common augments: 6 regular actions versus 3 at the Common cap; special moves remain additive.")

	if FloorData.augments().size() != 48 or current_total != 130 or common_only_total != 116 or tiered_total != 116:
		push_error(
			"Catalog or prototype totals changed unexpectedly: augments=%d current=%d common-only=%d tiered=%d."
			% [FloorData.augments().size(), current_total, common_only_total, tiered_total]
		)
		quit(1)
		return
	quit()


func _prototype_total(caps: Dictionary) -> int:
	var total := 0
	for augment in FloorData.augments():
		total += _augment_prototype_count(augment, caps)
	return total


func _prototype_rarity_total(rarity: String, caps: Dictionary) -> int:
	var total := 0
	for augment in FloorData.augments():
		if String(augment.get("rarity", "")) == rarity:
			total += _augment_prototype_count(augment, caps)
	return total


func _augment_prototype_count(augment: Dictionary, caps: Dictionary) -> int:
	var abilities: Array = augment.get("abilities", [])
	if not caps.has(String(augment.get("rarity", ""))):
		return abilities.size()
	var cap := int(caps[String(augment["rarity"])])
	var special_count := 0
	var regular_count := 0
	for ability in abilities:
		if bool(ability.get("herculean", false)) or bool(ability.get("overdrive", false)):
			special_count += 1
		else:
			regular_count += 1
	return special_count + mini(cap, regular_count)
