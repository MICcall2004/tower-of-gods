extends RefCounted

const SERAPH_SCENE := preload("res://scenes/enemy_seraph.tscn")


func test_starts_orbit_then_marks_after_2_5s() -> bool:
	var seraph := SERAPH_SCENE.instantiate()
	var target := Node2D.new()
	seraph.position = Vector2(120.0, 0.0)
	target.position = Vector2.ZERO
	seraph.target = target
	var initial_orbit: bool = seraph.state == "orbit"
	for i in range(25):
		seraph._physics_process(0.1)
	var sprite := seraph.get_node("Sprite2D") as Sprite2D
	var marked: bool = seraph.state == "mark" and sprite.modulate.is_equal_approx(Color(2, 2, 2))
	seraph.free()
	target.free()
	return initial_orbit and marked


func test_mark_transitions_to_dive_with_speed_380() -> bool:
	var seraph := SERAPH_SCENE.instantiate()
	var target := Node2D.new()
	seraph.position = Vector2(120.0, 0.0)
	target.position = Vector2.ZERO
	seraph.target = target
	for i in range(25):
		seraph._physics_process(0.1)
	for i in range(4):
		seraph._physics_process(0.1)
	var ok: bool = seraph.state == "dive" and is_equal_approx(seraph.velocity.length(), 380.0)
	seraph.free()
	target.free()
	return ok


func test_dive_direction_matches_target_at_mark() -> bool:
	var seraph := SERAPH_SCENE.instantiate()
	var target := Node2D.new()
	seraph.position = Vector2(120.0, 0.0)
	target.position = Vector2(120.0, 100.0)
	seraph.target = target
	for i in range(25):
		seraph._physics_process(0.1)
	var expected_dir: Vector2 = (target.position - seraph.position).normalized()
	target.position = Vector2(-200.0, -200.0)
	for i in range(4):
		seraph._physics_process(0.1)
	var ok: bool = seraph.state == "dive" and seraph.velocity.normalized().is_equal_approx(expected_dir)
	seraph.free()
	target.free()
	return ok


func test_orbit_converges_near_radius_120() -> bool:
	var seraph := SERAPH_SCENE.instantiate()
	var target := Node2D.new()
	seraph.position = Vector2(260.0, 0.0)
	target.position = Vector2.ZERO
	seraph.target = target
	for i in range(40):
		seraph._physics_process(0.05)
		seraph.position += seraph.velocity * 0.05
	var dist: float = seraph.position.distance_to(target.position)
	var ok: bool = seraph.state == "orbit" and absf(dist - 120.0) <= 30.0
	seraph.free()
	target.free()
	return ok
