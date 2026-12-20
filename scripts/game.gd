extends Node2D

const ROOM_SCENE := preload("res://scenes/room.tscn")

var run := RunState.new()
var rng := RandomNumberGenerator.new()
var story := Story.new()
var room: Node2D
var _last_hp := -1
var _last_max_hp := -1
var _shake_time := 0.0
var _shake_duration := 0.0
var _input_lock_timer := 0.0


func _ready() -> void:
	rng.randomize()
	$Player.died.connect(_on_player_died)
	if $Player.has_signal("hurt"):
		$Player.connect("hurt", _on_player_hurt)
	$Pet.target = $Player
	if is_inside_tree():
		var sfx := get_node_or_null("/root/Sfx")
		if sfx and sfx.has_method("play_bgm"):
			sfx.play_bgm()
	run.start_floor(rng)
	_refresh_hud()
	play_dialogue(Story.PROLOGUE)
	load_room()


func _process(delta: float) -> void:
	if $Player.hp != _last_hp or $Player.max_hp != _last_max_hp:
		_last_hp = $Player.hp
		_last_max_hp = $Player.max_hp
		$HUD.set_hp(_last_hp, _last_max_hp)
	if _input_lock_timer > 0.0:
		_input_lock_timer = maxf(0.0, _input_lock_timer - delta)
		if _input_lock_timer == 0.0:
			$Player.set_physics_process(true)
	if _shake_time > 0.0:
		_shake_time = maxf(0.0, _shake_time - delta)
		var ratio := _shake_time / _shake_duration if _shake_duration > 0.0 else 0.0
		var strength := 4.0 * ratio
		var cam := get_node_or_null("Camera2D") as Camera2D
		if cam:
			cam.offset = Vector2(rng.randf_range(-strength, strength), rng.randf_range(-strength, strength))
			if _shake_time == 0.0:
				_shake_duration = 0.0
				cam.offset = Vector2.ZERO


func load_room() -> void:
	if is_instance_valid(room):
		room.queue_free()
	room = ROOM_SCENE.instantiate()
	room.cleared.connect(_on_room_cleared)
	room.exit_entered.connect(_on_exit_entered)
	room.journal_opened.connect(_on_journal_opened)
	add_child(room)
	move_child(room, 0)
	$Player.position = Vector2(320.0, 300.0)
	room.setup(run.current_room(), $Player, rng)


func play_dialogue(lines: Array[String]) -> void:
	get_tree().paused = true
	if not $HUD.dialogue_finished.is_connected(_on_dialogue_finished):
		$HUD.dialogue_finished.connect(_on_dialogue_finished, CONNECT_ONE_SHOT)
	$HUD.show_dialogue(lines)


func _on_dialogue_finished() -> void:
	get_tree().paused = false
	$Player.set_physics_process(false)
	_input_lock_timer = 0.15


func _on_exit_entered() -> void:
	var result := run.advance(rng)
	if result == "room" or result == "floor":
		call_deferred("load_room")
		_refresh_hud()


func _on_room_cleared() -> void:
	if run.current_room()["type"] == "boss":
		_start_shake(0.5)
		_finish(run.ending())


func _on_journal_opened() -> void:
	var lines: Array[String] = [story.journal(run.floor_index)]
	play_dialogue(lines)


func _on_player_died() -> void:
	if run.on_player_died(rng) == "game_over":
		_finish("bad")
		return
	_play_sfx("resurrect")
	var mods := run.mutation.stat_modifiers()
	$Player.apply_modifiers(mods)
	$Player.reset_hp()
	$Player/Look.set_mutations(run.mutation.mutated)
	$HUD.set_vision(float(mods["vision"]))
	_refresh_hud()
	call_deferred("load_room")
	if run.mutation.deaths == 1:
		play_dialogue(Story.FIRST_DEATH)


func _finish(kind: String) -> void:
	get_tree().paused = true
	if $HUD.dialogue_finished.is_connected(_on_dialogue_finished):
		$HUD.dialogue_finished.disconnect(_on_dialogue_finished)
	if not $HUD.dialogue_finished.is_connected(_on_ending_finished):
		$HUD.dialogue_finished.connect(_on_ending_finished, CONNECT_ONE_SHOT)
	$HUD.show_ending(kind, story.ending_text(kind))


func _on_ending_finished() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _refresh_hud() -> void:
	$HUD.set_floor(run.floor_index)
	$HUD.set_mutations(run.mutation.mutated)
	_last_hp = $Player.hp
	_last_max_hp = $Player.max_hp
	$HUD.set_hp(_last_hp, _last_max_hp)


func _on_player_hurt() -> void:
	_start_shake(0.2)


func _start_shake(duration: float) -> void:
	_shake_time = maxf(_shake_time, duration)
	_shake_duration = maxf(_shake_duration, duration)


func _play_sfx(sfx_name: String) -> void:
	if not is_inside_tree():
		return
	var sfx := get_node_or_null("/root/Sfx")
	if sfx:
		sfx.play(sfx_name)
