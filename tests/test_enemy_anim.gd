extends RefCounted

const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const BOSS_SCENE := preload("res://scenes/boss.tscn")
const PROJECTILE_SCENE := preload("res://scenes/projectile.tscn")


func test_enemy_death_outside_tree_emits_died_once() -> bool:
	var enemy := ENEMY_SCENE.instantiate()
	enemy.hp = enemy.max_hp
	var count: Array[int] = [0]
	enemy.died.connect(func() -> void: count[0] += 1)
	enemy.take_damage(enemy.max_hp)
	var ok := count[0] == 1 and enemy.is_queued_for_deletion()
	enemy.free()
	return ok


func test_enemy_knockback_replaces_chase() -> bool:
	var enemy := ENEMY_SCENE.instantiate()
	enemy.hp = enemy.max_hp
	enemy.position = Vector2(100.0, 0.0)
	var target := Node2D.new()
	target.position = Vector2.ZERO
	enemy.target = target
	enemy.take_damage(1)
	var timer_active: bool = enemy._knockback_timer > 0.0
	enemy._physics_process(0.05)
	var ok: bool = timer_active and enemy._knockback_timer > 0.0 and enemy.velocity.x > 0.0 and is_equal_approx(enemy.velocity.length(), 220.0)
	enemy.free()
	target.free()
	return ok


func test_boss_phase2_red_modulate() -> bool:
	var boss := BOSS_SCENE.instantiate()
	boss.hp = 15
	var sprite := boss.get_node("Sprite2D") as Sprite2D
	boss._physics_process(0.1)
	var phase2_red := sprite.modulate.is_equal_approx(Color(1.3, 0.7, 0.7))
	boss.take_damage(1)
	var flashed := sprite.modulate.is_equal_approx(Color(3, 3, 3))
	boss._physics_process(0.1)
	var back_to_red := sprite.modulate.is_equal_approx(Color(1.3, 0.7, 0.7))
	boss.free()
	return phase2_red and flashed and back_to_red


func test_projectile_wall_collision_queues_free() -> bool:
	var proj := PROJECTILE_SCENE.instantiate()
	var wall := StaticBody2D.new()
	proj._on_body_entered(wall)
	var ok := proj.is_queued_for_deletion()
	proj.free()
	wall.free()
	return ok
