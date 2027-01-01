extends RefCounted

const Furniture := preload("res://scripts/college/furniture_models.gd")
const Profile := preload("res://scripts/college/upholstery.gd")

enum Desk { STUDENT, INSTITUTIONAL, FACULTY }
enum Counter { INFORMATION, REGISTRAR, BOX_OFFICE }
const WALNUT := Color("#735038")
const STEEL := Color("#666f66")
const CHROME := Color("#9c9a8a")
const BRASS := Color("#a58a56")
const LAMINATE := Color("#c9bc9f")


# Local +Z is the working edge of every desk.
static func desk(map, label: String, floor: Vector3, size: Vector3, style: Desk, yaw := 0.0) -> void:
	var steel := style == Desk.INSTITUTIONAL
	var faculty := style == Desk.FACULTY
	var finish := &"painted_metal" if steel else &"oak"
	var body := STEEL if steel else (WALNUT if faculty else Color("#9d7950"))
	var top := LAMINATE if steel else body.lightened(0.12)
	var model := _model(map, label, floor, size, yaw, body)
	_top(map, model, size, top, body.darkened(0.19), &"linoleum" if steel else &"oak")
	var pedestal := Vector3(size.x * 0.25, size.y - 0.12, size.z * 0.84)
	var pedestal_x := (size.x - pedestal.x) * 0.44
	var knee := pedestal_x * 2 - pedestal.x - 0.021 if faculty else size.x * 0.54
	_drawer_stack(map, model, Vector3(pedestal_x, 0.075, 0), pedestal, body, finish, CHROME if steel else BRASS)
	if faculty:
		_drawer_stack(map, model, Vector3(-pedestal_x, 0.075, 0), pedestal, body, finish, BRASS)
		_part(map, model, "Walnut modesty panel", Vector3(0, size.y * 0.47, -size.z * 0.39),
			Vector3(knee, size.y * 0.62, 0.042), body, finish)
	else:
		_legs(map, model, size, body, finish, [-1.0], 0.043 if steel else 0.056)
		_part(map, model, "Rear stretcher", Vector3(0, size.y * 0.40, -size.z * 0.40),
			Vector3(size.x * 0.90, 0.085, 0.034), body, finish)
	_part(map, model, "Pencil drawer", Vector3(0 if faculty else -size.x * 0.13, size.y - 0.099, size.z * 0.40),
		Vector3(knee, 0.079, 0.027), body.lightened(0.06), finish)


static func table(map, label: String, floor: Vector3, size: Vector3, top: Color, frame: Color,
		steel := false) -> void:
	var finish := &"painted_metal" if steel else &"oak"
	var model := _model(map, label, floor, size, 0.0, frame)
	_top(map, model, size, top, frame, &"linoleum" if steel else &"oak")
	_legs(map, model, size, frame, finish, [-1.0, 1.0], 0.041 if steel else 0.056)
	for end: float in [-1.0, 1.0]:
		_part(map, model, "Table apron", Vector3(0, size.y - 0.093, end * size.z * 0.38),
			Vector3(size.x * 0.87, 0.081, 0.036), frame, finish)


# Public faces receive trim and the work side has shelves and a foot recess.
static func counter(map, label: String, floor: Vector3, size: Vector3, style: Counter, yaw := 0.0) -> void:
	var wood := WALNUT if style == Counter.BOX_OFFICE else Color("#756956") if style == Counter.REGISTRAR else Color("#93856d")
	var top := Color("#ab8560") if style == Counter.BOX_OFFICE else LAMINATE
	var face := Color("#5b3930") if style == Counter.BOX_OFFICE else wood
	var model := _model(map, label, floor, size, yaw, wood)
	_top(map, model, size, top, wood.darkened(0.34), &"oak" if style == Counter.BOX_OFFICE else &"linoleum")
	var side := Vector3(0.075, size.y - 0.14, size.z * 0.88)
	for end: float in [-1.0, 1.0]:
		_part(map, model, "Counter end panel", Vector3(end * (size.x - side.x) * 0.48, 0.065 + side.y * 0.5, 0), side, wood)
	_part(map, model, "Public panel", Vector3(0, size.y * 0.51, size.z * 0.41),
		Vector3(size.x * 0.95, size.y - 0.16, 0.049), face)
	_part(map, model, "Recessed kick plate", Vector3(0, 0.044, size.z * 0.34),
		Vector3(size.x * 0.94, 0.076, 0.07), wood.darkened(0.4), &"painted_metal")
	for x: float in [-0.32, 0.0, 0.32]:
		_part(map, model, "Public panel divider", Vector3(size.x * x, size.y * 0.51, size.z * 0.453),
			Vector3(0.022, size.y - 0.18, 0.023), BRASS, &"painted_metal")
	for y: float in [0.27, 0.53]:
		_part(map, model, "Recessed work shelf", Vector3(-size.x * 0.22, size.y * y, 0),
			Vector3(size.x * 0.50, 0.034, size.z * 0.75), wood.lightened(0.05))
	if style == Counter.BOX_OFFICE:
		_part(map, model, "Brass ticket rail", Vector3(0, size.y - 0.135, size.z * 0.458),
			Vector3(size.x * 0.92, 0.018, 0.022), BRASS, &"painted_metal")


static func wardrobe(map, label: String, floor: Vector3, size: Vector3, wood: Color,
		drawers := false, yaw := 0.0) -> void:
	var model := _model(map, label, floor, size, yaw, wood)
	var drawer_height := 0.35 if drawers else 0.0
	var door_height := size.y - 0.13 - drawer_height
	_part(map, model, "Wardrobe carcass", Vector3(0, (size.y + 0.08) * 0.5, -0.018),
		Vector3(size.x, size.y - 0.08, size.z - 0.036), wood.darkened(0.12))
	_part(map, model, "Recessed plinth", Vector3(0, 0.041, -0.016),
		Vector3(size.x * 0.9, 0.082, size.z * 0.86), wood.darkened(0.25))
	for side: float in [-1.0, 1.0]:
		var x := side * size.x * 0.235
		_part(map, model, "Inset wardrobe leaf", Vector3(x, 0.08 + drawer_height + door_height * 0.5, size.z * 0.481),
			Vector3(size.x * 0.456, door_height, 0.024), wood.lightened(0.06))
		_part(map, model, "Vertical wardrobe pull", Vector3(side * 0.079, size.y * 0.53, size.z * 0.5 - 0.003),
			Vector3(0.022, 0.13, 0.026), BRASS, &"painted_metal")
	if drawers:
		_part(map, model, "Blanket drawer", Vector3(0, 0.236, size.z * 0.48), Vector3(size.x * 0.91, 0.30, 0.023), wood)
		_part(map, model, "Blanket drawer pull", Vector3(0, 0.24, size.z * 0.5),
			Vector3(0.13, 0.021, 0.027), BRASS, &"painted_metal")


static func filing(map, label: String, floor: Vector3, size: Vector3, color: Color, columns: int, yaw := 0.0) -> void:
	var model := _model(map, label, floor, size, yaw, color)
	var width := size.x / columns
	for column in range(columns):
		var x := (column + 0.5) * width - size.x * 0.5
		_drawer_stack(map, model, Vector3(x, 0.052, 0), Vector3(width - 0.012, size.y - 0.052, size.z),
			color, &"painted_metal", CHROME, 4, true)


static func books(map, at: Vector3, cover: Color, yaw: float) -> void:
	var stack := Furniture._model(map, "Books and papers", at, yaw)
	for index in range(2):
		var book := Furniture._model(stack, "Clothbound book", Vector3(index * 0.019, index * 0.034, index * 0.008), index * -0.15)
		var color := cover if index == 0 else Color("#837d5d")
		_part(map, book, "Page block", Vector3(0, 0.017, 0), Vector3(0.193, 0.028, 0.255), Color("#d4be99"), &"plaster")
		for y: float in [0.003, 0.031]:
			_part(map, book, "Cloth cover", Vector3(0, y, 0), Vector3(0.20, 0.006, 0.264), color, &"fabric")
		_part(map, book, "Cloth spine", Vector3(-0.100, 0.017, 0), Vector3(0.009, 0.029, 0.263), color, &"fabric")


static func telephone(map, at: Vector3, yaw: float) -> void:
	var color := Color("#bba988")
	var model := Furniture._model(map, "Desk telephone", at, yaw)
	var bakelite: StandardMaterial3D = map.finish_material(&"painted_metal", color)
	Furniture._mesh(model, "Telephone base", Profile.cushion(Vector3(0.235, 0.070, 0.185), 0.039),
		Vector3(0, 0.035, 0), bakelite)
	Furniture._mesh(model, "Telephone handset", Profile.cushion(Vector3(0.202, 0.038, 0.058), 0.028),
		Vector3(0, 0.092, -0.046), bakelite)
	for x: float in [-0.079, 0.079]:
		_part(map, model, "Handset end", Vector3(x, 0.077, -0.045), Vector3(0.046, 0.045, 0.058), color, &"painted_metal")
	var dial: StandardMaterial3D = map.finish_material(&"painted_metal", Color("#605744"))
	Furniture._rod(model, "Rotary dial", Vector3(0, 0.060, 0.039), Vector3(0, 0.070, 0.039), 0.039, 0.039, dial)
	var buttons: StandardMaterial3D = map.finish_material(&"plaster", Color("#d7c5a2"))
	for index in range(10):
		var hole := Vector3(sin(index * 0.51) * 0.029, 0.069, 0.039 + cos(index * 0.51) * 0.029)
		Furniture._rod(model, "Dial finger hole", hole, hole + Vector3.UP * 0.003, 0.004, 0.004, buttons)


static func washstand(map, floor: Vector3, yaw: float) -> void:
	var size := Vector3(0.91, 0.83, 0.53)
	var enamel := Color("#d4c6aa")
	var wood := Color("#8e7354")
	var model := _model(map, "Room 203 washstand", floor, size, yaw, wood)
	_drawer_stack(map, model, Vector3(0, 0.09, 0), Vector3(0.83, 0.68, 0.49), wood, &"oak", BRASS, 2)
	_part(map, model, "Recessed porcelain basin", Vector3(0, 0.785, 0), Vector3(0.86, 0.05, 0.49), enamel, &"tile")
	for side: float in [-1.0, 1.0]:
		_part(map, model, "Porcelain basin rim", Vector3(side * 0.35, 0.82, 0), Vector3(0.21, 0.047, 0.51), enamel, &"tile")
	for end: float in [-1.0, 1.0]:
		_part(map, model, "Porcelain basin rim", Vector3(0, 0.82, end * 0.205), Vector3(0.49, 0.047, 0.10), enamel, &"tile")
	var chrome: StandardMaterial3D = map.finish_material(&"painted_metal", CHROME)
	Furniture._rod(model, "Faucet riser", Vector3(0, 0.84, -0.195), Vector3(0, 0.97, -0.195), 0.017, 0.017, chrome)
	Furniture._rod(model, "Faucet spout", Vector3(0, 0.97, -0.195), Vector3(0, 0.94, -0.085), 0.017, 0.014, chrome)
	for x: float in [-0.16, 0.16]:
		Furniture._rod(model, "Porcelain tap handle", Vector3(x, 0.84, -0.19), Vector3(x, 0.885, -0.19), 0.032, 0.027, chrome)
	_part(map, model, "Mirror frame", Vector3(0, 1.48, -0.253), Vector3(0.59, 0.68, 0.036), wood)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color("#97a6a2")
	glass.roughness = 0.17
	glass.metallic = 0.66
	var pane := BoxMesh.new()
	pane.size = Vector3(0.545, 0.632, 0.009)
	Furniture._mesh(model, "Mirror glass", pane, Vector3(0, 1.48, -0.231), glass)


static func foyer_fixtures(map) -> void:
	var black := Color("#4c4d45")
	var brass := map.finish_material(&"painted_metal", BRASS) as StandardMaterial3D
	var bell := Furniture._model(map, "Box-office bell", Vector3(15, 1.10, 5.4))
	Furniture._rod(bell, "Bell foot", Vector3(0, 0.01, 0), Vector3(0, 0.029, 0), 0.081, 0.071, brass)
	Furniture._mesh(bell, "Bell dome", Profile.cushion(Vector3(0.127, 0.070, 0.127), 0.063),
		Vector3(0, 0.058, 0), brass)
	Furniture._rod(bell, "Bell plunger", Vector3(0, 0.083, 0), Vector3(0, 0.107, 0), 0.013, 0.016, brass)

	var stand := _model(map, "Foyer program stand", Vector3(19.7, 0, 5.3), Vector3(0.55, 1.18, 0.55), 0, black)
	_part(map, stand, "Stand foot", Vector3(0, 0.038, 0), Vector3(0.49, 0.075, 0.44), black, &"painted_metal")
	Furniture._rod(stand, "Program stand post", Vector3(0, 0.06, 0), Vector3(0, 1.10, 0), 0.04, 0.025, brass)
	var tray := Furniture._model(stand, "Sloped program tray", Vector3(0, 1.13, 0))
	tray.rotation.x = 0.30
	_part(map, tray, "Oak tray", Vector3.ZERO, Vector3(0.54, 0.05, 0.44), WALNUT)
	_part(map, tray, "Program stop", Vector3(0, 0.037, 0.21), Vector3(0.54, 0.07, 0.019), WALNUT)
	for side: float in [-1.0, 1.0]:
		_part(map, tray, "Folded programs", Vector3(side * 0.116, 0.040, -0.01),
			Vector3(0.186, 0.031, 0.32), LAMINATE, &"plaster")

	var rack := _model(map, "Foyer coat rack", Vector3(15, 0, 12), Vector3(0.64, 1.77, 0.64), 0, black)
	var metal: StandardMaterial3D = map.finish_material(&"painted_metal", black)
	Furniture._rod(rack, "Coat stand column", Vector3(0, 0.12, 0), Vector3(0, 1.76, 0), 0.036, 0.025, metal)
	for i in range(4):
		var direction := Vector3.BACK.rotated(Vector3.UP, TAU * i / 4)
		Furniture._rod(rack, "Splayed coat stand foot", Vector3.UP * 0.14, Vector3.UP * 0.025 + direction * 0.30, 0.026, 0.018, metal)
		Furniture._rod(rack, "Coat hook", Vector3.UP * 1.58, Vector3.UP * 1.72 + direction * 0.24, 0.022, 0.014, metal)


static func road_case(map, floor: Vector3) -> void:
	var size := Vector3(1.8, 0.76, 1.1)
	var green := Color("#4e574d")
	var model := _model(map, "Crew trunk", floor, size, 0, green)
	_part(map, model, "Painted plywood trunk", Vector3(0, size.y * 0.49, 0), size - Vector3(0.034, 0.06, 0.035), green)
	_part(map, model, "Hinged trunk lid", Vector3(0, size.y - 0.082, 0), Vector3(size.x, 0.14, size.z), green.lightened(0.08))
	for side: float in [-1.0, 1.0]:
		_part(map, model, "Riveted edge strap", Vector3(side * (size.x * 0.5 - 0.034), 0.37, size.z * 0.488),
			Vector3(0.058, 0.72, 0.021), CHROME, &"painted_metal")
		_part(map, model, "Trunk latch", Vector3(side * 0.47, 0.612, size.z * 0.495),
			Vector3(0.075, 0.11, 0.047), CHROME, &"painted_metal")
	_part(map, model, "Recessed trunk grip", Vector3(0, 0.48, size.z * 0.492),
		Vector3(0.24, 0.078, 0.032), green.darkened(0.55), &"painted_metal")


static func shelf(map, label: String, floor: Vector3, size: Vector3, wood: Color, stock: Array[Color],
		yaw := 0.0, steel := false) -> void:
	var model := _model(map, label, floor, size, yaw, wood)
	var finish := &"painted_metal" if steel else &"oak"
	for side: float in [-1.0, 1.0]:
		for z: float in ([-0.46, 0.46] if steel else [0.0]):
			_part(map, model, "Shelf upright", Vector3(side * (size.x * 0.5 - 0.026), size.y * 0.5, z * size.z),
				Vector3(0.052, size.y, 0.044 if steel else size.z), wood, finish)
	if not steel:
		_part(map, model, "Shelf back", Vector3(0, size.y * 0.52, -size.z * 0.46),
			Vector3(size.x - 0.08, size.y * 0.92, 0.026), wood.darkened(0.18))
	for row in range(4):
		var y := 0.09 + float(row) * (size.y - 0.116) / 3
		_part(map, model, "Shelf board", Vector3(0, y, 0), Vector3(size.x - 0.06, 0.036, size.z * 0.95), wood, finish)
		if row >= stock.size():
			continue
		var count := 2 + row % 2
		for index in range(count):
			var x := size.x * (0.22 + index * 0.20 - 0.5)
			var height := size.y * (0.17 + (index % 2) * 0.03)
			var width := size.x * (0.16 - (index % 2) * 0.028)
			_part(map, model, "Shelf stock", Vector3(x, y + height * 0.5 + 0.018, -size.z * 0.06),
				Vector3(width, height, size.z * 0.68), stock[(row + index) % stock.size()], &"plaster")
			_part(map, model, "Stock spine label", Vector3(x, y + height * 0.67, size.z * 0.283),
				Vector3(width * 0.64, 0.043, 0.008), Color("#dfcfad"), &"plaster")


static func _model(map, label: String, floor: Vector3, size: Vector3, yaw: float, color: Color) -> Node3D:
	var body: StaticBody3D = map.box(label, floor + Vector3.UP * (size.y * 0.5), size, color)
	body.rotation.y = yaw
	body.get_child(1).hide()
	return Furniture._model(map, label, floor, yaw)


static func _top(map, model: Node3D, size: Vector3, color: Color, edge: Color, finish: StringName) -> void:
	var cap := Vector3(size.x, 0.035, size.z)
	Furniture._mesh(model, "Eased desktop edge", Profile.cushion(cap, 0.048), Vector3(0, size.y - 0.028, 0),
		map.finish_material(&"oak", edge))
	Furniture._mesh(model, "Writing surface", Profile.cushion(Vector3(size.x - 0.012, 0.023, size.z - 0.012), 0.044),
		Vector3(0, size.y - 0.012, 0), map.finish_material(finish, color))


static func _legs(map, model: Node3D, size: Vector3, color: Color, finish: StringName,
		sides: Array, width: float) -> void:
	for side: float in sides:
		for end: float in [-1.0, 1.0]:
			var foot := Vector3(side * size.x * 0.43, 0, end * size.z * 0.39)
			_part(map, model, "Square leg with foot glide", foot + Vector3.UP * (size.y * 0.5 - 0.023),
				Vector3(width, size.y - 0.046, width), color, finish)
			_part(map, model, "Foot glide", foot + Vector3.UP * 0.009, Vector3(width + 0.005, 0.018, width + 0.005),
				color.darkened(0.40), &"painted_metal")


static func _drawer_stack(map, model: Node3D, base: Vector3, size: Vector3, color: Color, finish: StringName,
		hardware: Color, drawers := 3, labels := false) -> void:
	_part(map, model, "Drawer cabinet carcass", base + Vector3(0, size.y * 0.5, -0.014),
		Vector3(size.x, size.y, size.z - 0.029), color.darkened(0.15), finish)
	_part(map, model, "Cabinet plinth", Vector3(base.x, base.y * 0.5, base.z - 0.02),
		Vector3(size.x * 0.88, base.y, size.z * 0.82), color.darkened(0.28), finish)
	for row in range(drawers):
		var y := size.y / drawers * (row + 0.5)
		var front := base + Vector3(0, y, size.z * 0.476)
		_part(map, model, "Inset drawer", front, Vector3(size.x - 0.016, size.y / drawers - 0.012, 0.022), color, finish)
		_part(map, model, "Drawer handle", front + Vector3(0, 0.005, 0.019),
			Vector3(size.x * 0.36, 0.021, 0.023), hardware, &"painted_metal")
		if labels:
			_part(map, model, "File drawer card", front + Vector3(0, 0.064, 0.013),
				Vector3(size.x * 0.23, 0.036, 0.009), Color("#dfcfad"), &"plaster")


static func _part(map, model: Node3D, label: String, at: Vector3, size: Vector3, color: Color,
		finish: StringName = &"oak") -> void:
	map._mesh_box(label, at, size, color, model, finish)
