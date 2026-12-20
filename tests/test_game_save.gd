extends RefCounted

const MAIN_SCENE := preload("res://scenes/main.tscn")
const TEST_SAVE_PATH := "user://test_save.json"


func _spawn_game() -> Node2D:
	var game := MAIN_SCENE.instantiate() as Node2D
	game.save_path = TEST_SAVE_PATH
	game.change_scene = false
	var tree := Engine.get_main_loop() as SceneTree
	tree.root.add_child(game)
	return game


func _cleanup_game(game: Node2D) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	tree.paused = false
	Engine.time_scale = 1.0
	Engine.set_meta("continue_run", false)
	if is_instance_valid(game):
		if game.get_parent():
			game.get_parent().remove_child(game)
		game.free()
	SaveSystem.delete_save(TEST_SAVE_PATH)


func test_continue_run_restores_floor_mutation_and_corruption() -> bool:
	SaveSystem.delete_save(TEST_SAVE_PATH)
	var saved_run := RunState.new()
	saved_run.floor_index = 3
	saved_run.mutation.deaths = 1
	saved_run.mutation.mutated = ["eyes"]
	saved_run.corruption = 1
	SaveSystem.save(saved_run, TEST_SAVE_PATH)
	Engine.set_meta("continue_run", true)
	var game := _spawn_game()
	var player := game.get_node("Player")
	var eyes := game.get_node("Player/Look/Eyes") as CanvasItem
	var mods: Dictionary = game.run.mutation.stat_modifiers()
	var raw_damage := float(mods["damage"])
	var base_damage := maxi(1, roundi(raw_damage))
	if raw_damage > 1.0 and base_damage < 2:
		base_damage = 2
	var ok: bool = (
		game.run.floor_index == 3
		and eyes.visible
		and player.damage == base_damage + 1
		and not bool(Engine.get_meta("continue_run"))
	)
	_cleanup_game(game)
	return ok


func test_floor_transition_saves_new_floor() -> bool:
	SaveSystem.delete_save(TEST_SAVE_PATH)
	var game := _spawn_game()
	game.run.room_index = game.run.rooms.size() - 1
	game._on_exit_entered()
	game.get_node("FloorTransition").skip()
	var loaded := RunState.new()
	var ok: bool = SaveSystem.load_into(loaded, TEST_SAVE_PATH) and loaded.floor_index == 2
	_cleanup_game(game)
	return ok


func test_pause_menu_save_requested_creates_save_file() -> bool:
	SaveSystem.delete_save(TEST_SAVE_PATH)
	var game := _spawn_game()
	SaveSystem.delete_save(TEST_SAVE_PATH)
	var missing_before: bool = not SaveSystem.has_save(TEST_SAVE_PATH)
	game.get_node("PauseMenu").save_requested.emit()
	var exists_after: bool = SaveSystem.has_save(TEST_SAVE_PATH)
	_cleanup_game(game)
	return missing_before and exists_after


func test_ending_finished_deletes_save_file() -> bool:
	SaveSystem.delete_save(TEST_SAVE_PATH)
	var game := _spawn_game()
	var existed_before: bool = SaveSystem.has_save(TEST_SAVE_PATH)
	game._finish("true")
	game._on_ending_finished()
	var deleted_after: bool = not SaveSystem.has_save(TEST_SAVE_PATH)
	_cleanup_game(game)
	return existed_before and deleted_after
