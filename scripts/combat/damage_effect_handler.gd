extends RefCounted


func execute(context: Dictionary, effect: Dictionary) -> void:
	var game: Control = context["game"]
	var callback: Callable = context["damage_target"]
	var amount := int(effect.get("amount", 0))
	if amount <= 0:
		return
	var target_mode := String(effect.get("target", "selected"))
	var split_total := bool(effect.get("split_total", false))
	var consumable_modifiers_available := bool(context.get("is_consumable", false)) and not bool(context.get("consumable_damage_modifiers_used", false))
	var consumable_bonus_pool := 0
	if consumable_modifiers_available:
		consumable_bonus_pool = int(context.get("consumable_bonus_damage", 0))
		consumable_bonus_pool += floori(float(amount) * float(context.get("consumable_damage_bonus_percent", 0)) / 100.0)
		if target_mode != "all" or split_total:
			amount += consumable_bonus_pool
	var echo_bonus := int(context.get("echo_damage_bonus_percent", 0))
	if echo_bonus > 0:
		amount = roundi(float(amount) * (1.0 + float(echo_bonus) / 100.0))
	var multiplier_if: Dictionary = effect.get("multiplier_if", {})
	if not multiplier_if.is_empty() and EffectConditions.passes(context, multiplier_if.get("condition", {})):
		amount *= int(multiplier_if.get("multiplier", 1))
	var status_bonus: Dictionary = effect.get("bonus_if_target_status", {})
	var pierce_percent := int(effect.get("block_pierce_percent", 0))
	if consumable_modifiers_available:
		pierce_percent += int(context.get("consumable_block_pierce_percent", 0))
	var damage_type := String(effect.get("damage_type", "aoe" if target_mode == "all" else "physical"))
	var living_count := 0
	var hacked_indices_before: Array = context.get("hacked_enemy_indices_before_action", [])
	var hacked_count_before := hacked_indices_before.size()
	for enemy in game.enemies:
		if int(enemy.get("hp", 0)) > 0:
			living_count += 1
	if target_mode == "all":
		var damage_per_target := floori(float(amount) / float(maxi(1, living_count))) if split_total else amount
		var remainder := amount % maxi(1, living_count) if split_total else 0
		var consumable_bonus := consumable_bonus_pool if not split_total else 0
		var consumable_bonus_per_target := floori(float(consumable_bonus) / float(maxi(1, living_count)))
		var consumable_bonus_remainder := consumable_bonus % maxi(1, living_count)
		for index in range(game.enemies.size()):
			if int(game.enemies[index]["hp"]) > 0:
				var final_amount := damage_per_target + _status_bonus(game.enemies[index], status_bonus)
				final_amount += consumable_bonus_per_target
				if consumable_bonus_remainder > 0:
					final_amount += 1
					consumable_bonus_remainder -= 1
				if split_total and remainder > 0:
					final_amount += 1
					remainder -= 1
				final_amount += _conditional_bonus(context, effect, game.enemies[index], index)
				if bool(effect.get("repeat_per_hacked_enemy_before", false)):
					var repeats := mini(hacked_count_before, int(effect.get("max_repeats", 3)))
					final_amount *= repeats + 1
				final_amount = _scale_damage(context, final_amount)
				final_amount = _critical_damage(game, context, final_amount, damage_type, index)
				_deal_damage(context, callback, final_amount, pierce_percent, index, damage_type)
	else:
		var target_index := int(game.get("selected_target"))
		if target_index >= 0 and target_index < game.enemies.size():
			var final_amount := amount + _status_bonus(game.enemies[target_index], status_bonus)
			final_amount += _conditional_bonus(context, effect, game.enemies[target_index], target_index)
			final_amount = _scale_damage(context, final_amount)
			final_amount = _critical_damage(game, context, final_amount, damage_type, target_index)
			if bool(context.get("misfire_self_target", false)):
				context["take_damage"].call(final_amount, true)
			else:
				_deal_damage(context, callback, final_amount, pierce_percent, target_index, damage_type)
	if consumable_modifiers_available:
		context["consumable_damage_modifiers_used"] = true
	if bool(effect.get("repeat_per_hacked_enemy_before", false)):
		context["hacked_enemy_count_before"] = hacked_count_before


func _scale_damage(context: Dictionary, amount: int) -> int:
	var bonus := int(context.get("overdrive_damage_bonus_percent", 0))
	bonus += int(context.get("next_skill_damage_bonus_percent", 0))
	bonus += int(context.get("next_attack_damage_bonus_percent", 0))
	if bool(context.get("is_hack", false)):
		bonus += int(context.get("next_hack_damage_bonus_percent", 0))
	var scaled := float(amount) * (1.0 + float(bonus) / 100.0)
	scaled += int(context.get("next_attack_damage_flat", 0))
	if bool(context.get("is_hack", false)):
		scaled += int(context.get("next_hack_damage_flat", 0))
	if int(context.get("next_overdrive_damage_bonus_percent", 0)) > 0:
		scaled *= 1.0 + float(context["next_overdrive_damage_bonus_percent"]) / 100.0
	if bool(context.get("misfire_partial", false)):
		scaled *= 0.5
	return maxi(1, roundi(scaled))


func _deal_damage(context: Dictionary, callback: Callable, amount: int, pierce_percent: int, target_index: int, damage_type: String) -> void:
	callback.call(amount, pierce_percent, target_index, damage_type)
	var repeat_percent := int(context.get("consumable_repeat_percent", 0))
	if bool(context.get("is_consumable", false)) and repeat_percent > 0 and not bool(context.get("consumable_repeat_done", false)):
		context["consumable_repeat_done"] = true
		var repeated_amount := maxi(1, roundi(float(amount) * float(repeat_percent) / 100.0))
		callback.call(repeated_amount, pierce_percent, target_index, damage_type)
		context["log"].call("The damage consumable's first hit repeats for %d damage." % repeated_amount)


func _conditional_bonus(context: Dictionary, effect: Dictionary, target: Dictionary, target_index: int) -> int:
	var hacked_before_action: Array = context.get("hacked_enemy_indices_before_action", [])
	var was_hacked := hacked_before_action.has(target_index) if context.has("hacked_enemy_indices_before_action") else int(target.get("hacked", 0)) > 0
	var bonus := int(effect.get("bonus_if_target_was_hacked", 0)) if was_hacked else 0
	var threshold := int(effect.get("threshold", 50))
	var target_hp := int(target.get("hp", 0))
	var target_max_hp := maxi(1, int(target.get("max_hp", 1)))
	if bool(effect.get("bonus_if_target_hp_below", false)) and target_hp * 100 < target_max_hp * threshold:
		bonus += int(effect.get("bonus_if_target_hp_below", 0))
	if bool(effect.get("bonus_if_actor_hp_below", false)):
		var actor: Dictionary = context["actor"]
		if int(actor.get("hp", 0)) * 100 < int(actor.get("max_hp", 1)) * threshold:
			bonus += int(effect.get("bonus_if_actor_hp_below", 0))
	if int(effect.get("bonus_if_prior_attack", 0)) > 0:
		bonus += mini(1, int(context["actor"].get("attacks_this_turn", 0))) * int(effect["bonus_if_prior_attack"])
	return bonus


func _critical_damage(game: Control, context: Dictionary, amount: int, damage_type: String, target_index: int) -> int:
	if damage_type == "drone":
		return amount
	var critical := StatusEffectHandler.critical_damage(game, amount, target_index)
	context["critical_hit_happened"] = bool(context.get("critical_hit_happened", false)) or critical > amount
	return critical


func _status_bonus(target: Dictionary, bonus: Dictionary) -> int:
	if bonus.is_empty():
		return 0
	var status := String(bonus.get("status", ""))
	if status.is_empty() or int(target.get(status, 0)) <= 0:
		return 0
	return int(bonus.get("amount", 0))


const EffectConditions = preload("res://scripts/combat/effect_conditions.gd")
const StatusEffectHandler = preload("res://scripts/combat/status_effect_handler.gd")
