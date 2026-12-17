extends RefCounted

const EffectExecutor = preload("res://scripts/combat/effect_executor.gd")
const EffectConditions = preload("res://scripts/combat/effect_conditions.gd")
const PASSIVE_ONLY_EFFECTS := [
	"damage_bonus_percent", "flat_damage_bonus", "flat_block_bonus",
	"consumable_damage_bonus_percent", "repeat_consumable_damage", "crit_chance_percent",
]


static func trigger(game: Control, trigger_name: String, extra_context: Dictionary = {}) -> void:
	var executor := EffectExecutor.new()
	for slot in game.SLOT_NAMES:
		var augment: Dictionary = game.loadout.get(slot, {})
		for passive_index in range(augment.get("passives", []).size()):
			var passive: Dictionary = augment["passives"][passive_index]
			if String(passive.get("trigger", "")) != trigger_name:
				continue
			if _effects_are_passive_only(passive.get("effects", [])):
				continue
			var passive_key := "%s:%d:%s" % [slot, passive_index, trigger_name]
			if bool(passive.get("once_per_run", false)) and game.once_per_run_passives.has(_run_key(augment, trigger_name)):
				continue
			if bool(passive.get("once_per_combat", false)) and game.passive_triggers.has(passive_key):
				continue
			if bool(passive.get("once_per_turn", false)) and game.passive_turn_triggers.has(passive_key):
				continue
			if game.passive_processing.has(passive_key):
				continue
			var context: Dictionary = game._effect_context(String(augment.get("name", "Passive")))
			context.merge(extra_context, true)
			if not EffectConditions.passes(context, passive.get("condition", {})):
				continue
			game.passive_processing[passive_key] = true
			if not executor.execute(passive.get("effects", []), context):
				game.passive_processing.erase(passive_key)
				return
			game.passive_processing.erase(passive_key)
			if bool(passive.get("once_per_run", false)):
				game.once_per_run_passives[_run_key(augment, trigger_name)] = true
			if bool(passive.get("once_per_combat", false)):
				game.passive_triggers[passive_key] = true
			if bool(passive.get("once_per_turn", false)):
				game.passive_turn_triggers[passive_key] = true


static func damage_bonus_percent(game: Control, target_index: int) -> int:
	var bonus := 0
	var context: Dictionary = game._effect_context("Passive")
	context["target_index"] = target_index
	for slot in game.SLOT_NAMES:
		var augment: Dictionary = game.loadout.get(slot, {})
		for passive in augment.get("passives", []):
			if String(passive.get("trigger", "")) != "damage":
				continue
			for effect in passive.get("effects", []):
				if String(effect.get("type", "")) == "damage_bonus_percent" and EffectConditions.passes(context, effect.get("condition", {})):
					bonus += int(effect.get("amount", 0))
	return bonus


static func flat_damage_bonus(game: Control, target_index: int) -> int:
	var bonus := 0
	var context: Dictionary = game._effect_context("Passive")
	context["target_index"] = target_index
	for slot in game.SLOT_NAMES:
		var augment: Dictionary = game.loadout.get(slot, {})
		for passive_index in range(augment.get("passives", []).size()):
			var passive: Dictionary = augment["passives"][passive_index]
			if String(passive.get("trigger", "")) != "damage":
				continue
			for effect_index in range(passive.get("effects", []).size()):
				var effect: Dictionary = passive["effects"][effect_index]
				if String(effect.get("type", "")) != "flat_damage_bonus" or not EffectConditions.passes(context, effect.get("condition", {})):
					continue
				var once_key := "damage:%s:%d:%d" % [slot, passive_index, effect_index]
				if bool(effect.get("once_per_turn", false)) and not _once_per_turn_available(game, once_key):
					continue
				var amount := int(effect.get("amount", 0))
				if int(effect.get("amount_per_attack", 0)) > 0:
					amount += mini(
						int(effect.get("max_amount", 999)),
						int(game.player.get("attacks_this_turn", 0)) * int(effect["amount_per_attack"])
					)
				bonus += amount
				if bool(effect.get("once_per_turn", false)):
					_consume_once_per_turn(game, once_key)
	return bonus


static func flat_block_bonus(game: Control, from_defensive_ability: bool) -> int:
	if not from_defensive_ability:
		return 0
	var bonus := 0
	var context: Dictionary = game._effect_context("Passive")
	for slot in game.SLOT_NAMES:
		var augment: Dictionary = game.loadout.get(slot, {})
		for passive_index in range(augment.get("passives", []).size()):
			var passive: Dictionary = augment["passives"][passive_index]
			if String(passive.get("trigger", "")) != "block":
				continue
			for effect_index in range(passive.get("effects", []).size()):
				var effect: Dictionary = passive["effects"][effect_index]
				if String(effect.get("type", "")) != "flat_block_bonus" or not EffectConditions.passes(context, effect.get("condition", {})):
					continue
				var once_key := "block:%s:%d:%d" % [slot, passive_index, effect_index]
				if bool(effect.get("once_per_turn", false)) and game.passive_turn_triggers.has(once_key):
					continue
				bonus += int(effect.get("amount", 0))
				if bool(effect.get("once_per_turn", false)):
					game.passive_turn_triggers[once_key] = true
	return bonus


static func damage_block_bonus(game: Control) -> int:
	var bonus := 0
	var context: Dictionary = game._effect_context("Passive")
	for slot in game.SLOT_NAMES:
		var augment: Dictionary = game.loadout.get(slot, {})
		for passive_index in range(augment.get("passives", []).size()):
			var passive: Dictionary = augment["passives"][passive_index]
			if String(passive.get("trigger", "")) != "damage":
				continue
			for effect_index in range(passive.get("effects", []).size()):
				var effect: Dictionary = passive["effects"][effect_index]
				if String(effect.get("type", "")) != "flat_block_bonus" or not EffectConditions.passes(context, effect.get("condition", {})):
					continue
				var once_key := "damage_block:%s:%d:%d" % [slot, passive_index, effect_index]
				if bool(effect.get("once_per_turn", false)) and game.passive_turn_triggers.has(once_key):
					continue
				bonus += int(effect.get("amount", 0))
				if bool(effect.get("once_per_turn", false)):
					game.passive_turn_triggers[once_key] = true
	return bonus


static func critical_chance_bonus(game: Control, target_index: int) -> int:
	var bonus := 0
	var context: Dictionary = game._effect_context("Passive")
	context["target_index"] = target_index
	for slot in game.SLOT_NAMES:
		var augment: Dictionary = game.loadout.get(slot, {})
		for passive in augment.get("passives", []):
			if String(passive.get("trigger", "")) != "damage":
				continue
			for effect in passive.get("effects", []):
				if String(effect.get("type", "")) == "crit_chance_percent" and EffectConditions.passes(context, effect.get("condition", {})):
					bonus += int(effect.get("amount", 0))
	return bonus


static func consumable_damage_modifiers(game: Control) -> Dictionary:
	var modifiers := {"bonus_percent": 0, "repeat_percent": 0}
	for slot in game.SLOT_NAMES:
		var augment: Dictionary = game.loadout.get(slot, {})
		for passive_index in range(augment.get("passives", []).size()):
			var passive: Dictionary = augment["passives"][passive_index]
			if String(passive.get("trigger", "")) != "consumable_damage":
				continue
			var key := "%s:%d:consumable_damage" % [slot, passive_index]
			if bool(passive.get("once_per_combat", false)) and game.passive_triggers.has(key):
				continue
			if bool(passive.get("once_per_run", false)) and game.once_per_run_passives.has(_run_key(augment, "consumable_damage")):
				continue
			for effect in passive.get("effects", []):
				match String(effect.get("type", "")):
					"consumable_damage_bonus_percent":
						modifiers["bonus_percent"] = int(modifiers["bonus_percent"]) + int(effect.get("amount", 0))
					"repeat_consumable_damage":
						modifiers["repeat_percent"] = maxi(int(modifiers["repeat_percent"]), int(effect.get("percent", 0)))
			if bool(passive.get("once_per_combat", false)):
				game.passive_triggers[key] = true
			if bool(passive.get("once_per_run", false)):
				game.once_per_run_passives[_run_key(augment, "consumable_damage")] = true
	return modifiers


static func _once_per_turn_available(game: Control, key: String) -> bool:
	var current_use := "%d:%d" % [int(game.turn_number), int(game.damage_action_id)]
	var previous_use := String(game.passive_effect_turn_uses.get(key, ""))
	return previous_use.is_empty() or previous_use == current_use


static func _consume_once_per_turn(game: Control, key: String) -> void:
	game.passive_effect_turn_uses[key] = "%d:%d" % [int(game.turn_number), int(game.damage_action_id)]


static func _run_key(augment: Dictionary, trigger_name: String) -> String:
	return "%s:%s" % [String(augment.get("name", "")), trigger_name]


static func _effects_are_passive_only(effects: Array) -> bool:
	if effects.is_empty():
		return false
	for effect in effects:
		if not effect is Dictionary or not PASSIVE_ONLY_EFFECTS.has(String(effect.get("type", ""))):
			return false
	return true
