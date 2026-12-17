extends SceneTree

const MAIN_SCENE = preload("res://scenes/main.tscn")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := MAIN_SCENE.instantiate() as Control
	root.add_child(game)
	await process_frame
	game.set("prologue_completed", false)
	game.call("_show_main_menu")
	game.call("_start_from_main_menu")
	if not _expect(String(game.get("state")) == "prologue_intro", "A first climb should begin with the prologue."):
		return

	game.call("_start_prologue_training")
	if not _expect(String(game.get("state")) == "battle", "The prologue should start its training fight."):
		return
	if not _expect(int(game.get("player")["focus"]) == 3, "The training fight should begin with 3 Focus."):
		return
	for slot in game.get("loadout"):
		if not _expect(game.get("loadout")[slot].is_empty(), "The training fight should teach the base actions without augments."):
			return
	if not _expect(String(game.get("enemies")[0]["intent"].get("label", "")) == "Training Pulse", "The training enemy should forecast a simple attack."):
		return

	game.call("_perform_action", "punch")
	if not _expect(String(game.get("prologue_stage")) == "block", "Punch should advance the lesson to Block."):
		return
	game.call("_perform_action", "block")
	if not _expect(String(game.get("prologue_stage")) == "turn", "Block should advance the lesson to the enemy intent."):
		return
	game.call("_perform_action", "end_turn")
	if not _expect(int(game.get("turn_number")) == 2 and int(game.get("player")["focus"]) == 3, "Ending the turn should resolve the forecast attack and refresh Focus."):
		return
	if not _expect(String(game.get("prologue_stage")) == "finish", "The next turn should prompt the player to finish the fight."):
		return
	if not _expect(int(game.get("player")["hp"]) == 100, "Block should absorb the training enemy's attack."):
		return
	if not _expect(int(game.get("run_points")) == 0, "The training fight should not award run points."):
		return

	var training_enemies: Array = game.get("enemies")
	training_enemies[0]["hp"] = 0
	game.set("enemies", training_enemies)
	game.call("_check_combat_state")
	if not _expect(String(game.get("state")) == "map", "Winning the training fight should open the prologue route."):
		return
	var prologue_map: Dictionary = game.get("floor_map")
	if not _expect(prologue_map.get("rows", []).size() == 3 and prologue_map.get("nodes", {}).size() == 3, "The prologue route should contain exactly three fixed nodes."):
		return
	var prologue_nodes: Dictionary = prologue_map.get("nodes", {})
	if not _expect(
		String(prologue_nodes["prologue_encounter"]["type"]) == "event"
		and String(prologue_nodes["prologue_combat"]["type"]) == "combat"
		and String(prologue_nodes["prologue_rest"]["type"]) == "rest",
		"The ruined road should have a random encounter, combat, and Rest in order."
	):
		return
	if not _expect(
		String(game.call("_map_node_label", prologue_nodes["prologue_encounter"])).contains("RANDOM ENCOUNTER")
		and String(game.call("_map_node_label", prologue_nodes["prologue_combat"])).begins_with("COMBAT")
		and String(game.call("_map_node_label", prologue_nodes["prologue_rest"])).begins_with("REST"),
		"Prologue map tiles should clearly identify Random Encounter, Combat, and Rest."
	):
		return
	if not _expect(game.get("accessible_node_ids") == ["prologue_encounter"], "The first prologue route node should be highlighted."):
		return
	game.get("rng").seed = 1234
	var roadside_encounter_titles: Dictionary = {}
	for index in range(24):
		var roadside_encounter: Dictionary = game.call("_random_prologue_road_event")
		roadside_encounter_titles[String(roadside_encounter["title"])] = true
	if not _expect(roadside_encounter_titles.size() == 3, "The prologue Random Encounter should select among multiple Ruined Road events."):
		return
	game.call("_enter_map_node", "prologue_encounter")
	if not _expect(String(game.get("state")) == "event", "The first route node should open a random encounter."):
		return
	if not _expect(roadside_encounter_titles.has(String(game.get("prologue_road_event")["title"])), "The roadside event should be selected from its random encounter pool."):
		return
	game.call("_resolve_event_choice", "prologue_continue")
	if not _expect(game.get("accessible_node_ids") == ["prologue_combat"] and String(game.get("state")) == "map", "Resolving the encounter should unlock the combat node."):
		return
	game.call("_enter_map_node", "prologue_combat")
	if not _expect(String(game.get("state")) == "battle" and String(game.get("enemies")[0]["type"]) == "prologue_scavenger", "The second route node should start its road ambush."):
		return
	var road_enemies: Array = game.get("enemies")
	road_enemies[0]["hp"] = 0
	game.set("enemies", road_enemies)
	game.call("_check_combat_state")
	if not _expect(game.get("accessible_node_ids") == ["prologue_rest"] and String(game.get("state")) == "map", "Winning the road ambush should unlock the Rest node."):
		return
	game.call("_enter_map_node", "prologue_rest")
	if not _expect(String(game.get("state")) == "rest" and not bool(game.get("prologue_completed")), "The Rest node should require an explicit Rest action before completion."):
		return
	if not _expect(not bool(game.get("prologue_completed")), "The prologue should remain incomplete until the player rests."):
		return
	game.call("_take_rest")
	if not _expect(String(game.get("state")) == "prologue_outro" and bool(game.get("prologue_completed")), "Resting at the final node should complete the prologue."):
		return
	print("Prologue smoke test passed.")
	quit()


func _expect(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		quit(1)
		return false
	return true
