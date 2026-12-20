extends RefCounted

const MAIN_SCENE := preload("res://scenes/main.tscn")
const TEST_SAVE_PATH := "user://test_save.json"


func _spawn_game() -> Node2D:
	var game := MAIN_SCENE.instantiate() as Node2D
	game.save_path = TEST_SAVE_PATH
	var tree := Engine.get_main_loop() as SceneTree
	tree.root.add_child(game)
	return game


func _cleanup_game(game: Node2D) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	tree.paused = false
	if is_instance_valid(game):
		if game.get_parent():
			game.get_parent().remove_child(game)
		game.free()
	SaveSystem.delete_save(TEST_SAVE_PATH)


func test_apply_choice_marks_current_floor_chosen() -> bool:
	var state := RunState.new()
	state.apply_choice("power")
	return state.has_chosen(state.floor_index)


func test_has_chosen_is_false_for_other_floor() -> bool:
	var state := RunState.new()
	state.apply_choice("power")
	return not state.has_chosen(state.floor_index + 1)


func test_has_chosen_persists_after_player_died() -> bool:
	var state := RunState.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	state.start_floor(rng)
	state.apply_choice("mercy")
	state.on_player_died(rng)
	return state.has_chosen(state.floor_index)


func test_journal_opened_skips_choice_when_already_chosen() -> bool:
	var game := _spawn_game()
	var tree := Engine.get_main_loop() as SceneTree
	var hud := game.get_node("HUD")
	game.run.apply_choice("power")
	game._on_journal_opened()
	var dialogue_shown: bool = hud.is_dialogue_open()
	hud.advance_dialogue()
	var ok: bool = (
		dialogue_shown
		and not hud.is_choice_open()
		and not hud.is_dialogue_open()
		and not tree.paused
	)
	_cleanup_game(game)
	return ok
