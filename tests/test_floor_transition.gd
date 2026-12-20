extends RefCounted

const SCENE := preload("res://scenes/floor_transition.tscn")


func _make() -> CanvasLayer:
	return SCENE.instantiate() as CanvasLayer


func test_play_finishes_and_hides_after_duration() -> bool:
	var cut := _make()
	var count := [0]
	cut.finished.connect(func() -> void: count[0] += 1)
	cut.play(1, 2, "성문의 회랑")
	cut._process(cut.DURATION + 0.1)
	var ok: bool = count[0] == 1 and not cut.visible
	cut.free()
	return ok


func test_skip_emits_finished_once() -> bool:
	var cut := _make()
	var count := [0]
	cut.finished.connect(func() -> void: count[0] += 1)
	cut.play(1, 2, "성문의 회랑")
	cut.skip()
	cut.skip()
	cut._process(cut.DURATION + 0.1)
	var ok: bool = count[0] == 1 and not cut.visible
	cut.free()
	return ok


func test_floor_y_decreases_upward() -> bool:
	var cut := _make()
	var ok: bool = cut.floor_y(1) > cut.floor_y(5) and cut.floor_y(1) == 860.0 and cut.floor_y(5) == 140.0
	cut.free()
	return ok


func test_visible_right_after_play_and_controls_ignore_mouse() -> bool:
	var cut := _make()
	var initially_hidden: bool = not cut.visible
	cut.play(1, 2, "성문의 회랑")
	var visible_after_play: bool = cut.visible
	var label := cut.get_node("FloorLabel") as Label
	var backdrop := cut.get_node("Backdrop") as Control
	var fade := cut.get_node("FadeOverlay") as Control
	var ok: bool = (
		initially_hidden
		and visible_after_play
		and cut.layer == 10
		and cut.process_mode == Node.PROCESS_MODE_ALWAYS
		and label.text == "2층 · 성문의 회랑"
		and label.mouse_filter == Control.MOUSE_FILTER_IGNORE
		and backdrop.mouse_filter == Control.MOUSE_FILTER_IGNORE
		and fade.mouse_filter == Control.MOUSE_FILTER_IGNORE
	)
	cut.free()
	return ok


func test_space_input_skips_cutscene() -> bool:
	var cut := _make()
	var count := [0]
	cut.finished.connect(func() -> void: count[0] += 1)
	cut.play(2, 3, "기도의 탑")
	var ev := InputEventKey.new()
	ev.pressed = true
	ev.keycode = KEY_SPACE
	cut._unhandled_input(ev)
	var ok: bool = count[0] == 1 and not cut.visible
	cut.free()
	return ok
