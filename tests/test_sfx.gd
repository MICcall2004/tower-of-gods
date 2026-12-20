extends RefCounted

const SFX_SCRIPT := preload("res://scripts/sfx.gd")


func _spawn_sfx() -> Node:
	var sfx: Node = SFX_SCRIPT.new()
	var tree := Engine.get_main_loop() as SceneTree
	tree.root.add_child(sfx)
	return sfx


func _cleanup_sfx(sfx: Node) -> void:
	if is_instance_valid(sfx):
		if sfx.get_parent():
			sfx.get_parent().remove_child(sfx)
		sfx.free()


func test_sounds_has_all_ten_keys() -> bool:
	var expected := [
		"swing",
		"hit",
		"enemy_die",
		"hurt",
		"roll",
		"door",
		"boss_shot",
		"blip",
		"resurrect",
		"boss_die",
	]
	if SFX_SCRIPT.SOUNDS.size() != 10:
		return false
	for key in expected:
		if not SFX_SCRIPT.SOUNDS.has(key) or SFX_SCRIPT.SOUNDS[key] == null:
			return false
	return true


func test_ready_creates_pool_of_players() -> bool:
	var sfx := _spawn_sfx()
	var ok: bool = (
		sfx._players.size() == SFX_SCRIPT.POOL_SIZE
		and sfx._bgm != null
		and sfx.process_mode == Node.PROCESS_MODE_ALWAYS
	)
	_cleanup_sfx(sfx)
	return ok


func test_play_unknown_sound_is_ignored() -> bool:
	var sfx := _spawn_sfx()
	sfx.play("없는이름")
	var ok: bool = sfx._players[0].stream == null
	_cleanup_sfx(sfx)
	return ok


func test_play_swing_succeeds() -> bool:
	var sfx := _spawn_sfx()
	sfx.play("swing")
	var ok: bool = (
		sfx._players[0].stream == SFX_SCRIPT.SOUNDS["swing"]
		and sfx._players[0].pitch_scale >= 0.9199
		and sfx._players[0].pitch_scale <= 1.0801
	)
	_cleanup_sfx(sfx)
	return ok
