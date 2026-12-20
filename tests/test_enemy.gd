extends RefCounted

const EnemyScript := preload("res://scripts/enemy.gd")


func test_take_damage_reduces_hp() -> bool:
	var enemy := EnemyScript.new()
	enemy.hp = enemy.max_hp
	enemy.take_damage(1)
	var ok := enemy.hp == 2
	enemy.free()
	return ok


func test_died_emitted_once_at_zero_hp() -> bool:
	var enemy := EnemyScript.new()
	enemy.hp = enemy.max_hp
	var count: Array[int] = [0]
	enemy.died.connect(func() -> void: count[0] += 1)
	enemy.take_damage(3)
	enemy.take_damage(1)
	var ok: bool = count[0] == 1
	enemy.free()
	return ok


func test_chase_velocity_within_aggro_range() -> bool:
	var enemy := EnemyScript.new()
	var from := Vector2(10.0, 20.0)
	var to := Vector2(110.0, 20.0)
	var vel := enemy.chase_velocity(from, to)
	var ok := is_equal_approx(vel.length(), enemy.speed) and vel.normalized().is_equal_approx(Vector2.RIGHT)
	enemy.free()
	return ok


func test_chase_velocity_outside_aggro_range() -> bool:
	var enemy := EnemyScript.new()
	var from := Vector2.ZERO
	var to := Vector2(enemy.aggro_range + 1.0, 0.0)
	var vel := enemy.chase_velocity(from, to)
	var ok := vel == Vector2.ZERO
	enemy.free()
	return ok
