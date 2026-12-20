extends CharacterBody2D

signal died

@export var speed := 90.0
@export var max_hp := 3
@export var contact_damage := 1
@export var aggro_range := 300.0

const WINDUP_RANGE := 60.0
const WINDUP_TIME := 0.35
const DASH_TIME := 0.18
const DASH_SPEED := 330.0
const DASH_COOLDOWN := 0.5

var hp: int
var target: Node2D
var state := "chase"
var _dead := false
var _contact_cooldown := 0.0
var _anim_time := 0.0
var _flash_timer := 0.0
var _knockback_timer := 0.0
var _knockback_velocity := Vector2.ZERO
var _state_timer := 0.0
var _dash_dir := Vector2.ZERO


func _ready() -> void:
	add_to_group("enemies")
	hp = max_hp


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_anim_time += delta
	if _flash_timer > 0.0:
		_flash_timer = maxf(0.0, _flash_timer - delta)
	if _contact_cooldown > 0.0:
		_contact_cooldown = maxf(0.0, _contact_cooldown - delta)
	if _knockback_timer > 0.0:
		_knockback_timer = maxf(0.0, _knockback_timer - delta)
		velocity = _knockback_velocity
		_update_sprite()
		if is_inside_tree():
			move_and_slide()
		return
	if not is_instance_valid(target):
		velocity = Vector2.ZERO
		_update_sprite()
		return
	_update_attack_state(delta)
	_update_sprite()
	if is_inside_tree():
		move_and_slide()
	if _contact_cooldown > 0.0:
		return
	for i in get_slide_collision_count():
		var collider := get_slide_collision(i).get_collider()
		if collider == target and target.has_method("take_damage"):
			target.call("take_damage", contact_damage)
			_contact_cooldown = 0.5
			break


func _update_attack_state(delta: float) -> void:
	match state:
		"chase":
			if global_position.distance_to(target.global_position) <= WINDUP_RANGE:
				state = "windup"
				_state_timer = WINDUP_TIME
				velocity = Vector2.ZERO
			else:
				velocity = chase_velocity(global_position, target.global_position)
		"windup":
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = "dash"
				_state_timer = DASH_TIME
				var diff := target.global_position - global_position
				_dash_dir = diff.normalized() if diff.length() > 0.0 else Vector2.RIGHT
				velocity = _dash_dir * DASH_SPEED
			else:
				velocity = Vector2.ZERO
		"dash":
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = "cooldown"
				_state_timer = DASH_COOLDOWN
				velocity = chase_velocity(global_position, target.global_position) * 0.5
			else:
				velocity = _dash_dir * DASH_SPEED
		"cooldown":
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = "chase"
				velocity = chase_velocity(global_position, target.global_position)
			else:
				velocity = chase_velocity(global_position, target.global_position) * 0.5


func _update_sprite() -> void:
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite == null:
		return
	sprite.position.y = sin(_anim_time * 6.0) * 2.0
	sprite.position.x = sin(_anim_time * 50.0) * 3.0 if state == "windup" else 0.0
	if _flash_timer <= 0.0:
		sprite.modulate = Color(1.6, 0.6, 0.6) if state == "windup" else Color.WHITE


func take_damage(amount: int) -> void:
	if _dead:
		return
	hp -= amount
	_play_sfx("hit")
	if hp <= 0:
		_dead = true
		died.emit()
		_play_sfx("enemy_die")
		_die()
		return
	_flash_timer = 0.08
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite:
		sprite.modulate = Color(3, 3, 3)
	_knockback_timer = 0.12
	if is_instance_valid(target):
		var away := global_position - target.global_position
		_knockback_velocity = (away.normalized() if away.length() > 0.0 else Vector2.RIGHT) * 220.0
	else:
		_knockback_velocity = Vector2.ZERO


func _die() -> void:
	if not is_inside_tree():
		queue_free()
		return
	var col := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col:
		col.set_deferred("disabled", true)
	set_physics_process(false)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale", scale * 1.4, 0.25)
	tween.tween_property(self, "modulate:a", 0.0, 0.25)
	tween.chain().tween_callback(queue_free)


func _play_sfx(sfx_name: String) -> void:
	if not is_inside_tree():
		return
	var sfx := get_node_or_null("/root/Sfx")
	if sfx:
		sfx.play(sfx_name)


func chase_velocity(from: Vector2, to: Vector2) -> Vector2:
	var diff := to - from
	if diff.length() > aggro_range:
		return Vector2.ZERO
	return diff.normalized() * speed
