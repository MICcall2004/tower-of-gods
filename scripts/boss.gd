extends CharacterBody2D

signal died

@export var max_hp := 30
var hp: int
var target: Node2D
var _fire_timer := 2.0
var _is_dead := false

const PROJECTILE_SCENE := preload("res://scenes/projectile.tscn")

func _ready() -> void:
	add_to_group("boss")
	hp = max_hp

func _physics_process(delta: float) -> void:
	if target != null and is_instance_valid(target):
		var speed := 60.0 if phase() == 1 else 110.0
		velocity = (target.global_position - global_position).normalized() * speed
		move_and_slide()
	_fire_timer -= delta
	if _fire_timer <= 0.0:
		_fire_burst()
		_fire_timer = 2.0 if phase() == 1 else 1.0

func take_damage(amount: int) -> void:
	if _is_dead:
		return
	hp -= amount
	if hp <= 0:
		_is_dead = true
		died.emit()
		queue_free()

func phase() -> int:
	return 1 if hp * 2 > max_hp else 2

func burst_directions(count: int) -> Array[Vector2]:
	var dirs: Array[Vector2] = []
	if count <= 0:
		return dirs
	var step := TAU / float(count)
	for i in range(count):
		dirs.append(Vector2.RIGHT.rotated(step * float(i)))
	return dirs

func _fire_burst() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var count := 8 if phase() == 1 else 12
	for dir in burst_directions(count):
		var proj := PROJECTILE_SCENE.instantiate()
		proj.position = position
		proj.direction = dir
		proj.shooter = self
		parent.add_child(proj)
