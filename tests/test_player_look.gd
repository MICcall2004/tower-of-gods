extends RefCounted

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const SLASH_DEFAULT := preload("res://assets/sprites/slash.png")
const SLASH_ABYSS := preload("res://assets/sprites/slash_abyss.png")


func _make_player() -> CharacterBody2D:
	return PLAYER_SCENE.instantiate() as CharacterBody2D


func test_set_mutations_eyes_only() -> bool:
	var player := _make_player()
	var look := player.get_node("Look")
	var parts: Array[String] = ["eyes"]
	look.set_mutations(parts)
	var ok: bool = (
		look.get_node("Eyes").visible
		and not look.get_node("RightArm").visible
		and not look.get_node("LeftArm").visible
		and not look.get_node("Legs").visible
		and look.get_node("Sword").visible
	)
	player.free()
	return ok


func test_set_mutations_right_arm_hides_sword() -> bool:
	var player := _make_player()
	var look := player.get_node("Look")
	var parts: Array[String] = ["right_arm"]
	look.set_mutations(parts)
	var ok: bool = (
		look.get_node("RightArm").visible
		and not look.get_node("Sword").visible
		and not look.get_node("LeftArm").visible
		and not look.get_node("Legs").visible
		and not look.get_node("Eyes").visible
	)
	player.free()
	return ok


func test_set_mutations_empty_resets_all() -> bool:
	var player := _make_player()
	var look := player.get_node("Look")
	var all_parts: Array[String] = ["right_arm", "left_arm", "legs", "eyes"]
	var empty_parts: Array[String] = []
	look.set_mutations(all_parts)
	look.set_mutations(empty_parts)
	var ok: bool = (
		not look.get_node("RightArm").visible
		and not look.get_node("LeftArm").visible
		and not look.get_node("Legs").visible
		and not look.get_node("Eyes").visible
		and look.get_node("Sword").visible
	)
	player.free()
	return ok


func test_set_facing_left_flips_scale_x() -> bool:
	var player := _make_player()
	var look := player.get_node("Look")
	look.set_facing(Vector2.LEFT)
	var left_ok: bool = look.scale.x == -1.0
	look.set_facing(Vector2.RIGHT)
	var right_ok: bool = look.scale.x == 1.0
	player.free()
	return left_ok and right_ok


func test_set_mutations_right_arm_swaps_slash_texture() -> bool:
	var player := _make_player()
	var look := player.get_node("Look")
	var slash := player.get_node("Hitbox/Slash") as Sprite2D
	var right_arm: Array[String] = ["right_arm"]
	var empty_parts: Array[String] = []
	look.set_mutations(right_arm)
	var abyss_ok: bool = slash.texture == SLASH_ABYSS
	look.set_mutations(empty_parts)
	var default_ok: bool = slash.texture == SLASH_DEFAULT
	player.free()
	return abyss_ok and default_ok
