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


func _advance_to_choices(hud: Node) -> void:
	for _i in range(20):
		if hud.is_choice_open():
			return
		hud.advance_dialogue()


func test_play_sequence_chains_and_calls_then() -> bool:
	var game := _spawn_game()
	var tree := Engine.get_main_loop() as SceneTree
	var hud := game.get_node("HUD")
	var state := {"order": [], "done": false}
	game.play_sequence(["첫째"], func() -> void:
		state["order"].append("first")
		game.play_sequence(["둘째"], func() -> void:
			state["order"].append("second")
			state["done"] = true
		)
	)
	var paused_first: bool = tree.paused
	hud.advance_dialogue()
	var after_first: bool = state["order"] == ["first"] and not state["done"] and tree.paused
	hud.advance_dialogue()
	var ok: bool = (
		paused_first
		and after_first
		and state["order"] == ["first", "second"]
		and state["done"]
		and not tree.paused
	)
	_cleanup_game(game)
	return ok


func test_journal_choice_power_increases_corruption_and_damage() -> bool:
	var game := _spawn_game()
	var tree := Engine.get_main_loop() as SceneTree
	var hud := game.get_node("HUD")
	var player := game.get_node("Player")
	var before_damage: int = player.damage
	game._on_journal_opened()
	hud.advance_dialogue()
	_advance_to_choices(hud)
	var paused_on_choice: bool = tree.paused and hud.is_choice_open()
	hud._choose(0)
	var ok: bool = (
		paused_on_choice
		and game.run.corruption == 1
		and player.damage == before_damage + 1
		and not tree.paused
	)
	_cleanup_game(game)
	return ok


func test_journal_choice_mercy_restores_full_hp() -> bool:
	var game := _spawn_game()
	var tree := Engine.get_main_loop() as SceneTree
	var hud := game.get_node("HUD")
	var player := game.get_node("Player")
	player.hp = 1
	game._on_journal_opened()
	hud.advance_dialogue()
	_advance_to_choices(hud)
	hud._choose(1)
	var ok: bool = (
		player.hp == player.max_hp
		and game.run.corruption == 0
		and not tree.paused
	)
	_cleanup_game(game)
	return ok


func test_death_preserves_corruption_damage_bonus() -> bool:
	var game := _spawn_game()
	var player := game.get_node("Player")
	game.run.apply_choice("power")
	game.run.apply_choice("power")
	game._on_player_died()
	var mods: Dictionary = game.run.mutation.stat_modifiers()
	var raw_damage := float(mods["damage"])
	var base_damage := maxi(1, roundi(raw_damage))
	if raw_damage > 1.0 and base_damage < 2:
		base_damage = 2
	var ok: bool = player.damage == base_damage + game.run.corruption
	_cleanup_game(game)
	return ok
