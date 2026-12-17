extends RefCounted

const FloorData = preload("res://scripts/floor_one_data.gd")
const MIN_ENCOUNTER_ROWS := 8
const MAX_ENCOUNTER_ROWS := 10
const RANDOM_ENCOUNTER_TITLES := ["Fractured Hallway", "Echoing Guest Wing", "Unknown Signal"]


static func generate(rng: RandomNumberGenerator, boss: Dictionary) -> Dictionary:
	var layout_id := rng.randi_range(0, 2)
	var encounter_row_count := rng.randi_range(MIN_ENCOUNTER_ROWS, MAX_ENCOUNTER_ROWS)
	var rows: Array = [[_make_node("combat", "Luxury Checkpoint", 0)]]
	var event_title_index := 0
	var previous_row_has_rest := false

	for row_index in range(1, encounter_row_count):
		var row_types: Array = _row_node_types(row_index, layout_id, rng)
		var combat_node_indices: Array[int] = []
		for node_index in range(row_types.size()):
			if String(row_types[node_index]) == "combat":
				combat_node_indices.append(node_index)
		if row_index >= 2 and row_index <= encounter_row_count - 2 and not previous_row_has_rest and not combat_node_indices.is_empty() and rng.randi_range(0, 99) < 25:
			row_types[combat_node_indices[rng.randi_range(0, combat_node_indices.size() - 1)]] = "rest"
		var row_nodes: Array[Dictionary] = []
		previous_row_has_rest = false
		for node_index in range(row_types.size()):
			var node_type := String(row_types[node_index])
			var node := _make_random_node(node_type, rng, event_title_index)
			if node_type == "event":
				event_title_index += 1
			elif node_type == "rest":
				node = _make_node("rest", "Waystation")
				previous_row_has_rest = true
			row_nodes.append(node)
		rows.append(row_nodes)

	rows.append([_make_node("rest", "Broken Reception")])
	rows.append([_make_node("boss", String(boss.get("name", "Floor Boss")))])
	_assign_node_ids(rows)
	_connect_rows(rows)

	var node_by_id: Dictionary = {}
	for row in rows:
		for node in row:
			node_by_id[node["id"]] = node

	return {
		"floor": 1,
		"layout_id": layout_id,
		"rows": rows,
		"nodes": node_by_id,
		"start_id": String(rows[0][0]["id"]),
	}


static func _row_node_types(row_index: int, layout_id: int, rng: RandomNumberGenerator) -> Array:
	match row_index:
		1:
			return ["event", "combat"] if layout_id % 2 == 0 else ["combat", "event"]
		2:
			return ["elite", "shop"] if layout_id != 1 else ["shop", "elite"]
		3:
			return ["event", "combat"] if layout_id != 2 else ["combat", "event"]
		4:
			return ["shop", "combat"] if layout_id % 2 == 0 else ["combat", "shop"]
		5:
			return ["elite", "combat"] if layout_id != 2 else ["combat", "elite"]
		_:
			var types: Array[String] = []
			for index in range(2):
				var roll := rng.randi_range(0, 99)
				if roll < 55:
					types.append("combat")
				elif roll < 73:
					types.append("event")
				elif roll < 88:
					types.append("elite")
				else:
					types.append("shop")
			return types


static func _make_random_node(node_type: String, rng: RandomNumberGenerator, event_title_index: int) -> Dictionary:
	match node_type:
		"combat":
			var encounter_templates := FloorData.encounters()
			var combat_indices: Array[int] = []
			for index in range(encounter_templates.size()):
				if String(encounter_templates[index].get("kind", "")) == "combat":
					combat_indices.append(index)
			var combat_index := combat_indices[rng.randi_range(0, combat_indices.size() - 1)]
			return _make_node("combat", String(encounter_templates[combat_index]["title"]), combat_index)
		"elite":
			return _make_node("elite", "Chrome Butler", 2)
		"shop":
			return _make_node("shop", "Rogue AI Trader")
		"rest":
			return _make_node("rest", "Waystation")
		"event":
			return _make_node("event", RANDOM_ENCOUNTER_TITLES[mini(event_title_index, RANDOM_ENCOUNTER_TITLES.size() - 1)])
		_:
			push_error("Unsupported generated map node type: %s" % node_type)
			return _make_node("combat", "Luxury Checkpoint", 0)


static func _assign_node_ids(rows: Array) -> void:
	for row_index in range(rows.size()):
		var row_nodes: Array = rows[row_index]
		for column in range(row_nodes.size()):
			var node: Dictionary = row_nodes[column]
			node["row"] = row_index
			node["column"] = column
			node["id"] = "r%dn%d" % [row_index, column]
			row_nodes[column] = node


static func _connect_rows(rows: Array) -> void:
	for row_index in range(rows.size() - 1):
		var current_row: Array = rows[row_index]
		var next_row: Array = rows[row_index + 1]
		for node_index in range(current_row.size()):
			var destinations := _overlapping_destinations(node_index, current_row.size(), next_row.size())
			var connections: Array[String] = []
			for destination in destinations:
				connections.append(String(next_row[int(destination)]["id"]))
			current_row[node_index]["connections"] = connections


static func _overlapping_destinations(source_index: int, source_count: int, destination_count: int) -> Array[int]:
	var start := floori(float(source_index) * float(destination_count) / float(source_count))
	var end := ceili(float(source_index + 1) * float(destination_count) / float(source_count))
	var destinations: Array[int] = []
	for destination in range(start, mini(end, destination_count)):
		destinations.append(destination)
	if destinations.is_empty():
		destinations.append(clampi(start, 0, destination_count - 1))
	return destinations


static func _make_node(node_type: String, title: String, encounter_index: int = -1) -> Dictionary:
	return {
		"id": "",
		"type": node_type,
		"title": title,
		"row": -1,
		"column": 0,
		"encounter_index": encounter_index,
		"connections": [],
	}
