extends "res://scripts/enemy.gd"

const TELEGRAPH_RANGE := 110.0
const TELEGRAPH_TIME := 0.8
const SLAM_RADIUS := 56.0
const RECOVER_TIME := 1.0

var telegraph_pos := Vector2.ZERO


func _init() -> void:
	speed = 55.0
	max_hp = 5
	contact_damage = 0


func _update_attack_state(delta: float) -> void:
	match state:
		"chase":
			if global_position.distance_to(target.global_position) <= TELEGRAPH_RANGE:
				state = "telegraph"
				_state_timer = TELEGRAPH_TIME
				telegraph_pos = target.global_position
				velocity = Vector2.ZERO
				queue_redraw()
			else:
				velocity = chase_velocity(global_position, target.global_position)
		"telegraph":
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _state_timer <= 0.0:
				_execute_slam()
				state = "recover"
				_state_timer = RECOVER_TIME
			queue_redraw()
		"recover":
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = "chase"


func _execute_slam() -> void:
	_play_sfx("hit")
	if is_instance_valid(target) and target.global_position.distance_to(telegraph_pos) <= SLAM_RADIUS:
		if target.has_method("take_damage"):
			target.call("take_damage", 1)


func _update_sprite() -> void:
	if state == "telegraph":
		queue_redraw()
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite == null:
		return
	sprite.position.y = sin(_anim_time * 6.0) * 2.0
	sprite.position.x = sin(_anim_time * 40.0) * 2.0 if state == "telegraph" else 0.0
	if _flash_timer <= 0.0:
		sprite.modulate = Color(1.5, 0.6, 0.6) if state == "telegraph" else Color.WHITE


func _draw() -> void:
	if state != "telegraph" or _dead:
		return
	var progress := clampf(1.0 - _state_timer / TELEGRAPH_TIME, 0.0, 1.0)
	var radius := SLAM_RADIUS * progress
	if radius <= 0.0:
		return
	var center := to_local(telegraph_pos)
	draw_circle(center, radius, Color(0.9, 0.15, 0.15, 0.35))
	draw_arc(center, radius, 0.0, TAU, 32, Color(0.8, 0.05, 0.05, 0.9), 2.0)
