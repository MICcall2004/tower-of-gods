extends RefCounted


func _make_rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func test_start_floor_initializes_start_room() -> bool:
	var state := RunState.new()
	state.start_floor(_make_rng(1))
	return state.current_room()["type"] == "start" and state.room_index == 0


func test_advance_moves_to_next_room() -> bool:
	var state := RunState.new()
	var rng := _make_rng(2)
	state.start_floor(rng)
	var result := state.advance(rng)
	return result == "room" and state.room_index == 1


func test_advance_from_stairs_starts_next_floor() -> bool:
	var state := RunState.new()
	var rng := _make_rng(3)
	state.start_floor(rng)
	state.room_index = state.rooms.size() - 1
	if state.current_room()["type"] != "stairs":
		return false
	var result := state.advance(rng)
	return (
		result == "floor"
		and state.floor_index == 2
		and state.room_index == 0
		and state.current_room()["type"] == "start"
	)


func test_advance_from_boss_defeats_boss() -> bool:
	var state := RunState.new()
	var rng := _make_rng(4)
	state.floor_index = FloorGenerator.FLOORS
	state.start_floor(rng)
	state.room_index = state.rooms.size() - 1
	if state.current_room()["type"] != "boss":
		return false
	return state.advance(rng) == "boss_defeated"


func test_on_player_died_respawns_until_fifth_death() -> bool:
	var state := RunState.new()
	var rng := _make_rng(5)
	state.floor_index = 3
	state.start_floor(rng)
	for _i in range(4):
		state.room_index = 1
		var result := state.on_player_died(rng)
		if (
			result != "respawn"
			or state.floor_index != 3
			or state.room_index != 0
			or state.current_room()["type"] != "start"
		):
			return false
	return state.on_player_died(rng) == "game_over"
