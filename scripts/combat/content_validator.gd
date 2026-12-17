extends RefCounted

const EffectExecutor = preload("res://scripts/combat/effect_executor.gd")
const StatusEffectHandler = preload("res://scripts/combat/status_effect_handler.gd")

const PASSIVE_ONLY_EFFECTS := [
	"damage_bonus_percent", "flat_damage_bonus", "flat_block_bonus",
	"consumable_damage_bonus_percent", "repeat_consumable_damage", "crit_chance_percent",
]


static func validate(augments: Array, consumables: Array, base_actions: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	var names: Dictionary = {}
	for augment in augments:
		_validate_container(augment, "augment", names, errors)
		if not augment.has("slot") or not augment.has("archetype") or not augment.has("brand"):
			errors.append("Augment %s is missing slot, archetype, or brand metadata." % augment.get("name", "<unnamed>"))
		for ability in augment.get("abilities", []):
			_validate_ability(ability, String(augment.get("name", "<unnamed>")), errors)
		for passive in augment.get("passives", []):
			_validate_effects(passive.get("effects", []), String(augment.get("name", "<unnamed>")) + " passive", errors, true)

	for item in consumables:
		_validate_container(item, "consumable", names, errors)
		_validate_effects(item.get("effects", []), String(item.get("name", "<unnamed>")), errors)

	for action_name in base_actions:
		var action: Dictionary = base_actions[action_name]
		_validate_effects(action.get("effects", []), String(action.get("name", action_name)), errors)
	return errors


static func validate_echoes(echoes: Array) -> Array[String]:
	var errors: Array[String] = []
	var names: Dictionary = {}
	for echo in echoes:
		_validate_container(echo, "echo", names, errors)
		if not echo.has("trigger") or not echo.has("effects") or echo.get("effects", []).is_empty():
			errors.append("Echo %s is missing a trigger or effects." % echo.get("name", "<unnamed>"))
		for effect in echo.get("effects", []):
			if not effect is Dictionary or not effect.has("type"):
				errors.append("Echo %s contains an invalid effect." % echo.get("name", "<unnamed>"))
	return errors


static func _validate_container(container: Dictionary, container_type: String, names: Dictionary, errors: Array[String]) -> void:
	var name := String(container.get("name", ""))
	if name.is_empty():
		errors.append("%s container is missing a name." % container_type)
	elif names.has(name):
		errors.append("Duplicate content container name: %s." % name)
	else:
		names[name] = true


static func _validate_ability(ability: Dictionary, augment_name: String, errors: Array[String]) -> void:
	if not ability.has("name") or not ability.has("cost") or not ability.has("cooldown"):
		errors.append("Ability on %s is missing name, cost, or cooldown." % augment_name)
	_validate_effects(ability.get("effects", []), String(ability.get("name", augment_name)), errors)


static func _validate_effects(effects: Array, container_name: String, errors: Array[String], allow_passive_only: bool = false) -> void:
	if effects.is_empty():
		errors.append("%s has no effects." % container_name)
		return
	for effect in effects:
		if not effect is Dictionary:
			errors.append("%s contains a non-Dictionary effect." % container_name)
			continue
		var effect_type := String(effect.get("type", ""))
		if not EffectExecutor.supports(effect_type) and not (allow_passive_only and PASSIVE_ONLY_EFFECTS.has(effect_type)):
			errors.append("%s uses unregistered effect type '%s'." % [container_name, effect_type])
		if effect_type == "apply_status":
			var operation := String(effect.get("operation", "apply"))
			if operation == "apply" and not effect.has("status"):
				errors.append("%s applies a status without naming one." % container_name)
			elif operation == "apply" and not StatusEffectHandler.supports_status(String(effect.get("status", ""))):
				errors.append("%s applies unknown status '%s'." % [container_name, effect.get("status", "")])
			if operation == "apply":
				var target_mode := String(effect.get("target", "selected"))
				if target_mode not in ["selected", "selected_other", "all", "random_enemy", "above_hp_percent", "player", "self"]:
					errors.append("%s uses unsupported status target '%s'." % [container_name, target_mode])
				if target_mode == "above_hp_percent" and not effect.has("threshold"):
					errors.append("%s uses an HP-threshold status target without a threshold." % container_name)
		if effect_type == "arm_consumable_modifier":
			if not effect.has("modifier") or not effect.has("amount"):
				errors.append("%s arms a consumable modifier without naming its modifier and amount." % container_name)
			if bool(effect.get("choose_item", false)) and not bool(effect.get("single_target_only", false)):
				errors.append("%s chooses a consumable without limiting it to single-target damage items." % container_name)
		if effect_type == "deploy_combat_drone":
			if int(effect.get("hp", 0)) <= 0 or int(effect.get("duration", 0)) <= 0 or int(effect.get("damage", 0)) < 0:
				errors.append("%s deploys a drone with invalid HP, damage, or duration." % container_name)
