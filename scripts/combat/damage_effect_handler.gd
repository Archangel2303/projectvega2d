extends RefCounted


func execute(context: Dictionary, effect: Dictionary) -> void:
	var game: Control = context["game"]
	var callback: Callable = context["damage_target"]
	var amount := int(effect.get("amount", 0))
	var echo_bonus := int(context.get("echo_damage_bonus_percent", 0))
	if echo_bonus > 0:
		amount = roundi(float(amount) * (1.0 + float(echo_bonus) / 100.0))
	var multiplier_if: Dictionary = effect.get("multiplier_if", {})
	if not multiplier_if.is_empty() and EffectConditions.passes(context, multiplier_if.get("condition", {})):
		amount *= int(multiplier_if.get("multiplier", 1))
	var status_bonus: Dictionary = effect.get("bonus_if_target_status", {})
	var target_mode := String(effect.get("target", "selected"))
	var pierce_percent := int(effect.get("block_pierce_percent", 0))
	var damage_type := String(effect.get("damage_type", "aoe" if target_mode == "all" else "physical"))
	if target_mode == "all":
		for index in range(game.enemies.size()):
			if int(game.enemies[index]["hp"]) > 0:
				var final_amount := amount + _status_bonus(game.enemies[index], status_bonus)
				final_amount = _scale_damage(context, final_amount)
				final_amount = StatusEffectHandler.critical_damage(game, final_amount)
				callback.call(final_amount, pierce_percent, index, damage_type)
	else:
		var target_index := int(game.get("selected_target"))
		if target_index >= 0 and target_index < game.enemies.size():
			var final_amount := amount + _status_bonus(game.enemies[target_index], status_bonus)
			final_amount = _scale_damage(context, final_amount)
			final_amount = StatusEffectHandler.critical_damage(game, final_amount)
			if bool(context.get("misfire_self_target", false)):
				context["take_damage"].call(final_amount, true)
			else:
				callback.call(final_amount, pierce_percent, target_index, damage_type)


func _scale_damage(context: Dictionary, amount: int) -> int:
	var bonus := int(context.get("overdrive_damage_bonus_percent", 0))
	bonus += int(context.get("next_skill_damage_bonus_percent", 0))
	var scaled := float(amount) * (1.0 + float(bonus) / 100.0)
	if bool(context.get("misfire_partial", false)):
		scaled *= 0.5
	return maxi(1, roundi(scaled))


func _status_bonus(target: Dictionary, bonus: Dictionary) -> int:
	if bonus.is_empty():
		return 0
	var status := String(bonus.get("status", ""))
	if status.is_empty() or int(target.get(status, 0)) <= 0:
		return 0
	return int(bonus.get("amount", 0))


const EffectConditions = preload("res://scripts/combat/effect_conditions.gd")
const StatusEffectHandler = preload("res://scripts/combat/status_effect_handler.gd")
