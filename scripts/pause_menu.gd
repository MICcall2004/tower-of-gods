extends CanvasLayer
signal resume_requested
signal save_requested
signal title_requested
var _saved_timer := 0.0
func _ready() -> void:
	($Panel as PanelContainer).add_theme_stylebox_override("panel", _box_style(12, 0.92))
	var style := _box_style(4, 0.85)
	for c in $Panel/MainBox.get_children() + $Panel/SettingsBox.get_children():
		if c is Button:
			for s in ["normal", "hover", "pressed"]: c.add_theme_stylebox_override(s, style)
			c.add_theme_color_override("font_color", Color("#efe6cf"))
		elif c is Label and c.name != "SavedLabel":
			c.add_theme_color_override("font_color", Color("#efe6cf"))
func _process(delta: float) -> void:
	if _saved_timer <= 0.0: return
	_saved_timer = maxf(0.0, _saved_timer - delta)
	if _saved_timer == 0.0: ($Panel/MainBox/SavedLabel as Control).visible = false
func open() -> void:
	visible = true
	_set_settings(false)
	if is_inside_tree(): get_tree().paused = true
func close() -> void:
	if not visible: return
	_hide()
	resume_requested.emit()
func is_open() -> bool: return visible
func show_saved() -> void:
	_saved_timer = 1.5
	($Panel/MainBox/SavedLabel as Control).visible = true
func _unhandled_input(event: InputEvent) -> void:
	if not visible: return
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		if ($Panel/SettingsBox as Control).visible: _set_settings(false)
		else: close()
		if get_viewport(): get_viewport().set_input_as_handled()
func _hide() -> void:
	visible = false
	if is_inside_tree(): get_tree().paused = false
func _set_settings(show: bool) -> void:
	if show and is_inside_tree() and has_node("/root/Sfx"):
		var sfx := get_node("/root/Sfx")
		($Panel/SettingsBox/BgmSlider as HSlider).set_value_no_signal(sfx.get_bgm_volume())
		($Panel/SettingsBox/SfxSlider as HSlider).set_value_no_signal(sfx.get_sfx_volume())
	($Panel/MainBox as Control).visible = not show
	($Panel/SettingsBox as Control).visible = show
func _on_save_pressed() -> void:
	show_saved()
	save_requested.emit()
func _on_title_pressed() -> void:
	_hide()
	title_requested.emit()
func _on_quit_pressed() -> void:
	if is_inside_tree(): get_tree().quit()
func _on_bgm_changed(v: float) -> void:
	if is_inside_tree() and has_node("/root/Sfx"): get_node("/root/Sfx").set_bgm_volume(v)
func _on_sfx_changed(v: float) -> void:
	if is_inside_tree() and has_node("/root/Sfx"): get_node("/root/Sfx").set_sfx_volume(v)
func _box_style(margin: int, alpha: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(Color("#0b0a0f"), alpha)
	style.border_color = Color("#e3c15a")
	style.set_border_width_all(2)
	style.set_content_margin_all(margin)
	return style
