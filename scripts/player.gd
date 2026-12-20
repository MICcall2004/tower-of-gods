extends CharacterBody2D

signal died
signal hurt

@export var speed := 200.0
@export var roll_speed := 500.0

const BASE_SPEED := 200.0
const BASE_MAX_HP := 5
const ROLL_TIME := 0.25
const ROLL_COOLDOWN := 0.6
const ATTACK_TIME := 0.15
const SWING_START := -1.9
const SWING_END := 1.0
const SWING_RETURN_TIME := 0.08
const HITSTOP_SCALE := 0.05
const HITSTOP_TIME := 0.05
const HURT_IFRAMES := 0.6
const HURT_FLASH_TIME := 0.12
const BLINK_INTERVAL := 0.08

var max_hp := 5
var hp := 5
var damage := 1

var _is_dead := false
var _facing := Vector2.RIGHT
var _roll_dir := Vector2.RIGHT
var _roll_timer := 0.0
var _roll_cooldown_timer := 0.0
var _attack_timer := 0.0
var _attack_dir := Vector2.RIGHT
var _swing_return_timer := 0.0
var _swing_angle := 0.0
var _hurt_timer := 0.0
var _flash_timer := 0.0
var _walk_time := 0.0
var _mouse_down := false
var _hit_bodies: Array = []

func _ready() -> void:
	var hitbox := get_node_or_null("Hitbox") as Area2D
	if hitbox:
		hitbox.monitoring = false
		hitbox.body_entered.connect(_on_hitbox_body_entered)

func _physics_process(delta: float) -> void:
	if _roll_timer > 0.0:
		_roll_timer = maxf(0.0, _roll_timer - delta)
	if _roll_cooldown_timer > 0.0:
		_roll_cooldown_timer = maxf(0.0, _roll_cooldown_timer - delta)
	if _hurt_timer > 0.0:
		_hurt_timer = maxf(0.0, _hurt_timer - delta)
	if _flash_timer > 0.0:
		_flash_timer = maxf(0.0, _flash_timer - delta)
	if _attack_timer > 0.0:
		_attack_timer = maxf(0.0, _attack_timer - delta)
		var progress := 1.0 - _attack_timer / ATTACK_TIME
		var eased := 1.0 - (1.0 - progress) * (1.0 - progress)
		_swing_angle = lerpf(SWING_START, SWING_END, eased)
		var slash := get_node_or_null("Hitbox/Slash") as Sprite2D
		if _attack_timer == 0.0:
			_swing_return_timer = SWING_RETURN_TIME
			var hitbox := get_node_or_null("Hitbox") as Area2D
			if hitbox:
				hitbox.monitoring = false
			if slash:
				slash.visible = false
		elif slash:
			slash.visible = true
			slash.frame = clampi(int(progress * 3.0), 0, 2)
	elif _swing_return_timer > 0.0:
		_swing_return_timer = maxf(0.0, _swing_return_timer - delta)
		_swing_angle = lerpf(0.0, SWING_END, _swing_return_timer / SWING_RETURN_TIME)
	else:
		_swing_angle = 0.0

	var mouse_down := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if mouse_down and not _mouse_down:
		_start_attack()
	_mouse_down = mouse_down

	var move_dir := _read_move_input()
	if move_dir != Vector2.ZERO:
		_facing = move_dir
		_walk_time += delta
	else:
		_walk_time = 0.0

	var look := get_node_or_null("Look") as Node2D
	if look:
		look.set_facing(_facing)
		look.set_swing(_swing_angle)
		var walk_y := -absf(sin(_walk_time * 14.0)) * 2.0 if move_dir != Vector2.ZERO else 0.0
		var lunge := _attack_dir * 4.0 if _attack_timer > 0.0 else Vector2.ZERO
		look.position = Vector2(0.0, walk_y) + lunge
		if _roll_timer > 0.0:
			var roll_sign := -1.0 if _roll_dir.x < 0.0 else 1.0
			look.rotation = (1.0 - _roll_timer / ROLL_TIME) * TAU * roll_sign
		elif _attack_timer > 0.0:
			var attack_sign := -1.0 if _attack_dir.x < 0.0 else 1.0
			look.rotation = 0.15 * attack_sign
		else:
			look.rotation = 0.0
		look.modulate = Color(1.0, 0.25, 0.25, 1.0) if _flash_timer > 0.0 else Color.WHITE
		look.visible = true if _hurt_timer <= 0.0 else int(floorf(_hurt_timer / BLINK_INTERVAL)) % 2 == 0

	if Input.is_physical_key_pressed(KEY_SPACE):
		start_roll(move_dir)

	velocity = _roll_dir * roll_speed if _roll_timer > 0.0 else move_dir * speed
	if is_inside_tree():
		move_and_slide()

func apply_modifiers(mods: Dictionary) -> void:
	speed = BASE_SPEED * float(mods["speed"])
	var raw_damage := float(mods["damage"])
	damage = maxi(1, roundi(raw_damage))
	if raw_damage > 1.0 and damage < 2:
		damage = 2
	max_hp = maxi(1, BASE_MAX_HP + int(mods["max_hp"]))

func reset_hp() -> void:
	hp = max_hp
	_is_dead = false
	_hurt_timer = 0.0
	_flash_timer = 0.0
	var look := get_node_or_null("Look") as Node2D
	if look:
		look.modulate = Color.WHITE
		look.visible = true

func take_damage(amount: int) -> void:
	if amount <= 0:
		return
	if is_invulnerable() or _is_dead:
		return
	hp -= amount
	_hurt_timer = HURT_IFRAMES
	_flash_timer = HURT_FLASH_TIME
	var look := get_node_or_null("Look") as Node2D
	if look:
		look.modulate = Color(1.0, 0.25, 0.25, 1.0)
	_play_sfx("hurt")
	hurt.emit()
	if hp <= 0:
		_is_dead = true
		died.emit()

func start_roll(dir: Vector2) -> bool:
	if _roll_cooldown_timer > 0.0:
		return false
	_roll_dir = dir.normalized() if dir != Vector2.ZERO else _facing
	_roll_timer = ROLL_TIME
	_roll_cooldown_timer = ROLL_COOLDOWN
	_play_sfx("roll")
	return true

func is_invulnerable() -> bool:
	return _roll_timer > 0.0 or _hurt_timer > 0.0

func _read_move_input() -> Vector2:
	var dir := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W):
		dir.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S):
		dir.y += 1.0
	if Input.is_physical_key_pressed(KEY_A):
		dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		dir.x += 1.0
	return dir.normalized()

func _start_attack() -> void:
	if _attack_timer > 0.0 or not is_inside_tree():
		return
	var hitbox := get_node_or_null("Hitbox") as Area2D
	if hitbox == null:
		return
	var dir := (get_global_mouse_position() - global_position).normalized()
	if dir == Vector2.ZERO:
		dir = _facing
	_facing = dir
	_attack_dir = dir
	hitbox.rotation = dir.angle()
	_hit_bodies.clear()
	hitbox.monitoring = true
	_attack_timer = ATTACK_TIME
	_swing_return_timer = 0.0
	_swing_angle = SWING_START
	var look := get_node_or_null("Look") as Node2D
	if look:
		look.set_swing(_swing_angle)
	var slash := get_node_or_null("Hitbox/Slash") as Sprite2D
	if slash:
		slash.visible = true
		slash.frame = 0
	_play_sfx("swing")

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body == self or body in _hit_bodies:
		return
	if body.has_method("take_damage"):
		_hit_bodies.append(body)
		body.take_damage(damage)
		_play_sfx("hit")
		_hitstop()


func _hitstop() -> void:
	if not is_inside_tree():
		return
	Engine.time_scale = HITSTOP_SCALE
	get_tree().create_timer(HITSTOP_TIME, true, false, true).timeout.connect(
		func() -> void: Engine.time_scale = 1.0
	)

func _play_sfx(sound_name: String) -> void:
	if not is_inside_tree():
		return
	var sfx := get_node_or_null("/root/Sfx")
	if sfx:
		sfx.play(sound_name)
