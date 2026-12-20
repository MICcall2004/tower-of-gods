extends Node2D

signal cleared
signal exit_entered
signal journal_opened

const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const ENEMY_PATH := "res://scenes/enemy.tscn"
const ENEMY_CHOIR_PATH := "res://scenes/enemy_choir.tscn"
const ENEMY_CENSER_PATH := "res://scenes/enemy_censer.tscn"
const ENEMY_SERAPH_PATH := "res://scenes/enemy_seraph.tscn"
const BOSS_SCENE := preload("res://scenes/boss.tscn")
const FLOOR_FX_SCENE := preload("res://scenes/floor_fx.tscn")
const WALL_TEXTURE := preload("res://assets/sprites/tile_wall.png")
const ALTAR_TEXTURE := preload("res://assets/sprites/tile_altar.png")
const DOOR_CLOSED_MODULATE := Color(0.3, 0.3, 0.35, 1.0)

var room: Dictionary
var player: Node2D
var _alive := 0
var _door_opened := false
var _journal_used := false
var _scene_cache: Dictionary = {}

func setup(room_data: Dictionary, player_node: Node2D, rng: RandomNumberGenerator) -> void:
	room = room_data
	player = player_node
	_alive = 0
	_door_opened = false
	_journal_used = false
	var door := get_node_or_null("Door") as Area2D
	if door:
		if not door.body_entered.is_connected(_on_door_body_entered):
			door.body_entered.connect(_on_door_body_entered)
		var visual := door.get_node_or_null("Visual") as Sprite2D
		if visual:
			visual.modulate = DOOR_CLOSED_MODULATE
	_create_walls()
	match room_data.get("type", ""):
		"combat":
			var pool := enemy_pool(int(room_data.get("floor", 1)))
			for i in range(int(room_data.get("enemies", 0))):
				var path := pool[rng.randi_range(0, pool.size() - 1)]
				_spawn_actor(_load_enemy_scene(path), _random_enemy_pos(rng))
		"boss":
			_spawn_actor(BOSS_SCENE, Vector2(320.0, 120.0))
		"journal":
			_create_altar()
	if _alive == 0:
		open_door()

func enemy_pool(floor_index: int) -> Array[String]:
	var pool: Array[String] = [ENEMY_PATH]
	if floor_index >= 2:
		pool.append(ENEMY_CHOIR_PATH)
	if floor_index >= 3:
		pool.append(ENEMY_CENSER_PATH)
	if floor_index >= 4:
		pool.append(ENEMY_SERAPH_PATH)
	return pool

func _load_enemy_scene(path: String) -> PackedScene:
	if not ResourceLoader.exists(path):
		return ENEMY_SCENE
	if not _scene_cache.has(path):
		_scene_cache[path] = load(path)
	return _scene_cache[path]

func apply_theme(theme: Dictionary) -> void:
	var ambient: Color = theme.get("ambient", Color.WHITE)
	var floor_tint: Color = theme.get("floor_tint", Color.WHITE) * ambient
	var wall_tint: Color = theme.get("wall_tint", Color.WHITE) * ambient
	var enemy_tint: Color = theme.get("enemy_tint", Color.WHITE)
	var floor_rect := get_node_or_null("Floor") as TextureRect
	if floor_rect:
		floor_rect.modulate = floor_tint
	for child in get_children():
		if child is StaticBody2D:
			for sub in child.get_children():
				if sub is TextureRect:
					(sub as TextureRect).modulate = wall_tint
		elif child is CharacterBody2D:
			(child as CharacterBody2D).modulate = enemy_tint
	var particles := get_node_or_null("ThemeParticles") as CPUParticles2D
	if particles == null:
		particles = CPUParticles2D.new()
		particles.name = "ThemeParticles"
		add_child(particles)
	particles.position = Vector2(320.0, 180.0)
	particles.amount = 40
	particles.lifetime = 3.0
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particles.emission_rect_extents = Vector2(320.0, 180.0)
	particles.color = theme.get("particle_color", Color.WHITE)
	particles.direction = theme.get("particle_dir", Vector2(0.0, 1.0))
	particles.spread = 25.0
	particles.gravity = Vector2.ZERO
	particles.initial_velocity_min = 12.0
	particles.initial_velocity_max = 28.0
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 4.0
	particles.emitting = true
	var old_fx := get_node_or_null("FloorFx")
	if old_fx:
		remove_child(old_fx)
		old_fx.free()
	var fx := FLOOR_FX_SCENE.instantiate()
	fx.name = "FloorFx"
	add_child(fx)
	if floor_rect:
		move_child(fx, floor_rect.get_index() + 1)
	fx.setup(int(room.get("floor", 1)))

func open_door() -> void:
	if _door_opened:
		return
	_door_opened = true
	var door := get_node_or_null("Door") as Area2D
	if door:
		if is_inside_tree():
			door.set_deferred("monitoring", true)
		else:
			door.monitoring = true
		var visual := door.get_node_or_null("Visual") as Sprite2D
		if visual:
			visual.modulate = Color.WHITE
	if is_inside_tree():
		var sfx := get_node_or_null("/root/Sfx")
		if sfx:
			sfx.play("door")
	cleared.emit()

func _on_enemy_died() -> void:
	if _alive <= 0:
		return
	_alive -= 1
	if _alive == 0:
		open_door()

func _create_walls() -> void:
	for spec in [
		[Vector2(320.0, 16.0), Vector2(640.0, 32.0)],
		[Vector2(320.0, 344.0), Vector2(640.0, 32.0)],
		[Vector2(16.0, 180.0), Vector2(32.0, 360.0)],
		[Vector2(624.0, 180.0), Vector2(32.0, 360.0)],
	]:
		var wall := StaticBody2D.new()
		wall.position = spec[0]
		_add_wall_box(wall, spec[1])
		add_child(wall)

func _spawn_actor(scene: PackedScene, pos: Vector2) -> void:
	var actor := scene.instantiate()
	actor.position = pos
	actor.target = player
	actor.died.connect(_on_enemy_died)
	add_child(actor)
	_alive += 1

func _random_enemy_pos(rng: RandomNumberGenerator) -> Vector2:
	for i in range(50):
		var pos := Vector2(rng.randf_range(96.0, 544.0), rng.randf_range(96.0, 264.0))
		if pos.distance_to(Vector2(320.0, 300.0)) >= 120.0:
			return pos
	return Vector2(96.0, 96.0)

func _create_altar() -> void:
	var altar := Area2D.new()
	altar.name = "Altar"
	altar.position = Vector2(320.0, 180.0)
	_add_collision(altar, Vector2(32.0, 32.0))
	var sprite := Sprite2D.new()
	sprite.texture = ALTAR_TEXTURE
	sprite.scale = Vector2(2.0, 2.0)
	altar.add_child(sprite)
	altar.body_entered.connect(_on_altar_body_entered)
	add_child(altar)

func _add_collision(parent: Node2D, size: Vector2) -> void:
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	parent.add_child(shape)

func _add_wall_box(parent: Node2D, size: Vector2) -> void:
	_add_collision(parent, size)
	var visual := TextureRect.new()
	visual.texture = WALL_TEXTURE
	visual.stretch_mode = TextureRect.STRETCH_TILE
	visual.size = size * 0.5
	visual.scale = Vector2(2.0, 2.0)
	visual.position = -size * 0.5
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(visual)

func _on_door_body_entered(body: Node2D) -> void:
	if body == player:
		exit_entered.emit()

func _on_altar_body_entered(body: Node2D) -> void:
	if body == player and not _journal_used:
		_journal_used = true
		journal_opened.emit()
