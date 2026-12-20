extends RefCounted

const PLAYER_SCENE := preload("res://scenes/player.tscn")


func _make_player() -> CharacterBody2D:
	return PLAYER_SCENE.instantiate() as CharacterBody2D


func test_apply_default_modifiers() -> bool:
	var player := _make_player()
	player.apply_modifiers({"damage": 1.0, "speed": 1.0, "vision": 1.0, "max_hp": 0})
	var ok: bool = is_equal_approx(player.speed, 200.0) and player.damage == 1 and player.max_hp == 5
	player.free()
	return ok


func test_apply_damage_modifier_rounds_up_above_one() -> bool:
	var player := _make_player()
	player.apply_modifiers({"damage": 1.3, "speed": 1.0, "vision": 1.0, "max_hp": 0})
	var ok: bool = player.damage == 2
	player.free()
	return ok


func test_apply_max_hp_modifier_and_reset_hp() -> bool:
	var player := _make_player()
	player.apply_modifiers({"damage": 1.0, "speed": 1.0, "vision": 1.0, "max_hp": 2})
	player.reset_hp()
	var ok: bool = player.max_hp == 7 and player.hp == 7
	player.free()
	return ok


func test_reset_hp_allows_died_signal_again() -> bool:
	var player := _make_player()
	var died_count := [0]
	player.died.connect(func() -> void: died_count[0] += 1)
	player.take_damage(5)
	player.reset_hp()
	player.take_damage(5)
	var ok: bool = died_count[0] == 2
	player.free()
	return ok


func test_apply_speed_modifier() -> bool:
	var player := _make_player()
	player.apply_modifiers({"damage": 1.0, "speed": 1.3, "vision": 1.0, "max_hp": 0})
	var ok: bool = is_equal_approx(player.speed, 260.0)
	player.free()
	return ok
