extends RefCounted


func test_initial_state() -> bool:
	var system := MutationSystem.new()
	return system.deaths == 0 and system.mutated.is_empty() and system.ending() == "true"


func test_die_increments_deaths_and_mutates_part() -> bool:
	var system := MutationSystem.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var part := system.die(rng)
	return (
		system.deaths == 1
		and MutationSystem.PARTS.has(part)
		and system.mutated.size() == 1
		and system.mutated[0] == part
	)


func test_die_unique_parts_and_exhaustion() -> bool:
	var system := MutationSystem.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var seen := {}
	for _i in range(4):
		var part := system.die(rng)
		if part == "" or seen.has(part):
			return false
		seen[part] = true
	var fifth := system.die(rng)
	return fifth == "" and system.deaths == 5 and system.mutated.size() == 4


func test_stat_modifiers_right_arm_and_eyes() -> bool:
	var right_arm_system := MutationSystem.new()
	right_arm_system.mutated.append("right_arm")
	var right_arm_mods := right_arm_system.stat_modifiers()

	var eyes_system := MutationSystem.new()
	eyes_system.mutated.append("eyes")
	var eyes_mods := eyes_system.stat_modifiers()

	var left_arm_system := MutationSystem.new()
	left_arm_system.mutated.append("left_arm")
	var left_arm_mods := left_arm_system.stat_modifiers()

	return (
		right_arm_mods["damage"] > 1.0
		and eyes_mods["vision"] < 1.0
		and left_arm_mods["max_hp"] == 2
	)


func test_bad_ending_after_max_deaths() -> bool:
	var system := MutationSystem.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	for _i in range(3):
		system.die(rng)
	if system.ending() != "true":
		return false
	system.die(rng)
	return system.deaths == 4 and system.ending() == "bad"
