extends RefCounted

const TEST_PATH := "user://test_save.json"


func _make_populated_run() -> RunState:
	var run := RunState.new()
	run.floor_index = 3
	run.room_index = 2
	run.corruption = 2
	run.chosen_floors = [1, 3]
	run.mutation.deaths = 2
	run.mutation.mutated = ["left_arm", "eyes"]
	return run


func test_save_and_load_into_restores_state() -> bool:
	SaveSystem.delete_save(TEST_PATH)
	var source := _make_populated_run()
	var saved := SaveSystem.save(source, TEST_PATH)
	var loaded := RunState.new()
	loaded.room_index = 4
	var ok := SaveSystem.load_into(loaded, TEST_PATH)
	SaveSystem.delete_save(TEST_PATH)
	return (
		saved
		and ok
		and loaded.floor_index == 3
		and loaded.room_index == 0
		and loaded.corruption == 2
		and loaded.chosen_floors == [1, 3]
		and loaded.mutation.deaths == 2
		and loaded.mutation.mutated == ["left_arm", "eyes"]
	)


func test_has_save_and_delete_save() -> bool:
	SaveSystem.delete_save(TEST_PATH)
	if SaveSystem.has_save(TEST_PATH):
		return false
	var run := RunState.new()
	if not SaveSystem.save(run, TEST_PATH):
		return false
	var existed := SaveSystem.has_save(TEST_PATH)
	SaveSystem.delete_save(TEST_PATH)
	return existed and not SaveSystem.has_save(TEST_PATH)


func test_broken_json_returns_false_without_modifying_run() -> bool:
	SaveSystem.delete_save(TEST_PATH)
	var file := FileAccess.open(TEST_PATH, FileAccess.WRITE)
	file.store_string("{not valid json")
	file.close()
	var run := _make_populated_run()
	var ok := SaveSystem.load_into(run, TEST_PATH)
	SaveSystem.delete_save(TEST_PATH)
	return (
		not ok
		and run.floor_index == 3
		and run.room_index == 2
		and run.corruption == 2
		and run.chosen_floors == [1, 3]
		and run.mutation.deaths == 2
		and run.mutation.mutated == ["left_arm", "eyes"]
	)


func test_apply_rejects_invalid_floor_and_unknown_part() -> bool:
	var run := _make_populated_run()
	var base := SaveSystem.to_dict(run)

	var low_floor := base.duplicate(true)
	low_floor["floor_index"] = 0
	var high_floor := base.duplicate(true)
	high_floor["floor_index"] = 9
	var bad_part := base.duplicate(true)
	bad_part["mutated"] = ["wings"]

	var r1 := SaveSystem.apply(run, low_floor)
	var r2 := SaveSystem.apply(run, high_floor)
	var r3 := SaveSystem.apply(run, bad_part)
	return (
		not r1
		and not r2
		and not r3
		and run.floor_index == 3
		and run.room_index == 2
		and run.corruption == 2
		and run.chosen_floors == [1, 3]
		and run.mutation.deaths == 2
		and run.mutation.mutated == ["left_arm", "eyes"]
	)
