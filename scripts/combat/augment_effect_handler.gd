extends RefCounted

const FloorData = preload("res://scripts/floor_one_data.gd")


func execute(context: Dictionary, effect: Dictionary) -> void:
	var game: Control = context["game"]
	var actor: Dictionary = context["actor"]
	match String(effect.get("type", "")):
		"block_to_damage":
			var converted := mini(int(effect.get("amount", 0)), int(actor.get("block", 0)))
			actor["block"] = int(actor.get("block", 0)) - converted
			_damage_selected(context, converted)
		"block_from_missing_hp_percent":
			var missing := int(actor.get("max_hp", 0)) - int(actor.get("hp", 0))
			var gained := mini(int(effect.get("max_amount", 999)), roundi(float(missing) * float(effect.get("amount", 0)) / 100.0))
			_add_block(context, gained)
		"self_damage_percent_current":
			var cost := ceili(float(actor.get("hp", 0)) * float(effect.get("amount", 0)) / 100.0)
			_pay_hp_cost(context, cost)
		"damage_if_target_was_hacked":
			var targets: Array = _target_indices(context, effect)
			for index in targets:
				if int(game.enemies[index].get("hacked", 0)) > 0:
					_damage_enemy(context, int(effect.get("amount", 0)), index)
		"repeat_damage_to_hacked":
			var target_index: int = int(game.selected_target)
			if _living_enemy(game, target_index) and int(game.enemies[target_index].get("hacked", 0)) > 0:
				for hit in range(int(effect.get("count", 1))):
					if not _living_enemy(game, target_index):
						break
					_damage_enemy(context, int(effect.get("amount", 0)), target_index)
		"damage_from_block_gained":
			var amount := mini(
				int(effect.get("max_amount", 999)),
				floori(float(context.get("block_gained_before_action", 0)) * float(effect.get("percent", 100)) / 100.0)
			)
			_damage_selected(context, amount)
		"block_per_kill":
			_add_block(context, mini(int(effect.get("max_amount", 999)), int(game.enemies_defeated_this_action) * int(effect.get("amount", 0))))
		"store_block_retaliation":
			actor["retaliation_damage"] = mini(
				int(effect.get("max_amount", 999)),
				floori(float(context.get("block_gained_before_action", 0)) * float(effect.get("percent", 0)) / 100.0)
			)
		"next_attack_damage_bonus_percent":
			actor["next_attack_damage_bonus_percent"] = maxi(int(actor.get("next_attack_damage_bonus_percent", 0)), int(effect.get("amount", 0)))
		"next_attack_damage_flat":
			actor["next_attack_damage_flat"] = maxi(int(actor.get("next_attack_damage_flat", 0)), int(effect.get("amount", 0)))
		"next_block_bonus_percent":
			actor["next_block_bonus_percent"] = int(effect.get("amount", 0))
			actor["next_block_bonus_expires_turn"] = game.turn_number + int(effect.get("duration", 2)) - 1
		"next_hack_damage_bonus_percent":
			actor["next_hack_damage_bonus_percent"] = maxi(int(actor.get("next_hack_damage_bonus_percent", 0)), int(effect.get("amount", 0)))
			actor["next_hack_bonus_turns"] = int(effect.get("duration", 1))
			actor["next_hack_bonus_expires_turn"] = game.turn_number + int(effect.get("duration", 1))
		"next_hack_damage_from_block":
			actor["next_hack_damage_flat"] = mini(
				int(effect.get("max_amount", 10)),
				floori(float(actor.get("block", 0)) * float(effect.get("percent", 0)) / 100.0)
			)
			actor["next_hack_bonus_turns"] = int(effect.get("duration", 1))
			actor["next_hack_bonus_expires_turn"] = game.turn_number + int(effect.get("duration", 1))
		"focus_if_next_hack_hits":
			actor["next_hack_focus_requirement"] = {
				"count": int(effect.get("min_targets", 1)),
				"amount": int(effect.get("amount", 1)),
				"turns": int(effect.get("duration", 1)),
				"expires_turn": game.turn_number + int(effect.get("duration", 1)),
			}
		"reduce_next_attack_damage":
			for index in _target_indices(context, effect):
				var enemy: Dictionary = game.enemies[index]
				enemy["next_attack_reduction_percent"] = maxi(
					int(enemy.get("next_attack_reduction_percent", 0)),
					int(effect.get("amount", 0))
				)
				game.enemies[index] = enemy
		"stun_or_boss_reduction":
			var target_index: int = int(game.selected_target)
			if not _living_enemy(game, target_index) or int(game.enemies[target_index].get("hacked", 0)) <= 0:
				return
			var enemy: Dictionary = game.enemies[target_index]
			if String(enemy.get("type", "")).begins_with("boss_"):
				enemy["next_attack_reduction_percent"] = maxi(int(enemy.get("next_attack_reduction_percent", 0)), int(effect.get("boss_reduction", 25)))
			else:
				enemy["stun_next_attack"] = true
			game.enemies[target_index] = enemy
		"arm_attack_redirect":
			game.player["attack_redirect_armed"] = true
			game.player["attack_redirect_target"] = game.selected_target
			game.player["attack_redirect_fallback_block"] = int(effect.get("fallback_block", 0))
		"arm_hacked_consumable_bonus":
			game.player["hacked_consumable_bonus"] = int(effect.get("amount", 0))
			game.player["hacked_consumable_target"] = game.selected_target
			game.player["hacked_consumable_expires_turn"] = game.turn_number + int(effect.get("duration_turns", 1)) - 1
		"arm_consumable_modifier":
			_arm_consumable_modifier(context, effect)
		"consume_damage_consumable":
			_consume_selected_item(context, effect)
		"create_scrap_charge":
			if not bool(game.player.get("scrap_charge_held", false)):
				var charge := {
					"name": "Scrap Charge",
					"rarity": "Common",
					"archetype": "Meatbag",
					"description": "Deal 8 damage to one enemy or gain 8 Block.",
					"effects": [{"type": "scrap_charge_choice", "damage": 8, "block": 8}],
				}
				game.player["scrap_charge_held"] = game._add_consumable(charge, "Tinker")
		"scrap_charge_choice":
			if String(context.get("selected_consumable_choice", "")) == "damage":
				_damage_selected(context, int(effect.get("damage", 8)))
			else:
				_add_block(context, int(effect.get("block", 8)))
		"consume_hacked_choice":
			_consume_hacked_mark(context, effect)
		"reduce_selected_cooldown":
			_reduce_selected_cooldown(context, effect)
		"reduce_regular_cooldowns":
			_adjust_regular_cooldowns(context, effect, false)
		"reset_regular_cooldowns":
			_adjust_regular_cooldowns(context, effect, true)
		"reduce_next_overdrive_cooldown":
			game.player["next_overdrive_cooldown_reduction"] = maxi(int(game.player.get("next_overdrive_cooldown_reduction", 0)), int(effect.get("amount", 1)))
		"empower_next_overdrive":
			game.player["next_overdrive_damage_bonus_percent"] = maxi(int(game.player.get("next_overdrive_damage_bonus_percent", 0)), int(effect.get("amount", 0)))
		"deploy_combat_drone":
			_deploy_drone(context, effect)
		"deploy_drones_to_capacity":
			_deploy_drones_to_capacity(context, effect)
		"command_drones":
			_command_drones(context, effect)
		"repair_drone", "repair_and_empower_drone":
			_repair_drone(context, effect)
		"support_drones":
			_support_drones(context, effect)
		"fuse_drones":
			_fuse_drones(context, effect)
		"skyfall_drones":
			_skyfall_drones(context, effect)
		"hack_attackers_this_turn":
			for enemy_index in range(game.enemies.size()):
				var enemy: Dictionary = game.enemies[enemy_index]
				if int(enemy.get("hp", 0)) > 0 and String(enemy.get("intent", {}).get("kind", "")) in ["attack", "multi", "steal", "aoe"]:
					enemy["hack_after_attack_turn"] = game.turn_number
					enemy["hack_after_attack_duration"] = int(effect.get("duration", 1))
					game.enemies[enemy_index] = enemy
		"grant_common_consumable":
			var common_items: Array = []
			for item in FloorData.consumables():
				if String(item.get("rarity", "")) == "Common":
					common_items.append(item)
			if not common_items.is_empty():
				var chosen: Dictionary = common_items[game.rng.randi_range(0, common_items.size() - 1)]
				game._add_consumable(chosen, "Satchel of Tricks")
		_:
			push_error("AugmentEffectHandler received unsupported effect type: %s" % String(effect.get("type", "")))


func _damage_selected(context: Dictionary, amount: int) -> void:
	var game: Control = context["game"]
	if amount > 0:
		_damage_enemy(context, amount, game.selected_target)


func _damage_enemy(context: Dictionary, amount: int, index: int) -> void:
	if amount <= 0:
		return
	var game: Control = context["game"]
	if index < 0 or index >= game.enemies.size() or int(game.enemies[index].get("hp", 0)) <= 0:
		return
	var bonus_percent := int(context.get("overdrive_damage_bonus_percent", 0))
	bonus_percent += int(context.get("next_skill_damage_bonus_percent", 0))
	bonus_percent += int(context.get("next_attack_damage_bonus_percent", 0))
	if bool(context.get("is_hack", false)):
		bonus_percent += int(context.get("next_hack_damage_bonus_percent", 0))
	var scaled := float(amount) * (1.0 + float(context.get("echo_damage_bonus_percent", 0)) / 100.0)
	scaled *= 1.0 + float(bonus_percent) / 100.0
	scaled += int(context.get("next_attack_damage_flat", 0))
	if bool(context.get("is_hack", false)):
		scaled += int(context.get("next_hack_damage_flat", 0))
	if bool(context.get("misfire_partial", false)):
		scaled *= 0.5
	var final_amount := maxi(1, roundi(scaled))
	if bool(context.get("misfire_self_target", false)):
		context["take_damage"].call(final_amount, true)
		return
	var critical: int = game._critical_damage(final_amount, index)
	context["critical_hit_happened"] = bool(context.get("critical_hit_happened", false)) or critical > final_amount
	context["damage_target"].call(critical, 0, index)


func _add_block(context: Dictionary, amount: int) -> void:
	if amount <= 0:
		return
	var source_name := String(context.get("source_name", "Effect"))
	if context.has("gain_action_block"):
		context["gain_action_block"].call(amount, source_name, context)
	else:
		var gained: int = context["game"]._gain_block(amount, source_name)
		context["block_gained_during_action"] = int(context.get("block_gained_during_action", 0)) + gained


func _pay_hp_cost(context: Dictionary, amount: int) -> void:
	if amount <= 0:
		return
	var actor: Dictionary = context["actor"]
	var paid := mini(amount, maxi(0, int(actor.get("hp", 1)) - 1))
	if paid <= 0:
		context["log"].call("HP cost cannot be paid without reducing you below 1 HP.")
		return
	context["take_damage"].call(paid, true)
	context["log"].call("%s costs %d HP." % [String(context.get("source_name", "Effect")), paid])
	context["game"]._trigger_passives("hp_cost_paid")


func _consume_hacked_mark(context: Dictionary, effect: Dictionary) -> void:
	var game: Control = context["game"]
	if not bool(context.get("target_was_hacked", false)):
		return
	var target_index := int(context.get("target_index", game.selected_target))
	if target_index >= 0 and target_index < game.enemies.size():
		var target: Dictionary = game.enemies[target_index]
		if int(target.get("hacked", 0)) <= 0:
			return
		target["hacked"] = 0
		var statuses: Dictionary = target.get("status_effects", {})
		statuses.erase("hacked")
		target["status_effects"] = statuses
		game.enemies[target_index] = target
	match String(context.get("selected_hacked_choice", "")):
		"block":
			_add_block(context, int(effect.get("block", 5)))
		"cooldown":
			var key := String(context.get("selected_cooldown_key", ""))
			if key.is_empty():
				context["log"].call("No ability cooldown was selected.")
				return
			game.cooldowns[key] = maxi(0, int(game.cooldowns.get(key, 0)) - int(effect.get("cooldown_reduction", 1)))
			context["log"].call("Consumed Hacked to reduce %s's cooldown." % game._cooldown_ability_name(key))


func _target_indices(context: Dictionary, effect: Dictionary) -> Array[int]:
	var game: Control = context["game"]
	var result: Array[int] = []
	var mode := String(effect.get("target", "selected"))
	if mode == "all":
		for index in range(game.enemies.size()):
			if int(game.enemies[index].get("hp", 0)) > 0:
				result.append(index)
	elif mode == "triggering_enemy":
		var trigger_index := int(context.get("triggering_enemy_index", -1))
		if _living_enemy(game, trigger_index):
			result.append(trigger_index)
	elif mode == "next_living":
		for index in range(game.enemies.size()):
			if index != game.selected_target and int(game.enemies[index].get("hp", 0)) > 0:
				result.append(index)
				break
	else:
		if _living_enemy(game, game.selected_target):
			result.append(game.selected_target)
	return result


func _living_enemy(game: Control, index: int) -> bool:
	return index >= 0 and index < game.enemies.size() and int(game.enemies[index].get("hp", 0)) > 0


func _arm_consumable_modifier(context: Dictionary, effect: Dictionary) -> void:
	var actor: Dictionary = context["actor"]
	var modifiers: Dictionary = actor.get("next_consumable_modifiers", {})
	var game: Control = context["game"]
	var modifier := String(effect.get("modifier", "bonus_damage"))
	modifiers[modifier] = int(modifiers.get(modifier, 0)) + int(effect.get("amount", 0))
	modifiers["selected_item_name"] = String(context.get("selected_consumable_name", ""))
	modifiers["single_target_only"] = bool(effect.get("single_target_only", false))
	modifiers["expires_turn"] = -1 if bool(effect.get("expires_combat_end", false)) else game.turn_number + int(effect.get("duration_turns", 1))
	actor["next_consumable_modifiers"] = modifiers
	context["log"].call("Consumable modifier armed%s." % [
		" for %s" % String(context.get("selected_consumable_name", "")) if not String(context.get("selected_consumable_name", "")).is_empty() else ""
	])


func _consume_selected_item(context: Dictionary, effect: Dictionary) -> void:
	var game: Control = context["game"]
	if game.item_used_this_turn:
		if bool(effect.get("optional", false)):
			return
		context["log"].call("A damage consumable has already been used this turn.")
		return
	var index := int(context.get("selected_consumable_index", -1))
	if index < 0 or index >= game.consumable_inventory.size():
		if bool(effect.get("optional", false)):
			return
		context["log"].call("No compatible damage consumable is available.")
		return
	var item: Dictionary = game.consumable_inventory[index]
	if not _is_damage_consumable(item):
		context["log"].call("%s is not a damage consumable." % String(item.get("name", "Item")))
		return
	if not _is_single_target_damage_consumable(item):
		context["log"].call("%s cannot be modified by this single-target ability." % String(item.get("name", "Item")))
		return
	var modifiers := {"bonus_damage": int(effect.get("bonus_damage", 0))}
	var successful := bool(context["consume_consumable"].call(index, modifiers))
	if not successful:
		push_error("Failed to resolve a selected damage consumable.")
		return
	if effect.has("damage_buff_percent"):
		game.player["damage_buff"] = int(effect["damage_buff_percent"])
		game.player["damage_buff_turns"] = int(effect.get("duration", 1))


func _reduce_selected_cooldown(context: Dictionary, effect: Dictionary) -> void:
	var game: Control = context["game"]
	var key := String(context.get("selected_cooldown_key", ""))
	if key.is_empty():
		key = _first_eligible_cooldown(game, String(effect.get("category", "regular")))
	if key.is_empty():
		context["log"].call("No eligible ability cooldown to reduce.")
		return
	game.cooldowns[key] = maxi(0, int(game.cooldowns.get(key, 0)) - int(effect.get("amount", 1)))
	context["log"].call("Reduced %s's cooldown." % key.get_slice(":", 1))


func _adjust_regular_cooldowns(context: Dictionary, effect: Dictionary, reset: bool) -> void:
	var game: Control = context["game"]
	var keys := _eligible_cooldowns(game, "regular")
	var count := mini(keys.size(), int(effect.get("count", keys.size())))
	for index in range(count):
		var key: String = keys[index]
		game.cooldowns[key] = 0 if reset else maxi(0, int(game.cooldowns.get(key, 0)) - int(effect.get("amount", 1)))


func _eligible_cooldowns(game: Control, category: String) -> Array[String]:
	var keys: Array[String] = []
	for slot in game.SLOT_NAMES:
		var augment: Dictionary = game.loadout.get(slot, {})
		for index in range(augment.get("abilities", []).size()):
			if not game._augment_ability_is_available(augment, index):
				continue
			var ability: Dictionary = augment["abilities"][index]
			if bool(ability.get("overdrive", false)) or bool(ability.get("herculean", false)):
				continue
			if category == "Hacks" and game._ability_menu_category(ability) != "Hacks":
				continue
			if category == "regular" and game._ability_menu_category(ability) == "Overdrive / Herculean":
				continue
			var key := "%s:%d" % [slot, index]
			if int(game.cooldowns.get(key, 0)) > 0:
				keys.append(key)
	return keys


func _first_eligible_cooldown(game: Control, category: String) -> String:
	var keys := _eligible_cooldowns(game, category)
	for key in keys:
		if int(game.cooldowns.get(key, 0)) > 0:
			return key
	return ""


func _deploy_drone(context: Dictionary, effect: Dictionary) -> void:
	var game: Control = context["game"]
	if game.active_drones.size() >= 2:
		context["log"].call("Drone capacity is full.")
		return
	var drone := {
		"type": String(effect.get("drone_type", "gun")),
		"hp": int(effect.get("hp", 12)),
		"max_hp": int(effect.get("hp", 12)),
		"damage": int(effect.get("damage", 0)),
		"turns": int(effect.get("duration", 3)),
		"block": int(effect.get("block", 0)),
		"damage_bonus": 0,
		"support_damage_bonus": 0,
		"support_block": 0,
		"support_turns": 0,
		"next_attack_damage_bonus": 0,
		"last_automatic_turn": -1,
	}
	game.active_drones.append(drone)
	context["log"].call("Deploy %s drone (%d HP, %d turns)." % [String(drone["type"]).capitalize(), drone["hp"], drone["turns"]])


func _deploy_drones_to_capacity(context: Dictionary, effect: Dictionary) -> void:
	var game: Control = context["game"]
	while game.active_drones.size() < 2:
		var previous_count: int = game.active_drones.size()
		_deploy_drone(context, effect)
		if game.active_drones.size() == previous_count:
			break
		if bool(effect.get("attack_immediately", false)):
			_attack_drone(context, game.active_drones.size() - 1, true)


func _command_drones(context: Dictionary, effect: Dictionary) -> void:
	var game: Control = context["game"]
	for index in range(game.active_drones.size()):
		if String(game.active_drones[index].get("type", "")) == "shield":
			continue
		_attack_drone(context, index, false, int(effect.get("damage_percent", 50)))


func _attack_drone(context: Dictionary, drone_index: int, immediate: bool, percent: int = 100) -> void:
	var game: Control = context["game"]
	if drone_index < 0 or drone_index >= game.active_drones.size():
		return
	var drone: Dictionary = game.active_drones[drone_index]
	var targets: Array[int] = []
	for index in range(game.enemies.size()):
		if int(game.enemies[index].get("hp", 0)) > 0:
			targets.append(index)
	if targets.is_empty():
		return
	var target_index := int(game.selected_target)
	if target_index not in targets:
		target_index = targets[0]
		for candidate_index in targets:
			if int(game.enemies[candidate_index].get("hp", 0)) < int(game.enemies[target_index].get("hp", 0)):
				target_index = candidate_index
	var base_damage := int(drone.get("damage", 0)) + int(drone.get("damage_bonus", 0))
	if int(drone.get("support_turns", 0)) > 0:
		base_damage += int(drone.get("support_damage_bonus", 0))
	if immediate:
		base_damage += int(drone.get("next_attack_damage_bonus", 0))
	var amount := maxi(0, floori(float(base_damage) * float(percent) / 100.0))
	if amount > 0:
		context["damage_target"].call(amount, 0, target_index, "drone")
		context["log"].call("%s Drone deals %d damage." % [String(drone.get("type", "Combat")).capitalize(), amount])
		if immediate:
			game._trigger_passives("drone_attack")
		if immediate:
			drone["next_attack_damage_bonus"] = 0
			drone["last_automatic_turn"] = game.turn_number
		game.active_drones[drone_index] = drone


func _repair_drone(context: Dictionary, effect: Dictionary) -> void:
	var game: Control = context["game"]
	if game.active_drones.is_empty():
		context["log"].call("No active drone can be repaired.")
		return
	var index := 0
	var drone: Dictionary = game.active_drones[index]
	drone["hp"] = mini(int(drone.get("max_hp", 12)), int(drone.get("hp", 0)) + int(effect.get("heal", 5)))
	drone["next_attack_damage_bonus"] = int(drone.get("next_attack_damage_bonus", 0)) + int(effect.get("damage_bonus", 0))
	game.active_drones[index] = drone
	context["log"].call("Drone repaired to %d HP." % int(drone["hp"]))


func _support_drones(context: Dictionary, effect: Dictionary) -> void:
	var game: Control = context["game"]
	for index in range(game.active_drones.size()):
		var drone: Dictionary = game.active_drones[index]
		drone["support_damage_bonus"] = int(effect.get("damage_bonus", 0))
		drone["support_block"] = int(effect.get("block", 0))
		drone["support_turns"] = int(effect.get("duration", 1))
		game.active_drones[index] = drone


func _fuse_drones(context: Dictionary, effect: Dictionary) -> void:
	var game: Control = context["game"]
	if game.active_drones.size() >= 2:
		game.active_drones.clear()
		_deploy_drone(context, {"drone_type": "fusion", "hp": effect.get("hp", 12), "damage": effect.get("damage", 10), "duration": effect.get("duration", 3)})
	elif game.active_drones.size() < 2:
		_deploy_drone(context, {"drone_type": "fusion", "hp": effect.get("hp", 12), "damage": effect.get("damage", 10), "duration": effect.get("duration", 3)})


func _skyfall_drones(context: Dictionary, effect: Dictionary) -> void:
	var game: Control = context["game"]
	for drone in game.active_drones:
		var amount := mini(int(effect.get("damage_cap", 24)), int(drone.get("hp", 0)))
		for index in range(game.enemies.size()):
			if int(game.enemies[index].get("hp", 0)) > 0:
				context["damage_target"].call(amount, 0, index, "drone")
	game.active_drones.clear()


func _is_damage_consumable(item: Dictionary) -> bool:
	for effect in item.get("effects", []):
		if effect is Dictionary and String(effect.get("type", "")) == "damage":
			return true
	return false


func _is_single_target_damage_consumable(item: Dictionary) -> bool:
	var found_damage := false
	for effect in item.get("effects", []):
		if not effect is Dictionary:
			continue
		if String(effect.get("type", "")) == "damage":
			found_damage = true
			if String(effect.get("target", "selected")) == "all":
				return false
	return found_damage
