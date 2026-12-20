extends CanvasLayer

signal finished

const DURATION := 3.6
const FADE_IN_END := 0.3
const PAN_DURATION := 1.6
const PAN_END := 1.9
const LABEL_FADE_DURATION := 0.4
const FADE_OUT_START := 3.3
const FADE_OUT_DURATION := 0.3
const FLOOR_BASE_Y := [430.0, 340.0, 250.0, 160.0, 70.0]
const TOWER_SCALE := 2.0
const VIEWPORT_HALF_H := 180.0
const MIN_STAGE_Y := -720.0

var _elapsed := 0.0
var _playing := false
var _from_y := 0.0
var _to_y := 0.0

func play(from_floor: int, to_floor: int, floor_name: String) -> void:
	_from_y = floor_y(from_floor)
	_to_y = floor_y(to_floor)
	_elapsed = 0.0
	_playing = true
	($FloorLabel as Label).text = "%d층 · %s" % [to_floor, floor_name]
	visible = true
	_apply_state()

func skip() -> void:
	if not _playing:
		return
	_finish()

func floor_y(floor_index: int) -> float:
	var idx := clampi(floor_index - 1, 0, FLOOR_BASE_Y.size() - 1)
	return FLOOR_BASE_Y[idx] * TOWER_SCALE

func _process(delta: float) -> void:
	if not _playing:
		return
	_elapsed += delta
	if _elapsed >= DURATION:
		_finish()
		return
	_apply_state()

func _unhandled_input(event: InputEvent) -> void:
	if not _playing:
		return
	if (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		skip()
		if get_viewport():
			get_viewport().set_input_as_handled()

func _apply_state() -> void:
	var pan_t := clampf((_elapsed - FADE_IN_END) / PAN_DURATION, 0.0, 1.0)
	var eased := pan_t * pan_t * (3.0 - 2.0 * pan_t)
	var current_y := lerpf(_from_y, _to_y, eased)
	($Stage as Node2D).position.y = clampf(VIEWPORT_HALF_H - current_y, MIN_STAGE_Y, 0.0)
	($Stage/HeroMarker as Sprite2D).position = Vector2(320.0, current_y)
	var label_alpha := clampf((_elapsed - PAN_END) / LABEL_FADE_DURATION, 0.0, 1.0)
	($FloorLabel as Label).modulate.a = label_alpha
	var fade_alpha := 0.0
	if _elapsed < FADE_IN_END:
		fade_alpha = 1.0 - (_elapsed / FADE_IN_END)
	elif _elapsed > FADE_OUT_START:
		fade_alpha = clampf((_elapsed - FADE_OUT_START) / FADE_OUT_DURATION, 0.0, 1.0)
	($FadeOverlay as ColorRect).color.a = fade_alpha

func _finish() -> void:
	_playing = false
	visible = false
	finished.emit()
