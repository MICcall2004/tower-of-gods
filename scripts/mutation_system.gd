class_name MutationSystem
extends RefCounted

const PARTS := ["left_arm", "right_arm", "legs", "eyes"]
const TRUE_ENDING_MAX_DEATHS := 3

var deaths := 0
var mutated: Array[String] = []


func die(rng: RandomNumberGenerator) -> String:
	deaths += 1
	var remaining: Array[String] = []
	for part in PARTS:
		if not mutated.has(part):
			remaining.append(part)
	if remaining.is_empty():
		return ""
	var picked := remaining[rng.randi_range(0, remaining.size() - 1)]
	mutated.append(picked)
	return picked


func stat_modifiers() -> Dictionary:
	var modifiers := {
		"damage": 1.0,
		"speed": 1.0,
		"vision": 1.0,
		"max_hp": 0,
	}
	for part in mutated:
		match part:
			"right_arm":
				modifiers["damage"] += 0.3
				modifiers["speed"] -= 0.1
			"left_arm":
				modifiers["max_hp"] += 30
				modifiers["speed"] -= 0.15
			"legs":
				modifiers["speed"] += 0.3
				modifiers["max_hp"] -= 15
			"eyes":
				modifiers["vision"] -= 0.35
				modifiers["damage"] += 0.25
	return modifiers


func ending() -> String:
	return "true" if deaths <= TRUE_ENDING_MAX_DEATHS else "bad"
