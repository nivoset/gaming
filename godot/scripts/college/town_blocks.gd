extends RefCounted

const Vegetation := preload("res://scripts/college/vegetation.gd")
const TownVehicles := preload("res://scripts/college/town_vehicles.gd")

const ROAD := Color("#505554")
const PAVEMENT := Color("#a69d87")
const GRASS := Color("#526448")
const MORTAR := Color("#b3a490")
const WINDOW_PAINT := Color("#d0c2a6")
const WINDOW_GLASS := Color("#37474a")
const SLATE := Color("#4e5350")
const MARKING := Color("#b39a65")


static func build(map) -> void:
	_distant_landscape(map)
	_streets(map)
	# College Road faces a short commercial frontage surrounded by older houses.
	_shop(map, "Campus Books", Vector3(-26.0, 0, 47.8), Vector3(9.0, 6.4, 10.7),
		Color("#88705d"), Color("#4b5d54"))
	_shop(map, "Stationery", Vector3(-15.8, 0, 47.8), Vector3(10.0, 6.4, 10.7),
		Color("#806353"), Color("#716343"))
	_shop(map, "College Lunch", Vector3(-4.5, 0, 47.3), Vector3(9.0, 5.7, 9.75),
		Color("#ac977b"), Color("#794d41"))
	_shop(map, "Dry Goods", Vector3(5.2, 0, 47.3), Vector3(9.6, 5.7, 9.75),
		Color("#916e59"), Color("#465d5d"))
	_house(map, Vector3(19.0, 0, 49.3), PI, Vector3(9.1, 5.3, 8.1), Color("#a39a7e"), Color("#62554b"))
	_house(map, Vector3(33.2, 0, 51.1), PI, Vector3(10.0, 5.9, 8.5), Color("#957d68"), SLATE)
	_house(map, Vector3(-39.3, 0, 51.3), PI, Vector3(8.9, 5.15, 7.6), Color("#a49878"), SLATE)

	# Quieter streets run beside the college, with a service row behind Academic Hall.
	for lot: Array in [
		[Vector3(-58.1, 0, 22.7), PI / 2.0, Vector3(9.0, 5.25, 7.8), Color("#a2957b"), SLATE],
		[Vector3(-57.7, 0, 9.5), PI / 2.0, Vector3(9.3, 5.65, 7.5), Color("#8b7970"), Color("#57534b")],
		[Vector3(-59.1, 0, -5.2), PI / 2.0, Vector3(10.0, 5.9, 8.2), Color("#9a8974"), SLATE],
		[Vector3(-58.1, 0, -20.0), PI / 2.0, Vector3(8.3, 5.1, 7.4), Color("#b0a48b"), Color("#64594d")],
		[Vector3(60.3, 0, 23.3), -PI / 2.0, Vector3(9.6, 5.7, 8.9), Color("#8e705e"), SLATE],
		[Vector3(61.0, 0, 9.1), -PI / 2.0, Vector3(10.7, 5.8, 9.2), Color("#a4937a"), Color("#645448")],
		[Vector3(61.6, 0, -6.0), -PI / 2.0, Vector3(11.5, 5.9, 9.4), Color("#8e7869"), SLATE],
		[Vector3(-5.4, 0, -62.8), 0.0, Vector3(9.5, 5.8, 9.5), Color("#a78f76"), SLATE],
		[Vector3(10.5, 0, -62.0), 0.0, Vector3(9.5, 5.6, 8.7), Color("#a8a087"), Color("#565c50")],
	]:
		_house(map, lot[0], lot[1], lot[2], lot[3], lot[4])
	_service_block(map, Vector3(27.9, 0, -60.1), 0.0, Vector3(15.1, 4.8, 10.0), Color("#8a7e74"))
	_service_block(map, Vector3(62.1, 0, -24.8), -PI / 2.0, Vector3(16.8, 5.1, 11.8), Color("#88857a"))
	_clock_hall(map)
	_verges(map)
	TownVehicles.build(map)


static func _distant_landscape(map) -> void:
	# Keep the built blocks level. The land rolls gently beyond their streets
	# and carries to the far tree line without a rectangular ground edge.
	const CELLS := 48
	const SPACING := 26.0
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in range(CELLS + 1):
		for column in range(CELLS + 1):
			var x := (column - CELLS * 0.5) * SPACING
			var z := (row - CELLS * 0.5) * SPACING
			var distance := Vector2(x, z).length()
			var hill_weight := smoothstep(117.0, 231.0, distance)
			var rolls := 6.2 + sin(x * 0.024 + z * 0.017) * 3.4 + sin(z * 0.029 - x * 0.014) * 2.25
			var green := GRASS.lerp(Color("#687459"), hill_weight * (0.65 + 0.26 * cos(x * 0.037 + z * 0.023)))
			surface.set_color(green)
			surface.add_vertex(Vector3(x, -0.74 + hill_weight * rolls, z))
	for row in range(CELLS):
		for column in range(CELLS):
			var northwest := row * (CELLS + 1) + column
			var southwest := northwest + CELLS + 1
			for index: int in [northwest, northwest + 1, southwest, northwest + 1, southwest + 1, southwest]:
				surface.add_index(index)
	surface.generate_normals()
	var ground := MeshInstance3D.new()
	ground.name = "Distant rolling ground"
	ground.mesh = surface.commit()
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	finish.roughness = 1.0
	finish.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	ground.material_override = finish
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	map.add_child(ground)


static func _streets(map) -> void:
	# Extend the visible ground around the existing campus bounds. These surfaces
	# sit below the college pavement and carry no gameplay collision.
	for strip: Array in [
		[Vector3(-71.0, -0.03, -3.0), Vector3(58.0, 0.036, 79.0)],
		[Vector3(76.0, -0.03, -3.0), Vector3(64.0, 0.036, 79.0)],
		[Vector3(4.0, -0.03, 67.9), Vector3(208.0, 0.036, 62.8)],
		[Vector3(4.0, -0.03, -70.0), Vector3(208.0, 0.036, 55.0)],
	]:
		map.box("Town lots and verges", strip[0], strip[1], GRASS, false)
	for strip: Array in [
		[Vector3(-68.0, 0.012, 33.30), Vector3(53.0, 0.021, 10.1)],
		[Vector3(70.0, 0.012, 33.30), Vector3(53.0, 0.021, 10.1)],
		[Vector3(1.0, 0.012, 37.05), Vector3(85.0, 0.021, 2.60)],
		[Vector3(-47.75, 0.012, -8.15), Vector3(7.1, 0.021, 72.8)],
		[Vector3(49.25, 0.012, -8.15), Vector3(7.1, 0.021, 72.8)],
		[Vector3(1.0, 0.014, -48.2), Vector3(154.0, 0.021, 7.3)],
	]:
		map.box("Town carriageway", strip[0], strip[1], ROAD, false, &"concrete")
	for strip: Array in [
		[Vector3(1.0, 0.017, 39.70), Vector3(193.0, 0.065, 2.70)],
		[Vector3(-53.0, 0.018, -8.65), Vector3(2.4, 0.064, 76.6)],
		[Vector3(54.5, 0.018, -8.65), Vector3(2.4, 0.064, 76.6)],
		[Vector3(1.0, 0.018, -53.45), Vector3(157.5, 0.064, 2.4)],
	]:
		map.box("Town sidewalk and curb", strip[0], strip[1], PAVEMENT, false, &"concrete")
	for x in range(-92, 97, 6):
		if absi(x + 48) > 5 and absi(x - 49) > 5:
			map.box("College Road faded center stripe", Vector3(x, 0.028, 33.35),
				Vector3(2.45, 0.007, 0.11), MARKING, false)


static func _house(map, at: Vector3, yaw: float, size: Vector3, facade: Color, roof: Color) -> void:
	var house := _block(map, "Clapboard and brick house", at, yaw, size, facade, &"brick")
	var face := size.z * 0.5
	var eaves := size.y + 0.31
	_pitched_roof(map, house, eaves, size, roof)
	for side: float in [-1, 1]:
		_window(map, house, Vector3(side * size.x * 0.28, 1.73, face), Vector2(1.1, 1.37), true)
		_window(map, house, Vector3(side * size.x * 0.29, size.y - 1.25, face), Vector2(1.06, 1.35), true)
	_window(map, house, Vector3(0.0, size.y - 1.25, face), Vector2(0.9, 1.26), false)
	_side_wings(map, house, size, true)
	map._mesh_box("Masonry threshold", Vector3(0, 0.13, face + 0.46), Vector3(1.37, 0.26, 0.75), MORTAR, house, &"concrete")
	map._mesh_box("Painted door surround", Vector3(0, 1.28, face + 0.046), Vector3(1.12, 2.05, 0.091), WINDOW_PAINT, house)
	map._mesh_box("Timber entrance", Vector3(0, 1.27, face + 0.099), Vector3(0.90, 1.90, 0.035),
		facade.darkened(0.39), house, &"oak")
	map._mesh_box("Porch hood", Vector3(0, 2.48, face + 0.37), Vector3(1.72, 0.16, 0.95), roof, house)
	map._mesh_box("Walk to the sidewalk", Vector3(0, 0.023, face + 2.10), Vector3(1.20, 0.042, 3.3),
		PAVEMENT, house, &"concrete")


static func _shop(map, name: String, at: Vector3, size: Vector3, facade: Color, trim: Color) -> void:
	var store := _block(map, name, at, PI, size, facade, &"brick")
	var front := size.z * 0.5
	_flat_roof(map, store, size, facade)
	for x: float in [-0.29, 0.0, 0.29]:
		_window(map, store, Vector3(x * size.x, size.y - 1.42, front), Vector2(1.17, 1.4), false)
	_side_wings(map, store, size, false)
	for side: float in [-1, 1]:
		map._mesh_box("Painted storefront frame", Vector3(side * size.x * 0.245, 1.73, front + 0.038),
			Vector3(size.x * 0.41, 2.16, 0.082), trim, store, &"oak")
		for bay: float in [-1, 1]:
			map._mesh_box("Shop display glass", Vector3((side * 0.245 + bay * 0.094) * size.x, 1.79, front + 0.086),
				Vector3(size.x * 0.177, 1.79, 0.026), WINDOW_GLASS, store)
	map._mesh_box("Glazed shop door", Vector3(0, 1.40, front + 0.085), Vector3(0.90, 2.17, 0.105), trim, store, &"oak")
	map._mesh_box("Door glass", Vector3(0, 1.62, front + 0.146), Vector3(0.72, 1.60, 0.023), WINDOW_GLASS, store)
	map._mesh_box("Painted storefront fascia", Vector3(0, 3.14, front + 0.13),
		Vector3(size.x - 0.44, 0.56, 0.28), trim, store, &"painted_metal")
	map._mesh_box("Storefront sill", Vector3(0, 0.30, front + 0.21), Vector3(size.x - 0.65, 0.13, 0.52), MORTAR, store, &"concrete")
	map.sign_text(name.to_upper(), store.to_global(Vector3(0, 3.15, front + 0.288)), PI, 0.010, false, &"painted")
	map._mesh_box("Shop forecourt", Vector3(0, 0.025, front + 1.45), Vector3(size.x, 0.042, 2.95),
		PAVEMENT, store, &"concrete")


static func _service_block(map, at: Vector3, yaw: float, size: Vector3, color: Color) -> void:
	var shed := _block(map, "Town service workshops", at, yaw, size, color, &"brick")
	_flat_roof(map, shed, size, color)
	_side_wings(map, shed, size, false)
	var front := size.z * 0.5
	for x: float in [-0.30, 0.0, 0.30]:
		_window(map, shed, Vector3(x * size.x, 3.75, front), Vector2(2.04, 0.62), false)
		map._mesh_box("Workshop overhead door", Vector3(x * size.x, 1.60, front + 0.055),
			Vector3(2.67, 2.71, 0.105), Color("#666f68"), shed, &"painted_metal")
		for row in range(4):
			map._mesh_box("Door horizontal rib", Vector3(x * size.x, 0.71 + 0.54 * row, front + 0.116),
				Vector3(2.60, 0.041, 0.035), Color("#839087"), shed, &"painted_metal")
	map._mesh_box("Workshop paved apron", Vector3(0, 0.024, front + 3.20), Vector3(size.x, 0.044, 6.4),
		ROAD, shed, &"concrete")


static func _clock_hall(map) -> void:
	var size := Vector3(16.4, 6.4, 11.0)
	var hall := _block(map, "Town assembly hall", Vector3(-27.4, 0, -63.8), 0.0, size, Color("#8a7262"), &"brick")
	_pitched_roof(map, hall, size.y + 0.31, size, Color("#5d5b51"))
	_side_wings(map, hall, size, false)
	for side: float in [-1, 1]:
		for floor: float in [1.94, 4.72]:
			_window(map, hall, Vector3(side * 4.9, floor, size.z * 0.5), Vector2(1.5, 1.75), false)
		for x: float in [2.75, 6.65]:
			_window(map, hall, Vector3(side * x, 4.72, size.z * 0.5), Vector2(0.94, 1.5), false)
	map._mesh_box("Clock hall entrance", Vector3(0.0, 1.67, size.z * 0.5 + 0.067), Vector3(2.11, 2.63, 0.20),
		Color("#665844"), hall, &"oak")
	var tower_z := size.z * 0.5 - 1.78
	map._mesh_box("Brick clock tower", Vector3(0.0, 8.18, tower_z), Vector3(3.4, 5.17, 3.4),
		Color("#9a8068"), hall, &"brick")
	map._mesh_box("Clock tower stone cap", Vector3(0.0, 10.79, tower_z), Vector3(3.76, 0.25, 3.76),
		MORTAR, hall, &"concrete")
	var roof := Node3D.new()
	roof.position.z = tower_z
	hall.add_child(roof)
	_pitched_roof(map, roof, 10.91, Vector3(3.55, 0, 3.5), SLATE)
	var face := TorusMesh.new()
	face.inner_radius = 0.53
	face.outer_radius = 0.67
	face.rings = 24
	face.ring_segments = 8
	var dial := Vector3(0.0, 9.55, tower_z + 1.708)
	var rim := MeshInstance3D.new()
	rim.name = "Clock face bronze surround"
	rim.mesh = face
	rim.position = dial
	rim.rotation.x = PI * 0.5
	rim.material_override = map.finish_material(&"painted_metal", Color("#b7a486"))
	hall.add_child(rim)
	for hand: Array in [[0.58, 0.44], [-0.60, 0.31]]:
		var center: Vector3 = dial + Vector3(sin(hand[0]), cos(hand[0]), 0.0) * (hand[1] * 0.5) + Vector3.BACK * 0.055
		map._mesh_box("Clock hand", center, Vector3(0.052, hand[1], 0.023), MORTAR, hall)
		hall.get_child(hall.get_child_count() - 1).rotation.z = -hand[0]


static func _block(map, title: String, at: Vector3, yaw: float, size: Vector3, color: Color, finish: StringName) -> Node3D:
	var shell := Node3D.new()
	shell.name = title
	shell.position = at
	shell.rotation.y = yaw
	map.add_child(shell)
	map._mesh_box("Foundation", Vector3(0.0, 0.15, 0.0), Vector3(size.x + 0.09, 0.31, size.z + 0.09),
		MORTAR.darkened(0.17), shell, &"concrete")
	map._mesh_box("Building walls", Vector3(0.0, 0.31 + size.y * 0.5, 0.0), size, color, shell, finish)
	return shell


static func _window(map, block: Node3D, at: Vector3, size: Vector2, shutters: bool) -> void:
	map._mesh_box("Window surround", at + Vector3.BACK * 0.031, Vector3(size.x + 0.15, size.y + 0.13, 0.074), WINDOW_PAINT, block)
	map._mesh_box("Recessed sash glass", at + Vector3.BACK * 0.074, Vector3(size.x, size.y, 0.027), WINDOW_GLASS, block)
	map._mesh_box("Painted sash meeting rail", at + Vector3.BACK * 0.096, Vector3(size.x, 0.055, 0.029), WINDOW_PAINT, block)
	map._mesh_box("Stone window sill", at + Vector3(0, -size.y * 0.5 - 0.072, 0.088),
		Vector3(size.x + 0.27, 0.092, 0.19), MORTAR, block, &"concrete")
	if shutters:
		for side: float in [-1, 1]:
			map._mesh_box("Board shutter", at + Vector3(side * (size.x * 0.5 + 0.27), 0.0, 0.028),
				Vector3(0.28, size.y + 0.049, 0.055), Color("#646959"), block, &"oak")


static func _side_wings(map, block: Node3D, size: Vector3, shutters: bool) -> void:
	for side: float in [-1, 1]:
		var side_wall := Node3D.new()
		side_wall.position.x = side * size.x * 0.5
		side_wall.rotation.y = side * PI / 2.0
		block.add_child(side_wall)
		for x: float in [-0.28, 0.25]:
			_window(map, side_wall, Vector3(x * size.z, 1.70, 0.0), Vector2(0.92, 1.25), shutters)
			_window(map, side_wall, Vector3(x * size.z, size.y - 1.26, 0.0), Vector2(0.92, 1.24), shutters)


static func _flat_roof(map, block: Node3D, size: Vector3, tint: Color) -> void:
	var y := size.y + 0.31
	map._mesh_box("Flat roof coping", Vector3(0.0, y + 0.05, 0.0), Vector3(size.x + 0.20, 0.18, size.z + 0.20),
		MORTAR, block, &"concrete")
	map._mesh_box("Brick front parapet", Vector3(0.0, y + 0.25, size.z * 0.5), Vector3(size.x, 0.36, 0.24),
		tint, block, &"brick")


static func _pitched_roof(map, block: Node3D, y: float, size: Vector3, tile: Color) -> void:
	var run := size.x * 0.5 + 0.29
	var rise := run * 0.44
	var prism := PrismMesh.new()
	prism.size = Vector3(size.x, rise, size.z)
	var gable := MeshInstance3D.new()
	gable.name = "Gabled roof fill"
	gable.mesh = prism
	gable.position.y = y + rise * 0.50
	gable.material_override = map.finish_material(&"brick", tile.lightened(0.19))
	block.add_child(gable)
	for side: float in [-1, 1]:
		map._mesh_box("Pitched roof slate", Vector3(side * run * 0.5, y + rise * 0.50, 0.0),
			Vector3(Vector2(run, rise).length() + 0.035, 0.115, size.z + 0.67), tile, block, &"concrete")
		var slope := block.get_child(block.get_child_count() - 1) as MeshInstance3D
		slope.rotation.z = -side * atan2(rise, run)
	map._mesh_box("Brick chimney", Vector3(size.x * 0.20, y + rise * 0.75, -size.z * 0.18),
		Vector3(0.55, rise * 0.85, 0.59), Color("#866354"), block, &"brick")


static func _verges(map) -> void:
	for row: Vector3 in [
		Vector3(-34.6, 0, 42), Vector3(13.5, 0, 42), Vector3(37.6, 0, 42.2),
		Vector3(-54.8, 0, -31.4), Vector3(-54.6, 0, -12.7), Vector3(-54.8, 0, 15.9),
		Vector3(55.9, 0, -34.1), Vector3(55.9, 0, 2.0), Vector3(55.8, 0, 29.2),
		Vector3(-40.2, 0, -57.0), Vector3(-14.0, 0, -54.8), Vector3(16.7, 0, -54.8),
	]:
		var seed_value := roundi(4000 + row.x * 21 + row.z * 117)
		Vegetation.tree(map, "Town roadside maple", row, Vegetation.Species.MAPLE, 7.4, 2.55, seed_value)
