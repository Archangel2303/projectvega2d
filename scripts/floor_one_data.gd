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
	return [
		{
			"name": "Jury-Rigged Exo-Arm",
			"slot": "Arm",
			"rarity": "Common",
			"archetype": "Meatbag",
			"brand": "Riskrunner",
			"extra": "At less than 50% HP, deal +10% damage.",
			"softcap": 0,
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
			"brand": "Riskrunner",
			"extra": "Deal +10% damage while below 50% HP.",
			"softcap": 0,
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
			"brand": "Riskrunner",
			"extra": "+5 Max HP.",
			"max_hp_bonus": 5,
			"softcap": 0,
			"abilities": [
				_ability("Adrenal Surge", 1, 3, [
					{"type": "damage_buff", "amount": 25, "duration": 2},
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
			"brand": "Riskrunner",
			"extra": "+5% critical chance below 50% HP.",
			"softcap": 0,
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
			"brand": "Riskrunner",
			"extra": "+10% damage while below 50% HP.",
			"softcap": 0,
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
			"brand": "Meatpurist",
			"extra": "+4 Max HP.",
			"max_hp_bonus": 4,
			"softcap": 0,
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
			"brand": "Meatpurist",
			"extra": "+3 Max HP.",
			"max_hp_bonus": 3,
			"softcap": 0,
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
			"brand": "Meatpurist",
			"extra": "+3 Max HP.",
			"max_hp_bonus": 3,
			"softcap": 0,
			"abilities": [
				_ability("Stomp", 1, 1, [{"type": "damage", "amount": 8, "target": "all"}]),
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
			"archetype": "Meatbag",
			"brand": "Netrunner",
			"extra": "First Hacked application each combat grants 5 Block.",
			"softcap": 4,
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
			"archetype": "Meatbag",
			"brand": "Netrunner",
			"extra": "+10% damage vs Hacked targets.",
			"softcap": 5,
			"passives": [
				{"trigger": "damage", "effects": [{"type": "damage_bonus_percent", "amount": 10, "condition": {"target_status": "hacked"}}]},
			],
			"abilities": [
				_ability("Data Puncture", 1, 1, [
					{"type": "damage", "amount": 8, "target": "selected"},
					{"type": "apply_status", "status": "hacked", "duration": 1, "target": "selected"},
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
			"archetype": "Meatbag",
			"brand": "Netrunner",
			"extra": "Start combat by applying Hacked to a random enemy.",
			"softcap": 3,
			"passives": [
				{"trigger": "combat_start", "effects": [{"type": "apply_status", "status": "hacked", "duration": 1, "target": "random_enemy"}]},
			],
			"abilities": [
				_ability("Router Surge", 0, 4, [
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
			"archetype": "Meatbag",
			"brand": "Netrunner",
			"extra": "Signal Blackout deals 10 bonus damage to enemies that are already Hacked.",
			"softcap": 6,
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
			"archetype": "Meatbag",
			"brand": "Chrome Titan",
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
			"brand": "Meatpurist",
			"extra": "+5 Max HP.",
			"max_hp_bonus": 5,
			"softcap": 0,
			"abilities": [
				_ability("Battle Focus", 0, 3, [{"type": "damage_buff", "amount": 25, "duration": 2}]),
				_ability("Shout of Defiance", 1, 3, [{"type": "block", "amount": 5}]),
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
			"archetype": "Meatbag",
			"brand": "Netrunner",
			"extra": "Disruptive scans leave targets Shellcracked or strengthen your own Clarity.",
			"softcap": 5,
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
			"brand": "Riskrunner",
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
			"brand": "Chrome Titan",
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
