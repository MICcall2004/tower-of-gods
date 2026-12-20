extends RefCounted


func test_floor_intro_floors_one_to_five() -> bool:
	var data := DialogueData.new()
	var seen_second_lines: Dictionary = {}
	for floor_index in range(1, 6):
		var lines := data.floor_intro(floor_index)
		if lines.size() < 3 or lines.size() > 5:
			return false
		if lines[0]["speaker"] != "narration":
			return false
		if not String(lines[0]["text"]).contains(DialogueData.FLOOR_NAMES[floor_index]):
			return false
		var second_text := String(lines[1]["text"])
		if seen_second_lines.has(second_text):
			return false
		seen_second_lines[second_text] = true
	var has_boss_on_floor_five := false
	for line in data.floor_intro(5):
		if line["speaker"] == "boss":
			has_boss_on_floor_five = true
	return has_boss_on_floor_five


func test_all_dialogue_texts_within_40_chars() -> bool:
	var data := DialogueData.new()
	for floor_index in range(1, 6):
		for line in data.floor_intro(floor_index):
			if String(line["text"]).length() > 40:
				return false
		var rng := RandomNumberGenerator.new()
		rng.seed = floor_index * 17
		for _i in range(20):
			var clear_line := data.room_clear_line(floor_index, rng)
			if String(clear_line["text"]).length() > 40:
				return false
	for line in data.boss_intro():
		if String(line["text"]).length() > 40:
			return false
	for part in ["left_arm", "right_arm", "legs", "eyes"]:
		for line in data.death_lines(part):
			if String(line["text"]).length() > 40:
				return false
	for floor_index in range(1, 5):
		var choice := data.floor_choice(floor_index)
		for line in choice["lines"]:
			if String(line["text"]).length() > 40:
				return false
		for option in choice["options"]:
			if String(option["text"]).length() > 40:
				return false
	return true


func test_room_clear_line_seeded_and_valid_speaker() -> bool:
	var data := DialogueData.new()
	for floor_index in range(1, 6):
		var rng_a := RandomNumberGenerator.new()
		var rng_b := RandomNumberGenerator.new()
		rng_a.seed = 42 + floor_index
		rng_b.seed = 42 + floor_index
		var line_a := data.room_clear_line(floor_index, rng_a)
		var line_b := data.room_clear_line(floor_index, rng_b)
		if line_a != line_b:
			return false
		var speaker := String(line_a["speaker"])
		if speaker != "pet" and speaker != "hero":
			return false
	return true


func test_death_lines_for_parts_and_unknown() -> bool:
	var data := DialogueData.new()
	for part in ["left_arm", "right_arm", "legs", "eyes"]:
		var lines := data.death_lines(part)
		if lines.size() != 2:
			return false
		for line in lines:
			if line["speaker"] != "pet":
				return false
	return data.death_lines("x").is_empty()


func test_floor_choice_one_to_four_and_five_empty() -> bool:
	var data := DialogueData.new()
	for floor_index in range(1, 5):
		var choice := data.floor_choice(floor_index)
		if not choice.has("lines") or not choice.has("options"):
			return false
		var lines: Array = choice["lines"]
		if lines.size() < 2 or lines.size() > 3:
			return false
		var options: Array = choice["options"]
		if options.size() != 2:
			return false
		if options[0]["effect"] != "power" or options[1]["effect"] != "mercy":
			return false
	return data.floor_choice(5).is_empty()
