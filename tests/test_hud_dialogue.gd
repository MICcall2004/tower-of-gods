extends RefCounted

const HUD_SCENE := preload("res://scenes/hud.tscn")


func _make_hud() -> CanvasLayer:
	return HUD_SCENE.instantiate() as CanvasLayer


func test_dict_line_shows_speaker_and_portrait() -> bool:
	var hud := _make_hud()
	hud.show_dialogue([
		{"speaker": "pet", "text": "일어나."},
		{"speaker": "narration", "text": "탑이 울린다."},
	])
	var portrait := hud.get_node("DialogueBox/Portrait") as TextureRect
	var speaker_label := hud.get_node("DialogueBox/SpeakerLabel") as Label
	var body := hud.get_node("DialogueBox/DialogueLabel") as Label
	var pet_ok: bool = (
		hud.current_speaker() == "pet"
		and portrait.visible
		and portrait.texture != null
		and speaker_label.visible
		and speaker_label.text == "외신"
		and body.text == "일어나."
	)
	hud.advance_dialogue()
	var narr_ok: bool = (
		hud.current_speaker() == "narration"
		and not portrait.visible
		and not speaker_label.visible
		and body.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER
	)
	hud.free()
	return pet_ok and narr_ok


func test_string_line_has_empty_speaker() -> bool:
	var hud := _make_hud()
	hud.show_dialogue(["지문 한 줄"])
	var portrait := hud.get_node("DialogueBox/Portrait") as TextureRect
	var speaker_label := hud.get_node("DialogueBox/SpeakerLabel") as Label
	var ok: bool = (
		hud.current_speaker() == ""
		and not portrait.visible
		and not speaker_label.visible
		and (hud.get_node("DialogueBox/DialogueLabel") as Label).text == "지문 한 줄"
	)
	hud.free()
	return ok


func test_show_choice_opens_after_lines_and_emits_choice_only() -> bool:
	var hud := _make_hud()
	var chosen: Array[int] = []
	var finished := [0]
	hud.choice_made.connect(func(index: int) -> void: chosen.append(index))
	hud.dialogue_finished.connect(func() -> void: finished[0] += 1)
	var options: Array[String] = ["받아들인다", "거부한다"]
	hud.show_choice([{"speaker": "boss", "text": "선택하라."}], options)
	var before_open: bool = not hud.is_choice_open()
	hud.advance_dialogue()
	var opened: bool = hud.is_choice_open()
	hud.advance_dialogue()
	var still_open: bool = hud.is_choice_open()
	var choice_box := hud.get_node("ChoiceBox") as VBoxContainer
	var btns_stop := choice_box.get_child_count() == 2
	for child in choice_box.get_children():
		if not (child is Button) or (child as Control).mouse_filter != Control.MOUSE_FILTER_STOP:
			btns_stop = false
	hud._choose(1)
	var ok: bool = (
		before_open
		and opened
		and still_open
		and btns_stop
		and not hud.is_choice_open()
		and not hud.is_dialogue_open()
		and chosen.size() == 1
		and chosen[0] == 1
		and finished[0] == 0
	)
	hud.free()
	return ok


func test_toast_hides_after_process_delta() -> bool:
	var hud := _make_hud()
	var toast := hud.get_node("ToastBox") as Control
	var portrait := hud.get_node("ToastBox/ToastPortrait") as TextureRect
	var speaker_label := hud.get_node("ToastBox/ToastSpeaker") as Label
	hud.show_toast("soul", "조심해!", 2.5)
	var shown: bool = toast.visible and portrait.visible and speaker_label.text == "소꿉친구"
	hud._process(1.0)
	var still_shown: bool = toast.visible
	hud._process(2.0)
	var hidden: bool = not toast.visible
	hud.free()
	return shown and still_shown and hidden


func test_new_controls_ignore_mouse_except_choice_buttons() -> bool:
	var hud := _make_hud()
	var paths := [
		"DialogueBox/Portrait",
		"DialogueBox/SpeakerLabel",
		"ChoiceBox",
		"ToastBox",
		"ToastBox/ToastPortrait",
		"ToastBox/ToastSpeaker",
		"ToastBox/ToastLabel",
	]
	var all_ignore := true
	for path in paths:
		var ctrl := hud.get_node(path) as Control
		if ctrl.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			all_ignore = false
	var options: Array[String] = ["첫째", "둘째"]
	hud.show_choice([], options)
	var choice_box := hud.get_node("ChoiceBox") as Control
	var buttons_stop := choice_box.get_child_count() == 2
	for child in choice_box.get_children():
		if (child as Control).mouse_filter != Control.MOUSE_FILTER_STOP:
			buttons_stop = false
	hud.free()
	return all_ignore and buttons_stop


func test_choice_button_pressed_emits_choice_once() -> bool:
	var hud := _make_hud()
	var chosen: Array[int] = []
	hud.choice_made.connect(func(index: int) -> void: chosen.append(index))
	var options: Array[String] = ["받아들인다", "거부한다"]
	hud.show_choice([], options)
	var choice_box := hud.get_node("ChoiceBox") as VBoxContainer
	var btn := choice_box.get_child(0) as Button
	btn.pressed.emit()
	var ok: bool = (
		chosen.size() == 1
		and chosen[0] == 0
		and not hud.is_choice_open()
		and not hud.is_dialogue_open()
		and choice_box.get_child_count() == 0
	)
	hud.free()
	return ok
