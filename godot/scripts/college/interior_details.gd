extends RefCounted

const DARK_WOOD := Color("#574537")
const WallArt := preload("res://scripts/college/wall_art.gd")
const HANDRAIL_POSTS := [0.08, 0.47, 0.88]


static func build(map) -> void:
	# Room numbers face the upper corridor and sit beside the door casing.
	_plaque(map, "201", Vector3(-24.65, 4.78, -5.16), PI / 2.0)
	_plaque(map, "202", Vector3(-21.95, 4.78, -4.98), -PI / 2.0)
	_plaque(map, "203", Vector3(-21.95, 4.78, 3.42), -PI / 2.0)
	_plaque(map, "204", Vector3(-24.65, 4.78, 9.91), PI / 2.0)
	_plaque(map, "205", Vector3(-21.95, 4.78, 10.82), -PI / 2.0)
	_plaque(map, "RECORDS", Vector3(3.955, 4.89, -23.02), -PI / 2.0, 0.78)
	_plaque(map, "FACULTY", Vector3(5.26, 4.89, -16.26), -PI / 2.0, 0.68)
	_plaque(map, "PRINT ROOM", Vector3(5.865, 1.63, -28.20), -PI / 2.0, 0.86)
	_plaque(map, "BOX OFFICE", Vector3(15, 1.62, 4.14), 0.0, 0.89)
	_registrar_noticeboard(map)
	WallArt.build(map)


static func _registrar_noticeboard(map) -> void:
	var board := Node3D.new()
	board.name = "Registrar wall noticeboard"
	board.position = Vector3(-11.845, 1.64, -18.65)
	board.rotation.y = PI / 2.0
	map.add_child(board)
	map._mesh_box("Oak noticeboard frame", Vector3(0, 0, 0.024), Vector3(1.42, 0.91, 0.048), DARK_WOOD, board, &"oak")
	map._mesh_box("Pinned cork face", Vector3(0, 0, 0.048), Vector3(1.33, 0.82, 0.008), Color("#a18056"), board, &"oak")
	for notice in [
		[Vector2(-0.43, -0.04), Vector2(0.27, 0.33), Color("#e0d3ac")],
		[Vector2(-0.09, -0.12), Vector2(0.24, 0.29), Color("#c7c69f")],
		[Vector2(0.29, -0.055), Vector2(0.31, 0.32), Color("#ddd1af")],
		[Vector2(0.46, 0.12), Vector2(0.18, 0.12), Color("#c39a76")],
	]:
		var center: Vector2 = notice[0]
		var size: Vector2 = notice[1]
		map._mesh_box("Paper notice", Vector3(center.x, center.y, 0.055), Vector3(size.x, size.y, 0.004), notice[2], board, &"plaster")
		for row in range(3):
			var line := Vector3(center.x, center.y + size.y * (0.24 - row * 0.19), 0.058)
			map._mesh_box("Printed detail", line, Vector3(size.x * (0.70 - row * 0.12), 0.006, 0.003),
				Color("#736a53"), board, &"plaster")
		var pin := Vector3(center.x, center.y + size.y * 0.5 - 0.014, 0.060)
		map._mesh_box("Brass drawing pin", pin, Vector3(0.014, 0.013, 0.008), Color("#755442"), board, &"painted_metal")
	map.sign_text("REGISTRATION NOTICES", board.position + Vector3(0.063, 0.28, 0), PI / 2.0, 0.0018, false, &"cream")


static func stair_handrails(map, label: String, lower: Vector3, upper: Vector3, width: float) -> void:
	var along := lower.direction_to(upper)
	var across := Vector3.UP.cross(along).normalized()
	var slope := upper - lower
	var material: StandardMaterial3D = map.finish_material(&"painted_metal", Color("#584d3d"))
	var rail_mesh := CylinderMesh.new()
	rail_mesh.top_radius = 0.024
	rail_mesh.bottom_radius = rail_mesh.top_radius
	rail_mesh.height = slope.length()
	rail_mesh.radial_segments = 10
	rail_mesh.rings = 0
	for side: float in [-1.0, 1.0]:
		var rail := MeshInstance3D.new()
		rail.name = label + " sloping handrail"
		rail.mesh = rail_mesh
		rail.material_override = material
		var edge := across * side * (width * 0.5 + 0.018)
		rail.position = lower + slope * 0.5 + edge + Vector3.UP * 0.93
		rail.quaternion = Quaternion(Vector3.UP, along)
		map.add_child(rail, true)
		for fraction: float in HANDRAIL_POSTS:
			var height := lower + slope * fraction + edge
			map.box(label + " handrail post", height + Vector3.UP * 0.43, Vector3(0.047, 0.89, 0.047),
				Color("#514b41"), false, &"painted_metal")


static func _plaque(map, title: String, center: Vector3, facing: float, width := 0.22) -> void:
	var normal := Vector3.BACK.rotated(Vector3.UP, facing)
	var board: Vector3 = Vector3(0.035, 0.15, width) if absf(normal.x) > 0.5 else Vector3(width, 0.15, 0.035)
	map.box(title + " plate", center, board, DARK_WOOD, false, &"oak")
	map.sign_text(title, center + normal * 0.022, facing, 0.0024, false, &"engraved")
