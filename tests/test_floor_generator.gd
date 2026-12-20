extends RefCounted


func _make_rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func test_first_room_is_start() -> bool:
	var generator := FloorGenerator.new()
	for floor_index in range(1, FloorGenerator.FLOORS + 1):
		var rooms := generator.generate(floor_index, _make_rng(floor_index))
		if rooms[0]["type"] != "start" or rooms[0]["enemies"] != 0:
			return false
	return true


func test_last_room_is_stairs_or_boss() -> bool:
	var generator := FloorGenerator.new()
	for floor_index in range(1, FloorGenerator.FLOORS + 1):
		var rooms := generator.generate(floor_index, _make_rng(floor_index))
		var last_room: Dictionary = rooms[rooms.size() - 1]
		var expected_type := "boss" if floor_index == FloorGenerator.FLOORS else "stairs"
		if last_room["type"] != expected_type or last_room["enemies"] != 0:
			return false
	return true


func test_room_count() -> bool:
	var generator := FloorGenerator.new()
	for floor_index in range(1, FloorGenerator.FLOORS + 1):
		var rooms := generator.generate(floor_index, _make_rng(floor_index))
		if rooms.size() != 4 + floor_index:
			return false
	return true


func test_same_seed_produces_same_result() -> bool:
	var generator := FloorGenerator.new()
	for floor_index in range(1, FloorGenerator.FLOORS + 1):
		var first := generator.generate(floor_index, _make_rng(42 + floor_index))
		var second := generator.generate(floor_index, _make_rng(42 + floor_index))
		if first != second:
			return false
	return true


func test_exactly_one_journal_room_per_floor() -> bool:
	var generator := FloorGenerator.new()
	for floor_index in range(1, FloorGenerator.FLOORS + 1):
		var rooms := generator.generate(floor_index, _make_rng(100 + floor_index))
		var journal_count := 0
		for i in range(1, rooms.size() - 1):
			if rooms[i]["type"] == "journal":
				journal_count += 1
				if rooms[i]["enemies"] != 0:
					return false
		if journal_count != 1:
			return false
	return true


func test_combat_room_enemies_in_range() -> bool:
	var generator := FloorGenerator.new()
	for floor_index in range(1, FloorGenerator.FLOORS + 1):
		for seed_value in range(1, 21):
			var rooms := generator.generate(floor_index, _make_rng(seed_value))
			for room in rooms:
				if room["type"] == "combat":
					var enemies: int = room["enemies"]
					if enemies < floor_index + 1 or enemies > floor_index + 2:
						return false
	return true
