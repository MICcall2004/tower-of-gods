extends RefCounted

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const ENEMY_SCENE := preload("res://scenes/enemy.tscn")


func _spawn_player() -> CharacterBody2D:
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	var tree := Engine.get_main_loop() as SceneTree
	tree.root.add_child(player)
	return player


func _cleanup_node(node: Node) -> void:
	if is_instance_valid(node):
		if node.get_parent():
			node.get_parent().remove_child(node)
		node.free()


func test_player_sword_swings_during_attack() -> bool:
	var player := _spawn_player()
	var sword := player.get_node("Look/Sword") as Sprite2D
	player._start_attack()
	var start_rot := sword.rotation
	player._physics_process(player.ATTACK_TIME)
	var end_rot := sword.rotation
	var ok := start_rot < 0.0 and end_rot > 0.5
	_cleanup_node(player)
	return ok


func test_sword_pivot_keeps_resting_screen_position() -> bool:
	var player := _spawn_player()
	player.position = Vector2.ZERO
	var sword := player.get_node("Look/Sword") as Sprite2D
	sword.rotation = 0.0
	var top_left: Vector2 = sword.global_transform.origin + sword.offset * sword.global_scale
	var center: Vector2 = sword.global_transform * (sword.offset + Vector2(8.0, 8.0))
	var ok := (
		not sword.centered
		and top_left.is_equal_approx(Vector2(-16.0, -16.0))
		and center.is_equal_approx(Vector2.ZERO)
	)
	_cleanup_node(player)
	return ok


func test_enemy_enters_windup_within_range() -> bool:
	var enemy := ENEMY_SCENE.instantiate() as CharacterBody2D
	enemy.hp = enemy.max_hp
	enemy.position = Vector2(50.0, 0.0)
	var target := Node2D.new()
	target.position = Vector2.ZERO
	enemy.target = target
	enemy._physics_process(0.016)
	var ok: bool = enemy.state == "windup" and enemy.velocity == Vector2.ZERO
	enemy.free()
	target.free()
	return ok


func test_enemy_dashes_after_windup_duration() -> bool:
	var enemy := ENEMY_SCENE.instantiate() as CharacterBody2D
	enemy.hp = enemy.max_hp
	enemy.position = Vector2(50.0, 0.0)
	var target := Node2D.new()
	target.position = Vector2.ZERO
	enemy.target = target
	enemy._physics_process(0.016)
	enemy._physics_process(0.35)
	var ok: bool = enemy.state == "dash" and is_equal_approx(enemy.velocity.length(), 330.0)
	enemy.free()
	target.free()
	return ok
