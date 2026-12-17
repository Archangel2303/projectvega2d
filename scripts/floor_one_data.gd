extends RefCounted


static func make_enemy(enemy_name: String, enemy_type: String, hp: int, damage: int, color: Color) -> Dictionary:
	return {
		"name": enemy_name,
		"type": enemy_type,
		"hp": hp,
		"max_hp": hp,
		"damage": damage,
		"block": 0,
		"intent": {},
		"color": color,
		"chrome": enemy_type in ["bellhop", "butler", "boss_concierge", "boss_challenger", "boss_matron", "boss_choir"],
		"hacked": 0,
		"burn": 0,
		"weak": 0,
		"marked": 0,
		"status_effects": {},
	}


static func encounters() -> Array:
	return [
		{
			"title": "Luxury Checkpoint",
			"kind": "combat",
			"enemies": [
				make_enemy("Chrome Bellhop", "bellhop", 24, 6, Color("#f0ad55")),
				make_enemy("Spa Attendant", "attendant", 20, 4, Color("#67b7a5")),
			],
		},
		{
			"title": "Cracked Promenade",
			"kind": "combat",
			"enemies": [
				make_enemy("Mascot Construct", "mascot", 40, 5, Color("#df755e")),
				make_enemy("Choir Drone", "drone", 18, 4, Color("#9b82d4")),
			],
		},
		{
			"title": "Chrome Butler",
			"kind": "elite",
			"enemies": [
				make_enemy("Chrome Butler", "butler", 120, 16, Color("#dcb972")),
			],
		},
		{
			"title": "Collapsed Bathhouse",
			"kind": "combat",
			"enemies": [
				make_enemy("Echo-Tainted Staff", "staff", 28, 7, Color("#7d9bb8")),
				make_enemy("Chrome Bellhop", "bellhop", 24, 6, Color("#f0ad55")),
			],
		},
		{
			"title": "Ritualist's Procession",
			"kind": "combat",
			"enemies": [
				make_enemy("Ritualist Cultist", "ritualist", 28, 6, Color("#9b82d4")),
				make_enemy("Rotting Spa Attendant", "attendant", 20, 4, Color("#67b7a5")),
			],
		},
		{
			"title": "Rotborn Treatment Ward",
			"kind": "combat",
			"enemies": [
				make_enemy("Rotborn Patient", "rotborn", 30, 5, Color("#91a878")),
				make_enemy("Maintenance Drone", "maintenance_drone", 24, 7, Color("#86abc4")),
			],
		},
		{
			"title": "The Attendant's Swarm",
			"kind": "combat",
			"enemies": [
				make_enemy("Rotting Spa Attendant", "attendant", 20, 4, Color("#67b7a5")),
				make_enemy("Janitor Swarm", "janitor", 15, 5, Color("#d28a63")),
				make_enemy("Janitor Swarm", "janitor", 15, 5, Color("#d28a63")),
				make_enemy("Janitor Swarm", "janitor", 15, 5, Color("#d28a63")),
			],
		},
		{
			"title": "Choir in the Hall",
			"kind": "combat",
			"enemies": [
				make_enemy("Choir Drone", "drone", 18, 4, Color("#9b82d4")),
				make_enemy("Echo-Tainted Staff", "staff", 28, 7, Color("#7d9bb8")),
			],
		},
		{
			"title": "The Rusted Welcome",
			"kind": "combat",
			"enemies": [
				make_enemy("Mascot Construct", "mascot", 40, 5, Color("#df755e")),
				make_enemy("Rotborn Patient", "rotborn", 30, 5, Color("#91a878")),
				make_enemy("Choir Drone", "drone", 18, 4, Color("#9b82d4")),
			],
		},
	]


static func base_actions() -> Dictionary:
	return {
		"punch": {
			"name": "Punch",
			"cost": 1,
			"effects": [{"type": "damage", "amount": 5, "target": "selected"}],
		},
		"block": {
			"name": "Block",
			"cost": 1,
			"effects": [{"type": "block", "amount": 7}],
		},
		"hack": {
			"name": "Scrap Hack",
			"cost": 1,
			"effects": [
				{"type": "damage", "amount": 3, "target": "selected"},
				{"type": "apply_status", "status": "hacked", "duration": 2, "target": "selected"},
			],
		},
	}


static func augments() -> Array:
	var records := [
		{
			"name": "Jury-Rigged Exo-Arm",
			"slot": "Arm",
			"rarity": "Common",
			"archetype": "Meatbag",
			"brand": "Unassigned",
			"extra": "At less than 50% HP, deal +10% damage.",
			"softcap": 5,
			"passives": [
				{"trigger": "damage", "effects": [{"type": "damage_bonus_percent", "amount": 10, "condition": {"actor_hp_below": 50}}]},
			],
			"abilities": [
				_ability("Scrap Bash", 1, 1, [
					{"type": "damage", "amount": 10, "target": "selected"},
					{"type": "damage", "amount": 5, "target": "selected", "condition": {"target_hp_below": 50, "before_action": true}},
				]),
				_ability("Welded Guard", 1, 2, [
					{"type": "block", "amount": 12},
					{"type": "self_damage", "amount": 3},
				]),
			],
		},
		{
			"name": "Rusted Sidearm",
			"slot": "Arm",
			"rarity": "Common",
			"archetype": "Meatbag",
			"brand": "Unassigned",
			"extra": "Deal +10% damage while below 50% HP.",
			"softcap": 4,
			"passives": [
				{"trigger": "damage", "effects": [{"type": "damage_bonus_percent", "amount": 10, "condition": {"actor_hp_below": 50}}]},
			],
			"abilities": [
				_ability("Last Shot", 1, 1, [
					{"type": "damage", "amount": 10, "target": "selected"},
					{"type": "damage", "amount": 5, "target": "selected", "condition": {"actor_hp_below": 50}},
				]),
				_ability("Desperate Reload", 0, 3, [
					{"type": "focus", "amount": 1, "timing": "next_turn"},
					{"type": "self_damage", "amount": 5},
				]),
			],
		},
		{
			"name": "Jury-Rigged Exosleeve",
			"slot": "Torso",
			"rarity": "Common",
			"archetype": "Meatbag",
			"brand": "Unassigned",
			"extra": "+8 Max HP.",
			"max_hp_bonus": 8,
			"softcap": 4,
			"abilities": [
				_ability("Adrenal Surge", 1, 3, [
					{"type": "damage_buff", "amount": 20, "duration": 2},
					{"type": "self_damage", "amount": 5},
				]),
				_ability("Patchwork Guard", 0, 2, [{"type": "block", "amount": 8}]),
			],
		},
		{
			"name": "Burnout Goggles",
			"slot": "Head",
			"rarity": "Common",
			"archetype": "Meatbag",
			"brand": "Unassigned",
			"extra": "+5% critical chance below 50% HP.",
			"softcap": 5,
			"passives": [
				{"trigger": "damage", "effects": [{"type": "crit_chance_percent", "amount": 5, "condition": {"actor_hp_below": 50}}]},
			],
			"abilities": [
				_ability("Clarity Under Fire", 0, 3, [
					{"type": "focus", "amount": 1, "duration": 2, "condition": {"actor_hp_below": 50}},
				]),
				_ability("Bloodshot Glare", 1, 2, [
					{"type": "damage", "amount": 8, "target": "all"},
					{"type": "self_damage", "amount": 4},
				]),
			],
		},
		{
			"name": "Rusted Runner Boots",
			"slot": "Legs",
			"rarity": "Rare",
			"archetype": "Meatbag",
			"brand": "Unassigned",
			"extra": "+10% damage while below 50% HP.",
			"softcap": 7,
			"passives": [
				{"trigger": "damage", "effects": [{"type": "damage_bonus_percent", "amount": 10, "condition": {"actor_hp_below": 50}}]},
			],
			"abilities": [
				_ability("Blood Rush", 0, 3, [
					{"type": "focus", "amount": 2, "timing": "next_turn"},
					{"type": "self_damage", "amount": 8},
				]),
				_ability("Charge Kick", 1, 1, [
					{"type": "damage", "amount": 12, "target": "selected"},
					{"type": "block", "amount": 5, "condition": {"actor_hp_below": 50}},
				]),
			],
		},
		{
			"name": "Iron Will Plating",
			"slot": "Torso",
			"rarity": "Uncommon",
			"archetype": "Meatbag",
			"brand": "Unassigned",
			"extra": "+12 Max HP.",
			"max_hp_bonus": 12,
			"softcap": 4,
			"abilities": [
				_ability("Grit Bash", 1, 1, [
					{"type": "damage", "amount": 7, "target": "selected"},
					{"type": "block", "amount": 4},
				]),
				_ability("Fortify", 1, 2, [{"type": "block", "amount": 12}]),
				_ability("Unbreakable Stance", 2, 4, [
					{"type": "block", "amount": 20},
					{"type": "apply_status", "operation": "remove_all_debuffs"},
				], {"herculean": true, "requires_max_hp_percent": 20}),
			],
		},
		{
			"name": "Pulse-Bound Gauntlet",
			"slot": "Arm",
			"rarity": "Uncommon",
			"archetype": "Meatbag",
			"brand": "Unassigned",
			"extra": "+10 Max HP.",
			"max_hp_bonus": 10,
			"softcap": 5,
			"abilities": [
				_ability("Meat Hook", 1, 1, [
					{"type": "damage", "amount": 8, "target": "selected"},
					{"type": "heal", "amount": 4, "condition": {"target_hp_below": 50, "before_action": true}},
				]),
				_ability("Guard Breaker", 1, 2, [
					{"type": "damage", "amount": 10, "target": "selected", "block_pierce_percent": 50},
				]),
				_ability("Crushing Resolve", 2, 4, [
					{"type": "damage", "amount": 15, "target": "selected"},
					{"type": "heal", "amount": 10, "mode": "max_hp_percent"},
				], {"herculean": true, "requires_max_hp_percent": 20}),
			],
		},
		{
			"name": "Juggernaut Greaves",
			"slot": "Legs",
			"rarity": "Uncommon",
			"archetype": "Meatbag",
			"brand": "Unassigned",
			"extra": "+10 Max HP.",
			"max_hp_bonus": 10,
			"softcap": 5,
			"abilities": [
				_ability("Stomp", 1, 2, [{"type": "damage", "amount": 8, "target": "all"}]),
				_ability("Brace for Impact", 0, 2, [{"type": "block", "amount": 8}]),
				_ability("March of Flesh", 2, 5, [
					{"type": "damage", "amount": 10, "target": "all"},
					{"type": "block", "amount": 10},
				], {"herculean": true, "requires_max_hp_percent": 20}),
			],
		},
		{
			"name": "Jury-Rigged Signal Jammer",
			"slot": "Head",
			"rarity": "Common",
			"archetype": "Riskrunner",
			"brand": "Unassigned",
			"extra": "First Hacked application each combat grants 5 Block.",
			"softcap": 5,
			"passives": [
				{"trigger": "first_hack", "effects": [{"type": "block", "amount": 5}]},
			],
			"abilities": [
				_ability("Pulse Scramble", 1, 2, [
					{"type": "damage", "amount": 8, "target": "selected"},
					{"type": "apply_status", "status": "hacked", "duration": 2, "target": "selected"},
				]),
				_ability("Manual Override", 0, 3, [
					{"type": "focus", "amount": 1, "timing": "next_turn"},
					{"type": "self_damage", "amount": 5},
				]),
			],
		},
		{
			"name": "Rusted Data Spike",
			"slot": "Arm",
			"rarity": "Common",
			"archetype": "Netrunner",
			"brand": "Unassigned",
			"extra": "+10% damage vs Hacked targets.",
			"softcap": 5,
			"passives": [
				{"trigger": "damage", "effects": [{"type": "damage_bonus_percent", "amount": 10, "condition": {"target_status": "hacked"}}]},
			],
			"abilities": [
				_ability("Data Puncture", 1, 1, [
					{"type": "damage", "amount": 8, "target": "selected", "bonus_if_target_was_hacked": 3},
					{"type": "apply_status", "status": "hacked", "duration": 2, "target": "selected"},
				]),
				_ability("Rust Reverb", 1, 3, [
					{"type": "damage", "amount": 10, "target": "selected"},
					{"type": "damage", "amount": 5, "target": "selected", "condition": {"target_status": "hacked"}},
				]),
			],
		},
		{
			"name": "Scrap Signal Router",
			"slot": "Torso",
			"rarity": "Uncommon",
			"archetype": "Netrunner",
			"brand": "Unassigned",
			"extra": "Start combat by applying Hacked to a random enemy.",
			"softcap": 6,
			"passives": [
				{"trigger": "combat_start", "effects": [{"type": "apply_status", "status": "hacked", "duration": 1, "target": "random_enemy"}]},
			],
			"abilities": [
				_ability("Router Surge", 1, 4, [
					{"type": "apply_status", "status": "hacked", "duration": 1, "target": "all"},
				]),
				_ability("Echo Shield", 1, 3, [
					{"type": "block", "amount": 12, "bonus_if_hacked": 6},
				]),
			],
		},
		{
			"name": "Blackout Harness",
			"slot": "Torso",
			"rarity": "Rare",
			"archetype": "Netrunner",
			"brand": "Unassigned",
			"extra": "Signal Blackout deals 10 bonus damage to enemies that are already Hacked.",
			"softcap": 7,
			"abilities": [
				_ability("Flash Overload", 1, 3, [
					{"type": "damage", "amount": 10, "target": "selected"},
					{"type": "apply_status", "status": "hacked", "duration": 2, "target": "selected"},
				]),
				_ability("Feedback Barrier", 1, 3, [
					{"type": "block", "amount": 15},
					{"type": "heal", "amount": 5, "condition": {"actor_hp_below": 50}},
				]),
				_ability("Signal Blackout", 2, 5, [
					{"type": "damage", "amount": 20, "target": "all", "bonus_if_target_status": {"status": "hacked", "amount": 10}},
					{"type": "apply_status", "status": "hacked", "duration": 2, "target": "all"},
				], {"overdrive": true}),
			],
		},
		{
			"name": "Chrome Spine Stabilizer",
			"slot": "Torso",
			"rarity": "Uncommon",
			"archetype": "Chrome Titan x Meatbag",
			"brand": "Unassigned",
			"extra": "Start combat with 5 Block.",
			"softcap": 5,
			"passives": [
				{"trigger": "combat_start", "effects": [{"type": "block", "amount": 0, "block_per_chrome_augment": 5}]},
			],
			"abilities": [
				_ability("Reflex Clamp", 1, 3, [
					{"type": "block", "amount": 15, "bonus_if_high_hp": 10},
				]),
				_ability("Adrenal Surge", 0, 4, [
					{"type": "heal", "amount": 10, "mode": "missing_hp_percent"},
					{"type": "damage_buff", "amount": 15, "duration": 2},
				]),
			],
		},
		{
			"name": "Meat Crown Implant",
			"slot": "Head",
			"rarity": "Rare",
			"archetype": "Meatbag",
			"brand": "Unassigned",
			"extra": "+20 Max HP.",
			"max_hp_bonus": 20,
			"softcap": 5,
			"abilities": [
				_ability("Battle Focus", 0, 3, [{"type": "damage_buff", "amount": 25, "duration": 2}]),
				_ability("Shout of Defiance", 1, 3, [{"type": "block", "amount": 10}]),
				_ability("Titan's Roar", 2, 5, [
					{"type": "block", "amount": 20},
					{"type": "damage_buff", "amount": 25, "duration": 2},
					{"type": "apply_status", "operation": "remove_all_debuffs"},
				], {"herculean": true, "requires_max_hp_percent": 20}),
			],
		},
		{
			"name": "Reinforced Signal Mask",
			"slot": "Head",
			"rarity": "Common",
			"archetype": "Netrunner",
			"brand": "Unassigned",
			"extra": "Disruptive scans leave targets Shellcracked or strengthen your own Clarity.",
			"softcap": 4,
			"abilities": [
				_ability("Pressure Scan", 1, 2, [
					{"type": "apply_status", "status": "shellcracked", "duration": 2, "target": "selected"},
				]),
				_ability("Quiet Mind", 0, 3, [
					{"type": "apply_status", "status": "clarity", "duration": 2, "target": "self"},
					{"type": "apply_status", "status": "waking_dream", "duration": 2, "target": "self"},
					{"type": "focus", "amount": 1, "timing": "immediate"},
				]),
			],
		},
		{
			"name": "Rotburn Injector",
			"slot": "Arm",
			"rarity": "Uncommon",
			"archetype": "Meatbag",
			"brand": "Unassigned",
			"extra": "Infects a single target or scorches a group.",
			"softcap": 6,
			"abilities": [
				_ability("Fleshrot Jab", 1, 1, [
					{"type": "damage", "amount": 8, "target": "selected"},
					{"type": "apply_status", "status": "fleshrot", "duration": 3, "target": "selected"},
				]),
				_ability("Rustburn Jet", 2, 4, [
					{"type": "apply_status", "status": "rustburn", "duration": 3, "target": "all"},
				]),
			],
		},
		{
			"name": "Reclaimer's Lattice Core",
			"slot": "Core",
			"rarity": "Rare",
			"archetype": "Chrome Titan",
			"brand": "Unassigned",
			"extra": "Lattice Shell protects you while Scorched enemies burn from within.",
			"softcap": 8,
			"abilities": [
				_ability("Lattice Shell", 1, 3, [
					{"type": "apply_status", "status": "lattice_shell", "duration": 3, "target": "self"},
				]),
				_ability("Cinder Mark", 1, 3, [
					{"type": "apply_status", "status": "scorched", "duration": 3, "target": "selected"},
				]),
				_ability("Spore Cataclysm", 2, 5, [
					{"type": "damage", "amount": 16, "target": "all"},
					{"type": "apply_status", "status": "scorched", "duration": 3, "target": "all"},
				], {"overdrive": true}),
			],
		},
	]
	records.append_array(_proposed_augments())
	return records


static func _proposed_augments() -> Array:
	return [
		_augment_record("Field-Stitched Harness", "Torso", "Common", "Meatbag", 3, "+3 Max HP.", [
			_ability("Brace", 0, 2, [{"type": "block", "amount": 8}]),
		], 3),
		_augment_record("Neural Spikejack", "Head", "Common", "Netrunner", 5, "Mind Jab applies Hacked; Ping Sweep reduces a Hack cooldown.", [
			_ability("Mind Jab", 1, 0, [
				{"type": "damage", "amount": 8, "target": "selected"},
				{"type": "apply_status", "status": "hacked", "duration": 1, "target": "selected"},
			]),
			_ability("Ping Sweep", 1, 2, [{"type": "reduce_selected_cooldown", "category": "Hacks", "amount": 1}]),
			_ability("Brainstorm Surge", 3, 5, [
				{"type": "damage", "amount": 20, "target": "all", "split_total": true},
				{"type": "focus", "amount": 1, "condition": {"living_enemy_count_at_least": 1}},
			], {"overdrive": true}),
		]),
		_augment_record("Neural Impact Driver", "Head", "Common", "Chrome Titan", 8, "First attack each turn deals +1 damage.", [
			_ability("Power Jab", 1, 0, [
				{"type": "damage", "amount": 7, "target": "selected", "bonus_if_target_hp_below": 4, "threshold": 50},
			]),
			_ability("Adrenal Surge", 1, 3, [{"type": "next_attack_damage_bonus_percent", "amount": 20}]),
			_ability("Critical Repeater", 2, 6, [
				{"type": "damage", "amount": 18, "target": "selected"},
				{"type": "apply_status", "status": "shellcracked", "duration": 2, "target": "selected", "condition": {"critical_hit": true}},
			], {"overdrive": true}),
		], 0, [{"trigger": "damage", "effects": [{"type": "flat_damage_bonus", "amount": 1, "once_per_turn": true}]}]),
		_augment_record("Impact Echo Helm", "Head", "Common", "Chrome Titan", 8, "First defensive ability each turn grants 2 extra Block.", [
			_ability("Guard Up", 1, 0, [{"type": "block", "amount": 10}]),
			_ability("Sensor Ping", 1, 3, [{"type": "next_block_bonus_percent", "amount": 25, "duration": 2}]),
			_ability("Shockwave Wall", 3, 6, [
				{"type": "block", "amount": 25},
				{"type": "damage", "amount": 10, "target": "all"},
			], {"overdrive": true}),
		], 0, [{"trigger": "block", "effects": [{"type": "flat_block_bonus", "amount": 2, "once_per_turn": true}]}]),
		_augment_record("Bloodwire Relay", "Torso", "Common", "Riskrunner", 4, "HP-for-tempo Hack setup.", [
			_ability("Sanguine Handshake", 1, 2, [
				{"type": "self_damage", "amount": 3},
				{"type": "damage", "amount": 6, "target": "selected"},
				{"type": "apply_status", "status": "hacked", "duration": 2, "target": "selected"},
				{"type": "focus", "amount": 1, "condition": {"target_was_hacked": true}},
			]),
		]),
		_augment_record("Impact Graft", "Arm", "Common", "Chrome Titan x Meatbag", 5, "Convert up to 4 Block from Heat-Sink Counter into damage.", [
			_ability("Heat-Sink Counter", 1, 2, [
				{"type": "block", "amount": 8},
				{"type": "block_to_damage", "amount": 4},
			]),
		]),
		_augment_record("Lattice Breach", "Core", "Common", "Netrunner x Chrome Titan", 5, "Consume an existing Hacked mark for Block or cooldown tempo.", [
			_ability("Breach Pulse", 1, 2, [
				{"type": "damage", "amount": 6, "target": "selected"},
				{"type": "consume_hacked_choice", "block": 5, "cooldown_reduction": 1},
				{"type": "apply_status", "status": "hacked", "duration": 2, "target": "selected", "condition": {"target_was_not_hacked": true}},
			]),
		]),
		_augment_record("Scrap Goggles", "Head", "Common", "Meatbag", 4, "+1 consumable inventory capacity.", [
			_ability("Spot Weakness", 0, 3, [{"type": "arm_consumable_modifier", "modifier": "ignore_block", "amount": 10, "duration_turns": 1, "single_target_only": true}]),
			_ability("Jury-Rig EMP", 1, 2, [
				{"type": "damage", "amount": 6, "target": "selected"},
				{"type": "apply_status", "status": "hacked", "duration": 2, "target": "selected"},
			]),
		], 0, [], {"consumable_capacity": 1}),
		_augment_record("Gadgeteer's Gloves", "Arm", "Uncommon", "Meatbag", 6, "Damage consumables deal +10% direct damage.", [
			_ability("Tinker", 1, 3, [{"type": "create_scrap_charge"}]),
			_ability("Throwing Charge", 1, 1, [
				{"type": "damage", "amount": 8, "target": "selected"},
				{"type": "consume_damage_consumable", "bonus_damage": 6, "optional": true},
			]),
		], 0, [{"trigger": "consumable_damage", "effects": [{"type": "consumable_damage_bonus_percent", "amount": 10}]}]),
		_augment_record("Satchel of Tricks", "Torso", "Uncommon", "Meatbag", 5, "Once per run, gain one Common consumable on entering an Elite encounter.", [
			_ability("Quick Mix", 1, 3, [{"type": "arm_consumable_modifier", "modifier": "bonus_damage", "amount": 8, "choose_item": true, "single_target_only": true, "expires_combat_end": true}]),
			_ability("Metal Scrambler", 1, 2, [{"type": "arm_hacked_consumable_bonus", "amount": 8}], {"requires_hacked": true}),
		], 0, [{"trigger": "elite_start", "once_per_run": true, "effects": [{"type": "grant_common_consumable"}]}]),
		_augment_record("Bomb-Runner Boots", "Legs", "Rare", "Meatbag", 8, "First damage consumable each combat repeats its first direct damage instance at 50%.", [
			_ability("Alchemical Dash", 1, 3, [
				{"type": "consume_damage_consumable", "damage_buff_percent": 15, "duration": 2},
			]),
			_ability("EMP Pulse", 1, 3, [
				{"type": "damage_if_target_was_hacked", "amount": 8, "target": "all"},
				{"type": "apply_status", "status": "hacked", "duration": 2, "target": "all"},
			]),
			_ability("Munitions Calibration", 1, 3, [{"type": "arm_consumable_modifier", "modifier": "bonus_damage", "amount": 10, "choose_item": true, "single_target_only": true}]),
		], 0, [{"trigger": "consumable_damage", "once_per_combat": true, "effects": [{"type": "repeat_consumable_damage", "percent": 50}]}]),
		_augment_record("High-Pressure Striker", "Arm", "Uncommon", "Chrome Titan", 6, "+1 damage per earlier attack this turn, capped at +3.", [
			_ability("Hydraulic Uppercut", 2, 1, [
				{"type": "damage", "amount": 14, "target": "selected", "bonus_if_target_hp_below": 0, "threshold": 50},
				{"type": "focus", "amount": 1, "condition": {"target_hp_below": 50}},
			]),
			_ability("Vent Steam", 1, 3, [
				{"type": "block", "amount": 10},
				{"type": "damage_buff", "amount": 10, "duration": 1},
			]),
			_ability("Seismic Breaker", 3, 6, [
				{"type": "damage", "amount": 24, "target": "selected"},
				{"type": "reduce_next_attack_damage", "amount": 25},
			], {"overdrive": true}),
		], 0, [{"trigger": "damage", "effects": [{"type": "flat_damage_bonus", "amount_per_attack": 1, "max_amount": 3}]}]),
		_augment_record("Counterweight Gauntlets", "Arm", "Uncommon", "Chrome Titan", 6, "Parry Strike reduces one incoming enemy action by 50%.", [
			_ability("Parry Strike", 1, 1, [
				{"type": "damage", "amount": 6, "target": "selected"},
				{"type": "block", "amount": 6},
				{"type": "reduce_next_attack_damage", "amount": 50},
			]),
			_ability("Reactive Vault", 1, 3, [
				{"type": "block", "amount": 8},
				{"type": "block", "amount": 6, "condition": {"took_attack_damage_this_turn": true}},
			]),
			_ability("Titan Rush", 3, 7, [
				{"type": "damage", "amount": 30, "target": "all", "split_total": true},
				{"type": "block_per_kill", "amount": 8, "max_amount": 16},
			], {"overdrive": true}),
		]),
		_augment_record("Momentum Stabilizers", "Legs", "Rare", "Chrome Titan", 8, "Once per turn, an attack defeating an enemy refunds 1 Focus.", [
			_ability("Kinetic Primer", 1, 2, [{"type": "next_attack_damage_bonus_percent", "amount": 15}]),
			_ability("Follow-Through", 1, 2, [{"type": "damage", "amount": 8, "target": "selected", "bonus_if_prior_attack": 4}]),
			_ability("Execution Window", 2, 4, [{"type": "damage", "amount": 16, "target": "selected", "bonus_if_target_hp_below": 6, "threshold": 50}]),
			_ability("Momentum Break", 3, 7, [
				{"type": "damage", "amount": 22, "target": "selected"},
				{"type": "next_attack_damage_bonus_percent", "amount": 25},
			], {"overdrive": true}),
		], 0, [{"trigger": "enemy_defeated_by_attack", "once_per_turn": true, "effects": [{"type": "focus", "amount": 1}]}]),
		_augment_record("Reflective Stabilizers", "Legs", "Rare", "Chrome Titan", 8, "First attack hit each turn grants 3 Block.", [
			_ability("Chrome Brace", 1, 1, [{"type": "block", "amount": 12, "bonus_if_already_blocked": 6}]),
			_ability("Repositioning Slam", 1, 2, [{"type": "damage", "amount": 10, "target": "selected"}, {"type": "block", "amount": 4}]),
			_ability("Retribution Guard", 2, 4, [
				{"type": "block", "amount": 18},
				{"type": "store_block_retaliation", "percent": 25, "max_amount": 12},
			]),
			_ability("Retribution Drive", 3, 8, [
				{"type": "block", "amount": 20},
				{"type": "damage_from_block_gained", "percent": 50, "max_amount": 20},
			], {"overdrive": true}),
		], 0, [{"trigger": "damage", "effects": [{"type": "flat_block_bonus", "amount": 3, "once_per_turn": true}]}]),
		_augment_record("Synapse Booster", "Head", "Common", "Chrome Titan", 5, "First Overdrive used each combat reduces a regular ability cooldown by 1.", [
			_ability("Reboot Protocol", 1, 3, [{"type": "reduce_selected_cooldown", "category": "regular", "amount": 1}]),
			_ability("Charge Surge", 1, 3, [{"type": "focus", "amount": 1}]),
			_ability("System Recalibration", 2, 6, [{"type": "reduce_regular_cooldowns", "count": 2, "amount": 1}, {"type": "focus", "amount": 1}], {"overdrive": true}),
		], 0, [{"trigger": "overdrive_used", "once_per_combat": true, "effects": [{"type": "reduce_selected_cooldown", "category": "regular", "amount": 1}]}]),
		_augment_record("Flux Gauntlet", "Arm", "Uncommon", "Chrome Titan", 6, "Flux Charge empowers one Overdrive this combat.", [
			_ability("Flux Charge", 1, 2, [{"type": "empower_next_overdrive", "amount": 15}]),
			_ability("Thermal Brace", 1, 3, [{"type": "block", "amount": 10, "bonus_if_overdrive_used_combat": 4}]),
			_ability("Flux Discharge", 3, 6, [{"type": "damage", "amount": 16, "target": "selected"}, {"type": "block", "amount": 10}], {"overdrive": true}),
		]),
		_augment_record("Kinetic Feedback Actuators", "Legs", "Rare", "Chrome Titan", 9, "Overdrive use grants 1 Focus at most once per turn.", [
			_ability("Drive Link", 1, 3, [{"type": "reduce_selected_cooldown", "category": "regular", "amount": 1}, {"type": "focus", "amount": 1}]),
			_ability("Power Stomp", 2, 2, [{"type": "damage", "amount": 15, "target": "selected"}, {"type": "reduce_next_overdrive_cooldown", "amount": 1}]),
			_ability("Feedback Pulse", 1, 3, [{"type": "block", "amount": 8}, {"type": "focus", "amount": 1, "condition": {"overdrive_used_this_turn": true} }]),
			_ability("Overdrive Cascade", 3, 7, [{"type": "damage", "amount": 20, "target": "all"}, {"type": "reduce_selected_cooldown", "category": "regular", "amount": 1}], {"overdrive": true}),
		], 0, [{"trigger": "overdrive_used", "once_per_turn": true, "effects": [{"type": "focus", "amount": 1}]}]),
		_augment_record("Surge Torso Rig", "Torso", "Uncommon", "Netrunner", 6, "+10% damage versus Hacked enemies.", [
			_ability("Feedback Burn", 2, 2, [
				{"type": "damage", "amount": 12, "target": "selected"},
				{"type": "apply_status", "status": "hacked", "duration": 2, "target": "selected"},
				{"type": "self_damage", "amount": 4},
			]),
			_ability("Phase Cutter", 1, 1, [{"type": "damage", "amount": 6, "target": "selected", "bonus_if_target_was_hacked": 4}]),
			_ability("Chain Pulse", 3, 4, [{"type": "repeat_damage_to_hacked", "amount": 4, "count": 5}], {"overdrive": true}),
		], 0, [{"trigger": "damage", "effects": [{"type": "damage_bonus_percent", "amount": 10, "condition": {"target_status": "hacked"}}]}]),
		_augment_record("Hyperlink Boots", "Legs", "Rare", "Netrunner", 8, "First Hack each combat refunds 1 Focus.", [
			_ability("Quick Inject", 0, 2, [{"type": "reduce_selected_cooldown", "category": "regular", "amount": 1}]),
			_ability("Arc Jolt", 2, 2, [{"type": "damage", "amount": 8, "target": "all", "bonus_if_target_status": {"status": "hacked", "amount": 4}}]),
			_ability("Signal Tap", 1, 3, [{"type": "damage", "amount": 0, "target": "selected"}, {"type": "apply_status", "status": "hacked", "duration": 2, "target": "selected"}, {"type": "focus", "amount": 1, "condition": {"target_was_hacked": true}}]),
			_ability("Overclock", 0, 6, [{"type": "reset_regular_cooldowns", "count": 2}, {"type": "next_hack_damage_bonus_percent", "amount": 25}], {"overdrive": true}),
		], 0, [{"trigger": "first_hack", "once_per_combat": true, "effects": [{"type": "focus", "amount": 1}]}]),
		_augment_record("Basic Drone Hub", "Torso", "Common", "Netrunner", 5, "Maximum of two active drones across your loadout.", [
			_ability("Deploy Gun Drone", 2, 3, [{"type": "deploy_combat_drone", "drone_type": "gun", "hp": 12, "damage": 5, "duration": 3}]),
			_ability("Ping Command", 1, 2, [{"type": "command_drones", "damage_percent": 50}]),
			_ability("Drone Swarm", 3, 5, [{"type": "deploy_drones_to_capacity", "drone_type": "gun", "hp": 12, "damage": 5, "duration": 3, "attack_immediately": true}], {"overdrive": true}),
		]),
		_augment_record("Auxiliary Arm Array", "Arm", "Uncommon", "Netrunner", 6, "First automatic damage drone attack each turn grants 1 Block.", [
			_ability("Deploy Shield Drone", 2, 3, [{"type": "deploy_combat_drone", "drone_type": "shield", "hp": 12, "damage": 0, "duration": 3, "block": 5}]),
			_ability("Static Reinforce", 1, 2, [{"type": "repair_and_empower_drone", "heal": 5, "damage_bonus": 2}]),
			_ability("Drone Fusion", 4, 5, [{"type": "fuse_drones", "hp": 12, "damage": 10, "duration": 3}], {"overdrive": true}),
		], 0, [{"trigger": "drone_attack", "once_per_turn": true, "effects": [{"type": "block", "amount": 1}]}]),
		_augment_record("Reinforced Pilot Legs", "Legs", "Rare", "Netrunner", 8, "Drones begin combat with their first automatic action available.", [
			_ability("Drone Recall", 0, 1, [{"type": "repair_drone", "heal": 5}]),
			_ability("Support Field", 2, 3, [{"type": "support_drones", "damage_bonus": 2, "block": 2, "duration": 2}]),
			_ability("Emergency Refit", 1, 4, [{"type": "deploy_combat_drone", "drone_type": "gun", "hp": 12, "damage": 5, "duration": 2}]),
			_ability("Skyfall Protocol", 3, 6, [{"type": "skyfall_drones", "damage_cap": 24}], {"overdrive": true}),
		]),
		_augment_record("Static Interference Band", "Head", "Common", "Netrunner", 5, "Hacked enemies deal 10% less damage on their next attack.", [
			_ability("Static Field", 1, 2, [{"type": "apply_status", "status": "hacked", "duration": 1, "target": "all"}, {"type": "reduce_next_attack_damage", "amount": 20, "target": "all"}]),
			_ability("Weak Pulse", 1, 1, [{"type": "damage", "amount": 5, "target": "selected"}, {"type": "reduce_next_attack_damage", "amount": 25}]),
			_ability("Jam Field", 3, 5, [{"type": "damage", "amount": 8, "target": "all"}, {"type": "apply_status", "status": "hacked", "duration": 2, "target": "all"}, {"type": "reduce_next_attack_damage", "amount": 25, "target": "all"}], {"overdrive": true}),
		], 0, [{"trigger": "hacked_applied", "effects": [{"type": "reduce_next_attack_damage", "amount": 10, "target": "triggering_enemy"}]}]),
		_augment_record("Interference Arm", "Arm", "Uncommon", "Netrunner", 6, "Lock Command Stuns one normal enemy's next attack; bosses take 25% less damage.", [
			_ability("Lock Command", 2, 3, [{"type": "stun_or_boss_reduction", "boss_reduction": 25, "requires_hacked": true}]),
			_ability("Static Chain", 1, 2, [{"type": "damage", "amount": 4, "target": "selected"}, {"type": "apply_status", "status": "hacked", "duration": 2, "target": "selected"}, {"type": "apply_status", "status": "hacked", "duration": 2, "target": "selected_other"}]),
			_ability("EMP Burst", 3, 4, [{"type": "damage", "amount": 10, "target": "all"}, {"type": "apply_status", "status": "hacked", "duration": 2, "target": "all"}, {"type": "reduce_next_attack_damage", "amount": 15, "target": "all"}], {"overdrive": true}),
		]),
		_augment_record("Pulse Dampener Boots", "Legs", "Rare", "Netrunner", 8, "Redirecting an attack grants 1 Focus once per turn.", [
			_ability("Redirect Circuit", 1, 2, [{"type": "block", "amount": 8}, {"type": "arm_attack_redirect", "fallback_block": 4}]),
			_ability("Neural Slow", 2, 2, [{"type": "damage", "amount": 6, "target": "selected", "condition": {"target_status": "hacked"}}, {"type": "reduce_next_attack_damage", "amount": 25, "condition": {"target_status": "hacked"}}], {"requires_hacked": true}),
			_ability("Dampener Pulse", 1, 3, [{"type": "apply_status", "status": "hacked", "duration": 2, "target": "selected"}, {"type": "block", "amount": 8, "condition": {"target_was_hacked": true}}]),
			_ability("Command Override", 4, 6, [{"type": "apply_status", "status": "hacked", "duration": 2, "target": "selected"}, {"type": "arm_attack_redirect"}], {"overdrive": true}),
		], 0, [{"trigger": "attack_redirected", "once_per_turn": true, "effects": [{"type": "focus", "amount": 1}]}]),
		_augment_record("EMP Slug Launcher", "Arm", "Uncommon", "Riskrunner", 6, "Hack 3+ enemies in one action to gain 1 Focus next turn once per combat.", [
			_ability("EMP Shot", 2, 3, [{"type": "damage", "amount": 8, "target": "all"}, {"type": "apply_status", "status": "hacked", "duration": 2, "target": "all"}]),
			_ability("Capacitor Build-Up", 0, 3, [{"type": "self_damage", "amount": 5}, {"type": "next_hack_damage_bonus_percent", "amount": 15, "duration": 1}]),
		], 0, [{"trigger": "hack_applied", "once_per_combat": true, "condition": {"applied_hacked_targets_at_least": 3}, "effects": [{"type": "focus", "amount": 1, "timing": "next_turn"}]}]),
		_augment_record("Scrapper's Uplink Coil", "Legs", "Rare", "Riskrunner", 8, "At 25% HP or lower, gain 1 Focus next turn once per combat.", [
			_ability("Manual Reboot", 0, 4, [{"type": "heal_missing_hp_percent", "amount": 10}, {"type": "next_hack_damage_bonus_percent", "amount": 15, "duration": 2}]),
			_ability("Grapple Hack", 1, 2, [{"type": "damage", "amount": 8, "target": "selected"}, {"type": "apply_status", "status": "hacked", "duration": 2, "target": "selected"}, {"type": "focus", "amount": 1, "condition": {"target_was_hacked": true}}]),
			_ability("Emergency Patch", 1, 3, [{"type": "block", "amount": 12}, {"type": "self_damage", "amount": 4}]),
			_ability("Meat Sync", 1, 5, [{"type": "heal", "amount": 15, "mode": "max_hp_percent"}, {"type": "damage_buff", "amount": 20, "duration": 2}], {"herculean": true, "requires_max_hp_percent": 20}),
		], 0, [{"trigger": "player_turn_start", "once_per_combat": true, "condition": {"actor_hp_below": 25}, "effects": [{"type": "focus", "amount": 1, "timing": "next_turn"}]}]),
		_augment_record("Titan's Last Resort", "Arm", "Rare", "Chrome Titan x Meatbag", 8, "HP-cost abilities grant a +5 next-attack bonus once; cannot stack.", [
			_ability("Emergency Plunge", 0, 3, [{"type": "self_damage_percent_current", "amount": 10}, {"type": "damage", "amount": 20, "target": "selected"}]),
			_ability("Blood-Fueled Guard", 1, 2, [{"type": "block_from_missing_hp_percent", "amount": 25, "max_amount": 20}]),
			_ability("Rupture Setup", 1, 3, [{"type": "self_damage", "amount": 5}, {"type": "next_attack_damage_flat", "amount": 5}]),
			_ability("Chrome Rupture", 2, 5, [{"type": "damage", "amount": 35, "target": "all", "bonus_if_actor_hp_below": 15, "threshold": 30}, {"type": "self_damage", "amount": 10}], {"overdrive": true}),
		], 0, [{"trigger": "hp_cost_paid", "effects": [{"type": "next_attack_damage_flat", "amount": 5}]}]),
		_augment_record("Pulse Anchor Torso", "Torso", "Uncommon", "Netrunner x Chrome Titan", 6, "While an enemy is Hacked, once-per-turn Block gains grant 3 extra Block.", [
			_ability("Reactive Firewall", 1, 3, [{"type": "block", "amount": 12}, {"type": "hack_attackers_this_turn", "duration": 2}]),
			_ability("Reboot Protocol", 1, 3, [{"type": "apply_status", "operation": "remove_random_debuff"}, {"type": "damage_buff", "amount": 10, "duration": 2}]),
			_ability("Core Pulse", 2, 5, [{"type": "damage", "amount": 10, "target": "all"}, {"type": "apply_status", "status": "hacked", "duration": 2, "target": "all"}], {"overdrive": true}),
		], 0, [{"trigger": "block", "once_per_turn": true, "condition": {"any_enemy_hacked": true}, "effects": [{"type": "block", "amount": 3}]}]),
		_augment_record("Neural Exo-Core", "Torso", "Rare", "Netrunner x Chrome Titan", 8, "Convert 25% of current Block into next Hack damage (max +10).", [
			_ability("Feedback Loop", 1, 3, [{"type": "apply_status", "status": "hacked", "duration": 2, "target": "above_hp_percent", "threshold": 75}]),
			_ability("Power Redirect", 0, 3, [{"type": "next_hack_damage_from_block", "percent": 25, "max_amount": 10, "duration": 1}]),
			_ability("Focus Relay", 0, 4, [{"type": "focus_if_next_hack_hits", "min_targets": 3, "amount": 1, "duration": 1}]),
			_ability("Brainstorm Barrage", 2, 6, [{"type": "damage", "amount": 8, "target": "all", "repeat_per_hacked_enemy_before": true, "max_repeats": 3}], {"overdrive": true}),
		]),
	]


static func _augment_record(augment_name: String, slot: String, rarity: String, archetype: String, softcap: int, extra: String, abilities: Array, max_hp_bonus: int = 0, passives: Array = [], modifiers: Dictionary = {}) -> Dictionary:
	var record := {
		"name": augment_name,
		"slot": slot,
		"rarity": rarity,
		"archetype": archetype,
		"brand": "Unassigned",
		"extra": extra,
		"softcap": softcap,
		"abilities": abilities,
	}
	if max_hp_bonus != 0:
		record["max_hp_bonus"] = max_hp_bonus
	if not passives.is_empty():
		record["passives"] = passives
	record.merge(modifiers, true)
	return record


static func _ability(ability_name: String, focus_cost: int, cooldown: int, effect_list: Array, metadata: Dictionary = {}) -> Dictionary:
	var ability := {
		"name": ability_name,
		"cost": focus_cost,
		"cooldown": cooldown,
		"effects": effect_list,
	}
	ability.merge(metadata, true)
	return ability


static func consumables() -> Array:
	return [
		_consumable("Nanite Injection Vial", "Common", "Neutral", "Heal 15% Max HP; remove 1 random debuff.", [
			{"type": "heal", "amount": 15, "mode": "max_hp_percent"},
			{"type": "apply_status", "operation": "remove_random_debuff"},
		]),
		_consumable("Rust Grenade", "Common", "Meatbag", "Deal 12 to all; Hacked Chrome enemies for 1 turn.", [
			{"type": "damage", "amount": 12, "target": "all"},
			{"type": "apply_status", "status": "hacked", "duration": 1, "target": "all", "chrome_only": true},
		]),
		_consumable("Stabilizing Brew", "Common", "Neutral", "Remove 1 debuff and gain +10 Block.", [
			{"type": "apply_status", "operation": "remove_random_debuff"},
			{"type": "block", "amount": 10},
		]),
		_consumable("Overcharge Capsule", "Common", "Chrome Titan", "Reduce all active ability cooldowns by 1; take 4 self-damage.", [
			{"type": "reduce_all_cooldowns", "amount": 1},
			{"type": "self_damage", "amount": 4},
		]),
		_consumable("Data Spike", "Common", "Netrunner", "Deal 8 Hack damage and apply Hacked for 1 turn.", [
			{"type": "damage", "amount": 8, "target": "selected"},
			{"type": "apply_status", "status": "hacked", "duration": 1, "target": "selected"},
		]),
		_consumable("Improvised Adrenaline", "Uncommon", "Meatbag", "Gain +2 Focus immediately; take 5 damage at turn end.", [
			{"type": "focus", "amount": 2, "timing": "immediate"},
			{"type": "turn_end_damage", "amount": 5},
		]),
		_consumable("Nanite Cloud Dispersal", "Uncommon", "Neutral", "Apply Hacked to all enemies; each has a 25% chance to resist.", [
			{"type": "apply_status", "status": "hacked", "duration": 1, "target": "all", "resist_chance": 25},
		]),
		_consumable("Shock Lattice Emitter", "Uncommon", "Chrome Titan / Netrunner", "Deal 15 damage; deal another 15 if target is Hacked.", [
			{"type": "damage", "amount": 15, "target": "selected", "multiplier_if": {"condition": {"target_status": "hacked"}, "multiplier": 2}},
		]),
		_consumable("Jury-Rigged Med Patch", "Uncommon", "Meatbag", "Heal 25% Max HP and gain 1 Corruption.", [
			{"type": "heal", "amount": 25, "mode": "max_hp_percent"},
			{"type": "corruption", "amount": 1},
		]),
		_consumable("Chrome Overclock Injector", "Rare", "Chrome Titan", "Reset all active cooldowns; gain 1 temporary Corruption.", [
			{"type": "reset_all_cooldowns"},
			{"type": "corruption", "amount": 1},
		]),
		_consumable("Ghostwave Beacon", "Rare", "Netrunner", "Summon a drone for 3 turns; it deals 8 damage at turn end.", [
			{"type": "deploy_drone", "damage": 8, "duration": 3},
		]),
		_consumable("Alchemical Singularity", "Rare", "Meatbag", "Refresh used consumables once; gain a random debuff.", [
			{"type": "refresh_used_consumables"},
			{"type": "apply_status", "operation": "random_debuff"},
		]),
	]


static func echoes() -> Array:
	return [
		_echo("Echo of Steady Pulse", "Common", "The first 0-cost ability each turn grants 5 Block.", "zero_cost_action", [{"type": "block", "amount": 5}]),
		_echo("Echo of Salvage Instinct", "Common", "Gain 50 Nanites every third elite or boss encounter entered.", "non_regular_combat_started", [{"type": "nanites", "amount": 50}], {"every": 3}),
		_echo("Echo of the First Dawn", "Uncommon", "At combat start, heal 3 HP and gain 1 Focus. If you take no damage, lose 1 HP after combat.", "combat_start", [{"type": "heal", "amount": 3}, {"type": "focus", "amount": 1}], {"end_if_undamaged": 1}),
		_echo("Echo of Blood and Brass", "Common", "Every third consumable use heals 5% of Max HP.", "consumable_used", [{"type": "heal_max_hp_percent", "amount": 5}], {"every": 3}),
		_echo("Echo of Improvised Genius", "Uncommon", "Every fourth attack or Hack against a Hacked target deals 10 bonus damage or heals 5 HP.", "attack_hacked", [{"type": "damage_or_heal", "damage": 10, "heal": 5}], {"every": 4}),
		_echo("Echo of Stubborn Flesh", "Rare", "Finish combat below 50% HP to gain 3 Max HP, once per fight.", "combat_end", [{"type": "max_hp", "amount": 3}], {"hp_below": 50}),
		_echo("Echo of Lingering Code", "Common", "Hacked lasts one additional turn.", "hacked_duration_bonus", [{"type": "duration", "amount": 1}]),
		_echo("Echo of the Whisper Net", "Uncommon", "Applying Hacked to at least 3 enemies in one action grants 1 Focus.", "hack_applied", [{"type": "focus", "amount": 1}], {"targets_at_least": 3}),
		_echo("Echo of Pulse Lag", "Rare", "The first successful Hack each turn deals 5 damage to all enemies; every fourth trigger adds 1 Corruption.", "hack_applied", [{"type": "damage_all", "amount": 5}], {"first_each_turn": true, "corruption_every": 4}),
		_echo("Echo of Chrome Memory", "Common", "Activating an Overdrive grants 4 Block.", "overdrive_used", [{"type": "block", "amount": 4}]),
		_echo("Echo of Overheat Sparks", "Uncommon", "The first attack each turn deals 20% bonus damage.", "attack_started", [{"type": "damage_bonus_percent", "amount": 20}], {"first_each_turn": true}),
		_echo("Echo of Steel's Hunger", "Rare", "Below 50% HP, gain 1 Focus at turn start.", "turn_start", [{"type": "focus", "amount": 1}], {"hp_below": 50}),
		_echo("Echo of the Fractured Choir", "Rare", "Using a Hack and a non-Hack ability in one turn grants 1 Focus next turn.", "ability_used", [{"type": "focus", "amount": 1, "timing": "next_turn"}], {"requires_hack_and_non_hack": true}),
		_echo("Echo of Rusted Glory", "Unique", "After an elite or boss, heal 10% of missing HP and gain 1 Focus; ending at full HP adds 1 Corruption.", "elite_or_boss_won", [{"type": "heal_missing_hp_percent", "amount": 10}, {"type": "focus", "amount": 1}], {"full_hp_corruption": 1}, true),
		_echo("Echo of the Forgotten Directive", "Unique", "The first Hack each turn costs 1 less Focus. Every third trigger in a fight inflicts a random debuff.", "hack_cost", [{"type": "cost_reduction", "amount": 1}], {"random_debuff_every": 3}, true),
		_echo("Echo of the Fleshmonger", "Unique", "Healing beyond Max HP grants temporary HP equal to half the overheal.", "overheal", [{"type": "temporary_hp_percent", "amount": 50}], {}, true),
		_echo("Echo of the Shattered Gate", "Unique", "At combat start, the first enemy to target you has a 33% chance to become Hacked.", "enemy_targets_player", [{"type": "hack_enemy", "duration": 1}], {"chance": 33}, true),
		_echo("Echo of Overdrive's Shadow", "Unique", "Overdrive abilities trigger twice; their cooldowns increase by 1 turn.", "overdrive_used", [{"type": "repeat_overdrive", "amount": 1}], {}, true),
	]


static func _echo(echo_name: String, echo_rarity: String, echo_description: String, echo_trigger: String, effects: Array, metadata: Dictionary = {}, unique_echo: bool = false) -> Dictionary:
	var echo := {
		"name": echo_name,
		"rarity": echo_rarity,
		"description": echo_description,
		"trigger": echo_trigger,
		"effects": effects,
		"unique": unique_echo,
	}
	echo.merge(metadata, true)
	return echo


static func random_echo(rng: RandomNumberGenerator, excluded_names: Array = []) -> Dictionary:
	var pool: Array = []
	for echo in echoes():
		if not bool(echo.get("unique", false)) and not excluded_names.has(echo["name"]):
			pool.append(echo)
	var rarity_roll := rng.randi_range(1, 100)
	var desired_rarity := "Common" if rarity_roll <= 60 else ("Uncommon" if rarity_roll <= 90 else "Rare")
	var rarity_pool: Array = []
	for echo in pool:
		if String(echo["rarity"]) == desired_rarity:
			rarity_pool.append(echo)
	if rarity_pool.is_empty():
		rarity_pool = pool
	if rarity_pool.is_empty():
		push_error("No eligible Echoes remain in the general Echo pool.")
		return {}
	return rarity_pool[rng.randi_range(0, rarity_pool.size() - 1)].duplicate(true)


static func _consumable(item_name: String, item_rarity: String, item_archetype: String, item_description: String, item_effects: Array) -> Dictionary:
	return {
		"name": item_name,
		"rarity": item_rarity,
		"archetype": item_archetype,
		"description": item_description,
		"effects": item_effects,
	}


static func boss_pool() -> Array:
	return [
		{"name": "Matron of the Crown", "type": "boss_matron", "hp": 240, "damage": 14, "weight": 24, "color": Color("#e0c47c")},
		{"name": "Choir of Parasites", "type": "boss_choir", "hp": 160, "damage": 10, "weight": 21, "color": Color("#bb82d5")},
		{"name": "The Concierge Revenant", "type": "boss_concierge", "hp": 260, "damage": 10, "weight": 20, "color": Color("#8ab4c9")},
		{"name": "Chrome-Rotted Challenger", "type": "boss_challenger", "hp": 200, "damage": 14, "weight": 18, "color": Color("#cb6b5b")},
		{"name": "Mycelial Host", "type": "boss_mycelial", "hp": 195, "damage": 11, "weight": 17, "color": Color("#81ad79")},
	]


static func random_consumable(rng: RandomNumberGenerator) -> Dictionary:
	var pool := consumables()
	var rarity_roll := rng.randi_range(1, 100)
	var desired_rarity := "Common" if rarity_roll <= 60 else ("Uncommon" if rarity_roll <= 90 else "Rare")
	var rarity_pool: Array = []
	for item in pool:
		if item["rarity"] == desired_rarity:
			rarity_pool.append(item)
	var selected: Dictionary = rarity_pool[rng.randi_range(0, rarity_pool.size() - 1)]
	return selected.duplicate(true)


static func random_augment(rng: RandomNumberGenerator, excluded_names: Array = []) -> Dictionary:
	var pool := augments()
	var available: Array = []
	for item in pool:
		if not excluded_names.has(item["name"]):
			available.append(item)
	if available.is_empty():
		available = pool
	var rarity_roll := rng.randi_range(1, 100)
	var desired_rarity := "Common" if rarity_roll <= 60 else ("Uncommon" if rarity_roll <= 90 else "Rare")
	var rarity_pool: Array = []
	for item in available:
		if item["rarity"] == desired_rarity:
			rarity_pool.append(item)
	if rarity_pool.is_empty():
		rarity_pool = available
	var selected: Dictionary = rarity_pool[rng.randi_range(0, rarity_pool.size() - 1)]
	return selected.duplicate(true)


static func weighted_boss(rng: RandomNumberGenerator) -> Dictionary:
	var pool := boss_pool()
	var total_weight := 0
	for boss in pool:
		total_weight += int(boss["weight"])
	var roll := rng.randi_range(1, total_weight)
	for boss in pool:
		roll -= int(boss["weight"])
		if roll <= 0:
			return boss.duplicate(true)
	return pool[0].duplicate(true)
