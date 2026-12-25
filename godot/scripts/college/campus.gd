extends RefCounted

const Furniture := preload("res://scripts/college/furniture_models.gd")
const Vegetation := preload("res://scripts/college/vegetation.gd")
const TownBlocks := preload("res://scripts/college/town_blocks.gd")
const START := Vector3(0, 0.035, 29)
const SERVICE_EXIT := Vector3(37.5, 0.035, -36)
const STONE := Color("#b9ab91")
const GRASS := Color("#56674a")
const ROAD := Color("#535952")
const TRIM := Color("#49574c")
const BRASS := Color("#9f865f")
const OUTDOOR_RENDER_LAYER := 1 << 1


static func build(map) -> void:
	var grade: StaticBody3D = map.box("Campus grade", Vector3(1, -0.3, -3), Vector3(86, 0.6, 79), GRASS)
	(grade.get_node("Surface") as MeshInstance3D).hide()
	# Local render surfaces let the compatibility renderer select lights near each patch.
	_path(map, "Lawn surface", Vector3(1, -0.027, -3), Vector3(86, 0.030, 79), GRASS)
	_path(map, "College Road", Vector3(1, 0.012, 32), Vector3(85, 0.022, 7.5), ROAD)
	_path(map, "South pavement", Vector3(1, 0.023, 27.9), Vector3(85, 0.022, 3), STONE)
	_path(map, "Main promenade", Vector3(0, 0.022, 6.15), Vector3(4.4, 0.020, 44), STONE)
	_path(map, "Quad crosswalk", Vector3(0, 0.028, 9), Vector3(24.4, 0.018, 3.4), STONE)
	_path(map, "North terrace", Vector3(0, 0.023, -11.5), Vector3(24, 0.02, 5), STONE)
	_path(map, "West quad walk", Vector3(-9.2, 0.021, -1.25), Vector3(2.6, 0.02, 21.0), STONE)
	_path(map, "East quad walk", Vector3(9.2, 0.021, -1.25), Vector3(2.6, 0.02, 21.0), STONE)
	_path(map, "West residence lane", Vector3(-33.2, 0.019, -5.5), Vector3(4.3, 0.02, 58), ROAD)
	_path(map, "North service lane", Vector3(0.5, 0.023, -35.0), Vector3(77, 0.022, 5.6), ROAD)
	_path(map, "East service lane", Vector3(37.1, 0.018, -4.3), Vector3(5.5, 0.019, 66), ROAD)
	_path(map, "Stage loading court", Vector3(30.975, 0.022, -13.4), Vector3(13.05, 0.021, 7), ROAD)
	_path(map, "Loading walk west leg", Vector3(13.85, 0.021, -15.27), Vector3(2.25, 0.02, 9.75), STONE)
	_path(map, "Loading walk behind annex", Vector3(20.42, 0.023, -19.05), Vector3(15.40, 0.02, 2.1), STONE)
	_path(map, "Loading court turning apron", Vector3(26.40, 0.021, -17.55), Vector3(3.82, 0.02, 3.58), ROAD)
	_path(map, "Residence north walk", Vector3(-22, 0.023, -11.05), Vector3(24, 0.02, 3.3), STONE)
	_path(map, "Dorm south walk", Vector3(-17, 0.022, 17.2), Vector3(34, 0.02, 2.8), STONE)
	_path(map, "Auditorium south walk", Vector3(18, 0.022, 17.2), Vector3(36, 0.02, 2.8), STONE)
	for side: float in [-1.0, 1.0]:
		var x := side * 13.2
		map.box("South college boundary", Vector3(x, 0.72, 21), Vector3(17, 1.44, 0.36), Color("#887e71"))
		map.box("Coping", Vector3(x, 1.48, 21), Vector3(17.1, 0.10, 0.43), STONE, false)
		map.box("Campus gate pier", Vector3(side * 4.4, 1.26, 21), Vector3(0.62, 2.52, 0.72), STONE)
		for z: float in [-7.1, 3.1, 15.6 if side < 0.0 else 14.6]:
			var name := "Quad bench %s %d" % ["west" if side < 0.0 else "east", roundi(z)]
			Furniture.outdoor_bench(map, name, Vector3(side * 6.6, 0, z), side * PI / 2.0, true)
		for z in [-3.6, 5.0]:
			var planter := Vector3(side * 5.75, 0.27, z)
			map.box("Raised quad planter", planter, Vector3(2.0, 0.54, 1.47), STONE)
			map.box("Planter soil", planter + Vector3.UP * 0.28, Vector3(1.82, 0.042, 1.29), Color("#6a5845"), false, &"concrete")
			Vegetation.planting(map, "Quad planter perennials", planter + Vector3.UP * 0.30,
				Vector2(1.72, 1.18), roundi(side * 19 + z * 26), true)
	_grounds_planting(map)
	map.box("Campus gate beam", Vector3(0, 2.54, 21), Vector3(9.0, 0.18, 0.22), TRIM)
	map.box("College name board", Vector3(0, 2.73, 21), Vector3(5.15, 0.42, 0.13), TRIM, false)
	map.sign_text("BELLWETHER COLLEGE", Vector3(0, 2.72, 21.081), 0.0, 0.006, false, &"cream")
	map.box("Gate wayfinding timber board", Vector3(0, 2.25, 21.035), Vector3(5.25, 0.36, 0.13), TRIM, false, &"oak")
	for x: float in [-2.42, 2.42]:
		map.box("Gate wayfinding brass hanger", Vector3(x, 2.435, 21.035), Vector3(0.045, 0.045, 0.16), BRASS, false, &"painted_metal")
	map.sign_text("←  RESIDENCE     ACADEMIC HALL  ↑     AUDITORIUM  →", Vector3(0, 2.25, 21.116), 0.0, 0.0035, false, &"cream")
	# An enamel plan stands beside the gate.
	map.box("Gate campus map left leg", Vector3(-6.01, 0.76, 19.55), Vector3(0.12, 1.52, 0.13), Color("#62645d"), true, &"painted_metal")
	map.box("Gate campus map right leg", Vector3(-4.89, 0.76, 19.55), Vector3(0.12, 1.52, 0.13), Color("#62645d"), true, &"painted_metal")
	map.box("Gate campus map cabinet", Vector3(-5.45, 1.58, 19.55), Vector3(1.28, 1.72, 0.16), Color("#55493c"), true, &"oak")
	map.box("Gate campus map enamel", Vector3(-5.45, 1.58, 19.645), Vector3(1.12, 1.48, 0.025), Color("#d5c9a9"), false, &"painted_metal")
	map.box("Map green campus field", Vector3(-5.45, 1.48, 19.665), Vector3(0.80, 0.78, 0.012), Color("#9b9c7a"), false)
	# The red square marks the south gate at the foot of the main walk.
	map.box("Map center walk", Vector3(-5.45, 1.48, 19.676), Vector3(0.12, 0.72, 0.01), Color("#e0d6bd"), false)
	map.box("Map cross walk", Vector3(-5.45, 1.42, 19.677), Vector3(0.68, 0.10, 0.01), Color("#e0d6bd"), false)
	map.box("Map academic hall mark", Vector3(-5.45, 1.75, 19.678), Vector3(0.24, 0.18, 0.01), Color("#965b43"), false)
	map.box("Map residence", Vector3(-5.73, 1.46, 19.68), Vector3(0.15, 0.28, 0.01), Color("#506351"), false)
	map.box("Map auditorium", Vector3(-5.17, 1.46, 19.68), Vector3(0.17, 0.30, 0.01), Color("#88603e"), false)
	map.box("Map south gate marker", Vector3(-5.45, 1.145, 19.69), Vector3(0.08, 0.08, 0.01), Color("#983525"), false)
	map.sign_text("NORTH", Vector3(-5.45, 1.96, 19.68), 0.0, 0.0016, false, &"dark")
	map.sign_text("YOU ARE HERE", Vector3(-5.45, 0.99, 19.68), 0.0, 0.0016, false, &"dark")
	map.sign_text("CAMPUS MAP", Vector3(-5.45, 2.12, 19.68), 0.0, 0.0026, false, &"dark")
	# A freestanding maintenance notice sits beyond the road edge, with two steel legs.
	map.box("Grounds notice left leg", Vector3(41.26, 0.78, -22.6), Vector3(0.09, 1.56, 0.10), Color("#62645d"), true, &"painted_metal")
	map.box("Grounds notice right leg", Vector3(41.26, 0.78, -20.55), Vector3(0.09, 1.56, 0.10), Color("#62645d"), true, &"painted_metal")
	map.box("Grounds service notice board", Vector3(41.26, 1.52, -21.58), Vector3(0.16, 1.20, 2.28), TRIM, true, &"oak")
	map.box("Grounds service notice field", Vector3(41.16, 1.52, -21.58), Vector3(0.025, 0.98, 2.04), Color("#d5c9a9"), false)
	map.sign_text("GROUNDS\nROAD CLEAR", Vector3(41.14, 1.52, -21.58), -PI / 2.0, 0.0028, false, &"dark")
	_bus_stop(map)
	TownBlocks.build(map)
	for boundary in [
		[Vector3(-42, 1.5, -3), Vector3(0.3, 3, 78)],
		[Vector3(44, 1.5, -3), Vector3(0.3, 3, 78)],
		[Vector3(1, 1.5, -42.3), Vector3(86, 3, 0.3)],
		[Vector3(1, 1.5, 36.2), Vector3(86, 3, 0.3)],
	]:
		var edge: StaticBody3D = map.box("Campus boundary", boundary[0], boundary[1], TRIM)
		(edge.get_child(1) as MeshInstance3D).hide()


static func mark_outdoor_meshes(map: Node3D, first_child: int) -> void:
	for index in range(first_child, map.get_child_count()):
		var node := map.get_child(index)
		if node is GeometryInstance3D:
			node.layers = OUTDOOR_RENDER_LAYER
		for surface: GeometryInstance3D in node.find_children("*", "GeometryInstance3D", true, false):
			surface.layers = OUTDOOR_RENDER_LAYER


static func residence_tree(map, window: String) -> void:
	var trunk := Vector3(-6.62, 0, 13.9)
	var fork := trunk + Vector3.UP * 3.72
	var branch_tip := Vector3(-10.12, 4.03, 12.8)
	var bark := Color("#6c5340")
	_tree_limb(map, "Residence elm trunk", trunk, fork, 0.48, 0.36, bark)
	_tree_limb(map, "Residence elm crown trunk", fork, Vector3(-6.2, 7.45, 14.18), 0.36, 0.11, bark)
	_tree_limb(map, "Residence elm low bough", fork, branch_tip, 0.30, 0.13, bark)
	_tree_limb(map, "Residence elm window twig", branch_tip, Vector3(-10.9, 4.08, 11.1), 0.13, 0.025, bark)
	_tree_limb(map, "Residence elm south fork", fork + Vector3.UP * 0.82, Vector3(-5.2, 7.35, 15.2), 0.23, 0.065, bark)
	_tree_limb(map, "Residence elm north fork", fork + Vector3.UP * 1.0, Vector3(-6.5, 7.6, 12.04), 0.20, 0.07, bark)
	_tree_limb(map, "Residence elm east fork", fork + Vector3.UP * 1.75, Vector3(-4.62, 7.45, 13.1), 0.18, 0.05, bark)
	Vegetation.elm_crown(map, PackedVector3Array([
		Vector3(-6.2, 7.45, 14.18), Vector3(-5.2, 7.35, 15.2),
		Vector3(-6.5, 7.6, 12.04), Vector3(-4.62, 7.45, 13.1)
	]))
	# The approach stays outside the trunk, and follows the upper face of the bough.
	map.windows.register_tree("Residence elm", window, [
		Vector3(-7.36, 0.04, 12.8), Vector3(-7.36, 4.38, 12.8), Vector3(-10.10, 4.24, 12.8)
	], Vector3(-6.87, 3.5, 13.66))


static func _tree_limb(map, label: String, start: Vector3, end: Vector3, bottom: float, top: float, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.collision_layer = map.GEOMETRY
	body.collision_mask = 0
	body.position = (start + end) * 0.5
	body.quaternion = Quaternion(Vector3.UP, start.direction_to(end))
	var mesh := CylinderMesh.new()
	mesh.height = start.distance_to(end)
	mesh.bottom_radius = bottom
	mesh.top_radius = top
	mesh.radial_segments = 10
	mesh.rings = 0
	var visual := MeshInstance3D.new()
	visual.mesh = Vegetation.bark_limb(mesh.height, bottom, top, color)
	visual.material_override = Vegetation.bark_material()
	body.add_child(visual)
	var collision := CollisionShape3D.new()
	collision.shape = mesh.create_convex_shape()
	body.add_child(collision)
	map.add_child(body)


static func _path(map, label: String, at: Vector3, size: Vector3, finish: Color) -> void:
	var columns := ceili(size.x / 12.0)
	var rows := ceili(size.z / 12.0)
	var tile := Vector3(size.x / columns, size.y, size.z / rows)
	for column in range(columns):
		for row in range(rows):
			var offset := Vector3((column + 0.5) * tile.x - size.x * 0.5, 0, (row + 0.5) * tile.z - size.z * 0.5)
			# Adjacent pours age differently. The tiled lights still affect individual panels.
			var age := 0.036 * (1.0 + sin(column * 17.5 + row * 29.1 + at.z))
			var material := &"" if finish == GRASS else &"concrete"
			map.box(label, at + offset, tile, finish.darkened(age), false, material)


static func _bus_stop(map) -> void:
	var x := -3.1
	var z := 29.0
	map.box("Bus shelter roof", Vector3(x, 2.34, z), Vector3(3.5, 0.2, 1.58), TRIM)
	map.box("Bus shelter rear", Vector3(x, 1.13, z + 0.68), Vector3(3.43, 2.26, 0.11), Color("#82918a"))
	for edge in [-1.57, 1.57]:
		map.box("Bus shelter steel post", Vector3(x + edge, 1.14, z - 0.61), Vector3(0.12, 2.28, 0.12), TRIM)
	Furniture.outdoor_bench(map, "Bus shelter bench", Vector3(x, 0, z + 0.27), 0.0, false)
	map.box("Bus stop pole", Vector3(-0.95, 1.31, z), Vector3(0.11, 2.62, 0.11), BRASS)
	map.box("Bus stop two-tone enamel plate", Vector3(-0.95, 2.46, z), Vector3(0.95, 0.62, 0.12), Color("#40554d"), false, &"painted_metal")
	for face: float in [-1.0, 1.0]:
		map.box("Bus stop cream enamel field", Vector3(-0.95, 2.48, z + face * 0.066), Vector3(0.82, 0.48, 0.012), Color("#f1e6cc"), false, &"painted_metal")
		map.box("Bus stop green enamel rule", Vector3(-0.95, 2.265, z + face * 0.074), Vector3(0.82, 0.045, 0.012), Color("#40554d"), false, &"painted_metal")
	for side: float in [-1.0, 1.0]:
		for face: float in [-1.0, 1.0]:
			map.box("Bus plate retaining clamp", Vector3(-0.95 + side * 0.37, 2.46, z + face * 0.080),
				Vector3(0.055, 0.50, 0.027), Color("#9d9a83"), false, &"painted_metal")
	map.sign_text("COLLEGE ROAD", Vector3(-0.95, 2.49, z + 0.077), 0.0, 0.0020, false, &"dark")
	map.sign_text("BUS STOP", Vector3(-0.95, 2.49, z - 0.077), PI, 0.0032, false, &"dark")


static func _grounds_planting(map) -> void:
	var maple := Vegetation.Species.MAPLE
	var locust := Vegetation.Species.LOCUST
	var spruce := Vegetation.Species.SPRUCE
	# Trees edge the lawns and courts. Keep the gate-to-hall axis and the path junctions open.
	var trees := [
		["Gate west maple", -7.12, 19.46, maple, 8.6, 3.3],
		["Gate east locust", 7.25, 19.64, locust, 8.1, 3.2],
		["Roadside west maple", -25.0, 22.7, maple, 8.8, 3.6],
		["Roadside east maple", 25.0, 23.0, maple, 8.4, 3.4],
		["South walk locust", 15.6, 19.45, locust, 6.8, 2.7],
		["Residence south maple", -15.5, 19.44, maple, 7.8, 2.9],
		["West quad maple", -4.75, 2.26, maple, 8.9, 3.45],
		["West lawn locust", -5.18, -6.4, locust, 7.9, 2.98],
		["East quad locust", 4.48, 2.88, locust, 8.2, 3.35],
		["East lawn maple", 4.95, -4.75, maple, 8.6, 3.2],
		["Academic west maple", -14.8, -17.4, maple, 8.4, 3.25],
		["North residence locust", -24.2, -21.3, locust, 9.0, 3.4],
		["North court maple", 19.4, -22.2, maple, 9.3, 3.55],
		["North court spruce", 15.2, -26.3, spruce, 8.9, 2.35],
		["North terrace maple", 13.5, -18.3, maple, 7.5, 2.83],
		["West lane spruce", -39.0, -28.0, spruce, 10.3, 2.63],
		["West lane maple", -39.3, -17.1, maple, 8.3, 3.5],
		["West lane locust", -38.5, 2.0, locust, 7.1, 2.85],
		["Service lane maple", 42.1, -26.0, maple, 8.7, 3.48],
		["Service lane spruce", 41.7, -8.0, spruce, 9.3, 2.4],
		["Service lane locust", 42.4, 4.25, locust, 7.6, 2.9],
		["North boundary spruce", -29.4, -39.9, spruce, 10.0, 2.8],
		["North boundary maple", -19.6, -40.0, maple, 10.2, 3.3],
		["North boundary spruce", -12.0, -40.8, spruce, 11.5, 2.55],
		["North boundary locust", -4.3, -40.4, locust, 9.8, 3.3],
		["North boundary maple", 5.9, -40.7, maple, 10.9, 3.7],
		["North boundary maple", 15.2, -40.1, maple, 9.6, 3.6],
		["North boundary spruce", 22.9, -40.6, spruce, 10.4, 2.57],
		["North boundary locust", 30.2, -40.0, locust, 8.7, 3.08],
	]
	for i in range(trees.size()):
		var row: Array = trees[i]
		Vegetation.tree(map, row[0], Vector3(row[1], 0, row[2]), row[3], row[4], row[5], 143 + i * 89)

	var beds := [
		[Vector2(-7.12, 19.46), Vector2(2.5, 1.42), true],
		[Vector2(7.25, 19.64), Vector2(2.6, 1.32), true],
		[Vector2(-4.75, 2.26), Vector2(2.4, 1.7), false],
		[Vector2(4.48, 2.88), Vector2(2.55, 1.48), false],
		[Vector2(-5.18, -6.4), Vector2(2.65, 1.83), true],
		[Vector2(4.95, -4.75), Vector2(2.81, 1.82), true],
		[Vector2(-6.6, 14.9), Vector2(2.2, 1.35), false],
		[Vector2(6.6, 15.9), Vector2(2.0, 1.15), false],
		[Vector2(-10.65, -6.72), Vector2(1.1, 2.3), false],
		[Vector2(10.83, -6.01), Vector2(0.86, 2.3), true],
	]
	for i in range(beds.size()):
		var row: Array = beds[i]
		var at: Vector2 = row[0]
		Vegetation.planting(map, "Planted campus border", Vector3(at.x, 0, at.y), row[1], 153 + i * 79, row[2])
	for x: float in [-3.0, 2.97]:
		var trough := Vector3(x, 0.20, -13.61)
		map.box("Academic Hall stone trough", trough, Vector3(2.18, 0.37, 0.62), STONE, true, &"concrete")
		map.box("Trough soil", trough + Vector3.UP * 0.19, Vector3(1.99, 0.034, 0.45), Color("#6a5845"), false, &"concrete")
		Vegetation.planting(map, "Academic Hall trough planting", trough + Vector3.UP * 0.21, Vector2(1.98, 0.40),
			roundi(500 + x * 90), true)
