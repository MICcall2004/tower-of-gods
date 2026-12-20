extends Control

const SAVE_PATH := "user://save.json"
const MAIN_SCENE := "res://scenes/main.tscn"
const SCROLL_START_Y := -720.0
const SCROLL_END_Y := 0.0
const SCROLL_DURATION := 20.0
const COLOR_GOLD := Color("#e3c15a")
const COLOR_TEXT := Color(0.937, 0.902, 0.812, 1)

var change_scene := true
var _scroll_elapsed := 0.0

func _ready() -> void:
	($TowerBg as Sprite2D).position.y = SCROLL_START_Y
	var continue_btn := $Menu/ContinueButton as Button
	var new_btn := $Menu/NewGameButton as Button
	var quit_btn := $Menu/QuitButton as Button
	continue_btn.visible = has_save()
	continue_btn.pressed.connect(continue_run)
	new_btn.pressed.connect(start_new)
	quit_btn.pressed.connect(_quit_game)
	_style_buttons([continue_btn, new_btn, quit_btn])
	if is_inside_tree():
		var sfx := get_node_or_null("/root/Sfx")
		if sfx and sfx.has_method("play_bgm"):
			sfx.play_bgm()

func _process(delta: float) -> void:
	if _scroll_elapsed >= SCROLL_DURATION:
		return
	_scroll_elapsed = minf(_scroll_elapsed + delta, SCROLL_DURATION)
	($TowerBg as Sprite2D).position.y = lerpf(SCROLL_START_Y, SCROLL_END_Y, _scroll_elapsed / SCROLL_DURATION)

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func start_new() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	Engine.set_meta("continue_run", false)
	if change_scene and is_inside_tree():
		get_tree().change_scene_to_file(MAIN_SCENE)

func continue_run() -> void:
	Engine.set_meta("continue_run", true)
	if change_scene and is_inside_tree():
		get_tree().change_scene_to_file(MAIN_SCENE)

func _quit_game() -> void:
	if is_inside_tree():
		get_tree().quit()

func _style_buttons(buttons: Array[Button]) -> void:
	var normal := _button_style(Color(0.043, 0.039, 0.059, 0.85))
	var hover := _button_style(Color(0.11, 0.095, 0.145, 0.92))
	for btn in buttons:
		btn.add_theme_stylebox_override("normal", normal)
		btn.add_theme_stylebox_override("hover", hover)
		btn.add_theme_stylebox_override("pressed", hover)
		btn.add_theme_color_override("font_color", COLOR_TEXT)
		btn.add_theme_color_override("font_hover_color", COLOR_GOLD)
		btn.add_theme_color_override("font_pressed_color", COLOR_GOLD)

func _button_style(bg: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = COLOR_GOLD
	style.set_border_width_all(2)
	style.set_content_margin_all(8)
	return style
