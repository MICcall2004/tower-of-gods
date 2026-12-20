extends CanvasLayer

signal dialogue_finished
signal choice_made(index: int)

const COLOR_BLOOD := Color("#9b1d2c")
const COLOR_EMPTY := Color("#3a3742")
const COLOR_GOLD := Color("#e3c15a")
const COLOR_TEXT := Color(0.937, 0.902, 0.812, 1)
const PART_NAMES := {"left_arm": "왼팔", "right_arm": "오른팔", "legs": "다리", "eyes": "눈"}
const SPEAKERS := {"hero": ["나", "hero_base.png"], "pet": ["외신", "pet.png"], "boss": ["주신", "boss.png"], "soul": ["소꿉친구", "soul.png"]}

var _filled_hearts := 0
var _lines: Array = []
var _line_index := 0
var _dialogue_open := false
var _current_speaker := ""
var _pending_options: Array[String] = []
var _choice_open := false
var _toast_timer := 0.0

func _ready() -> void:
	($DialogueBox as Panel).add_theme_stylebox_override("panel", _box_style(12))
	($ToastBox as Panel).add_theme_stylebox_override("panel", _box_style(6))

func _process(delta: float) -> void:
	if _toast_timer <= 0.0: return
	_toast_timer = maxf(0.0, _toast_timer - delta)
	if _toast_timer == 0.0: ($ToastBox as Control).visible = false

func set_hp(hp: int, max_hp: int) -> void:
	var total := maxi(max_hp, 0)
	_filled_hearts = clampi(hp, 0, total)
	var container := $Hearts as HBoxContainer
	for child in container.get_children():
		child.free()
	for i in total:
		var heart := Label.new()
		heart.text = "♥"
		heart.add_theme_color_override("font_color", COLOR_BLOOD if i < _filled_hearts else COLOR_EMPTY)
		container.add_child(heart)

func filled_hearts() -> int:
	return _filled_hearts

func hearts_total() -> int:
	return ($Hearts as HBoxContainer).get_child_count()

func set_floor(n: int) -> void:
	($FloorLabel as Label).text = "%d층" % n

func set_mutations(parts: Array[String]) -> void:
	var names: PackedStringArray = []
	for part in parts:
		names.append(PART_NAMES.get(part, part))
	($MutationsLabel as Label).text = " ".join(names)

func show_dialogue(lines: Array) -> void: show_choice(lines, [])
func current_speaker() -> String: return _current_speaker
func is_choice_open() -> bool: return _choice_open

func show_choice(lines: Array, options: Array[String]) -> void:
	_clear_choices()
	_pending_options = options.duplicate()
	_lines = lines.duplicate()
	_line_index = 0
	if _lines.is_empty():
		_finish_or_choice()
		return
	_dialogue_open = true
	($DialogueBox as Control).visible = true
	_render_line(_lines[0])
	_play_sfx("blip")

func advance_dialogue() -> void:
	if not _dialogue_open or _choice_open: return
	_line_index += 1
	if _line_index >= _lines.size():
		_finish_or_choice()
		return
	_render_line(_lines[_line_index])
	_play_sfx("blip")

func is_dialogue_open() -> bool:
	return _dialogue_open

func show_toast(speaker: String, text: String, seconds: float = 2.5) -> void:
	var shown := _apply_speaker(speaker, $ToastBox/ToastPortrait as TextureRect, $ToastBox/ToastSpeaker as Label)
	($ToastBox/ToastLabel as Label).offset_left = 44.0 if shown else 10.0
	($ToastBox/ToastLabel as Label).text = text
	_toast_timer = maxf(seconds, 0.0)
	($ToastBox as Control).visible = _toast_timer > 0.0

func set_vision(v: float) -> void:
	var vignette := $Vignette as ColorRect
	vignette.visible = v < 1.0
	(vignette.material as ShaderMaterial).set_shader_parameter("radius", 1.5 if v >= 1.0 else clampf(v, 0.0, 1.0))

func show_ending(kind: String, lines: Array) -> void:
	($EndingOverlay as ColorRect).visible = true
	($EndingOverlay/EndingTitle as Label).text = "구원" if kind == "true" else "울부짖음"
	show_dialogue(lines)

func _finish_or_choice() -> void:
	if _pending_options.is_empty():
		_close_dialogue()
		return
	_dialogue_open = true
	_open_choices()

func _apply_speaker(speaker: String, portrait: TextureRect, label: Label) -> bool:
	var info: Array = SPEAKERS.get(speaker, [])
	portrait.visible = not info.is_empty()
	label.visible = not info.is_empty()
	if info.is_empty(): return false
	label.text = info[0]
	portrait.texture = load("res://assets/sprites/" + info[1])
	return true

func _render_line(entry: Variant) -> void:
	_current_speaker = str(entry.get("speaker", "")) if entry is Dictionary else ""
	var shown := _apply_speaker(_current_speaker, $DialogueBox/Portrait as TextureRect, $DialogueBox/SpeakerLabel as Label)
	var body := $DialogueBox/DialogueLabel as Label
	var is_narr := _current_speaker == "narration"
	body.offset_left = 84.0 if shown else 14.0
	body.offset_top = 28.0 if shown else 12.0
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if is_narr else HORIZONTAL_ALIGNMENT_LEFT
	body.add_theme_color_override("font_color", COLOR_GOLD if is_narr else COLOR_TEXT)
	body.text = str(entry.get("text", "")) if entry is Dictionary else str(entry)

func _open_choices() -> void:
	_clear_choices()
	_choice_open = true
	var box := $ChoiceBox as VBoxContainer
	var style := _box_style(8)
	for i in _pending_options.size():
		var btn := Button.new()
		btn.text = "%d. %s" % [i + 1, _pending_options[i]]
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		for s in ["normal", "hover", "pressed"]: btn.add_theme_stylebox_override(s, style)
		btn.add_theme_color_override("font_color", COLOR_TEXT)
		btn.pressed.connect(_choose.bind(i))
		box.add_child(btn)
	box.visible = true

func _choose(index: int) -> void:
	if not _choice_open or index < 0 or index >= _pending_options.size(): return
	_clear_choices()
	_pending_options.clear()
	_close_dialogue(false)
	choice_made.emit(index)

func _clear_choices() -> void:
	_choice_open = false
	var box := $ChoiceBox as Control
	box.visible = false
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()

func _box_style(margin: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(Color("#0b0a0f"), 0.85)
	style.border_color = COLOR_GOLD
	style.set_border_width_all(2)
	style.set_content_margin_all(margin)
	return style

func _close_dialogue(emit_done := true) -> void:
	_dialogue_open = false
	_current_speaker = ""
	($DialogueBox as Control).visible = false
	if emit_done: dialogue_finished.emit()

func _play_sfx(sfx_name: String) -> void:
	if not is_inside_tree():
		return
	var sfx := get_node_or_null("/root/Sfx")
	if sfx:
		sfx.play(sfx_name)

func _unhandled_input(event: InputEvent) -> void:
	var key: bool = event is InputEventKey and event.pressed and not event.echo
	if _choice_open:
		if key:
			var idx: int = (event as InputEventKey).keycode - KEY_1
			if idx >= 0 and idx < _pending_options.size():
				_choose(idx)
				if get_viewport(): get_viewport().set_input_as_handled()
		return
	if not _dialogue_open: return
	if (key and (event as InputEventKey).keycode == KEY_SPACE) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		advance_dialogue()
		if get_viewport(): get_viewport().set_input_as_handled()
