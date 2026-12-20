extends Node2D

signal cleared
signal exit_entered
signal journal_opened

const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const BOSS_SCENE := preload("res://scenes/boss.tscn")
const WALL_COLOR := Color("0b0a0f")
const DOOR_OPEN_COLOR := Color("e6d28a")
const ALTAR_COLOR := Color("9b87c4")

var room: Dictionary
var player: Node2D
var _alive := 0
var _door_opened := false
var _journal_used := false

func setup(room_data: Dictionary, player_node: Node2D, rng: RandomNumberGenerator) -> void:
	room = room_data
	player = player_node
	_alive = 0
	_door_opened = false
	_journal_used = false
	var door := get_node_or_null("Door") as Area2D
	if door and not door.body_entered.is_connected(_on_door_body_entered):
		door.body_entered.connect(_on_door_body_entered)
	_create_walls()
	match room_data.get("type", ""):
		"combat":
			for i in range(int(room_data.get("enemies", 0))):
				_spawn_actor(ENEMY_SCENE, _random_enemy_pos(rng))
		"boss":
			_spawn_actor(BOSS_SCENE, Vector2(320.0, 120.0))
		"journal":
			_create_altar()
	if _alive == 0:
		open_door()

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
		var visual := door.get_node_or_null("Visual") as ColorRect
		if visual:
			visual.color = DOOR_OPEN_COLOR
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
		_add_box(wall, spec[1], WALL_COLOR)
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
	_add_box(altar, Vector2(32.0, 32.0), ALTAR_COLOR)
	altar.body_entered.connect(_on_altar_body_entered)
	add_child(altar)

func _add_box(parent: Node2D, size: Vector2, color: Color) -> void:
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	parent.add_child(shape)
	var visual := ColorRect.new()
	visual.size = size
	visual.position = -size * 0.5
	visual.color = color
	parent.add_child(visual)

func _on_door_body_entered(body: Node2D) -> void:
	if body == player:
		exit_entered.emit()

func _on_altar_body_entered(body: Node2D) -> void:
	if body == player and not _journal_used:
		_journal_used = true
		journal_opened.emit()
