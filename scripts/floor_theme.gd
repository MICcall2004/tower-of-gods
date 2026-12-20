class_name FloorTheme
extends RefCounted

const THEMES := {
	1: {
		"floor_tint": Color(0.72, 0.75, 0.82, 1.0),
		"wall_tint": Color(0.62, 0.66, 0.74, 1.0),
		"ambient": Color(0.84, 0.9, 1.0, 1.0),
		"particle_color": Color(0.76, 0.82, 0.92, 0.65),
		"particle_dir": Vector2(0.0, 1.0),
		"enemy_tint": Color.WHITE,
	},
	2: {
		"floor_tint": Color(0.88, 0.78, 0.66, 1.0),
		"wall_tint": Color(0.8, 0.68, 0.56, 1.0),
		"ambient": Color(1.0, 0.86, 0.7, 1.0),
		"particle_color": Color(1.0, 0.76, 0.32, 0.85),
		"particle_dir": Vector2(0.0, -1.0),
		"enemy_tint": Color(1.0, 0.9, 0.78, 1.0),
	},
	3: {
		"floor_tint": Color(0.86, 0.52, 0.52, 1.0),
		"wall_tint": Color(0.74, 0.42, 0.44, 1.0),
		"ambient": Color(1.0, 0.78, 0.78, 1.0),
		"particle_color": Color(0.86, 0.14, 0.2, 0.85),
		"particle_dir": Vector2(0.0, 1.0),
		"enemy_tint": Color(1.0, 0.72, 0.72, 1.0),
	},
	4: {
		"floor_tint": Color(0.78, 0.54, 0.72, 1.0),
		"wall_tint": Color(0.68, 0.44, 0.64, 1.0),
		"ambient": Color(0.94, 0.78, 0.92, 1.0),
		"particle_color": Color(0.84, 0.58, 0.9, 0.75),
		"particle_dir": Vector2(0.3, -0.7),
		"enemy_tint": Color(0.92, 0.76, 0.96, 1.0),
	},
	5: {
		"floor_tint": Color(1.0, 0.93, 0.72, 1.0),
		"wall_tint": Color(0.96, 0.86, 0.62, 1.0),
		"ambient": Color(1.0, 0.95, 0.76, 1.0),
		"particle_color": Color(1.0, 0.94, 0.58, 0.9),
		"particle_dir": Vector2(0.0, -1.0),
		"enemy_tint": Color(1.0, 0.88, 0.52, 1.0),
	},
}


static func for_floor(floor_index: int) -> Dictionary:
	return THEMES.get(floor_index, THEMES[1]).duplicate()
