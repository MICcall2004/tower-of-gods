extends Node

const SOUNDS := {
	"swing": preload("res://assets/sfx/swing.wav"),
	"hit": preload("res://assets/sfx/hit.wav"),
	"enemy_die": preload("res://assets/sfx/enemy_die.wav"),
	"hurt": preload("res://assets/sfx/hurt.wav"),
	"roll": preload("res://assets/sfx/roll.wav"),
	"door": preload("res://assets/sfx/door.wav"),
	"boss_shot": preload("res://assets/sfx/boss_shot.wav"),
	"blip": preload("res://assets/sfx/blip.wav"),
	"resurrect": preload("res://assets/sfx/resurrect.wav"),
	"boss_die": preload("res://assets/sfx/boss_die.wav"),
}
const BGM_STREAM := preload("res://assets/sfx/bgm.wav")
const POOL_SIZE := 8

var _players: Array[AudioStreamPlayer] = []
var _bgm: AudioStreamPlayer
var _next_index := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(POOL_SIZE):
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)
	_bgm = AudioStreamPlayer.new()
	_bgm.volume_db = -8.0
	_bgm.stream = BGM_STREAM
	_bgm.finished.connect(_bgm.play)
	add_child(_bgm)


func play(sound: String) -> void:
	if not SOUNDS.has(sound) or _players.is_empty():
		return
	var player := _players[_next_index]
	_next_index = (_next_index + 1) % _players.size()
	player.stream = SOUNDS[sound]
	player.pitch_scale = randf_range(0.92, 1.08)
	player.play()


func play_bgm() -> void:
	if _bgm == null or _bgm.playing:
		return
	_bgm.play()


func stop_bgm() -> void:
	if _bgm == null:
		return
	_bgm.stop()


func _exit_tree() -> void:
	if _bgm:
		_bgm.stop()
	for player in _players:
		player.stop()
