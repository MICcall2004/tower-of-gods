extends "res://scripts/enemy.gd"

const ORBIT_RADIUS := 120.0
const ORBIT_ANGULAR_SPEED := 1.8
const ORBIT_TIME := 2.5
const MARK_TIME := 0.4
const DIVE_TIME := 0.35
const DIVE_SPEED := 380.0
const RISE_TIME := 0.6


func _init() -> void:
	max_hp = 3
	contact_damage = 1
	state = "orbit"
	_state_timer = ORBIT_TIME


func _update_attack_state(delta: float) -> void:
	match state:
		"orbit":
			_state_timer -= delta
			if _state_timer <= 0.0001:
				state = "mark"
				_state_timer = MARK_TIME
				var diff := target.global_position - global_position
				_dash_dir = diff.normalized() if diff.length() > 0.0 else Vector2.RIGHT
				velocity = Vector2.ZERO
			else:
				velocity = _orbit_velocity()
		"mark":
			_state_timer -= delta
			if _state_timer <= 0.0001:
				state = "dive"
				_state_timer = DIVE_TIME
				if _dash_dir == Vector2.ZERO:
					var diff := target.global_position - global_position
					_dash_dir = diff.normalized() if diff.length() > 0.0 else Vector2.RIGHT
				velocity = _dash_dir * DIVE_SPEED
				_play_sfx("swing")
			else:
				velocity = Vector2.ZERO
		"dive":
			_state_timer -= delta
			if _state_timer <= 0.0001:
				state = "rise"
				_state_timer = RISE_TIME
				velocity = _orbit_velocity() * 0.4
			else:
				velocity = _dash_dir * DIVE_SPEED
		"rise":
			_state_timer -= delta
			if _state_timer <= 0.0001:
				state = "orbit"
				_state_timer = ORBIT_TIME
				velocity = _orbit_velocity()
			else:
				velocity = _orbit_velocity() * 0.4


func _update_sprite() -> void:
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite == null:
		return
	sprite.position.y = sin(_anim_time * 6.0) * 2.0
	sprite.scale.x = 2.0 + sin(_anim_time * 12.0) * 0.2 if state == "orbit" else 2.0
	if _flash_timer <= 0.0:
		sprite.modulate = Color(2, 2, 2) if state == "mark" else Color.WHITE


func _orbit_velocity() -> Vector2:
	var offset := global_position - target.global_position
	var dist := offset.length()
	var radial := offset / dist if dist > 0.001 else Vector2.RIGHT
	var tangent := Vector2(-radial.y, radial.x)
	var radial_speed := clampf((ORBIT_RADIUS - dist) * 4.0, -240.0, 240.0)
	return tangent * (ORBIT_RADIUS * ORBIT_ANGULAR_SPEED) + radial * radial_speed
