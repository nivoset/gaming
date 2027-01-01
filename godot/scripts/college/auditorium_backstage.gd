extends RefCounted

const Casework := preload("res://scripts/college/casework.gd")
const Furniture := preload("res://scripts/college/furniture_models.gd")
const PLAN := Rect2(16.0, -17.85, 8.45, 7.85)
const DRESSING_X: Array[float] = [18.12, 22.33]
const VANITY_Z := -17.20
const ROOM_WALL := Color("#c1b5a0")
const MASONRY := Color("#786f67")
const WALNUT := Color("#63503b")
const ENAMEL := Color("#ced0b8")


static func build(map) -> void:
	map.box("Backstage annex concrete slab", Vector3(20.225, -0.10, -13.925),
		Vector3(8.45, 0.20, 7.85), Color("#645f53"), true, &"concrete")
	map.slab_with_ceiling("Backstage annex roof", Vector3(20.225, 3.09, -13.99),
		Vector3(8.73, 0.26, 7.93), Color("#504e47"), &"concrete")
	map.facade("Backstage annex north exterior", Vector3(20.225, 1.50, -17.85),
		Vector3(8.45, 3.0, 0.28), MASONRY, [], {}, Vector3.FORWARD)
	map.facade("Backstage annex west exterior", Vector3(16.0, 1.50, -13.925),
		Vector3(0.28, 3.0, 7.85), MASONRY, [], {}, Vector3.LEFT)
	map.facade("Backstage annex east exterior", Vector3(24.45, 1.50, -13.925),
		Vector3(0.28, 3.0, 7.85), MASONRY, [], {}, Vector3.RIGHT)

	# The green room opens off the call lobby, and both dressing rooms face the rear cross hall.
	map.wall("Green room north partition", Vector3(18.59, 1.50, -12.62), Vector3(5.18, 3.0, 0.18), ROOM_WALL)
	map.wall("Green room door wall", Vector3(21.1, 1.50, -11.31), Vector3(0.18, 3.0, 2.62), ROOM_WALL,
		[Rect2(-11.79, 0.0, 1.06, 2.10)])
	map.door("green_room", Vector3(21.1, 1.05, -11.26), Vector3(0.15, 2.10, 1.06), true, true)
	_room_label(map, "GREEN ROOM", Vector3(21.203, 2.28, -11.26), PI / 2)

	var doorways: Array[Rect2] = []
	for x in DRESSING_X:
		doorways.append(Rect2(x - 0.54, 0.0, 1.08, 2.10))
	map.wall("Dressing room hall wall", Vector3(20.225, 1.50, -14.31),
		Vector3(8.45, 3.0, 0.18), ROOM_WALL, doorways)
	map.wall("Dressing room privacy partition", Vector3(20.225, 1.50, -16.08),
		Vector3(0.18, 3.0, 3.54), ROOM_WALL)
	for i in range(DRESSING_X.size()):
		var x := DRESSING_X[i]
		map.door("dressing_room_%d" % (i + 1), Vector3(x, 1.05, -14.31),
			Vector3(1.08, 2.10, 0.15), false, false)
		_room_label(map, "DRESSING %d" % (i + 1), Vector3(x, 2.28, -14.203), 0.0)

	map.wall("Stage crew link west wall", Vector3(20.55, 1.50, -8.06), Vector3(0.20, 3.0, 3.88), ROOM_WALL)
	map.wall("Stage crew link end wall", Vector3(21.775, 1.50, -6.12), Vector3(2.45, 3.0, 0.20), ROOM_WALL)
	map.door("crew_rooms", Vector3(23.0, 1.07, -8.72), Vector3(0.17, 2.14, 1.22), true, true)
	_room_label(map, "DRESSING ROOMS", Vector3(23.137, 2.35, -8.72), PI / 2)
	_room_label(map, "STAGE AND LOADING", Vector3(22.863, 2.35, -8.72), -PI / 2)
	_dress_green_room(map)
	_dress_dressing_rooms(map)
	_callboard(map)


static func _room_label(map, title: String, at: Vector3, yaw: float) -> void:
	var plaque := Furniture._model(map, title + " plaque", at, yaw)
	map._mesh_box("Enameled door plaque", Vector3.ZERO, Vector3(0.91, 0.20, 0.024),
		Color("#475243"), plaque, &"painted_metal")
	map.sign_text(title, at + Vector3(sin(yaw), 0, cos(yaw)) * 0.020, yaw, 0.0031, false, &"engraved")


static func _dress_green_room(map) -> void:
	var olive := Color("#59644d")
	map.box("Green room linoleum", Vector3(18.55, 0.007, -11.32), Vector3(4.79, 0.014, 2.26),
		Color("#67725a"), false, &"backstage_linoleum")
	Furniture.lounge(map, "Green room settee", Vector3(17.89, 0.42, -12.04), Vector3(2.65, 0.84, 0.75),
		3, olive, WALNUT, PI)
	Furniture.lounge(map, "Green room armchair", Vector3(16.73, 0.42, -10.57), Vector3(0.82, 0.84, 0.75),
		1, Color("#885539"), WALNUT, -PI / 2.0)
	Casework.table(map, "Green room coffee table", Vector3(18.60, 0.0, -11.02),
		Vector3(1.16, 0.40, 0.56), WALNUT, WALNUT)
	Casework.books(map, Vector3(18.36, 0.401, -11.02), Color("#8f4d44"), -0.21)
	Casework.table(map, "Refreshment counter", Vector3(19.91, 0.0, -10.39),
		Vector3(1.28, 0.86, 0.48), Color("#bbaa84"), WALNUT)
	var kettle := Furniture._model(map, "Percolator and mugs", Vector3(20.12, 0.86, -10.38))
	Furniture._rod(kettle, "Metal coffee urn", Vector3.ZERO, Vector3.UP * 0.30, 0.115, 0.097,
		map.finish_material(&"painted_metal", Color("#929186")))
	Furniture._rod(kettle, "Bakelite lid knob", Vector3.UP * 0.30, Vector3.UP * 0.34, 0.029, 0.026,
		map.finish_material(&"painted_metal", Color("#323633")))
	for x: float in [-0.29, -0.44]:
		Furniture._rod(kettle, "Enamel mug", Vector3(x, 0.0, 0.021), Vector3(x, 0.099, 0.021),
			0.040, 0.043, map.finish_material(&"tile", ENAMEL))


static func _dress_dressing_rooms(map) -> void:
	for i in range(DRESSING_X.size()):
		var x := DRESSING_X[i]
		var cloth := Color("#586c6e") if i == 0 else Color("#78504c")
		map.box("Dressing room resilient tile", Vector3(x, 0.007, -16.06), Vector3(3.97, 0.014, 3.30),
			Color("#7e7b66") if i == 0 else Color("#7d7061"), false, &"backstage_linoleum")
		Casework.table(map, "Laminate makeup table", Vector3(x, 0.0, VANITY_Z), Vector3(1.94, 0.75, 0.59),
			ENAMEL, Color("#53594c"), true)
		Furniture.stool(map, "Vanity stool", Vector3(x, 0.26, -16.52), Vector3(0.42, 0.52, 0.42),
			cloth, Color("#42433c"))
		map.box("Makeup mirror walnut frame", Vector3(x, 1.40, -17.62),
			Vector3(1.62, 0.88, 0.055), WALNUT, false, &"oak")
		map.box("Makeup mirror silvered glass", Vector3(x, 1.40, -17.584),
			Vector3(1.52, 0.78, 0.016), Color("#9baba8"), false, &"painted_metal")
		map.box("Makeup tin", Vector3(x - 0.59, 0.78, -17.13), Vector3(0.17, 0.059, 0.12),
			Color("#ac7961"), false, &"painted_metal")
		map.box("Folded dressing towel", Vector3(x + 0.57, 0.775, -17.13), Vector3(0.24, 0.049, 0.18),
			ENAMEL, false, &"fabric")
		_costume_rack(map, Vector3(x + (1.57 if i == 0 else -1.57), 0.0, -16.11), cloth, i == 0)
		Furniture.waiting_bench(map, "Dressing room shoe bench",
			Vector3(x + (-1.14 if i == 0 else 1.14), 0.36, -15.04),
			Vector3(0.81, 0.72, 0.39), WALNUT, cloth)


static func _costume_rack(map, floor: Vector3, cloth: Color, first: bool) -> void:
	var metal: StandardMaterial3D = map.finish_material(&"painted_metal", Color("#63685b"))
	var rack := Furniture._model(map, "Rolling costume rack", floor)
	for z: float in [-0.48, 0.48]:
		Furniture._rod(rack, "Rack uprights", Vector3(0, 0.07, z), Vector3(0, 1.68, z), 0.024, 0.024, metal)
		Furniture._rod(rack, "Rack feet", Vector3(-0.28, 0.08, z), Vector3(0.28, 0.08, z), 0.024, 0.024, metal)
		for x: float in [-0.24, 0.24]:
			Furniture._rod(rack, "Rack caster", Vector3(x - 0.02, 0.045, z), Vector3(x + 0.02, 0.045, z),
				0.044, 0.044, metal)
	Furniture._rod(rack, "Hanger rail", Vector3(0, 1.68, -0.52), Vector3(0, 1.68, 0.52), 0.026, 0.026, metal)
	for i in range(3):
		var z := -0.30 + i * 0.27
		map._mesh_box("Costume cover", Vector3(0, 1.21, z), Vector3(0.38, 0.71 + i * 0.06, 0.115),
			cloth.lightened(i * 0.10), rack, &"fabric")
		Furniture._rod(rack, "Costume hanger hook", Vector3(0, 1.58, z), Vector3(0, 1.69, z), 0.012, 0.012, metal)
	var bounds: StaticBody3D = map.box("Costume rack bounds", floor + Vector3.UP * 0.84,
		Vector3(0.58, 1.68, 1.08), cloth)
	bounds.get_child(1).hide()
	map.wardrobe.dress_rack(map, rack, bounds, first)


static func _callboard(map) -> void:
	var board := Furniture._model(map, "Stage callboard", Vector3(24.293, 1.53, -12.65), -PI / 2)
	map._mesh_box("Callboard frame", Vector3.ZERO, Vector3(1.08, 0.83, 0.053), WALNUT, board, &"oak")
	map._mesh_box("Callboard cork", Vector3(0, 0, 0.033), Vector3(0.99, 0.74, 0.019),
		Color("#9d7956"), board, &"fabric")
	for index in range(3):
		var paper := Vector3(-0.30 + index * 0.30, -0.043, 0.048)
		map._mesh_box("Pinned call sheet", paper, Vector3(0.22, 0.32, 0.009), ENAMEL, board, &"plaster")
		for line in range(4):
			map._mesh_box("Call sheet typed rule", paper + Vector3(0.0, 0.061 - line * 0.052, 0.006),
				Vector3(0.15, 0.009, 0.003), Color("#62584c"), board, &"painted_metal")
	map.sign_text("CALL BOARD", Vector3(24.23, 1.76, -12.65), -PI / 2, 0.0035, false, &"cream")
