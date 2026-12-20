extends Node2D

const PART_NODES := {
	"right_arm": "RightArm",
	"left_arm": "LeftArm",
	"legs": "Legs",
	"eyes": "Eyes",
}


func set_mutations(parts: Array[String]) -> void:
	for part in PART_NODES:
		var node := get_node_or_null(PART_NODES[part]) as CanvasItem
		if node:
			node.visible = parts.has(part)
	var sword := get_node_or_null("Sword") as CanvasItem
	if sword:
		sword.visible = not parts.has("right_arm")


func set_facing(dir: Vector2) -> void:
	if dir.x < 0.0:
		scale.x = -1.0
	elif dir.x > 0.0:
		scale.x = 1.0
