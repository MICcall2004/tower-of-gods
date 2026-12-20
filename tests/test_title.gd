extends RefCounted

const SCENE := preload("res://scenes/title.tscn")
const SAVE_PATH := "user://save.json"


func _make() -> Control:
	var title := SCENE.instantiate() as Control
	title.change_scene = false
	return title


func _remove_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))


func _write_save() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string("{}")
		f.close()


func test_continue_button_hidden_without_save() -> bool:
	_remove_save()
	var title := _make()
	title._ready()
	var btn := title.get_node("Menu/ContinueButton") as Button
	var ok: bool = not title.has_save() and not btn.visible
	title.free()
	return ok


func test_continue_button_visible_with_save() -> bool:
	_write_save()
	var title := _make()
	title._ready()
	var btn := title.get_node("Menu/ContinueButton") as Button
	var ok: bool = title.has_save() and btn.visible
	title.free()
	_remove_save()
	return ok


func test_start_new_deletes_save_and_sets_meta_false() -> bool:
	_write_save()
	var title := _make()
	title._ready()
	title.start_new()
	var ok: bool = Engine.get_meta("continue_run") == false and not FileAccess.file_exists(SAVE_PATH)
	title.free()
	_remove_save()
	return ok


func test_continue_run_sets_meta_true() -> bool:
	var title := _make()
	title._ready()
	title.continue_run()
	var ok: bool = Engine.get_meta("continue_run") == true
	title.free()
	return ok
