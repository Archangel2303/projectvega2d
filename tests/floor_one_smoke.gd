extends SceneTree

const MAIN_SCENE = preload("res://scenes/main.tscn")
const FloorData = preload("res://scripts/floor_one_data.gd")
const FloorMapGenerator = preload("res://scripts/floor_map_generator.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	if not _test_generated_floor_maps():
		return

	var game := MAIN_SCENE.instantiate() as Control
	root.add_child(game)
	await process_frame
	if not _expect(String(game.get("state")) == "title", "A new game should open on the title screen.") or not _expect(int(game.get("metal_level")) >= 1, "The title screen should load the saved Metal Level."):
		return
	game.call("_show_main_menu")
	if not _expect(String(game.get("state")) == "main_menu", "The title screen should lead to the main menu."):
		return
	game.call("_start_new_run")
	if not _expect(String(game.get("state")) == "map", "A new run should begin at the generated floor map."):
		return
	var starting_loadout: Dictionary = game.get("loadout")
	if not _expect(game.get("augment_inventory").is_empty(), "A new run should not start with an augment equipped or carried."):
		return
	for slot in ["Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "Core", "Extra 1", "Extra 2", "Extra 3"]:
		if not _expect(starting_loadout[slot].is_empty(), "Starting augment slot %s should be empty." % slot):
			return
	var starting_actions: Array = game.call("_actions_for_battle_menu")
	if not _expect(
		starting_actions.size() == 2
		and String(starting_actions[0]["key"]) == "punch"
		and String(starting_actions[1]["key"]) == "block",
		"Punch and Block should be the only starting abilities."
	):
		return
	var floor_map: Dictionary = game.get("floor_map")
	var generated_rows: Array = floor_map.get("rows", [])
	var first_position: Vector2 = game.call("_map_node_position", {"row": 0, "column": 0})
	var boss_position: Vector2 = game.call("_map_node_position", {"row": generated_rows.size() - 1, "column": 0})
	if not _expect(first_position.y > boss_position.y, "Floor map positions should ascend toward the boss."):
		return
	if not _expect(generated_rows.size() >= 10 and generated_rows.size() <= 12, "A floor map should have 8–10 encounter layers before the Rest and boss."):
		return
	game.call("_draw_map_ui")
	var map_scroll: ScrollContainer
	for child in game.get_children():
		if child is ScrollContainer:
			map_scroll = child
			break
	if not _expect(map_scroll != null, "The map UI should provide a vertical scroll container."):
		return
	await process_frame
	if not _expect(map_scroll.get_child(0).size.y > map_scroll.size.y and map_scroll.scroll_vertical > 0, "The map should be taller than its viewport and scroll to the current climb depth."):
		return
	var map_canvas := map_scroll.get_child(0) as Control
	var rendered_connections := 0
	for child in map_canvas.get_children():
		if child is Line2D:
			rendered_connections += 1
			var line := child as Line2D
			if not _expect(line.points.size() == 2 and line.points[0] != line.points[1], "Each map connection should render as a non-zero two-point line."):
				return
	if not _expect(rendered_connections > 0, "The map should render the generated route connections."):
		return
	var event_label := str(game.call("_map_node_label", {"type": "event", "title": "Fractured Hallway"}))
	if not _expect(event_label.contains("?") and not event_label.contains("Fractured Hallway"), "Random encounters should be shown as ? on the map."):
		return

	var start_id := String(floor_map["start_id"])
	game.call("_enter_map_node", start_id)
	if not _expect(String(game.get("state")) == "battle", "The map's start node should enter combat."):
		return
	var enemies: Array = game.get("enemies")
	if not _expect(enemies.size() == 2, "The opening map node should use its encounter template."):
		return
	if not _expect(not enemies[0]["intent"].is_empty() and not enemies[1]["intent"].is_empty(), "Opening enemies should forecast their actions."):
		return
	var first_hp := int(enemies[0]["hp"])
	game.call("_perform_action", "punch")
	enemies = game.get("enemies")
	if not _expect(int(enemies[0]["hp"]) == first_hp - 5, "Punch should deal 5 damage."):
		return
	game.call("_perform_action", "block")
	var player_state: Dictionary = game.get("player")
	if not _expect(int(player_state["focus"]) == 1, "Punch and Block should each spend 1 Focus."):
		return
	if not _expect(int(player_state["block"]) == 7 and int(player_state["hp"]) == 100, "Starting Block should grant 7 Block without self-damage."):
		return
	var hp_before_enemy_turn := int(player_state["hp"])
	game.call("_perform_action", "end_turn")
	if not _expect(int(game.get("turn_number")) == 2, "Ending the turn should advance the round."):
		return
	if not _expect(int(player_state["block"]) < 12 or int(player_state["hp"]) < hp_before_enemy_turn, "Enemy actions should resolve at end of turn."):
		return
	game.call("_perform_action", "item")
	player_state = game.get("player")
	var remaining_items: Array = game.get("consumable_inventory")
	if not _expect(int(player_state["hp"]) == 100 and remaining_items.is_empty(), "Healing consumable should apply and be consumed."):
		return

	var node_visits := 1
	while String(game.get("state")) != "complete" and node_visits < 20:
		var current_state := String(game.get("state"))
		if current_state == "map":
			var next_id := _choose_reachable_node(game)
			if not _expect(not next_id.is_empty(), "Every non-boss path should expose a connected next node."):
				return
			game.call("_enter_map_node", next_id)
			node_visits += 1
		elif current_state == "battle":
			var current_node: Dictionary = game.get("current_node")
			var is_boss := String(current_node.get("type", "")) == "boss"
			_defeat_all_enemies(game)
			var expected_state := "boss_reward" if is_boss else "reward"
			if not _expect(String(game.get("state")) == expected_state, "Combat victory should open the correct reward container."):
				return
			var container: Dictionary = game.get("reward_container")
			var vial: Dictionary = container.get("nanite_vial", {})
			var choices: Array = vial.get("choices", [])
			if not _expect(int(container.get("nanites", 0)) > 0 and choices.size() == 3, "Reward container should include Nanites and three augment choices."):
				return
			var chosen_names: Array[String] = []
			for augment in choices:
				chosen_names.append(String(augment["name"]))
			if not _expect(chosen_names[0] != chosen_names[1] and chosen_names[1] != chosen_names[2] and chosen_names[0] != chosen_names[2], "Nanite Vial choices should be distinct."):
				return
			var nanites_before := int(player_state.get("nanites", 0))
			game.call("_select_reward_augment", 0)
			game.call("_claim_rewards")
			if not _expect(String(game.get("state")) == "reward_equip", "Claiming an augment should prompt whether to equip it.") or not _expect(not game.get("pending_reward_augment").is_empty(), "The equip prompt should retain the selected augment."):
				return
			var pending_augment: Dictionary = game.get("pending_reward_augment")
			var compatible_slots: Array[String] = game.call("_empty_compatible_slots", pending_augment)
			var equipped_slot := compatible_slots[0] if not compatible_slots.is_empty() else ""
			game.call("_resolve_reward_augment_equip", equipped_slot)
			if is_boss:
				if not _expect(String(game.get("state")) == "complete", "Claiming the boss reward should complete the floor."):
					return
				if not _expect(int(player_state["nanites"]) > nanites_before, "Claiming the boss container should grant Nanites."):
					return
			elif not _expect(String(game.get("state")) == "map", "Resolving the augment equip prompt should return to the floor map."):
				return
		elif current_state == "event":
			game.call("_resolve_event_choice", "salvage")
			if not _expect(String(game.get("state")) == "map", "Resolving an event should return to the map."):
				return
		elif current_state == "shop":
			game.call("_leave_shop")
			if not _expect(String(game.get("state")) == "map", "Leaving the shop should return to the map."):
				return
		elif current_state == "rest":
			game.call("_take_rest")
			if not _expect(String(game.get("state")) == "map", "Resting should return to the map before the boss node."):
				return
		else:
			if not _expect(false, "Unexpected floor traversal state: %s." % current_state):
				return

	if not _expect(String(game.get("state")) == "complete", "The generated map should lead to its boss."):
		return
	player_state["nanites"] = 40
	var inventory_before: int = game.get("consumable_inventory").size()
	game.set("current_node", {"connections": []})
	game.set("state", "shop")
	game.call("_buy_shop_item", "Nanite Injection Vial", 40)
	if not _expect(int(player_state["nanites"]) == 0 and game.get("consumable_inventory").size() == inventory_before + 1, "The trader should exchange run Nanites for a consumable."):
		return
	player_state["nanites"] = 0
	game.set("state", "event")
	game.call("_resolve_event_choice", "salvage")
	if not _expect(int(player_state["nanites"]) == 25, "The salvage event should grant run-local Nanites."):
		return
	print("Floor 1 smoke test passed: generated branching map, combat, events/shops/rest, rewards, and boss.")
	game.free()
	quit()


func _choose_reachable_node(game: Control) -> String:
	var accessible: Array = game.get("accessible_node_ids")
	var nodes: Dictionary = game.get("floor_map")["nodes"]
	var preferred_types := ["event", "combat", "elite", "shop", "rest", "boss"]
	for preferred in preferred_types:
		for node_id in accessible:
			if String(nodes[String(node_id)]["type"]) == preferred:
				return String(node_id)
	return ""


func _defeat_all_enemies(game: Control) -> void:
	var enemies: Array = game.get("enemies")
	for index in range(enemies.size()):
		var enemy: Dictionary = enemies[index]
		enemy["hp"] = 0
		enemies[index] = enemy
	game.set("enemies", enemies)
	game.call("_check_combat_state")


func _test_generated_floor_maps() -> bool:
	var rng := RandomNumberGenerator.new()
	var layout_ids: Dictionary = {}
	var maps_with_early_rest := 0
	for seed in range(100):
		rng.seed = seed + 1
		var boss: Dictionary = FloorData.boss_pool()[seed % FloorData.boss_pool().size()]
		var generated := FloorMapGenerator.generate(rng, boss)
		layout_ids[int(generated["layout_id"])] = true
		var rows: Array = generated["rows"]
		if not _expect(rows.size() >= 10 and rows.size() <= 12, "Each generated map should contain 8–10 encounter rows plus a guaranteed Rest and boss."):
			return false
		var node_types: Dictionary = {}
		var has_early_rest := false
		for row_index in range(rows.size()):
			var row: Array = rows[row_index]
			for node in row:
				node_types[String(node["type"])] = true
				if row_index > 0 and row_index < rows.size() - 2 and String(node["type"]) == "rest":
					has_early_rest = true
				if row_index < rows.size() - 1:
					if not _expect(not node["connections"].is_empty(), "Every non-final node should connect to the next map row."):
						return false
					for next_id in node["connections"]:
						var next_node: Dictionary = generated["nodes"][String(next_id)]
						if not _expect(int(next_node["row"]) == row_index + 1, "Map connections should only advance one row at a time."):
							return false
			if row_index < rows.size() - 1:
				for source_index in range(row.size() - 1):
					var left_destinations: Array[int] = []
					var right_destinations: Array[int] = []
					for next_id in row[source_index]["connections"]:
						left_destinations.append(int(generated["nodes"][String(next_id)]["column"]))
					for next_id in row[source_index + 1]["connections"]:
						right_destinations.append(int(generated["nodes"][String(next_id)]["column"]))
					if not _expect(left_destinations.max() <= right_destinations.min(), "Adjacent branch connections should not cross."):
						return false
		if not _expect(rows[rows.size() - 2][0]["type"] == "rest" and rows[rows.size() - 1][0]["type"] == "boss", "Every floor map should end with a guaranteed rest and boss."):
			return false
		if has_early_rest:
			maps_with_early_rest += 1
		for row_index in range(rows.size() - 1):
			for node in rows[row_index]:
				for next_id in node["connections"]:
					var next_node: Dictionary = generated["nodes"][String(next_id)]
					if not _expect(not (String(node["type"]) == "rest" and String(next_node["type"]) == "rest"), "A floor map must never place two rest sites back to back."):
						return false
		for required_type in ["combat", "elite", "event", "shop", "rest", "boss"]:
			if not _expect(node_types.has(required_type), "Generated floor maps should include %s nodes." % required_type):
				return false
		var reachable: Dictionary = {}
		var frontier: Array[String] = [String(generated["start_id"])]
		while not frontier.is_empty():
			var node_id: String = frontier.pop_front()
			if reachable.has(node_id):
				continue
			reachable[node_id] = true
			var node: Dictionary = generated["nodes"][node_id]
			for next_id in node["connections"]:
				frontier.append(String(next_id))
		if not _expect(reachable.size() == generated["nodes"].size(), "Every generated node should be reachable from the floor start."):
			return false
	if not _expect(layout_ids.size() > 1, "The generator should select among multiple predefined path layouts."):
		return false
	if not _expect(maps_with_early_rest > 0, "Generated floors should be able to include optional Rest nodes before the guaranteed pre-boss Rest."):
		return false
	return true


func _expect(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		quit(1)
		return false
	return true
