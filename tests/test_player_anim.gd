extends RefCounted

const PLAYER_SCENE := preload("res://scenes/player.tscn")


func _make_player() -> CharacterBody2D:
	return PLAYER_SCENE.instantiate() as CharacterBody2D


func test_take_damage_sets_invulnerable_and_emits_hurt() -> bool:
	var player := _make_player()
	var hurt_count := [0]
	player.hurt.connect(func() -> void: hurt_count[0] += 1)
	player.take_damage(1)
	var ok: bool = player.is_invulnerable() and hurt_count[0] == 1 and player.hp == 4
	player.free()
	return ok


func test_hurt_iframes_ignore_additional_damage() -> bool:
	var player := _make_player()
	var hurt_count := [0]
	player.hurt.connect(func() -> void: hurt_count[0] += 1)
	player.take_damage(1)
	player.take_damage(2)
	var ok: bool = player.hp == 4 and hurt_count[0] == 1
	player.free()
	return ok


func test_can_take_damage_again_after_hurt_iframes() -> bool:
	var player := _make_player()
	var hurt_count := [0]
	player.hurt.connect(func() -> void: hurt_count[0] += 1)
	player.take_damage(1)
	player._physics_process(player.HURT_IFRAMES)
	var invuln_after: bool = player.is_invulnerable()
	player.take_damage(1)
	var ok: bool = not invuln_after and player.hp == 3 and hurt_count[0] == 2
	player.free()
	return ok


func test_reset_hp_clears_hurt_iframes() -> bool:
	var player := _make_player()
	player.take_damage(1)
	player.reset_hp()
	var invuln_after_reset: bool = player.is_invulnerable()
	player.take_damage(1)
	var ok: bool = not invuln_after_reset and player.hp == 4
	player.free()
	return ok
