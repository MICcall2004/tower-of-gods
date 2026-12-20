extends Node2D

const PART_NODES := {
	"right_arm": "RightArm",
	"left_arm": "LeftArm",
	"legs": "Legs",
	"eyes": "Eyes",
}
const SLASH_DEFAULT := preload("res://assets/sprites/slash.png")
const SLASH_ABYSS := preload("res://assets/sprites/slash_abyss.png")


func set_mutations(parts: Array[String]) -> void:
	for part in PART_NODES:
		var node := get_node_or_null(PART_NODES[part]) as CanvasItem
		if node:
			node.visible = parts.has(part)
	var has_right_arm := parts.has("right_arm")
	var sword := get_node_or_null("Sword") as CanvasItem
	if sword:
		sword.visible = not has_right_arm
	var parent := get_parent()
	if parent:
		var slash := parent.get_node_or_null("Hitbox/Slash") as Sprite2D
		if slash:
			slash.texture = SLASH_ABYSS if has_right_arm else SLASH_DEFAULT


func set_facing(dir: Vector2) -> void:
	if dir.x < 0.0:
		scale.x = -1.0
	elif dir.x > 0.0:
		scale.x = 1.0


func set_swing(angle: float) -> void:
	var sword := get_node_or_null("Sword") as Node2D
	if sword:
		sword.rotation = angle
	var right_arm := get_node_or_null("RightArm") as Node2D
	if right_arm:
		right_arm.rotation = angle
