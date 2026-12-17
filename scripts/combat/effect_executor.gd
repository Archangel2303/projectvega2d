extends RefCounted

const DamageHandler = preload("res://scripts/combat/damage_effect_handler.gd")
const StatHandler = preload("res://scripts/combat/stat_effect_handler.gd")
const StatusHandler = preload("res://scripts/combat/status_effect_handler.gd")
const UtilityHandler = preload("res://scripts/combat/utility_effect_handler.gd")
const EffectConditions = preload("res://scripts/combat/effect_conditions.gd")
const AugmentEffectHandler = preload("res://scripts/combat/augment_effect_handler.gd")

var handlers: Dictionary = {}


func _init() -> void:
	var damage := DamageHandler.new()
	var stats := StatHandler.new()
	var statuses := StatusHandler.new()
	var utility := UtilityHandler.new()
	var augment_effects := AugmentEffectHandler.new()
	var augment_effect_types := [
		"block_to_damage", "block_from_missing_hp_percent", "self_damage_percent_current",
		"damage_if_target_was_hacked", "repeat_damage_to_hacked", "damage_from_block_gained",
		"block_per_kill", "store_block_retaliation", "consume_hacked_choice", "next_attack_damage_bonus_percent",
		"next_attack_damage_flat", "next_block_bonus_percent", "next_hack_damage_bonus_percent",
		"next_hack_damage_from_block", "focus_if_next_hack_hits", "reduce_next_attack_damage",
		"stun_or_boss_reduction", "arm_attack_redirect", "arm_hacked_consumable_bonus",
		"arm_consumable_modifier", "consume_damage_consumable", "create_scrap_charge",
		"scrap_charge_choice", "reduce_selected_cooldown", "reduce_regular_cooldowns",
		"reset_regular_cooldowns", "reduce_next_overdrive_cooldown", "empower_next_overdrive",
		"deploy_combat_drone", "deploy_drones_to_capacity", "command_drones",
		"repair_drone", "repair_and_empower_drone", "support_drones", "fuse_drones",
		"skyfall_drones", "hack_attackers_this_turn", "grant_common_consumable",
		"damage_if_target_was_hacked", "damage_from_block_gained", "block_per_kill",
	]
	handlers = {
		"damage": damage,
		"block": stats,
		"heal": stats,
		"heal_max_hp_percent": stats,
		"heal_missing_hp_percent": stats,
		"heal_target": stats,
		"focus": stats,
		"damage_buff": stats,
		"self_damage": stats,
		"corruption": stats,
		"turn_end_damage": stats,
		"apply_status": statuses,
		"reduce_all_cooldowns": utility,
		"reset_all_cooldowns": utility,
		"deploy_drone": utility,
		"refresh_used_consumables": utility,
	}
	for effect_type in augment_effect_types:
		handlers[effect_type] = augment_effects


func execute(effects: Array, context: Dictionary) -> bool:
	for effect in effects:
		if not effect is Dictionary:
			push_error("Combat ability effect entries must be Dictionaries.")
			return false
		var condition: Dictionary = effect.get("condition", {})
		if not EffectConditions.passes(context, condition):
			continue
		var effect_type := String(effect.get("type", ""))
		if not handlers.has(effect_type):
			push_error("No effect handler registered for type: %s" % effect_type)
			return false
		var handler: Object = handlers[effect_type]
		handler.call("execute", context, effect)
	return true


static func supports(effect_type: String) -> bool:
	return [
		"damage", "block", "heal", "heal_target", "focus", "damage_buff", "self_damage",
		"heal_max_hp_percent", "heal_missing_hp_percent", "corruption", "turn_end_damage", "apply_status", "reduce_all_cooldowns",
		"reset_all_cooldowns", "deploy_drone", "refresh_used_consumables",
	].has(effect_type) or [
		"block_to_damage", "block_from_missing_hp_percent", "self_damage_percent_current",
		"damage_if_target_was_hacked", "repeat_damage_to_hacked", "damage_from_block_gained",
		"block_per_kill", "store_block_retaliation", "consume_hacked_choice", "next_attack_damage_bonus_percent",
		"next_attack_damage_flat", "next_block_bonus_percent", "next_hack_damage_bonus_percent",
		"next_hack_damage_from_block", "focus_if_next_hack_hits", "reduce_next_attack_damage",
		"stun_or_boss_reduction", "arm_attack_redirect", "arm_hacked_consumable_bonus",
		"arm_consumable_modifier", "consume_damage_consumable", "create_scrap_charge",
		"scrap_charge_choice", "reduce_selected_cooldown", "reduce_regular_cooldowns",
		"reset_regular_cooldowns", "reduce_next_overdrive_cooldown", "empower_next_overdrive",
		"deploy_combat_drone", "deploy_drones_to_capacity", "command_drones",
		"repair_drone", "repair_and_empower_drone", "support_drones", "fuse_drones",
		"skyfall_drones", "hack_attackers_this_turn", "grant_common_consumable",
	].has(effect_type)
