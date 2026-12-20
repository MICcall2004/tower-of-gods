extends CharacterBody2D

signal died

@export var speed := 200.0
@export var roll_speed := 500.0

const BASE_SPEED := 200.0
const BASE_MAX_HP := 5
const ROLL_TIME := 0.25
const ROLL_COOLDOWN := 0.6
const ATTACK_TIME := 0.15

var max_hp := 5
var hp := 5
var damage := 1

var _is_dead := false
var _facing := Vector2.RIGHT
var _roll_dir := Vector2.RIGHT
var _roll_timer := 0.0
var _roll_cooldown_timer := 0.0
var _attack_timer := 0.0
var _hit_bodies: Array = []

func _ready() -> void:
	var hitbox := get_node_or_null("Hitbox") as Area2D
	if hitbox:
		hitbox.monitoring = false
		hitbox.body_entered.connect(_on_hitbox_body_entered)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_start_attack()

func _physics_process(delta: float) -> void:
	if _roll_timer > 0.0:
		_roll_timer = maxf(0.0, _roll_timer - delta)
	if _roll_cooldown_timer > 0.0:
		_roll_cooldown_timer = maxf(0.0, _roll_cooldown_timer - delta)
	if _attack_timer > 0.0:
		_attack_timer = maxf(0.0, _attack_timer - delta)
		if _attack_timer == 0.0:
			var hitbox := get_node_or_null("Hitbox") as Area2D
			if hitbox:
				hitbox.monitoring = false

	var move_dir := _read_move_input()
	if move_dir != Vector2.ZERO:
		_facing = move_dir
	if has_node("Look"): $Look.set_facing(_facing)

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

func take_damage(amount: int) -> void:
	if is_invulnerable() or _is_dead:
		return
	hp -= amount
	if hp <= 0:
		_is_dead = true
		died.emit()

func start_roll(dir: Vector2) -> bool:
	if _roll_cooldown_timer > 0.0:
		return false
	_roll_dir = dir.normalized() if dir != Vector2.ZERO else _facing
	_roll_timer = ROLL_TIME
	_roll_cooldown_timer = ROLL_COOLDOWN
	return true

func is_invulnerable() -> bool:
	return _roll_timer > 0.0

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
	hitbox.rotation = dir.angle()
	_hit_bodies.clear()
	hitbox.monitoring = true
	_attack_timer = ATTACK_TIME

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body == self or body in _hit_bodies:
		return
	if body.has_method("take_damage"):
		_hit_bodies.append(body)
		body.take_damage(damage)
