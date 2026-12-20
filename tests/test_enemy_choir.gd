extends RefCounted

const CHOIR_SCENE := preload("res://scenes/enemy_choir.tscn")
const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const BOLT_SCENE := preload("res://scenes/bolt.tscn")
const PROJECTILE_SCRIPT := preload("res://scripts/projectile.gd")


func test_retreats_when_distance_100() -> bool:
	var choir := CHOIR_SCENE.instantiate()
	choir.position = Vector2(100.0, 0.0)
	var target := Node2D.new()
	target.position = Vector2.ZERO
	choir.target = target
	choir._physics_process(0.1)
	var ok: bool = choir.velocity.x > 0.0 and is_equal_approx(choir.velocity.length(), 70.0)
	choir.free()
	target.free()
	return ok


func test_aim_fires_three_bolts_to_parent() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	var parent := Node2D.new()
	var choir := CHOIR_SCENE.instantiate()
	var target := Node2D.new()
	choir.position = Vector2.ZERO
	target.position = Vector2(200.0, 0.0)
	choir.target = target
	parent.add_child(choir)
	parent.add_child(target)
	tree.root.add_child(parent)
	choir.state = "aim"
	choir._state_timer = 0.5
	choir._physics_process(0.5)
	var bolts := 0
	var all_valid := true
	for child in parent.get_children():
		if child.get_script() == PROJECTILE_SCRIPT:
			bolts += 1
			if child.spin or not is_equal_approx(child.speed, 200.0):
				all_valid = false
	var ok: bool = bolts == 3 and all_valid and choir.state == "reposition"
	tree.root.remove_child(parent)
	parent.free()
	return ok


func test_projectile_ignores_enemies_group() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	var parent := Node2D.new()
	var enemy := ENEMY_SCENE.instantiate()
	parent.add_child(enemy)
	tree.root.add_child(parent)
	var bolt := BOLT_SCENE.instantiate()
	bolt._on_body_entered(enemy)
	var ok: bool = enemy.is_in_group("enemies") and enemy.hp == enemy.max_hp and not bolt.is_queued_for_deletion()
	bolt.free()
	tree.root.remove_child(parent)
	parent.free()
	return ok


func test_max_hp_is_two() -> bool:
	var choir := CHOIR_SCENE.instantiate()
	var ok: bool = choir.max_hp == 2
	choir.free()
	return ok
