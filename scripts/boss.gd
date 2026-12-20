extends CharacterBody2D

signal died

@export var max_hp := 30
var hp: int
var target: Node2D
var state := "rest"
var _state_timer := 1.0
var _sub_timer := 0.0
var _pattern_index := 0
var _last_phase := 1
var _charge_dir := Vector2.RIGHT
var _charge_hit := false
var _contact_cooldown := 0.0
var _spiral_angle := 0.0
var _sweep_center := 0.0
var _sweep_angle := 0.0
var _summons: Array[Node] = []
var _is_dead := false
var _anim_time := 0.0
var _flash_timer := 0.0

const PROJECTILE_SCENE := preload("res://scenes/projectile.tscn")
const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const BEAM_LENGTH := 600.0
const BEAM_WIDTH := 14.0
const CHARGE_DAMAGE := 2
const CONTACT_DAMAGE := 1
const CONTACT_COOLDOWN := 0.8

func _ready() -> void:
	add_to_group("boss")
	hp = max_hp

func _physics_process(delta: float) -> void:
	if _is_dead:
		return
	_anim_time += delta
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite:
		var pulse := 2.05 + sin(_anim_time * 4.0) * 0.05
		sprite.scale = Vector2(pulse, pulse)
		sprite.position.x = sin(_anim_time * 50.0) * 4.0 if state == "charge_windup" else 0.0
		var tint := Color(1.8, 0.4, 0.4) if state == "charge_windup" else _base_modulate()
		if _flash_timer > 0.0:
			_flash_timer -= delta
		if _flash_timer <= 0.0:
			sprite.modulate = tint
	_update_state(delta)

func _update_state(delta: float) -> void:
	velocity = Vector2.ZERO
	_state_timer -= delta
	if _contact_cooldown > 0.0:
		_contact_cooldown = maxf(0.0, _contact_cooldown - delta)
	match state:
		"rest":
			if target != null and is_instance_valid(target):
				var speed := 60.0 if phase() == 1 else 110.0
				velocity = (target.global_position - global_position).normalized() * speed
				if is_inside_tree():
					move_and_slide()
					_check_slide_contacts()
			if _state_timer <= 0.0:
				_start_pattern(next_pattern())
		"charge_windup":
			if _state_timer <= 0.0:
				state = "charge_dash"
				_state_timer = 0.5
				_charge_dir = Vector2.RIGHT.rotated(_angle_to_target())
				_charge_hit = false
				_play_sfx("boss_shot")
		"charge_dash":
			velocity = _charge_dir * 320.0
			if is_inside_tree():
				move_and_slide()
				_check_slide_contacts()
			if _state_timer <= 0.0:
				_enter_rest()
		"spiral":
			_sub_timer -= delta
			if _sub_timer <= 0.0:
				_spawn_projectiles([Vector2.RIGHT.rotated(_spiral_angle), Vector2.RIGHT.rotated(_spiral_angle + PI)])
				_spiral_angle += 0.35
				_sub_timer = 0.1
			if _state_timer <= 0.0:
				_enter_rest()
		"sweep_warn":
			if _state_timer <= 0.0:
				state = "sweep"
				_state_timer = 1.2
				_sweep_angle = _sweep_center - 0.9
				_sub_timer = 0.0
				_play_sfx("boss_shot")
				queue_redraw()
		"sweep":
			_sweep_angle = lerpf(_sweep_center - 0.9, _sweep_center + 0.9, clampf(1.0 - _state_timer / 1.2, 0.0, 1.0))
			_sub_timer -= delta
			if is_inside_tree() and _sub_timer <= 0.0 and is_instance_valid(target) and target.has_method("take_damage") and beam_hits(global_position, _sweep_angle, target.global_position):
				target.take_damage(1)
				_sub_timer = 0.4
			queue_redraw()
			if _state_timer <= 0.0:
				_enter_rest()

func _draw() -> void:
	if state == "sweep_warn":
		draw_line(Vector2.ZERO, Vector2.RIGHT.rotated(_sweep_center) * BEAM_LENGTH, Color(1.0, 0.2, 0.2, 0.45), 2.0)
	elif state == "sweep":
		draw_line(Vector2.ZERO, Vector2.RIGHT.rotated(_sweep_angle) * BEAM_LENGTH, Color(1.0, 0.85, 0.25, 0.9), BEAM_WIDTH)

func next_pattern() -> String:
	var p := phase()
	if p != _last_phase:
		_last_phase = p
		_pattern_index = 0
	var seq: Array = ["burst", "charge", "spiral"] if p == 1 else ["burst", "summon", "sweep", "spiral", "charge"]
	var pat: String = seq[_pattern_index % seq.size()]
	_pattern_index = (_pattern_index + 1) % seq.size()
	return pat

func beam_hits(origin: Vector2, angle: float, point: Vector2) -> bool:
	var dir := Vector2.RIGHT.rotated(angle)
	var rel := point - origin
	return rel.distance_to(dir * clampf(rel.dot(dir), 0.0, BEAM_LENGTH)) <= BEAM_WIDTH * 0.5

func _start_pattern(pat: String) -> void:
	match pat:
		"burst":
			_fire_burst()
			_enter_rest()
		"charge":
			state = "charge_windup"
			_state_timer = 0.6
		"spiral":
			state = "spiral"
			_state_timer = 2.0
			_sub_timer = 0.0
		"summon":
			_summon_guardians()
			_enter_rest()
		"sweep":
			state = "sweep_warn"
			_state_timer = 0.8
			_sweep_center = _angle_to_target()
			queue_redraw()

func _enter_rest() -> void:
	state = "rest"
	_state_timer = 1.0
	_charge_hit = false
	queue_redraw()

func _check_slide_contacts() -> void:
	for i in get_slide_collision_count():
		_on_body_contact(get_slide_collision(i).get_collider())

func _on_body_contact(body: Object) -> void:
	if _is_dead or body == null or body != target or not is_instance_valid(target):
		return
	if not target.has_method("take_damage"):
		return
	if state == "charge_dash":
		if _charge_hit:
			return
		_charge_hit = true
		target.call("take_damage", CHARGE_DAMAGE)
		return
	if _contact_cooldown > 0.0:
		return
	_contact_cooldown = CONTACT_COOLDOWN
	target.call("take_damage", CONTACT_DAMAGE)

func _angle_to_target() -> float:
	if not is_instance_valid(target) or target.global_position == global_position:
		return 0.0
	return (target.global_position - global_position).angle()

func take_damage(amount: int) -> void:
	if _is_dead:
		return
	hp -= amount
	_play_sfx("hit")
	if hp <= 0:
		_is_dead = true
		state = "rest"
		queue_redraw()
		died.emit()
		_play_sfx("boss_die")
		_die()
		return
	_flash_timer = 0.08
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite:
		sprite.modulate = Color(3, 3, 3)

func _base_modulate() -> Color:
	return Color(1.3, 0.7, 0.7) if phase() == 2 else Color.WHITE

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

func phase() -> int:
	return 1 if hp * 2 > max_hp else 2

func burst_directions(count: int) -> Array[Vector2]:
	var dirs: Array[Vector2] = []
	if count <= 0:
		return dirs
	var step := TAU / float(count)
	for i in range(count):
		dirs.append(Vector2.RIGHT.rotated(step * float(i)))
	return dirs

func _fire_burst() -> void:
	_spawn_projectiles(burst_directions(8 if phase() == 1 else 12))

func _spawn_projectiles(dirs: Array) -> void:
	var parent := get_parent()
	if parent == null:
		return
	_play_sfx("boss_shot")
	for dir in dirs:
		var proj := PROJECTILE_SCENE.instantiate()
		proj.position = position
		proj.direction = dir
		proj.shooter = self
		parent.add_child(proj)

func _summon_guardians() -> void:
	var parent := get_parent()
	if not is_inside_tree() or parent == null:
		return
	_summons = _summons.filter(func(n: Node) -> bool: return is_instance_valid(n) and not n.is_queued_for_deletion() and not n.get("_dead"))
	for offset in [Vector2(-60.0, 0.0), Vector2(60.0, 0.0)]:
		if _summons.size() >= 4:
			break
		var minion := ENEMY_SCENE.instantiate()
		minion.position = position + offset
		minion.target = target
		parent.add_child(minion)
		_summons.append(minion)
		_play_sfx("boss_shot")
