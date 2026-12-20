extends RefCounted

const ROOM_SCENE := preload("res://scenes/room.tscn")


func test_enemy_pool_floor_1() -> bool:
	var room := ROOM_SCENE.instantiate()
	var pool: Array[String] = room.enemy_pool(1)
	var ok := pool == ["res://scenes/enemy.tscn"]
	room.free()
	return ok


func test_enemy_pool_floor_4_size() -> bool:
	var room := ROOM_SCENE.instantiate()
	var pool2: Array[String] = room.enemy_pool(2)
	var pool3: Array[String] = room.enemy_pool(3)
	var pool4: Array[String] = room.enemy_pool(4)
	var pool5: Array[String] = room.enemy_pool(5)
	var ok := (
		pool2.size() == 2
		and pool3.size() == 3
		and pool4.size() == 4
		and pool5.size() == 4
	)
	room.free()
	return ok


func test_missing_scene_falls_back_to_enemy() -> bool:
	var room := ROOM_SCENE.instantiate()
	var player := Node2D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	room.setup({"type": "combat", "enemies": 6, "floor": 4}, player, rng)
	var fallback_scene: PackedScene = room._load_enemy_scene("res://scenes/nonexistent_enemy.tscn")
	var ok: bool = room._alive == 6 and fallback_scene == room.ENEMY_SCENE
	room.free()
	player.free()
	return ok


func test_generated_rooms_have_floor_key() -> bool:
	var generator := FloorGenerator.new()
	for floor_index in range(1, FloorGenerator.FLOORS + 1):
		var rng := RandomNumberGenerator.new()
		rng.seed = floor_index
		var rooms := generator.generate(floor_index, rng)
		for room in rooms:
			if not room.has("floor") or room["floor"] != floor_index:
				return false
	return true
