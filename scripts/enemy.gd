extends CharacterBody2D

signal died

@export var speed := 90.0
@export var max_hp := 3
@export var contact_damage := 1
@export var aggro_range := 300.0

var hp: int
var target: Node2D
var _dead := false
var _contact_cooldown := 0.0


func _ready() -> void:
	hp = max_hp


func _physics_process(delta: float) -> void:
	if _contact_cooldown > 0.0:
		_contact_cooldown = maxf(0.0, _contact_cooldown - delta)
	if not is_instance_valid(target):
		velocity = Vector2.ZERO
		return
	velocity = chase_velocity(global_position, target.global_position)
	move_and_slide()
	if _contact_cooldown > 0.0:
		return
	for i in get_slide_collision_count():
		var collider := get_slide_collision(i).get_collider()
		if collider == target and target.has_method("take_damage"):
			target.call("take_damage", contact_damage)
			_contact_cooldown = 0.5
			break


func take_damage(amount: int) -> void:
	if _dead:
		return
	hp -= amount
	if hp <= 0:
		_dead = true
		died.emit()
		queue_free()


func chase_velocity(from: Vector2, to: Vector2) -> Vector2:
	var diff := to - from
	if diff.length() > aggro_range:
		return Vector2.ZERO
	return diff.normalized() * speed
