extends RefCounted

const EchoHandler = preload("res://scripts/combat/echo_handler.gd")

const STATUS_INFO := {
	"time_fracture": {"label": "Time Fracture", "kind": "control"},
	"entangled": {"label": "Entangled", "kind": "control"},
	"crystallized": {"label": "Crystallized", "kind": "control"},
	"echocapture": {"label": "Echocapture", "kind": "control"},
	"neuralock": {"label": "Neuralock", "kind": "control"},
	"mindspike": {"label": "Mindspike", "kind": "control"},
	"rustburn": {"label": "Rustburn", "kind": "damage"},
	"fleshrot": {"label": "Fleshrot", "kind": "damage"},
	"scorched": {"label": "Scorched", "kind": "damage"},
	"viral_bloom": {"label": "Viral Bloom", "kind": "damage"},
	"shockrot": {"label": "Shockrot", "kind": "damage"},
	"echoed_trauma": {"label": "Echoed Trauma", "kind": "mark"},
	"chrono_wound": {"label": "Chrono Wound", "kind": "mark"},
	"time_burn": {"label": "Time Burn", "kind": "control"},
	"shellcracked": {"label": "Shellcracked", "kind": "mark"},
	"gospel_marked": {"label": "Gospel Marked", "kind": "mark"},
	"shattermark": {"label": "Shattermark", "kind": "mark"},
	"shattermark_ready": {"label": "Shattermark Ready", "kind": "mark"},
	"backlash_mark": {"label": "Backlash Mark", "kind": "reactive"},
	"chainshock": {"label": "Chainshock", "kind": "reactive"},
	"echoed_pain": {"label": "Echoed Pain", "kind": "reactive"},
	"retaliate": {"label": "Retaliate", "kind": "reactive"},
	"clarity": {"label": "Clarity", "kind": "buff"},
	"waking_dream": {"label": "Waking Dream", "kind": "buff"},
	"cerebral_lash": {"label": "Cerebral Lash", "kind": "buff"},
	"slow_mend": {"label": "Slow Mend", "kind": "buff"},
	"rapid_mend": {"label": "Rapid Mend", "kind": "buff"},
	"lattice_shell": {"label": "Lattice Shell", "kind": "buff"},
	"iron_ward": {"label": "Iron Ward", "kind": "buff"},
	"divine_ward": {"label": "Divine Ward", "kind": "buff"},
	"solar_veil": {"label": "Solar Veil", "kind": "buff"},
	"aegis_mark": {"label": "Aegis Mark", "kind": "buff"},
	"stasis_matrix": {"label": "Stasis Matrix", "kind": "buff"},
	"phase_shift": {"label": "Phase Shift", "kind": "buff"},
	"resist_barrier": {"label": "Resist Barrier", "kind": "buff"},
	"absorption_field": {"label": "Absorption Field", "kind": "buff"},
	"soul_link": {"label": "Soul Link", "kind": "reactive"},
	"wound_leech": {"label": "Wound Leech", "kind": "buff"},
	"null_pulse": {"label": "Null Pulse", "kind": "mark"},
	"fractured": {"label": "Fractured", "kind": "mark"},
	"hacked": {"label": "Hacked", "kind": "mark"},
	"burn": {"label": "Burn", "kind": "damage"},
	"marked": {"label": "Marked", "kind": "mark"},
}


func execute(context: Dictionary, effect: Dictionary) -> void:
	var game: Control = context["game"]
	var actor: Dictionary = context["actor"]
	var operation := String(effect.get("operation", "apply"))
	if operation == "remove_random_debuff":
		game._remove_one_debuff()
		return
	if operation == "remove_all_debuffs":
		while _has_debuff(actor):
			game._remove_one_debuff()
		return
	if operation == "random_debuff":
		game._apply_random_debuff()
		return

	var status := normalize(String(effect.get("status", "")))
	if status.is_empty():
		push_error("StatusEffectHandler requires a status name.")
		return
	var duration := int(effect.get("duration", 1))
	var target_mode := String(effect.get("target", "selected"))
	if target_mode == "self":
		apply_to_actor(actor, status, duration, int(effect.get("stacks", 1)), effect)
		if status == "rapid_mend":
			game._heal(8 * int(effect.get("stacks", 1)))
		return

	var targets: Array = []
	if target_mode == "player":
		targets.append(game.player)
	elif target_mode == "all":
		for enemy in game.enemies:
			targets.append(enemy)
	elif target_mode == "random_enemy":
		var living_targets: Array = []
		for enemy in game.enemies:
			if int(enemy["hp"]) > 0:
				living_targets.append(enemy)
		if not living_targets.is_empty():
			targets.append(living_targets[game.rng.randi_range(0, living_targets.size() - 1)])
	elif target_mode == "above_hp_percent":
		var threshold := int(effect.get("threshold", 75))
		for enemy in game.enemies:
			if int(enemy.get("hp", 0)) > 0 and int(enemy.get("hp", 0)) * 100 > int(enemy.get("max_hp", 1)) * threshold:
				targets.append(enemy)
	elif target_mode == "selected_other":
		var secondary_target := int(context.get("selected_secondary_target", -1))
		if secondary_target >= 0 and secondary_target < game.enemies.size() and secondary_target != game.selected_target:
			targets.append(game.enemies[secondary_target])
	else:
		if game.selected_target >= 0 and game.selected_target < game.enemies.size():
			targets.append(game.enemies[game.selected_target])

	var status_applied := false
	var applied_count := 0
	var applied_enemy_indices: Array[int] = []
	for target_index in range(targets.size()):
		var target = targets[target_index]
		if target is Dictionary and target.has("hp") and int(target["hp"]) <= 0:
			continue
		if bool(effect.get("chrome_only", false)) and not bool(target.get("chrome", false)):
			continue
		if int(effect.get("resist_chance", 0)) > 0 and game.rng.randi_range(1, 100) <= int(effect["resist_chance"]):
			continue
		if has_status(target, "resist_barrier") and game.rng.randi_range(1, 100) <= 20 * stacks(target, "resist_barrier"):
			continue
		var applied_duration := EchoHandler.hacked_duration(game, duration) if status == "hacked" else duration
		var application_effect: Dictionary = effect.duplicate(true)
		if status == "soul_link":
			if target_mode == "player":
				application_effect["linked_target_index"] = game.selected_target
			elif target_mode == "selected":
				application_effect["link_player"] = true
		apply_to_actor(target, status, applied_duration, int(effect.get("stacks", 1)), application_effect)
		status_applied = true
		applied_count += 1
		if status == "hacked" and target is Dictionary:
			var enemy_index: int = game.enemies.find(target)
			if enemy_index >= 0 and not applied_enemy_indices.has(enemy_index):
				applied_enemy_indices.append(enemy_index)
	if status == "hacked" and status_applied:
		context["applied_hacked_targets"] = applied_count
		notify_hacked_applied(game, applied_count, applied_enemy_indices)
	if status_applied:
		context["log"].call("%s applies %s." % [String(context.get("source_name", "Effect")), label(status)])


static func normalize(status: String) -> String:
	return status.to_lower().strip_edges().replace(" ", "_").replace("-", "_")


static func notify_hacked_applied(game: Control, applied_count: int, enemy_indices: Array) -> void:
	if applied_count <= 0:
		return
	if not bool(game.player.get("has_hacked_this_combat", false)):
		game.player["has_hacked_this_combat"] = true
		game._trigger_passives("first_hack", {"applied_hacked_targets": applied_count})
	for enemy_index_value in enemy_indices:
		var enemy_index := int(enemy_index_value)
		game._trigger_passives("hacked_applied", {
			"triggering_enemy_index": enemy_index,
			"target_index": enemy_index,
			"applied_hacked_targets": applied_count,
		})
	game._trigger_passives("hack_applied", {"applied_hacked_targets": applied_count})
	EchoHandler.hack_applied(game, applied_count)


static func label(status: String) -> String:
	var entry: Dictionary = STATUS_INFO.get(normalize(status), {})
	return String(entry.get("label", normalize(status).capitalize().replace("_", " ")))


static func supports_status(status: String) -> bool:
	return STATUS_INFO.has(normalize(status))


static func status_names() -> Array[String]:
	var result: Array[String] = []
	for status in STATUS_INFO:
		result.append(String(status))
	return result


static func glossary_definition(status: String) -> String:
	var key := normalize(status)
	if not supports_status(key):
		return ""
	return _description(key, {"stacks": 1, "duration": 2, "data": {}})


static func apply_to_actor(actor: Dictionary, status: String, duration: int, stacks: int = 1, effect: Dictionary = {}) -> void:
	var key := normalize(status)
	if key.is_empty():
		push_error("Cannot apply an unnamed status.")
		return
	if not supports_status(key):
		push_error("Cannot apply unsupported status: %s" % key)
		return
	var statuses: Dictionary = actor.get("status_effects", {})
	var previous: Dictionary = statuses.get(key, {})
	var stack_cap := clampi(int(effect.get("stack_cap", _default_stack_cap(key))), 1, 9999)
	var updated_stacks := mini(stack_cap, maxi(0, int(previous.get("stacks", 0))) + clampi(stacks, 1, 9999))
	var status_data: Dictionary = previous.get("data", {}).duplicate(true)
	if effect.has("amount"):
		status_data["amount"] = effect["amount"]
	if effect.has("percent"):
		status_data["percent"] = effect["percent"]
	if effect.has("target_index"):
		status_data["target_index"] = effect["target_index"]
	if effect.has("linked_target_index"):
		status_data["linked_target_index"] = effect["linked_target_index"]
	if effect.has("link_player"):
		status_data["link_player"] = effect["link_player"]
	statuses[key] = {
		"stacks": updated_stacks,
		"duration": maxi(int(previous.get("duration", 0)), duration),
		"data": status_data,
		"skip_next_tick": true,
	}
	actor["status_effects"] = statuses
	if key == "null_pulse":
		actor["block"] = 0
	match key:
		"fractured":
			actor["weak_turns"] = maxi(int(actor.get("weak_turns", 0)), duration)
		"gospel_marked":
			actor["marked_turns"] = maxi(int(actor.get("marked_turns", 0)), duration)
		"viral_bloom":
			actor["viral_percent"] = maxf(float(actor.get("viral_percent", 0.0)), float(effect.get("percent", 0.03)))
		"hacked":
			actor["hacked"] = maxi(int(actor.get("hacked", 0)), duration)
		"marked":
			actor["marked"] = maxi(int(actor.get("marked", 0)), duration)
		"burn":
			actor["burn"] = maxi(int(actor.get("burn", 0)), stacks)


static func stacks(actor: Dictionary, status: String) -> int:
	var statuses: Dictionary = actor.get("status_effects", {})
	var entry: Dictionary = statuses.get(normalize(status), {})
	return int(entry.get("stacks", 0))


static func has_status(actor: Dictionary, status: String) -> bool:
	return stacks(actor, status) > 0


static func effective_stacks(actor: Dictionary, status: String) -> int:
	var key := normalize(status)
	var count := stacks(actor, key)
	var soft_cap := 0
	match key:
		"viral_bloom":
			soft_cap = 6
		"shellcracked":
			soft_cap = 8
		"fractured", "rustburn":
			soft_cap = 10
	if soft_cap > 0 and count > soft_cap:
		return soft_cap + ceili(float(count - soft_cap) * 0.5)
	return count


static func modify_outgoing_damage(actor: Dictionary, target: Dictionary, damage: int) -> int:
	var result := float(damage)
	result *= maxf(0.0, 1.0 - 0.05 * float(effective_stacks(actor, "fractured")))
	result *= 1.0 + 0.25 * float(stacks(actor, "gospel_marked"))
	if has_status(target, "shattermark_ready"):
		result *= 1.6
	return maxi(1, roundi(result)) if damage > 0 else 0


static func modify_incoming_damage(actor: Dictionary, damage: int, damage_type: String = "physical") -> int:
	var result := float(damage)
	result *= 1.0 + 0.30 * float(effective_stacks(actor, "gospel_marked"))
	result *= 1.0 + 0.30 * float(stacks(actor, "echoed_trauma"))
	result *= 1.0 + 0.12 * float(effective_stacks(actor, "shellcracked"))
	result *= 1.0 + 0.15 * float(stacks(actor, "crystallized"))
	if damage_type in ["aoe", "status"]:
		result *= 1.0 - 0.25 * float(stacks(actor, "lattice_shell"))
	if damage_type == "fire" and has_status(actor, "lattice_shell"):
		result *= 1.25
	if damage_type == "physical":
		result *= 1.0 - 0.25 * float(stacks(actor, "iron_ward"))
	result *= 1.0 - 0.15 * float(stacks(actor, "divine_ward"))
	return maxi(1, roundi(result)) if damage > 0 else 0


static func critical_damage(game: Control, damage: int, target_index: int = -1) -> int:
	var waking_dream: Dictionary = game.player.get("status_effects", {}).get("waking_dream", {})
	var chance := int(waking_dream.get("data", {}).get("focus_gains", 0)) * 10
	chance += int(game._passive_crit_chance_bonus(target_index))
	chance = mini(100, chance)
	if chance > 0 and game.rng.randi_range(1, 100) <= chance:
		game._log("Critical hit!")
		return roundi(float(damage) * 1.5)
	return damage


static func focus_gained(actor: Dictionary) -> void:
	if has_status(actor, "waking_dream"):
		var statuses: Dictionary = actor.get("status_effects", {})
		var entry: Dictionary = statuses["waking_dream"]
		entry["data"]["focus_gains"] = int(entry.get("data", {}).get("focus_gains", 0)) + 1
		statuses["waking_dream"] = entry
		actor["status_effects"] = statuses


static func prevent_action(game: Control, actor: Dictionary, is_player: bool) -> bool:
	if consume_one(actor, "time_fracture"):
		game._log("%s loses an action to Time Fracture." % ("You" if is_player else String(actor.get("name", "Enemy"))))
		return true
	if not is_player and has_status(actor, "time_burn"):
		var cost := maxi(1, roundi(float(actor.get("hp", 1)) * 0.25))
		actor["hp"] = maxi(0, int(actor["hp"]) - cost)
		consume_one(actor, "time_burn")
		game._log("%s loses the action to Time Burn and loses %d HP." % [String(actor.get("name", "Enemy")), cost])
		return true
	if has_status(actor, "entangled") and game.rng.randi_range(1, 100) <= 50:
		game._log("%s is Entangled and loses the action." % ("You" if is_player else String(actor.get("name", "Enemy"))))
		return true
	if has_status(actor, "crystallized") and game.rng.randi_range(1, 100) <= 33:
		game._log("%s remains Crystallized and loses the action." % ("You" if is_player else String(actor.get("name", "Enemy"))))
		return true
	return false


static func resolve_player_turn_start(game: Control) -> bool:
	if not has_status(game.player, "time_burn"):
		return false
	var cost := maxi(1, roundi(float(game.player["hp"]) * 0.25))
	game._player_take_damage(cost, true)
	consume_one(game.player, "time_burn")
	game._log("Time Burn skips your turn and costs %d HP." % cost)
	return true


static func tick_turn_start(game: Control, actor: Dictionary, is_player: bool) -> void:
	var statuses: Dictionary = actor.get("status_effects", {})
	for key in statuses.keys():
		var entry: Dictionary = statuses[key]
		var count := int(entry.get("stacks", 1))
		var max_hp := int(actor.get("max_hp", 1))
		match String(key):
			"neuralock":
				if is_player:
					game.player["focus"] = maxi(0, int(game.player["focus"]) - 5 * count)
					game._log("Neuralock drains %d Focus." % (5 * count))
			"mindspike":
				if is_player:
					game.player["focus"] = maxi(0, int(game.player["focus"]) - 10 * count)
					game._log("Mindspike drains %d Focus." % (10 * count))
			"rustburn":
				_apply_status_damage(game, actor, maxi(1, roundi(float(max_hp) * 0.04 * effective_stacks(actor, "rustburn"))), is_player, "Rustburn")
			"fleshrot":
				_apply_status_damage(game, actor, maxi(1, roundi(float(actor.get("hp", 1)) * 0.03 * count)), is_player, "Fleshrot")
			"scorched":
				_apply_status_damage(game, actor, maxi(1, roundi(float(max_hp) * 0.05 * count)), is_player, "Scorched")
			"viral_bloom":
				_apply_status_damage(game, actor, maxi(1, roundi(float(actor.get("hp", 1)) * 0.03 * effective_stacks(actor, "viral_bloom"))), is_player, "Viral Bloom")
				if not is_player and game.rng.randi_range(1, 100) <= 33:
					for neighbor_index in range(game.enemies.size()):
						if game.enemies[neighbor_index] == actor:
							for adjacent in [neighbor_index - 1, neighbor_index + 1]:
								if adjacent >= 0 and adjacent < game.enemies.size() and int(game.enemies[adjacent]["hp"]) > 0:
									apply_to_actor(game.enemies[adjacent], "viral_bloom", int(entry.get("duration", 1)), 1, {"percent": 0.03})
			"shockrot":
				var shock_damage := maxi(1, roundi(float(actor.get("hp", 1)) * 0.02 * count))
				_apply_status_damage(game, actor, shock_damage, is_player, "Shockrot")
				if not is_player:
					for neighbor_index in range(game.enemies.size()):
						if game.enemies[neighbor_index] == actor:
							for adjacent in [neighbor_index - 1, neighbor_index + 1]:
								if adjacent >= 0 and adjacent < game.enemies.size() and int(game.enemies[adjacent]["hp"]) > 0:
									game.enemies[adjacent]["hp"] = maxi(0, int(game.enemies[adjacent]["hp"]) - shock_damage)
			"slow_mend":
				if is_player:
					game._heal(4 * count)
				elif actor.has("hp"):
					actor["hp"] = mini(max_hp, int(actor["hp"]) + 4 * count)
			"rapid_mend":
				if is_player:
					game._heal(2 * count)
				elif actor.has("hp"):
					actor["hp"] = mini(max_hp, int(actor["hp"]) + 2 * count)
			"chrono_wound":
				entry["data"]["ticks"] = int(entry.get("data", {}).get("ticks", 0)) + 1
				if int(entry["data"]["ticks"]) >= 2:
					var burst := maxi(1, roundi(float(max_hp) * 0.06 * count)) + int(entry["data"].get("damage_taken", 0)) / 2
					_apply_status_damage(game, actor, burst, is_player, "Chrono Wound")
					entry["duration"] = 0
		statuses[key] = entry
	actor["status_effects"] = statuses


static func finish_turn(game: Control, actor: Dictionary, is_player: bool) -> void:
	if is_player:
		if has_status(actor, "clarity") and not game.combat_took_damage:
			game._gain_focus(1, "immediate")
		var pain := stacks(actor, "echoed_pain")
		if pain > 0:
			var last_damage := int(actor.get("last_damage_taken", 0))
			if last_damage > 0:
				game._player_take_damage(last_damage * pain, true)
		actor["last_damage_taken"] = 0
		game.combat_took_damage = false


static func consume_one(actor: Dictionary, status: String) -> bool:
	var statuses: Dictionary = actor.get("status_effects", {})
	var key := normalize(status)
	if not statuses.has(key):
		return false
	var entry: Dictionary = statuses[key]
	var remaining := int(entry.get("stacks", 0)) - 1
	if remaining <= 0:
		statuses.erase(key)
	else:
		entry["stacks"] = remaining
		statuses[key] = entry
	actor["status_effects"] = statuses
	return true


static func remove_one_debuff(actor: Dictionary, rng: RandomNumberGenerator = null) -> bool:
	var removable: Array[String] = []
	var statuses: Dictionary = actor.get("status_effects", {})
	for key in statuses.keys():
		var info: Dictionary = STATUS_INFO.get(String(key), {})
		if String(info.get("kind", "")) in ["control", "damage", "mark"]:
			removable.append(String(key))
	if removable.is_empty():
		return false
	var selected := removable[0] if rng == null else removable[rng.randi_range(0, removable.size() - 1)]
	var entry: Dictionary = statuses[selected]
	entry["stacks"] = int(entry.get("stacks", 1)) - 1
	if int(entry["stacks"]) <= 0:
		statuses.erase(selected)
	else:
		statuses[selected] = entry
	actor["status_effects"] = statuses
	match selected:
		"fractured":
			actor["weak_turns"] = 0
		"gospel_marked":
			actor["marked_turns"] = 0
		"viral_bloom":
			actor["viral_percent"] = 0.0
	return true


static func consume_damage_barrier(game: Control, actor: Dictionary, incoming: int) -> int:
	var trigger_turns: Dictionary = actor.get("status_trigger_turns", {})
	if has_status(actor, "solar_veil"):
		if int(trigger_turns.get("solar_veil", -1)) != game.turn_number:
			trigger_turns["solar_veil"] = game.turn_number
			actor["status_trigger_turns"] = trigger_turns
			return 0
	if has_status(actor, "phase_shift"):
		consume_one(actor, "phase_shift")
		return 0
	if has_status(actor, "stasis_matrix"):
		var absorbed := mini(incoming, stacks(actor, "stasis_matrix"))
		var statuses: Dictionary = actor.get("status_effects", {})
		var entry: Dictionary = statuses["stasis_matrix"]
		entry["stacks"] = int(entry["stacks"]) - absorbed
		if int(entry["stacks"]) <= 0:
			statuses.erase("stasis_matrix")
		else:
			statuses["stasis_matrix"] = entry
		actor["status_effects"] = statuses
		return incoming - absorbed
	if has_status(actor, "aegis_mark"):
		if int(trigger_turns.get("aegis_mark", -1)) != game.turn_number:
			trigger_turns["aegis_mark"] = game.turn_number
			actor["status_trigger_turns"] = trigger_turns
			return roundi(float(incoming) * 0.5)
	return incoming


static func after_damage_to_player(game: Control, amount: int, attacker_index: int) -> void:
	if amount <= 0:
		return
	if int(game.get("status_reaction_depth")) > 0:
		return
	game.status_reaction_depth = int(game.status_reaction_depth) + 1
	var actor: Dictionary = game.player
	var statuses: Dictionary = actor.get("status_effects", {})
	if statuses.has("echoed_trauma"):
		consume_one(actor, "echoed_trauma")
	if statuses.has("chrono_wound"):
		var entry: Dictionary = statuses["chrono_wound"]
		entry["data"]["damage_taken"] = int(entry.get("data", {}).get("damage_taken", 0)) + amount
		statuses["chrono_wound"] = entry
		actor["status_effects"] = statuses
	if has_status(actor, "backlash_mark") and attacker_index >= 0 and attacker_index < game.enemies.size():
		game._deal_damage_to_target(roundi(float(amount) * 0.6), 0, attacker_index)
	if has_status(actor, "retaliate") and not bool(game.echo_turn_state.get("retaliate_triggered", false)):
		game.echo_turn_state["retaliate_triggered"] = true
		for index in range(game.enemies.size()):
			if int(game.enemies[index]["hp"]) > 0:
				game._deal_damage_to_target(maxi(1, roundi(float(amount) * 0.15)), 0, index)
	if has_status(actor, "absorption_field"):
		game._heal(maxi(1, roundi(float(amount) * 0.05)))
	if has_status(actor, "soul_link"):
		var link: Dictionary = actor["status_effects"]["soul_link"]
		var linked_index := int(link.get("data", {}).get("linked_target_index", -1))
		if linked_index >= 0 and linked_index < game.enemies.size() and int(game.enemies[linked_index]["hp"]) > 0:
			var shared := maxi(1, roundi(float(amount) * 0.5))
			game.enemies[linked_index]["hp"] = maxi(0, int(game.enemies[linked_index]["hp"]) - shared)
	game.status_reaction_depth = int(game.status_reaction_depth) - 1


static func after_damage_to_enemy(game: Control, target_index: int, damage: int) -> void:
	if target_index < 0 or target_index >= game.enemies.size() or damage <= 0:
		return
	if int(game.get("status_reaction_depth")) > 0:
		return
	game.status_reaction_depth = int(game.status_reaction_depth) + 1
	var target: Dictionary = game.enemies[target_index]
	if has_status(target, "echoed_trauma"):
		consume_one(target, "echoed_trauma")
	if has_status(target, "shattermark_ready"):
		consume_one(target, "shattermark_ready")
	if has_status(game.player, "wound_leech") and damage >= maxi(1, roundi(float(target["max_hp"]) * 0.05)):
		game._heal(stacks(game.player, "wound_leech"))
	if has_status(target, "backlash_mark"):
		game._player_take_damage(roundi(float(damage) * 0.6), true)
	if has_status(target, "soul_link"):
		var link: Dictionary = target["status_effects"]["soul_link"]
		if bool(link.get("data", {}).get("link_player", false)):
			game._player_take_damage(maxi(1, roundi(float(damage) * 0.5)), true)
	if has_status(target, "chainshock"):
		for adjacent in [target_index - 1, target_index + 1]:
			if adjacent >= 0 and adjacent < game.enemies.size() and int(game.enemies[adjacent]["hp"]) > 0:
				game._deal_damage_to_target(maxi(1, roundi(float(damage) * 0.15)), 0, adjacent)
	game.enemies[target_index] = target
	game.status_reaction_depth = int(game.status_reaction_depth) - 1


static func on_enemy_defeated(game: Control, target_index: int) -> void:
	if target_index < 0 or target_index >= game.enemies.size():
		return
	var target: Dictionary = game.enemies[target_index]
	if not has_status(target, "scorched") or bool(target.get("scorched_exploded", false)):
		return
	target["scorched_exploded"] = true
	game.enemies[target_index] = target
	var burst := maxi(1, roundi(float(target.get("max_hp", 1)) * 0.05))
	for adjacent in [target_index - 1, target_index + 1]:
		if adjacent >= 0 and adjacent < game.enemies.size() and int(game.enemies[adjacent]["hp"]) > 0:
			game.enemies[adjacent]["hp"] = maxi(0, int(game.enemies[adjacent]["hp"]) - burst)
			if int(game.enemies[adjacent]["hp"]) <= 0:
				on_enemy_defeated(game, adjacent)
			if int(game.enemies[adjacent]["hp"]) > 0 and game.rng.randi_range(1, 100) <= 50:
				apply_to_actor(game.enemies[adjacent], "scorched", 3)
	game._log("Scorched death burst deals %d damage to adjacent enemies." % burst)


static func describe(actor: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var statuses: Dictionary = actor.get("status_effects", {})
	for key in statuses.keys():
		var entry: Dictionary = statuses[key]
		if int(entry.get("stacks", 0)) <= 0:
			continue
		var status_name := String(key)
		var status_label := label(status_name)
		result.append({
			"label": "%s · %d" % [status_label.to_upper(), int(entry["stacks"])],
			"description": _description(status_name, entry),
			"kind": String(STATUS_INFO.get(status_name, {}).get("kind", "mark")),
		})
	return result


static func _description(status: String, entry: Dictionary) -> String:
	var count := int(entry.get("stacks", 1))
	var turns := int(entry.get("duration", 0))
	match status:
		"time_fracture": return "Time Fracture: the affected combatant's next action is skipped without spending Focus; this effect is consumed when the action is lost."
		"entangled": return "Entangled: 50%% chance to lose each action. %d turn(s) remaining." % turns
		"crystallized": return "Crystallized: take 15%% more damage and have a 33%% chance to lose each action. %d turn(s) remaining." % turns
		"neuralock": return "Neuralock: lose %d Focus at turn start. %d turn(s) remaining." % [5 * count, turns]
		"mindspike": return "Mindspike: lose %d Focus at turn start. %d turn(s) remaining." % [10 * count, turns]
		"rustburn": return "Rustburn: lose 4%% Max HP per stack at turn start. %d stack(s), %d turn(s)." % [count, turns]
		"fleshrot": return "Fleshrot: lose 3%% current HP per stack at turn start. %d stack(s), %d turn(s)." % [count, turns]
		"scorched": return "Scorched: lose 5%% Max HP per stack at turn start. %d stack(s), %d turn(s)." % [count, turns]
		"viral_bloom": return "Viral Bloom: lose 3%% current HP per stack at turn start. %d stack(s), %d turn(s)." % [count, turns]
		"shockrot": return "Shockrot: lose 2%% current HP per stack and damage adjacent enemies. %d stack(s), %d turn(s)." % [count, turns]
		"echoed_trauma": return "Echoed Trauma: the next hit taken deals 30%% more damage."
		"chrono_wound": return "Chrono Wound: detonates after two turns for 6%% Max HP plus half the damage taken while marked."
		"time_burn": return "Time Burn: lose 25%% current HP and skip your next action."
		"shellcracked": return "Shellcracked: take 12%% more damage per stack. %d stack(s)." % count
		"gospel_marked": return "Gospel Marked: deal 25%% more attack damage and take 30%% more incoming damage per stack. %d stack(s), %d turn(s) remaining." % [count, turns]
		"shattermark": return "Shattermark: when this mark expires, the next attack against the target deals 60%% more damage. %d turn(s) remaining." % turns
		"shattermark_ready": return "Shattermark expired: the next attack against this target deals 60%% more damage."
		"backlash_mark": return "Backlash Mark: reflect 60%% of damage taken."
		"chainshock": return "Chainshock: hits deal 15%% damage to one adjacent enemy."
		"echoed_pain": return "Echoed Pain: repeat non-DoT damage taken at turn end."
		"retaliate": return "Retaliate: the first hit each turn reflects 15%% damage to all enemies."
		"clarity": return "Clarity: if you took no damage since the previous turn, gain 1 Focus."
		"slow_mend": return "Slow Mend: recover 4 HP at turn start."
		"rapid_mend": return "Rapid Mend: recover 2 HP at turn start after its initial application."
		"lattice_shell": return "Lattice Shell: take 25%% less AoE/status damage; weak to Fire."
		"iron_ward": return "Iron Ward: take 25%% less physical damage."
		"divine_ward": return "Divine Ward: take 15%% less damage."
		"solar_veil": return "Solar Veil: nullifies the next damage instance."
		"aegis_mark": return "Aegis Mark: reduces the next hit by 50%%."
		"stasis_matrix": return "Stasis Matrix: absorbs %d damage." % count
		"phase_shift": return "Phase Shift: negates the next damage instance."
		"resist_barrier": return "Resist Barrier: reduces status application chance by 20%%."
		"absorption_field": return "Absorption Field: converts 5%% of incoming damage into healing."
		"wound_leech": return "Wound Leech: qualifying hits heal 1 HP per stack."
		"waking_dream": return "Waking Dream: %d%% critical chance from Focus gained; critical hits deal 150%% damage." % (int(entry.get("data", {}).get("focus_gains", 0)) * 10)
		"cerebral_lash": return "Cerebral Lash: spending at least 2 Focus empowers your next damaging skill by 15%% per stack."
		"echocapture": return "Echocapture: your next skill is replaced with a random available skill and targets a random enemy."
		"null_pulse": return "Null Pulse: prevents healing and removes Block."
		"fractured": return "Fractured: deal 5%% less damage per stack. %d stack(s), %d turn(s)." % [count, turns]
		_:
			return "%s: %d stack(s), %d turn(s)." % [label(status), count, turns]


static func _apply_status_damage(game: Control, actor: Dictionary, amount: int, is_player: bool, source: String) -> void:
	if is_player:
		game._player_take_damage(amount, true, -1, "status")
	else:
		actor["hp"] = maxi(0, int(actor["hp"]) - amount)
		if int(actor["hp"]) <= 0:
			for index in range(game.enemies.size()):
				if game.enemies[index] == actor:
					on_enemy_defeated(game, index)
					break
	game._log("%s deals %d damage." % [source, amount])


static func tick_status_durations(actor: Dictionary) -> void:
	var statuses: Dictionary = actor.get("status_effects", {})
	for key in statuses.keys():
		var entry: Dictionary = statuses[key]
		if int(entry.get("duration", 0)) <= 0:
			continue
		if String(key) == "time_fracture":
			continue
		if bool(entry.get("skip_next_tick", false)):
			entry["skip_next_tick"] = false
			statuses[key] = entry
			continue
		entry["duration"] = int(entry.get("duration", 0)) - 1
		if int(entry["duration"]) <= 0:
			statuses.erase(key)
			match String(key):
				"fractured":
					actor["weak_turns"] = 0
				"gospel_marked":
					actor["marked_turns"] = 0
				"viral_bloom":
					actor["viral_percent"] = 0.0
				"hacked", "marked", "burn":
					actor[String(key)] = 0
			if String(key) == "shattermark":
				statuses["shattermark_ready"] = {"stacks": 1, "duration": 0, "data": {}}
		else:
			statuses[key] = entry
	actor["status_effects"] = statuses


static func _default_stack_cap(status: String) -> int:
	return 9999


static func _has_debuff(actor: Dictionary) -> bool:
	var statuses: Dictionary = actor.get("status_effects", {})
	for key in statuses.keys():
		var info: Dictionary = STATUS_INFO.get(String(key), {})
		if String(info.get("kind", "")) in ["control", "damage", "mark"]:
			return true
	return int(actor.get("weak_turns", 0)) > 0 or int(actor.get("marked_turns", 0)) > 0 or float(actor.get("viral_percent", 0.0)) > 0.0
