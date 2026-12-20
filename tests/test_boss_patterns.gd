extends RefCounted

const BOSS_SCRIPT := preload("res://scripts/boss.gd")
const BOSS_SCENE := preload("res://scenes/boss.tscn")
const ENEMY_SCRIPT := preload("res://scripts/enemy.gd")

func test_phase1_pattern_order() -> bool:
	var boss: Node = BOSS_SCRIPT.new()
	boss.hp = boss.max_hp
	var seq: Array[String] = []
	for i in range(4):
		seq.append(boss.next_pattern())
	boss.free()
	return seq == ["burst", "charge", "spiral", "burst"]

func test_phase2_pattern_order_includes_summon_and_sweep() -> bool:
	var boss: Node = BOSS_SCRIPT.new()
	boss.hp = 15
	var seq: Array[String] = []
	for i in range(5):
		seq.append(boss.next_pattern())
	boss.free()
	return seq == ["burst", "summon", "sweep", "spiral", "charge"] and "summon" in seq and "sweep" in seq

func test_sweep_beam_hits_on_line_and_misses_offset() -> bool:
	var boss: Node = BOSS_SCRIPT.new()
	var origin := Vector2(100.0, 100.0)
	var on_beam: bool = boss.beam_hits(origin, 0.0, Vector2(300.0, 100.0))
	var off_side: bool = boss.beam_hits(origin, 0.0, Vector2(300.0, 130.0))
	var behind: bool = boss.beam_hits(origin, 0.0, Vector2(50.0, 100.0))
	var beyond: bool = boss.beam_hits(origin, 0.0, Vector2(750.0, 100.0))
	boss.free()
	return on_beam and not off_side and not behind and not beyond

func test_summon_caps_at_four_in_tree() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	var container := Node2D.new()
	var target := Node2D.new()
	var boss := BOSS_SCENE.instantiate()
	boss.hp = 15
	boss.position = Vector2(200.0, 200.0)
	boss.target = target
	container.add_child(target)
	container.add_child(boss)
	tree.root.add_child(container)
	boss._summon_guardians()
	boss._summon_guardians()
	boss._summon_guardians()
	var enemy_count := 0
	var target_ok := true
	for child in container.get_children():
		if child.get_script() == ENEMY_SCRIPT:
			enemy_count += 1
			if child.target != target:
				target_ok = false
	var ok: bool = enemy_count == 4 and boss._summons.size() == 4 and target_ok
	tree.root.remove_child(container)
	container.free()
	return ok
