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
const SETTINGS_PATH := "user://settings.cfg"

var settings_path := SETTINGS_PATH
var _players: Array[AudioStreamPlayer] = []
var _bgm: AudioStreamPlayer
var _next_index := 0
var _bgm_volume := 1.0
var _sfx_volume := 1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(POOL_SIZE):
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)
	_bgm = AudioStreamPlayer.new()
	_bgm.stream = BGM_STREAM
	_bgm.finished.connect(_bgm.play)
	add_child(_bgm)
	_load_settings()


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
func set_bgm_volume(v: float) -> void: _set_volume(v, true)
func set_sfx_volume(v: float) -> void: _set_volume(v, false)
func get_bgm_volume() -> float: return _bgm_volume
func get_sfx_volume() -> float: return _sfx_volume
func _set_volume(v: float, is_bgm: bool) -> void:
	if is_bgm: _bgm_volume = clampf(v, 0.0, 1.0)
	else: _sfx_volume = clampf(v, 0.0, 1.0)
	_apply_volumes()
	_save_settings()
func _apply_volumes() -> void:
	if _bgm: _bgm.volume_db = -80.0 if _bgm_volume <= 0.0 else linear_to_db(_bgm_volume) - 8.0
	var db := -80.0 if _sfx_volume <= 0.0 else linear_to_db(_sfx_volume)
	for player in _players: player.volume_db = db
func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "bgm", _bgm_volume)
	cfg.set_value("audio", "sfx", _sfx_volume)
	cfg.save(settings_path)
func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(settings_path) == OK:
		_bgm_volume = clampf(float(cfg.get_value("audio", "bgm", 1.0)), 0.0, 1.0)
		_sfx_volume = clampf(float(cfg.get_value("audio", "sfx", 1.0)), 0.0, 1.0)
	_apply_volumes()
