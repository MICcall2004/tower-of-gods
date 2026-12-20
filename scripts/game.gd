extends Node2D

const ROOM_SCENE := preload("res://scenes/room.tscn")
const TITLE_SCENE := "res://scenes/title.tscn"

var save_path := SaveSystem.SAVE_PATH
var change_scene := true
var run := RunState.new()
var rng := RandomNumberGenerator.new()
var story := Story.new()
var dialogue := DialogueData.new()
var room: Node2D
var _last_hp := -1
var _last_max_hp := -1
var _shake_time := 0.0
var _shake_duration := 0.0
var _input_lock_timer := 0.0
var _dialogue_then: Callable = Callable()
var _pending_choice: Dictionary = {}
var _ending := false


func _ready() -> void:
	rng.randomize()
	$Player.died.connect(_on_player_died)
	if $Player.has_signal("hurt"):
		$Player.connect("hurt", _on_player_hurt)
	if $Player.has_signal("heavy_hit"):
		$Player.connect("heavy_hit", _on_player_heavy_hit)
	$PauseMenu.save_requested.connect(_on_pause_save)
	$PauseMenu.title_requested.connect(_on_pause_title)
	$PauseMenu.resume_requested.connect(_on_pause_resume)
	$Pet.target = $Player
	if is_inside_tree():
		var sfx := get_node_or_null("/root/Sfx")
		if sfx and sfx.has_method("play_bgm"):
			sfx.play_bgm()
	var want_continue := Engine.has_meta("continue_run") and bool(Engine.get_meta("continue_run"))
	Engine.set_meta("continue_run", false)
	var continued := want_continue and SaveSystem.load_into(run, save_path)
	run.start_floor(rng)
	if continued:
		_apply_run_to_player()
		_refresh_hud()
		var intro := dialogue.floor_intro(run.floor_index)
		if not intro.is_empty():
			play_sequence(intro)
	else:
		_refresh_hud()
		SaveSystem.save(run, save_path)
		play_sequence(Story.PROLOGUE, func() -> void: play_sequence(dialogue.floor_intro(1)))
	load_room()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE):
		return
	if $PauseMenu.is_open() or $HUD.is_dialogue_open() or $HUD.is_choice_open() or $FloorTransition.visible or _ending:
		return
	$PauseMenu.open()
	if get_viewport():
		get_viewport().set_input_as_handled()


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
	if room.has_method("apply_theme"):
		room.apply_theme(FloorTheme.for_floor(run.floor_index))
	if run.current_room()["type"] == "boss":
		play_sequence(dialogue.boss_intro())


func play_sequence(lines: Array, then: Callable = Callable()) -> void:
	_dialogue_then = then
	get_tree().paused = true
	if not $HUD.dialogue_finished.is_connected(_on_dialogue_finished):
		$HUD.dialogue_finished.connect(_on_dialogue_finished, CONNECT_ONE_SHOT)
	$HUD.show_dialogue(lines)


func play_dialogue(lines: Array) -> void:
	play_sequence(lines)


func _on_dialogue_finished() -> void:
	var next := _dialogue_then
	_dialogue_then = Callable()
	get_tree().paused = false
	if next.is_valid():
		next.call()
	if not $HUD.is_dialogue_open() and not $HUD.is_choice_open():
		$Player.set_physics_process(false)
		_input_lock_timer = 0.15


func _on_exit_entered() -> void:
	var prev_floor := run.floor_index
	var result := run.advance(rng)
	if result == "room":
		call_deferred("load_room")
		_refresh_hud()
	elif result == "floor":
		_refresh_hud()
		_play_floor_transition(prev_floor, run.floor_index)


func _play_floor_transition(from_floor: int, to_floor: int) -> void:
	get_tree().paused = true
	var transition := $FloorTransition
	if not transition.finished.is_connected(_on_floor_transition_finished):
		transition.finished.connect(_on_floor_transition_finished, CONNECT_ONE_SHOT)
	var floor_name := DialogueData.FLOOR_NAMES[to_floor] if to_floor < DialogueData.FLOOR_NAMES.size() else ""
	transition.play(from_floor, to_floor, floor_name)


func _on_floor_transition_finished() -> void:
	get_tree().paused = false
	SaveSystem.save(run, save_path)
	load_room()
	var intro := dialogue.floor_intro(run.floor_index)
	if not intro.is_empty():
		play_sequence(intro)


func _on_room_cleared() -> void:
	var room_type: String = run.current_room()["type"]
	if room_type == "boss":
		_start_shake(0.5)
		_finish(run.ending())
	elif room_type == "combat":
		var line := dialogue.room_clear_line(run.floor_index, rng)
		if not line.is_empty():
			$HUD.show_toast(str(line["speaker"]), str(line["text"]))


func _on_journal_opened() -> void:
	var lines: Array = [{"speaker": "narration", "text": story.journal(run.floor_index)}]
	var choice := dialogue.floor_choice(run.floor_index)
	if run.has_chosen(run.floor_index) or choice.is_empty():
		play_sequence(lines)
		return
	play_sequence(lines, func() -> void: _open_floor_choice(choice))


func _open_floor_choice(choice: Dictionary) -> void:
	_pending_choice = choice
	var options: Array[String] = []
	for opt in choice["options"]:
		options.append(str(opt["text"]))
	get_tree().paused = true
	if not $HUD.choice_made.is_connected(_on_choice_made):
		$HUD.choice_made.connect(_on_choice_made, CONNECT_ONE_SHOT)
	$HUD.show_choice(choice["lines"], options)


func _on_choice_made(index: int) -> void:
	var options: Array = _pending_choice.get("options", [])
	_pending_choice = {}
	get_tree().paused = false
	$Player.set_physics_process(false)
	_input_lock_timer = 0.15
	if index < 0 or index >= options.size():
		return
	var effect := str(options[index].get("effect", ""))
	run.apply_choice(effect)
	if effect == "power":
		$Player.damage += 1
		$HUD.show_toast("pet", "좋다. 더 깊이 받아들여라.")
	elif effect == "mercy":
		$Player.reset_hp()
		$HUD.show_toast("hero", "아직은 인간으로 남아 있겠어.")
	_refresh_hud()


func _on_player_died() -> void:
	if run.on_player_died(rng) == "game_over":
		_finish("bad")
		return
	_play_sfx("resurrect")
	_apply_run_to_player()
	SaveSystem.save(run, save_path)
	_refresh_hud()
	call_deferred("load_room")
	var death_seq := dialogue.death_lines(run.mutation.mutated.back())
	if run.mutation.deaths == 1:
		play_sequence(Story.FIRST_DEATH, func() -> void: play_sequence(death_seq))
	else:
		play_sequence(death_seq)


func _apply_run_to_player() -> void:
	var mods := run.mutation.stat_modifiers()
	$Player.apply_modifiers(mods)
	$Player.damage += run.corruption
	$Player.reset_hp()
	$Player/Look.set_mutations(run.mutation.mutated)
	$HUD.set_vision(float(mods["vision"]))


func _finish(kind: String) -> void:
	_ending = true
	_dialogue_then = Callable()
	get_tree().paused = true
	if $HUD.dialogue_finished.is_connected(_on_dialogue_finished):
		$HUD.dialogue_finished.disconnect(_on_dialogue_finished)
	if not $HUD.dialogue_finished.is_connected(_on_ending_finished):
		$HUD.dialogue_finished.connect(_on_ending_finished, CONNECT_ONE_SHOT)
	$HUD.show_ending(kind, story.ending_text(kind))


func _on_ending_finished() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	SaveSystem.delete_save(save_path)
	if change_scene and is_inside_tree():
		get_tree().change_scene_to_file(TITLE_SCENE)


func _on_pause_save() -> void:
	SaveSystem.save(run, save_path)
	$PauseMenu.show_saved()


func _on_pause_title() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	if change_scene and is_inside_tree():
		get_tree().change_scene_to_file(TITLE_SCENE)


func _on_pause_resume() -> void:
	$Player.set_physics_process(false)
	_input_lock_timer = 0.15


func _refresh_hud() -> void:
	$HUD.set_floor(run.floor_index)
	$HUD.set_mutations(run.mutation.mutated)
	_last_hp = $Player.hp
	_last_max_hp = $Player.max_hp
	$HUD.set_hp(_last_hp, _last_max_hp)


func _on_player_hurt() -> void:
	_start_shake(0.2)


func _on_player_heavy_hit() -> void:
	_start_shake(0.3)


func _start_shake(duration: float) -> void:
	_shake_time = maxf(_shake_time, duration)
	_shake_duration = maxf(_shake_duration, duration)


func _play_sfx(sfx_name: String) -> void:
	if not is_inside_tree():
		return
	var sfx := get_node_or_null("/root/Sfx")
	if sfx:
		sfx.play(sfx_name)
