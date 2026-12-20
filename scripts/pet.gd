extends Node2D

var target: Node2D
var _time := 0.0


func _process(delta: float) -> void:
	if target == null:
		return
	_time += delta
	var goal := target.global_position + Vector2(-28.0, 18.0 + sin(_time * 4.0) * 3.0)
	global_position = global_position.lerp(goal, minf(1.0, 6.0 * delta))
