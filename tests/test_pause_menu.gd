extends RefCounted

const PAUSE_SCENE := preload("res://scenes/pause_menu.tscn")
const SFX_SCRIPT := preload("res://scripts/sfx.gd")
const TEST_SETTINGS_PATH := "user://test_settings.cfg"

func _make_menu() -> CanvasLayer:
	return PAUSE_SCENE.instantiate() as CanvasLayer

func _cleanup(node: Node) -> void:
	if is_instance_valid(node):
		if node.get_parent():
			node.get_parent().remove_child(node)
		node.free()

func test_open_close_and_resume_signal() -> bool:
	var menu := _make_menu()
	var resumed := [0]
	menu.resume_requested.connect(func() -> void: resumed[0] += 1)
	var before: bool = not menu.is_open()
	menu.open()
	var opened: bool = menu.is_open()
	menu.close()
	var closed: bool = not menu.is_open() and resumed[0] == 1
	menu.free()
	return before and opened and closed

func test_save_button_emits_save_requested_and_shows_saved() -> bool:
	var menu := _make_menu()
	var saved := [0]
	menu.save_requested.connect(func() -> void: saved[0] += 1)
	menu.open()
	(menu.get_node("Panel/MainBox/SaveButton") as Button).pressed.emit()
	var shown: bool = (menu.get_node("Panel/MainBox/SavedLabel") as Label).visible
	menu._process(1.5)
	var hidden: bool = not (menu.get_node("Panel/MainBox/SavedLabel") as Label).visible
	menu.free()
	return saved[0] == 1 and shown and hidden

func test_sfx_volume_and_slider_integration() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	var existing := tree.root.get_node_or_null("Sfx")
	var sfx: Node = existing if existing else SFX_SCRIPT.new()
	var prev_path: String = sfx.settings_path
	var prev_bgm: float = sfx.get_bgm_volume()
	var prev_sfx: float = sfx.get_sfx_volume()
	sfx.settings_path = TEST_SETTINGS_PATH
	if existing == null:
		sfx.name = "Sfx"
		tree.root.add_child(sfx)
	sfx.set_bgm_volume(1.0)
	var full_db_ok: bool = is_equal_approx(sfx._bgm.volume_db, -8.0)
	sfx.set_bgm_volume(0.5)
	var bgm_ok: bool = is_equal_approx(sfx.get_bgm_volume(), 0.5)
	sfx.set_sfx_volume(0.25)
	var sfx_ok: bool = is_equal_approx(sfx.get_sfx_volume(), 0.25)
	sfx.set_bgm_volume(0.0)
	var mute_ok: bool = is_equal_approx(sfx._bgm.volume_db, -80.0)
	var menu := _make_menu()
	tree.root.add_child(menu)
	(menu.get_node("Panel/SettingsBox/BgmSlider") as HSlider).value = 0.75
	var slider_bgm_ok: bool = is_equal_approx(sfx.get_bgm_volume(), 0.75)
	(menu.get_node("Panel/SettingsBox/SfxSlider") as HSlider).value = 0.4
	var slider_sfx_ok: bool = is_equal_approx(sfx.get_sfx_volume(), 0.4)
	sfx.set_bgm_volume(prev_bgm)
	sfx.set_sfx_volume(prev_sfx)
	sfx.settings_path = prev_path
	_cleanup(menu)
	if existing == null:
		_cleanup(sfx)
	if FileAccess.file_exists(TEST_SETTINGS_PATH):
		DirAccess.remove_absolute(TEST_SETTINGS_PATH)
	return full_db_ok and bgm_ok and sfx_ok and mute_ok and slider_bgm_ok and slider_sfx_ok

func test_backdrop_mouse_filter_stop_and_layer() -> bool:
	var menu := _make_menu()
	var backdrop := menu.get_node("Backdrop") as ColorRect
	var ok: bool = (
		backdrop.mouse_filter == Control.MOUSE_FILTER_STOP
		and menu.layer == 20
		and menu.process_mode == Node.PROCESS_MODE_ALWAYS
	)
	menu.free()
	return ok

func test_escape_returns_from_settings_then_closes() -> bool:
	var menu := _make_menu()
	var resumed := [0]
	menu.resume_requested.connect(func() -> void: resumed[0] += 1)
	menu.open()
	(menu.get_node("Panel/MainBox/SettingsButton") as Button).pressed.emit()
	var in_settings: bool = (menu.get_node("Panel/SettingsBox") as Control).visible
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	menu._unhandled_input(esc)
	var back_to_main: bool = (menu.get_node("Panel/MainBox") as Control).visible and menu.is_open() and resumed[0] == 0
	menu._unhandled_input(esc)
	var closed: bool = not menu.is_open() and resumed[0] == 1
	menu.free()
	return in_settings and back_to_main and closed
