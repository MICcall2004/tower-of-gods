extends RefCounted


func test_power_twice_increases_corruption_to_two() -> bool:
	var state := RunState.new()
	state.apply_choice("power")
	state.apply_choice("power")
	return state.corruption == 2


func test_deaths_two_plus_corruption_two_is_bad_ending() -> bool:
	var state := RunState.new()
	state.mutation.deaths = 2
	state.apply_choice("power")
	state.apply_choice("power")
	return state.ending() == "bad"


func test_deaths_one_plus_corruption_two_is_true_ending() -> bool:
	var state := RunState.new()
	state.mutation.deaths = 1
	state.apply_choice("power")
	state.apply_choice("power")
	return state.ending() == "true"


func test_mercy_does_not_change_corruption() -> bool:
	var state := RunState.new()
	state.apply_choice("mercy")
	state.apply_choice("mercy")
	return state.corruption == 0
