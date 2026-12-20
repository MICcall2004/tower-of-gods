extends Node2D

const ROOM_SCENE := preload("res://scenes/room.tscn")

var run := RunState.new()
var rng := RandomNumberGenerator.new()
var story := Story.new()
var room: Node2D
var _last_hp := -1
var _last_max_hp := -1


func _ready() -> void:
	rng.randomize()
	$Player.died.connect(_on_player_died)
	$Pet.target = $Player
	run.start_floor(rng)
	_refresh_hud()
	play_dialogue(Story.PROLOGUE)
	load_room()


func _process(_delta: float) -> void:
	if $Player.hp != _last_hp or $Player.max_hp != _last_max_hp:
		_last_hp = $Player.hp
		_last_max_hp = $Player.max_hp
		$HUD.set_hp(_last_hp, _last_max_hp)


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


func _on_exit_entered() -> void:
	var result := run.advance(rng)
	if result == "room" or result == "floor":
		call_deferred("load_room")
		_refresh_hud()


func _on_room_cleared() -> void:
	if run.current_room()["type"] == "boss":
		_finish(run.ending())


func _on_journal_opened() -> void:
	var lines: Array[String] = [story.journal(run.floor_index)]
	play_dialogue(lines)


func _on_player_died() -> void:
	if run.on_player_died(rng) == "game_over":
		_finish("bad")
		return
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
