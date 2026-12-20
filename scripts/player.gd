extends CharacterBody2D

signal died
signal hurt
signal heavy_hit

const HIT_SPARK_SCENE := preload("res://scenes/hit_spark.tscn")
const DAMAGE_NUMBER_SCENE := preload("res://scenes/damage_number.tscn")

@export var speed := 200.0
@export var roll_speed := 500.0

const BASE_SPEED := 200.0
const BASE_MAX_HP := 5
const ROLL_TIME := 0.25
const ROLL_COOLDOWN := 0.6
const ATTACK_TIME := 0.15
const COMBO_WINDOW := 0.45
const SPIN_ATTACK_TIME := 0.25
const SPIN_RECOVERY_TIME := 0.35
const SPIN_RADIUS := 44.0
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
var combo_step := 0

var _is_dead := false
var _facing := Vector2.RIGHT
var _roll_dir := Vector2.RIGHT
var _roll_timer := 0.0
var _roll_cooldown_timer := 0.0
var _attack_timer := 0.0
var _attack_recovery_timer := 0.0
var _combo_timer := 0.0
var _attack_dir := Vector2.RIGHT
var _swing_return_timer := 0.0
var _swing_angle := 0.0
var _afterimage_timer := 0.0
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
	_attack_recovery_timer = maxf(0.0, _attack_recovery_timer - delta)
	if _attack_timer <= 0.0 and _combo_timer > 0.0:
		_combo_timer = maxf(0.0, _combo_timer - delta)
		if _combo_timer == 0.0:
			combo_step = 0
	if _attack_timer > 0.0:
		_attack_timer = maxf(0.0, _attack_timer - delta)
		var progress := 1.0 - _attack_timer / (SPIN_ATTACK_TIME if combo_step == 2 else ATTACK_TIME)
		var eased := 1.0 - (1.0 - progress) * (1.0 - progress)
		_swing_angle = 0.0 if combo_step == 2 else (lerpf(SWING_START, SWING_END, eased) if combo_step == 0 else lerpf(SWING_END, SWING_START, eased))
		if combo_step == 2:
			_check_spin_hits()
		_afterimage_timer -= delta
		if _afterimage_timer <= 0.0:
			_afterimage_timer = 0.04
			_spawn_afterimage()
		var active_slash := get_node_or_null("SpinSlash" if combo_step == 2 else "Hitbox/Slash") as Sprite2D
		if _attack_timer == 0.0:
			_attack_recovery_timer = SPIN_RECOVERY_TIME if combo_step == 2 else 0.0
			_swing_return_timer = 0.0 if combo_step == 2 else SWING_RETURN_TIME
			_combo_timer = COMBO_WINDOW
			var hitbox := get_node_or_null("Hitbox") as Area2D
			if hitbox:
				hitbox.monitoring = false
			if active_slash:
				active_slash.visible = false
		elif active_slash:
			active_slash.visible = true
			active_slash.frame = clampi(int(progress * 5.0), 0, 4)
	elif _swing_return_timer > 0.0:
		_swing_return_timer = maxf(0.0, _swing_return_timer - delta)
		_swing_angle = lerpf(0.0, SWING_END if combo_step == 0 else SWING_START, _swing_return_timer / SWING_RETURN_TIME)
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
			look.rotation = (1.0 - _attack_timer / SPIN_ATTACK_TIME) * TAU * attack_sign if combo_step == 2 else 0.15 * attack_sign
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
	if _attack_timer > 0.0 or _attack_recovery_timer > 0.0 or not is_inside_tree():
		return
	var hitbox := get_node_or_null("Hitbox") as Area2D
	if hitbox == null:
		return
	combo_step = (combo_step + 1) % 3 if _combo_timer > 0.0 else 0
	_combo_timer = 0.0
	var dir := (get_global_mouse_position() - global_position).normalized()
	if dir == Vector2.ZERO:
		dir = _facing
	_facing = dir
	_attack_dir = dir
	hitbox.rotation = dir.angle()
	_hit_bodies.clear()
	_swing_return_timer = 0.0
	_afterimage_timer = 0.0
	var is_spin := combo_step == 2
	hitbox.monitoring = not is_spin
	_attack_timer = SPIN_ATTACK_TIME if is_spin else ATTACK_TIME
	_swing_angle = 0.0 if is_spin else (SWING_START if combo_step == 0 else SWING_END)
	var look := get_node_or_null("Look") as Node2D
	if look:
		look.set_swing(_swing_angle)
	var slash := get_node_or_null("Hitbox/Slash") as Sprite2D
	var spin_slash := get_node_or_null("SpinSlash") as Sprite2D
	if slash:
		slash.visible = not is_spin
	if spin_slash:
		spin_slash.visible = is_spin
	var active_slash := spin_slash if is_spin else slash
	if active_slash:
		if look and "slash_wide_texture" in look:
			active_slash.texture = look.slash_spin_texture if is_spin else look.slash_wide_texture
		active_slash.hframes = 5
		active_slash.flip_v = combo_step == 1
		active_slash.frame = 0
	if is_spin:
		_check_spin_hits()
	_play_sfx("swing")
	if is_spin:
		_play_sfx("swing")

func _on_hitbox_body_entered(body: Node2D) -> void:
	_apply_hit(body, damage, false)

func _check_spin_hits() -> void:
	var targets := get_tree().get_nodes_in_group("enemies") + get_tree().get_nodes_in_group("boss")
	if get_parent():
		targets.append_array(get_parent().get_children())
	for node in targets:
		if node is Node2D and node != self and node not in _hit_bodies and node.has_method("take_damage") and global_position.distance_to(node.global_position) <= SPIN_RADIUS:
			_apply_hit(node, damage * 2, true)

func _apply_hit(body: Node2D, amount: int, heavy: bool) -> void:
	if body == self or body in _hit_bodies or not body.has_method("take_damage"):
		return
	_hit_bodies.append(body)
	body.take_damage(amount)
	_play_sfx("hit")
	var parent := get_parent()
	if parent:
		for fx in [[HIT_SPARK_SCENE, Vector2.ZERO, false], [DAMAGE_NUMBER_SCENE, Vector2(-8.0, -16.0), true]]:
			var node := (fx[0] as PackedScene).instantiate()
			parent.add_child(node)
			node.global_position = body.global_position + fx[1]
			if fx[2]:
				node.setup(amount, heavy)
	if heavy:
		heavy_hit.emit()
	_hitstop(0.08 if heavy else HITSTOP_TIME)

func _spawn_afterimage() -> void:
	var parent := get_parent()
	var look := get_node_or_null("Look") as Node2D
	if parent == null or look == null or not is_inside_tree():
		return
	var ghost := Node2D.new()
	ghost.rotation = look.rotation
	ghost.scale = look.scale
	ghost.modulate = Color(1.0, 0.9, 0.6, 0.5)
	for child in look.get_children():
		if child is Sprite2D and child.visible:
			var s := Sprite2D.new()
			s.texture = child.texture
			s.transform = child.transform
			s.centered = child.centered
			s.offset = child.offset
			ghost.add_child(s)
	parent.add_child(ghost)
	ghost.global_position = look.global_position
	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, 0.15)
	tween.tween_callback(ghost.queue_free)

func _hitstop(duration: float = HITSTOP_TIME) -> void:
	if not is_inside_tree():
		return
	Engine.time_scale = HITSTOP_SCALE
	get_tree().create_timer(duration, true, false, true).timeout.connect(
		func() -> void: Engine.time_scale = 1.0
	)

func _play_sfx(sound_name: String) -> void:
	if not is_inside_tree():
		return
	var sfx := get_node_or_null("/root/Sfx")
	if sfx:
		sfx.play(sound_name)
