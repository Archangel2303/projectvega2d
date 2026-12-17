extends SceneTree

const MAIN_SCENE = preload("res://scenes/main.tscn")
const FloorData = preload("res://scripts/floor_one_data.gd")
const ContentValidator = preload("res://scripts/combat/content_validator.gd")
const CombatActionHandler = preload("res://scripts/combat/combat_action_handler.gd")
const ConsumableHandler = preload("res://scripts/combat/consumable_handler.gd")
const EnemyActionExecutor = preload("res://scripts/combat/enemy_action_executor.gd")
const EffectExecutor = preload("res://scripts/combat/effect_executor.gd")
const StatusEffectHandler = preload("res://scripts/combat/status_effect_handler.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var errors := ContentValidator.validate(FloorData.augments(), FloorData.consumables(), FloorData.base_actions())
	if not _expect(errors.is_empty(), "All data containers should validate."):
		return

	var game: Variant = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	if not _expect(String(game.get("state")) == "title", "Game boot should show the title screen."):
		return
	game.call("_show_main_menu")
	if not _expect(bool(game.get("rarity_ability_count_prototype")), "The tiered ability cap should be enabled by default for playtests."):
		return
	game.call("_toggle_rarity_ability_count_prototype")
	if not _expect(not bool(game.get("rarity_ability_count_prototype")), "The main-menu prototype toggle should disable the tiered ability cap."):
		return
	game.call("_toggle_rarity_ability_count_prototype")
	if not _expect(bool(game.get("rarity_ability_count_prototype")), "The main-menu prototype toggle should re-enable the tiered ability cap."):
		return
	game.call("_start_new_run")
	print("Architecture test instantiated combat scene.")
	if not _expect(bool(game.call("_combat_menu_rows_are_separated")), "Battle menu top controls, category buttons, and action buttons should not overlap vertically."):
		return
	if not _expect(not bool(game.get("combat_feed_expanded")) and float(game.call("_combat_action_area_width")) == 1172.0, "The combat log should start collapsed, leaving more room for actions."):
		return
	game.call("_set_combat_feed_expanded", true)
	if not _expect(bool(game.get("combat_feed_expanded")) and float(game.call("_combat_action_area_width")) == 762.0, "Expanding the combat log should restore the compact action width."):
		return
	game.call("_set_combat_feed_expanded", false)

	var prototype_total := 0
	var prototype_by_rarity := {"Common": 0, "Uncommon": 0, "Rare": 0}
	var augment_count_by_rarity := {"Common": 0, "Uncommon": 0, "Rare": 0}
	var capped_augment: Dictionary = {}
	var hidden_ability_index := -1
	for augment in FloorData.augments():
		var abilities: Array = augment.get("abilities", [])
		var available_indices: Array = game.call("_augment_ability_indices", augment)
		augment_count_by_rarity[String(augment.get("rarity", ""))] += 1
		prototype_total += available_indices.size()
		prototype_by_rarity[String(augment.get("rarity", ""))] += available_indices.size()
		for ability_index in range(abilities.size()):
			var ability: Dictionary = abilities[ability_index]
			var is_special := bool(ability.get("herculean", false)) or bool(ability.get("overdrive", false))
			if is_special and not _expect(available_indices.has(ability_index), "The rarity cap prototype must retain Herculean/Overdrive moves."):
				return
			if not available_indices.has(ability_index) and (
				capped_augment.is_empty() or String(augment.get("rarity", "")) == "Common"
			):
				capped_augment = augment
				hidden_ability_index = ability_index
	if not _expect(
		FloorData.augments().size() == 48
		and augment_count_by_rarity == {"Common": 18, "Uncommon": 16, "Rare": 14},
		"The complete Floor One catalog should contain 48 augments split 18 Common, 16 Uncommon, and 14 Rare."
	):
		return
	if not _expect(prototype_total == 116, "The tiered rarity cap should expose 116 of the catalog's 130 abilities, with special moves additive to rarity caps."):
		return
	if not _expect(
		prototype_by_rarity == {"Common": 24, "Uncommon": 42, "Rare": 50},
		"The tiered rarity cap should expose 24 Common, 42 Uncommon, and 50 Rare abilities."
	):
		return
	for augment in FloorData.augments():
		var regular_count := 0
		var special_count := 0
		var regular_cap := int({"Common": 1, "Uncommon": 2, "Rare": 3}[String(augment.get("rarity", ""))])
		var available: Array = game.call("_augment_ability_indices", augment)
		for ability_index in range(augment.get("abilities", []).size()):
			var ability: Dictionary = augment["abilities"][ability_index]
			if bool(ability.get("herculean", false)) or bool(ability.get("overdrive", false)):
				special_count += 1
				if not _expect(available.has(ability_index), "Special moves must be exposed in addition to the regular cap."):
					return
			else:
				if not _expect(
					available.has(ability_index) == (regular_count < regular_cap),
					"Regular abilities should be retained in authored order up to the rarity cap."
				):
					return
				regular_count += 1
		var expected_count := special_count + mini(
			regular_count,
			regular_cap
		)
		if not _expect(
			available.size() == expected_count,
			"Rarity caps should apply to regular abilities without displacing specials: %s." % String(augment.get("name", "augment"))
		):
			return
	if not _expect(not capped_augment.is_empty(), "At least one augment should have an ability withheld by the prototype."):
		return
	var capped_slot := String(capped_augment.get("slot", ""))
	if capped_slot == "Arm":
		capped_slot = "Left Arm"
	elif capped_slot in ["Leg", "Legs"]:
		capped_slot = "Left Leg"
	var capped_loadout := _empty_loadout()
	capped_loadout[capped_slot] = capped_augment.duplicate(true)
	game.set("loadout", capped_loadout)
	var hidden_ability: Dictionary = capped_augment["abilities"][hidden_ability_index]
	game.set("battle_menu", game.call("_ability_menu_category", hidden_ability))
	var visible_actions: Array = game.call("_actions_for_battle_menu")
	var hidden_action_key := "augment:%s:%d" % [capped_slot, hidden_ability_index]
	for action in visible_actions:
		if not _expect(String(action.get("key", "")) != hidden_action_key, "Capped abilities must not appear in the battle menu."):
			return
	if not _expect(not CombatActionHandler.perform(game, hidden_action_key), "Capped abilities must be rejected when invoked directly."):
		return
	var tooltip := String(game.call("_augment_tooltip", capped_augment))
	if not _expect(not tooltip.contains(String(hidden_ability.get("name", ""))), "Capped abilities must be omitted from augment tooltips."):
		return
	game.set("rarity_ability_count_prototype", false)
	game.set("battle_menu", "Abilities")

	for augment in FloorData.augments():
		var slot := String(augment["slot"])
		if slot == "Arm":
			slot = "Left Arm"
		elif slot in ["Leg", "Legs"]:
			slot = "Left Leg"
		print("Testing augment " + String(augment["name"]))
		var loadout := _empty_loadout()
		game.set("loadout", loadout)
		loadout[slot] = augment.duplicate(true)
		for ability_index in range(augment["abilities"].size()):
			if bool(augment["abilities"][ability_index].get("overdrive", false)):
				for other_slot in ["Head", "Torso", "Right Arm", "Left Leg", "Right Leg", "Core", "Extra 1", "Extra 2", "Extra 3"]:
					if other_slot != slot:
						loadout[other_slot] = {"softcap": 18}
			var test_enemies: Array = FloorData.encounters()[0]["enemies"].duplicate(true)
			game.set("enemies", test_enemies)
			game.set("selected_target", 0)
			var player: Dictionary = game.get("player")
			player["base_max_hp"] = 100
			player["max_hp"] = 150
			player["hp"] = int(player["max_hp"])
			player["focus"] = 100
			player["damage_buff"] = 0
			player["damage_buff_turns"] = 0
			player["status_effects"] = {}
			player["next_skill_damage_bonus_percent"] = 0
			player["overdrive_used_this_turn"] = false
			player["overdrive_used_this_combat"] = false
			player["next_consumable_modifiers"] = {}
			game.get("active_drones").clear()
			game.get("consumable_inventory").clear()
			game.set("item_used_this_turn", false)
			game.set("selected_consumable_index", -1)
			game.set("selected_secondary_target", 1)
			var cooldowns: Dictionary = game.get("cooldowns")
			cooldowns.clear()
			var ability: Dictionary = augment["abilities"][ability_index]
			var choose_damage_item := false
			var needs_hacked := bool(ability.get("requires_hacked", false))
			for effect in ability.get("effects", []):
				if not effect is Dictionary:
					continue
				choose_damage_item = choose_damage_item or String(effect.get("type", "")) == "consume_damage_consumable" or (String(effect.get("type", "")) == "arm_consumable_modifier" and bool(effect.get("choose_item", false)))
				needs_hacked = needs_hacked or bool(effect.get("requires_hacked", false))
			if needs_hacked:
				StatusEffectHandler.apply_to_actor(test_enemies[0], "hacked", 2)
			if choose_damage_item:
				game.get("consumable_inventory").append(FloorData.consumables()[4].duplicate(true))
				game.set("selected_consumable_index", 0)
			var action_key := "augment:%s:%d" % [slot, ability_index]
			if not _expect(CombatActionHandler.perform(game, action_key), "Ability should resolve from its effect data: %s." % augment["abilities"][ability_index]["name"]):
				return

	game.set("state", "battle")
	game.set("loadout", _empty_loadout())
	game.set("enemies", FloorData.encounters()[0]["enemies"].duplicate(true))
	game.set("selected_target", 0)
	var player_state: Dictionary = game.get("player")
	player_state["status_effects"] = {}
	player_state["focus"] = 1
	StatusEffectHandler.apply_to_actor(player_state, "hacked", 1)
	var hacked_action_target_hp := int(game.get("enemies")[0]["hp"])
	if not _expect(
		CombatActionHandler.perform(game, "punch")
		and int(player_state["focus"]) == 0
		and int(game.get("enemies")[0]["hp"]) == hacked_action_target_hp - 5,
		"Hacked is a setup mark and must not cancel the player's action or refund Focus."
	):
		return

	var interference_arm := _find_augment("Interference Arm")
	var chain_loadout := _empty_loadout()
	chain_loadout["Left Arm"] = interference_arm.duplicate(true)
	game.set("loadout", chain_loadout)
	game.set("enemies", FloorData.encounters()[0]["enemies"].duplicate(true))
	game.set("selected_target", 0)
	game.set("selected_secondary_target", -1)
	player_state["status_effects"] = {}
	player_state["focus"] = 3
	game.get("cooldowns").clear()
	game.call("_perform_action", "augment:Left Arm:1")
	if not _expect(String(game.get("battle_menu")) == "Choose Target", "Static Chain should request a player-selected second living target."):
		return
	var secondary_choices: Array = game.call("_actions_for_battle_menu")
	if not _expect(secondary_choices.size() >= 2 and String(secondary_choices[0].get("key", "")) == "choose_secondary_target:1", "Static Chain should list the other living enemy as a selectable target."):
		return
	game.call("_perform_action", "choose_secondary_target:1")
	if not _expect(
		int(game.get("enemies")[0].get("hacked", 0)) > 0
		and int(game.get("enemies")[1].get("hacked", 0)) > 0,
		"Static Chain should apply Hacked to its selected target and the player's chosen secondary target."
	):
		return

	var impact_echo := _find_augment("Impact Echo Helm")
	var block_loadout := _empty_loadout()
	block_loadout["Head"] = impact_echo.duplicate(true)
	game.set("loadout", block_loadout)
	game.set("enemies", FloorData.encounters()[0]["enemies"].duplicate(true))
	game.set("selected_target", 0)
	player_state["block"] = 0
	player_state["focus"] = 3
	player_state["status_effects"] = {}
	game.get("cooldowns").clear()
	if not _expect(CombatActionHandler.perform(game, "augment:Head:1"), "Sensor Ping should arm its defensive-ability Block bonus."):
		return
	if not _expect(int(game.call("_gain_block", 10, "Unrelated Block")) == 10 and int(player_state.get("next_block_bonus_percent", 0)) == 25, "Non-ability Block should neither be amplified nor trigger the defensive passive or consume Sensor Ping."):
		return
	game.set("loadout", block_loadout)
	player_state["block"] = 0
	player_state["focus"] = 3
	game.get("passive_turn_triggers").clear()
	if not _expect(CombatActionHandler.perform(game, "augment:Head:0") and int(player_state["block"]) == 14, "Sensor Ping should increase the next defensive ability's Block by 25%, rounded down, while keeping its +2 passive bonus unamplified."):
		return
	if not _expect(int(player_state.get("next_block_bonus_percent", 0)) == 0, "Sensor Ping should be consumed by the first qualifying defensive ability."):
		return

	var drone_hub := _find_augment("Basic Drone Hub")
	var drone_loadout := _empty_loadout()
	drone_loadout["Torso"] = drone_hub.duplicate(true)
	game.set("loadout", drone_loadout)
	game.set("enemies", FloorData.encounters()[0]["enemies"].duplicate(true))
	game.set("selected_target", 0)
	player_state["status_effects"] = {}
	player_state["focus"] = 3
	game.get("active_drones").clear()
	game.get("cooldowns").clear()
	if not _expect(CombatActionHandler.perform(game, "augment:Torso:0") and game.get("active_drones").size() == 1, "Deploy Gun Drone should work with only the Basic Drone Hub equipped."):
		return
	var ping_target_hp := int(game.get("enemies")[0]["hp"])
	if not _expect(CombatActionHandler.perform(game, "augment:Torso:1") and int(game.get("enemies")[0]["hp"]) == ping_target_hp - 2, "Ping Command should command an active damage drone for half damage."):
		return
	game.get("active_drones").append(game.get("active_drones")[0].duplicate(true))
	player_state["focus"] = 3
	game.get("cooldowns").clear()
	if not _expect(not CombatActionHandler.perform(game, "augment:Torso:0") and int(player_state["focus"]) == 3, "The shared two-drone capacity should block extra deployments before spending Focus."):
		return

	var satchel := _find_augment("Satchel of Tricks")
	var satchel_loadout := _empty_loadout()
	satchel_loadout["Torso"] = satchel.duplicate(true)
	game.set("loadout", satchel_loadout)
	game.set("enemies", FloorData.encounters()[0]["enemies"].duplicate(true))
	game.set("selected_target", 0)
	game.set("consumable_inventory", [FloorData.consumables()[4].duplicate(true)])
	game.set("selected_consumable_index", -1)
	player_state["focus"] = 3
	player_state["status_effects"] = {}
	game.set("item_used_this_turn", false)
	game.get("cooldowns").clear()
	game.call("_perform_action", "augment:Torso:0")
	if not _expect(String(game.get("battle_menu")) == "Choose Item", "Quick Mix should prompt the player to choose a damage consumable."):
		return
	game.call("_perform_action", "choose_item:0")
	var armed_modifier: Dictionary = player_state.get("next_consumable_modifiers", {})
	if not _expect(String(armed_modifier.get("selected_item_name", "")) == "Data Spike", "Quick Mix should bind its bonus to the chosen consumable."):
		return
	var quick_mix_target_hp := int(game.get("enemies")[0]["hp"])
	game.call("_use_consumable", 0)
	if not _expect(
		int(game.get("enemies")[0]["hp"]) == quick_mix_target_hp - 16
		and player_state.get("next_consumable_modifiers", {}).is_empty(),
		"Quick Mix should add its damage to the chosen item once, then consume the modifier."
	):
		return

	if not _expect(int(game.call("_consumable_capacity")) == 3, "Base consumable capacity should be three."):
		return
	var scrap_goggles := _find_augment("Scrap Goggles")
	var capacity_loadout := _empty_loadout()
	capacity_loadout["Head"] = scrap_goggles.duplicate(true)
	game.set("loadout", capacity_loadout)
	if not _expect(int(game.call("_consumable_capacity")) == 4, "Scrap Goggles should add one consumable inventory slot."):
		return

	var dampener_boots := _find_augment("Pulse Dampener Boots")
	var redirect_loadout := _empty_loadout()
	redirect_loadout["Left Leg"] = dampener_boots.duplicate(true)
	game.set("loadout", redirect_loadout)
	game.set("enemies", FloorData.encounters()[0]["enemies"].duplicate(true))
	game.set("selected_target", 1)
	player_state["hp"] = 100
	player_state["block"] = 0
	player_state["focus"] = 3
	player_state["status_effects"] = {}
	game.get("cooldowns").clear()
	if not _expect(CombatActionHandler.perform(game, "augment:Left Leg:0"), "Redirect Circuit should arm its selected redirect target."):
		return
	game.get("enemies")[0]["intent"] = {"kind": "attack", "label": "Test Attack", "damage": 6}
	var redirected_target_hp := int(game.get("enemies")[1]["hp"])
	EnemyActionExecutor.execute(game, 0)
	if not _expect(
		int(game.get("enemies")[1]["hp"]) == redirected_target_hp - 6
		and int(player_state["hp"]) == 100
		and not bool(player_state.get("attack_redirect_armed", false)),
		"Redirect Circuit should redirect one single-target attack to the chosen other enemy."
	):
		return
	game.get("cooldowns")["Left Leg:0"] = 0
	player_state["focus"] = 3
	game.set("selected_target", 1)
	if not _expect(CombatActionHandler.perform(game, "augment:Left Leg:0"), "Redirect Circuit should be reusable after its cooldown is cleared."):
		return
	game.get("enemies")[0]["intent"] = {"kind": "aoe", "label": "Test Sweep", "damage": 10}
	EnemyActionExecutor.execute(game, 0)
	if not _expect(bool(player_state.get("attack_redirect_armed", false)), "All-target attacks should not consume an armed single-target redirect."):
		return

	var titan_arm := _find_augment("Titan's Last Resort")
	var titan_loadout := _empty_loadout()
	titan_loadout["Left Arm"] = titan_arm.duplicate(true)
	game.set("loadout", titan_loadout)
	game.set("enemies", FloorData.encounters()[0]["enemies"].duplicate(true))
	game.set("selected_target", 0)
	player_state["hp"] = 3
	player_state["max_hp"] = 100
	player_state["base_max_hp"] = 100
	player_state["focus"] = 3
	player_state["status_effects"] = {}
	player_state["next_attack_damage_flat"] = 0
	game.get("cooldowns").clear()
	if not _expect(CombatActionHandler.perform(game, "augment:Left Arm:2") and int(player_state["hp"]) == 1 and int(player_state["next_attack_damage_flat"]) == 5, "HP-cost passives should preserve 1 HP and grant the next attack bonus without stacking."):
		return

	var exo_arm_loadout := _empty_loadout()
	exo_arm_loadout["Left Arm"] = FloorData.augments()[0].duplicate(true)
	game.set("loadout", exo_arm_loadout)
	game.set("enemies", FloorData.encounters()[0]["enemies"].duplicate(true))
	game.set("selected_target", 0)
	var scrap_target: Dictionary = game.get("enemies")[0]
	scrap_target["max_hp"] = 100
	scrap_target["hp"] = 50
	var scrap_player: Dictionary = game.get("player")
	scrap_player["max_hp"] = 100
	scrap_player["hp"] = 25
	scrap_player["focus"] = 3
	scrap_player["status_effects"] = {}
	game.get("cooldowns").clear()
	if not _expect(CombatActionHandler.perform(game, "augment:Left Arm:0"), "Scrap Bash should execute when the player is below half HP and its target is at half HP."):
		return
	if not _expect(int(game.get("enemies")[0]["hp"]) == 39, "Scrap Bash must not proc at exactly 50% target HP, even when the player's low-HP passive adds 10% damage."):
		return
	game.get("enemies")[0]["hp"] = 49
	scrap_player["hp"] = 100
	scrap_player["focus"] = 3
	game.get("cooldowns").clear()
	if not _expect(CombatActionHandler.perform(game, "augment:Left Arm:0"), "Scrap Bash should execute against a target below half HP."):
		return
	if not _expect(int(game.get("enemies")[0]["hp"]) == 34, "Scrap Bash should deal its additional 5 damage when the target starts below 50% HP, regardless of player HP."):
		return
	if not _run_augment_balance_case(game, "Burnout Goggles", "Bloodshot Glare", 8, true, 96):
		return
	if not _run_augment_balance_case(game, "Juggernaut Greaves", "Stomp", 8, true, 100):
		return
	if not _run_augment_balance_case(game, "Jury-Rigged Signal Jammer", "Pulse Scramble", 8, false, 100):
		return
	if not _expect(int(game.get("enemies")[0].get("hacked", 0)) > 0, "Pulse Scramble should retain its Hacked application after the damage buff."):
		return

	for item in FloorData.consumables():
		print("Testing consumable " + String(item["name"]))
		game.set("enemies", FloorData.encounters()[0]["enemies"].duplicate(true))
		game.set("selected_target", 0)
		var player: Dictionary = game.get("player")
		player["hp"] = 50
		player["focus"] = 3
		player["damage_buff"] = 0
		player["damage_buff_turns"] = 0
		player["status_effects"] = {}
		game.set("consumable_inventory", [item.duplicate(true)])
		var used_consumables: Array = game.get("used_consumables")
		used_consumables.clear()
		game.set("item_used_this_turn", false)
		game.set("singularity_used", false)
		if not _expect(ConsumableHandler.use(game), "Consumable should resolve from its effect data: %s." % item["name"]):
			return
		print("Resolved consumable " + String(item["name"]))
		if not _expect(game.get("consumable_inventory").is_empty(), "Single-use consumable should be removed after resolving."):
			return
		if String(item["name"]) == "Ghostwave Beacon":
			if not _expect(int(game.get("drone_turns")) == 3 and int(game.get("drone_damage")) == 8, "Ghostwave Beacon should deploy its three-turn, 8-damage drone ally."):
				return
			game.set("drone_turns", 0)
	print("All listed consumables resolved.")

	var enemies: Array = FloorData.encounters()[0]["enemies"].duplicate(true)
	enemies[0]["hacked"] = 1
	enemies[0]["hp"] = 100
	enemies[0]["max_hp"] = 100
	enemies[0]["marked"] = 0
	game.set("enemies", enemies)
	game.set("loadout", _empty_loadout())
	game.set("consumable_inventory", [FloorData.consumables()[7].duplicate(true)])
	player_state = game.get("player")
	player_state["hp"] = 100
	player_state["damage_buff"] = 0
	player_state["damage_buff_turns"] = 0
	player_state["status_effects"] = {}
	player_state["weak_turns"] = 0
	player_state["marked_turns"] = 0
	game.get("used_consumables").clear()
	game.set("item_used_this_turn", false)
	var hp_before := int(game.get("enemies")[0]["hp"])
	ConsumableHandler.use(game)
	var hp_after := int(game.get("enemies")[0]["hp"])
	if not _expect(hp_after == hp_before - 30, "Shock Lattice should deal 30 to a Hacked target; before=%d after=%d." % [hp_before, hp_after]):
		return

	var heal_targets: Array = FloorData.encounters()[0]["enemies"].duplicate(true)
	heal_targets[0]["hp"] = 0
	heal_targets[1]["intent"] = {"kind": "heal", "target": 0, "power": 8}
	game.set("enemies", heal_targets)
	EnemyActionExecutor.execute(game, 1)
	if not _expect(int(game.get("enemies")[0]["hp"]) == 0, "Enemy healing must not revive a target at zero HP."):
		return
	game.set("selected_target", 0)
	var heal_effect_context: Dictionary = game.call("_effect_context", "Heal Test")
	if not _expect(EffectExecutor.new().execute([{"type": "heal_target", "amount": 8}], heal_effect_context), "Target-heal effect should execute successfully."):
		return
	if not _expect(int(game.get("enemies")[0]["hp"]) == 0, "The data-driven target-heal effect must not revive a corpse."):
		return
	heal_targets[0]["hp"] = 10
	heal_targets[1]["intent"] = {"kind": "heal", "target": 0, "power": 8}
	game.set("enemies", heal_targets)
	EnemyActionExecutor.execute(game, 1)
	if not _expect(int(game.get("enemies")[0]["hp"]) == 18, "Enemy healing should still affect a living target."):
		return
	heal_effect_context = game.call("_effect_context", "Heal Test")
	if not _expect(EffectExecutor.new().execute([{"type": "heal_target", "amount": 8}], heal_effect_context), "Target-heal effect should execute for a living target."):
		return
	if not _expect(int(game.get("enemies")[0]["hp"]) == 24, "Target-heal effects should clamp living targets to Max HP."):
		return

	game.set("battle_menu", "Hacks")
	var hack_actions: Array = game.call("_actions_for_battle_menu")
	if not _expect(not hack_actions.is_empty() and String(hack_actions[0]["key"]) == "hack", "Hack actions should be in the Hacks submenu."):
		return
	game.set("consumable_inventory", [FloorData.consumables()[0].duplicate(true)])
	game.set("battle_menu", "Consumables")
	var consumable_actions: Array = game.call("_actions_for_battle_menu")
	if not _expect(not consumable_actions.is_empty() and String(consumable_actions[0]["key"]).begins_with("item:"), "Consumables should be listed in their own submenu."):
		return
	if not _expect(not String(consumable_actions[0].get("description", "")).is_empty(), "Consumable submenu entries should expose hover descriptions."):
		return
	game.set("battle_menu", "Abilities")
	var ability_actions: Array = game.call("_actions_for_battle_menu")
	if not _expect(not ability_actions.is_empty() and not String(ability_actions[0].get("description", "")).is_empty(), "Ability submenu entries should expose effect descriptions."):
		return
	for augment in FloorData.augments():
		var augment_details := String(game.call("_augment_tooltip", augment))
		if not _expect(augment_details.contains(String(augment.get("name", ""))), "Augment details should include the augment name."):
			return
		for ability in augment.get("abilities", []):
			for effect in ability.get("effects", []):
				var effect_details := String(game.call("_describe_effects", [effect]))
				if not _expect(not effect_details.is_empty() and not effect_details.contains("full details unavailable"), "Every augment ability effect should have a complete description: %s." % String(effect.get("type", ""))):
					return
		for passive in augment.get("passives", []):
			var passive_details := String(game.call("_passive_tooltip", passive))
			if not _expect(not passive_details.is_empty() and not passive_details.contains("full details unavailable"), "Every augment passive should have a complete description."):
				return
	for consumable in FloorData.consumables():
		var consumable_details := String(game.call("_consumable_tooltip", consumable))
		if not _expect(consumable_details.contains(String(consumable["description"])), "Consumable tooltip should include its authored description."):
			return
		for effect in consumable.get("effects", []):
			var effect_details := String(game.call("_describe_effects", [effect]))
			if not _expect(not effect_details.is_empty() and not effect_details.contains("full details unavailable"), "Every consumable effect should have a complete description: %s." % String(effect.get("type", ""))):
				return
	for echo in FloorData.echoes():
		var echo_details := String(game.call("_echo_tooltip", echo))
		if not _expect(echo_details.contains(String(echo["description"])) and echo_details.contains("Trigger:"), "Echo tooltip should include its description and trigger."):
			return
		for effect in echo.get("effects", []):
			var effect_details := String(game.call("_describe_effects", [effect]))
			if not _expect(not effect_details.is_empty() and not effect_details.contains("full details unavailable"), "Every Echo effect should have a complete description: %s." % String(effect.get("type", ""))):
				return
	game.set("consumable_inventory", [FloorData.consumables()[0].duplicate(true)])
	game.set("battle_menu", "Consumables")
	var battle_consumable_actions: Array = game.call("_actions_for_battle_menu")
	if not _expect(not battle_consumable_actions.is_empty() and String(battle_consumable_actions[0].get("description", "")).contains("Heal 15% of Max HP"), "Battle consumable actions should show authored prose and full effect details."):
		return
	var intent_description := String(game.call("_describe_enemy_intent", {"kind": "multi", "label": "Coronation Lash", "damage": 7, "hits": 3}))
	if not _expect(intent_description.contains("7 damage per hit") and intent_description.contains("3 hits"), "Multi-hit enemy intents should describe hit count and damage."):
		return

	var clarity: Dictionary = {}
	var meat_hook: Dictionary = {}
	var iron_will: Dictionary = {}
	var blackout_harness: Dictionary = {}
	for augment in FloorData.augments():
		match String(augment["name"]):
			"Burnout Goggles":
				clarity = augment
			"Pulse-Bound Gauntlet":
				meat_hook = augment
			"Iron Will Plating":
				iron_will = augment
			"Blackout Harness":
				blackout_harness = augment
	game.set("loadout", _empty_loadout())
	game.get("loadout")["Head"] = clarity.duplicate(true)
	game.set("enemies", FloorData.encounters()[0]["enemies"].duplicate(true))
	game.set("selected_target", 0)
	player_state = game.get("player")
	player_state["hp"] = 49
	player_state["max_hp"] = 100
	player_state["base_max_hp"] = 100
	player_state["focus"] = 3
	game.set("pending_focus", 0)
	game.get("cooldowns").clear()
	if not _expect(CombatActionHandler.perform(game, "augment:Head:0"), "Clarity Under Fire should resolve below 50% HP."):
		return
	if not _expect(int(player_state["focus"]) == 4 and int(game.get("pending_focus")) == 1, "Clarity should grant one Focus now and one next turn."):
		return
	game.call("_begin_player_turn")
	if not _expect(int(player_state["focus"]) == 4, "Clarity's second Focus should be granted at the next turn refresh."):
		return
	player_state["hp"] = 50
	player_state["focus"] = 3
	game.set("pending_focus", 0)
	game.get("cooldowns").clear()
	if not _expect(CombatActionHandler.perform(game, "augment:Head:0"), "Clarity should remain activatable at 50% HP."):
		return
	if not _expect(int(player_state["focus"]) == 3 and int(game.get("pending_focus")) == 0, "Clarity should not grant Focus at or above 50% HP."):
		return

	game.set("loadout", _empty_loadout())
	game.get("loadout")["Left Arm"] = meat_hook.duplicate(true)
	game.set("enemies", FloorData.encounters()[0]["enemies"].duplicate(true))
	game.get("enemies")[0]["hp"] = 10
	player_state["hp"] = 60
	game.get("cooldowns").clear()
	if not _expect(CombatActionHandler.perform(game, "augment:Left Arm:0"), "Meat Hook should resolve against a target below 50% HP."):
		return
	if not _expect(int(player_state["hp"]) == 64, "Meat Hook should heal its caster for 4 HP when its target was below 50% HP."):
		return
	game.get("enemies")[0]["hp"] = 15
	player_state["hp"] = 60
	game.get("cooldowns").clear()
	if not _expect(CombatActionHandler.perform(game, "augment:Left Arm:0"), "Meat Hook should resolve against a target at or above 50% HP."):
		return
	if not _expect(int(player_state["hp"]) == 60, "Meat Hook should not heal when its target was at or above 50% HP."):
		return

	game.set("loadout", _empty_loadout())
	game.get("loadout")["Torso"] = iron_will.duplicate(true)
	game.set("battle_menu", "Overdrive / Herculean")
	player_state["base_max_hp"] = 100
	player_state["max_hp"] = 115
	player_state["hp"] = 115
	player_state["focus"] = 100
	var herculean_actions: Array = game.call("_actions_for_battle_menu")
	var herculean_enabled := false
	for action in herculean_actions:
		if String(action["key"]) == "augment:Torso:2":
			herculean_enabled = bool(action["enabled"])
	if not _expect(not herculean_enabled, "Herculean abilities should remain locked below the required Max HP increase."):
		return
	if not _expect(not CombatActionHandler.perform(game, "augment:Torso:2"), "The action handler must reject a locked Herculean ability."):
		return
	player_state["max_hp"] = 120
	player_state["hp"] = 120
	if not _expect(CombatActionHandler.perform(game, "augment:Torso:2"), "Herculean abilities should unlock at the required Max HP increase."):
		return

	game.set("loadout", {
		"Head": {"softcap": 18},
		"Torso": blackout_harness.duplicate(true),
		"Left Arm": {"softcap": 18},
		"Left Leg": {"softcap": 18},
		"Right Arm": {},
		"Right Leg": {},
		"Core": {},
		"Extra 1": {},
		"Extra 2": {},
		"Extra 3": {},
	})
	player_state["max_hp"] = 40
	player_state["hp"] = 40
	game.set("battle_menu", "Overdrive / Herculean")
	game.get("cooldowns").clear()
	var overdrive_actions: Array = game.call("_actions_for_battle_menu")
	var overdrive_enabled := false
	for action in overdrive_actions:
		if String(action["key"]) == "augment:Torso:2":
			overdrive_enabled = bool(action["enabled"])
	if not _expect(overdrive_enabled, "An Overdrive ability should unlock at 60% equipped softcap."):
		return
	if not _expect(int(game.call("_overdrive_damage_bonus_percent")) == 0 and int(game.call("_overdrive_misfire_chance")) == 0, "At 60% softcap, Overdrive should unlock without bonus damage or misfire risk."):
		return
	game.set("enemies", FloorData.encounters()[0]["enemies"].duplicate(true))
	game.get("enemies")[0]["hp"] = 100
	game.get("enemies")[0]["hacked"] = 1
	game.get("enemies")[1]["hp"] = 100
	game.get("cooldowns").clear()
	if not _expect(CombatActionHandler.perform(game, "augment:Torso:2"), "Signal Blackout should execute once Overdrive is unlocked."):
		return
	if not _expect(int(game.get("enemies")[0]["hp"]) == 70 and int(game.get("enemies")[1]["hp"]) == 80, "Signal Blackout should deal base damage at 60% softcap and retain its Hacked-target bonus."):
		return
	game.get("loadout")["Extra 1"]["softcap"] = 1
	if not _expect(int(game.call("_overdrive_damage_bonus_percent")) == 4 and int(game.call("_overdrive_misfire_chance")) == 0, "Overdrive damage should start scaling at 61% softcap, before misfire risk."):
		return
	game.get("loadout")["Extra 1"]["softcap"] = 3
	if not _expect(int(game.call("_overdrive_damage_bonus_percent")) == 12 and int(game.call("_overdrive_misfire_chance")) == 7, "At 63% softcap, Overdrive should gain 12% bonus damage and 7 points of misfire chance."):
		return

	game.set("loadout", _empty_loadout())
	game.get("loadout")["Left Arm"] = {}
	player_state["base_max_hp"] = 100
	player_state["max_hp"] = 100
	player_state["hp"] = 100
	game.get("augment_inventory").clear()
	var jammer: Dictionary = {}
	var meat_crown: Dictionary = {}
	for augment in FloorData.augments():
		if String(augment["name"]) == "Jury-Rigged Signal Jammer":
			jammer = augment
		elif String(augment["name"]) == "Meat Crown Implant":
			meat_crown = augment
	game.call("_carry_augment", jammer, false, "Head")
	if not _expect(int(player_state["max_hp"]) == 96, "Four percent softcap should reduce available Max HP by four percent while equipped."):
		return
	game.call("_equip_augment_into_slot", meat_crown, "Head", true)
	if not _expect(int(player_state["max_hp"]) == 105, "Replacing a softcap augment should restore its HP cost and apply the new Max HP bonus."):
		return
	if not _expect(game.get("augment_inventory").size() == 1, "Replacing an augment should preserve it in unequipped inventory."):
		return
	var augment_tooltip := String(game.call("_augment_tooltip", jammer))
	if not _expect(augment_tooltip.contains("Meat Crown Implant"), "Augment hover details should identify the equipped augment in compatible slots."):
		return
	game.call("_open_inventory")
	if not _expect(String(game.get("state")) == "inventory", "Inventory should open without leaving the prior run state."):
		return
	var inventory: Dictionary = game.get("inventory_container")
	if not _expect(inventory.has("augments") and inventory.has("consumables") and inventory.has("echoes"), "The player inventory container should expose augments, consumables, and Echoes."):
		return
	if not _expect(str(game.call("_equipped_inventory_entries")[0]).contains("Meat Crown Implant"), "Inventory should list equipped augments."):
		return
	if not _expect(game.call("_augment_inventory_entries").size() == 1, "Inventory should list replaced augments as unequipped."):
		return
	game.set("loadout", _empty_loadout())
	game.get("loadout")["Left Arm"] = FloorData.augments()[0].duplicate(true)
	game.set("augment_inventory", [FloorData.augments()[1].duplicate(true)])
	game.set("consumable_inventory", [FloorData.consumables()[0].duplicate(true)])
	game.set("echo_inventory", [FloorData.echoes()[0].duplicate(true)])
	game.call("_draw_inventory_ui")
	var equipped_augment_label := _find_label_with_text(game, "Jury-Rigged Exo-Arm")
	var carried_augment_label := _find_label_with_text(game, "Rusted Sidearm")
	var consumable_label := _find_label_with_text(game, "Nanite Injection Vial")
	var echo_label := _find_label_with_text(game, "Echo of Steady Pulse")
	if not _expect(
		equipped_augment_label != null and equipped_augment_label.tooltip_text.contains("Passive:")
		and carried_augment_label != null and carried_augment_label.tooltip_text.contains("Last Shot")
		and consumable_label != null and consumable_label.tooltip_text.contains("Heal 15% of Max HP")
		and echo_label != null and echo_label.tooltip_text.contains("Trigger:"),
		"Equipped/unequipped augment, consumable, and Echo inventory entries should all expose full hover details."
	):
		return
	game.call("_close_inventory")
	var event_node := {"type": "event", "title": "Fractured Hallway"}
	if not _expect(String(game.call("_map_node_label", event_node)).contains("?") and not String(game.call("_map_node_label", event_node)).contains("Fractured"), "Random encounter map labels should hide their names behind a question mark."):
		return

	if not _expect(game.get("loadout").size() == 10, "A new loadout should include seven body slots and three extra slots."):
		return
	var common_arm: Dictionary = FloorData.augments()[0]
	if not _expect(bool(game.call("_augment_fits_slot", common_arm, "Right Arm")) and not bool(game.call("_augment_fits_slot", common_arm, "Core")), "Generic Arm augments should fit either arm but not unrelated body slots."):
		return
	var active_only_augment := {
		"slot": "Head",
		"abilities": [{"name": "Only Active", "effects": [{"type": "damage", "amount": 1}]}],
	}
	if not _expect(not bool(game.call("_augment_can_use_slot", active_only_augment, "Extra 1")), "An augment without a passive or Overdrive must not fit an extra slot."):
		return
	game.set("loadout", _empty_loadout())
	game.get("augment_inventory").clear()
	game.call("_carry_augment", common_arm)
	if not _expect(not game.get("loadout")["Left Arm"].is_empty(), "An augment should fit a compatible empty body slot for free."):
		return
	game.set("loadout", _empty_loadout())
	game.get("loadout")["Extra 1"] = common_arm.duplicate(true)
	if not _expect(not CombatActionHandler.perform(game, "augment:Extra 1:0"), "Extra slots must not grant regular active abilities."):
		return

	game.set("state", "event")
	game.set("current_node", {"connections": []})
	game.call("_resolve_event_choice", "rift")
	if not _expect(bool(game.call("_has_echo", "Echo of the Shattered Gate")), "The Fractured Hallway should offer its unique Echo."):
		return
	game.set("state", "event")
	game.call("_resolve_event_choice", "fleshmonger")
	if not _expect(bool(game.call("_has_echo", "Echo of the Fleshmonger")), "The Echoing Guest Wing should offer its unique Echo."):
		return
	game.set("current_boss", {"type": "boss_concierge"})
	if not _expect(String(game.call("_boss_echo_drop")["name"]) == "Echo of Rusted Glory", "The Concierge should drop its unique Echo."):
		return
	game.set("current_boss", {"type": "boss_challenger"})
	if not _expect(String(game.call("_boss_echo_drop")["name"]) == "Echo of Overdrive's Shadow", "The Challenger should drop its unique Echo."):
		return

	player_state["status_effects"] = {}
	player_state["weak_turns"] = 2
	player_state["marked_turns"] = 1
	player_state["viral_percent"] = 0.03
	player_state["turn_end_damage"] = 4
	var debuffs: Array = game.call("_active_player_debuffs")
	if not _expect(debuffs.size() == 4, "All active player debuffs should be represented as hoverable statuses."):
		return
	var debuff_tooltips: PackedStringArray = []
	for debuff in debuffs:
		debuff_tooltips.append(String(debuff["description"]))
	if not _expect(debuff_tooltips[0].contains("5% less damage") and debuff_tooltips[1].contains("30% more incoming") and debuff_tooltips[2].contains("ignoring Block") and debuff_tooltips[3].contains("end of your turn"), "Debuff tooltips should explain the actual combat effects."):
		return
	var enemy_status_tooltip := String(game.call("_describe_enemy_status", {"hacked": 2, "marked": 1, "burn": 3, "block": 4}))
	if not _expect(enemy_status_tooltip.contains("Hacked") and enemy_status_tooltip.contains("25% more damage") and enemy_status_tooltip.contains("loses 3 HP"), "Enemy status tooltips should describe their applied effects."):
		return
	for status_name in StatusEffectHandler.status_names():
		if not _expect(not StatusEffectHandler.glossary_definition(status_name).is_empty(), "Every registered status should have a glossary definition: %s." % status_name):
			return
	player_state["weak_turns"] = 0
	player_state["marked_turns"] = 0
	player_state["viral_percent"] = 0.0
	player_state["turn_end_damage"] = 0
	player_state["status_effects"] = {}
	StatusEffectHandler.apply_to_actor(player_state, "time_fracture", 1)
	StatusEffectHandler.apply_to_actor(player_state, "gospel_marked", 2, 2)
	StatusEffectHandler.tick_status_durations(player_state)
	var focus_statuses: Array = game.call("_active_player_debuffs")
	var time_fracture_description := ""
	var gospel_marked_description := ""
	for status in focus_statuses:
		match String(status.get("label", "")):
			"TIME FRACTURE · 1":
				time_fracture_description = String(status.get("description", ""))
			"GOSPEL MARKED · 2":
				gospel_marked_description = String(status.get("description", ""))
	if not _expect(
		time_fracture_description.contains("next action is skipped")
		and time_fracture_description.contains("without spending Focus")
		and gospel_marked_description.contains("25% more attack damage")
		and gospel_marked_description.contains("30% more incoming damage")
		and gospel_marked_description.contains("2 stack(s), 2 turn(s) remaining"),
		"Time Fracture and Gospel Marked descriptions should explain their effects and current duration."
	):
		return
	game.call("_draw_player_debuffs")
	var status_flow: HFlowContainer
	for child in game.get_children():
		if child is HFlowContainer:
			status_flow = child
	if not _expect(status_flow != null, "Player status indicators should be present in the combat HUD."):
		return
	var time_fracture_hovered := false
	var gospel_marked_hovered := false
	for child in status_flow.get_children():
		if not child is Label:
			continue
		if String(child.text) == "TIME FRACTURE · 1":
			time_fracture_hovered = String(child.tooltip_text).contains("next action is skipped")
		elif String(child.text) == "GOSPEL MARKED · 2":
			gospel_marked_hovered = String(child.tooltip_text).contains("25% more attack damage") and String(child.tooltip_text).contains("30% more incoming damage")
	if not _expect(time_fracture_hovered and gospel_marked_hovered, "Both combat status indicators should expose their full descriptions on hover."):
		return
	game.call("_register_hover_tooltips")
	var pinned_status_label := _find_label_with_text(status_flow, "GOSPEL MARKED")
	if not _expect(
		pinned_status_label != null
		and pinned_status_label.tooltip_text.is_empty()
		and pinned_status_label.has_meta("hover_tooltip_text"),
		"Status hover text should be routed through the custom tooltip layer."
	):
		return
	game.call("_on_hover_tooltip_entered", pinned_status_label)
	var tooltip_body: RichTextLabel = game.get("hover_tooltip_body")
	var tooltip_definition: Label = game.get("hover_tooltip_definition")
	if not _expect(
		bool(game.get("hover_tooltip_panel").visible)
		and tooltip_body.get_parsed_text().contains("30% more incoming damage")
		and tooltip_body.get_parsed_text().contains("Gospel Marked"),
		"Hovering a status should open its full tooltip with glossary keywords."
	):
		return
	game.call("_on_hover_tooltip_keyword_entered", "status:burn")
	if not _expect(tooltip_definition.visible and tooltip_definition.text.contains("Burn:"), "Hovering a status keyword should reveal its glossary definition."):
		return
	game.call("_on_hover_tooltip_keyword_entered", "status:debuff")
	if not _expect(tooltip_definition.text.contains("negative effect"), "Generic buff/debuff vocabulary should also have glossary definitions."):
		return
	var pin_event := InputEventMouseButton.new()
	pin_event.button_index = MOUSE_BUTTON_RIGHT
	pin_event.pressed = true
	game.call("_input", pin_event)
	if not _expect(bool(game.get("hover_tooltip_pinned")), "Holding the right mouse button over a tooltip should pin it."):
		return
	game.call("_on_hover_tooltip_exited", pinned_status_label)
	if not _expect(bool(game.get("hover_tooltip_panel").visible), "A pinned tooltip should stay open after the pointer leaves its source."):
		return
	pin_event.pressed = false
	game.call("_input", pin_event)
	if not _expect(not bool(game.get("hover_tooltip_pinned")) and not bool(game.get("hover_tooltip_panel").visible), "Releasing the right mouse button should release and dismiss a tooltip after leaving its source."):
		return
	player_state["status_effects"] = {}
	player_state["weak_turns"] = 0
	player_state["marked_turns"] = 0
	var status_enemy: Dictionary = FloorData.encounters()[0]["enemies"][0].duplicate(true)
	StatusEffectHandler.apply_to_actor(player_state, "fleshrot", 3, 2)
	player_state["hp"] = 100
	player_state["max_hp"] = 100
	player_state["temporary_hp"] = 0
	player_state["block"] = 0
	StatusEffectHandler.tick_turn_start(game, player_state, true)
	if not _expect(int(player_state["hp"]) == 94, "Fleshrot should deal 3% current HP per stack at turn start."):
		return
	var stack_test_actor := {"status_effects": {}}
	StatusEffectHandler.apply_to_actor(stack_test_actor, "fleshrot", 3, 9999)
	StatusEffectHandler.apply_to_actor(stack_test_actor, "fleshrot", 3, 1)
	if not _expect(StatusEffectHandler.stacks(stack_test_actor, "fleshrot") == 9999, "Statuses should stack up to 9999 without exceeding the cap."):
		return
	StatusEffectHandler.tick_status_durations(stack_test_actor)
	if not _expect(
		int(stack_test_actor["status_effects"]["fleshrot"]["duration"]) == 3
		and not bool(stack_test_actor["status_effects"]["fleshrot"].get("skip_next_tick", true)),
		"A newly applied status should survive its first duration tick, then tick normally on later turns."
	):
		return
	StatusEffectHandler.apply_to_actor(player_state, "fractured", 3, 2)
	if not _expect(StatusEffectHandler.modify_outgoing_damage(player_state, status_enemy, 100) == 90, "Fractured should reduce outgoing damage by 5% per stack."):
		return
	StatusEffectHandler.apply_to_actor(status_enemy, "shellcracked", 2, 2)
	if not _expect(StatusEffectHandler.modify_incoming_damage(status_enemy, 100) == 124, "Shellcracked should increase damage taken by 12% per stack."):
		return
	player_state["status_effects"] = {}
	player_state["focus"] = 3
	StatusEffectHandler.apply_to_actor(player_state, "time_fracture", 1)
	if not _expect(CombatActionHandler.perform(game, "punch") and int(player_state["focus"]) == 3, "Time Fracture should consume the next action without spending Focus."):
		return
	StatusEffectHandler.apply_to_actor(player_state, "time_burn", 1)
	player_state["hp"] = 100
	if not _expect(StatusEffectHandler.resolve_player_turn_start(game) and int(player_state["hp"]) == 75, "Time Burn should skip the turn and remove 25% current HP at turn start."):
		return
	player_state["status_effects"] = {}
	player_state["hp"] = 100

	game.set("echo_inventory", [])
	game.set("current_node", {"type": "elite"})
	game.call("_build_reward_container")
	var elite_echoes: Array = game.get("reward_container").get("echoes", [])
	if not _expect(elite_echoes.size() == 1 and not bool(elite_echoes[0].get("unique", false)), "Every elite reward should include a general-pool Echo."):
		return

	var echoes: Array = game.get("echo_inventory")
	echoes.clear()
	var overheat := {}
	var forgotten := {}
	var fleshmonger := {}
	for echo in FloorData.echoes():
		match String(echo["name"]):
			"Echo of Overheat Sparks":
				overheat = echo
			"Echo of the Forgotten Directive":
				forgotten = echo
			"Echo of the Fleshmonger":
				fleshmonger = echo
	game.call("_acquire_echo", overheat)
	game.call("_acquire_echo", overheat)
	if not _expect(echoes.size() == 1, "An Echo should only be acquired once."):
		return
	game.set("enemies", FloorData.encounters()[0]["enemies"].duplicate(true))
	game.get("enemies")[0]["hp"] = 100
	game.set("selected_target", 0)
	game.set("loadout", _empty_loadout())
	player_state["focus"] = 3
	game.get("echo_turn_state").clear()
	if not _expect(CombatActionHandler.perform(game, "punch"), "Overheat Sparks test attack should resolve."):
		return
	if not _expect(int(game.get("enemies")[0]["hp"]) == 94, "Overheat Sparks should add 20% damage to the first attack each turn."):
		return
	game.set("echo_inventory", [forgotten.duplicate(true)])
	game.set("loadout", _empty_loadout())
	game.get("loadout")["Head"] = {
		"abilities": [{
			"name": "Costly Test Hack",
			"cost": 2,
			"cooldown": 0,
			"effects": [{"type": "apply_status", "status": "hacked", "duration": 1}],
		}],
	}
	game.get("echo_turn_state").clear()
	player_state["focus"] = 0
	if not _expect(not CombatActionHandler.perform(game, "augment:Head:0"), "A Hack should fail when its discounted cost still exceeds available Focus."):
		return
	if not _expect(not bool(game.get("echo_turn_state").get("forgotten_directive_used", false)), "Failed Hacking must not consume the once-per-turn cost discount."):
		return
	game.set("loadout", _empty_loadout())
	player_state["focus"] = 1
	if not _expect(CombatActionHandler.perform(game, "hack"), "The first Hack should use the Forgotten Directive discount."):
		return
	if not _expect(int(game.get("player")["focus"]) == 1, "The discounted Hack should cost zero Focus."):
		return
	game.set("echo_inventory", [fleshmonger.duplicate(true)])
	player_state["hp"] = 98
	player_state["max_hp"] = 100
	game.call("_heal", 8)
	if not _expect(int(player_state["temporary_hp"]) == 3, "Fleshmonger should convert half of overhealing into temporary HP."):
		return

	game.set("state", "shop")
	game.set("loadout", _empty_loadout())
	game.get("loadout")["Left Arm"] = common_arm.duplicate(true)
	game.get("augment_inventory").clear()
	game.get("augment_inventory").append(FloorData.augments()[1].duplicate(true))
	player_state["nanites"] = 500
	game.set("vendor_removals_this_run", 0)
	var replacement_selector := OptionButton.new()
	replacement_selector.add_item("replacement")
	replacement_selector.set_item_id(0, 0)
	game.call("_replace_augment_at_vendor", "Left Arm", replacement_selector)
	replacement_selector.free()
	if not _expect(String(game.get("loadout")["Left Arm"]["name"]) == String(FloorData.augments()[1]["name"]), "Vendor replacement should equip the selected augment."):
		return
	if not _expect(int(player_state["nanites"]) == 450 and int(game.get("vendor_removals_this_run")) == 1, "First vendor replacement should cost 50 Nanites."):
		return
	if not _expect(game.get("augment_inventory").size() == 1, "Vendor replacement should preserve the displaced augment in inventory."):
		return
	game.call("_remove_augment_at_vendor", "Left Arm")
	if not _expect(int(player_state["nanites"]) == 375 and game.get("loadout")["Left Arm"].is_empty(), "The second vendor service should cost 75 Nanites and remove the augment."):
		return
	player_state["nanites"] = 10000
	game.call("_generate_shop_stock")
	if not _expect(game.get("shop_augment_stock").size() == 2 and game.get("shop_echo_stock").size() == 2 and game.get("shop_consumable_stock").size() == 3, "The trader should generate stock in the expected categories."):
		return
	var shop_categories := [
		{"tab": "Augments", "stock_key": "shop_augment_stock", "tooltip_method": "_augment_tooltip"},
		{"tab": "Echoes", "stock_key": "shop_echo_stock", "tooltip_method": "_echo_tooltip"},
		{"tab": "Consumables", "stock_key": "shop_consumable_stock", "tooltip_method": "_consumable_tooltip"},
	]
	for category in shop_categories:
		game.set("shop_tab", category["tab"])
		game.call("_draw_vendor_stock")
		var stock: Array = game.get(category["stock_key"])
		var stock_item: Dictionary = stock[0]["item"]
		var expected_tooltip := String(game.call(category["tooltip_method"], stock_item))
		var stock_label := _find_label_with_text_and_tooltip(game, String(stock_item.get("name", "")), expected_tooltip)
		if not _expect(stock_label != null, "Vendor %s stock should expose the complete item tooltip." % String(category["tab"])):
			return
	game.call("_refresh_ui")
	var inventory_augment_count: int = game.get("augment_inventory").size()
	game.call("_purchase_shop_stock", "Augments", 0)
	if not _expect(game.get("augment_inventory").size() == inventory_augment_count + 1, "Purchased augments should enter unequipped inventory."):
		return
	var echo_count: int = game.get("echo_inventory").size()
	game.call("_purchase_shop_stock", "Echoes", 0)
	if not _expect(game.get("echo_inventory").size() == echo_count + 1, "Purchased Echoes should be acquired automatically."):
		return
	var consumable_count: int = game.get("consumable_inventory").size()
	game.call("_purchase_shop_stock", "Consumables", 0)
	if not _expect(game.get("consumable_inventory").size() == consumable_count + 1, "Purchased consumables should enter the run inventory."):
		return
	game.get("loadout")["Head"] = FloorData.augments()[3].duplicate(true)
	game.call("_set_shop_tab", "Loadout")
	if not _expect(String(game.get("shop_tab")) == "Loadout", "The vendor loadout service tab should open and render."):
		return

	game.free()
	print("Combat architecture smoke test passed: data-driven effects, 10-slot loadout, vendor fees, Echo triggers, Focus duration, healing, and inventory descriptions.")
	quit()


func _expect(condition: bool, message: String) -> bool:
	if not condition:
		print("FAILED: " + message)
		push_error(message)
		quit(1)
		return false
	return true


func _empty_loadout() -> Dictionary:
	return {
		"Head": {},
		"Torso": {},
		"Left Arm": {},
		"Right Arm": {},
		"Left Leg": {},
		"Right Leg": {},
		"Core": {},
		"Extra 1": {},
		"Extra 2": {},
		"Extra 3": {},
	}


func _find_augment(augment_name: String) -> Dictionary:
	for augment in FloorData.augments():
		if String(augment.get("name", "")) == augment_name:
			return augment
	return {}


func _find_label_with_text(node: Node, needle: String) -> Label:
	if node is Label and String((node as Label).text).contains(needle):
		return node as Label
	for child in node.get_children():
		var match_label := _find_label_with_text(child, needle)
		if match_label != null:
			return match_label
	return null


func _find_label_with_text_and_tooltip(node: Node, needle: String, expected_tooltip: String) -> Label:
	if node is Label:
		var label := node as Label
		if String(label.text).contains(needle) and label.tooltip_text == expected_tooltip:
			return label
	for child in node.get_children():
		var match_label := _find_label_with_text_and_tooltip(child, needle, expected_tooltip)
		if match_label != null:
			return match_label
	return null


func _run_augment_balance_case(
	game: Control,
	augment_name: String,
	ability_name: String,
	expected_damage: int,
	damage_all: bool,
	expected_player_hp: int
) -> bool:
	var augment: Dictionary = {}
	for item in FloorData.augments():
		if String(item.get("name", "")) == augment_name:
			augment = item.duplicate(true)
			break
	if not _expect(not augment.is_empty(), "Balance test augment should exist: %s." % augment_name):
		return false
	var slot := String(augment["slot"])
	if slot == "Arm":
		slot = "Left Arm"
	elif slot in ["Leg", "Legs"]:
		slot = "Left Leg"
	var ability_index := -1
	for index in range(augment["abilities"].size()):
		if String(augment["abilities"][index].get("name", "")) == ability_name:
			ability_index = index
			break
	if not _expect(ability_index >= 0, "Balance test ability should exist: %s." % ability_name):
		return false
	var loadout := _empty_loadout()
	loadout[slot] = augment
	game.set("loadout", loadout)
	var enemies: Array = FloorData.encounters()[0]["enemies"].duplicate(true)
	for enemy in enemies:
		enemy["max_hp"] = 100
		enemy["hp"] = 100
		enemy["block"] = 0
		enemy["status_effects"] = {}
	game.set("enemies", enemies)
	game.set("selected_target", 0)
	var player: Dictionary = game.get("player")
	player["max_hp"] = 100
	player["hp"] = 100
	player["focus"] = 3
	player["damage_buff"] = 0
	player["damage_buff_turns"] = 0
	player["weak_turns"] = 0
	player["marked_turns"] = 0
	player["status_effects"] = {}
	game.get("cooldowns").clear()
	var action_key := "augment:%s:%d" % [slot, ability_index]
	if not _expect(CombatActionHandler.perform(game, action_key), "%s should execute for its balance check." % ability_name):
		return false
	var final_enemies: Array = game.get("enemies")
	var damage_count := final_enemies.size() if damage_all else 1
	for index in range(damage_count):
		if not _expect(
			int(final_enemies[index]["hp"]) == 100 - expected_damage,
			"%s should deal %d damage to target %d." % [ability_name, expected_damage, index]
		):
			return false
	if not _expect(int(player["hp"]) == expected_player_hp, "%s should retain its authored self-damage cost." % ability_name):
		return false
	return true
