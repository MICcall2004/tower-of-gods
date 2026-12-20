extends Area2D

@export var spin := true

var direction := Vector2.RIGHT
var speed := 220.0
var lifetime := 3.0
var shooter: Node
var _anim_time := 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if not spin:
		var sprite := get_node_or_null("Sprite2D") as Sprite2D
		if sprite:
			sprite.rotation = direction.angle()

func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	_anim_time += delta
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite:
		if spin:
			sprite.rotation += 6.0 * delta
			var pulse := 1.5 + sin(_anim_time * 10.0) * 0.15
			sprite.scale = Vector2(pulse, pulse)
		else:
			sprite.rotation = direction.angle()
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _on_body_entered(body: Node) -> void:
	if body == shooter or body.is_in_group("boss") or body.is_in_group("enemies"):
		return
	if body is StaticBody2D:
		queue_free()
		return
	if body.has_method("take_damage"):
		body.take_damage(1)
		queue_free()
