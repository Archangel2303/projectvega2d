extends RefCounted

const EffectExecutor = preload("res://scripts/combat/effect_executor.gd")


static func has_echo(game: Control, echo_name: String) -> bool:
	for echo in game.echo_inventory:
		if String(echo.get("name", "")) == echo_name:
			return true
	return false


static func combat_started(game: Control) -> void:
	game.echo_combat_state.clear()
	game.echo_turn_state.clear()
	game.combat_took_damage = false
	if has_echo(game, "Echo of the First Dawn"):
		game._heal(3)
		game._gain_focus(1, "immediate")
	if has_echo(game, "Echo of the Shattered Gate"):
		game.echo_combat_state["shattered_gate_pending"] = true
	if String(game.current_node.get("type", "")) in ["elite", "boss"] and has_echo(game, "Echo of Salvage Instinct"):
		var count := int(game.echo_run_counters.get("salvage_instinct", 0)) + 1
		game.echo_run_counters["salvage_instinct"] = count
		if count % 3 == 0:
			game.player["nanites"] = int(game.player.get("nanites", 0)) + 50
			game._log("Echo of Salvage Instinct yields 50 Nanites.")
	turn_started(game)


static func turn_started(game: Control) -> void:
	game.echo_turn_state.clear()
	if has_echo(game, "Echo of Steel's Hunger") and _hp_below(game.player, 50):
		game._gain_focus(1, "immediate")


static func hack_cost_reduction(game: Control, is_hack: bool) -> int:
	if not is_hack or not has_echo(game, "Echo of the Forgotten Directive"):
		return 0
	if bool(game.echo_turn_state.get("forgotten_directive_used", false)):
		return 0
	return 1


static func action_started(game: Control, is_hack: bool, is_attack: bool) -> void:
	if is_hack and has_echo(game, "Echo of the Forgotten Directive") and not bool(game.echo_turn_state.get("forgotten_directive_used", false)):
		game.echo_turn_state["forgotten_directive_used"] = true
		var count := int(game.echo_combat_state.get("forgotten_directive_count", 0)) + 1
		game.echo_combat_state["forgotten_directive_count"] = count
		if count % 3 == 0:
			game._apply_random_debuff()
	if is_attack and has_echo(game, "Echo of Overheat Sparks") and not bool(game.echo_turn_state.get("overheat_sparks_used", false)):
		game.echo_turn_state["overheat_sparks_used"] = true


static func attack_damage_bonus(game: Control, is_attack: bool) -> int:
	if not is_attack or not has_echo(game, "Echo of Overheat Sparks"):
		return 0
	if bool(game.echo_turn_state.get("overheat_sparks_used", false)):
		return 0
	return 20


static func ability_used(game: Control, effects: Array, focus_cost: int, target_index: int, target_was_hacked: bool) -> void:
	if focus_cost == 0 and not bool(game.echo_turn_state.get("steady_pulse_used", false)) and has_echo(game, "Echo of Steady Pulse"):
		game.echo_turn_state["steady_pulse_used"] = true
		_grant_block(game, 5, "Echo of Steady Pulse")

	var is_hack := _effects_apply_hacked(effects)
	var is_attack := _effects_deal_damage(effects)
	if target_was_hacked and (is_hack or is_attack) and has_echo(game, "Echo of Improvised Genius"):
		var count := int(game.echo_run_counters.get("improvised_genius", 0)) + 1
		game.echo_run_counters["improvised_genius"] = count
		if count % 4 == 0:
			if game.rng.randi_range(0, 1) == 0:
				game._deal_damage_to_target(10, 0, target_index)
				game._log("Echo of Improvised Genius deals 10 bonus damage.")
			else:
				game._heal(5)

	if has_echo(game, "Echo of the Fractured Choir"):
		if is_hack:
			game.echo_turn_state["fractured_choir_hack"] = true
		else:
			game.echo_turn_state["fractured_choir_other"] = true
		if game.echo_turn_state.get("fractured_choir_hack", false) and game.echo_turn_state.get("fractured_choir_other", false) and not game.echo_turn_state.get("fractured_choir_triggered", false):
			game.echo_turn_state["fractured_choir_triggered"] = true
			game._gain_focus(1, "next_turn")


static func hack_applied(game: Control, target_count: int) -> void:
	if target_count <= 0:
		return
	if target_count >= 3 and has_echo(game, "Echo of the Whisper Net"):
		game._gain_focus(1, "immediate")
	if has_echo(game, "Echo of Pulse Lag") and not bool(game.echo_turn_state.get("pulse_lag_used", false)):
		game.echo_turn_state["pulse_lag_used"] = true
		for index in range(game.enemies.size()):
			if int(game.enemies[index]["hp"]) > 0:
				game._deal_damage_to_target(5, 0, index)
		var count := int(game.echo_combat_state.get("pulse_lag_count", 0)) + 1
		game.echo_combat_state["pulse_lag_count"] = count
		if count % 4 == 0:
			game.player["corruption"] = int(game.player.get("corruption", 0)) + 1
			game._log("Echo of Pulse Lag adds 1 Corruption.")


static func hacked_duration(game: Control, duration: int) -> int:
	if has_echo(game, "Echo of Lingering Code"):
		return duration + 1
	return duration


static func consumable_used(game: Control) -> void:
	if not has_echo(game, "Echo of Blood and Brass"):
		return
	var count := int(game.echo_run_counters.get("blood_and_brass", 0)) + 1
	game.echo_run_counters["blood_and_brass"] = count
	if count % 3 == 0:
		game._heal(roundi(float(int(game.player["max_hp"])) * 0.05))


static func combat_ended(game: Control) -> void:
	if has_echo(game, "Echo of the First Dawn") and not game.combat_took_damage:
		game._player_take_damage(1, true)
		game._log("Echo of the First Dawn costs 1 HP after an untouched fight.")
	if has_echo(game, "Echo of Stubborn Flesh") and _hp_below(game.player, 50) and not bool(game.echo_combat_state.get("stubborn_flesh_used", false)):
		game.echo_combat_state["stubborn_flesh_used"] = true
		game.player["base_max_hp"] = int(game.player["base_max_hp"]) + 3
		game._recalculate_max_hp()
		game._log("Echo of Stubborn Flesh adds 3 Max HP.")


static func elite_or_boss_won(game: Control) -> void:
	if not has_echo(game, "Echo of Rusted Glory"):
		return
	if int(game.player["hp"]) >= int(game.player["max_hp"]):
		game.player["corruption"] = int(game.player.get("corruption", 0)) + 1
		game._log("Echo of Rusted Glory adds 1 Corruption at full HP.")
	else:
		var missing_hp := int(game.player["max_hp"]) - int(game.player["hp"])
		game._heal(roundi(float(missing_hp) * 0.1))
		game._gain_focus(1, "immediate")


static func enemy_targets_player(game: Control, enemy_index: int) -> void:
	if not bool(game.echo_combat_state.get("shattered_gate_pending", false)):
		return
	game.echo_combat_state["shattered_gate_pending"] = false
	if game.rng.randi_range(1, 100) <= 33 and enemy_index >= 0 and enemy_index < game.enemies.size():
		var enemy: Dictionary = game.enemies[enemy_index]
		enemy["hacked"] = maxi(int(enemy.get("hacked", 0)), 1)
		game.enemies[enemy_index] = enemy
		game._log("Echo of the Shattered Gate Hacked %s." % String(enemy.get("name", "an enemy")))


static func overheal(game: Control, excess: int) -> void:
	if excess <= 0 or not has_echo(game, "Echo of the Fleshmonger"):
		return
	var temporary_hp := floori(float(excess) * 0.5)
	if temporary_hp > 0:
		game.player["temporary_hp"] = int(game.player.get("temporary_hp", 0)) + temporary_hp
		game._log("Echo of the Fleshmonger grants %d temporary HP." % temporary_hp)


static func overdrive_used(game: Control, effects: Array, context: Dictionary, cooldown_key: String) -> void:
	if has_echo(game, "Echo of Chrome Memory"):
		_grant_block(game, 4, "Echo of Chrome Memory")
	if not has_echo(game, "Echo of Overdrive's Shadow"):
		return
	var executor := EffectExecutor.new()
	if not executor.execute(effects, context):
		return
	if not cooldown_key.is_empty():
		game.cooldowns[cooldown_key] = int(game.cooldowns.get(cooldown_key, 0)) + 1
	game._log("Echo of Overdrive's Shadow repeats the Overdrive.")


static func _grant_block(game: Control, amount: int, source_name: String) -> void:
	game.player["block"] = int(game.player.get("block", 0)) + amount
	game._log("%s grants %d Block." % [source_name, amount])


static func _hp_below(actor: Dictionary, percent: int) -> bool:
	return int(actor.get("hp", 0)) * 100 < int(actor.get("max_hp", 1)) * percent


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
