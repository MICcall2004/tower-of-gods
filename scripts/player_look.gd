extends Node2D

const PART_NODES := {
	"right_arm": "RightArm",
	"left_arm": "LeftArm",
	"legs": "Legs",
	"eyes": "Eyes",
}
const SLASH_DEFAULT := preload("res://assets/sprites/slash.png")
const SLASH_ABYSS := preload("res://assets/sprites/slash_abyss.png")
const SLASH_WIDE_DEFAULT := preload("res://assets/sprites/slash_wide.png")
const SLASH_WIDE_ABYSS := preload("res://assets/sprites/slash_wide_abyss.png")
const SLASH_SPIN_DEFAULT := preload("res://assets/sprites/slash_spin.png")
const SLASH_SPIN_ABYSS := preload("res://assets/sprites/slash_spin_abyss.png")

var slash_wide_texture: Texture2D = SLASH_WIDE_DEFAULT
var slash_spin_texture: Texture2D = SLASH_SPIN_DEFAULT


func set_mutations(parts: Array[String]) -> void:
	for part in PART_NODES:
		var node := get_node_or_null(PART_NODES[part]) as CanvasItem
		if node:
			node.visible = parts.has(part)
	var has_right_arm := parts.has("right_arm")
	var sword := get_node_or_null("Sword") as CanvasItem
	if sword:
		sword.visible = not has_right_arm
	slash_wide_texture = SLASH_WIDE_ABYSS if has_right_arm else SLASH_WIDE_DEFAULT
	slash_spin_texture = SLASH_SPIN_ABYSS if has_right_arm else SLASH_SPIN_DEFAULT
	var parent := get_parent()
	if parent:
		var slash := parent.get_node_or_null("Hitbox/Slash") as Sprite2D
		if slash:
			slash.texture = SLASH_ABYSS if has_right_arm else SLASH_DEFAULT
		var spin_slash := parent.get_node_or_null("SpinSlash") as Sprite2D
		if spin_slash:
			spin_slash.texture = slash_spin_texture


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
