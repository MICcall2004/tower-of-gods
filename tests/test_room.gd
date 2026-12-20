extends RefCounted

const ROOM_SCENE := preload("res://scenes/room.tscn")
const ENEMY_SCRIPT := preload("res://scripts/enemy.gd")
const BOSS_SCRIPT := preload("res://scripts/boss.gd")


func test_combat_spawns_enemies_and_sets_alive() -> bool:
	var room := ROOM_SCENE.instantiate()
	var player := Node2D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	room.setup({"type": "combat", "enemies": 3}, player, rng)
	var enemy_count := 0
	for child in room.get_children():
		if child.get_script() == ENEMY_SCRIPT:
			enemy_count += 1
	var ok: bool = room._alive == 3 and enemy_count == 3
	room.free()
	player.free()
	return ok


func test_start_room_emits_cleared_once() -> bool:
	var room := ROOM_SCENE.instantiate()
	var player := Node2D.new()
	var rng := RandomNumberGenerator.new()
	var count := [0]
	room.cleared.connect(func() -> void: count[0] += 1)
	room.setup({"type": "start", "enemies": 0}, player, rng)
	var ok: bool = count[0] == 1
	room.free()
	player.free()
	return ok


func test_enemy_deaths_emit_cleared_once() -> bool:
	var room := ROOM_SCENE.instantiate()
	var player := Node2D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var count := [0]
	room.cleared.connect(func() -> void: count[0] += 1)
	room.setup({"type": "combat", "enemies": 3}, player, rng)
	room._on_enemy_died()
	room._on_enemy_died()
	var before_last: int = count[0]
	room._on_enemy_died()
	room._on_enemy_died()
	var ok: bool = before_last == 0 and count[0] == 1
	room.free()
	player.free()
	return ok


func test_journal_room_has_altar() -> bool:
	var room := ROOM_SCENE.instantiate()
	var player := Node2D.new()
	var rng := RandomNumberGenerator.new()
	room.setup({"type": "journal", "enemies": 0}, player, rng)
	var altar := room.get_node_or_null("Altar")
	var ok: bool = altar != null and altar is Area2D
	room.free()
	player.free()
	return ok


func test_boss_room_spawns_one_boss() -> bool:
	var room := ROOM_SCENE.instantiate()
	var player := Node2D.new()
	var rng := RandomNumberGenerator.new()
	room.setup({"type": "boss", "enemies": 0}, player, rng)
	var boss_count := 0
	for child in room.get_children():
		if child.get_script() == BOSS_SCRIPT:
			boss_count += 1
	var ok: bool = boss_count == 1 and room._alive == 1
	room.free()
	player.free()
	return ok
