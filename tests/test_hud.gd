extends RefCounted

const HUD_SCENE := preload("res://scenes/hud.tscn")


func _make_hud() -> CanvasLayer:
	return HUD_SCENE.instantiate() as CanvasLayer


func test_dialogue_finishes_after_three_advances() -> bool:
	var hud := _make_hud()
	var finished := [0]
	hud.dialogue_finished.connect(func() -> void: finished[0] += 1)
	var lines: Array[String] = ["첫 줄", "둘째 줄", "셋째 줄"]
	hud.show_dialogue(lines)
	hud.advance_dialogue()
	hud.advance_dialogue()
	hud.advance_dialogue()
	var ok: bool = finished[0] == 1 and not hud.is_dialogue_open()
	hud.free()
	return ok


func test_dialogue_is_open_during_lines() -> bool:
	var hud := _make_hud()
	var lines: Array[String] = ["첫 줄", "둘째 줄"]
	hud.show_dialogue(lines)
	var open_first: bool = hud.is_dialogue_open()
	hud.advance_dialogue()
	var open_second: bool = hud.is_dialogue_open()
	hud.free()
	return open_first and open_second


func test_set_hp_hearts_counts() -> bool:
	var hud := _make_hud()
	hud.set_hp(3, 5)
	var ok: bool = hud.filled_hearts() == 3 and hud.hearts_total() == 5
	hud.free()
	return ok


func test_empty_dialogue_finishes_immediately() -> bool:
	var hud := _make_hud()
	var finished := [0]
	hud.dialogue_finished.connect(func() -> void: finished[0] += 1)
	var empty: Array[String] = []
	hud.show_dialogue(empty)
	var ok: bool = finished[0] == 1 and not hud.is_dialogue_open()
	hud.free()
	return ok


func test_floor_mutations_vision_ending_and_process_mode() -> bool:
	var hud := _make_hud()
	hud.set_floor(3)
	var parts: Array[String] = ["left_arm", "eyes"]
	hud.set_mutations(parts)
	hud.set_vision(1.0)
	var vignette := hud.get_node("Vignette") as ColorRect
	var hidden_at_one: bool = not vignette.visible
	hud.set_vision(0.5)
	var shown_below_one: bool = vignette.visible
	var finished := [0]
	hud.dialogue_finished.connect(func() -> void: finished[0] += 1)
	var ending_lines: Array[String] = ["끝"]
	hud.show_ending("true", ending_lines)
	var ending_title: String = (hud.get_node("EndingOverlay/EndingTitle") as Label).text
	hud.advance_dialogue()
	var ok: bool = (
		(hud.get_node("FloorLabel") as Label).text == "3층"
		and (hud.get_node("MutationsLabel") as Label).text == "왼팔 눈"
		and hidden_at_one
		and shown_below_one
		and ending_title == "구원"
		and finished[0] == 1
		and hud.process_mode == Node.PROCESS_MODE_ALWAYS
	)
	hud.free()
	return ok


func test_overlays_ignore_mouse_input() -> bool:
	var hud := _make_hud()
	var ending := hud.get_node("EndingOverlay") as Control
	var ending_title := hud.get_node("EndingOverlay/EndingTitle") as Control
	var dialogue := hud.get_node("DialogueBox") as Control
	var dialogue_label := hud.get_node("DialogueBox/DialogueLabel") as Control
	var ok: bool = (
		ending.mouse_filter == Control.MOUSE_FILTER_IGNORE
		and ending_title.mouse_filter == Control.MOUSE_FILTER_IGNORE
		and dialogue.mouse_filter == Control.MOUSE_FILTER_IGNORE
		and dialogue_label.mouse_filter == Control.MOUSE_FILTER_IGNORE
	)
	hud.free()
	return ok
