extends RefCounted

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const DAMAGE_NUMBER_SCENE := preload("res://scenes/damage_number.tscn")
const SLASH_WIDE_ABYSS := preload("res://assets/sprites/slash_wide_abyss.png")


func _spawn_container() -> Node2D:
	var root := Node2D.new()
	var tree := Engine.get_main_loop() as SceneTree
	tree.root.add_child(root)
	return root


func _cleanup(node: Node) -> void:
	if is_instance_valid(node):
		if node.get_parent():
			node.get_parent().remove_child(node)
		node.free()


func test_combo_advances_within_window_and_resets_after() -> bool:
	var root := _spawn_container()
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	root.add_child(player)
	player._start_attack()
	var step0: int = player.combo_step
	player._physics_process(player.ATTACK_TIME)
	player._physics_process(0.2)
	player._start_attack()
	var step1: int = player.combo_step
	player._physics_process(player.ATTACK_TIME)
	player._physics_process(0.2)
	player._start_attack()
	var step2: int = player.combo_step
	player._physics_process(player.SPIN_ATTACK_TIME)
	player._physics_process(0.5)
	var step_reset: int = player.combo_step
	var ok := step0 == 0 and step1 == 1 and step2 == 2 and step_reset == 0
	_cleanup(root)
	return ok


func test_third_hit_spin_deals_double_damage_within_radius() -> bool:
	var root := _spawn_container()
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	player.position = Vector2.ZERO
	player.damage = 2
	root.add_child(player)
	var near_enemy := ENEMY_SCENE.instantiate() as CharacterBody2D
	near_enemy.position = Vector2(40.0, 0.0)
	root.add_child(near_enemy)
	near_enemy.hp = 10
	var far_enemy := ENEMY_SCENE.instantiate() as CharacterBody2D
	far_enemy.position = Vector2(60.0, 0.0)
	root.add_child(far_enemy)
	far_enemy.hp = 10
	var heavy_hits := [0]
	player.heavy_hit.connect(func() -> void: heavy_hits[0] += 1)
	player._start_attack()
	player._physics_process(player.ATTACK_TIME)
	player._start_attack()
	player._physics_process(player.ATTACK_TIME)
	player._start_attack()
	var ok: bool = near_enemy.hp == 6 and far_enemy.hp == 10 and heavy_hits[0] == 1
	_cleanup(root)
	return ok


func test_damage_number_queues_free_after_lifetime() -> bool:
	var num := DAMAGE_NUMBER_SCENE.instantiate() as Label
	num.setup(4, true)
	num._process(0.3)
	var alive_mid := not num.is_queued_for_deletion()
	num._process(0.3)
	var queued_end := num.is_queued_for_deletion()
	num.free()
	return alive_mid and queued_end


func test_right_arm_mutation_uses_slash_wide_abyss() -> bool:
	var root := _spawn_container()
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	root.add_child(player)
	var look := player.get_node("Look")
	var parts: Array[String] = ["right_arm"]
	look.set_mutations(parts)
	player._start_attack()
	var slash := player.get_node("Hitbox/Slash") as Sprite2D
	var ok := slash.texture == SLASH_WIDE_ABYSS
	_cleanup(root)
	return ok
