extends CharacterBody2D

signal died

@export var max_hp := 30
var hp: int
var target: Node2D
var _fire_timer := 2.0
var _is_dead := false
var _anim_time := 0.0
var _flash_timer := 0.0

const PROJECTILE_SCENE := preload("res://scenes/projectile.tscn")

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
		if _flash_timer > 0.0:
			_flash_timer -= delta
			if _flash_timer <= 0.0:
				sprite.modulate = _base_modulate()
		else:
			sprite.modulate = _base_modulate()
	if target != null and is_instance_valid(target):
		var speed := 60.0 if phase() == 1 else 110.0
		velocity = (target.global_position - global_position).normalized() * speed
		if is_inside_tree():
			move_and_slide()
	_fire_timer -= delta
	if _fire_timer <= 0.0:
		_fire_burst()
		_fire_timer = 2.0 if phase() == 1 else 1.0

func take_damage(amount: int) -> void:
	if _is_dead:
		return
	hp -= amount
	_play_sfx("hit")
	if hp <= 0:
		_is_dead = true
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
	var parent := get_parent()
	if parent == null:
		return
	_play_sfx("boss_shot")
	var count := 8 if phase() == 1 else 12
	for dir in burst_directions(count):
		var proj := PROJECTILE_SCENE.instantiate()
		proj.position = position
		proj.direction = dir
		proj.shooter = self
		parent.add_child(proj)
