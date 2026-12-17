extends Control

const FloorData = preload("res://scripts/floor_one_data.gd")
const FloorMapGenerator = preload("res://scripts/floor_map_generator.gd")
const CombatActionHandler = preload("res://scripts/combat/combat_action_handler.gd")
const ConsumableHandler = preload("res://scripts/combat/consumable_handler.gd")
const PassiveHandler = preload("res://scripts/combat/passive_handler.gd")
const EnemyIntentHandler = preload("res://scripts/combat/enemy_intent_handler.gd")
const EnemyActionExecutor = preload("res://scripts/combat/enemy_action_executor.gd")
const EchoHandler = preload("res://scripts/combat/echo_handler.gd")
const ContentValidator = preload("res://scripts/combat/content_validator.gd")
const StatusEffectHandler = preload("res://scripts/combat/status_effect_handler.gd")

const BG := Color("#10151d")
const PANEL := Color("#1a222d")
const PANEL_ALT := Color("#202b38")
const BORDER := Color("#3d5361")
const TEXT := Color("#edf0dc")
const MUTED := Color("#9ba9a5")
const CYAN := Color("#65d7c0")
const GOLD := Color("#f0c978")
const RED := Color("#e87b6c")
const GREEN := Color("#89d49e")
const BODY_SLOT_NAMES := ["Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "Core"]
const EXTRA_SLOT_NAMES := ["Extra 1", "Extra 2", "Extra 3"]
const SLOT_NAMES := ["Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "Core", "Extra 1", "Extra 2", "Extra 3"]
const RARITY_ABILITY_COUNT_CAPS := {"Common": 1, "Uncommon": 2, "Rare": 3}
const VENDOR_REMOVE_BASE_COST := 50
const VENDOR_REMOVE_COST_STEP := 25
const COMBAT_TOP_ROW_Y := 446.0
const COMBAT_TOP_ROW_HEIGHT := 38.0
const COMBAT_CATEGORY_Y := 490.0
const COMBAT_CATEGORY_HEIGHT := 34.0
const COMBAT_ACTIONS_Y := 532.0
const COMBAT_ACTIONS_HEIGHT := 150.0
const COMBAT_ACTION_PANEL_BOTTOM := 694.0

var rng := RandomNumberGenerator.new()
var state := "battle"
var player: Dictionary = {}
var loadout: Dictionary = {}
var cooldowns: Dictionary = {}
var passive_triggers: Dictionary = {}
var once_per_run_passives: Dictionary = {}
var passive_turn_triggers: Dictionary = {}
var passive_processing: Dictionary = {}
var passive_effect_turn_uses: Dictionary = {}
var inventory_container: Dictionary = {}
var consumable_inventory: Array = []
var augment_inventory: Array = []
var echo_inventory: Array = []
var echo_run_counters: Dictionary = {}
var echo_combat_state: Dictionary = {}
var echo_turn_state: Dictionary = {}
var combat_took_damage := false
var used_consumables: Array = []
var enemies: Array = []
var floor_map: Dictionary = {}
var current_node: Dictionary = {}
var current_map_node_id := ""
var accessible_node_ids: Array[String] = []
var visited_node_ids: Array[String] = []
var turn_number := 1
var selected_target := 0
var item_used_this_turn := false
var reward_container: Dictionary = {}
var selected_reward_augment := -1
var pending_reward_augment: Dictionary = {}
var pending_reward_boss := false
var battle_menu := "Abilities"
var combat_feed_expanded := false
var previous_state := "map"
var combat_log: Array[String] = []
var run_points := 0
var run_finished := false
var current_boss: Dictionary = {}
var concierge_respawned := false
var matron_summons := 0
var metal_level := 1
var metal_xp := 0
var prologue_completed := false
var prologue_active := false
var prologue_mode := "first_run"
var prologue_stage := "intro"
var prologue_road_event: Dictionary = {}
var run_summary := ""
var pending_focus := 0
var drone_turns := 0
var drone_damage := 0
var active_drones: Array = []
var enemies_defeated_this_action := 0
var damage_action_id := 0
var pending_battle_action := ""
var pending_battle_choice := ""
var selected_consumable_index := -1
var selected_consumable_choice := ""
var selected_hacked_choice := ""
var selected_cooldown_key := ""
var selected_secondary_target := -1
var singularity_used := false
var shop_tab := "Augments"
var shop_augment_stock: Array = []
var shop_echo_stock: Array = []
var shop_consumable_stock: Array = []
var vendor_removals_this_run := 0
var vendor_slot_choices: Array[String] = []
var map_scroll_target_row := 0
var status_reaction_depth := 0
var rarity_ability_count_prototype := true
var hover_tooltip_source: Control
var hover_tooltip_text := ""
var hover_tooltip_pinned := false
var hover_tooltip_panel: PanelContainer
var hover_tooltip_body: RichTextLabel
var hover_tooltip_definition: Label


func _ready() -> void:
	var content_errors := ContentValidator.validate(FloorData.augments(), FloorData.consumables(), FloorData.base_actions())
	content_errors.append_array(ContentValidator.validate_echoes(FloorData.echoes()))
	if not content_errors.is_empty():
		for message in content_errors:
			push_error(message)
		return
	rng.randomize()
	_load_profile()
	state = "title"
	_refresh_ui()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BG)
	for x in range(0, int(size.x), 32):
		draw_line(Vector2(x, 0), Vector2(x, size.y), Color("#1a2229"), 1.0)
	for y in range(0, int(size.y), 32):
		draw_line(Vector2(0, y), Vector2(size.x, y), Color("#1a2229"), 1.0)
	for x in range(16, 1280, 64):
		for y in range(16, 720, 64):
			draw_rect(Rect2(Vector2(x, y), Vector2(2, 2)), Color("#34414a"))

	if state in ["title", "main_menu"]:
		_draw_title_backdrop()
		return

	if state != "battle":
		return

	_draw_player_sprite()
	for drone_index in range(active_drones.size()):
		_draw_drone_sprite(drone_index, active_drones[drone_index])
	if drone_turns > 0:
		_draw_drone_sprite(active_drones.size(), {"type": "ghostwave", "hp": 1, "turns": drone_turns})
	for index in range(enemies.size()):
		if int(enemies[index]["hp"]) > 0:
			_draw_enemy_sprite(index)


func _draw_title_backdrop() -> void:
	var silhouette := Color("#17232c")
	var shadow := Color("#121b23")
	var window := Color("#35545a")
	draw_rect(Rect2(Vector2(815, 181), Vector2(315, 539)), shadow)
	draw_rect(Rect2(Vector2(875, 118), Vector2(205, 602)), silhouette)
	draw_rect(Rect2(Vector2(927, 51), Vector2(101, 67)), shadow)
	draw_rect(Rect2(Vector2(965, 0), Vector2(25, 51)), silhouette)
	draw_rect(Rect2(Vector2(906, 146), Vector2(143, 18)), Color("#243942"))
	draw_rect(Rect2(Vector2(847, 220), Vector2(26, 500)), silhouette)
	draw_rect(Rect2(Vector2(1129, 247), Vector2(22, 473)), silhouette)
	for floor_index in range(9):
		var floor_y := 214.0 + float(floor_index) * 55.0
		for window_index in range(4):
			var window_x := 899.0 + float(window_index) * 43.0
			draw_rect(Rect2(Vector2(window_x, floor_y), Vector2(10, 21)), window if (floor_index + window_index) % 3 != 0 else Color("#6a5246"))
	draw_rect(Rect2(Vector2(778, 699), Vector2(434, 21)), Color("#0b1016"))


func _draw_player_sprite() -> void:
	var x := 113.0
	var y := 213.0
	var coat := Color("#8a634a")
	var skin := Color("#e5b58b")
	var steel := Color("#8aa7ae")
	draw_rect(Rect2(Vector2(x + 16, y), Vector2(22, 18)), skin)
	draw_rect(Rect2(Vector2(x + 12, y - 5), Vector2(31, 8)), Color("#d2b37d"))
	draw_rect(Rect2(Vector2(x + 11, y + 18), Vector2(32, 34)), coat)
	draw_rect(Rect2(Vector2(x + 5, y + 22), Vector2(9, 27)), steel)
	draw_rect(Rect2(Vector2(x + 40, y + 21), Vector2(9, 28)), coat)
	draw_rect(Rect2(Vector2(x + 14, y + 50), Vector2(12, 24)), Color("#384754"))
	draw_rect(Rect2(Vector2(x + 29, y + 50), Vector2(12, 24)), Color("#384754"))
	draw_rect(Rect2(Vector2(x + 3, y + 43), Vector2(13, 9)), Color("#cca55e"))
	draw_rect(Rect2(Vector2(x + 40, y + 42), Vector2(16, 5)), steel)
	draw_rect(Rect2(Vector2(x + 55, y + 40), Vector2(25, 4)), Color("#536876"))


func _draw_drone_sprite(drone_index: int, drone: Dictionary) -> void:
	var cyan := Color("#65d7c0")
	var dark := Color("#315d67")
	var core := Color("#d5fff2")
	var x := 198.0 + float(drone_index) * 37.0
	var y := 190.0
	if String(drone.get("type", "")) == "shield":
		cyan = Color("#83aee8")
		dark = Color("#344c69")
	draw_rect(Rect2(Vector2(x + 7, y), Vector2(24, 16)), dark)
	draw_rect(Rect2(Vector2(x + 13, y - 6), Vector2(12, 6)), cyan)
	draw_rect(Rect2(Vector2(x, y + 6), Vector2(7, 5)), cyan)
	draw_rect(Rect2(Vector2(x + 31, y + 6), Vector2(7, 5)), cyan)
	draw_rect(Rect2(Vector2(x + 13, y + 4), Vector2(10, 8)), core)
	draw_rect(Rect2(Vector2(x + 8, y + 17), Vector2(4, 3)), Color("#f0c978"))
	draw_rect(Rect2(Vector2(x + 26, y + 17), Vector2(4, 3)), Color("#f0c978"))
	draw_string(ThemeDB.fallback_font, Vector2(x - 3, y + 34), "%dHP %dT" % [int(drone.get("hp", 0)), int(drone.get("turns", 0))], HORIZONTAL_ALIGNMENT_CENTER, 44, 8, cyan)


func _draw_enemy_sprite(index: int) -> void:
	var count := enemies.size()
	var card_width := minf(278.0, 930.0 / maxf(1.0, float(count)))
	var gap := 14.0
	var total_width := float(count) * card_width + float(count - 1) * gap
	var start_x := 288.0 + (950.0 - total_width) / 2.0
	var center_x := start_x + float(index) * (card_width + gap) + card_width / 2.0
	var base_y := 266.0
	var accent: Color = enemies[index]["color"]
	var width := 40.0 if String(enemies[index]["type"]).begins_with("boss_") else 30.0
	var height := 55.0 if String(enemies[index]["type"]).begins_with("boss_") else 42.0
	draw_rect(Rect2(Vector2(center_x - width / 2.0, base_y - height), Vector2(width, height)), accent)
	draw_rect(Rect2(Vector2(center_x - width / 2.0 - 8, base_y - height + 12), Vector2(8, 24)), accent.darkened(0.18))
	draw_rect(Rect2(Vector2(center_x + width / 2.0, base_y - height + 12), Vector2(8, 24)), accent.darkened(0.18))
	draw_rect(Rect2(Vector2(center_x - width / 2.0 - 5, base_y), Vector2(12, 20)), accent.darkened(0.28))
	draw_rect(Rect2(Vector2(center_x + width / 2.0 - 7, base_y), Vector2(12, 20)), accent.darkened(0.28))
	draw_rect(Rect2(Vector2(center_x - 8, base_y - height + 15), Vector2(5, 5)), Color("#111820"))
	draw_rect(Rect2(Vector2(center_x + 4, base_y - height + 15), Vector2(5, 5)), Color("#111820"))
	draw_rect(Rect2(Vector2(center_x - 5, base_y - 9), Vector2(10, 4)), Color("#10151d"))


func _load_profile() -> void:
	var profile := ConfigFile.new()
	var error := profile.load("user://profile.cfg")
	if error == OK:
		metal_level = int(profile.get_value("meta", "metal_level", 1))
		metal_xp = int(profile.get_value("meta", "metal_xp", 0))
		prologue_completed = bool(profile.get_value("meta", "prologue_completed", false))


func _save_profile() -> void:
	var profile := ConfigFile.new()
	profile.set_value("meta", "metal_level", metal_level)
	profile.set_value("meta", "metal_xp", metal_xp)
	profile.set_value("meta", "prologue_completed", prologue_completed)
	var error := profile.save("user://profile.cfg")
	if error != OK:
		push_error("Could not save Metal Level profile: %s" % error_string(error))


func _start_new_run(for_prologue: bool = false) -> void:
	prologue_active = for_prologue
	state = "map"
	run_finished = false
	run_points = 0
	reward_container.clear()
	selected_reward_augment = -1
	pending_reward_augment.clear()
	pending_reward_boss = false
	floor_map.clear()
	current_node.clear()
	current_map_node_id = ""
	accessible_node_ids.clear()
	visited_node_ids.clear()
	augment_inventory.clear()
	echo_inventory.clear()
	echo_run_counters.clear()
	echo_combat_state.clear()
	echo_turn_state.clear()
	vendor_removals_this_run = 0
	turn_number = 1
	pending_focus = 0
	drone_turns = 0
	drone_damage = 0
	singularity_used = false
	used_consumables.clear()
	once_per_run_passives.clear()
	passive_turn_triggers.clear()
	passive_processing.clear()
	passive_effect_turn_uses.clear()
	player = {
		"hp": 100,
		"max_hp": 100,
		"base_max_hp": 100,
		"block": 0,
		"focus": 3,
		"focus_cap": 3,
		"damage_buff": 0,
		"damage_buff_turns": 0,
		"weak_turns": 0,
		"marked_turns": 0,
		"viral_percent": 0.0,
		"turn_end_damage": 0,
		"status_effects": {},
		"next_skill_damage_bonus_percent": 0,
		"next_block_bonus_percent": 0,
		"next_block_bonus_expires_turn": 0,
		"corruption": 0,
		"nanites": 0,
		"temporary_hp": 0,
	}
	loadout = {}
	for slot in SLOT_NAMES:
		loadout[slot] = {}
	cooldowns.clear()
	used_consumables.clear()
	singularity_used = false
	consumable_inventory = [FloorData.consumables()[0].duplicate(true)]
	inventory_container = {
		"augments": augment_inventory,
		"consumables": consumable_inventory,
		"echoes": echo_inventory,
	}
	player["inventory"] = inventory_container
	combat_log.clear()
	current_boss = FloorData.weighted_boss(rng)
	floor_map = FloorMapGenerator.generate(rng, current_boss)
	accessible_node_ids = [String(floor_map["start_id"])]
	map_scroll_target_row = 0
	concierge_respawned = false
	matron_summons = 0
	run_summary = ""
	_refresh_ui()


func _begin_prologue(mode: String) -> void:
	prologue_mode = mode
	prologue_stage = "intro"
	prologue_active = true
	state = "prologue_intro"
	_refresh_ui()


func _start_prologue_training() -> void:
	if not prologue_active:
		return
	prologue_stage = "punch"
	_start_new_run(true)
	for slot in SLOT_NAMES:
		loadout[slot] = {}
	_recalculate_max_hp()
	augment_inventory.clear()
	consumable_inventory.clear()
	echo_inventory.clear()
	inventory_container = {
		"augments": augment_inventory,
		"consumables": consumable_inventory,
		"echoes": echo_inventory,
	}
	player["inventory"] = inventory_container
	current_node = {"title": "Training Simulation", "type": "prologue"}
	var training_enemy := FloorData.make_enemy("Training Drone", "tutorial_dummy", 18, 3, Color("#65d7c0"))
	_start_encounter({
		"title": "Training Simulation",
		"kind": "prologue",
		"enemies": [training_enemy],
	})
	_refresh_ui()


func _create_prologue_map() -> void:
	var nodes := {
		"prologue_encounter": {
			"id": "prologue_encounter",
			"title": "RUINED ROADSIDE",
			"type": "event",
			"row": 0,
			"column": 0,
			"connections": ["prologue_combat"],
		},
		"prologue_combat": {
			"id": "prologue_combat",
			"title": "ROAD AMBUSH",
			"type": "combat",
			"row": 1,
			"column": 0,
			"connections": ["prologue_rest"],
		},
		"prologue_rest": {
			"id": "prologue_rest",
			"title": "ROADSIDE SHELTER",
			"type": "rest",
			"row": 2,
			"column": 0,
			"connections": [],
		},
	}
	floor_map = {
		"start_id": "prologue_encounter",
		"exit_id": "prologue_rest",
		"nodes": nodes,
		"rows": [
			[nodes["prologue_encounter"]],
			[nodes["prologue_combat"]],
			[nodes["prologue_rest"]],
		],
	}
	current_node.clear()
	current_map_node_id = ""
	visited_node_ids.clear()
	accessible_node_ids = ["prologue_encounter"]
	map_scroll_target_row = 0
	prologue_stage = "map_entry"
	prologue_road_event.clear()
	state = "map"


func _skip_prologue() -> void:
	if not prologue_active:
		return
	prologue_completed = true
	_save_profile()
	_continue_after_prologue()


func _continue_after_prologue() -> void:
	prologue_active = false
	if prologue_mode == "first_run":
		_start_new_run()
	else:
		_show_main_menu()


func _continue_from_prologue_outro() -> void:
	if state != "prologue_outro":
		return
	_continue_after_prologue()


func _carry_augment(augment: Dictionary, store_replaced: bool = false, target_slot: String = "") -> bool:
	var slot := target_slot if not target_slot.is_empty() else _first_empty_compatible_slot(augment)
	if slot.is_empty():
		augment_inventory.append(augment.duplicate(true))
		_log("No compatible empty slot for %s; added it to unequipped inventory." % String(augment.get("name", "Augment")))
		return false
	return _equip_augment_into_slot(augment, slot, store_replaced)


func _equip_augment_into_slot(augment: Dictionary, slot: String, store_replaced: bool = false) -> bool:
	if not SLOT_NAMES.has(slot) or not _augment_can_use_slot(augment, slot):
		return false
	var previous: Dictionary = loadout.get(slot, {})
	if not previous.is_empty():
		if not store_replaced:
			return false
		augment_inventory.append(previous.duplicate(true))
	loadout[slot] = augment.duplicate(true)
	_recalculate_max_hp()
	return true


func _augment_fits_slot(augment: Dictionary, slot: String) -> bool:
	if EXTRA_SLOT_NAMES.has(slot):
		return true
	var augment_slot := String(augment.get("slot", ""))
	match augment_slot:
		"Arm":
			return slot in ["Left Arm", "Right Arm"]
		"Leg", "Legs":
			return slot in ["Left Leg", "Right Leg"]
		_:
			return augment_slot == slot


func _augment_can_use_slot(augment: Dictionary, slot: String) -> bool:
	if not _augment_fits_slot(augment, slot):
		return false
	if EXTRA_SLOT_NAMES.has(slot):
		return not augment.get("passives", []).is_empty() or _augment_has_overdrive(augment)
	return true


func _augment_has_overdrive(augment: Dictionary) -> bool:
	for ability in augment.get("abilities", []):
		if bool(ability.get("overdrive", false)):
			return true
	return false


func _first_empty_compatible_slot(augment: Dictionary) -> String:
	for slot in BODY_SLOT_NAMES:
		if loadout.get(slot, {}).is_empty() and _augment_can_use_slot(augment, slot):
			return slot
	for slot in EXTRA_SLOT_NAMES:
		if loadout.get(slot, {}).is_empty() and _augment_can_use_slot(augment, slot):
			return slot
	return ""


func _equipped_softcap() -> int:
	var total := 0
	for slot in SLOT_NAMES:
		var augment: Dictionary = loadout.get(slot, {})
		total += int(augment.get("softcap", 0))
	return total


func _recalculate_max_hp() -> void:
	var max_hp_bonus := 0
	for slot in SLOT_NAMES:
		var augment: Dictionary = loadout.get(slot, {})
		max_hp_bonus += int(augment.get("max_hp_bonus", 0))
	var unsoftened_max_hp := int(player.get("base_max_hp", 100)) + max_hp_bonus
	var hp_loss := roundi(float(unsoftened_max_hp) * float(_equipped_softcap()) / 100.0)
	player["max_hp"] = maxi(1, unsoftened_max_hp - hp_loss)
	player["hp"] = mini(int(player["hp"]), int(player["max_hp"]))


func _max_hp_increase_percent() -> int:
	var base_max_hp := int(player.get("base_max_hp", 100))
	return maxi(0, roundi(float(int(player["max_hp"]) - base_max_hp) * 100.0 / float(base_max_hp)))


func _overdrive_unlocked() -> bool:
	return _equipped_softcap() >= 60


func _overdrive_damage_bonus_percent() -> int:
	return maxi(0, _equipped_softcap() - 60) * 4


func _overdrive_misfire_chance() -> int:
	var softcap_over_unlock := maxi(0, _equipped_softcap() - 60)
	var chance := floori(float(softcap_over_unlock) / 3.0) * 7
	for slot in SLOT_NAMES:
		chance += int(loadout.get(slot, {}).get("misfire_bonus", 0))
	chance += int(player.get("misfire_modifier", 0))
	return clampi(chance, 0, 100)


func _ability_requirement_met(ability: Dictionary) -> bool:
	if bool(ability.get("overdrive", false)) and not _overdrive_unlocked():
		return false
	if _max_hp_increase_percent() < int(ability.get("requires_max_hp_percent", 0)):
		return false
	if bool(ability.get("requires_hacked", false)):
		if selected_target < 0 or selected_target >= enemies.size() or int(enemies[selected_target].get("hp", 0)) <= 0 or int(enemies[selected_target].get("hacked", 0)) <= 0:
			return false
	for effect in ability.get("effects", []):
		if not effect is Dictionary:
			continue
		if String(effect.get("type", "")) == "arm_consumable_modifier" and bool(effect.get("choose_item", false)) and _damage_consumable_indices().is_empty():
			return false
		if String(effect.get("type", "")) == "consume_damage_consumable" and not bool(effect.get("optional", false)) and _damage_consumable_indices().is_empty():
			return false
		if String(effect.get("type", "")) == "consume_damage_consumable" and not bool(effect.get("optional", false)) and item_used_this_turn:
			return false
		if String(effect.get("type", "")) == "create_scrap_charge" and (
			bool(player.get("scrap_charge_held", false)) or consumable_inventory.size() >= _consumable_capacity()
		):
			return false
	return true


func _open_inventory() -> void:
	if state == "inventory":
		return
	previous_state = state
	inventory_container["augments"] = augment_inventory
	inventory_container["consumables"] = consumable_inventory
	inventory_container["echoes"] = echo_inventory
	vendor_slot_choices.clear()
	state = "inventory"
	_refresh_ui()


func _close_inventory() -> void:
	if state != "inventory":
		return
	state = previous_state
	_refresh_ui()


func _equip_inventory_augment(augment_index: int, selector: OptionButton) -> void:
	if state != "inventory" or augment_index < 0 or augment_index >= augment_inventory.size() or selector.selected < 0:
		return
	var slot := selector.get_item_text(selector.selected)
	if not loadout.get(slot, {}).is_empty() or not _augment_can_use_slot(augment_inventory[augment_index], slot):
		return
	var augment: Dictionary = augment_inventory[augment_index]
	if not _equip_augment_into_slot(augment, slot):
		return
	augment_inventory.remove_at(augment_index)
	_log("Equipped %s in %s." % [String(augment["name"]), slot])
	_refresh_ui()


func _enter_map_node(node_id: String) -> void:
	if state != "map" or not accessible_node_ids.has(node_id):
		return
	var nodes: Dictionary = floor_map.get("nodes", {})
	if not nodes.has(node_id):
		push_error("Floor map references unknown node: %s" % node_id)
		return
	current_node = nodes[node_id]
	current_map_node_id = node_id
	visited_node_ids.append(node_id)
	accessible_node_ids.clear()
	if prologue_active and node_id == "prologue_combat":
		prologue_stage = "route_combat"
		var road_enemy := FloorData.make_enemy("Roadside Scavenger", "prologue_scavenger", 18, 3, Color("#b58a62"))
		_start_encounter({
			"title": "Road Ambush",
			"kind": "prologue",
			"enemies": [road_enemy],
		})
		return
	if prologue_active and node_id == "prologue_encounter":
		prologue_road_event = _random_prologue_road_event()
	match String(current_node["type"]):
		"combat", "elite":
			var encounter_index := int(current_node["encounter_index"])
			var encounters := FloorData.encounters()
			if encounter_index < 0 or encounter_index >= encounters.size():
				push_error("Map node %s has invalid encounter index %d." % [node_id, encounter_index])
				return
			_start_encounter(encounters[encounter_index])
		"rest":
			state = "rest"
			_refresh_ui()
		"event":
			state = "event"
			_refresh_ui()
		"shop":
			_generate_shop_stock()
			state = "shop"
			_refresh_ui()
		"boss":
			var boss_encounter := {
				"title": String(current_boss["name"]),
				"kind": "boss",
				"enemies": [],
			}
			_start_encounter(boss_encounter)
		_:
			push_error("Unsupported floor map node type: %s" % current_node["type"])


func _advance_to_map() -> void:
	accessible_node_ids.clear()
	for next_id in current_node.get("connections", []):
		if not visited_node_ids.has(String(next_id)):
			accessible_node_ids.append(String(next_id))
	var nodes: Dictionary = floor_map.get("nodes", {})
	if not accessible_node_ids.is_empty():
		map_scroll_target_row = int(nodes[String(accessible_node_ids[0])].get("row", map_scroll_target_row))
	state = "map"
	_refresh_ui()


func _map_node_position(node: Dictionary) -> Vector2:
	var rows: Array = floor_map.get("rows", [])
	if rows.is_empty():
		return Vector2.ZERO
	var row_index := int(node.get("row", 0))
	if row_index < 0 or row_index >= rows.size():
		return Vector2.ZERO
	if prologue_active:
		return Vector2(558.0, 206.0 - float(row_index) * 74.0)
	var row_nodes: Array = rows[row_index]
	var node_count := row_nodes.size()
	var center_x := 558.0 + (float(int(node.get("column", 0))) - float(node_count - 1) / 2.0) * 330.0
	var center_y := 42.0 + float(rows.size() - 1 - row_index) * 88.0
	return Vector2(center_x, center_y)


func _map_node_label(node: Dictionary, visited: bool = false) -> String:
	var kind := String(node.get("type", ""))
	if kind == "event":
		if String(node.get("id", "")).begins_with("prologue_"):
			return "CLEARED\nRANDOM ENCOUNTER" if visited else "RANDOM ENCOUNTER\nRUINED ROADSIDE"
		return "CLEARED\n?" if visited else "?\nRANDOM ENCOUNTER"
	if visited:
		return "CLEARED\n%s" % String(node.get("title", ""))
	return "%s\n%s" % [kind.to_upper(), String(node.get("title", ""))]


func _start_encounter(encounter: Dictionary) -> void:
	state = "battle"
	turn_number = 1
	player["block"] = 0
	player["focus"] = int(player["focus_cap"])
	player["damage_buff"] = 0
	player["damage_buff_turns"] = 0
	player["weak_turns"] = 0
	player["marked_turns"] = 0
	player["viral_percent"] = 0.0
	player["turn_end_damage"] = 0
	player["temporary_hp"] = 0
	player["status_effects"] = {}
	player["status_trigger_turns"] = {}
	player["next_skill_damage_bonus_percent"] = 0
	player["next_block_bonus_percent"] = 0
	player["next_block_bonus_expires_turn"] = 0
	player["next_attack_damage_bonus_percent"] = 0
	player["next_attack_damage_flat"] = 0
	player["next_hack_damage_bonus_percent"] = 0
	player["next_hack_damage_flat"] = 0
	player["next_hack_bonus_expires_turn"] = 0
	player["next_hack_focus_requirement"] = {}
	player["next_overdrive_damage_bonus_percent"] = 0
	player["next_overdrive_cooldown_reduction"] = 0
	player["next_consumable_modifiers"] = {}
	player["hacked_consumable_bonus"] = 0
	player["hacked_consumable_expires_turn"] = 0
	player.erase("hacked_consumable_target")
	player["attack_redirect_armed"] = false
	player.erase("attack_redirect_target")
	player["attack_redirect_fallback_block"] = 0
	player["retaliation_damage"] = 0
	player["block_gained_this_turn"] = 0
	player["attacks_this_turn"] = 0
	player["took_attack_damage_this_turn"] = false
	player["overdrive_used_this_turn"] = false
	player["overdrive_used_this_combat"] = false
	player["has_hacked_this_combat"] = false
	player["last_damage_taken"] = 0
	status_reaction_depth = 0
	combat_took_damage = false
	drone_turns = 0
	drone_damage = 0
	active_drones.clear()
	enemies_defeated_this_action = 0
	damage_action_id = 0
	item_used_this_turn = false
	combat_feed_expanded = false
	battle_menu = "Abilities"
	cooldowns.clear()
	enemies = encounter["enemies"].duplicate(true)
	selected_target = 0
	selected_secondary_target = -1
	combat_log.clear()
	concierge_respawned = false
	matron_summons = 0

	passive_triggers.clear()
	passive_turn_triggers.clear()
	passive_processing.clear()
	passive_effect_turn_uses.clear()
	_trigger_passives("combat_start")
	if String(encounter.get("kind", "")) == "elite":
		_trigger_passives("elite_start")
	EchoHandler.combat_started(self)

	if encounter.get("kind", "") == "boss":
		_set_boss_intro_enemies()
		_log("BOSS ENCOUNTER // %s" % encounter["title"])
	else:
		_log("%s // Floor 1" % encounter["title"])
	_assign_intents()
	_refresh_ui()


func _set_boss_intro_enemies() -> void:
	var boss_type := String(current_boss["type"])
	var boss: Dictionary = FloorData.make_enemy(
		String(current_boss["name"]),
		boss_type,
		int(current_boss["hp"]),
		int(current_boss["damage"]),
		current_boss["color"]
	)
	enemies = [boss]
	match boss_type:
		"boss_choir":
			enemies.append(FloorData.make_enemy("Parasite Node", "node", 80, 6, Color("#9e78bb")))
			enemies.append(FloorData.make_enemy("Parasite Node", "node", 80, 6, Color("#9e78bb")))
		"boss_concierge":
			enemies.append(FloorData.make_enemy("Chrome Bellhop", "bellhop", 28, 5, Color("#f0ad55")))
			enemies.append(FloorData.make_enemy("Chrome Bellhop", "bellhop", 28, 5, Color("#f0ad55")))
		"boss_mycelial":
			enemies.append(FloorData.make_enemy("Mycelial Node", "mycelial_node", 20, 6, Color("#97bd82")))


func _begin_player_turn() -> void:
	turn_number += 1
	passive_turn_triggers.clear()
	if prologue_active and prologue_stage == "intent":
		prologue_stage = "finish"
	player["focus"] = int(player["focus_cap"]) + pending_focus
	pending_focus = 0
	player["block_gained_this_turn"] = 0
	player["attacks_this_turn"] = 0
	player["took_attack_damage_this_turn"] = false
	player["overdrive_used_this_turn"] = false
	var consumable_modifiers: Dictionary = player.get("next_consumable_modifiers", {})
	if not consumable_modifiers.is_empty() and int(consumable_modifiers.get("expires_turn", turn_number)) >= 0 and turn_number > int(consumable_modifiers["expires_turn"]):
		player["next_consumable_modifiers"] = {}
		_log("The armed consumable modifier expires.")
	if turn_number > int(player.get("next_hack_bonus_expires_turn", turn_number)):
		player["next_hack_damage_bonus_percent"] = 0
		player["next_hack_damage_flat"] = 0
		player["next_hack_focus_requirement"] = {}
		player["next_hack_bonus_turns"] = 0
	if turn_number > int(player.get("next_block_bonus_expires_turn", turn_number)):
		player["next_block_bonus_percent"] = 0
		player["next_block_bonus_expires_turn"] = 0
	if turn_number > int(player.get("hacked_consumable_expires_turn", turn_number)):
		player["hacked_consumable_bonus"] = 0
		player.erase("hacked_consumable_target")
	StatusEffectHandler.focus_gained(player)
	item_used_this_turn = false
	echo_turn_state.erase("retaliate_triggered")
	StatusEffectHandler.tick_turn_start(self, player, true)
	var player_turn_skipped := StatusEffectHandler.resolve_player_turn_start(self)
	StatusEffectHandler.tick_status_durations(player)
	_trigger_passives("player_turn_start")
	if player_turn_skipped:
		if int(player["hp"]) <= 0:
			_finish_run(false)
			return
		_assign_intents()
		_end_player_turn()
		return
	for key in cooldowns.keys():
		cooldowns[key] = maxi(0, int(cooldowns[key]) - 1)
	if int(player["weak_turns"]) > 0 and not StatusEffectHandler.has_status(player, "fractured"):
		player["weak_turns"] = int(player["weak_turns"]) - 1
	if int(player["marked_turns"]) > 0 and not StatusEffectHandler.has_status(player, "gospel_marked"):
		player["marked_turns"] = int(player["marked_turns"]) - 1
	if int(player["damage_buff_turns"]) > 0:
		player["damage_buff_turns"] = int(player["damage_buff_turns"]) - 1
		if int(player["damage_buff_turns"]) == 0:
			player["damage_buff"] = 0
	if int(player["hp"]) <= 0:
		_finish_run(false)
		return
	EchoHandler.turn_started(self)
	_assign_intents()
	_refresh_ui()


func _assign_intents() -> void:
	EnemyIntentHandler.assign(self)


func _count_alive_type(enemy_type: String) -> int:
	var total := 0
	for enemy in enemies:
		if String(enemy["type"]) == enemy_type and int(enemy["hp"]) > 0:
			total += 1
	return total


func _perform_action(action_key: String) -> void:
	if state != "battle":
		return
	if action_key == "cancel_battle_choice":
		pending_battle_action = ""
		pending_battle_choice = ""
		selected_secondary_target = -1
		selected_consumable_index = -1
		selected_consumable_choice = ""
		selected_hacked_choice = ""
		selected_cooldown_key = ""
		battle_menu = "Abilities"
		_refresh_ui()
		return
	if action_key == "choose_scrap_damage" or action_key == "choose_scrap_block":
		selected_consumable_choice = "damage" if action_key == "choose_scrap_damage" else "block"
		_execute_pending_battle_action()
		return
	if action_key == "choose_hacked_block":
		selected_hacked_choice = "block"
		_execute_pending_battle_action()
		return
	if action_key == "choose_hacked_cooldown":
		pending_battle_choice = "hacked_cooldown"
		battle_menu = "Choose Ability"
		_refresh_ui()
		return
	if action_key.begins_with("choose_item:"):
		selected_consumable_index = int(action_key.get_slice(":", 1))
		_execute_pending_battle_action()
		return
	if action_key == "skip_item":
		selected_consumable_index = -1
		_execute_pending_battle_action()
		return
	if action_key.begins_with("choose_cooldown:"):
		selected_cooldown_key = action_key.substr("choose_cooldown:".length())
		if pending_battle_choice == "hacked_cooldown":
			selected_hacked_choice = "cooldown"
		_execute_pending_battle_action()
		return
	if action_key.begins_with("choose_secondary_target:"):
		selected_secondary_target = int(action_key.get_slice(":", 1))
		_execute_pending_battle_action()
		return
	if not pending_battle_action.is_empty():
		return
	if action_key.begins_with("item:") and _is_scrap_charge_action(action_key):
		pending_battle_action = action_key
		pending_battle_choice = "scrap"
		battle_menu = "Choose Effect"
		_refresh_ui()
		return
	if _begin_battle_action_choice(action_key):
		return
	_execute_battle_action(action_key)


func _execute_pending_battle_action() -> void:
	var action_key := pending_battle_action
	pending_battle_action = ""
	pending_battle_choice = ""
	_execute_battle_action(action_key)
	selected_consumable_index = -1
	selected_consumable_choice = ""
	selected_hacked_choice = ""
	selected_cooldown_key = ""
	selected_secondary_target = -1
	battle_menu = "Abilities"
	_refresh_ui()


func _execute_battle_action(action_key: String) -> void:
	if action_key == "end_turn":
		if prologue_active and prologue_stage == "turn":
			prologue_stage = "intent"
		_end_player_turn()
		return
	if action_key == "item" or action_key.begins_with("item:"):
		var item_index := int(action_key.get_slice(":", 1)) if action_key.contains(":") else 0
		_use_consumable(item_index)
		return
	if CombatActionHandler.perform(self, action_key):
		if prologue_active:
			if action_key == "punch" and prologue_stage == "punch":
				prologue_stage = "block"
			elif action_key == "block" and prologue_stage == "block":
				prologue_stage = "turn"
		_check_combat_state()
		_refresh_ui()


func _begin_battle_action_choice(action_key: String) -> bool:
	if not action_key.begins_with("augment:"):
		return false
	var parts := action_key.split(":")
	if parts.size() != 3:
		return false
	var augment: Dictionary = loadout.get(String(parts[1]), {})
	var ability_index := int(parts[2])
	if augment.is_empty() or ability_index < 0 or ability_index >= augment.get("abilities", []).size():
		return false
	var ability: Dictionary = augment["abilities"][ability_index]
	if not _augment_ability_is_available(augment, ability_index):
		return false
	var effects: Array = ability.get("effects", [])
	for effect in effects:
		if not effect is Dictionary:
			continue
		var effect_type := String(effect.get("type", ""))
		if effect_type in ["consume_damage_consumable", "arm_consumable_modifier"]:
			if effect_type == "consume_damage_consumable" or bool(effect.get("choose_item", false)):
				if effect_type == "consume_damage_consumable" and item_used_this_turn:
					if bool(effect.get("optional", false)):
						continue
					return false
				var eligible := _damage_consumable_indices()
				if eligible.is_empty():
					continue
				pending_battle_action = action_key
				pending_battle_choice = "item"
				battle_menu = "Choose Item"
				_refresh_ui()
				return true
		if effect_type in ["reduce_selected_cooldown"]:
			var category := String(effect.get("category", "regular"))
			var eligible_cooldowns := _eligible_cooldown_keys(category)
			if not eligible_cooldowns.is_empty():
				pending_battle_action = action_key
				pending_battle_choice = "cooldown"
				battle_menu = "Choose Ability"
				_refresh_ui()
				return true
		if effect_type == "consume_hacked_choice" and selected_target >= 0 and selected_target < enemies.size() and int(enemies[selected_target].get("hacked", 0)) > 0:
			pending_battle_action = action_key
			pending_battle_choice = "hacked"
			battle_menu = "Choose Hack"
			_refresh_ui()
			return true
		if effect_type == "apply_status" and String(effect.get("target", "")) == "selected_other":
			if not _living_enemy_indices_except(selected_target).is_empty():
				pending_battle_action = action_key
				pending_battle_choice = "secondary_target"
				battle_menu = "Choose Target"
				_refresh_ui()
				return true
	return false


func _living_enemy_indices_except(excluded_index: int) -> Array[int]:
	var result: Array[int] = []
	for index in range(enemies.size()):
		if index != excluded_index and int(enemies[index].get("hp", 0)) > 0:
			result.append(index)
	return result


func _damage_consumable_indices() -> Array[int]:
	var result: Array[int] = []
	for index in range(consumable_inventory.size()):
		if _is_single_target_damage_consumable(consumable_inventory[index]):
			result.append(index)
	return result


func _is_single_target_damage_consumable(item: Dictionary) -> bool:
	var found_damage := false
	for effect in item.get("effects", []):
		if not effect is Dictionary or String(effect.get("type", "")) != "damage":
			continue
		found_damage = true
		if String(effect.get("target", "selected")) == "all":
			return false
	return found_damage


func _is_damage_consumable(item: Dictionary) -> bool:
	for effect in item.get("effects", []):
		if effect is Dictionary and String(effect.get("type", "")) == "damage":
			return true
	return false


func _eligible_cooldown_keys(category: String) -> Array[String]:
	var result: Array[String] = []
	for slot in SLOT_NAMES:
		var augment: Dictionary = loadout.get(slot, {})
		for index in range(augment.get("abilities", []).size()):
			if not _augment_ability_is_available(augment, index):
				continue
			var ability: Dictionary = augment["abilities"][index]
			if bool(ability.get("overdrive", false)) or bool(ability.get("herculean", false)):
				continue
			if category == "Hacks" and _ability_menu_category(ability) != "Hacks":
				continue
			if int(cooldowns.get("%s:%d" % [slot, index], 0)) <= 0:
				continue
			result.append("%s:%d" % [slot, index])
	return result


func _deal_damage_to_target(damage: int, block_pierce_percent: int = 0, target_override: int = -1, damage_type: String = "physical") -> void:
	var target_index := selected_target if target_override < 0 else target_override
	if target_index < 0 or target_index >= enemies.size():
		return
	if int(enemies[target_index]["hp"]) <= 0:
		return
	var final_damage := damage
	if damage_type not in ["drone", "redirected"]:
		final_damage += PassiveHandler.flat_damage_bonus(self, target_index)
		if int(player["weak_turns"]) > 0 and not StatusEffectHandler.has_status(player, "fractured"):
			final_damage = maxi(1, roundi(float(final_damage) * 0.95))
		if int(player["damage_buff_turns"]) > 0:
			final_damage = roundi(float(final_damage) * (1.0 + float(player["damage_buff"]) / 100.0))
		if int(player["marked_turns"]) > 0 and not StatusEffectHandler.has_status(player, "gospel_marked"):
			final_damage = roundi(float(final_damage) * 1.25)
		var passive_bonus := PassiveHandler.damage_bonus_percent(self, target_index)
		if passive_bonus > 0:
			final_damage = roundi(float(final_damage) * (1.0 + float(passive_bonus) / 100.0))
	if int(enemies[target_index]["marked"]) > 0:
		final_damage = roundi(float(final_damage) * 1.25)
	var enemy: Dictionary = enemies[target_index]
	if damage_type not in ["drone", "redirected"]:
		final_damage = StatusEffectHandler.modify_outgoing_damage(player, enemy, final_damage)
	final_damage = StatusEffectHandler.modify_incoming_damage(enemy, final_damage, damage_type)
	final_damage = StatusEffectHandler.consume_damage_barrier(self, enemy, final_damage)
	var block_damage := int(enemy["block"])
	if block_pierce_percent > 0:
		block_damage = ceili(float(block_damage) * (100.0 - float(block_pierce_percent)) / 100.0)
	var absorbed := mini(block_damage, final_damage)
	enemy["block"] = maxi(0, int(enemy["block"]) - absorbed)
	var hp_damage := final_damage - absorbed
	enemy["hp"] = maxi(0, int(enemy["hp"]) - hp_damage)
	enemies[target_index] = enemy
	StatusEffectHandler.after_damage_to_enemy(self, target_index, hp_damage)
	if damage_type not in ["drone", "redirected"] and bool(player.get("player_attack_in_progress", false)):
		var damage_block_reward := PassiveHandler.damage_block_bonus(self)
		if damage_block_reward > 0:
			_gain_block(damage_block_reward, "Reflective Stabilizers")
	if enemy["type"] == "butler" and int(enemy["block"]) > 0:
		var reflected := maxi(1, roundi(float(absorbed) * 0.25))
		_player_take_damage(reflected, true)
		_log("Metallic Poise reflects %d true damage." % reflected)
	if int(enemy["hp"]) <= 0:
		enemies_defeated_this_action += 1
		player["enemies_defeated_this_action"] = int(player.get("enemies_defeated_this_action", 0)) + 1
		StatusEffectHandler.on_enemy_defeated(self, target_index)
		_log("%s is defeated." % enemy["name"])
		if damage_type != "redirected":
			_trigger_passives("enemy_defeated_by_attack")


func _deal_aoe_damage(damage: int) -> void:
	for index in range(enemies.size()):
		if int(enemies[index]["hp"]) > 0:
			_deal_damage_to_target(damage, 0, index, "aoe")


func _any_enemy_hacked() -> bool:
	for enemy in enemies:
		if int(enemy["hp"]) > 0 and int(enemy["hacked"]) > 0:
			return true
	return false


func _effect_context(source_name: String) -> Dictionary:
	return {
		"game": self,
		"actor": player,
		"targets": enemies,
		"source_name": source_name,
		"damage_target": Callable(self, "_deal_damage_to_target"),
		"heal": Callable(self, "_heal"),
		"take_damage": Callable(self, "_player_take_damage"),
		"log": Callable(self, "_log"),
		"gain_focus": Callable(self, "_gain_focus"),
	}


func _gain_focus(amount: int, timing: String) -> void:
	if timing == "next_turn":
		pending_focus += amount
	else:
		player["focus"] = int(player["focus"]) + amount
	if amount > 0:
		StatusEffectHandler.focus_gained(player)
	_log("Gain %d Focus%s." % [amount, " next turn" if timing == "next_turn" else ""])


func _gain_block(amount: int, source_name: String = "Effect", from_defensive_ability: bool = false) -> int:
	if amount <= 0:
		return 0
	amount += PassiveHandler.flat_block_bonus(self, from_defensive_ability)
	player["block"] = int(player.get("block", 0)) + amount
	player["block_gained_this_turn"] = int(player.get("block_gained_this_turn", 0)) + amount
	_log("%s grants %d Block." % [source_name, amount])
	_trigger_passives("block")
	return amount


func _gain_block_with_action_bonus(amount: int, source_name: String, context: Dictionary) -> int:
	if amount <= 0:
		return 0
	var bonus_percent := int(context.get("action_block_bonus_percent", 0))
	if bonus_percent > 0:
		var base_total := int(context.get("action_block_base_total", 0)) + amount
		var bonus_total := floori(float(base_total) * float(bonus_percent) / 100.0)
		var bonus_to_apply := bonus_total - int(context.get("action_block_bonus_applied", 0))
		context["action_block_base_total"] = base_total
		context["action_block_bonus_applied"] = bonus_total
		amount += bonus_to_apply
	var gained := _gain_block(amount, source_name, true)
	context["block_gained_during_action"] = int(context.get("block_gained_during_action", 0)) + gained
	return gained


func _trigger_passives(trigger_name: String, extra_context: Dictionary = {}) -> void:
	PassiveHandler.trigger(self, trigger_name, extra_context)


func _passive_crit_chance_bonus(target_index: int) -> int:
	return PassiveHandler.critical_chance_bonus(self, target_index)


func _critical_damage(amount: int, target_index: int = -1) -> int:
	return StatusEffectHandler.critical_damage(self, amount, target_index)


func _count_chrome_augments() -> int:
	var count := 0
	for slot in SLOT_NAMES:
		var augment: Dictionary = loadout.get(slot, {})
		if String(augment.get("archetype", "")).contains("Chrome Titan") or String(augment.get("brand", "")) == "Chrome Titan":
			count += 1
	return count


func _use_consumable(item_index: int = 0) -> void:
	if ConsumableHandler.use(self, item_index):
		_check_combat_state()
		_refresh_ui()


func _add_consumable(item: Dictionary, source_name: String = "Reward") -> bool:
	if consumable_inventory.size() >= _consumable_capacity():
		_log("%s could not be collected: consumable capacity is full (%d)." % [String(item.get("name", "Consumable")), _consumable_capacity()])
		return false
	consumable_inventory.append(item.duplicate(true))
	if state == "battle":
		_log("%s added %s to your consumables." % [source_name, String(item.get("name", "Consumable"))])
	return true


func _consumable_capacity() -> int:
	var capacity := 3
	for slot in SLOT_NAMES:
		capacity += int(loadout.get(slot, {}).get("consumable_capacity", 0))
	return capacity


func _consume_nested_consumable(item_index: int, modifiers: Dictionary = {}) -> bool:
	if item_used_this_turn:
		_log("You have already used a consumable this turn.")
		return false
	return ConsumableHandler.use(self, item_index, modifiers)


func _end_player_turn() -> void:
	if state != "battle":
		return
	var end_damage := int(player["turn_end_damage"])
	if end_damage > 0:
		player["turn_end_damage"] = 0
		_player_take_damage(end_damage, true)
		_log("End-of-turn cost: %d HP." % end_damage)
		if int(player["hp"]) <= 0:
			_finish_run(false)
			return
	_log("Turn %d ends. Enemies act in initiative order." % turn_number)
	_resolve_drone_turn()
	if _all_enemies_defeated():
		_on_combat_won()
		return
	var action_count := enemies.size()
	for index in range(action_count):
		if index >= enemies.size() or int(enemies[index]["hp"]) <= 0:
			continue
		_tick_enemy_statuses(index)
		if int(enemies[index]["hp"]) <= 0:
			continue
		_resolve_enemy_intent(index)
		if int(player["hp"]) <= 0:
			_finish_run(false)
			return
		if _all_enemies_defeated():
			_on_combat_won()
			return

	StatusEffectHandler.finish_turn(self, player, true)
	player["block"] = 0
	if int(player["hp"]) <= 0:
		_finish_run(false)
		return
	_begin_player_turn()


func _resolve_drone_turn() -> void:
	for index in range(active_drones.size() - 1, -1, -1):
		var drone: Dictionary = active_drones[index]
		if int(drone.get("hp", 0)) <= 0 or int(drone.get("turns", 0)) <= 0:
			active_drones.remove_at(index)
			continue
		var shield_block := int(drone.get("block", 0)) if String(drone.get("type", "")) == "shield" else 0
		if int(drone.get("support_turns", 0)) > 0:
			shield_block += int(drone.get("support_block", 0))
		if shield_block > 0:
			_gain_block(shield_block, "Shield Drone")
		if int(drone.get("damage", 0)) > 0 and int(drone.get("last_automatic_turn", -1)) != turn_number:
			var target := selected_target
			if target < 0 or target >= enemies.size() or int(enemies[target].get("hp", 0)) <= 0:
				target = _lowest_hp_enemy_index()
			if target >= 0:
				var drone_damage_amount := int(drone["damage"]) + int(drone.get("damage_bonus", 0)) + int(drone.get("next_attack_damage_bonus", 0))
				if int(drone.get("support_turns", 0)) > 0:
					drone_damage_amount += int(drone.get("support_damage_bonus", 0))
				_deal_damage_to_target(drone_damage_amount, 0, target, "drone")
				_log("%s Drone deals %d damage." % [String(drone.get("type", "Combat")).capitalize(), drone_damage_amount])
				_trigger_passives("drone_attack")
				drone["next_attack_damage_bonus"] = 0
				drone["last_automatic_turn"] = turn_number
		drone["turns"] = int(drone.get("turns", 0)) - 1
		drone["support_turns"] = maxi(0, int(drone.get("support_turns", 0)) - 1)
		if int(drone["support_turns"]) == 0:
			drone["support_block"] = 0
			drone["support_damage_bonus"] = 0
		if int(drone["turns"]) <= 0:
			active_drones.remove_at(index)
		else:
			active_drones[index] = drone
		if _all_enemies_defeated():
			return
	if drone_turns > 0:
		var target := selected_target
		if target < 0 or target >= enemies.size() or int(enemies[target].get("hp", 0)) <= 0:
			target = _lowest_hp_enemy_index()
		if target >= 0:
			_deal_damage_to_target(drone_damage, 0, target, "drone")
			_log("Ghostwave Drone deals %d damage." % drone_damage)
			_trigger_passives("drone_attack")
		drone_turns -= 1


func _first_living_enemy_index() -> int:
	for index in range(enemies.size()):
		if int(enemies[index].get("hp", 0)) > 0:
			return index
	return -1


func _lowest_hp_enemy_index() -> int:
	var lowest_index := -1
	for index in range(enemies.size()):
		if int(enemies[index].get("hp", 0)) <= 0:
			continue
		if lowest_index < 0 or int(enemies[index]["hp"]) < int(enemies[lowest_index]["hp"]):
			lowest_index = index
	return lowest_index


func _damage_active_drones(amount: int) -> void:
	if amount <= 0:
		return
	for index in range(active_drones.size() - 1, -1, -1):
		var drone: Dictionary = active_drones[index]
		drone["hp"] = maxi(0, int(drone.get("hp", 0)) - amount)
		if int(drone["hp"]) <= 0:
			active_drones.remove_at(index)
			_log("%s Drone is destroyed." % String(drone.get("type", "Combat")).capitalize())
		else:
			active_drones[index] = drone


func _resolve_enemy_intent(index: int) -> void:
	EnemyActionExecutor.execute(self, index)


func _resolve_summon(enemy: Dictionary) -> void:
	var enemy_type := String(enemy["type"])
	match enemy_type:
		"boss_matron":
			enemies.append(FloorData.make_enemy("Crown Acolyte", "acolyte", 40, 5, Color("#d8c88e")))
			matron_summons += 1
			_log("The Matron summons a Crown Acolyte.")
		"boss_concierge":
			if not concierge_respawned:
				enemies.append(FloorData.make_enemy("Chrome Bellhop", "bellhop", 28, 5, Color("#f0ad55")))
				concierge_respawned = true
				_log("The Concierge calls in a Bellhop.")
		"boss_mycelial":
			if _count_alive_type("mycelial_node") < 2:
				enemies.append(FloorData.make_enemy("Mycelial Node", "mycelial_node", 20, 6, Color("#97bd82")))
				_log("A Mycelial Node sprouts from the floor.")


func _resolve_absorb_growth(host_index: int) -> void:
	var node_count := _count_alive_type("mycelial_node")
	for index in range(enemies.size()):
		if enemies[index]["type"] == "mycelial_node" and int(enemies[index]["hp"]) > 0:
			enemies[index]["hp"] = 0
	var host: Dictionary = enemies[host_index]
	host["hp"] = mini(int(host["max_hp"]), int(host["hp"]) + node_count * 12)
	host["damage"] = int(host["damage"]) + node_count * 2
	enemies[host_index] = host
	_log("The Host absorbs %d Node(s), restoring HP and growing stronger." % node_count)


func _tick_enemy_statuses(index: int) -> void:
	var enemy: Dictionary = enemies[index]
	StatusEffectHandler.tick_turn_start(self, enemy, false)
	if int(enemy["burn"]) > 0:
		enemy["hp"] = maxi(0, int(enemy["hp"]) - int(enemy["burn"]))
		enemy["burn"] = maxi(0, int(enemy["burn"]) - 1)
	if int(enemy["hacked"]) > 0 and not StatusEffectHandler.has_status(enemy, "hacked"):
		enemy["hacked"] = int(enemy["hacked"]) - 1
	if int(enemy["marked"]) > 0 and not StatusEffectHandler.has_status(enemy, "marked"):
		enemy["marked"] = int(enemy["marked"]) - 1
	StatusEffectHandler.tick_status_durations(enemy)
	enemies[index] = enemy


func _player_take_damage(amount: int, ignore_block: bool = false, attacker_index: int = -1, damage_type: String = "physical") -> void:
	if amount <= 0:
		return
	if attacker_index >= 0:
		player["took_attack_damage_this_turn"] = true
	amount = StatusEffectHandler.modify_incoming_damage(player, amount, damage_type)
	amount = StatusEffectHandler.consume_damage_barrier(self, player, amount)
	if amount <= 0:
		return
	var remaining := amount
	var absorbed_temporary := mini(int(player.get("temporary_hp", 0)), remaining)
	player["temporary_hp"] = int(player.get("temporary_hp", 0)) - absorbed_temporary
	remaining -= absorbed_temporary
	if not ignore_block:
		var absorbed := mini(int(player["block"]), remaining)
		player["block"] = int(player["block"]) - absorbed
		remaining -= absorbed
	var hp_lost := mini(int(player["hp"]), remaining)
	player["hp"] = maxi(0, int(player["hp"]) - remaining)
	player["last_damage_taken"] = hp_lost
	combat_took_damage = combat_took_damage or hp_lost > 0
	StatusEffectHandler.after_damage_to_player(self, amount, attacker_index)
	var retaliation := int(player.get("retaliation_damage", 0))
	if retaliation > 0 and attacker_index >= 0 and attacker_index < enemies.size() and int(enemies[attacker_index].get("hp", 0)) > 0:
		player["retaliation_damage"] = 0
		_deal_damage_to_target(retaliation, 0, attacker_index)
		_log("Retribution deals %d damage." % retaliation)


func _heal(amount: int) -> void:
	if amount <= 0:
		return
	if StatusEffectHandler.has_status(player, "null_pulse"):
		_log("Null Pulse prevents healing.")
		return
	amount = maxi(0, roundi(float(amount) * maxf(0.0, 1.0 - 0.15 * float(StatusEffectHandler.effective_stacks(player, "rustburn")))))
	if amount <= 0:
		_log("Rustburn prevents healing.")
		return
	var before := int(player["hp"])
	player["hp"] = mini(int(player["max_hp"]), before + amount)
	var recovered := int(player["hp"]) - before
	_log("Recover %d HP." % recovered)
	EchoHandler.overheal(self, amount - recovered)


func _remove_one_debuff() -> void:
	if StatusEffectHandler.remove_one_debuff(player, rng):
		_log("Removed a debuff.")
		return
	var removable: Array[String] = []
	if int(player["weak_turns"]) > 0:
		removable.append("weak_turns")
	if int(player["marked_turns"]) > 0:
		removable.append("marked_turns")
	if float(player["viral_percent"]) > 0.0:
		removable.append("viral_percent")
	if removable.is_empty():
		_log("No debuff to remove.")
		return
	var effect := removable[rng.randi_range(0, removable.size() - 1)]
	if effect == "viral_percent":
		player[effect] = 0.0
	else:
		player[effect] = 0
	_log("Removed a debuff.")


func _apply_random_debuff() -> void:
	match rng.randi_range(0, 2):
		0:
			StatusEffectHandler.apply_to_actor(player, "fractured", 2)
		1:
			StatusEffectHandler.apply_to_actor(player, "gospel_marked", 2)
		_:
			StatusEffectHandler.apply_to_actor(player, "viral_bloom", 3, 1, {"percent": 0.03})
	_log("The Singularity applies a random debuff.")


func _check_combat_state() -> void:
	if int(player["hp"]) <= 0:
		_finish_run(false)
	elif _all_enemies_defeated():
		_on_combat_won()


func _all_enemies_defeated() -> bool:
	for enemy in enemies:
		if int(enemy["hp"]) > 0:
			return false
	return true


func _on_combat_won() -> void:
	if prologue_active:
		if String(current_node.get("id", "")) == "prologue_combat":
			prologue_stage = "route_rest"
			_advance_to_map()
		else:
			_create_prologue_map()
			_refresh_ui()
		return
	var encounter_kind := String(current_node.get("type", "combat"))
	EchoHandler.combat_ended(self)
	if encounter_kind in ["elite", "boss"]:
		EchoHandler.elite_or_boss_won(self)
	var points := 50 if encounter_kind == "boss" else (25 if encounter_kind == "elite" else 15)
	run_points += points
	if encounter_kind == "boss":
		_log("Floor 1 boss defeated. +%d run points." % points)
		run_summary = "Floor 1 cleared. %d nodes visited; %d run points earned." % [visited_node_ids.size(), run_points]
		_build_reward_container()
		state = "boss_reward"
		_refresh_ui()
		return
	_log("Combat won. +%d run points. Choose one reward." % points)
	_build_reward_container()
	state = "reward"
	_refresh_ui()


func _build_reward_container() -> void:
	var encounter_kind := String(current_node.get("type", "combat"))
	var nanite_payout := 100 if encounter_kind == "boss" else (50 if encounter_kind == "elite" else 25)
	var excluded_names: Array = []
	for slot in SLOT_NAMES:
		var equipped: Dictionary = loadout[slot]
		if not equipped.is_empty():
			excluded_names.append(String(equipped["name"]))
	var augment_choices: Array = []
	for index in range(3):
		var augment := FloorData.random_augment(rng, excluded_names)
		augment_choices.append(augment)
		excluded_names.append(String(augment["name"]))
	var consumable_drop: Dictionary = {}
	var drop_chance := 0.35 if encounter_kind == "combat" else (0.6 if encounter_kind == "elite" else 1.0)
	if rng.randf() < drop_chance:
		consumable_drop = FloorData.random_consumable(rng)
	var echo_drops: Array = []
	var echo_chance := 1.0 if encounter_kind == "elite" else (0.0 if encounter_kind == "combat" else 0.5)
	if rng.randf() < echo_chance:
		echo_drops.append(FloorData.random_echo(rng))
	var boss_echo: Dictionary = _boss_echo_drop() if encounter_kind == "boss" else {}
	if not boss_echo.is_empty() and not _has_echo(String(boss_echo["name"])):
		echo_drops.append(boss_echo)
	reward_container = {
		"type": "combat_reward",
		"nanites": nanite_payout,
		"nanite_vial": {
			"type": "nanite_vial",
			"choices": augment_choices,
		},
		"consumable": consumable_drop,
		"echoes": echo_drops,
	}
	selected_reward_augment = -1


func _select_reward_augment(index: int) -> void:
	if state != "reward" and state != "boss_reward":
		return
	var choices: Array = reward_container.get("nanite_vial", {}).get("choices", [])
	if index < 0 or index >= choices.size():
		return
	selected_reward_augment = index
	_refresh_ui()


func _claim_rewards() -> void:
	if state != "reward" and state != "boss_reward":
		return
	var choices: Array = reward_container.get("nanite_vial", {}).get("choices", [])
	if selected_reward_augment < 0 or selected_reward_augment >= choices.size():
		return
	var boss_reward := state == "boss_reward"
	var augment: Dictionary = choices[selected_reward_augment]
	augment_inventory.append(augment.duplicate(true))
	player["nanites"] = int(player.get("nanites", 0)) + int(reward_container.get("nanites", 0))
	_log("Collected %d Nanites." % int(reward_container.get("nanites", 0)))
	var consumable: Dictionary = reward_container.get("consumable", {})
	if not consumable.is_empty():
		_add_consumable(consumable, "Reward")
	for echo in reward_container.get("echoes", []):
		_acquire_echo(echo)
	pending_reward_augment = augment.duplicate(true)
	pending_reward_boss = boss_reward
	state = "reward_equip"
	_refresh_ui()


func _resolve_reward_augment_equip(slot: String) -> void:
	if state != "reward_equip" or pending_reward_augment.is_empty():
		return
	if not slot.is_empty():
		if not SLOT_NAMES.has(slot) or not loadout.get(slot, {}).is_empty() or not _augment_can_use_slot(pending_reward_augment, slot):
			push_error("Cannot equip reward augment into invalid or occupied slot: %s" % slot)
			return
		if not _equip_augment_into_slot(pending_reward_augment, slot):
			push_error("Failed to equip reward augment into %s." % slot)
			return
		for augment_index in range(augment_inventory.size() - 1, -1, -1):
			if String(augment_inventory[augment_index].get("name", "")) == String(pending_reward_augment.get("name", "")):
				augment_inventory.remove_at(augment_index)
				break
		_log("Equipped %s in %s." % [String(pending_reward_augment["name"]), slot])
	else:
		_log("Kept %s in unequipped inventory." % String(pending_reward_augment["name"]))
	var boss_reward := pending_reward_boss
	pending_reward_augment.clear()
	pending_reward_boss = false
	if boss_reward:
		_finish_run(true)
		return
	reward_container.clear()
	_advance_to_map()


func _resolve_event_choice(choice: String) -> void:
	if state != "event":
		return
	match choice:
		"prologue_supplies":
			var heal_amount := int(prologue_road_event.get("heal_amount", 12))
			_heal(heal_amount)
			_log("You salvage roadside supplies and recover up to %d HP." % heal_amount)
		"prologue_continue":
			_log("You leave the ruined cart behind and continue up the road.")
		"patch":
			_heal(12)
			_log("The fractured hallway yields a medical patch.")
		"salvage":
			player["nanites"] = int(player.get("nanites", 0)) + 25
			_log("Salvaged 25 Nanites from the rift.")
		"rift":
			player["hp"] = maxi(1, int(player["hp"]) - 8)
			_acquire_echo(_echo_by_name("Echo of the Shattered Gate"))
		"fleshmonger":
			_acquire_echo(_echo_by_name("Echo of the Fleshmonger"))
		"leave":
			_log("You leave the encounter untouched.")
		"study":
			player["nanites"] = int(player.get("nanites", 0)) + 10
			_log("You study the signal and salvage 10 Nanites; lore collection is not implemented yet.")
		_:
			push_error("Unsupported event choice: %s" % choice)
			return
	_advance_to_map()


func _random_prologue_road_event() -> Dictionary:
	var encounters: Array[Dictionary] = [
		{
			"title": "WRECKED SERVICE CART",
			"description": "A wrecked service cart blocks the road. A sealed med kit is wedged beneath the broken axle.",
			"search_label": "SEARCH THE CART",
			"heal_amount": 12,
		},
		{
			"title": "COLLAPSED ROAD CLINIC",
			"description": "An emergency clinic has caved in, but a marked first-aid case is still within reach.",
			"search_label": "TAKE THE FIRST-AID CASE",
			"heal_amount": 16,
		},
		{
			"title": "ABANDONED SUPPLY LOCKER",
			"description": "A roadside locker hangs open. A few sealed ration packs could help you recover.",
			"search_label": "SEARCH THE LOCKER",
			"heal_amount": 8,
		},
	]
	return encounters[rng.randi_range(0, encounters.size() - 1)].duplicate(true)


func _generate_shop_stock() -> void:
	shop_augment_stock.clear()
	shop_echo_stock.clear()
	shop_consumable_stock.clear()
	shop_tab = "Augments"
	var excluded: Array = []
	for augment in augment_inventory:
		excluded.append(String(augment.get("name", "")))
	for slot in SLOT_NAMES:
		var equipped: Dictionary = loadout.get(slot, {})
		if not equipped.is_empty():
			excluded.append(String(equipped.get("name", "")))
	for index in range(2):
		var augment := FloorData.random_augment(rng, excluded)
		if augment.is_empty():
			push_error("Shop could not generate a distinct augment.")
			break
		excluded.append(String(augment["name"]))
		shop_augment_stock.append({
			"item": augment,
			"price": _augment_price(augment),
		})
	excluded.clear()
	for echo in echo_inventory:
		excluded.append(String(echo.get("name", "")))
	for index in range(2):
		var echo := FloorData.random_echo(rng, excluded)
		if echo.is_empty():
			break
		excluded.append(String(echo["name"]))
		shop_echo_stock.append({
			"item": echo,
			"price": _echo_price(echo),
		})
	excluded.clear()
	for index in range(3):
		var consumable := FloorData.random_consumable(rng)
		while excluded.has(String(consumable["name"])) and excluded.size() < FloorData.consumables().size():
			consumable = FloorData.random_consumable(rng)
		excluded.append(String(consumable["name"]))
		shop_consumable_stock.append({
			"item": consumable,
			"price": 40,
		})


func _augment_price(augment: Dictionary) -> int:
	match String(augment.get("rarity", "Common")):
		"Uncommon":
			return 150
		"Rare":
			return 200
		_:
			return 100


func _echo_price(echo: Dictionary) -> int:
	match String(echo.get("rarity", "Common")):
		"Common":
			return 200
		"Uncommon":
			return 250
		_:
			return 300


func _purchase_shop_stock(stock_type: String, index: int) -> void:
	if state != "shop":
		return
	var stock: Array = []
	match stock_type:
		"Augments":
			stock = shop_augment_stock
		"Echoes":
			stock = shop_echo_stock
		"Consumables":
			stock = shop_consumable_stock
		_:
			push_error("Unsupported shop stock type: %s" % stock_type)
			return
	if index < 0 or index >= stock.size():
		push_error("Shop stock index is out of range: %d" % index)
		return
	var entry: Dictionary = stock[index]
	var price := int(entry["price"])
	if int(player.get("nanites", 0)) < price:
		_log("Not enough Nanites.")
		_refresh_ui()
		return
	if stock_type == "Consumables" and consumable_inventory.size() >= _consumable_capacity():
		_log("Consumable capacity is full (%d)." % _consumable_capacity())
		_refresh_ui()
		return
	player["nanites"] = int(player["nanites"]) - price
	var item: Dictionary = entry["item"]
	match stock_type:
		"Augments":
			augment_inventory.append(item.duplicate(true))
			_log("Bought %s. It is now in unequipped inventory." % String(item["name"]))
		"Echoes":
			_acquire_echo(item)
		"Consumables":
			_add_consumable(item, "Purchased")
	stock.remove_at(index)
	_refresh_ui()


func _vendor_removal_cost() -> int:
	return VENDOR_REMOVE_BASE_COST + vendor_removals_this_run * VENDOR_REMOVE_COST_STEP


func _remove_augment_at_vendor(slot: String) -> void:
	if state != "shop" or not SLOT_NAMES.has(slot):
		return
	var augment: Dictionary = loadout.get(slot, {})
	if augment.is_empty():
		return
	var cost := _vendor_removal_cost()
	if int(player.get("nanites", 0)) < cost:
		_log("Removal costs %d Nanites." % cost)
		_refresh_ui()
		return
	player["nanites"] = int(player["nanites"]) - cost
	vendor_removals_this_run += 1
	loadout[slot] = {}
	_recalculate_max_hp()
	_log("Removed %s for %d Nanites." % [String(augment["name"]), cost])
	_refresh_ui()


func _replace_augment_at_vendor(slot: String, selector: OptionButton) -> void:
	if state != "shop" or not SLOT_NAMES.has(slot) or selector.selected < 0:
		return
	var equipped: Dictionary = loadout.get(slot, {})
	if equipped.is_empty():
		return
	var augment_index := selector.get_item_id(selector.selected)
	if augment_index < 0 or augment_index >= augment_inventory.size():
		return
	var replacement: Dictionary = augment_inventory[augment_index]
	if not _augment_can_use_slot(replacement, slot):
		push_error("Augment %s cannot be equipped in %s." % [replacement.get("name", "<unnamed>"), slot])
		return
	var cost := _vendor_removal_cost()
	if int(player.get("nanites", 0)) < cost:
		_log("Replacement costs %d Nanites." % cost)
		_refresh_ui()
		return
	player["nanites"] = int(player["nanites"]) - cost
	vendor_removals_this_run += 1
	augment_inventory.remove_at(augment_index)
	if not _equip_augment_into_slot(replacement, slot, true):
		player["nanites"] = int(player["nanites"]) + cost
		vendor_removals_this_run -= 1
		augment_inventory.insert(augment_index, replacement)
		push_error("Vendor failed to equip a validated replacement in %s." % slot)
		return
	_log("%s replaced the %s-slot augment for %d Nanites." % [String(replacement["name"]), slot, cost])
	_refresh_ui()


func _buy_shop_item(item_name: String, cost: int) -> void:
	if state != "shop":
		return
	if int(player.get("nanites", 0)) < cost:
		_log("Not enough Nanites.")
		_refresh_ui()
		return
	if item_name == "Nanite Injection Vial":
		if consumable_inventory.size() >= _consumable_capacity():
			_log("Consumable capacity is full (%d)." % _consumable_capacity())
			_refresh_ui()
			return
		player["nanites"] = int(player["nanites"]) - cost
		_add_consumable(FloorData.consumables()[0], "Purchased")
		_log("Bought %s for %d Nanites." % [item_name, cost])
		_refresh_ui()
		return
	push_error("Unknown shop item: %s" % item_name)


func _leave_shop() -> void:
	if state == "shop":
		_advance_to_map()


func _take_rest() -> void:
	if state != "rest":
		return
	var amount := roundi(float(int(player["max_hp"])) * 0.3)
	_heal(amount)
	if prologue_active and String(current_node.get("id", "")) == "prologue_rest":
		prologue_stage = "complete"
		prologue_completed = true
		_save_profile()
		state = "prologue_outro"
		_refresh_ui()
		return
	_advance_to_map()


func _tune_augment(slot: String) -> void:
	if state != "rest":
		return
	var augment: Dictionary = loadout.get(slot, {})
	if augment.is_empty() or bool(augment.get("tuned", false)):
		return
	augment["tuned"] = true
	var abilities: Array = augment.get("abilities", [])
	for index in range(abilities.size()):
		var ability: Dictionary = abilities[index]
		ability["effects"] = _tune_effects(ability.get("effects", []))
		augment["abilities"][index] = ability
	loadout[slot] = augment
	_log("Tuned %s. Its active abilities are stronger for this run." % augment["name"])
	_advance_to_map()


func _tune_effects(effects: Array) -> Array:
	var tuned: Array = []
	for effect in effects:
		var updated: Dictionary = effect.duplicate(true)
		if String(updated.get("type", "")) in ["damage", "block", "heal", "focus", "damage_buff"]:
			var amount := int(updated.get("amount", 0))
			if amount > 0:
				updated["amount"] = amount + maxi(1, roundi(float(amount) * 0.2))
		tuned.append(updated)
	return tuned


func _finish_run(victory: bool) -> void:
	if prologue_active:
		state = "prologue_intro"
		prologue_stage = "intro"
		_refresh_ui()
		return
	if run_finished:
		return
	run_finished = true
	state = "complete" if victory else "game_over"
	var earned_xp := run_points
	var threshold := metal_level * 100
	metal_xp += earned_xp
	while metal_xp >= threshold:
		metal_xp -= threshold
		metal_level += 1
		threshold = metal_level * 100
	_save_profile()
	if run_summary.is_empty():
		run_summary = "Run ended at %s. %d nodes visited; %d run points became Metal XP." % [
			String(current_node.get("title", "the Tower")),
			visited_node_ids.size(),
			earned_xp,
		]
	else:
		run_summary += " %d Metal XP banked; %d run-only Nanites collected." % [earned_xp, int(player.get("nanites", 0))]
	_refresh_ui()


func _has_augment(augment_name: String) -> bool:
	for slot in SLOT_NAMES:
		if loadout[slot].get("name", "") == augment_name:
			return true
	return false


func _has_echo(echo_name: String) -> bool:
	return EchoHandler.has_echo(self, echo_name)


func _acquire_echo(echo: Dictionary) -> void:
	if echo.is_empty():
		push_error("Cannot acquire an unknown Echo.")
		return
	var echo_name := String(echo.get("name", ""))
	if echo_name.is_empty():
		push_error("Cannot acquire an Echo without a name.")
		return
	if _has_echo(echo_name):
		_log("Already carrying %s." % echo_name)
		return
	echo_inventory.append(echo.duplicate(true))
	inventory_container["echoes"] = echo_inventory
	_log("Acquired %s." % echo_name)


func _echo_by_name(echo_name: String) -> Dictionary:
	for echo in FloorData.echoes():
		if String(echo.get("name", "")) == echo_name:
			return echo
	push_error("Unknown Echo: %s" % echo_name)
	return {}


func _boss_echo_drop() -> Dictionary:
	match String(current_boss.get("type", "")):
		"boss_concierge":
			return _echo_by_name("Echo of Rusted Glory")
		"boss_challenger":
			return _echo_by_name("Echo of Overdrive's Shadow")
	return {}


func _echo_names(echoes: Array) -> PackedStringArray:
	var names: PackedStringArray = []
	for echo in echoes:
		names.append(String(echo.get("name", "Echo")))
	return names


func _log(message: String) -> void:
	combat_log.append(message)
	while combat_log.size() > 5:
		combat_log.pop_front()


func _refresh_ui() -> void:
	if DisplayServer.get_name() == "headless":
		return
	hover_tooltip_source = null
	hover_tooltip_text = ""
	hover_tooltip_pinned = false
	hover_tooltip_panel = null
	hover_tooltip_body = null
	hover_tooltip_definition = null
	for child in get_children():
		remove_child(child)
		child.queue_free()
	queue_redraw()
	if state == "title":
		_draw_title_ui()
	elif state == "main_menu":
		_draw_main_menu_ui()
	elif state in ["prologue_intro", "prologue_outro"]:
		_draw_prologue_ui()
	else:
		_draw_header()
		match state:
			"map": _draw_map_ui()
			"battle": _draw_battle_ui()
			"reward", "boss_reward": _draw_reward_ui()
			"reward_equip": _draw_reward_equip_ui()
			"rest": _draw_rest_ui()
			"event": _draw_event_ui()
			"shop": _draw_shop_ui()
			"inventory": _draw_inventory_ui()
			"complete", "game_over": _draw_end_ui()
	_register_hover_tooltips()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		if event.pressed and hover_tooltip_source != null:
			hover_tooltip_pinned = true
			get_viewport().set_input_as_handled()
		elif not event.pressed:
			hover_tooltip_pinned = false
			_update_hover_tooltip_visibility()
	elif event is InputEventMouseMotion:
		_update_hover_tooltip_visibility()


func _register_hover_tooltips() -> void:
	_register_hover_tooltips_in(self)
	_create_hover_tooltip_ui()


func _register_hover_tooltips_in(parent: Node) -> void:
	for child in parent.get_children():
		if child is Control:
			var control := child as Control
			if not control.tooltip_text.is_empty():
				control.set_meta("hover_tooltip_text", control.tooltip_text)
				control.tooltip_text = ""
				if control.mouse_filter == Control.MOUSE_FILTER_IGNORE:
					control.mouse_filter = Control.MOUSE_FILTER_PASS
				control.mouse_entered.connect(_on_hover_tooltip_entered.bind(control))
				control.mouse_exited.connect(_on_hover_tooltip_exited.bind(control))
		_register_hover_tooltips_in(child)


func _create_hover_tooltip_ui() -> void:
	var panel := PanelContainer.new()
	panel.name = "PinnedHoverTooltip"
	panel.custom_minimum_size = Vector2(460, 224)
	panel.size = Vector2(460, 224)
	panel.visible = false
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.z_index = 100
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#111a22f5")
	style.border_color = CYAN
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	hover_tooltip_panel = panel

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 5)
	panel.add_child(layout)
	var body := RichTextLabel.new()
	body.name = "TooltipText"
	body.custom_minimum_size = Vector2(430, 143)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.mouse_filter = Control.MOUSE_FILTER_STOP
	body.add_theme_font_size_override("normal_font_size", 12)
	body.add_theme_color_override("default_color", TEXT)
	body.meta_hover_started.connect(_on_hover_tooltip_keyword_entered)
	body.meta_hover_ended.connect(_on_hover_tooltip_keyword_exited)
	layout.add_child(body)
	hover_tooltip_body = body
	var definition := Label.new()
	definition.name = "KeywordDefinition"
	definition.custom_minimum_size = Vector2(430, 32)
	definition.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	definition.add_theme_font_size_override("font_size", 11)
	definition.add_theme_color_override("font_color", GOLD)
	definition.visible = false
	definition.mouse_exited.connect(_on_hover_tooltip_definition_exited)
	layout.add_child(definition)
	hover_tooltip_definition = definition
	var hint := Label.new()
	hint.text = "Hold RIGHT MOUSE BUTTON to pin · hover underlined keywords for definitions"
	hint.add_theme_font_size_override("font_size", 9)
	hint.add_theme_color_override("font_color", MUTED)
	layout.add_child(hint)


func _on_hover_tooltip_entered(control: Control) -> void:
	if not control.has_meta("hover_tooltip_text") or hover_tooltip_panel == null:
		return
	if hover_tooltip_pinned:
		return
	hover_tooltip_source = control
	hover_tooltip_text = String(control.get_meta("hover_tooltip_text"))
	hover_tooltip_pinned = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	hover_tooltip_definition.visible = false
	hover_tooltip_body.clear()
	_append_hover_tooltip_text(hover_tooltip_text)
	hover_tooltip_panel.visible = true
	_position_hover_tooltip()


func _on_hover_tooltip_exited(control: Control) -> void:
	if control != hover_tooltip_source:
		return
	_update_hover_tooltip_visibility()


func _update_hover_tooltip_visibility() -> void:
	if hover_tooltip_panel == null or not hover_tooltip_panel.visible or hover_tooltip_pinned:
		return
	var pointer := get_global_mouse_position()
	var over_source := is_instance_valid(hover_tooltip_source) and hover_tooltip_source.get_global_rect().has_point(pointer)
	var over_tooltip := hover_tooltip_panel.get_global_rect().has_point(pointer)
	if not over_source and not over_tooltip:
		hover_tooltip_source = null
		hover_tooltip_text = ""
		hover_tooltip_panel.visible = false


func _position_hover_tooltip() -> void:
	if hover_tooltip_panel == null:
		return
	var pointer := get_global_mouse_position()
	var viewport_size := get_viewport_rect().size
	var panel_size := hover_tooltip_panel.size
	var popup_position := pointer + Vector2(18, 18)
	if popup_position.x + panel_size.x > viewport_size.x:
		popup_position.x = pointer.x - panel_size.x - 18
	if popup_position.y + panel_size.y > viewport_size.y:
		popup_position.y = pointer.y - panel_size.y - 18
	hover_tooltip_panel.global_position = popup_position.clamp(Vector2.ZERO, viewport_size - panel_size)


func _tooltip_glossary() -> Dictionary:
	var glossary := {}
	for status in StatusEffectHandler.status_names():
		glossary[status] = {
			"label": StatusEffectHandler.label(status),
			"definition": StatusEffectHandler.glossary_definition(status),
		}
	glossary["damage_buff"] = {
		"label": "Damage Buff",
		"definition": "Increases your outgoing damage by the displayed percentage for the remaining turns.",
	}
	glossary["buff"] = {
		"label": "Buff",
		"definition": "A positive effect that improves a combatant or grants a beneficial ability.",
	}
	glossary["debuff"] = {
		"label": "Debuff",
		"definition": "A negative effect that harms, weakens, or restricts a combatant.",
	}
	glossary["block"] = {
		"label": "Block",
		"definition": "Block absorbs incoming damage before it reduces HP.",
	}
	glossary["focus"] = {
		"label": "Focus",
		"definition": "Focus pays ability costs and refreshes to its current cap at the start of your turn.",
	}
	glossary["gospel_mark"] = {
		"label": "Gospel Mark",
		"definition": StatusEffectHandler.glossary_definition("gospel_marked"),
	}
	return glossary


func _append_hover_tooltip_text(text: String) -> void:
	var glossary := _tooltip_glossary()
	var cursor := 0
	while cursor < text.length():
		var next_position := text.length()
		var next_label := ""
		var next_key := ""
		for key in glossary:
			var keyword := String(glossary[key]["label"])
			var found := _find_hover_keyword(text, keyword, cursor)
			if found >= 0 and (found < next_position or (found == next_position and keyword.length() > next_label.length())):
				next_position = found
				next_label = keyword
				next_key = String(key)
		if next_key.is_empty():
			hover_tooltip_body.append_text(text.substr(cursor))
			break
		if next_position > cursor:
			hover_tooltip_body.append_text(text.substr(cursor, next_position - cursor))
		hover_tooltip_body.push_meta("status:" + next_key)
		hover_tooltip_body.append_text(text.substr(next_position, next_label.length()))
		hover_tooltip_body.pop()
		cursor = next_position + next_label.length()


func _find_hover_keyword(text: String, keyword: String, from_index: int) -> int:
	var search_from := from_index
	while search_from < text.length():
		var found := text.findn(keyword, search_from)
		if found < 0:
			return -1
		var before_is_word := found > 0 and _is_hover_word_character(text.unicode_at(found - 1))
		var after_index := found + keyword.length()
		var after_is_word := after_index < text.length() and _is_hover_word_character(text.unicode_at(after_index))
		if not before_is_word and not after_is_word:
			return found
		search_from = found + keyword.length()
	return -1


func _is_hover_word_character(character: int) -> bool:
	return (
		(character >= 48 and character <= 57)
		or (character >= 65 and character <= 90)
		or (character >= 97 and character <= 122)
		or character == 95
	)


func _on_hover_tooltip_keyword_entered(meta: Variant) -> void:
	var meta_text := String(meta)
	if not meta_text.begins_with("status:"):
		return
	var key := meta_text.trim_prefix("status:")
	var glossary: Dictionary = _tooltip_glossary()
	if not glossary.has(key):
		return
	var entry: Dictionary = glossary[key]
	hover_tooltip_definition.text = "%s: %s" % [String(entry["label"]), String(entry["definition"])]
	hover_tooltip_definition.visible = true


func _on_hover_tooltip_keyword_exited(_meta: Variant) -> void:
	if hover_tooltip_definition != null and not hover_tooltip_definition.get_global_rect().has_point(get_global_mouse_position()):
		hover_tooltip_definition.visible = false


func _on_hover_tooltip_definition_exited() -> void:
	if hover_tooltip_definition != null:
		hover_tooltip_definition.visible = false


func _show_main_menu() -> void:
	state = "main_menu"
	_refresh_ui()


func _start_from_main_menu() -> void:
	if state != "main_menu":
		return
	if prologue_completed:
		_start_new_run()
	else:
		_begin_prologue("first_run")


func _replay_prologue() -> void:
	if state == "main_menu":
		_begin_prologue("replay")


func _toggle_rarity_ability_count_prototype() -> void:
	if state != "main_menu":
		return
	rarity_ability_count_prototype = not rarity_ability_count_prototype
	_refresh_ui()


func _draw_title_ui() -> void:
	_add_label("VEGA CORPORATION PRESENTS", Vector2(112, 145), Vector2(520, 25), 13, CYAN)
	_add_label("TOWER", Vector2(103, 191), Vector2(600, 84), 64, TEXT)
	_add_label("OF VEGA", Vector2(108, 274), Vector2(650, 73), 50, GOLD)
	_add_label("ASCEND. ADAPT. SURVIVE.", Vector2(115, 368), Vector2(520, 25), 15, MUTED)
	_add_label("A chrome-soaked climb through the ruins of paradise.", Vector2(115, 401), Vector2(520, 25), 13, MUTED)
	_add_button("ENTER THE TOWER", Rect2(115, 477, 300, 54), Callable(self, "_show_main_menu"), CYAN)
	_add_label("PIXEL ART ROGUELIKE  ·  FLOOR 01", Vector2(115, 658), Vector2(450, 20), 11, MUTED)


func _draw_main_menu_ui() -> void:
	_add_label("TOWER OF VEGA", Vector2(115, 139), Vector2(600, 52), 38, TEXT)
	_add_label("THE TOWER IS WAITING.", Vector2(119, 195), Vector2(500, 25), 14, GOLD)
	_add_panel(Rect2(108, 254, 438, 375), PANEL, BORDER)
	_add_label("MAIN MENU", Vector2(138, 274), Vector2(370, 28), 16, CYAN)
	_add_button("START CLIMB", Rect2(138, 326, 350, 50), Callable(self, "_start_from_main_menu"), GREEN)
	_add_button("PLAY PROLOGUE" if not prologue_completed else "REPLAY PROLOGUE", Rect2(138, 388, 350, 42), Callable(self, "_replay_prologue"), CYAN)
	_add_label("METAL LEVEL  %d" % metal_level, Vector2(140, 448), Vector2(320, 25), 15, GOLD)
	_add_label("%d / %d META XP" % [metal_xp, metal_level * 100], Vector2(140, 478), Vector2(320, 22), 12, MUTED)
	_add_button(
		"REGULAR ABILITY CAP: %s" % ("ON" if rarity_ability_count_prototype else "OFF"),
		Rect2(138, 516, 350, 36),
		Callable(self, "_toggle_rarity_ability_count_prototype"),
		GOLD if rarity_ability_count_prototype else MUTED
	)
	_add_button("QUIT", Rect2(138, 562, 150, 38), Callable(self, "_quit_game"), RED)
	_add_label("Regular abilities: Common 1 · Uncommon 2 · Rare 3; specials added.", Vector2(138, 604), Vector2(390, 20), 10, MUTED)


func _draw_prologue_ui() -> void:
	_add_panel(Rect2(180, 119, 920, 476), PANEL, BORDER)
	if state == "prologue_intro":
		_add_label("FIRST CONTACT", Vector2(230, 160), Vector2(820, 46), 32, CYAN)
		_add_label(
			"Vega's tower is a broadcast death game.\nYou have 3 Focus each turn.\nSpend it on Punch to attack or Block to defend.\nEnemy intent is shown before you end your turn.",
			Vector2(232, 235),
			Vector2(790, 132),
			17,
			TEXT
		)
		_add_label("Try the basics against a low-risk training drone. You can skip at any time.", Vector2(232, 382), Vector2(790, 44), 14, MUTED)
		_add_button("BEGIN TRAINING", Rect2(232, 477, 270, 50), Callable(self, "_start_prologue_training"), GREEN)
		_add_button("SKIP", Rect2(518, 477, 170, 50), Callable(self, "_skip_prologue"), BORDER)
		return
	_add_label("THE TOWER AWAITS", Vector2(230, 160), Vector2(820, 46), 32, GOLD)
	_add_label(
		"You made it along the ruined road: found an encounter, survived a fight, and rested before the tower.\n\nYour first climb is ready. More routes and challenges wait above.",
		Vector2(232, 235),
		Vector2(790, 132),
		17,
		TEXT
	)
	_add_label("Prologue complete. You can replay it from the main menu.", Vector2(232, 382), Vector2(790, 44), 14, MUTED)
	_add_button("CONTINUE TO THE TOWER" if prologue_mode == "first_run" else "RETURN TO MENU", Rect2(232, 477, 320, 50), Callable(self, "_continue_from_prologue_outro"), GREEN)


func _quit_game() -> void:
	get_tree().quit()


func _draw_header() -> void:
	if prologue_active:
		_add_label("TOWER OF VEGA", Vector2(30, 18), Vector2(390, 38), 27, TEXT)
		var prologue_header := "FIRST CONTACT  /  THE RUINED ROAD" if state == "map" else "FIRST CONTACT  /  TRAINING SIMULATION"
		_add_label(prologue_header, Vector2(32, 55), Vector2(620, 20), 12, CYAN)
		_add_button("SKIP TUTORIAL", Rect2(1080, 24, 166, 38), Callable(self, "_skip_prologue"), RED)
		return
	_add_label("TOWER OF VEGA", Vector2(30, 18), Vector2(390, 38), 27, TEXT)
	_add_label("FLOOR 01  /  THE ROTTING RESORT", Vector2(32, 55), Vector2(520, 20), 12, CYAN)
	var node_text := "NODE MAP" if state == "map" else "INVENTORY" if state == "inventory" else String(current_node.get("title", "FLOOR 1"))
	_add_label("%s     NANITES %d  ·  METAL %d  ·  %d / %d XP" % [node_text.to_upper(), int(player.get("nanites", 0)), metal_level, metal_xp, metal_level * 100], Vector2(470, 28), Vector2(495, 26), 11, GOLD)
	if state != "inventory":
		_add_button("INVENTORY", Rect2(975, 24, 126, 38), Callable(self, "_open_inventory"), CYAN)
	else:
		_add_button("BACK", Rect2(975, 24, 126, 38), Callable(self, "_close_inventory"), CYAN)
	_add_button("NEW RUN", Rect2(1115, 24, 132, 38), Callable(self, "_start_new_run"), RED)
	_draw_progress_track()


func _draw_progress_track() -> void:
	var rows: Array = floor_map.get("rows", [])
	if rows.size() < 3:
		return
	var encounter_rows := rows.size() - 2
	var current_row := _current_map_depth()
	_add_label(
		"CLIMB  ·  ENCOUNTER %d / %d  ·  REST %d  ·  BOSS %d" % [
			mini(current_row + 1, encounter_rows),
			encounter_rows,
			encounter_rows + 1,
			encounter_rows + 2,
		],
		Vector2(32, 81),
		Vector2(900, 18),
		11,
		CYAN
	)


func _current_map_depth() -> int:
	var nodes: Dictionary = floor_map.get("nodes", {})
	if not accessible_node_ids.is_empty():
		return int(nodes.get(String(accessible_node_ids[0]), {}).get("row", 0))
	if not visited_node_ids.is_empty():
		return int(nodes.get(String(visited_node_ids.back()), {}).get("row", 0))
	return 0


func _draw_map_ui() -> void:
	_add_panel(Rect2(54, 117, 1172, 575), PANEL, BORDER)
	var map_title := "THE RUINED ROAD" if prologue_active else "FLOOR 1 · THE ROTTING RESORT"
	var map_instruction := "Follow the only route: handle the roadside encounter, survive the ambush, then rest." if prologue_active else "Choose a connected node. Scroll vertically to explore the full climb; Rest and the boss are at the end."
	_add_label(map_title, Vector2(82, 130), Vector2(550, 32), 23, CYAN)
	_add_label(map_instruction, Vector2(83, 163), Vector2(1080, 24), 13, MUTED)
	var rows: Array = floor_map.get("rows", [])
	if rows.is_empty():
		push_error("Cannot draw the map because its generated rows are empty.")
		return
	var viewport := ScrollContainer.new()
	viewport.position = Vector2(82, 199)
	viewport.size = Vector2(1116, 421)
	viewport.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	viewport.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	add_child(viewport)
	var map_height := 84.0 + float(rows.size() - 1) * 88.0
	var map_canvas := Control.new()
	map_canvas.custom_minimum_size = Vector2(1116, map_height)
	map_canvas.size = Vector2(1116, map_height)
	map_canvas.mouse_filter = Control.MOUSE_FILTER_PASS
	viewport.add_child(map_canvas)
	if prologue_active:
		_add_prologue_road_backdrop(map_canvas)

	var nodes: Dictionary = floor_map.get("nodes", {})
	for row in rows:
		for node in row:
			for next_id in node.get("connections", []):
				var next_node: Dictionary = nodes.get(String(next_id), {})
				if not next_node.is_empty():
					_add_map_connection(map_canvas, _map_node_position(node), _map_node_position(next_node))
	for row in rows:
		for node in row:
			var node_id := String(node["id"])
			var center := _map_node_position(node)
			var visited := visited_node_ids.has(node_id)
			var reachable := accessible_node_ids.has(node_id)
			var kind := String(node["type"])
			var accent := _node_color(kind)
			var button := Button.new()
			button.text = _map_node_label(node, visited)
			button.position = center - Vector2(100, 25)
			button.size = Vector2(200, 50)
			button.disabled = not reachable
			button.focus_mode = Control.FOCUS_NONE
			button.add_theme_font_size_override("font_size", 11)
			button.add_theme_color_override("font_color", TEXT)
			button.tooltip_text = "Random encounter" if kind == "event" else String(node.get("title", kind.capitalize()))
			for state_name in ["normal", "hover", "pressed", "disabled"]:
				var style := StyleBoxFlat.new()
				style.bg_color = Color("#283744") if state_name == "normal" else Color("#344852") if state_name == "hover" else Color("#1b252e") if state_name == "pressed" else Color("#20252b")
				style.border_color = accent if state_name != "disabled" else BORDER.darkened(0.3)
				style.set_border_width_all(2)
				button.add_theme_stylebox_override(state_name, style)
			button.pressed.connect(Callable(self, "_enter_map_node").bind(node_id))
			map_canvas.add_child(button)
	call_deferred("_set_map_scroll_position", viewport, _map_node_position({"row": map_scroll_target_row, "column": 0}).y)
	var map_footer := "Follow the connected nodes to the tower lift." if prologue_active else "Scroll up toward the tower summit; scroll down to review earlier routes."
	if prologue_active:
		map_footer = "Ruined Road  ·  Random Encounter  →  Combat  →  Rest"
	_add_label(map_footer, Vector2(83, 651), Vector2(1060, 22), 11, MUTED)


func _add_prologue_road_backdrop(map_canvas: Control) -> void:
	_add_prologue_ruins(map_canvas, false)
	_add_prologue_ruins(map_canvas, true)

	var tower_color := Color("#343d43")
	var tower_window := Color("#d0a85e")
	for block in [
		Rect2(Vector2(536, 3), Vector2(44, 24)),
		Rect2(Vector2(544, -5), Vector2(28, 8)),
		Rect2(Vector2(550, -13), Vector2(16, 8)),
		Rect2(Vector2(530, 11), Vector2(6, 16)),
		Rect2(Vector2(580, 11), Vector2(6, 16)),
	]:
		var tower_block := ColorRect.new()
		tower_block.position = block.position
		tower_block.size = block.size
		tower_block.color = tower_color
		tower_block.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map_canvas.add_child(tower_block)
	for block in [
		Rect2(Vector2(550, 6), Vector2(5, 7)),
		Rect2(Vector2(563, 6), Vector2(5, 7)),
		Rect2(Vector2(550, 17), Vector2(5, 6)),
		Rect2(Vector2(563, 17), Vector2(5, 6)),
	]:
		var window := ColorRect.new()
		window.position = block.position
		window.size = block.size
		window.color = tower_window
		window.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map_canvas.add_child(window)

	var road := Polygon2D.new()
	road.polygon = PackedVector2Array([
		Vector2(392, 260),
		Vector2(466, 0),
		Vector2(650, 0),
		Vector2(724, 260),
	])
	road.color = Color("#252b31")
	map_canvas.add_child(road)

	for edge_points in [
		PackedVector2Array([Vector2(392, 260), Vector2(466, 0)]),
		PackedVector2Array([Vector2(724, 260), Vector2(650, 0)]),
	]:
		var road_edge := Line2D.new()
		road_edge.points = edge_points
		road_edge.width = 5.0
		road_edge.default_color = Color("#75644e")
		map_canvas.add_child(road_edge)

	for mark_y in [35.0, 96.0, 157.0, 218.0]:
		var road_mark := ColorRect.new()
		road_mark.position = Vector2(555, mark_y)
		road_mark.size = Vector2(6, 18)
		road_mark.color = Color("#81785f")
		road_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map_canvas.add_child(road_mark)

	for debris in [
		Rect2(Vector2(380, 47), Vector2(18, 8)),
		Rect2(Vector2(405, 159), Vector2(11, 12)),
		Rect2(Vector2(675, 82), Vector2(15, 9)),
		Rect2(Vector2(710, 201), Vector2(17, 11)),
		Rect2(Vector2(438, 230), Vector2(9, 8)),
		Rect2(Vector2(660, 43), Vector2(10, 7)),
		Rect2(Vector2(520, 177), Vector2(8, 4)),
		Rect2(Vector2(588, 93), Vector2(7, 5)),
	]:
		var rubble := ColorRect.new()
		rubble.position = debris.position
		rubble.size = debris.size
		rubble.color = Color("#75644e")
		rubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map_canvas.add_child(rubble)


func _add_prologue_ruins(map_canvas: Control, right_side: bool) -> void:
	var rubble_color := Color("#302f31")
	var wall_color := Color("#454348")
	var lit_window := Color("#a8754f")
	var wall_points := PackedVector2Array([
		Vector2(84, 260),
		Vector2(84, 105),
		Vector2(111, 105),
		Vector2(111, 72),
		Vector2(140, 72),
		Vector2(140, 91),
		Vector2(166, 91),
		Vector2(166, 54),
		Vector2(209, 54),
		Vector2(209, 79),
		Vector2(246, 79),
		Vector2(246, 119),
		Vector2(276, 119),
		Vector2(276, 260),
	])
	var windows := [
		Rect2(Vector2(103, 128), Vector2(12, 18)),
		Rect2(Vector2(148, 112), Vector2(10, 14)),
		Rect2(Vector2(180, 77), Vector2(12, 17)),
		Rect2(Vector2(225, 146), Vector2(14, 18)),
		Rect2(Vector2(120, 194), Vector2(13, 16)),
		Rect2(Vector2(196, 209), Vector2(12, 15)),
	]
	if right_side:
		for index in range(wall_points.size()):
			wall_points[index].x = 1116.0 - wall_points[index].x
		for index in range(windows.size()):
			var window: Rect2 = windows[index]
			window.position.x = 1116.0 - window.position.x - window.size.x
			windows[index] = window
	wall_points.reverse()
	var building := Polygon2D.new()
	building.polygon = wall_points
	building.color = rubble_color
	map_canvas.add_child(building)

	var facade := Polygon2D.new()
	facade.polygon = PackedVector2Array([
		Vector2(104, 260),
		Vector2(104, 112),
		Vector2(165, 99),
		Vector2(165, 260),
	])
	if right_side:
		for index in range(facade.polygon.size()):
			facade.polygon[index].x = 1116.0 - facade.polygon[index].x
		facade.polygon.reverse()
	facade.color = wall_color
	map_canvas.add_child(facade)

	for window_rect in windows:
		var window_light := ColorRect.new()
		window_light.position = window_rect.position
		window_light.size = window_rect.size
		window_light.color = lit_window
		window_light.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map_canvas.add_child(window_light)

	for crack_points in [
		PackedVector2Array([Vector2(217, 96), Vector2(208, 127), Vector2(220, 146), Vector2(213, 176)]),
		PackedVector2Array([Vector2(91, 174), Vector2(111, 185), Vector2(103, 212)]),
	]:
		if right_side:
			for index in range(crack_points.size()):
				crack_points[index].x = 1116.0 - crack_points[index].x
			crack_points.reverse()
		var wall_crack := Line2D.new()
		wall_crack.points = crack_points
		wall_crack.width = 3.0
		wall_crack.default_color = Color("#171d22")
		map_canvas.add_child(wall_crack)


func _add_map_connection(map_canvas: Control, start: Vector2, end: Vector2) -> void:
	var connection := Line2D.new()
	connection.points = PackedVector2Array([start, end])
	connection.width = 3.0
	connection.default_color = Color("#536471")
	connection.antialiased = true
	map_canvas.add_child(connection)


func _set_map_scroll_position(viewport: ScrollContainer, target_y: float) -> void:
	if not is_instance_valid(viewport):
		return
	var max_scroll := maxf(0.0, viewport.get_child(0).size.y - viewport.size.y)
	viewport.scroll_vertical = roundi(clampf(target_y - viewport.size.y / 2.0, 0.0, max_scroll))


func _node_color(node_type: String) -> Color:
	match node_type:
		"combat": return RED
		"elite": return GOLD
		"event": return CYAN
		"shop": return GREEN
		"rest": return GREEN
		"boss": return RED
	return BORDER


func _draw_battle_ui() -> void:
	_add_panel(Rect2(24, 111, 230, 310), Color("#1a222dbb"), BORDER)
	_add_label("YOU / MEATBAG", Vector2(39, 124), Vector2(185, 22), 13, CYAN)
	_add_label("%d / %d HP" % [player["hp"], player["max_hp"]], Vector2(40, 302), Vector2(185, 26), 20, RED if int(player["hp"]) <= int(player["max_hp"]) * 0.35 else TEXT)
	_add_progress_bar(Vector2(40, 331), Vector2(188, 12), float(player["hp"]) / float(player["max_hp"]), RED)
	_add_label("BLOCK  %d" % player["block"], Vector2(40, 352), Vector2(90, 20), 13, CYAN)
	_add_label("FOCUS  %d / %d" % [player["focus"], player["focus_cap"]], Vector2(133, 352), Vector2(105, 20), 13, GOLD)
	_draw_player_debuffs()
	if int(player.get("corruption", 0)) > 0:
		_add_label("CORRUPTION  %d" % player["corruption"], Vector2(40, 410), Vector2(190, 12), 10, MUTED)

	var encounter_title := String(current_node.get("title", "Floor 1 Encounter"))
	var ally_text := "  ·  DRONES %d" % active_drones.size() if not active_drones.is_empty() else ""
	if drone_turns > 0:
		ally_text += "  ·  GHOSTWAVE %dT" % drone_turns
	_add_label("%s  /  TURN %02d%s" % [encounter_title.to_upper(), turn_number, ally_text], Vector2(282, 111), Vector2(940, 24), 14, GOLD)
	if prologue_active:
		var lesson_text := "Watch the intent resolve. Focus refreshes at your turn start; defeat the drone to continue."
		match prologue_stage:
			"punch":
				lesson_text = "Use Punch to attack and spend 1 Focus."
			"block":
				lesson_text = "Now use Block to gain defense against the forecast attack."
			"turn":
				lesson_text = "Enemy intent is forecast above. End Turn to let it act."
		_add_label(lesson_text, Vector2(282, 78), Vector2(940, 25), 13, CYAN)
	var count := enemies.size()
	var card_width := minf(278.0, 930.0 / maxf(1.0, float(count)))
	var gap := 14.0
	var total_width := float(count) * card_width + float(count - 1) * gap
	var start_x := 288.0 + (950.0 - total_width) / 2.0
	for index in range(count):
		var enemy: Dictionary = enemies[index]
		var x := start_x + float(index) * (card_width + gap)
		var rect := Rect2(x, 143, card_width, 260)
		var is_target := selected_target == index
		_add_panel(rect, Color("#202a35bb"), GOLD if is_target else BORDER)
		var intent_text := "DEFEATED" if int(enemy["hp"]) <= 0 else String(enemy["intent"].get("label", "Choosing..."))
		var button := _make_button(
			"",
			rect,
			Callable(self, "_select_target").bind(index),
			GOLD if is_target else CYAN,
			int(enemy["hp"]) <= 0
		)
		for state_name in ["normal", "hover", "pressed", "disabled"]:
			var clear_style := StyleBoxFlat.new()
			clear_style.bg_color = Color(0, 0, 0, 0)
			clear_style.set_border_width_all(0)
			button.add_theme_stylebox_override(state_name, clear_style)
		_add_label(String(enemy["name"]), Vector2(x + 12, 151), Vector2(card_width - 24, 24), 13, TEXT)
		_add_label("%d / %d HP" % [enemy["hp"], enemy["max_hp"]], Vector2(x + 14, 178), Vector2(card_width - 28, 18), 11, MUTED)
		_add_progress_bar(Vector2(x + 14, 199), Vector2(card_width - 28, 8), float(enemy["hp"]) / float(enemy["max_hp"]), RED)
		var intent_label := _add_label("INTENT  ·  " + intent_text, Vector2(x + 12, 321), Vector2(card_width - 24, 35), 11, GOLD)
		if int(enemy["hp"]) > 0:
			intent_label.tooltip_text = _describe_enemy_intent(enemy["intent"])
			intent_label.mouse_filter = Control.MOUSE_FILTER_PASS
		var enemy_status_parts: PackedStringArray = []
		for status in StatusEffectHandler.describe(enemy):
			enemy_status_parts.append(String(status["label"]))
		if int(enemy.get("hacked", 0)) > 0:
			enemy_status_parts.append("HACKED %d" % int(enemy["hacked"]))
		if int(enemy.get("marked", 0)) > 0:
			enemy_status_parts.append("MARKED %d" % int(enemy["marked"]))
		if int(enemy.get("burn", 0)) > 0:
			enemy_status_parts.append("BURN %d" % int(enemy["burn"]))
		var enemy_status := "   ".join(enemy_status_parts) if not enemy_status_parts.is_empty() else "—"
		if int(enemy["block"]) > 0:
			enemy_status += "   BLOCK %d" % enemy["block"]
		var enemy_status_label := _add_label(enemy_status, Vector2(x + 14, 374), Vector2(card_width - 28, 16), 10, CYAN if not enemy_status_parts.is_empty() else MUTED)
		if not enemy_status_parts.is_empty() or int(enemy["block"]) > 0:
			enemy_status_label.tooltip_text = _describe_enemy_status(enemy)
			enemy_status_label.mouse_filter = Control.MOUSE_FILTER_PASS

	_add_panel(Rect2(24, 435, 1232, COMBAT_ACTION_PANEL_BOTTOM - 435.0), PANEL, BORDER)
	var target_name := "None"
	if selected_target >= 0 and selected_target < enemies.size() and int(enemies[selected_target].get("hp", 0)) > 0:
		target_name = String(enemies[selected_target].get("name", "Enemy"))
	_add_label("TARGET · %s" % target_name, Vector2(40, COMBAT_TOP_ROW_Y + 1.0), Vector2(420, 22), 12, CYAN)
	_add_button("END TURN", Rect2(649, COMBAT_TOP_ROW_Y, 153, COMBAT_TOP_ROW_HEIGHT), Callable(self, "_perform_action").bind("end_turn"), GOLD)
	_add_button("HIDE LOG" if combat_feed_expanded else "SHOW LOG", Rect2(1087, COMBAT_TOP_ROW_Y, 145, COMBAT_TOP_ROW_HEIGHT), Callable(self, "_set_combat_feed_expanded").bind(not combat_feed_expanded), MUTED)
	_draw_action_buttons(_combat_action_area_width())
	if combat_feed_expanded:
		_add_panel(Rect2(819, 494, 420, 183), PANEL_ALT, BORDER)
		_add_label("COMBAT LOG", Vector2(835, 501), Vector2(380, 20), 12, GOLD)
		_add_label("\n".join(combat_log), Vector2(835, 525), Vector2(386, 143), 11, TEXT)
	elif not combat_log.is_empty():
		var latest_log := _add_label("RECENT · " + combat_log.back(), Vector2(835, COMBAT_TOP_ROW_Y + 5.0), Vector2(240, 32), 10, MUTED)
		latest_log.tooltip_text = combat_log.back()
		latest_log.mouse_filter = Control.MOUSE_FILTER_PASS


func _active_player_debuffs() -> Array[Dictionary]:
	var debuffs: Array[Dictionary] = []
	var damage_buff_turns := int(player.get("damage_buff_turns", 0))
	if damage_buff_turns > 0:
		debuffs.append({
			"label": "DAMAGE +%d%% · %dT" % [int(player.get("damage_buff", 0)), damage_buff_turns],
			"description": "Damage buff: your outgoing damage is increased by %d%% for %d more turn(s)." % [
				int(player.get("damage_buff", 0)),
				damage_buff_turns,
			],
			"kind": "buff",
		})
	var weak_turns := int(player.get("weak_turns", 0))
	if weak_turns > 0 and not StatusEffectHandler.has_status(player, "fractured"):
		debuffs.append({
			"label": "FRACTURED · %dT" % weak_turns,
			"description": "Fractured: your attacks deal 5%% less damage (minimum 1) for %d more turn(s)." % weak_turns,
			"kind": "mark",
		})
	var marked_turns := int(player.get("marked_turns", 0))
	if marked_turns > 0 and not StatusEffectHandler.has_status(player, "gospel_marked"):
		debuffs.append({
			"label": "MARKED · %dT" % marked_turns,
			"description": "Gospel Mark: you take 30%% more incoming damage and deal 25%% more attack damage for %d more turn(s)." % marked_turns,
			"kind": "mark",
		})
	var viral_percent := float(player.get("viral_percent", 0.0))
	if viral_percent > 0.0 and not StatusEffectHandler.has_status(player, "viral_bloom"):
		var damage := maxi(1, roundi(float(player.get("max_hp", 1)) * viral_percent))
		debuffs.append({
			"label": "VIRAL · %d%%" % roundi(viral_percent * 100.0),
			"description": "Viral Bloom: lose %d HP at the start of each turn, ignoring Block. It persists until removed." % damage,
			"kind": "damage",
		})
	var turn_end_damage := int(player.get("turn_end_damage", 0))
	if turn_end_damage > 0:
		debuffs.append({
			"label": "END COST · %d" % turn_end_damage,
			"description": "End-of-turn damage: lose %d HP at the end of your turn, ignoring Block." % turn_end_damage,
			"kind": "damage",
		})
	debuffs.append_array(StatusEffectHandler.describe(player))
	return debuffs


func _describe_enemy_status(enemy: Dictionary) -> String:
	var descriptions: PackedStringArray = []
	for status in StatusEffectHandler.describe(enemy):
		descriptions.append(String(status["description"]))
	var hacked := int(enemy.get("hacked", 0))
	if hacked > 0:
		descriptions.append("Hacked (%d): abilities with Hacked-target bonuses can gain their extra effects." % hacked)
	var marked := int(enemy.get("marked", 0))
	if marked > 0:
		descriptions.append("Marked (%d): attacks against this enemy deal 25%% more damage." % marked)
	var burn := int(enemy.get("burn", 0))
	if burn > 0:
		descriptions.append("Burn (%d): at the end of each player turn, this enemy loses %d HP; the effect then decreases by 1." % [burn, burn])
	var block := int(enemy.get("block", 0))
	if block > 0:
		descriptions.append("Block (%d): absorbs incoming damage before HP." % block)
	return "\n".join(descriptions)


func _draw_player_debuffs() -> void:
	var flow := HFlowContainer.new()
	flow.position = Vector2(40, 378)
	flow.size = Vector2(198, 29)
	flow.add_theme_constant_override("h_separation", 4)
	flow.add_theme_constant_override("v_separation", 1)
	add_child(flow)
	var debuffs := _active_player_debuffs()
	if debuffs.is_empty():
		var clear_label := Label.new()
		clear_label.text = "STATUS · CLEAR"
		clear_label.custom_minimum_size = Vector2(186, 18)
		clear_label.add_theme_font_size_override("font_size", 10)
		clear_label.add_theme_color_override("font_color", MUTED)
		flow.add_child(clear_label)
		return
	for debuff in debuffs:
		var label := Label.new()
		label.text = String(debuff["label"])
		label.custom_minimum_size = Vector2(92, 18)
		label.mouse_filter = Control.MOUSE_FILTER_PASS
		label.tooltip_text = String(debuff["description"])
		label.add_theme_font_size_override("font_size", 9)
		label.add_theme_color_override("font_color", GREEN if String(debuff.get("kind", "mark")) == "buff" else RED)
		flow.add_child(label)


func _draw_action_buttons(available_width: float = 762.0) -> void:
	var categories := ["Abilities", "Consumables", "Hacks", "Overdrive / Herculean"]
	if not pending_battle_action.is_empty():
		categories = [battle_menu]
	var category_width := available_width / float(categories.size())
	for index in range(categories.size()):
		var x := 40.0 + float(index) * category_width
		var category: String = categories[index]
		_add_button(category, Rect2(x, COMBAT_CATEGORY_Y, category_width - 8.0, COMBAT_CATEGORY_HEIGHT), Callable(self, "_set_battle_menu").bind(category), GOLD if category == battle_menu else CYAN)

	var actions: Array[Dictionary] = _actions_for_battle_menu()
	if actions.is_empty():
		_add_label("No %s available." % battle_menu.to_lower(), Vector2(43, COMBAT_ACTIONS_Y + 27.0), Vector2(available_width - 12.0, 30), 13, MUTED)
		return

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(40, COMBAT_ACTIONS_Y)
	scroll.size = Vector2(available_width, COMBAT_ACTIONS_HEIGHT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 3 if available_width <= 800.0 else 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	grid.custom_minimum_size = Vector2(available_width - 8.0, 0)
	scroll.add_child(grid)
	var button_width := (available_width - 8.0 - float(grid.columns - 1) * 8.0) / float(grid.columns)
	for action in actions:
		var button := Button.new()
		button.text = String(action["title"])
		button.custom_minimum_size = Vector2(button_width, 43)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.disabled = not bool(action["enabled"])
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 12)
		button.add_theme_color_override("font_color", TEXT)
		button.tooltip_text = String(action.get("description", ""))
		button.pressed.connect(Callable(self, "_perform_action").bind(String(action["key"])))
		grid.add_child(button)


func _set_combat_feed_expanded(expanded: bool) -> void:
	combat_feed_expanded = expanded
	_refresh_ui()


func _combat_action_area_width() -> float:
	return 762.0 if combat_feed_expanded else 1172.0


func _combat_menu_rows_are_separated() -> bool:
	return (
		COMBAT_CATEGORY_Y >= COMBAT_TOP_ROW_Y + COMBAT_TOP_ROW_HEIGHT
		and COMBAT_ACTIONS_Y >= COMBAT_CATEGORY_Y + COMBAT_CATEGORY_HEIGHT
		and COMBAT_ACTIONS_Y + COMBAT_ACTIONS_HEIGHT <= COMBAT_ACTION_PANEL_BOTTOM
	)


func _set_battle_menu(category: String) -> void:
	battle_menu = category
	_refresh_ui()


func _actions_for_battle_menu() -> Array[Dictionary]:
	var actions: Array[Dictionary] = []
	if battle_menu == "Choose Effect":
		actions.append({"key": "choose_scrap_damage", "title": "Deal 8 damage", "description": "Deal damage to the selected enemy.", "enabled": true})
		actions.append({"key": "choose_scrap_block", "title": "Gain 8 Block", "description": "Gain Block instead of dealing damage.", "enabled": true})
		actions.append({"key": "cancel_battle_choice", "title": "Cancel item", "enabled": true})
		return actions
	if battle_menu == "Choose Hack":
		actions.append({"key": "choose_hacked_block", "title": "Gain 5 Block", "description": "Consume Hacked on the selected enemy for Block.", "enabled": true})
		actions.append({
			"key": "choose_hacked_cooldown",
			"title": "Reduce a cooldown",
			"description": "Consume Hacked on the selected enemy to reduce a regular ability cooldown.",
			"enabled": not _eligible_cooldown_keys("regular").is_empty(),
		})
		actions.append({"key": "cancel_battle_choice", "title": "Cancel ability", "enabled": true})
		return actions
	if battle_menu == "Choose Target":
		for index in _living_enemy_indices_except(selected_target):
			actions.append({
				"key": "choose_secondary_target:%d" % index,
				"title": String(enemies[index].get("name", "Enemy")),
				"description": "Apply the secondary Hacked mark to this enemy.",
				"enabled": true,
			})
		actions.append({"key": "cancel_battle_choice", "title": "Cancel ability", "enabled": true})
		return actions
	if battle_menu == "Choose Item":
		for index in _damage_consumable_indices():
			var item: Dictionary = consumable_inventory[index]
			actions.append({
				"key": "choose_item:%d" % index,
				"title": String(item.get("name", "Damage consumable")),
				"description": _consumable_tooltip(item) + "\nSelect this item for the pending augment ability.",
				"enabled": true,
			})
		if _pending_item_choice_is_optional():
			actions.append({"key": "skip_item", "title": "Skip consumable", "description": "Use the ability without consuming an item.", "enabled": true})
		actions.append({"key": "cancel_battle_choice", "title": "Cancel ability", "enabled": true})
		return actions
	if battle_menu == "Choose Ability":
		var pending_ability := _pending_ability()
		var category := "regular"
		if pending_battle_choice == "hacked_cooldown":
			category = "regular"
		for effect in pending_ability.get("effects", []):
			if String(effect.get("type", "")) == "reduce_selected_cooldown":
				category = String(effect.get("category", "regular"))
				break
		for key in _eligible_cooldown_keys(category):
			var ability_name := _cooldown_ability_name(key)
			actions.append({
				"key": "choose_cooldown:%s" % key,
				"title": ability_name,
				"description": "Select this ability's cooldown to reduce.",
				"enabled": true,
			})
		actions.append({"key": "cancel_battle_choice", "title": "Cancel ability", "enabled": true})
		return actions
	if battle_menu == "Consumables":
		for index in range(consumable_inventory.size()):
			var item: Dictionary = consumable_inventory[index]
			actions.append({
				"key": "item:%d" % index,
				"title": "%s  ·  FREE" % item["name"],
				"description": _consumable_tooltip(item),
				"enabled": not item_used_this_turn,
			})
		if consumable_inventory.is_empty():
			actions.append({"key": "", "title": "No consumables", "enabled": false})
		return actions
	if battle_menu == "Abilities":
		for action_key in ["punch", "block"]:
			var base_action: Dictionary = FloorData.base_actions()[action_key]
			actions.append({
				"key": action_key,
				"title": "%s  ·  %d F" % [base_action["name"], base_action["cost"]],
				"description": _describe_action_container(base_action),
				"enabled": int(player["focus"]) >= int(base_action["cost"]),
			})

	for slot in SLOT_NAMES:
		var augment: Dictionary = loadout.get(slot, {})
		if augment.is_empty():
			continue
		var abilities: Array = augment.get("abilities", [])
		var available_indices := _augment_ability_indices(augment)
		for index in range(abilities.size()):
			if not available_indices.has(index):
				continue
			var ability: Dictionary = abilities[index]
			var category := _ability_menu_category(ability)
			if category != battle_menu:
				continue
			if EXTRA_SLOT_NAMES.has(slot) and not bool(ability.get("overdrive", false)):
				continue
			var key := "augment:%s:%d" % [slot, index]
			var cooldown := int(cooldowns.get("%s:%d" % [slot, index], 0))
			var cost := int(ability["cost"])
			if category == "Hacks":
				cost = maxi(0, cost - EchoHandler.hack_cost_reduction(self, true))
			var affordable := int(player["focus"]) >= cost
			var title := "%s  ·  %d F / CD%d" % [ability["name"], cost, ability["cooldown"]]
			if cooldown > 0:
				title += "  (%d)" % cooldown
			actions.append({
				"key": key,
				"title": title,
				"description": _describe_ability(ability),
				"enabled": affordable and cooldown == 0 and _ability_requirement_met(ability),
			})
	if battle_menu == "Hacks":
		var hack: Dictionary = FloorData.base_actions()["hack"]
		var hack_cost := maxi(0, int(hack["cost"]) - EchoHandler.hack_cost_reduction(self, true))
		actions.push_front({
			"key": "hack",
			"title": "%s  ·  %d F" % [hack["name"], hack_cost],
			"description": _describe_action_container(hack),
			"enabled": int(player["focus"]) >= hack_cost,
		})
	return actions


func _pending_item_choice_is_optional() -> bool:
	var ability := _pending_ability()
	for effect in ability.get("effects", []):
		if String(effect.get("type", "")) == "consume_damage_consumable" and bool(effect.get("optional", false)):
			return true
	return false


func _is_scrap_charge_action(action_key: String) -> bool:
	var item_index := int(action_key.get_slice(":", 1))
	if item_index < 0 or item_index >= consumable_inventory.size():
		return false
	for effect in consumable_inventory[item_index].get("effects", []):
		if effect is Dictionary and String(effect.get("type", "")) == "scrap_charge_choice":
			return true
	return false


func _pending_ability() -> Dictionary:
	var parts := pending_battle_action.split(":")
	if parts.size() != 3:
		return {}
	var augment: Dictionary = loadout.get(String(parts[1]), {})
	var index := int(parts[2])
	if index < 0 or index >= augment.get("abilities", []).size():
		return {}
	return augment["abilities"][index]


func _cooldown_ability_name(key: String) -> String:
	var parts := key.split(":")
	if parts.size() != 2:
		return key
	var augment: Dictionary = loadout.get(String(parts[0]), {})
	var index := int(parts[1])
	if index < 0 or index >= augment.get("abilities", []).size():
		return key
	return String(augment["abilities"][index].get("name", key))


func _describe_ability(ability: Dictionary) -> String:
	var lines := ["Focus cost: %d · Cooldown: %d turns" % [int(ability.get("cost", 0)), int(ability.get("cooldown", 0))]]
	if bool(ability.get("requires_hacked", false)):
		lines.append("Requires the selected enemy to be Hacked.")
	if bool(ability.get("herculean", false)):
		lines.append("Herculean: requires Max HP increased by %d%% (currently +%d%%)." % [
			int(ability.get("requires_max_hp_percent", 0)),
			_max_hp_increase_percent(),
		])
	if bool(ability.get("overdrive", false)):
		lines.append("Overdrive: %d%% softcap required (%d%% equipped)." % [60, _equipped_softcap()])
		lines.append("+%d%% Overdrive damage · %d%% misfire chance." % [
			_overdrive_damage_bonus_percent(),
			_overdrive_misfire_chance(),
		])
	if ability.has("description"):
		lines.append(String(ability["description"]))
	var effect_text := _describe_effects(ability.get("effects", []))
	if not effect_text.is_empty():
		lines.append(effect_text)
	return "\n".join(lines)


func _augment_ability_indices(augment: Dictionary) -> Array[int]:
	var abilities: Array = augment.get("abilities", [])
	var indices: Array[int] = []
	if not rarity_ability_count_prototype:
		for index in range(abilities.size()):
			indices.append(index)
		return indices

	var rarity := String(augment.get("rarity", ""))
	if not RARITY_ABILITY_COUNT_CAPS.has(rarity):
		for index in range(abilities.size()):
			indices.append(index)
		return indices

	var special_indices: Array[int] = []
	var regular_indices: Array[int] = []
	for index in range(abilities.size()):
		var ability: Dictionary = abilities[index]
		if bool(ability.get("herculean", false)) or bool(ability.get("overdrive", false)):
			special_indices.append(index)
		else:
			regular_indices.append(index)
	for index in range(mini(int(RARITY_ABILITY_COUNT_CAPS[rarity]), regular_indices.size())):
		indices.append(regular_indices[index])
	indices.append_array(special_indices)
	indices.sort()
	return indices


func _augment_ability_is_available(augment: Dictionary, ability_index: int) -> bool:
	return _augment_ability_indices(augment).has(ability_index)


func _describe_action_container(action: Dictionary) -> String:
	var lines: PackedStringArray = []
	if action.has("description"):
		lines.append(String(action["description"]))
	var effect_text := _describe_effects(action.get("effects", []))
	if not effect_text.is_empty():
		lines.append(effect_text)
	return "\n".join(lines)


func _describe_effects(effects: Array) -> String:
	var descriptions: PackedStringArray = []
	for effect in effects:
		if not effect is Dictionary:
			continue
		var kind := String(effect.get("type", ""))
		var amount := int(effect.get("amount", 0))
		var condition: Dictionary = effect.get("condition", {})
		var conditional_suffix := " " + _describe_effect_condition(condition) if not condition.is_empty() else ""
		match kind:
			"damage":
				var target_text := "all living enemies" if String(effect.get("target", "selected")) == "all" else "the selected enemy"
				var line := "Deal %d damage to %s." % [amount, target_text]
				if bool(effect.get("split_total", false)):
					line = "Deal %d total damage, split among all living enemies." % amount
				if bool(effect.get("repeat_per_hacked_enemy_before", false)):
					line += " Repeat the damage once per enemy Hacked before the action, up to %d repeats." % int(effect.get("max_repeats", 3))
				if int(effect.get("bonus_if_target_was_hacked", 0)) > 0:
					line += " Gain +%d damage if the target was already Hacked." % int(effect["bonus_if_target_was_hacked"])
				if int(effect.get("bonus_if_target_hp_below", 0)) > 0:
					line += " Gain +%d damage against targets below %d%% HP." % [int(effect["bonus_if_target_hp_below"]), int(effect.get("threshold", 50))]
				if int(effect.get("bonus_if_actor_hp_below", 0)) > 0:
					line += " Gain +%d damage while below %d%% HP." % [int(effect["bonus_if_actor_hp_below"]), int(effect.get("threshold", 50))]
				if int(effect.get("bonus_if_prior_attack", 0)) > 0:
					line += " Gain +%d damage if you attacked earlier this turn." % int(effect["bonus_if_prior_attack"])
				var damage_type := String(effect.get("damage_type", ""))
				if not damage_type.is_empty():
					line += " Damage type: %s." % damage_type.capitalize()
				var pierce := int(effect.get("block_pierce_percent", 0))
				if pierce > 0:
					line += " Ignores %d%% of target Block." % pierce
				var status_bonus: Dictionary = effect.get("bonus_if_target_status", {})
				if not status_bonus.is_empty():
					line += " Deal %d bonus damage to targets with %s." % [
						int(status_bonus.get("amount", 0)),
						StatusEffectHandler.label(String(status_bonus.get("status", "a status"))),
					]
				var multiplier: Dictionary = effect.get("multiplier_if", {})
				if not multiplier.is_empty():
					line += " %d× damage when %s." % [
						int(multiplier.get("multiplier", 1)),
						_describe_effect_condition(multiplier.get("condition", {})).trim_suffix("."),
					]
				descriptions.append(line + conditional_suffix)
			"block":
				var total := amount
				var block_line := "Gain %d Block." % total
				var high_hp_bonus := int(effect.get("bonus_if_high_hp", 0))
				if high_hp_bonus > 0:
					block_line += " Gain %d bonus Block at 75%% HP or higher." % high_hp_bonus
				var hacked_bonus := int(effect.get("bonus_if_hacked", 0))
				if hacked_bonus > 0:
					block_line += " Gain %d bonus Block if any enemy is Hacked." % hacked_bonus
				var stored_bonus := int(effect.get("bonus_if_already_blocked", 0))
				if stored_bonus > 0:
					block_line += " Gain %d bonus Block if you already have Block." % stored_bonus
				var chrome_bonus := int(effect.get("block_per_chrome_augment", 0))
				if chrome_bonus > 0:
					block_line += " Gain %d Block per equipped Chrome augment." % chrome_bonus
				var overdrive_bonus := int(effect.get("bonus_if_overdrive_used", 0))
				if overdrive_bonus > 0:
					block_line += " Gain %d bonus Block if you used Overdrive this turn." % overdrive_bonus
				var combat_overdrive_bonus := int(effect.get("bonus_if_overdrive_used_combat", 0))
				if combat_overdrive_bonus > 0:
					block_line += " Gain %d bonus Block if you used Overdrive earlier this combat." % combat_overdrive_bonus
				descriptions.append(block_line + conditional_suffix)
			"block_to_damage":
				descriptions.append("Convert up to %d of your Block into damage against the selected enemy.%s" % [amount, conditional_suffix])
			"block_from_missing_hp_percent":
				descriptions.append("Gain Block equal to %d%% of your missing HP, up to %d.%s" % [amount, int(effect.get("max_amount", 999)), conditional_suffix])
			"self_damage_percent_current":
				descriptions.append("Pay %d%% of your current HP, without dropping below 1 HP.%s" % [amount, conditional_suffix])
			"damage_if_target_was_hacked":
				descriptions.append("Deal %d damage to each Hacked target.%s" % [amount, conditional_suffix])
			"repeat_damage_to_hacked":
				descriptions.append("Deal %d damage %d times to the selected enemy if it is Hacked.%s" % [amount, int(effect.get("count", 1)), conditional_suffix])
			"damage_from_block_gained":
				descriptions.append("Deal %d%% of the Block gained earlier this turn, before this action, as damage (up to %d).%s" % [int(effect.get("percent", 100)), int(effect.get("max_amount", 999)), conditional_suffix])
			"block_per_kill":
				descriptions.append("Gain %d Block per enemy defeated by this action, up to %d.%s" % [amount, int(effect.get("max_amount", 999)), conditional_suffix])
			"store_block_retaliation":
				descriptions.append("Store %d%% of Block gained earlier this turn as retaliation damage, up to %d.%s" % [int(effect.get("percent", 0)), int(effect.get("max_amount", 999)), conditional_suffix])
			"next_attack_damage_bonus_percent":
				descriptions.append("Your next damaging attack deals +%d%% damage.%s" % [amount, conditional_suffix])
			"next_attack_damage_flat":
				descriptions.append("Your next damaging attack deals +%d damage.%s" % [amount, conditional_suffix])
			"next_block_bonus_percent":
				descriptions.append("Block from your next defensive ability is increased by %d%%, rounded down, for %d turns. Passive and consumable Block is unaffected.%s" % [amount, int(effect.get("duration", 2)), conditional_suffix])
			"next_hack_damage_bonus_percent":
				descriptions.append("Your next Hack that deals damage gains +%d%% damage for %d turn(s).%s" % [amount, int(effect.get("duration", 1)), conditional_suffix])
			"next_hack_damage_from_block":
				descriptions.append("Your next damaging Hack gains damage equal to %d%% of your current Block, up to %d, for %d turn(s).%s" % [int(effect.get("percent", 0)), int(effect.get("max_amount", 10)), int(effect.get("duration", 1)), conditional_suffix])
			"focus_if_next_hack_hits":
				descriptions.append("If your next Hack affects at least %d enemies within %d turn(s), gain %d Focus." % [int(effect.get("min_targets", 1)), int(effect.get("duration", 1)), amount])
			"reduce_next_attack_damage":
				descriptions.append("Reduce the target's next attack damage by %d%%.%s" % [amount, conditional_suffix])
			"stun_or_boss_reduction":
				descriptions.append("If the selected enemy is Hacked, Stun its next attack; bosses instead deal %d%% less damage on their next attack.%s" % [int(effect.get("boss_reduction", 25)), conditional_suffix])
			"arm_attack_redirect":
				var fallback_block := int(effect.get("fallback_block", 0))
				var fallback_text := " If no valid target remains, gain %d additional Block instead." % fallback_block if fallback_block > 0 else ""
				descriptions.append("Redirect the next single-target enemy attack to the selected enemy; all-target attacks are unaffected.%s%s" % [fallback_text, conditional_suffix])
			"arm_hacked_consumable_bonus":
				descriptions.append("Your next damage consumable deals +%d damage to the selected Hacked enemy.%s" % [amount, conditional_suffix])
			"arm_consumable_modifier":
				var modifier := String(effect.get("modifier", "bonus_damage")).replace("_", " ")
				var item_text := "next eligible damage consumable"
				if bool(effect.get("choose_item", false)):
					item_text = "chosen single-target damage consumable"
				descriptions.append("Arm the %s with %s +%d.%s" % [item_text, modifier, amount, conditional_suffix])
			"consume_damage_consumable":
				var item_bonus := int(effect.get("bonus_damage", 0))
				var item_bonus_text := " and add %d damage to the selected enemy" % item_bonus if item_bonus > 0 else ""
				descriptions.append("Optionally consume one chosen single-target damage consumable%s.%s" % [item_bonus_text, conditional_suffix])
			"consume_hacked_choice":
				descriptions.append("Consume Hacked on the selected enemy to gain %d Block or reduce a regular ability cooldown by %d." % [int(effect.get("block", 5)), int(effect.get("cooldown_reduction", 1))])
			"create_scrap_charge":
				descriptions.append("Create one Scrap Charge if you are not already holding one and have inventory capacity.%s" % conditional_suffix)
			"scrap_charge_choice":
				descriptions.append("Choose to deal %d damage to one enemy or gain %d Block.%s" % [int(effect.get("damage", 8)), int(effect.get("block", 8)), conditional_suffix])
			"reduce_selected_cooldown":
				descriptions.append("Choose an eligible ability cooldown to reduce by %d turn(s).%s" % [amount, conditional_suffix])
			"reduce_regular_cooldowns":
				descriptions.append("Reduce up to %d regular ability cooldown(s) by %d turn(s).%s" % [int(effect.get("count", 999)), amount, conditional_suffix])
			"reset_regular_cooldowns":
				descriptions.append("Reset up to %d regular ability cooldown(s).%s" % [int(effect.get("count", 999)), conditional_suffix])
			"reduce_next_overdrive_cooldown":
				descriptions.append("Reduce your next Overdrive cooldown by %d turn(s).%s" % [amount, conditional_suffix])
			"empower_next_overdrive":
				descriptions.append("Your next Overdrive deals +%d%% damage.%s" % [amount, conditional_suffix])
			"deploy_combat_drone":
				descriptions.append("Deploy a %s drone with %d HP for %d turns; it deals %d damage each turn." % [String(effect.get("drone_type", "gun")).capitalize(), int(effect.get("hp", 12)), int(effect.get("duration", 3)), int(effect.get("damage", 0))])
			"deploy_drones_to_capacity":
				descriptions.append("Deploy drones up to the two-drone capacity; each deals %d damage immediately and on later turns." % int(effect.get("damage", 0)))
			"command_drones":
				descriptions.append("Command every non-Shield Drone to deal %d%% of its attack damage.%s" % [int(effect.get("damage_percent", 50)), conditional_suffix])
			"repair_drone":
				descriptions.append("Restore up to %d HP to one active drone.%s" % [int(effect.get("heal", 5)), conditional_suffix])
			"repair_and_empower_drone":
				descriptions.append("Restore up to %d HP to one drone and empower its next automatic attack by %d damage.%s" % [int(effect.get("heal", 5)), int(effect.get("damage_bonus", 0)), conditional_suffix])
			"support_drones":
				descriptions.append("For %d turns, active drones gain +%d damage and grant %d Block per turn.%s" % [int(effect.get("duration", 1)), int(effect.get("damage_bonus", 0)), int(effect.get("block", 0)), conditional_suffix])
			"fuse_drones":
				descriptions.append("Fuse two active drones into one %d-damage Fusion Drone; if fewer than two are active, deploy one when a slot is open.%s" % [int(effect.get("damage", 10)), conditional_suffix])
			"skyfall_drones":
				descriptions.append("Each active drone deals damage equal to its current HP to all enemies, capped at %d per enemy, then is removed.%s" % [int(effect.get("damage_cap", 24)), conditional_suffix])
			"hack_attackers_this_turn":
				descriptions.append("After they attack, apply Hacked for %d turn(s) to enemies that attacked you this turn.%s" % [int(effect.get("duration", 1)), conditional_suffix])
			"grant_common_consumable":
				descriptions.append("Gain one random Common consumable if inventory capacity allows.%s" % conditional_suffix)
			"flat_damage_bonus":
				var flat_bonus := int(effect.get("amount", 0))
				if int(effect.get("amount_per_attack", 0)) > 0:
					flat_bonus = int(effect.get("amount_per_attack", 0))
					descriptions.append("Deal +%d damage per earlier attack this turn, up to +%d.%s" % [flat_bonus, int(effect.get("max_amount", 999)), conditional_suffix])
				else:
					descriptions.append("Deal +%d damage.%s" % [flat_bonus, conditional_suffix])
			"flat_block_bonus":
				descriptions.append("Gain +%d Block.%s" % [amount, conditional_suffix])
			"crit_chance_percent":
				descriptions.append("Gain +%d%% critical-hit chance.%s" % [amount, conditional_suffix])
			"consumable_damage_bonus_percent":
				descriptions.append("Damage consumables deal +%d%% direct damage, rounded down.%s" % [amount, conditional_suffix])
			"repeat_consumable_damage":
				descriptions.append("The first direct damage instance of a damage consumable repeats for %d%% damage.%s" % [int(effect.get("percent", 0)), conditional_suffix])
			"heal":
				var mode := String(effect.get("mode", "flat"))
				var heal_text := "%d HP" % amount
				if mode == "max_hp_percent":
					heal_text = "%d%% of Max HP" % amount
				elif mode == "missing_hp_percent":
					heal_text = "%d%% of missing HP" % amount
				descriptions.append("Heal %s.%s" % [heal_text, conditional_suffix])
			"heal_target":
				descriptions.append("Restore up to %d HP to a living target; cannot revive defeated enemies.%s" % [amount, conditional_suffix])
			"apply_status":
				var operation := String(effect.get("operation", "apply"))
				if operation == "remove_random_debuff":
					descriptions.append("Remove one random debuff.")
				elif operation == "remove_all_debuffs":
					descriptions.append("Remove all debuffs.")
				elif operation == "random_debuff":
					descriptions.append("Apply a random debuff.")
				elif effect.has("status"):
					var status_text := "Apply %s" % StatusEffectHandler.label(String(effect["status"]))
					var stacks := int(effect.get("stacks", 1))
					if stacks > 1:
						status_text += " (%d stacks)" % stacks
					status_text += " for %d turn(s)." % int(effect.get("duration", 0))
					var target_mode := String(effect.get("target", "selected"))
					if target_mode == "all":
						status_text += " Targets all living enemies."
					elif target_mode == "random_enemy":
						status_text += " Targets a random living enemy."
					elif target_mode == "selected_other":
						status_text += " Choose a different living enemy from the selected target."
					elif target_mode == "above_hp_percent":
						status_text += " Targets all living enemies above %d%% HP." % int(effect.get("threshold", 75))
					elif target_mode == "player" or target_mode == "self":
						status_text += " Targets you."
					if bool(effect.get("chrome_only", false)):
						status_text += " Only affects Chrome enemies."
					var resist_chance := int(effect.get("resist_chance", 0))
					if resist_chance > 0:
						status_text += " Each target has a %d%% chance to resist." % resist_chance
					descriptions.append(status_text + conditional_suffix)
			"self_damage":
				descriptions.append("Pay %d HP without dropping below 1 HP.%s" % [amount, conditional_suffix])
			"focus":
				var duration := int(effect.get("duration", 0))
				var focus_line := "Gain %d Focus%s." % [amount, " next turn" if String(effect.get("timing", "immediate")) == "next_turn" else ""]
				if duration > 1 and String(effect.get("timing", "immediate")) == "immediate":
					focus_line = "Gain %d Focus now and next turn." % amount
				descriptions.append(focus_line + conditional_suffix)
			"damage_buff":
				descriptions.append("Gain +%d%% damage for %d turn(s).%s" % [amount, int(effect.get("duration", 1)), conditional_suffix])
			"damage_bonus_percent":
				descriptions.append("Deal +%d%% damage.%s" % [amount, conditional_suffix])
			"corruption":
				descriptions.append("Gain %d Corruption.%s" % [amount, conditional_suffix])
			"turn_end_damage":
				descriptions.append("Take %d damage at end of turn, ignoring Block.%s" % [amount, conditional_suffix])
			"reduce_all_cooldowns":
				descriptions.append("Reduce all active ability cooldowns by %d turn(s).%s" % [amount, conditional_suffix])
			"reset_all_cooldowns":
				descriptions.append("Reset all active ability cooldowns.%s" % conditional_suffix)
			"deploy_drone":
				descriptions.append("Deploy an allied drone that deals %d damage at the end of each turn for %d turns.%s" % [int(effect.get("damage", 8)), int(effect.get("duration", 3)), conditional_suffix])
			"refresh_used_consumables":
				descriptions.append("Return consumables used this combat to your inventory; can only be done once per combat.%s" % conditional_suffix)
			"nanites":
				descriptions.append("Gain %d Nanites.%s" % [amount, conditional_suffix])
			"heal_max_hp_percent":
				descriptions.append("Heal %d%% of Max HP.%s" % [amount, conditional_suffix])
			"heal_missing_hp_percent":
				descriptions.append("Heal %d%% of missing HP.%s" % [amount, conditional_suffix])
			"max_hp":
				descriptions.append("Increase Max HP by %d.%s" % [amount, conditional_suffix])
			"temporary_hp_percent":
				descriptions.append("Convert %d%% of overhealing into temporary HP.%s" % [amount, conditional_suffix])
			"damage_all":
				descriptions.append("Deal %d damage to all living enemies.%s" % [amount, conditional_suffix])
			"hack_enemy":
				descriptions.append("Apply Hacked to the triggering enemy for %d turn(s).%s" % [int(effect.get("duration", 1)), conditional_suffix])
			"cost_reduction":
				descriptions.append("Reduce the triggering Hack's Focus cost by %d.%s" % [amount, conditional_suffix])
			"duration":
				descriptions.append("Increase the triggering status duration by %d turn(s).%s" % [amount, conditional_suffix])
			"repeat_overdrive":
				descriptions.append("Repeat the triggering Overdrive %d time(s).%s" % [amount, conditional_suffix])
			"damage_or_heal":
				descriptions.append("On the configured trigger, deal %d bonus damage or heal %d HP." % [int(effect.get("damage", 0)), int(effect.get("heal", 0))])
			_:
				push_warning("No effect description is registered for effect type '%s'." % kind)
				descriptions.append("Effect '%s' (full details unavailable)." % kind)
	return "\n".join(descriptions)


func _describe_effect_condition(condition: Dictionary) -> String:
	var parts: PackedStringArray = []
	if condition.has("actor_hp_below"):
		parts.append("you are below %d%% HP" % int(condition["actor_hp_below"]))
	if condition.has("actor_hp_at_least"):
		parts.append("you are at or above %d%% HP" % int(condition["actor_hp_at_least"]))
	if condition.has("target_hp_below"):
		parts.append("the target is below %d%% HP%s" % [
			int(condition["target_hp_below"]),
			" before the action" if bool(condition.get("before_action", false)) else "",
		])
	if condition.has("target_status"):
		parts.append("the target has %s" % StatusEffectHandler.label(String(condition["target_status"])))
	if condition.has("target_status_absent"):
		parts.append("the target does not have %s" % StatusEffectHandler.label(String(condition["target_status_absent"])))
	if condition.has("enemy_count_equals"):
		parts.append("exactly %d enemies are alive" % int(condition["enemy_count_equals"]))
	if condition.has("enemy_count_at_least"):
		parts.append("at least %d enemies are alive" % int(condition["enemy_count_at_least"]))
	if condition.has("target_chrome"):
		parts.append("the target is Chrome")
	if parts.is_empty():
		return ""
	return "Only when " + " and ".join(parts) + "."


func _consumable_tooltip(item: Dictionary) -> String:
	var lines: PackedStringArray = [
		"%s · %s" % [String(item.get("name", "Consumable")), String(item.get("rarity", "Common"))],
		String(item.get("description", "No description.")),
		"Usable once per turn at no Focus cost.",
	]
	var effect_text := _describe_effects(item.get("effects", []))
	if not effect_text.is_empty():
		lines.append(effect_text)
	return "\n".join(lines)


func _passive_tooltip(passive: Dictionary) -> String:
	var trigger := String(passive.get("trigger", "unknown")).replace("_", " ")
	var lines: PackedStringArray = ["Trigger: %s." % trigger.capitalize()]
	var effect_text := _describe_effects(passive.get("effects", []))
	if not effect_text.is_empty():
		lines.append(effect_text)
	return "\n".join(lines)


func _echo_tooltip(echo: Dictionary) -> String:
	var lines: PackedStringArray = [
		"%s · %s" % [String(echo.get("name", "Echo")), String(echo.get("rarity", "Common"))],
		String(echo.get("description", "No description.")),
		"Trigger: %s." % String(echo.get("trigger", "unknown")).replace("_", " "),
	]
	var effect_text := _describe_effects(echo.get("effects", []))
	if not effect_text.is_empty():
		lines.append("Effect data: " + effect_text)
	return "\n".join(lines)


func _describe_enemy_intent(intent: Dictionary) -> String:
	var label := String(intent.get("label", "Unknown action"))
	match String(intent.get("kind", "attack")):
		"attack", "multi", "steal":
			var hits := int(intent.get("hits", 1))
			var damage := int(intent.get("damage", 0))
			var text := "%s: %d damage" % [label, damage]
			if hits > 1:
				text += " per hit × %d hits (%d total before Block)." % [hits, damage * hits]
			else:
				text += " before Block."
			if String(intent.get("kind", "")) == "steal":
				text += " Steals up to %d Block and adds it to the attack." % int(intent.get("steal", 0))
			return text
		"aoe":
			return "%s: deal %d damage to you." % [label, int(intent.get("damage", 0))]
		"block":
			return "%s: gain %d Block." % [label, int(intent.get("power", 0))]
		"heal":
			return "%s: restore up to %d HP to a living ally. Defeated allies cannot be revived by healing." % [label, int(intent.get("power", 0))]
		"mark":
			return "%s: %s and apply Gospel Mark." % [label, "%d damage" % int(intent.get("damage", 0)) if int(intent.get("damage", 0)) > 0 else "no direct damage"]
		"weaken":
			return "%s: deal %d damage and weaken your attacks." % [label, int(intent.get("damage", 0))]
		"summon":
			return "%s: summon an ally." % label
		"absorb":
			return "%s: absorb living Mycelial Nodes to recover HP and grow stronger." % label
		_:
			return "%s." % label


func _ability_menu_category(ability: Dictionary) -> String:
	var category := String(ability.get("menu_category", ""))
	if category in ["Overdrive / Herculean", "Hacks"]:
		return category
	var ability_name := String(ability.get("name", "")).to_lower()
	if bool(ability.get("overdrive", false)) or bool(ability.get("herculean", false)) or ability_name.begins_with("overdrive") or ability_name.begins_with("herculean"):
		return "Overdrive / Herculean"
	for effect in ability.get("effects", []):
		if String(effect.get("status", "")) == "hacked":
			return "Hacks"
	return "Abilities"


func _draw_reward_ui() -> void:
	var title := String(current_node.get("title", "Floor 1 Encounter"))
	_add_panel(Rect2(42, 137, 1196, 510), PANEL, BORDER)
	var heading := "BOSS DEFEATED" if state == "boss_reward" else "ENCOUNTER CLEARED"
	_add_label(heading, Vector2(77, 165), Vector2(480, 36), 25, GREEN)
	_add_label("%s  ·  reward container" % title, Vector2(79, 207), Vector2(660, 24), 15, TEXT)
	_add_label("NANITES  +%d" % int(reward_container.get("nanites", 0)), Vector2(855, 204), Vector2(310, 28), 18, GOLD)
	_add_label("NANITE VIAL  ·  choose 1 augment", Vector2(79, 245), Vector2(520, 22), 13, CYAN)
	var choices: Array = reward_container.get("nanite_vial", {}).get("choices", [])
	for index in range(choices.size()):
		var x := 77.0 + float(index) * 383.0
		var augment: Dictionary = choices[index]
		var selected := selected_reward_augment == index
		var rect := Rect2(x, 273, 355, 255)
		_add_panel(rect, PANEL_ALT, GOLD if selected else BORDER)
		var subtitle := "%s  ·  %s  ·  %s" % [augment["slot"], augment["rarity"], augment.get("brand", augment.get("archetype", "Augment"))]
		_add_label(String(augment["name"]), Vector2(x + 16, 290), Vector2(323, 45), 17, TEXT)
		_add_label(subtitle, Vector2(x + 16, 339), Vector2(323, 25), 11, GOLD)
		_add_label(String(augment.get("extra", "Equips to the " + String(augment["slot"]) + " slot.")), Vector2(x + 16, 371), Vector2(323, 68), 11, MUTED)
		var abilities: Array = augment.get("abilities", [])
		var available_indices := _augment_ability_indices(augment)
		var ability_summary := ""
		var shown_ability_count := 0
		for ability_index in available_indices:
			if shown_ability_count >= 2:
				break
			ability_summary += "%s%s" % ["\n" if not ability_summary.is_empty() else "", abilities[ability_index]["name"]]
			shown_ability_count += 1
		var ability_label := _add_label(ability_summary, Vector2(x + 16, 440), Vector2(323, 38), 11, CYAN)
		ability_label.tooltip_text = _augment_tooltip(augment)
		ability_label.mouse_filter = Control.MOUSE_FILTER_PASS
		var choice_button := _add_button("SELECTED" if selected else "SELECT AUGMENT", Rect2(x + 16, 485, 323, 34), Callable(self, "_select_reward_augment").bind(index), GOLD if selected else CYAN)
		choice_button.tooltip_text = _augment_tooltip(augment)
	var consumable: Dictionary = reward_container.get("consumable", {})
	var consumable_text := "CONSUMABLE DROP  ·  %s" % consumable.get("name", "None this time")
	_add_label(consumable_text, Vector2(79, 541), Vector2(650, 22), 12, CYAN if not consumable.is_empty() else MUTED)
	if not consumable.is_empty():
		var consumable_description := _add_label(String(consumable.get("description", "")), Vector2(79, 559), Vector2(650, 18), 10, MUTED)
		consumable_description.tooltip_text = _consumable_tooltip(consumable)
		consumable_description.mouse_filter = Control.MOUSE_FILTER_PASS
	var echoes: Array = reward_container.get("echoes", [])
	var echo_text := "ECHO DROP  ·  " + ", ".join(_echo_names(echoes)) if not echoes.is_empty() else "ECHO DROP  ·  None this time"
	var echo_label := _add_label(echo_text, Vector2(79, 581), Vector2(650, 22), 11, CYAN if not echoes.is_empty() else MUTED)
	if not echoes.is_empty():
		var echo_descriptions: PackedStringArray = []
		for echo in echoes:
			echo_descriptions.append(_echo_tooltip(echo))
		echo_label.tooltip_text = "\n\n".join(echo_descriptions)
		echo_label.mouse_filter = Control.MOUSE_FILTER_PASS
	_add_label("Run Nanites: %d  ·  Run points: %d  ·  Metal Level %d" % [int(player.get("nanites", 0)), run_points, metal_level], Vector2(80, 612), Vector2(720, 23), 12, MUTED)
	_add_button("CLAIM REWARD CONTAINER", Rect2(854, 599, 310, 48), Callable(self, "_claim_rewards"), GREEN, selected_reward_augment < 0)


func _draw_reward_equip_ui() -> void:
	_add_panel(Rect2(42, 137, 1196, 510), PANEL, BORDER)
	_add_label("NEW AUGMENT ACQUIRED", Vector2(78, 165), Vector2(600, 36), 25, GREEN)
	_add_label(String(pending_reward_augment.get("name", "Augment")), Vector2(80, 225), Vector2(560, 35), 20, TEXT)
	_add_label(
		"%s  ·  %s  ·  %s" % [
			String(pending_reward_augment.get("slot", "Unknown slot")),
			String(pending_reward_augment.get("rarity", "Common")),
			String(pending_reward_augment.get("brand", pending_reward_augment.get("archetype", "Augment"))),
		],
		Vector2(80, 266),
		Vector2(560, 24),
		13,
		GOLD
	)
	var augment_summary := _add_label(String(pending_reward_augment.get("extra", "Choose whether to equip this augment now.")), Vector2(80, 306), Vector2(560, 66), 13, MUTED)
	augment_summary.tooltip_text = _augment_tooltip(pending_reward_augment)
	augment_summary.mouse_filter = Control.MOUSE_FILTER_PASS
	_add_label("Equip it in an empty compatible slot now, or keep it unequipped in your inventory.", Vector2(80, 387), Vector2(720, 24), 13, CYAN)
	var compatible_slots := _empty_compatible_slots(pending_reward_augment)
	for slot_index in range(compatible_slots.size()):
		var slot: String = compatible_slots[slot_index]
		_add_button(
			"EQUIP IN %s" % slot.to_upper(),
			Rect2(80.0 + float(slot_index % 4) * 205.0, 430.0 + floorf(float(slot_index) / 4.0) * 48.0, 190, 40),
			Callable(self, "_resolve_reward_augment_equip").bind(slot),
			GREEN
		)
	_add_button(
		"KEEP UNEQUIPPED",
		Rect2(80, 550, 240, 42),
		Callable(self, "_resolve_reward_augment_equip").bind(""),
		CYAN
	)
	if compatible_slots.is_empty():
		_add_label("No compatible empty slots. Keep it in inventory; replacement is available at a vendor.", Vector2(80, 438), Vector2(760, 24), 12, GOLD)


func _augment_tooltip(augment: Dictionary) -> String:
	var slot := String(augment.get("slot", "Unknown"))
	var compatible_equipped: Array[String] = []
	for equipped_slot in SLOT_NAMES:
		var equipped: Dictionary = loadout.get(equipped_slot, {})
		if not equipped.is_empty() and _augment_can_use_slot(augment, equipped_slot):
			compatible_equipped.append("%s: %s" % [equipped_slot, String(equipped.get("name", "Unknown augment"))])
	var replaces := "Compatible equipped slots: " + (", ".join(compatible_equipped) if not compatible_equipped.is_empty() else "none")
	var lines := [
		"%s · %s · %s" % [
			String(augment.get("name", "Augment")),
			String(augment.get("rarity", "Common")),
			slot,
		],
		"Softcap: %d%% Max HP cost." % int(augment.get("softcap", 0)),
		"Max HP bonus: %+d." % int(augment.get("max_hp_bonus", 0)),
		replaces,
	]
	var extra := String(augment.get("extra", ""))
	if not extra.is_empty():
		lines.append("Augment effect: " + extra)
	for passive in augment.get("passives", []):
		lines.append("Passive: " + _passive_tooltip(passive))
	var abilities: Array = augment.get("abilities", [])
	var available_indices := _augment_ability_indices(augment)
	if rarity_ability_count_prototype and available_indices.size() < abilities.size():
		lines.append("Rarity cap prototype: %d of %d active abilities available; Herculean/Overdrive moves are retained." % [
			available_indices.size(),
			abilities.size(),
		])
	for ability_index in available_indices:
		var ability: Dictionary = abilities[ability_index]
		lines.append("%s: %s" % [String(ability.get("name", "Ability")), _describe_ability(ability)])
	return "\n".join(lines)


func _draw_inventory_ui() -> void:
	_add_panel(Rect2(36, 112, 1208, 586), PANEL, BORDER)
	_add_label("RUN INVENTORY", Vector2(58, 124), Vector2(340, 32), 22, CYAN)
	var softcap := _equipped_softcap()
	var max_hp_loss := int(player.get("base_max_hp", 100)) + _total_max_hp_bonus()
	max_hp_loss -= int(player.get("max_hp", 100))
	var od_text := "UNLOCKED" if _overdrive_unlocked() else "LOCKED"
	_add_label(
		"HP %d / %d  ·  Max HP cost %d%% (−%d)  ·  Max HP bonus +%d  ·  Softcap %d%% / 60%%  ·  Overdrive %s  ·  Herculean requires +20%% Max HP" % [
			int(player.get("hp", 0)),
			int(player.get("max_hp", 0)),
			softcap,
			max_hp_loss,
			_total_max_hp_bonus(),
			softcap,
			od_text,
		],
		Vector2(58, 160),
		Vector2(1150, 38),
		12,
		GOLD
	)
	var titles := ["EQUIPPED AUGMENTS", "UNEQUIPPED AUGMENTS", "CONSUMABLES", "ECHOES OF ELYSIUM"]
	var columns := [
		_equipped_inventory_entries(),
		_augment_inventory_entries(),
		_consumable_inventory_entries(),
		_echo_inventory_entries(),
	]
	for index in range(titles.size()):
		var x := 52.0 + float(index) * 298.0
		_add_panel(Rect2(x, 207, 284, 467), PANEL_ALT, BORDER)
		_add_label(titles[index], Vector2(x + 13, 216), Vector2(258, 28), 12, CYAN)
		var scroll := ScrollContainer.new()
		scroll.position = Vector2(x + 10, 250)
		scroll.size = Vector2(264, 407)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		add_child(scroll)
		var list := VBoxContainer.new()
		list.custom_minimum_size = Vector2(246, 0)
		list.add_theme_constant_override("separation", 8)
		scroll.add_child(list)
		var entries: Array[String] = columns[index]
		if entries.is_empty():
			entries.append("None carried.")
		for entry_index in range(entries.size()):
			var entry: String = entries[entry_index]
			var label := Label.new()
			label.text = entry
			label.custom_minimum_size = Vector2(240, 66 if index == 1 else 56)
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.add_theme_font_size_override("font_size", 11)
			label.add_theme_color_override("font_color", TEXT)
			if index == 1 and entry_index < augment_inventory.size():
				var carried: Dictionary = augment_inventory[entry_index]
				label.tooltip_text = _augment_tooltip(carried)
				label.mouse_filter = Control.MOUSE_FILTER_PASS
			elif index == 0 and entry_index < SLOT_NAMES.size():
				var equipped: Dictionary = loadout.get(SLOT_NAMES[entry_index], {})
				if not equipped.is_empty():
					label.tooltip_text = _augment_tooltip(equipped)
					label.mouse_filter = Control.MOUSE_FILTER_PASS
			elif index == 2 and entry_index < consumable_inventory.size():
				label.tooltip_text = _consumable_tooltip(consumable_inventory[entry_index])
				label.mouse_filter = Control.MOUSE_FILTER_PASS
			elif index == 3 and entry_index < echo_inventory.size():
				label.tooltip_text = _echo_tooltip(echo_inventory[entry_index])
				label.mouse_filter = Control.MOUSE_FILTER_PASS
			list.add_child(label)
			if index == 1 and entry_index < augment_inventory.size():
				var compatible_slots := _empty_compatible_slots(augment_inventory[entry_index])
				var equip_row := HBoxContainer.new()
				equip_row.custom_minimum_size = Vector2(240, 34)
				list.add_child(equip_row)
				var selector := OptionButton.new()
				selector.custom_minimum_size = Vector2(142, 32)
				selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				for slot in compatible_slots:
					selector.add_item(slot)
				equip_row.add_child(selector)
				var equip_button := Button.new()
				equip_button.text = "EQUIP"
				equip_button.custom_minimum_size = Vector2(78, 32)
				equip_button.disabled = compatible_slots.is_empty()
				equip_button.pressed.connect(Callable(self, "_equip_inventory_augment").bind(entry_index, selector))
				equip_row.add_child(equip_button)


func _total_max_hp_bonus() -> int:
	var total := 0
	for slot in SLOT_NAMES:
		var augment: Dictionary = loadout.get(slot, {})
		total += int(augment.get("max_hp_bonus", 0))
	return total


func _equipped_inventory_entries() -> Array[String]:
	var entries: Array[String] = []
	for slot in SLOT_NAMES:
		var augment: Dictionary = loadout.get(slot, {})
		if augment.is_empty():
			entries.append("%s\nEmpty slot" % slot)
			continue
		entries.append("%s\n%s · %s\nSoftcap %d%% · Max HP %+d\n%s" % [
			slot,
			String(augment.get("name", "Augment")),
			String(augment.get("rarity", "Common")),
			int(augment.get("softcap", 0)),
			int(augment.get("max_hp_bonus", 0)),
			_ability_names(augment),
		])
	return entries


func _augment_inventory_entries() -> Array[String]:
	var entries: Array[String] = []
	for augment in augment_inventory:
		entries.append("%s · %s\n%s · Softcap %d%%\n%s" % [
			String(augment.get("name", "Augment")),
			String(augment.get("slot", "Unknown slot")),
			String(augment.get("rarity", "Common")),
			int(augment.get("softcap", 0)),
			_ability_names(augment),
		])
	return entries


func _empty_compatible_slots(augment: Dictionary) -> Array[String]:
	var slots: Array[String] = []
	for slot in SLOT_NAMES:
		if not loadout.get(slot, {}).is_empty() or not _augment_can_use_slot(augment, slot):
			continue
		slots.append(slot)
	return slots


func _ability_names(augment: Dictionary) -> String:
	var names: PackedStringArray = []
	var abilities: Array = augment.get("abilities", [])
	for ability_index in _augment_ability_indices(augment):
		var ability: Dictionary = abilities[ability_index]
		names.append(String(ability.get("name", "Ability")))
	return ", ".join(names)


func _consumable_inventory_entries() -> Array[String]:
	var entries: Array[String] = []
	for item in consumable_inventory:
		entries.append("%s · %s\n%s" % [
			String(item.get("name", "Consumable")),
			String(item.get("rarity", "Common")),
			String(item.get("description", "No description.")),
		])
	return entries


func _echo_inventory_entries() -> Array[String]:
	var entries: Array[String] = []
	for echo in echo_inventory:
		entries.append("%s · %s\n%s" % [
			String(echo.get("name", "Echo")),
			String(echo.get("rarity", "Common")),
			String(echo.get("description", "No description.")),
		])
	return entries


func _draw_rest_ui() -> void:
	if prologue_active and String(current_node.get("id", "")) == "prologue_rest":
		_add_panel(Rect2(75, 141, 1130, 488), PANEL, BORDER)
		_add_label("ROADSIDE SHELTER", Vector2(115, 177), Vector2(700, 35), 25, CYAN)
		_add_label("Catch your breath before the tower. Resting completes this introduction.", Vector2(117, 230), Vector2(950, 54), 17, TEXT)
		_add_label("Current HP: %d / %d" % [player["hp"], player["max_hp"]], Vector2(117, 312), Vector2(500, 28), 16, GOLD)
		_add_button("REST  ·  HEAL %d HP" % roundi(float(int(player["max_hp"])) * 0.3), Rect2(117, 405, 396, 52), Callable(self, "_take_rest"), GREEN)
		return
	_add_panel(Rect2(75, 141, 1130, 488), PANEL, BORDER)
	_add_label("REST NODE", Vector2(115, 177), Vector2(500, 35), 25, CYAN)
	_add_label("Recover or tune, then return to the floor map and choose the next connected node.", Vector2(117, 220), Vector2(920, 25), 15, TEXT)
	_add_label("Current HP: %d / %d    ·    Equipped augments: %d" % [player["hp"], player["max_hp"], _equipped_augment_count()], Vector2(117, 272), Vector2(800, 25), 14, GOLD)
	_add_panel(Rect2(117, 321, 450, 221), PANEL_ALT, BORDER)
	_add_label("REST", Vector2(140, 343), Vector2(350, 28), 18, TEXT)
	_add_label("Recover 30% of Max HP before the boss.", Vector2(140, 383), Vector2(390, 43), 13, MUTED)
	_add_button("REST  ·  HEAL %d HP" % roundi(float(int(player["max_hp"])) * 0.3), Rect2(140, 480, 396, 42), Callable(self, "_take_rest"), GREEN)
	_add_panel(Rect2(600, 321, 450, 221), PANEL_ALT, BORDER)
	_add_label("TUNE", Vector2(623, 343), Vector2(350, 28), 18, TEXT)
	_add_label("Choose an untuned augment. Its active abilities gain power.", Vector2(623, 383), Vector2(390, 47), 13, MUTED)
	for index in range(SLOT_NAMES.size()):
		var slot: String = SLOT_NAMES[index]
		var augment: Dictionary = loadout[slot]
		var x := 623.0 + float(index) * 98.0
		var label_text := "EMPTY" if augment.is_empty() else String(augment["name"])
		_add_label(label_text, Vector2(x, 444), Vector2(92, 31), 9, MUTED)
		var can_tune := not augment.is_empty() and not bool(augment.get("tuned", false))
		_add_button("TUNE" if can_tune else ("TUNED" if not augment.is_empty() else "—"), Rect2(x, 480, 92, 42), Callable(self, "_tune_augment").bind(slot), GOLD, not can_tune)
	_add_label("The boss is waiting at the end of the current floor map.", Vector2(837, 570), Vector2(322, 38), 11, MUTED)


func _draw_event_ui() -> void:
	if prologue_active and String(current_node.get("id", "")) == "prologue_encounter":
		var event_title := String(prologue_road_event.get("title", "RANDOM ROADSIDE ENCOUNTER"))
		var event_description := String(prologue_road_event.get("description", "A roadside supply cache lies among the ruins."))
		var search_label := String(prologue_road_event.get("search_label", "SEARCH FOR SUPPLIES"))
		var heal_amount := int(prologue_road_event.get("heal_amount", 12))
		_add_panel(Rect2(150, 165, 980, 420), PANEL, BORDER)
		_add_label("RANDOM ENCOUNTER · " + event_title, Vector2(195, 205), Vector2(850, 44), 24, CYAN)
		_add_label(event_description, Vector2(198, 270), Vector2(870, 80), 16, TEXT)
		_add_label("Choose how to handle the find:", Vector2(198, 376), Vector2(500, 25), 14, GOLD)
		_add_button("%s · HEAL UP TO %d HP" % [search_label, heal_amount], Rect2(198, 421, 410, 56), Callable(self, "_resolve_event_choice").bind("prologue_supplies"), GREEN)
		_add_button("LEAVE IT · MOVE ON", Rect2(634, 421, 288, 56), Callable(self, "_resolve_event_choice").bind("prologue_continue"), MUTED)
		return
	_add_panel(Rect2(150, 165, 980, 420), PANEL, BORDER)
	var event_title := String(current_node.get("title", "Unknown Encounter"))
	_add_label(event_title, Vector2(195, 205), Vector2(850, 44), 28, CYAN)
	var description := "A corridor splits like a cracked mirror. Static hums behind the walls; something valuable is caught in the fracture."
	if event_title == "Echoing Guest Wing":
		description = "A body lies beneath flickering guest-room signage. An Echo vibrates in its chrome-studded ribs."
	_add_label(description, Vector2(198, 270), Vector2(870, 80), 16, TEXT)
	_add_label("Choose one outcome:", Vector2(198, 376), Vector2(500, 25), 14, GOLD)
	if event_title == "Fractured Hallway":
		_add_button("TOUCH THE RIFT · ECHO (−8 HP)", Rect2(198, 421, 360, 56), Callable(self, "_resolve_event_choice").bind("rift"), RED)
		_add_button("STUDY SIGNAL · +10 NANITES", Rect2(594, 421, 360, 56), Callable(self, "_resolve_event_choice").bind("study"), GOLD)
		_add_button("LEAVE", Rect2(990, 421, 130, 56), Callable(self, "_resolve_event_choice").bind("leave"), MUTED)
	elif event_title == "Echoing Guest Wing":
		_add_button("INVESTIGATE REMAINS · ECHO", Rect2(198, 421, 400, 56), Callable(self, "_resolve_event_choice").bind("fleshmonger"), CYAN)
		_add_button("LEAVE", Rect2(634, 421, 288, 56), Callable(self, "_resolve_event_choice").bind("leave"), MUTED)
	else:
		_add_button("SCAVENGE · RECOVER 12 HP", Rect2(198, 421, 360, 56), Callable(self, "_resolve_event_choice").bind("patch"), GREEN)
		_add_button("SALVAGE · GAIN 25 NANITES", Rect2(594, 421, 360, 56), Callable(self, "_resolve_event_choice").bind("salvage"), GOLD)


func _draw_shop_ui() -> void:
	_add_panel(Rect2(42, 116, 1196, 575), PANEL, BORDER)
	_add_label("CHROME TRADER'S ALCOVE", Vector2(72, 131), Vector2(630, 34), 24, GREEN)
	_add_label("Your Nanites: %d   ·   Removal/replacement: %d Nanites" % [int(player.get("nanites", 0)), _vendor_removal_cost()], Vector2(710, 137), Vector2(470, 24), 13, GOLD)
	var tabs := ["Augments", "Echoes", "Consumables", "Loadout"]
	for index in range(tabs.size()):
		var tab: String = tabs[index]
		_add_button(tab.to_upper(), Rect2(72 + index * 190, 179, 176, 38), Callable(self, "_set_shop_tab").bind(tab), GOLD if shop_tab == tab else CYAN)
	if shop_tab == "Loadout":
		_draw_vendor_loadout_services()
	else:
		_draw_vendor_stock()
	_add_button("LEAVE TRADER", Rect2(996, 637, 198, 38), Callable(self, "_leave_shop"), MUTED)


func _set_shop_tab(tab: String) -> void:
	if tab not in ["Augments", "Echoes", "Consumables", "Loadout"]:
		push_error("Unsupported shop tab: %s" % tab)
		return
	shop_tab = tab
	_refresh_ui()


func _draw_vendor_stock() -> void:
	var stock: Array = shop_augment_stock if shop_tab == "Augments" else shop_echo_stock if shop_tab == "Echoes" else shop_consumable_stock
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(72, 232)
	scroll.size = Vector2(1120, 382)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list := VBoxContainer.new()
	list.custom_minimum_size = Vector2(1090, 0)
	list.add_theme_constant_override("separation", 10)
	scroll.add_child(list)
	if stock.is_empty():
		_add_label("No stock remains in this section.", Vector2(86, 260), Vector2(720, 30), 14, MUTED)
		return
	for index in range(stock.size()):
		var entry: Dictionary = stock[index]
		var item: Dictionary = entry["item"]
		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(1080, 94)
		row.add_theme_constant_override("separation", 12)
		list.add_child(row)
		var info := Label.new()
		info.text = "%s  ·  %s\n%s" % [
			String(item.get("name", "Item")),
			String(item.get("rarity", "Common")),
			String(item.get("description", item.get("extra", "Augment with combat effects."))),
		]
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.custom_minimum_size = Vector2(850, 78)
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_theme_font_size_override("font_size", 12)
		info.add_theme_color_override("font_color", TEXT)
		match shop_tab:
			"Augments":
				info.tooltip_text = _augment_tooltip(item)
			"Echoes":
				info.tooltip_text = _echo_tooltip(item)
			"Consumables":
				info.tooltip_text = _consumable_tooltip(item)
		info.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(info)
		var buy := Button.new()
		buy.text = "BUY · %d N" % int(entry["price"])
		buy.custom_minimum_size = Vector2(175, 42)
		buy.disabled = int(player.get("nanites", 0)) < int(entry["price"])
		buy.pressed.connect(Callable(self, "_purchase_shop_stock").bind(shop_tab, index))
		row.add_child(buy)


func _draw_vendor_loadout_services() -> void:
	_add_label("Replacement/removal fee: %d Nanites (increases by 25 after each service this run)." % _vendor_removal_cost(), Vector2(80, 225), Vector2(1000, 24), 13, MUTED)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(72, 255)
	scroll.size = Vector2(1120, 350)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list := VBoxContainer.new()
	list.custom_minimum_size = Vector2(1090, 0)
	list.add_theme_constant_override("separation", 5)
	scroll.add_child(list)
	for slot in SLOT_NAMES:
		var equipped: Dictionary = loadout.get(slot, {})
		if equipped.is_empty():
			continue
		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(1080, 39)
		row.add_theme_constant_override("separation", 8)
		list.add_child(row)
		var name_label := Label.new()
		name_label.text = "%s · %s" % [slot, String(equipped.get("name", "Augment"))]
		name_label.custom_minimum_size = Vector2(365, 34)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.add_theme_font_size_override("font_size", 11)
		row.add_child(name_label)
		var selector := OptionButton.new()
		selector.custom_minimum_size = Vector2(330, 34)
		selector.add_item("Choose replacement")
		selector.set_item_id(0, -1)
		for augment_index in range(augment_inventory.size()):
			var augment: Dictionary = augment_inventory[augment_index]
			if _augment_can_use_slot(augment, slot):
				selector.add_item(String(augment.get("name", "Augment")))
				selector.set_item_id(selector.item_count - 1, augment_index)
		row.add_child(selector)
		var replace_button := Button.new()
		replace_button.text = "REPLACE · %d N" % _vendor_removal_cost()
		replace_button.disabled = selector.item_count <= 1 or int(player.get("nanites", 0)) < _vendor_removal_cost()
		replace_button.pressed.connect(Callable(self, "_replace_augment_at_vendor").bind(slot, selector))
		row.add_child(replace_button)
		var remove_button := Button.new()
		remove_button.text = "REMOVE · %d N" % _vendor_removal_cost()
		remove_button.disabled = int(player.get("nanites", 0)) < _vendor_removal_cost()
		remove_button.pressed.connect(Callable(self, "_remove_augment_at_vendor").bind(slot))
		row.add_child(remove_button)


func _draw_end_ui() -> void:
	var won := state == "complete"
	_add_panel(Rect2(97, 140, 1086, 474), PANEL, BORDER)
	_add_label("FLOOR 1 CLEARED" if won else "RUN OVER", Vector2(150, 191), Vector2(720, 48), 32, GREEN if won else RED)
	_add_label(run_summary, Vector2(153, 260), Vector2(940, 59), 16, TEXT)
	_add_label("METAL LEVEL  %d" % metal_level, Vector2(153, 357), Vector2(400, 28), 20, GOLD)
	_add_label("%d / %d XP" % [metal_xp, metal_level * 100], Vector2(153, 398), Vector2(300, 24), 15, CYAN)
	_add_progress_bar(Vector2(153, 431), Vector2(560, 16), float(metal_xp) / float(metal_level * 100), GOLD)
	_add_label("Your run-specific augments and consumables reset. Metal Level persists; there is no between-run currency.", Vector2(153, 479), Vector2(900, 42), 13, MUTED)
	_add_button("START ANOTHER RUN", Rect2(153, 539, 280, 44), Callable(self, "_start_new_run"), CYAN)
	_add_button("MAIN MENU", Rect2(453, 539, 190, 44), Callable(self, "_show_main_menu"), BORDER)


func _equipped_augment_count() -> int:
	var total := 0
	for slot in SLOT_NAMES:
		if not loadout[slot].is_empty():
			total += 1
	return total


func _select_target(index: int) -> void:
	if index >= 0 and index < enemies.size() and int(enemies[index]["hp"]) > 0:
		selected_target = index
		_refresh_ui()


func _add_panel(rect: Rect2, fill: Color, outline: Color) -> Panel:
	var panel := Panel.new()
	panel.position = rect.position
	panel.size = rect.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = outline
	style.set_border_width_all(2)
	style.set_corner_radius_all(0)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	return panel


func _make_button(text: String, rect: Rect2, action: Callable, accent: Color, disabled: bool = false) -> Button:
	var button := Button.new()
	button.text = text
	button.position = rect.position
	button.size = rect.size
	button.disabled = disabled
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 13)
	button.add_theme_color_override("font_color", TEXT)
	button.add_theme_color_override("font_disabled_color", MUTED.darkened(0.2))
	for state_name in ["normal", "hover", "pressed", "disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#283744") if state_name == "normal" else Color("#344852") if state_name == "hover" else Color("#1b252e") if state_name == "pressed" else Color("#20252b")
		style.border_color = accent if state_name != "disabled" else BORDER.darkened(0.3)
		style.set_border_width_all(2)
		style.set_corner_radius_all(0)
		button.add_theme_stylebox_override(state_name, style)
	if action.is_valid():
		button.pressed.connect(action)
	add_child(button)
	return button


func _add_button(text: String, rect: Rect2, action: Callable, accent: Color, disabled: bool = false) -> Button:
	return _make_button(text, rect, action, accent, disabled)


func _add_label(text: String, label_position: Vector2, label_size: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.position = label_position
	label.size = label_size
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label


func _add_progress_bar(bar_position: Vector2, bar_size: Vector2, ratio: float, color: Color) -> void:
	var background := ColorRect.new()
	background.position = bar_position
	background.size = bar_size
	background.color = Color("#0c1118")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var foreground := ColorRect.new()
	foreground.position = bar_position
	foreground.size = Vector2(bar_size.x * clampf(ratio, 0.0, 1.0), bar_size.y)
	foreground.color = color
	foreground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(foreground)
