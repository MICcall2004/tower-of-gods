extends RefCounted

func test_prologue_not_empty() -> bool:
	return not Story.PROLOGUE.is_empty()

func test_journals_floors_one_to_five_unique_and_non_empty() -> bool:
	var story := Story.new()
	var seen: Dictionary = {}
	for floor_index in range(1, 6):
		var text := story.journal(floor_index)
		if text.is_empty() or seen.has(text):
			return false
		seen[text] = true
	return true

func test_journal_floor_five_contains_expected_phrase() -> bool:
	var story := Story.new()
	return story.journal(5).contains("네 말을 들을 걸")

func test_true_ending_contains_expected_phrase() -> bool:
	var story := Story.new()
	for line in story.ending_text("true"):
		if line.contains("같이 집으로 가자"):
			return true
	return false

func test_unknown_ending_is_empty() -> bool:
	var story := Story.new()
	return story.ending_text("x").is_empty()
