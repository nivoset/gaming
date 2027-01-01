extends RefCounted

const Fixtures := preload("res://scripts/maplewood/domestic_fixtures.gd")
const Pieces := preload("res://scripts/maplewood/interior_details.gd")
const Cases := preload("res://scripts/college/casework.gd")
const Seats := preload("res://scripts/college/furniture_models.gd")
const OAK := Color("#774728")
const GOLD := Color("#d9a056")
const IVORY := Color("#f1ddb2")
const TEAL := Color("#226566")
const CLAY := Color("#af4e33")
const SAGE := Color("#778345")
const BOOKS: Array[Color] = [CLAY, TEAL, IVORY, SAGE, GOLD, Color("#3d3430")]
const PRINT := preload("res://assets/college/wall_art/maple_study.png")
const SKY := preload("res://assets/college/wall_art/autumn_sky.png")
const RIVER := preload("res://assets/college/wall_art/river_etching.png")


static func build(map) -> void:
	_bennett(map)
	_whitmore(map)
	_viewing(map)
	# Each rod sits on the room side of the casing. Keep the glass centre clear.
	for window in [
		[2.5, 1.65, -7.42, 1.50, TEAL], [-5.1, 1.65, -7.42, 1.5, GOLD],
		[-4.9, 4.70, -7.42, 1.4, TEAL], [2.1, 4.70, -7.42, 1.4, GOLD],
		[19.55, 1.65, -11.18, 1.50, CLAY], [24.2, 1.65, -11.18, 2.2, SAGE],
		[20.8, 4.85, -11.18, 1.2, CLAY], [-4.2, 1.45, 8.04, 5.9, SAGE],
		[-5.55, 4.87, 8.04, 1.5, GOLD], [3.95, 4.87, 8.04, 1.5, TEAL]]:
		_curtain(map, Vector3(window[0], window[1], window[2]), window[3], window[4])
	# Interior pools make the tasks legible under the deep overhangs. Fixture
	# falloff is kept short enough to separate the storeys.
	for at: Vector3 in [Vector3(2.3, 3, -10), Vector3(-4.7, 3, -9.8), Vector3(-2.9, 3, -17.3),
			Vector3(-4.8, 6.23, -10.45), Vector3(1.25, 6.23, -11.8), Vector3(0, 6.23, -20.3),
			Vector3(19.45, 2.96, -14), Vector3(19.8, 2.96, -17.3), Vector3(23.5, 2.96, -17.65),
			Vector3(20, 6.35, -15.4), Vector3(24.2, 6.35, -17.8),
			Vector3(-4.7, 2.96, 10.4), Vector3(-5.5, 2.96, 16.55), Vector3(1.5, 2.96, 10.2),
			Vector3(-6.15, 6.25, 13.1), Vector3(-5.5, 6.25, 18.2), Vector3(4.28, 6.25, 14.3)]:
		_pendant(map, at)


static func _pendant(map, at: Vector3) -> void:
	var warm := Color("#ffce8c") if map.after_dark else Color("#ffe8c4")
	Pieces.cylinder(map, "Pendant stem", at - Vector3.UP * 0.19, 0.018, 0.38, OAK)
	var bulb := Pieces.cylinder(map, "Opal drum", at - Vector3.UP * 0.46, 0.28, 0.18, IVORY, 32)
	var shade := StandardMaterial3D.new()
	shade.albedo_color = IVORY
	shade.emission_enabled = true
	shade.emission = warm
	shade.emission_energy_multiplier = 0.84
	bulb.material_override = shade
	for drop in [0.37, 0.55]:
		Pieces.cylinder(map, "Spun brass binding", at - Vector3.UP * drop, 0.286, 0.019, GOLD, 32)
	map.practical("Ceiling pool", at - Vector3.UP * 0.63, warm, 1.35 if map.after_dark else 1.95, 4.25)


static func _curtain(map, at: Vector3, width: float, color: Color) -> void:
	var h := 2.07 if width > 3 else 1.64
	map.box("Curtain pole", at + Vector3.UP * h * 0.5, Vector3(width + 0.62, 0.036, 0.042), OAK, false, &"oak")
	for side in [-1, 1]:
		for fold in 6:
			var x: float = (width * 0.5 + 0.245 - fold * 0.074) * side
			var offset := Vector3(x, 0, 0.024 * (fold % 2))
			map.box("Gathered linen", at + offset, Vector3(0.081, h - 0.015, 0.056), color.lightened(0.12 * (fold % 2)), false, &"fabric")
			map.box("Woven hem", at + offset - Vector3.UP * (h * 0.5 - 0.1), Vector3(0.081, 0.04, 0.06), IVORY, false, &"fabric")
	if not map.after_dark:
		map.practical("Daylight through sash", at + Vector3(0, 0.25, 0.6 * signf(at.z)), Color("#ffecc6"), 1.42, 4.2)


static func _rug(map, at: Vector3, width: float, depth: float, color: Color) -> void:
	for i in 4:
		map.box("Woven border", at + Vector3.UP * (0.002 * i), Vector3(width - i * 0.105, 0.003, depth - i * 0.105),
			[color, IVORY, GOLD, color][i], false, &"carpet")
	for side in [-1, 1]:
		for i in 10:
			var x := (i - 4.5) * (width - 0.54) / 10
			map.box("Rug check", at + Vector3(x, 0.009, side * (depth * 0.5 - 0.25)), Vector3(0.072, 0.004, 0.078), IVORY, false, &"fabric")


static func _bureau(map, at: Vector3, width: float, yaw: float, color: Color) -> void:
	var body: StaticBody3D = map.box("Walnut sideboard", at + Vector3.UP * 0.39, Vector3(width, 0.78, 0.5), OAK, true, &"oak")
	body.rotation.y = yaw
	map._mesh_box("Overhanging edge", Vector3(0, 0.41, 0), Vector3(width + 0.062, 0.04, 0.552), OAK, body, &"oak")
	for side in [-1, 1]:
		for i in 3:
			var pos := Vector3(side * width * 0.24, 0.23 - i * 0.222, 0.257)
			map._mesh_box("Drawer front", pos, Vector3(width * 0.47, 0.208, 0.032), color, body, &"matte_wood")
			map._mesh_box("Drawer pull", pos + Vector3.BACK * 0.033, Vector3(0.148, 0.024, 0.043), GOLD, body, &"painted_metal")


static func _clock(map, at: Vector3) -> void:
	for i in 12:
		var a := TAU * i / 12
		var spoke := Pieces.cylinder(map, "Sunburst ray", at + Vector3(sin(a), cos(a), 0) * 0.27, 0.012, 0.26, GOLD)
		spoke.rotation.z = -a
	for i in 2:
		var disc := Pieces.cylinder(map, "Kitchen clock", at + Vector3.BACK * i * 0.035, 0.21 - i * 0.022, 0.054, [OAK, IVORY][i], 36)
		disc.rotation.x = PI / 2
	for angle: float in [0.52, 2.15 if map.after_dark else -1.12]:
		var arm := Pieces.cylinder(map, "Clock hand", at + Vector3(sin(angle) * 0.072, cos(angle) * 0.072, 0.071), 0.009, 0.144, OAK)
		arm.rotation.z = -angle


static func _refrigerator(map, floor: Vector3, color: Color, yaw: float) -> void:
	var unit: StaticBody3D = map.box("Enamel refrigerator", floor + Vector3.UP * 0.81, Vector3(0.78, 1.62, 0.71), color, true, &"painted_metal")
	unit.rotation.y = yaw
	var enamel: Material = map.finish_material(&"painted_metal", color.lightened(0.1))
	for top in [true, false]:
		var size := Vector3(0.78, 0.44 if top else 1.13, 0.15)
		var at := Vector3(0, 0.586 if top else -0.213, 0.354)
		Seats._mesh(unit, "Freezer" if top else "Chiller", Seats.Upholstery.cushion(size, 0.055), at, enamel)
		var grip := Vector3(-0.23, 0.46 if top else 0.24, 0.469)
		for x in [-0.084, 0.084]:
			map._mesh_box("Bracket", grip + Vector3(x, 0, -0.022), Vector3(0.028, 0.024, 0.06), Fixtures.CHROME, unit, &"painted_metal")
		map._mesh_box("Latch", grip, Vector3(0.214, 0.029, 0.04), Fixtures.CHROME, unit, &"painted_metal")
	map._mesh_box("Maker’s plate", Vector3(0.218, 0.665, 0.43), Vector3(0.205, 0.042, 0.008), GOLD, unit, &"painted_metal")


static func _bennett(map) -> void:
	_refrigerator(map, Vector3(3.16, 0.01, -23.33), TEAL, 0)
	_rug(map, Vector3(-3.37, 0.021, -21.64), 1.51, 2.55, SAGE)
	_bureau(map, Vector3(-6.18, 0.01, -23.4), 2.38, 0, SAGE)
	Fixtures.framed_print(map, "Family cabin", Vector3(-6.12, 1.62, -23.735), 0, Vector2(1.52, 0.86), RIVER)
	Fixtures.lamp(map, "Hall lamp", Vector3(-5.42, 0.83, -23.38), IVORY, 0.62)
	_rug(map, Vector3(2.3, 0.048, -10.11), 3.39, 2.82, CLAY)
	Fixtures.framed_print(map, "Family landscape", Vector3(5.144, 1.73, -12.2), -PI/2, Vector2(1.34, 0.86), SKY)
	_bureau(map, Vector3(4.8, 0.01, -13.99), 1.65, -PI/2, TEAL)
	Cases.shelf(map, "Family library", Vector3(-7.84, 0.01, -9.64), Vector3(2.55, 1.85, 0.46), OAK, BOOKS, PI/2)
	_rug(map, Vector3(-5.46, 0.028, -9.7), 3.12, 2.94, TEAL)
	Seats.lounge(map, "Bennett fireside chair", Vector3(-6.54, 0.43, -8.23), Vector3(1.16, 0.86, 0.92), 1, GOLD, OAK, 0.25)
	_bureau(map, Vector3(-7.76, 3.2, -10.53), 1.84, PI/2, TEAL)
	Fixtures.lamp(map, "Bedside drum", Vector3(-7.72, 4.02, -9.94), GOLD, 0.54)
	Fixtures.framed_print(map, "School print", Vector3(-8.14, 4.99, -10.6), PI/2, Vector2(1.13, 0.73), PRINT)
	Cases.desk(map, "Homework desk", Vector3(3.25, 3.2, -8.28), Vector3(1.71, 0.74, 0.68), Cases.Desk.STUDENT)
	Seats.chair(map, "School chair", Vector3(3.25, 3.65, -9.07), Vector3(0.53, 0.9, 0.53), OAK, TEAL)
	Cases.shelf(map, "Board games", Vector3(4.85, 3.2, -13.45), Vector3(2.74, 1.64, 0.45), OAK, BOOKS, -PI/2)
	_rug(map, Vector3(2.42, 3.215, -11.05), 3.3, 2.66, SAGE)
	_clock(map, Vector3(0.1, 1.98, -23.68))


static func _whitmore(map) -> void:
	_refrigerator(map, Vector3(26.48, 0.01, -18.28), SAGE, -PI/2)
	_clock(map, Vector3(22.66, 1.91, -19.83))
	_rug(map, Vector3(19.49, 0.027, -14.03), 2.36, 2.39, SAGE)
	Fixtures.framed_print(map, "Garden study", Vector3(20.895, 1.55, -14.14), -PI/2, Vector2(1.29, 0.82), PRINT)
	Fixtures.framed_print(map, "Whitmore landscape", Vector3(18.13, 4.87, -16.52), PI/2, Vector2(1.42, 0.88), RIVER)
	_bureau(map, Vector3(19.59, 3.2, -19.45), 2.24, 0, SAGE)
	Cases.shelf(map, "Landing linen cupboard", Vector3(22.56, 3.2, -17.95), Vector3(2.14, 1.89, 0.43), OAK, BOOKS, PI/2)
	Fixtures.lamp(map, "Bedside silk", Vector3(21.14, 4.045, -17.51), IVORY, 0.47)
	_rug(map, Vector3(19.73, 3.214, -14.59), 2.57, 1.13, CLAY)


static func _viewing(map) -> void:
	_refrigerator(map, Vector3(2.51, 0, 18.67), IVORY, 0)
	_rug(map, Vector3(-4.97, 0.018, 9.98), 4.48, 2.79, TEAL)
	_bureau(map, Vector3(-5.18, 0, 14.49), 2.55, PI, SAGE)
	Fixtures.framed_print(map, "Model room river", Vector3(-5.13, 1.66, 14.85), PI, Vector2(1.8, 0.98), RIVER)
	Fixtures.lamp(map, "Staging lamp", Vector3(-6.17, 0.82, 14.41), IVORY, 0.72)
	# Linen storage identifies the blind end of the kitchen passage.
	Cases.shelf(map, "Linen shelves", Vector3(-8.12, 0, 17.26), Vector3(2.74, 1.94, 0.43), OAK, BOOKS, PI/2)
	_rug(map, Vector3(-4.22, 0.021, 16.58), 4.52, 1.48, SAGE)
	Fixtures.framed_print(map, "Kitchen garden", Vector3(-5.97, 1.62, 15.15), 0, Vector2(1.21, 0.83), PRINT)
	Cases.table(map, "Folded linen table", Vector3(-6.12, 0, 15.61), Vector3(1.86, 0.78, 0.71), OAK, OAK)
	for i in 4:
		map.box("Laundered cloth", Vector3(-6.48, 0.824 + i * 0.088, 15.65),
			Vector3(0.62, 0.086, 0.4), IVORY if i % 2 else TEAL, false, &"fabric")
	# A reading corner at the end of the landing, clear of the office approach.
	_rug(map, Vector3(-0.17, 3.22, 19.13), 3.7, 2.35, CLAY)
	Seats.lounge(map, "Landing armchair", Vector3(-1.81, 3.63, 20.20), Vector3(1.16, 0.86, 0.92), 1, GOLD, OAK, PI - 0.42)
	_bureau(map, Vector3(0.92, 3.2, 20.90), 2.65, PI, TEAL)
	Fixtures.lamp(map, "Landing lamp", Vector3(0.03, 4.02, 20.89), IVORY, 0.71)
	Fixtures.framed_print(map, "Landing landscape", Vector3(1.09, 4.94, 21.23), PI, Vector2(1.54, 0.9), RIVER)
	Cases.shelf(map, "Broker archives", Vector3(-7.99, 3.2, 10.3), Vector3(2.47, 1.84, 0.39), OAK, BOOKS, PI/2)
	Cases.shelf(map, "Broker files", Vector3(-8.12, 3.2, 18.56), Vector3(2.8, 1.78, 0.42), OAK, BOOKS, PI/2)
	_rug(map, Vector3(-5.91, 3.218, 13.71), 3.79, 2.91, CLAY)
	Fixtures.framed_print(map, "Broker riverfront parcels", Vector3(-8.42, 4.96, 13.84), PI/2, Vector2(1.7, 1.1), SKY)
	_bureau(map, Vector3(-3.48, 3.2, 17.43), 2.3, -PI/2, OAK)
	Fixtures.lamp(map, "Packing lamp", Vector3(3.53, 3.69, 15.16), GOLD, 0.38)
	_rug(map, Vector3(4.4, 3.215, 12.06), 1.88, 1.63, TEAL)
