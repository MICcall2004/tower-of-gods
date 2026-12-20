extends CanvasLayer

signal dialogue_finished

const COLOR_BLOOD := Color("#9b1d2c")
const COLOR_EMPTY := Color("#3a3742")
const PART_NAMES := {"left_arm": "왼팔", "right_arm": "오른팔", "legs": "다리", "eyes": "눈"}

var _filled_hearts := 0
var _lines: Array[String] = []
var _line_index := 0
var _dialogue_open := false

func _ready() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(Color("#0b0a0f"), 0.85)
	style.border_color = Color("#e3c15a")
	style.set_border_width_all(2)
	style.set_content_margin_all(12)
	($DialogueBox as PanelContainer).add_theme_stylebox_override("panel", style)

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

func show_dialogue(lines: Array[String]) -> void:
	_lines = lines.duplicate()
	_line_index = 0
	if _lines.is_empty():
		_close_dialogue()
		return
	_dialogue_open = true
	($DialogueBox as Control).visible = true
	($DialogueBox/DialogueLabel as Label).text = _lines[0]
	_play_sfx("blip")

func advance_dialogue() -> void:
	if not _dialogue_open:
		return
	_line_index += 1
	if _line_index >= _lines.size():
		_close_dialogue()
		return
	($DialogueBox/DialogueLabel as Label).text = _lines[_line_index]
	_play_sfx("blip")

func is_dialogue_open() -> bool:
	return _dialogue_open

func set_vision(v: float) -> void:
	var vignette := $Vignette as ColorRect
	vignette.visible = v < 1.0
	(vignette.material as ShaderMaterial).set_shader_parameter("radius", 1.5 if v >= 1.0 else clampf(v, 0.0, 1.0))

func show_ending(kind: String, lines: Array[String]) -> void:
	($EndingOverlay as ColorRect).visible = true
	($EndingOverlay/EndingTitle as Label).text = "구원" if kind == "true" else "울부짖음"
	show_dialogue(lines)

func _close_dialogue() -> void:
	_dialogue_open = false
	($DialogueBox as Control).visible = false
	dialogue_finished.emit()

func _play_sfx(sfx_name: String) -> void:
	if not is_inside_tree():
		return
	var sfx := get_node_or_null("/root/Sfx")
	if sfx:
		sfx.play(sfx_name)

func _unhandled_input(event: InputEvent) -> void:
	if not _dialogue_open:
		return
	if (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		advance_dialogue()
		if get_viewport():
			get_viewport().set_input_as_handled()
