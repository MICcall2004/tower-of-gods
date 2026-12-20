extends Area2D

var direction := Vector2.RIGHT
var speed := 220.0
var lifetime := 3.0
var shooter: Node

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 6.0, Color(1.0, 0.85, 0.2, 1.0))

func _on_body_entered(body: Node) -> void:
	if body == shooter or body.is_in_group("boss"):
		return
	if body.has_method("take_damage"):
		body.take_damage(1)
		queue_free()
