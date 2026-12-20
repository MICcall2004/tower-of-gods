extends RefCounted

const PLAYER_SCENE := preload("res://scenes/player.tscn")


func _make_player() -> CharacterBody2D:
	return PLAYER_SCENE.instantiate() as CharacterBody2D


func test_take_damage_reduces_hp() -> bool:
	var player := _make_player()
	player.take_damage(2)
	var ok: bool = player.hp == 3
	player.free()
	return ok


func test_died_emits_only_once() -> bool:
	var player := _make_player()
	var died_count := [0]
	player.died.connect(func() -> void: died_count[0] += 1)
	player.take_damage(5)
	player.take_damage(3)
	var ok: bool = player.hp == 0 and died_count[0] == 1
	player.free()
	return ok


func test_roll_makes_invulnerable_and_ignores_damage() -> bool:
	var player := _make_player()
	var started: bool = player.start_roll(Vector2.RIGHT)
	var invuln: bool = player.is_invulnerable()
	player.take_damage(2)
	var ok: bool = started and invuln and player.hp == 5
	player.free()
	return ok


func test_roll_returns_false_during_cooldown() -> bool:
	var player := _make_player()
	var first: bool = player.start_roll(Vector2.RIGHT)
	var second: bool = player.start_roll(Vector2.LEFT)
	player._physics_process(player.ROLL_TIME)
	var invuln_after_roll: bool = player.is_invulnerable()
	var during_cooldown: bool = player.start_roll(Vector2.LEFT)
	player._physics_process(player.ROLL_COOLDOWN)
	var after_cooldown: bool = player.start_roll(Vector2.LEFT)
	var ok: bool = first and not second and not invuln_after_roll and not during_cooldown and after_cooldown
	player.free()
	return ok


func test_hitbox_rotates_around_player() -> bool:
	var player := _make_player()
	var hitbox := player.get_node("Hitbox") as Area2D
	var shape := hitbox.get_node("CollisionShape2D") as CollisionShape2D
	hitbox.rotation = 0.0
	var right_pos: Vector2 = player.get_transform() * hitbox.get_transform() * shape.position
	hitbox.rotation = PI
	var left_pos: Vector2 = player.get_transform() * hitbox.get_transform() * shape.position
	var ok: bool = hitbox.position == Vector2.ZERO and right_pos.x > player.position.x and left_pos.x < player.position.x
	player.free()
	return ok
