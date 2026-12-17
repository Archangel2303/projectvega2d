extends RefCounted

const EffectExecutor = preload("res://scripts/combat/effect_executor.gd")
const EchoHandler = preload("res://scripts/combat/echo_handler.gd")
const PassiveHandler = preload("res://scripts/combat/passive_handler.gd")


static func use(game: Control, item_index: int = 0, damage_modifiers: Dictionary = {}) -> bool:
	if game.item_used_this_turn or item_index < 0 or item_index >= game.consumable_inventory.size():
		return false
	var item: Dictionary = game.consumable_inventory[item_index]
	var is_damage_consumable := _is_damage_consumable(item)
	game.damage_action_id += 1
	var passive_modifiers := PassiveHandler.consumable_damage_modifiers(game) if is_damage_consumable else {"bonus_percent": 0, "repeat_percent": 0}
	var armed_modifiers: Dictionary = game.player.get("next_consumable_modifiers", {})
	var matches_armed_item := String(armed_modifiers.get("selected_item_name", "")).is_empty() or String(armed_modifiers.get("selected_item_name", "")) == String(item.get("name", ""))
	var single_target_item := _is_single_target_damage_consumable(item)
	var armed_modifier_applies := is_damage_consumable and matches_armed_item and (not bool(armed_modifiers.get("single_target_only", false)) or single_target_item)
	var bonus_damage := int(damage_modifiers.get("bonus_damage", 0))
	var block_pierce := int(damage_modifiers.get("ignore_block", 0))
	if armed_modifier_applies:
		bonus_damage += int(armed_modifiers.get("bonus_damage", 0))
		block_pierce += int(armed_modifiers.get("ignore_block", 0))
	var hacked_bonus_applies: bool = is_damage_consumable and int(game.player.get("hacked_consumable_target", -1)) == int(game.selected_target) and game.selected_target >= 0 and game.selected_target < game.enemies.size() and int(game.enemies[game.selected_target].get("hacked", 0)) > 0
	if hacked_bonus_applies:
		bonus_damage += int(game.player.get("hacked_consumable_bonus", 0))
	var context := {
		"game": game,
		"actor": game.player,
		"targets": game.enemies,
		"source_name": String(item["name"]),
		"damage_target": Callable(game, "_deal_damage_to_target"),
		"heal": Callable(game, "_heal"),
		"take_damage": Callable(game, "_player_take_damage"),
		"log": Callable(game, "_log"),
		"gain_focus": Callable(game, "_gain_focus"),
		"is_consumable": true,
		"consumable_damage_bonus_percent": int(passive_modifiers.get("bonus_percent", 0)),
		"consumable_repeat_percent": int(passive_modifiers.get("repeat_percent", 0)),
		"consumable_bonus_damage": bonus_damage,
		"consumable_block_pierce_percent": block_pierce,
		"selected_consumable_choice": String(game.selected_consumable_choice),
		"target_index": int(game.selected_target),
		"target_was_hacked": game.selected_target >= 0 and game.selected_target < game.enemies.size() and int(game.enemies[game.selected_target].get("hacked", 0)) > 0,
		"target_hp_before": int(game.enemies[game.selected_target]["hp"]) if game.selected_target >= 0 and game.selected_target < game.enemies.size() else 0,
		"target_max_hp_before": int(game.enemies[game.selected_target]["max_hp"]) if game.selected_target >= 0 and game.selected_target < game.enemies.size() else 1,
	}
	var executor := EffectExecutor.new()
	var previous_player_attack := bool(game.player.get("player_attack_in_progress", false))
	game.player["player_attack_in_progress"] = true
	var execution_succeeded := executor.execute(item.get("effects", []), context)
	game.player["player_attack_in_progress"] = previous_player_attack
	if not execution_succeeded:
		return false
	game.consumable_inventory.remove_at(item_index)
	game.item_used_this_turn = true
	if armed_modifier_applies:
		game.player["next_consumable_modifiers"] = {}
	if hacked_bonus_applies:
		game.player["hacked_consumable_bonus"] = 0
		game.player.erase("hacked_consumable_target")
	if String(item.get("name", "")) == "Scrap Charge":
		game.player["scrap_charge_held"] = false
	game.used_consumables.append(item.duplicate(true))
	game._log("Used %s." % item["name"])
	EchoHandler.consumable_used(game)
	return true


static func _is_damage_consumable(item: Dictionary) -> bool:
	for effect in item.get("effects", []):
		if effect is Dictionary and String(effect.get("type", "")) == "damage":
			return true
	return false


static func _is_single_target_damage_consumable(item: Dictionary) -> bool:
	var found_damage := false
	for effect in item.get("effects", []):
		if not effect is Dictionary or String(effect.get("type", "")) != "damage":
			continue
		found_damage = true
		if String(effect.get("target", "selected")) == "all":
			return false
	return found_damage
