class_name RunState
extends RefCounted

var floor_index := 1
var room_index := 0
var corruption := 0
var mutation := MutationSystem.new()
var rooms: Array[Dictionary] = []
var chosen_floors: Array[int] = []


func start_floor(rng: RandomNumberGenerator) -> void:
	rooms = FloorGenerator.new().generate(floor_index, rng)
	room_index = 0


func current_room() -> Dictionary:
	return rooms[room_index]


func advance(rng: RandomNumberGenerator) -> String:
	var room_type: String = current_room()["type"]
	if room_type == "boss":
		return "boss_defeated"
	if room_type == "stairs":
		floor_index += 1
		start_floor(rng)
		return "floor"
	room_index += 1
	return "room"


func on_player_died(rng: RandomNumberGenerator) -> String:
	if mutation.die(rng) == "":
		return "game_over"
	start_floor(rng)
	return "respawn"


func apply_choice(effect: String) -> void:
	if effect == "power":
		corruption += 1
	if not chosen_floors.has(floor_index):
		chosen_floors.append(floor_index)


func has_chosen(floor_index: int) -> bool:
	return chosen_floors.has(floor_index)


func ending() -> String:
	return "true" if mutation.deaths + corruption <= MutationSystem.TRUE_ENDING_MAX_DEATHS else "bad"
