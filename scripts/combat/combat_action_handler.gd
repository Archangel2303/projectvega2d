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
			game._log("%s requires +%d%% Max HP." % [
				String(ability.get("name", "Ability")),
				int(ability.get("requires_max_hp_percent", 0)),
			])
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
	var original_target := int(game.selected_target)
	var misfire_self_target := false
	var next_skill_bonus := int(game.player.get("next_skill_damage_bonus_percent", 0))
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
		"target_hp_before": int(game.enemies[game.selected_target]["hp"]) if game.selected_target >= 0 and game.selected_target < game.enemies.size() else 0,
		"target_max_hp_before": int(game.enemies[game.selected_target]["max_hp"]) if game.selected_target >= 0 and game.selected_target < game.enemies.size() else 1,
		"echo_damage_bonus_percent": echo_damage_bonus,
		"overdrive_damage_bonus_percent": int(game._overdrive_damage_bonus_percent()) if is_overdrive else 0,
		"next_skill_damage_bonus_percent": next_skill_bonus,
		"misfire_self_target": misfire_self_target,
		"misfire_partial": misfire_outcome == "partial",
	}
	var executor := EffectExecutor.new()
	if not executor.execute(resolved_effects, context):
		game.selected_target = original_target
		return false
	game.selected_target = original_target
	EchoHandler.ability_used(game, resolved_effects, cost, target_index, target_was_hacked)
	if _effects_deal_damage(resolved_effects):
		game.player["next_skill_damage_bonus_percent"] = 0
	var lash_stacks := StatusEffectHandler.stacks(game.player, "cerebral_lash")
	if cost >= 2 and lash_stacks > 0:
		game.player["next_skill_damage_bonus_percent"] = int(game.player.get("next_skill_damage_bonus_percent", 0)) + 15 * lash_stacks
		StatusEffectHandler.consume_one(game.player, "cerebral_lash")
		game._log("Cerebral Lash empowers your next damaging skill.")
	if is_overdrive:
		EchoHandler.overdrive_used(game, resolved_effects, context, cooldown_key)
	return true


static func _effects_apply_hacked(effects: Array) -> bool:
	for effect in effects:
		if effect is Dictionary and String(effect.get("type", "")) == "apply_status" and String(effect.get("status", "")) == "hacked":
			return true
	return false


static func _effects_deal_damage(effects: Array) -> bool:
	for effect in effects:
		if effect is Dictionary and String(effect.get("type", "")) == "damage":
			return true
	return false
