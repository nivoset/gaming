extends RefCounted

const Details := preload("res://scripts/maplewood/interior_details.gd")
const Domestic := preload("res://scripts/maplewood/domestic_fixtures.gd")
const DRAIN := Color("#484644")
enum Style { BENNETT, VIEWING }


static func _collision(map, title: String, at: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = title
	body.position = at
	body.collision_layer = map.GEOMETRY
	body.collision_mask = 0
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	map.add_child(body, true)


## A series of elliptical sections (x radius, height, z radius) follows
## the outside of the porcelain up over the lip and down into the well.
## Exponents below one round off a rectangular section for the bathtub.
static func _china(map, title: String, at: Vector3, sections: Array[Vector3], tint: Color, exponent := 1.0) -> void:
	const STEPS := 32
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# The rim shades the inside of the bowl even under an unshadowed ceiling lamp.
	var rim := 0.0
	for row in sections.size():
		var section := sections[row]
		rim = maxf(rim, section.y)
		var shade := minf(0.34, (rim - section.y) * 1.35)
		surface.set_color(Color.WHITE.darkened(shade))
		for i in STEPS:
			var angle := TAU * i / STEPS
			var x := cos(angle)
			var z := sin(angle)
			surface.add_vertex(Vector3(section.x * signf(x) * pow(absf(x), exponent), section.y,
				section.z * signf(z) * pow(absf(z), exponent)))
			if row > 0:
				var a := (row - 1) * STEPS + i
				var b := (row - 1) * STEPS + (i + 1) % STEPS
				for index: int in [a, b, b + STEPS, a, b + STEPS, a + STEPS]:
					surface.add_index(index)
	surface.generate_normals()
	var piece := MeshInstance3D.new()
	piece.name = title
	piece.mesh = surface.commit()
	piece.position = at
	var enamel: StandardMaterial3D = map.finish_material(&"painted_metal", tint).duplicate()
	enamel.vertex_color_use_as_albedo = true
	enamel.roughness = 0.39
	piece.material_override = enamel
	map.add_child(piece, true)


static func build(map, title: String, tub: Vector3, basin: Vector3, toilet: Vector3, room: Rect2, style: Style) -> void:
	var inward := signf(basin.z - tub.z)
	var rear_z := room.position.y if inward > 0 else room.end.y
	var bennett := style == Style.BENNETT
	var china := Color("#e8e6d5") if bennett else Color("#f0dfd1")
	var metal := Color("#bba66e") if bennett else Color("#a8aaa3")
	var trim := Color("#45857d") if bennett else Color("#b56855")
	var tile := Color("#8faeaa") if bennett else Color("#b1ab92")
	var floor_at := Vector3(room.get_center().x, tub.y, room.get_center().y)
	map.box(title + " tiled floor", floor_at + Vector3.UP * 0.013,
		Vector3(room.size.x, 0.02, room.size.y), tile, false, &"tile")
	var wall := Vector3(floor_at.x, tub.y, rear_z + inward * 0.035)
	map.box(title + " tiled splashback", wall + Vector3.UP * 0.69,
		Vector3(room.size.x, 1.38, 0.05), tile.lightened(0.48), false, &"tile")
	for y: float in [1.24, 1.38]:
		map.box(title + " glazed border", wall + Vector3.UP * y,
			Vector3(room.size.x, 0.046, 0.074), trim, false, &"painted_metal")
	_bath(map, tub, rear_z, inward, china, metal, trim)
	_washstand(map, basin, room.end.x, inward, china, metal, trim)
	_toilet(map, toilet, china, metal, trim)
	var roll := Vector3(room.position.x + 0.11, toilet.y + 0.65, toilet.z + inward * 0.48)
	for side: float in [-1, 1]:
		map.box("Paper holder", roll + Vector3(-0.048, 0, 0.085 * side), Vector3(0.14, 0.036, 0.026), metal, false)
	Details.cylinder(map, "Tissue roll", roll, 0.065, 0.136, china).rotation.x = PI / 2
	map.box("Loose sheet", roll + Vector3(0.062, -0.077, 0), Vector3(0.007, 0.155, 0.132), china, false)
	var wall_print := Vector3(room.position.x + 0.012, toilet.y + 1.65, toilet.z)
	if bennett:
		Domestic.framed_print(map, "Family river print", wall_print, PI / 2, Vector2(0.74, 0.48),
			preload("res://assets/college/wall_art/river_etching.png"))
	else:
		Domestic.framed_print(map, "Show house botanical print", wall_print, PI / 2, Vector2(0.43, 0.61),
			preload("res://assets/college/wall_art/maple_study.png"))
	Domestic.ceiling_light(map, title + " ceiling fixture", floor_at + Vector3.UP * 3.0, 0.72, 3.4)


static func _bath(map, at: Vector3, rear_z: float, inward: float, china: Color, metal: Color, trim: Color) -> void:
	_collision(map, "Bath footprint", at + Vector3.UP * 0.27, Vector3(1.48, 0.54, 0.65))
	_china(map, "Rolled enamel bath", at, [
		Vector3(0.66, 0.02, 0.27), Vector3(0.71, 0.08, 0.31), Vector3(0.755, 0.44, 0.35),
		Vector3(0.79, 0.47, 0.37), Vector3(0.79, 0.515, 0.37), Vector3(0.76, 0.535, 0.345),
		Vector3(0.70, 0.535, 0.28), Vector3(0.67, 0.50, 0.255), Vector3(0.56, 0.185, 0.20),
		Vector3(0.49, 0.14, 0.17), Vector3(0.001, 0.14, 0.001)], china, 0.49)
	Details.cylinder(map, "Bath drain", at + Vector3(0.39, 0.144, 0), 0.043, 0.009, metal)
	Details.cylinder(map, "Bath plug", at + Vector3(0.39, 0.15, 0), 0.025, 0.007, DRAIN)
	var tap := Vector3(at.x + 0.39, at.y + 0.72, rear_z + inward * 0.074)
	for side: float in [-1, 1]:
		var valve := tap + Vector3(side * 0.14, 0, 0)
		Details.cylinder(map, "Valve collar", valve, 0.055, 0.052, metal).rotation.x = PI / 2
		map.box("Bath tap handle", valve + Vector3(0, 0, inward * 0.057), Vector3(0.116, 0.036, 0.066), china, false)
		map.box("Hot and cold inlay", valve + Vector3(0, 0, inward * 0.092), Vector3(0.026, 0.024, 0.01),
			Color("#ad5746") if side < 0 else Color("#4a7983"), false)
	Details.cylinder(map, "Bath filler", tap + Vector3(0, 0, inward * 0.15), 0.027, 0.36, metal).rotation.x = PI / 2
	Details.cylinder(map, "Turned spout", tap + Vector3(0, -0.026, inward * 0.31), 0.029, 0.082, metal)
	var shelf := tap + Vector3(-0.84, 0.135, inward * 0.075)
	map.box("Bath shelf", shelf, Vector3(0.59, 0.042, 0.21), china, false)
	for i in 2:
		var bottle := shelf + Vector3(i * 0.15 - 0.08, 0.02, 0)
		var height := 0.19 - i * 0.05
		Details.cylinder(map, "Bath salts", bottle + Vector3.UP * height * 0.5, 0.055, height, trim if i == 0 else china)
		Details.cylinder(map, "Tin cap", bottle + Vector3.UP * (height + 0.012), 0.047, 0.025, metal)
		Details.cylinder(map, "Paper label", bottle + Vector3.UP * height * 0.46, 0.056, 0.062, china if i == 0 else trim)
	var mat := at + Vector3(0, 0.035, inward * 0.75)
	map.box("Woven bath mat", mat, Vector3(0.92, 0.024, 0.49), trim, false, &"fabric")
	for offset: float in [-0.38, -0.32, 0.32, 0.38]:
		map.box("Mat stripe", mat + Vector3(offset, 0.014, 0), Vector3(0.024, 0.006, 0.49), china, false, &"fabric")


static func _washstand(map, at: Vector3, wall_x: float, inward: float, china: Color, metal: Color, trim: Color) -> void:
	_collision(map, "Basin footprint", at + Vector3.UP * 0.43, Vector3(0.44, 0.86, 0.44))
	_china(map, "Fluted pedestal basin", at, [
		Vector3(0.16, 0.02, 0.17), Vector3(0.16, 0.07, 0.17), Vector3(0.10, 0.13, 0.11),
		Vector3(0.09, 0.57, 0.1), Vector3(0.12, 0.65, 0.14), Vector3(0.235, 0.72, 0.29),
		Vector3(0.25, 0.82, 0.32), Vector3(0.245, 0.853, 0.315), Vector3(0.2, 0.853, 0.255),
		Vector3(0.18, 0.827, 0.24), Vector3(0.11, 0.735, 0.15), Vector3(0.001, 0.731, 0.001)], china, 0.84)
	Details.cylinder(map, "Basin drain", at + Vector3.UP * 0.735, 0.033, 0.008, DRAIN)
	var depth := wall_x - at.x - 0.185
	map.box("Basin tap deck", at + Vector3(0.185 + depth / 2, 0.812, 0), Vector3(depth, 0.085, 0.57), china, false)
	for side: float in [-1, 1]:
		var tap := at + Vector3(0.225, 0.92, 0.13 * side)
		Details.cylinder(map, "Pillar tap", tap, 0.024, 0.14, metal)
		Details.cylinder(map, "Tap outlet", tap + Vector3(-0.063, 0.012, 0), 0.018, 0.137, metal).rotation.z = PI / 2
		map.box("Porcelain tap grip", tap + Vector3.UP * 0.075, Vector3(0.04, 0.026, 0.095), china, false)
	var cabinet := Vector3(wall_x - 0.07, at.y + 1.55, at.z)
	map.box("Medicine cabinet", cabinet, Vector3(0.14, 0.68, 0.55), china, false, &"painted_metal")
	map.box("Silvered mirror", cabinet + Vector3.LEFT * 0.075, Vector3(0.012, 0.60, 0.48), Color("#98afaf"), false, &"painted_metal")
	var ledge := cabinet + Vector3(-0.038, -0.36, 0)
	map.box("Medicine shelf", ledge, Vector3(0.22, 0.04, 0.63), china, false)
	var cup := ledge + Vector3(-0.045, 0.02, -inward * 0.19)
	Details.cylinder(map, "Toothbrush tumbler", cup + Vector3.UP * 0.06, 0.048, 0.12, trim)
	Details.cylinder(map, "Toothbrush", cup + Vector3.UP * 0.15, 0.01, 0.126, metal)
	map.box("Brush head", cup + Vector3(0.007, 0.205, 0), Vector3(0.026, 0.035, 0.018), china, false)
	map.box("Guest soap", ledge + Vector3(-0.045, 0.04, inward * 0.14), Vector3(0.08, 0.04, 0.13), Color("#eeb788"), false)
	var bar := cabinet + Vector3(-0.045, -0.19, -inward * 0.71)
	for side: float in [-1, 1]:
		map.box("Rail support", bar + Vector3(0.05, 0, side * 0.25), Vector3(0.135, 0.044, 0.04), metal, false)
	Details.cylinder(map, "Towel rail", bar, 0.017, 0.53, metal).rotation.x = PI / 2
	map.box("Cotton hand towel", bar + Vector3(-0.026, -0.225, 0), Vector3(0.065, 0.5, 0.34), trim, false, &"fabric")
	for drop: float in [0.37, 0.416]:
		map.box("Woven towel border", bar + Vector3(-0.062, -drop, 0), Vector3(0.008, 0.015, 0.34), china, false, &"fabric")


static func _toilet(map, at: Vector3, china: Color, metal: Color, trim: Color) -> void:
	_collision(map, "Toilet footprint", at + Vector3(0, 0.23, 0), Vector3(0.63, 0.46, 0.38))
	var pan := at + Vector3.RIGHT * 0.076
	_china(map, "Glazed toilet bowl", pan, [
		Vector3(0.183, 0.02, 0.145), Vector3(0.183, 0.06, 0.145), Vector3(0.122, 0.12, 0.10),
		Vector3(0.152, 0.23, 0.13), Vector3(0.238, 0.32, 0.185), Vector3(0.239, 0.42, 0.19),
		Vector3(0.215, 0.438, 0.175), Vector3(0.173, 0.43, 0.134), Vector3(0.082, 0.245, 0.06),
		Vector3(0.001, 0.24, 0.001)], china)
	Details.cylinder(map, "Pan water", pan + Vector3.UP * 0.266, 0.088, 0.008, trim.lightened(0.42)).scale.z = 0.76
	var seat := Details.torus(map, "Oval toilet seat", pan + Vector3.UP * 0.454, 0.20, 0.143, trim)
	seat.scale = Vector3(1.20, 0.65, 0.94)
	var tank := at + Vector3(-0.226, 0.615, 0)
	map.box("Cistern", tank, Vector3(0.21, 0.42, 0.415), china, false, &"painted_metal")
	map.box("Cistern lid", tank + Vector3.UP * 0.222, Vector3(0.23, 0.045, 0.44), china, false)
	map.box("Flush lever", tank + Vector3(0.119, 0.115, 0.115), Vector3(0.038, 0.035, 0.103), metal, false)
	map.box("Close coupled pipe", tank + Vector3(0.082, -0.29, 0), Vector3(0.16, 0.17, 0.19), china, false)
