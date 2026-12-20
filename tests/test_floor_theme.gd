extends RefCounted

const ROOM_SCENE := preload("res://scenes/room.tscn")
const REQUIRED_KEYS := [
	"floor_tint",
	"wall_tint",
	"ambient",
	"particle_color",
	"particle_dir",
	"enemy_tint",
]


func test_all_five_floors_have_six_keys() -> bool:
	for floor_index in range(1, 6):
		var theme := FloorTheme.for_floor(floor_index)
		if theme.size() != REQUIRED_KEYS.size():
			return false
		for key in REQUIRED_KEYS:
			if not theme.has(key):
				return false
	return true


func test_floor_tints_are_distinct() -> bool:
	var seen: Array[Color] = []
	for floor_index in range(1, 6):
		var tint: Color = FloorTheme.for_floor(floor_index)["floor_tint"]
		if seen.has(tint):
			return false
		seen.append(tint)
	return seen.size() == 5


func test_out_of_range_falls_back_to_floor_one() -> bool:
	var floor_one := FloorTheme.for_floor(1)
	return FloorTheme.for_floor(0) == floor_one and FloorTheme.for_floor(9) == floor_one


func test_room_apply_theme_adds_particles_with_particle_color() -> bool:
	var room := ROOM_SCENE.instantiate()
	var player := Node2D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	room.setup({"type": "combat", "enemies": 1}, player, rng)
	var theme := FloorTheme.for_floor(3)
	room.apply_theme(theme)
	var particles_list: Array[CPUParticles2D] = []
	for child in room.get_children():
		if child is CPUParticles2D:
			particles_list.append(child as CPUParticles2D)
	var ok: bool = particles_list.size() == 1 and particles_list[0].color == theme["particle_color"]
	room.free()
	player.free()
	return ok


func test_room_apply_theme_sets_enemy_node_modulate() -> bool:
	var room := ROOM_SCENE.instantiate()
	var player := Node2D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	room.setup({"type": "combat", "enemies": 2}, player, rng)
	var theme := FloorTheme.for_floor(3)
	room.apply_theme(theme)
	var enemies: Array[CharacterBody2D] = []
	for child in room.get_children():
		if child is CharacterBody2D:
			enemies.append(child as CharacterBody2D)
	var ok: bool = enemies.size() == 2
	for enemy in enemies:
		if enemy.modulate != theme["enemy_tint"]:
			ok = false
	room.free()
	player.free()
	return ok
