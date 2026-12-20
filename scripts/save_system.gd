class_name SaveSystem
extends RefCounted

const SAVE_PATH := "user://save.json"
const VERSION := 1
const REQUIRED_KEYS := ["version", "floor_index", "corruption", "chosen_floors", "deaths", "mutated"]


static func to_dict(run: RunState) -> Dictionary:
	return {
		"version": VERSION,
		"floor_index": run.floor_index,
		"corruption": run.corruption,
		"chosen_floors": run.chosen_floors.duplicate(),
		"deaths": run.mutation.deaths,
		"mutated": run.mutation.mutated.duplicate(),
	}


static func apply(run: RunState, data: Dictionary) -> bool:
	for key in REQUIRED_KEYS:
		if not data.has(key):
			return false
	var version := _as_int(data["version"])
	var floor_index := _as_int(data["floor_index"])
	var corruption := _as_int(data["corruption"])
	var deaths := _as_int(data["deaths"])
	if version != VERSION:
		return false
	if floor_index < 1 or floor_index > FloorGenerator.FLOORS:
		return false
	if corruption < 0 or deaths < 0:
		return false
	if typeof(data["chosen_floors"]) != TYPE_ARRAY or typeof(data["mutated"]) != TYPE_ARRAY:
		return false
	var chosen_floors: Array[int] = []
	for item in data["chosen_floors"]:
		var floor_num := _as_int(item)
		if floor_num < 1 or floor_num > FloorGenerator.FLOORS:
			return false
		chosen_floors.append(floor_num)
	var mutated: Array[String] = []
	for part in data["mutated"]:
		if typeof(part) != TYPE_STRING or not MutationSystem.PARTS.has(part):
			return false
		mutated.append(part)
	run.floor_index = floor_index
	run.room_index = 0
	run.corruption = corruption
	run.chosen_floors = chosen_floors
	run.mutation.deaths = deaths
	run.mutation.mutated = mutated
	return true


static func save(run: RunState, path: String = SAVE_PATH) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(to_dict(run)))
	file.close()
	return true


static func load_into(run: RunState, path: String = SAVE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return false
	return apply(run, json.data)


static func has_save(path: String = SAVE_PATH) -> bool:
	return FileAccess.file_exists(path)


static func delete_save(path: String = SAVE_PATH) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


static func _as_int(value: Variant) -> int:
	if typeof(value) == TYPE_INT:
		return value
	if typeof(value) == TYPE_FLOAT and is_finite(value) and floor(value) == value:
		return int(value)
	return -1
