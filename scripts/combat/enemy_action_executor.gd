extends RefCounted

const EchoHandler = preload("res://scripts/combat/echo_handler.gd")
const StatusEffectHandler = preload("res://scripts/combat/status_effect_handler.gd")


static func execute(game: Control, index: int) -> void:
	if index < 0 or index >= game.enemies.size():
		push_error("Enemy action index is out of range: %d" % index)
		return
	var enemy: Dictionary = game.enemies[index]
	var intent: Dictionary = enemy["intent"]
	if StatusEffectHandler.prevent_action(game, enemy, false):
		enemy["intent"] = {}
		game.enemies[index] = enemy
		return
	var kind := String(intent.get("kind", "attack"))
	var label := String(intent.get("label", "Attack"))
	var attack_action := kind in ["attack", "multi", "steal", "aoe"] or int(intent.get("damage", 0)) > 0
	if attack_action and bool(enemy.get("stun_next_attack", false)):
		enemy["stun_next_attack"] = false
		if int(enemy.get("hack_after_attack_turn", -1)) == game.turn_number:
			enemy["hack_after_attack_turn"] = -1
		enemy["intent"] = {}
		game.enemies[index] = enemy
		game._log("%s is Stunned and loses %s." % [enemy["name"], label])
		return
	if kind in ["attack", "multi", "steal", "aoe", "mark", "weaken", "rot"]:
		EchoHandler.enemy_targets_player(game, index)
	match kind:
		"attack", "multi", "steal":
			var hits := int(intent.get("hits", 1))
			var damage := int(intent.get("damage", int(enemy["damage"])))
			if kind == "steal":
				var stolen := mini(int(game.player["block"]), int(intent.get("steal", 0)))
				game.player["block"] = int(game.player["block"]) - stolen
				damage += stolen
			for hit in range(hits):
				var hit_damage := damage
				if attack_action:
					hit_damage = _reduced_attack_damage(enemy, hit_damage)
				if int(game.player["marked_turns"]) > 0 and not StatusEffectHandler.has_status(game.player, "gospel_marked"):
					hit_damage = roundi(float(hit_damage) * 1.3)
				if enemy["type"] == "boss_concierge" and label == "Room Charge":
					hit_damage += maxi(1, roundi(float(int(game.player["hp"])) * 0.02))
				if not _redirect_attack(game, index, hit_damage, String(intent.get("damage_type", "physical"))):
					game._player_take_damage(hit_damage, false, index, String(intent.get("damage_type", "physical")))
			game._log("%s uses %s (%d × %d)." % [enemy["name"], label, hits, damage])
		"aoe":
			var aoe_damage := int(intent.get("damage", 10))
			aoe_damage = _reduced_attack_damage(enemy, aoe_damage)
			if int(game.player["marked_turns"]) > 0 and not StatusEffectHandler.has_status(game.player, "gospel_marked"):
				aoe_damage = roundi(float(aoe_damage) * 1.3)
			game._player_take_damage(aoe_damage, false, index, String(intent.get("damage_type", "aoe")))
			game._damage_active_drones(floori(float(aoe_damage) * 0.5))
			game._log("%s uses %s for %d." % [enemy["name"], label, aoe_damage])
		"block":
			enemy["block"] = int(enemy["block"]) + int(intent.get("power", 10))
			game._log("%s uses %s and gains %d Block." % [enemy["name"], label, intent.get("power", 10)])
		"heal":
			var target_index := int(intent.get("target", -1))
			if target_index >= 0 and target_index < game.enemies.size() and int(game.enemies[target_index]["hp"]) > 0:
				if StatusEffectHandler.has_status(game.enemies[target_index], "null_pulse"):
					game._log("%s cannot heal a Null-Pulsed target." % enemy["name"])
					enemy["intent"] = {}
					game.enemies[index] = enemy
					return
				var healed := mini(int(intent.get("power", 8)), int(game.enemies[target_index]["max_hp"]) - int(game.enemies[target_index]["hp"]))
				game.enemies[target_index]["hp"] += healed
				game._log("%s restores %d HP to %s." % [enemy["name"], healed, game.enemies[target_index]["name"]])
			else:
				game._log("%s cannot heal a defeated target." % enemy["name"])
		"mark":
			if int(intent.get("damage", 0)) > 0:
				var mark_damage := _reduced_attack_damage(enemy, int(intent["damage"]))
				game._player_take_damage(mark_damage, false, index, String(intent.get("damage_type", "physical")))
			StatusEffectHandler.apply_to_actor(game.player, "gospel_marked", 2)
			game._log("%s applies Gospel Mark; you take more damage and deal more." % enemy["name"])
		"weaken":
			var weaken_damage := _reduced_attack_damage(enemy, int(intent.get("damage", 0)))
			game._player_take_damage(weaken_damage, false, index, String(intent.get("damage_type", "physical")))
			StatusEffectHandler.apply_to_actor(game.player, "fractured", 2)
			game._log("%s applies Fractured; your attacks are weakened." % enemy["name"])
		"status":
			var status := String(intent.get("status", ""))
			StatusEffectHandler.apply_to_actor(game.player, status, int(intent.get("duration", 1)), int(intent.get("stacks", 1)), intent)
			game._log("%s applies %s." % [enemy["name"], StatusEffectHandler.label(status)])
		"rot":
			var rot_damage := _reduced_attack_damage(enemy, int(intent.get("damage", 0)))
			game._player_take_damage(rot_damage, false, index)
			var rot_status := String(intent.get("status", "fleshrot"))
			StatusEffectHandler.apply_to_actor(game.player, rot_status, int(intent.get("duration", 3)), int(intent.get("stacks", 1)), intent)
			game._log("%s applies %s." % [enemy["name"], StatusEffectHandler.label(rot_status)])
		"summon":
			game._resolve_summon(enemy)
		"absorb":
			game._resolve_absorb_growth(index)
		_:
			push_error("Unsupported enemy action kind: %s" % kind)
	enemy = game.enemies[index]
	if attack_action:
		enemy["next_attack_reduction_percent"] = 0
		enemy["stun_next_attack"] = false
		var redirect_was_used := bool(game.player.get("attack_redirect_armed", false)) and kind in ["attack", "multi", "steal"]
		if redirect_was_used:
			game.player["attack_redirect_armed"] = false
			game.player.erase("attack_redirect_target")
			game.player.erase("attack_redirect_fallback_block")
		if int(enemy.get("hack_after_attack_turn", -1)) == game.turn_number:
			var hack_duration := int(enemy.get("hack_after_attack_duration", 1))
			enemy["hack_after_attack_turn"] = -1
			enemy["hack_after_attack_duration"] = 1
			StatusEffectHandler.apply_to_actor(enemy, "hacked", hack_duration)
			StatusEffectHandler.notify_hacked_applied(game, 1, [index])
	enemy["intent"] = {}
	game.enemies[index] = enemy


static func _reduced_attack_damage(enemy: Dictionary, damage: int) -> int:
	var reduction := clampi(int(enemy.get("next_attack_reduction_percent", 0)), 0, 100)
	return maxi(0, floori(float(damage) * float(100 - reduction) / 100.0))


static func _redirect_attack(game: Control, attacker_index: int, damage: int, damage_type: String) -> bool:
	if not bool(game.player.get("attack_redirect_armed", false)):
		return false
	var target_index := int(game.player.get("attack_redirect_target", -1))
	if target_index < 0 or target_index >= game.enemies.size() or int(game.enemies[target_index].get("hp", 0)) <= 0 or target_index == attacker_index:
		game.player["attack_redirect_armed"] = false
		game.player.erase("attack_redirect_target")
		var fallback_block := int(game.player.get("attack_redirect_fallback_block", 0))
		game.player.erase("attack_redirect_fallback_block")
		if fallback_block > 0:
			game._gain_block(fallback_block, "Redirect Circuit fallback")
		return false
	if damage > 0:
		game._deal_damage_to_target(damage, 0, target_index, "redirected")
	game._trigger_passives("attack_redirected", {
		"attacker_index": attacker_index,
		"target_index": target_index,
	})
	return true
