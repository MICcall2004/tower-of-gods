extends "res://scripts/enemy.gd"

const BOLT_SCENE := preload("res://scenes/bolt.tscn")
const MIN_RANGE := 160.0
const MAX_RANGE := 240.0
const AIM_TIME := 0.5
const REPOSITION_TIME := 1.2
const BOLT_SPEED := 200.0
const SPREAD_ANGLES := [-0.25, 0.0, 0.25]


func _init() -> void:
	max_hp = 2
	speed = 70.0
	state = "reposition"
	_state_timer = REPOSITION_TIME


func _update_attack_state(delta: float) -> void:
	match state:
		"reposition":
			var diff := target.global_position - global_position
			var dist := diff.length()
			if dist < MIN_RANGE:
				var away := -diff.normalized() if dist > 0.0 else Vector2.RIGHT
				velocity = away * speed
			elif dist > MAX_RANGE:
				velocity = chase_velocity(global_position, target.global_position)
			else:
				velocity = Vector2.ZERO
			_state_timer -= delta
			if _state_timer <= 0.0 and dist <= aggro_range:
				state = "aim"
				_state_timer = AIM_TIME
				velocity = Vector2.ZERO
		"aim":
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _state_timer <= 0.0:
				_fire_bolts()
				state = "reposition"
				_state_timer = REPOSITION_TIME
		"fire":
			velocity = Vector2.ZERO
			_fire_bolts()
			state = "reposition"
			_state_timer = REPOSITION_TIME


func _update_sprite() -> void:
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite == null:
		return
	sprite.position.y = sin(_anim_time * 6.0) * 2.0
	sprite.position.x = 0.0
	if _flash_timer <= 0.0:
		if state == "aim":
			var blink := sin(_anim_time * 30.0) >= 0.0
			sprite.modulate = Color(1.5, 1.4, 0.8) if blink else Color.WHITE
		else:
			sprite.modulate = Color.WHITE


func _fire_bolts() -> void:
	var parent := get_parent()
	if parent == null:
		return
	_play_sfx("boss_shot")
	var diff := target.global_position - global_position
	var base_dir := diff.normalized() if diff.length() > 0.0 else Vector2.RIGHT
	for angle in SPREAD_ANGLES:
		var bolt := BOLT_SCENE.instantiate()
		bolt.position = position
		bolt.direction = base_dir.rotated(angle)
		bolt.speed = BOLT_SPEED
		bolt.shooter = self
		parent.add_child(bolt)
