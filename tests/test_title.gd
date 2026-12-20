extends RefCounted

const SCENE := preload("res://scenes/title.tscn")
const TEST_SAVE_PATH := "user://test_save.json"


func _make() -> Control:
	var title := SCENE.instantiate() as Control
	title.change_scene = false
	title.save_path = TEST_SAVE_PATH
	return title


func _remove_save() -> void:
	SaveSystem.delete_save(TEST_SAVE_PATH)


func _write_save() -> void:
	var f := FileAccess.open(TEST_SAVE_PATH, FileAccess.WRITE)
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
	var ok: bool = Engine.get_meta("continue_run") == false and not SaveSystem.has_save(TEST_SAVE_PATH)
	title.free()
	_remove_save()
	return ok


func test_continue_run_sets_meta_true() -> bool:
	var title := _make()
	title._ready()
	title.continue_run()
	var ok: bool = Engine.get_meta("continue_run") == true
	Engine.set_meta("continue_run", false)
	title.free()
	return ok
