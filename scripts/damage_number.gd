extends Label
const LIFETIME := 0.6
var _elapsed := 0.0
func setup(amount: int, heavy: bool = false) -> void:
	text = str(amount)
	modulate = Color(1.0, 0.25, 0.2, 1.0) if heavy else Color(1.0, 0.85, 0.2, 1.0)
	scale = Vector2(1.5, 1.5) if heavy else Vector2.ONE
func _process(delta: float) -> void:
	_elapsed += delta
	position.y -= 36.0 * delta
	modulate.a = maxf(0.0, 1.0 - _elapsed / LIFETIME)
	if _elapsed >= LIFETIME:
		queue_free()
