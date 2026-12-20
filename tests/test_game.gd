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


func test_main_has_player_hud_pet() -> bool:
	var game := _spawn_game()
	var ok: bool = (
		game.get_node_or_null("Player") != null
		and game.get_node_or_null("HUD") != null
		and game.get_node_or_null("Pet") != null
	)
	_cleanup_game(game)
	return ok


func test_player_died_once_applies_mutation_and_look() -> bool:
	var game := _spawn_game()
	game._on_player_died()
	var player := game.get_node("Player")
	var look := game.get_node("Player/Look")
	var mods: Dictionary = game.run.mutation.stat_modifiers()
	var part: String = game.run.mutation.mutated[0]
	var part_node := look.get_node(look.PART_NODES[part]) as CanvasItem
	var ok: bool = (
		game.run.mutation.deaths == 1
		and player.max_hp == player.BASE_MAX_HP + int(mods["max_hp"])
		and part_node.visible
	)
	_cleanup_game(game)
	return ok


func test_player_died_after_four_mutations_shows_ending() -> bool:
	var game := _spawn_game()
	game.run.mutation.mutated.assign(["left_arm", "right_arm", "legs", "eyes"])
	game.run.mutation.deaths = 4
	game._on_player_died()
	var ending := game.get_node("HUD/EndingOverlay") as CanvasItem
	var ok: bool = ending.visible
	_cleanup_game(game)
	return ok


func test_play_dialogue_pauses_and_unpauses_on_finish() -> bool:
	var game := _spawn_game()
	var tree := Engine.get_main_loop() as SceneTree
	var hud := game.get_node("HUD")
	var lines: Array[String] = ["첫 줄", "둘째 줄"]
	game.play_dialogue(lines)
	var paused_during: bool = tree.paused
	hud.advance_dialogue()
	var paused_middle: bool = tree.paused
	hud.advance_dialogue()
	var paused_after: bool = tree.paused
	var ok: bool = paused_during and paused_middle and not paused_after
	_cleanup_game(game)
	return ok
