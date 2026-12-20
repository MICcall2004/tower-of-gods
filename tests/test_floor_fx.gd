extends RefCounted

const FLOOR_FX_SCENE := preload("res://scenes/floor_fx.tscn")
const ROOM_SCENE := preload("res://scenes/room.tscn")

func _child_names(node: Node) -> Array[String]:
	var names: Array[String] = []
	for child in node.get_children():
		names.append(String(child.name))
	names.sort()
	return names

func _all_controls_ignore_mouse(node: Node) -> bool:
	for child in node.get_children():
		if child is Control and (child as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE:
			return false
		if not _all_controls_ignore_mouse(child):
			return false
	return true

func test_each_floor_has_children_and_distinct_layout() -> bool:
	var seen: Array[String] = []
	for floor_index in range(1, 6):
		var fx := FLOOR_FX_SCENE.instantiate()
		fx.setup(floor_index)
		fx._process(0.1)
		var pos_ok: bool = (fx as Node2D).position == Vector2.ZERO
		var names := _child_names(fx)
		fx.free()
		if names.is_empty() or not pos_ok:
			return false
		var key := ",".join(names)
		if seen.has(key):
			return false
		seen.append(key)
	return seen.size() == 5

func test_out_of_range_matches_floor_one() -> bool:
	var fx1 := FLOOR_FX_SCENE.instantiate()
	var fx9 := FLOOR_FX_SCENE.instantiate()
	fx1.setup(1)
	fx9.setup(9)
	var ok := _child_names(fx1) == _child_names(fx9)
	fx1.free()
	fx9.free()
	return ok

func test_all_control_descendants_ignore_mouse() -> bool:
	for floor_index in range(1, 6):
		var fx := FLOOR_FX_SCENE.instantiate()
		fx.setup(floor_index)
		var ok := _all_controls_ignore_mouse(fx)
		fx.free()
		if not ok:
			return false
	return true

func _all_canvas_items_non_negative_z(node: Node) -> bool:
	for child in node.get_children():
		if child is CanvasItem and (child as CanvasItem).z_index < 0:
			return false
		if not _all_canvas_items_non_negative_z(child):
			return false
	return true

func test_floor_effect_nodes_have_non_negative_z_index() -> bool:
	for floor_index in range(1, 6):
		var fx := FLOOR_FX_SCENE.instantiate()
		fx.setup(floor_index)
		var ok := _all_canvas_items_non_negative_z(fx)
		if floor_index == 3:
			var stains := fx.get_node_or_null("BloodStains") as Node2D
			var vignette := fx.get_node_or_null("BloodVignette") as Node2D
			ok = ok and stains != null and stains.z_index >= 0 and vignette != null and vignette.z_index == 50
		elif floor_index == 4:
			var lumps := fx.get_node_or_null("FleshLumps") as Node2D
			var overlay := fx.get_node_or_null("FleshOverlay") as ColorRect
			ok = ok and lumps != null and lumps.z_index >= 0 and overlay != null and overlay.z_index == 50
		fx.free()
		if not ok:
			return false
	return true

func test_room_apply_theme_twice_keeps_single_floor_fx() -> bool:
	var room := ROOM_SCENE.instantiate()
	var player := Node2D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	room.setup({"type": "combat", "enemies": 1, "floor": 3}, player, rng)
	var theme := FloorTheme.for_floor(3)
	room.apply_theme(theme)
	room.apply_theme(theme)
	var count := 0
	for child in room.get_children():
		if child.name == "FloorFx":
			count += 1
	room.free()
	player.free()
	return count == 1

func test_room_apply_theme_places_floor_fx_after_floor_and_before_enemies() -> bool:
	var room := ROOM_SCENE.instantiate()
	var player := Node2D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	room.setup({"type": "combat", "enemies": 2, "floor": 4}, player, rng)
	room.apply_theme(FloorTheme.for_floor(4))
	var floor_node := room.get_node_or_null("Floor")
	var fx := room.get_node_or_null("FloorFx")
	var ok := floor_node != null and fx != null and fx.get_index() == floor_node.get_index() + 1
	var enemy_count := 0
	for child in room.get_children():
		if child is CharacterBody2D:
			enemy_count += 1
			ok = ok and fx.get_index() < child.get_index()
	room.free()
	player.free()
	return ok and enemy_count == 2
