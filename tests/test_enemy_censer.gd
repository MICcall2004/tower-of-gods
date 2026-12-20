extends RefCounted

const CENSER_SCENE := preload("res://scenes/enemy_censer.tscn")
const PLAYER_SCENE := preload("res://scenes/player.tscn")


class DummyTarget extends Node2D:
	var hp := 5

	func take_damage(amount: int) -> void:
		hp -= amount


func test_enters_telegraph_at_distance_100_and_locks_pos() -> bool:
	var enemy := CENSER_SCENE.instantiate()
	enemy.hp = enemy.max_hp
	enemy.position = Vector2.ZERO
	var target := DummyTarget.new()
	target.position = Vector2(100.0, 0.0)
	enemy.target = target
	enemy._physics_process(0.016)
	var ok: bool = (
		enemy.state == "telegraph"
		and enemy.telegraph_pos.is_equal_approx(Vector2(100.0, 0.0))
		and enemy.max_hp == 5
		and is_equal_approx(enemy.speed, 55.0)
		and enemy.contact_damage == 0
	)
	enemy.free()
	target.free()
	return ok


func test_slam_damages_target_inside_circle() -> bool:
	var enemy := CENSER_SCENE.instantiate()
	enemy.hp = enemy.max_hp
	enemy.position = Vector2.ZERO
	var target := DummyTarget.new()
	target.position = Vector2(100.0, 0.0)
	enemy.target = target
	enemy._physics_process(0.016)
	enemy._physics_process(0.8)
	var ok: bool = target.hp == 4 and enemy.state == "recover"
	enemy.free()
	target.free()
	return ok


func test_slam_misses_target_outside_circle() -> bool:
	var enemy := CENSER_SCENE.instantiate()
	enemy.hp = enemy.max_hp
	enemy.position = Vector2.ZERO
	var target := DummyTarget.new()
	target.position = Vector2(100.0, 0.0)
	enemy.target = target
	enemy._physics_process(0.016)
	target.position = Vector2(200.0, 0.0)
	enemy._physics_process(0.8)
	var ok: bool = target.hp == 5 and enemy.state == "recover"
	enemy.free()
	target.free()
	return ok


func test_recover_returns_to_chase_after_one_second() -> bool:
	var enemy := CENSER_SCENE.instantiate()
	enemy.hp = enemy.max_hp
	enemy.position = Vector2.ZERO
	var target := DummyTarget.new()
	target.position = Vector2(100.0, 0.0)
	enemy.target = target
	enemy._physics_process(0.016)
	enemy._physics_process(0.8)
	var in_recover: bool = enemy.state == "recover"
	enemy._physics_process(0.5)
	var still_recover: bool = enemy.state == "recover" and enemy.velocity == Vector2.ZERO
	enemy._physics_process(0.5)
	var back_to_chase: bool = enemy.state == "chase"
	enemy.free()
	target.free()
	return in_recover and still_recover and back_to_chase


func test_zero_damage_does_not_trigger_invulnerability_or_hurt() -> bool:
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	var hurt_count := [0]
	player.hurt.connect(func() -> void: hurt_count[0] += 1)
	var initial_hp: int = player.hp
	player.take_damage(0)
	var ok: bool = (
		not player.is_invulnerable()
		and player.hp == initial_hp
		and hurt_count[0] == 0
	)
	player.free()
	return ok
