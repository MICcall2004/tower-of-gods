extends RefCounted

const BOSS_SCRIPT := preload("res://scripts/boss.gd")

func test_take_damage_reduces_hp() -> bool:
	var boss: Node = BOSS_SCRIPT.new()
	boss.hp = boss.max_hp
	boss.take_damage(5)
	var ok: bool = boss.hp == 25
	boss.free()
	return ok

func test_died_emitted_once_at_zero_hp() -> bool:
	var boss: Node = BOSS_SCRIPT.new()
	boss.hp = boss.max_hp
	var count := [0]
	boss.died.connect(func() -> void: count[0] += 1)
	boss.take_damage(30)
	boss.take_damage(5)
	var ok: bool = count[0] == 1
	boss.free()
	return ok

func test_phase_threshold() -> bool:
	var boss: Node = BOSS_SCRIPT.new()
	boss.hp = 16
	var p1: int = boss.phase()
	boss.hp = 15
	var p2: int = boss.phase()
	boss.hp = 0
	var p2_zero: int = boss.phase()
	boss.free()
	return p1 == 1 and p2 == 2 and p2_zero == 2

func test_burst_directions_eight() -> bool:
	var boss: Node = BOSS_SCRIPT.new()
	var dirs: Array[Vector2] = boss.burst_directions(8)
	boss.free()
	if dirs.size() != 8:
		return false
	var sum := Vector2.ZERO
	for v in dirs:
		if not is_equal_approx(v.length(), 1.0):
			return false
		sum += v
	return sum.length() < 0.001
