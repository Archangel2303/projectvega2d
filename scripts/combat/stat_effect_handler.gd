extends RefCounted

const EffectConditions = preload("res://scripts/combat/effect_conditions.gd")
const StatusEffectHandler = preload("res://scripts/combat/status_effect_handler.gd")


func execute(context: Dictionary, effect: Dictionary) -> void:
	var game: Control = context["game"]
	var actor: Dictionary = context["actor"]
	var kind := String(effect.get("type", ""))
	var amount := int(effect.get("amount", 0))
	match kind:
		"block":
			var total := amount
			if int(effect.get("bonus_if_high_hp", 0)) > 0 and EffectConditions.passes(context, {"actor_hp_at_least": 75}):
				total += int(effect["bonus_if_high_hp"])
			if int(effect.get("bonus_if_hacked", 0)) > 0 and _has_hacked_enemy(game.enemies):
				total += int(effect["bonus_if_hacked"])
			if int(effect.get("bonus_if_already_blocked", 0)) > 0 and int(actor["block"]) > 0:
				total += int(effect["bonus_if_already_blocked"])
			if int(effect.get("bonus_if_overdrive_used", 0)) > 0 and bool(actor.get("overdrive_used_this_turn", false)):
				total += int(effect["bonus_if_overdrive_used"])
			if int(effect.get("bonus_if_overdrive_used_combat", 0)) > 0 and bool(actor.get("overdrive_used_this_combat", false)):
				total += int(effect["bonus_if_overdrive_used_combat"])
			if int(effect.get("block_per_chrome_augment", 0)) > 0:
				total += int(effect["block_per_chrome_augment"]) * game._count_chrome_augments()
			var source_name := String(context.get("source_name", "Effect"))
			var gained := 0
			if context.has("gain_action_block"):
				gained = int(context["gain_action_block"].call(total, source_name, context))
			else:
				gained = game._gain_block(total, source_name)
				context["block_gained_during_action"] = int(context.get("block_gained_during_action", 0)) + gained
		"heal", "heal_max_hp_percent", "heal_missing_hp_percent":
			var heal_amount := amount
			var heal_mode := String(effect.get("mode", "flat"))
			if kind == "heal_max_hp_percent":
				heal_mode = "max_hp_percent"
			elif kind == "heal_missing_hp_percent":
				heal_mode = "missing_hp_percent"
			match heal_mode:
				"max_hp_percent":
					heal_amount = roundi(float(actor["max_hp"]) * float(amount) / 100.0)
				"missing_hp_percent":
					heal_amount = roundi(float(int(actor["max_hp"]) - int(actor["hp"])) * float(amount) / 100.0)
			context["heal"].call(heal_amount)
		"heal_target":
			var target_index := int(effect.get("target_index", context.get("target_index", game.selected_target)))
			if target_index < 0 or target_index >= game.enemies.size():
				push_error("heal_target effect has an invalid target index: %d" % target_index)
				return
			var target: Dictionary = game.enemies[target_index]
			if int(target["hp"]) <= 0:
				context["log"].call("%s cannot heal a defeated target." % String(context.get("source_name", "Effect")))
				return
			if StatusEffectHandler.has_status(target, "null_pulse"):
				context["log"].call("Null Pulse prevents healing.")
				return
			var hp_before := int(target["hp"])
			var healed_amount := maxi(0, roundi(float(amount) * maxf(0.0, 1.0 - 0.15 * float(StatusEffectHandler.effective_stacks(target, "rustburn")))))
			target["hp"] = mini(int(target["max_hp"]), int(target["hp"]) + healed_amount)
			game.enemies[target_index] = target
			context["log"].call("%s restores %d HP to %s." % [
				String(context.get("source_name", "Effect")),
				int(target["hp"]) - hp_before,
				target["name"],
			])
		"focus":
			if int(effect.get("duration", 0)) > 1 and String(effect.get("timing", "immediate")) == "immediate":
				context["gain_focus"].call(amount, "immediate")
				context["gain_focus"].call(amount, "next_turn")
			else:
				context["gain_focus"].call(amount, String(effect.get("timing", "immediate")))
		"damage_buff":
			actor["damage_buff"] = amount
			actor["damage_buff_turns"] = int(effect.get("duration", 1))
			context["log"].call("%s grants +%d%% damage for %d turns." % [
				String(context.get("source_name", "Effect")),
				amount,
				actor["damage_buff_turns"],
			])
		"self_damage":
			var paid := mini(amount, maxi(0, int(actor.get("hp", 1)) - 1))
			if paid <= 0:
				context["log"].call("HP cost cannot be paid without reducing you below 1 HP.")
				return
			context["take_damage"].call(paid, true)
			context["log"].call("%s costs %d HP." % [String(context.get("source_name", "Effect")), paid])
			if not bool(context.get("is_consumable", false)):
				game._trigger_passives("hp_cost_paid")
		"corruption":
			actor["corruption"] = int(actor["corruption"]) + amount
			context["log"].call("Corruption rises to %d." % actor["corruption"])
		"turn_end_damage":
			actor["turn_end_damage"] = int(actor["turn_end_damage"]) + amount
			context["log"].call("%s costs %d HP at turn end." % [String(context.get("source_name", "Effect")), amount])
		"damage_bonus_percent":
			return
		_:
			push_error("StatEffectHandler received unsupported effect type: %s" % kind)


func _has_hacked_enemy(enemies: Array) -> bool:
	for enemy in enemies:
		if int(enemy["hp"]) > 0 and int(enemy.get("hacked", 0)) > 0:
			return true
	return false
