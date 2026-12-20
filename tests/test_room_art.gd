extends RefCounted

const ROOM_SCENE := preload("res://scenes/room.tscn")
const HUD_SCENE := preload("res://scenes/hud.tscn")


func _collect_controls(node: Node, out: Array[Control]) -> void:
	for child in node.get_children():
		if child is Control:
			out.append(child as Control)
		_collect_controls(child, out)


func test_room_controls_ignore_mouse() -> bool:
	var room := ROOM_SCENE.instantiate()
	var player := Node2D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	room.setup({"type": "combat", "enemies": 1}, player, rng)
	var controls: Array[Control] = []
	_collect_controls(room, controls)
	var ok := controls.size() > 0
	for ctrl in controls:
		if ctrl.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			ok = false
	room.free()
	player.free()
	return ok


func test_door_sprite_modulate_changes_on_open() -> bool:
	var room := ROOM_SCENE.instantiate()
	var player := Node2D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	room.setup({"type": "combat", "enemies": 1}, player, rng)
	var visual := room.get_node_or_null("Door/Visual") as Sprite2D
	var closed_dark := visual != null and visual.modulate.r < 0.5 and visual.modulate.g < 0.5 and visual.modulate.b < 0.5
	room.open_door()
	var opened_bright := visual != null and visual.modulate == Color.WHITE
	room.free()
	player.free()
	return closed_dark and opened_bright


func test_journal_altar_has_sprite2d() -> bool:
	var room := ROOM_SCENE.instantiate()
	var player := Node2D.new()
	var rng := RandomNumberGenerator.new()
	room.setup({"type": "journal", "enemies": 0}, player, rng)
	var altar := room.get_node_or_null("Altar")
	var has_sprite := false
	if altar != null:
		for child in altar.get_children():
			if child is Sprite2D:
				has_sprite = true
	room.free()
	player.free()
	return has_sprite


func test_hud_show_dialogue_outside_tree() -> bool:
	var hud := HUD_SCENE.instantiate() as CanvasLayer
	var lines: Array[String] = ["첫 줄", "둘째 줄"]
	hud.show_dialogue(lines)
	hud.advance_dialogue()
	var ok: bool = not hud.is_inside_tree() and hud.is_dialogue_open()
	hud.free()
	return ok
