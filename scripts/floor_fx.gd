extends Node2D

var _floor := 1
var _time := 0.0
var _rng := RandomNumberGenerator.new()
var _items: Array = []
var _stains: Array[Dictionary] = []
var _pulse_wait := 5.0
var _pulse_t := 0.0

func setup(floor_index: int) -> void:
	for child in get_children():
		remove_child(child)
		child.free()
	_items.clear()
	_stains.clear()
	_time = 0.0
	_pulse_t = 0.0
	_rng.randomize()
	_floor = floor_index if floor_index >= 1 and floor_index <= 5 else 1
	match _floor:
		1:
			for i in range(3):
				_items.append(_add_rect(self, "FogBand%d" % i, Vector2(-60.0, 175.0 + i * 52.0), Vector2(760.0, 44.0), Color(0.76, 0.79, 0.85, 0.09), 50))
			_add_particles("DustParticles", Vector2(320.0, 180.0), Vector2(320.0, 180.0), 4.5, Color(0.86, 0.89, 0.94, 0.32), Vector2(0.0, 1.0), Vector2(0.0, 4.0), Vector2(5.0, 12.0), Vector2(3.5, 6.0))
		2:
			for i in range(6):
				var candle := _add_layer("Candle%d" % i, 50)
				candle.position = Vector2(42.0 if i < 3 else 598.0, 90.0 + (i % 3) * 90.0)
				_add_circle(candle, "Glow", 22.0, Color(1.0, 0.56, 0.16, 0.24))
				_add_poly(candle, "Flame", PackedVector2Array([Vector2(0.0, -7.0), Vector2(3.5, 0.0), Vector2(0.0, 3.0), Vector2(-3.5, 0.0)]), Color(1.0, 0.85, 0.35, 0.95), 0)
				_items.append(candle)
			_add_particles("EmberParticles", Vector2(320.0, 310.0), Vector2(280.0, 40.0), 1.1, Color(1.0, 0.54, 0.14, 0.85), Vector2(0.0, -1.0), Vector2(0.0, -24.0), Vector2(18.0, 38.0), Vector2(1.5, 3.0))
		3:
			_add_particles("BloodDropParticles", Vector2(320.0, 18.0), Vector2(280.0, 10.0), 1.8, Color(0.84, 0.08, 0.12, 0.9), Vector2(0.0, 1.0), Vector2(0.0, 190.0), Vector2(10.0, 35.0), Vector2(2.0, 3.5))
			var stains := _add_layer("BloodStains", -1)
			for i in range(6):
				var stain := _add_circle(stains, "Stain%d" % i, _rng.randf_range(5.0, 9.0), Color(0.58, 0.04, 0.08, 0.0))
				stain.position = Vector2(_rng.randf_range(64.0, 576.0), _rng.randf_range(64.0, 296.0))
				_stains.append({"node": stain, "age": i * 0.5, "life": 3.0})
			var vignette := _add_layer("BloodVignette", 50)
			for spec in [["Top", Vector2.ZERO, Vector2(640.0, 26.0)], ["Bottom", Vector2(0.0, 334.0), Vector2(640.0, 26.0)], ["Left", Vector2(0.0, 26.0), Vector2(26.0, 308.0)], ["Right", Vector2(614.0, 26.0), Vector2(26.0, 308.0)]]:
				_items.append(_add_rect(vignette, spec[0], spec[1], spec[2], Color(0.75, 0.04, 0.08, 0.08), 0))
		4:
			var lumps := _add_layer("FleshLumps", -1)
			var spots := [Vector2(36.0, 80.0), Vector2(36.0, 180.0), Vector2(36.0, 280.0), Vector2(604.0, 80.0), Vector2(604.0, 180.0), Vector2(604.0, 280.0), Vector2(200.0, 36.0), Vector2(440.0, 324.0)]
			for i in range(spots.size()):
				var lump := _add_circle(lumps, "Lump%d" % i, 15.0 + (i % 3) * 4.0, Color(0.58, 0.16, 0.36, 0.72))
				lump.position = spots[i]
				_items.append(lump)
			_add_particles("SporeParticles", Vector2(320.0, 180.0), Vector2(290.0, 150.0), 3.6, Color(0.76, 0.42, 0.88, 0.65), Vector2(0.2, -0.8), Vector2(0.0, -4.0), Vector2(6.0, 16.0), Vector2(2.0, 4.0))
			_add_rect(self, "FleshOverlay", Vector2.ZERO, Vector2(640.0, 360.0), Color(0.56, 0.16, 0.44, 0.0), 50)
			_pulse_wait = _rng.randf_range(4.0, 7.0)
		5:
			for i in range(4):
				var x := 70.0 + i * 140.0
				_items.append(_add_poly(self, "LightRay%d" % i, PackedVector2Array([Vector2(x, 0.0), Vector2(x + 48.0, 0.0), Vector2(x + 138.0, 360.0), Vector2(x + 76.0, 360.0)]), Color(1.0, 0.92, 0.54, 0.09), 50))
			_add_particles("GoldSparkles", Vector2(320.0, 180.0), Vector2(300.0, 160.0), 2.4, Color(1.0, 0.92, 0.46, 0.85), Vector2(0.0, -1.0), Vector2(0.0, -6.0), Vector2(8.0, 18.0), Vector2(1.5, 3.5))
			_add_rect(self, "GoldOverlay", Vector2.ZERO, Vector2(640.0, 360.0), Color(1.0, 0.88, 0.45, 0.05), 50)

func _process(delta: float) -> void:
	_time += delta
	match _floor:
		1:
			for i in range(_items.size()):
				(_items[i] as ColorRect).position.x = -60.0 + sin(_time * (0.25 + i * 0.1) + i * 2.1) * 50.0
				(_items[i] as ColorRect).color.a = 0.09 + 0.03 * sin(_time * 0.7 + i * 1.7)
		2:
			for candle in _items:
				(candle.get_node("Flame") as Polygon2D).scale = Vector2(_rng.randf_range(0.85, 1.15), _rng.randf_range(0.8, 1.25))
				(candle.get_node("Glow") as Polygon2D).color.a = _rng.randf_range(0.18, 0.3)
		3:
			var p := fmod(_time, 1.2) / 1.2
			var beat := exp(-pow((p - 0.12) * 14.0, 2.0)) + 0.6 * exp(-pow((p - 0.28) * 14.0, 2.0))
			for rect in _items:
				(rect as ColorRect).color.a = 0.05 + 0.16 * beat
			for entry in _stains:
				entry["age"] += delta
				if entry["age"] >= entry["life"]:
					entry["age"] = 0.0
					entry["life"] = _rng.randf_range(2.0, 4.0)
					(entry["node"] as Polygon2D).position = Vector2(_rng.randf_range(64.0, 576.0), _rng.randf_range(64.0, 296.0))
				(entry["node"] as Polygon2D).color.a = sin(entry["age"] / entry["life"] * PI) * 0.45
		4:
			for i in range(_items.size()):
				var s := 1.0 + 0.18 * sin(_time * 2.2 + i * 0.9)
				(_items[i] as Polygon2D).scale = Vector2(s, s)
			if _pulse_t > 0.0:
				_pulse_t = maxf(0.0, _pulse_t - delta)
				(get_node("FleshOverlay") as ColorRect).color.a = sin(_pulse_t / 0.8 * PI) * 0.12
			else:
				_pulse_wait -= delta
				if _pulse_wait <= 0.0:
					_pulse_t = 0.8
					_pulse_wait = _rng.randf_range(4.0, 7.0)
		5:
			for i in range(_items.size()):
				(_items[i] as Polygon2D).color.a = 0.07 + 0.05 * sin(_time * 1.1 + i * 1.3)

func _add_layer(layer_name: String, z: int) -> Node2D:
	var node := Node2D.new()
	node.name = layer_name
	node.z_index = z
	add_child(node)
	return node

func _add_rect(parent: Node, node_name: String, pos: Vector2, sz: Vector2, col: Color, z: int) -> ColorRect:
	var rect := ColorRect.new()
	rect.name = node_name
	rect.position = pos
	rect.size = sz
	rect.color = col
	rect.z_index = z
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
	return rect

func _add_poly(parent: Node, node_name: String, pts: PackedVector2Array, col: Color, z: int) -> Polygon2D:
	var poly := Polygon2D.new()
	poly.name = node_name
	poly.polygon = pts
	poly.color = col
	poly.z_index = z
	parent.add_child(poly)
	return poly

func _add_circle(parent: Node, node_name: String, radius: float, col: Color) -> Polygon2D:
	var pts := PackedVector2Array()
	for i in range(10):
		pts.append(Vector2(cos(i * TAU / 10.0) * radius, sin(i * TAU / 10.0) * radius))
	return _add_poly(parent, node_name, pts, col, 0)

func _add_particles(node_name: String, pos: Vector2, ext: Vector2, life: float, col: Color, dir: Vector2, grav: Vector2, vel: Vector2, sz: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.name = node_name
	p.position = pos
	p.z_index = 50
	p.amount = 24
	p.lifetime = life
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = ext
	p.color = col
	p.direction = dir
	p.spread = 30.0
	p.gravity = grav
	p.initial_velocity_min = vel.x
	p.initial_velocity_max = vel.y
	p.scale_amount_min = sz.x
	p.scale_amount_max = sz.y
	p.emitting = true
	add_child(p)
