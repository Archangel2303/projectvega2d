extends RefCounted

const EffectExecutor = preload("res://scripts/combat/effect_executor.gd")
const FloorData = preload("res://scripts/floor_one_data.gd")
const EchoHandler = preload("res://scripts/combat/echo_handler.gd")
const StatusEffectHandler = preload("res://scripts/combat/status_effect_handler.gd")


static func perform(game: Control, action_key: String) -> bool:
	if StatusEffectHandler.has_status(game.player, "echocapture"):
		var available: Array = game.call("_actions_for_battle_menu")
		var choices: Array[String] = []
		for option in available:
			var candidate := String(option.get("key", ""))
			if bool(option.get("enabled", true)) and not candidate.begins_with("item:") and candidate != "end_turn":
				choices.append(candidate)
		if not choices.is_empty():
			action_key = choices[game.rng.randi_range(0, choices.size() - 1)]
			var living_targets: Array[int] = []
			for index in range(game.enemies.size()):
				if int(game.enemies[index]["hp"]) > 0:
					living_targets.append(index)
			if not living_targets.is_empty():
				game.selected_target = living_targets[game.rng.randi_range(0, living_targets.size() - 1)]
			StatusEffectHandler.consume_one(game.player, "echocapture")
			game._log("Echocapture redirects your skill at random.")

	var ability: Dictionary = {}
	var effects: Array = []
	var cost := 1
	var cooldown_key := ""
	var cooldown := 0
	var source_name := action_key.capitalize()
	var is_overdrive := false
	var echo_damage_bonus := 0

	if action_key.begins_with("augment:"):
		var parts := action_key.split(":")
		if parts.size() != 3:
			push_error("Invalid augment action key: %s" % action_key)
			return false
		var slot := String(parts[1])
		var ability_index := int(parts[2])
		var augment: Dictionary = game.loadout.get(slot, {})
		if augment.is_empty() or ability_index < 0 or ability_index >= augment.get("abilities", []).size():
			return false
		if not game._augment_ability_is_available(augment, ability_index):
			return false
		ability = augment["abilities"][ability_index]
		if String(slot).begins_with("Extra ") and not bool(ability.get("overdrive", false)):
			return false
		if not game._ability_requirement_met(ability):
			var requirement_message := "%s requirements are not met." % String(ability.get("name", "Ability"))
			if bool(ability.get("requires_hacked", false)):
				requirement_message = "%s requires the selected enemy to be Hacked." % String(ability.get("name", "Ability"))
			elif int(ability.get("requires_max_hp_percent", 0)) > 0:
				requirement_message = "%s requires +%d%% Max HP." % [String(ability.get("name", "Ability")), int(ability["requires_max_hp_percent"])]
			elif bool(ability.get("overdrive", false)) and not game._overdrive_unlocked():
				requirement_message = "Overdrive requires at least 60% equipped softcap."
			game._log(requirement_message)
			return false
		effects = ability.get("effects", [])
		is_overdrive = bool(ability.get("overdrive", false))
		cost = int(ability.get("cost", 0))
		cooldown = int(ability.get("cooldown", 0))
		cooldown_key = "%s:%d" % [slot, ability_index]
		source_name = String(ability.get("name", augment.get("name", "Ability")))
		if int(game.cooldowns.get(cooldown_key, 0)) > 0:
			return false
	else:
		var base_action: Dictionary = FloorData.base_actions().get(action_key, {})
		if base_action.is_empty():
			push_error("Unknown combat action: %s" % action_key)
			return false
		source_name = String(base_action["name"])
		cost = int(base_action["cost"])
		effects = base_action["effects"]

	if not _drone_deployment_available(game, effects):
		game._log("Drone capacity is full.")
		return false
	if not _requirements_met(game, effects, ability):
		return false
	if StatusEffectHandler.prevent_action(game, game.player, true):
		return true
	var is_hack := _effects_apply_hacked(effects)
	cost = maxi(0, cost - EchoHandler.hack_cost_reduction(game, is_hack))
	if int(game.player["focus"]) < cost:
		game._log("Not enough Focus.")
		return false
	echo_damage_bonus = EchoHandler.attack_damage_bonus(game, _effects_deal_damage(effects))
	game.player["focus"] = int(game.player["focus"]) - cost
	EchoHandler.action_started(game, is_hack, _effects_deal_damage(effects))
	if not cooldown_key.is_empty() and cooldown > 0:
		game.cooldowns[cooldown_key] = cooldown

	var action_block_bonus_percent := 0
	if _effects_gain_block(effects, String(game.selected_hacked_choice)):
		var bonus_expires_turn := int(game.player.get("next_block_bonus_expires_turn", 0))
		if int(game.player.get("next_block_bonus_percent", 0)) > 0 and game.turn_number <= bonus_expires_turn:
			action_block_bonus_percent = int(game.player["next_block_bonus_percent"])
		game.player["next_block_bonus_percent"] = 0
		game.player["next_block_bonus_expires_turn"] = 0

	var misfire_outcome := ""
	if is_overdrive:
		var misfire_chance := int(game._overdrive_misfire_chance())
		if misfire_chance > 0 and game.rng.randi_range(1, 100) <= misfire_chance:
			misfire_outcome = ["backlash", "glitch", "partial"][game.rng.randi_range(0, 2)]

	if misfire_outcome == "backlash":
		var backlash := maxi(1, roundi(float(game.player["hp"]) * 0.1))
		game._player_take_damage(backlash, true)
		game._log("%s misfires: backlash deals %d true damage. Focus and cooldown are spent." % [source_name, backlash])
		return true

	var target_index := int(game.selected_target)
	var target_was_hacked: bool = target_index >= 0 and target_index < game.enemies.size() and int(game.enemies[target_index].get("hacked", 0)) > 0
	var hacked_enemy_indices_before_action: Array[int] = []
	for enemy_index in range(game.enemies.size()):
		if int(game.enemies[enemy_index].get("hp", 0)) > 0 and int(game.enemies[enemy_index].get("hacked", 0)) > 0:
			hacked_enemy_indices_before_action.append(enemy_index)
	var target_hp_before := int(game.enemies[target_index]["hp"]) if target_index >= 0 and target_index < game.enemies.size() else 0
	var target_max_hp_before := int(game.enemies[target_index]["max_hp"]) if target_index >= 0 and target_index < game.enemies.size() else 1
	var original_target := int(game.selected_target)
	var misfire_self_target := false
	var next_skill_bonus := int(game.player.get("next_skill_damage_bonus_percent", 0))
	var next_attack_bonus := int(game.player.get("next_attack_damage_bonus_percent", 0))
	var next_attack_flat := int(game.player.get("next_attack_damage_flat", 0))
	var next_hack_bonus := int(game.player.get("next_hack_damage_bonus_percent", 0)) if is_hack else 0
	var next_hack_flat := int(game.player.get("next_hack_damage_flat", 0)) if is_hack else 0
	game.enemies_defeated_this_action = 0
	game.damage_action_id += 1
	var resolved_effects: Array = effects.duplicate(true)
	if misfire_outcome == "glitch":
		var living_targets: Array[int] = []
		for index in range(game.enemies.size()):
			if int(game.enemies[index]["hp"]) > 0:
				living_targets.append(index)
		misfire_self_target = game.rng.randi_range(1, 5) == 1
		if not misfire_self_target and not living_targets.is_empty():
			game.selected_target = living_targets[game.rng.randi_range(0, living_targets.size() - 1)]
		for effect in resolved_effects:
			if effect is Dictionary and String(effect.get("type", "")) == "apply_status" and String(effect.get("target", "selected")) == "selected":
				effect["target"] = "self" if misfire_self_target else "selected"
			elif effect is Dictionary and String(effect.get("type", "")) == "apply_status" and String(effect.get("target", "")) == "selected_other":
				effect["target"] = "self" if misfire_self_target else "random_enemy"
		game._log("%s glitches: its target shifts%s." % [source_name, " onto you" if misfire_self_target else ""])
	elif misfire_outcome == "partial":
		for effect in resolved_effects:
			if not effect is Dictionary or String(effect.get("type", "")) == "damage":
				continue
			if int(effect.get("amount", 0)) > 0:
				effect["amount"] = floori(float(effect["amount"]) * 0.5)
			if effect.has("percent"):
				effect["percent"] = float(effect["percent"]) * 0.5
			if int(effect.get("stacks", 0)) > 1:
				effect["stacks"] = maxi(1, floori(float(effect["stacks"]) * 0.5))
			if String(effect.get("type", "")) == "apply_status" and int(effect.get("duration", 0)) > 1:
				effect["duration"] = maxi(1, floori(float(effect["duration"]) * 0.5))
		game._log("%s partially misfires; effect strength is halved." % source_name)

	var context := {
		"game": game,
		"actor": game.player,
		"targets": game.enemies,
		"source_name": source_name,
		"damage_target": Callable(game, "_deal_damage_to_target"),
		"heal": Callable(game, "_heal"),
		"take_damage": Callable(game, "_player_take_damage"),
		"log": Callable(game, "_log"),
		"gain_focus": Callable(game, "_gain_focus"),
		"consume_consumable": Callable(game, "_consume_nested_consumable"),
		"selected_consumable_index": int(game.selected_consumable_index),
		"selected_consumable_name": String(game.consumable_inventory[game.selected_consumable_index].get("name", "")) if game.selected_consumable_index >= 0 and game.selected_consumable_index < game.consumable_inventory.size() else "",
		"selected_cooldown_key": String(game.selected_cooldown_key),
		"selected_hacked_choice": String(game.selected_hacked_choice),
		"selected_secondary_target": int(game.selected_secondary_target),
		"selected_consumable_choice": String(game.selected_consumable_choice),
		"target_hp_before": target_hp_before,
		"target_max_hp_before": target_max_hp_before,
		"target_was_hacked": target_was_hacked,
		"target_index": target_index,
		"hacked_enemy_indices_before_action": hacked_enemy_indices_before_action,
		"is_hack": is_hack,
		"block_gained_before_action": int(game.player.get("block_gained_this_turn", 0)),
		"block_gained_during_action": 0,
		"action_block_bonus_percent": action_block_bonus_percent,
		"action_block_base_total": 0,
		"action_block_bonus_applied": 0,
		"critical_hit_happened": false,
		"enemies_defeated_this_action": 0,
		"echo_damage_bonus_percent": echo_damage_bonus,
		"overdrive_damage_bonus_percent": int(game._overdrive_damage_bonus_percent()) + int(game.player.get("next_overdrive_damage_bonus_percent", 0)) if is_overdrive else 0,
		"next_skill_damage_bonus_percent": next_skill_bonus,
		"next_attack_damage_bonus_percent": next_attack_bonus,
		"next_attack_damage_flat": next_attack_flat,
		"next_hack_damage_bonus_percent": next_hack_bonus,
		"next_hack_damage_flat": next_hack_flat,
		"misfire_self_target": misfire_self_target,
		"misfire_partial": misfire_outcome == "partial",
	}
	context["gain_action_block"] = Callable(game, "_gain_block_with_action_bonus")
	var executor := EffectExecutor.new()
	var previous_player_attack := bool(game.player.get("player_attack_in_progress", false))
	game.player["player_attack_in_progress"] = true
	var execution_succeeded := executor.execute(resolved_effects, context)
	game.player["player_attack_in_progress"] = previous_player_attack
	if not execution_succeeded:
		game.selected_target = original_target
		return false
	game.selected_target = original_target
	EchoHandler.ability_used(game, resolved_effects, cost, target_index, target_was_hacked)
	if _effects_deal_damage(resolved_effects):
		game.player["next_skill_damage_bonus_percent"] = 0
		game.player["next_attack_damage_bonus_percent"] = 0
		game.player["next_attack_damage_flat"] = 0
		if is_hack:
			game.player["next_hack_damage_bonus_percent"] = 0
			game.player["next_hack_damage_flat"] = 0
		game.player["attacks_this_turn"] = int(game.player.get("attacks_this_turn", 0)) + 1
	if is_hack:
		var requirement: Dictionary = game.player.get("next_hack_focus_requirement", {})
		if not requirement.is_empty():
			var applied_targets := int(context.get("applied_hacked_targets", 0))
			if applied_targets >= int(requirement.get("count", 1)):
				game._gain_focus(int(requirement.get("amount", 1)), "immediate")
			game.player.erase("next_hack_focus_requirement")
			game.player["next_hack_bonus_turns"] = 0
	var lash_stacks := StatusEffectHandler.stacks(game.player, "cerebral_lash")
	if cost >= 2 and lash_stacks > 0:
		game.player["next_skill_damage_bonus_percent"] = int(game.player.get("next_skill_damage_bonus_percent", 0)) + 15 * lash_stacks
		StatusEffectHandler.consume_one(game.player, "cerebral_lash")
		game._log("Cerebral Lash empowers your next damaging skill.")
	if is_overdrive:
		game.player["overdrive_used_this_turn"] = true
		game.player["overdrive_used_this_combat"] = true
		if int(game.player.get("next_overdrive_cooldown_reduction", 0)) > 0:
			game.cooldowns[cooldown_key] = maxi(0, int(game.cooldowns.get(cooldown_key, cooldown)) - int(game.player["next_overdrive_cooldown_reduction"]))
			game.player["next_overdrive_cooldown_reduction"] = 0
		game.player["next_overdrive_damage_bonus_percent"] = 0
		EchoHandler.overdrive_used(game, resolved_effects, context, cooldown_key)
		game._trigger_passives("overdrive_used")
	return true


static func _effects_apply_hacked(effects: Array) -> bool:
	for effect in effects:
		if effect is Dictionary and String(effect.get("type", "")) == "apply_status" and String(effect.get("status", "")) == "hacked":
			return true
	return false


static func _effects_deal_damage(effects: Array) -> bool:
	for effect in effects:
		if effect is Dictionary and String(effect.get("type", "")) in [
			"damage", "block_to_damage", "damage_if_target_was_hacked",
			"repeat_damage_to_hacked", "damage_from_block_gained",
		]:
			return true
	return false


static func _effects_gain_block(effects: Array, selected_hacked_choice: String = "") -> bool:
	for effect in effects:
		if not effect is Dictionary:
			continue
		var effect_type := String(effect.get("type", ""))
		if effect_type in ["block", "block_from_missing_hp_percent", "block_per_kill"]:
			return true
		if effect_type == "consume_hacked_choice" and selected_hacked_choice == "block":
			return true
	return false


static func _drone_deployment_available(game: Control, effects: Array) -> bool:
	for effect in effects:
		if not effect is Dictionary:
			continue
		var effect_type := String(effect.get("type", ""))
		if effect_type in ["deploy_combat_drone", "deploy_drones_to_capacity"] and game.active_drones.size() >= 2:
			return false
	return true


static func _requirements_met(game: Control, effects: Array, ability: Dictionary) -> bool:
	if bool(ability.get("requires_hacked", false)):
		var target_index := int(game.selected_target)
		if target_index < 0 or target_index >= game.enemies.size() or int(game.enemies[target_index].get("hp", 0)) <= 0 or int(game.enemies[target_index].get("hacked", 0)) <= 0:
			game._log("%s requires the selected enemy to be Hacked." % String(ability.get("name", "This ability")))
			return false
	for effect in effects:
		if not effect is Dictionary:
			continue
		var effect_type := String(effect.get("type", ""))
		if effect_type == "stun_or_boss_reduction" and bool(effect.get("requires_hacked", false)):
			var target_index := int(game.selected_target)
			if target_index < 0 or target_index >= game.enemies.size() or int(game.enemies[target_index].get("hacked", 0)) <= 0:
				game._log("This ability requires the selected enemy to be Hacked.")
				return false
		if effect_type == "arm_consumable_modifier" and bool(effect.get("choose_item", false)):
			var modifier_item_index := int(game.selected_consumable_index)
			if modifier_item_index < 0 or modifier_item_index >= game.consumable_inventory.size() or not game._is_single_target_damage_consumable(game.consumable_inventory[modifier_item_index]):
				game._log("Choose a compatible single-target damage consumable first.")
				return false
		if effect_type == "consume_damage_consumable" and not bool(effect.get("optional", false)):
			if game.item_used_this_turn:
				game._log("A damage consumable has already been used this turn.")
				return false
			var selected_index := int(game.selected_consumable_index)
			if selected_index < 0 or selected_index >= game.consumable_inventory.size() or not game._is_single_target_damage_consumable(game.consumable_inventory[selected_index]):
				game._log("Choose a compatible single-target damage consumable first.")
				return false
		if effect_type == "create_scrap_charge" and (
			bool(game.player.get("scrap_charge_held", false)) or game.consumable_inventory.size() >= game._consumable_capacity()
		):
			game._log("There is no room to create another Scrap Charge.")
			return false
	return true
