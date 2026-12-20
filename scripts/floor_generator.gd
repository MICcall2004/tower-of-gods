class_name FloorGenerator
extends RefCounted

const FLOORS := 5


func generate(floor_index: int, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var room_count := 4 + floor_index
	var journal_index := rng.randi_range(1, room_count - 2)
	var rooms: Array[Dictionary] = []
	rooms.append({"type": "start", "enemies": 0, "floor": floor_index})
	for i in range(1, room_count - 1):
		if i == journal_index:
			rooms.append({"type": "journal", "enemies": 0, "floor": floor_index})
		else:
			rooms.append({"type": "combat", "enemies": floor_index + rng.randi_range(1, 2), "floor": floor_index})
	var last_type := "boss" if floor_index == FLOORS else "stairs"
	rooms.append({"type": last_type, "enemies": 0, "floor": floor_index})
	return rooms
