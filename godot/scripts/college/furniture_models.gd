extends RefCounted

const Upholstery := preload("res://scripts/college/upholstery.gd")

static var _frames: Dictionary[Vector3, CylinderMesh] = {}

## Period furniture built from simple, readable 3D parts. The original box body
## remains the gameplay collider; the hidden box visual is replaced by detailing.
static func _anchor(map, label: String, at: Vector3, size: Vector3, color: Color, finish: StringName = &"oak") -> void:
	var body: StaticBody3D = map.box(label, at, size, color, true, finish)
	if body != null and body.get_child_count() > 1:
		body.get_child(1).visible = false

static func _part(map, label: String, at: Vector3, size: Vector3, color: Color, finish: StringName = &"oak") -> void:
	map.box(label, at, size, color, false, finish)

static func bed(map, label: String, at: Vector3, size: Vector3, wood: Color, linen: Color, cover: Color, steel := false) -> void:
	_anchor(map, label, at, size, wood, &"oak")
	var rotated := size.x > size.z
	var width := minf(size.x, size.z)
	var length := maxf(size.x, size.z)
	var frame := Color("#555f55") if steel else wood
	var finish := &"painted_metal" if steel else &"oak"
	var floor := at - Vector3.UP * (size.y * 0.5)
	_bed_part(map, label + " frame", floor, Vector3(0, 0.38, 0), Vector3(width * 0.96, 0.14, length * 0.94), frame, rotated, finish)
	_bed_part(map, label + " headboard", floor, Vector3(0, 0.46, -length * 0.455), Vector3(width, 0.87, 0.09), frame.lightened(0.12), rotated, finish)
	_bed_part(map, label + " mattress", floor, Vector3(0, 0.57, 0), Vector3(width * 0.92, 0.20, length * 0.91), linen, rotated, &"fabric")
	_bed_part(map, label + " folded coverlet", floor, Vector3(0, 0.661, length * 0.12), Vector3(width * 0.94, 0.055, length * 0.60), cover, rotated, &"fabric")
	_bed_part(map, label + " pillow", floor, Vector3(0, 0.70, -length * 0.31), Vector3(width * 0.57, 0.11, 0.39), linen.lightened(0.18), rotated, &"fabric")
	for side: float in [-1.0, 1.0]:
		for end: float in [-1.0, 1.0]:
			var foot := Vector3(side * width * 0.41, 0.17, end * length * 0.40)
			_bed_part(map, label + " bed foot", floor, foot, Vector3(0.073, 0.34, 0.073), frame, rotated, finish)


static func _bed_part(map, label: String, floor: Vector3, offset: Vector3, size: Vector3, color: Color,
		rotated: bool, finish: StringName = &"oak") -> void:
	if rotated:
		offset = Vector3(offset.z, offset.y, -offset.x)
		size = Vector3(size.z, size.y, size.x)
	if finish == &"fabric":
		_mesh(map, label, Upholstery.cushion(size, 0.105), floor + offset, map.finish_material(finish, color))
	else:
		_part(map, label, floor + offset, size, color, finish)

## Compact college chairs use the separated seat and back of mid-century contract seating.
static func chair(map, label: String, at: Vector3, size: Vector3, wood: Color, upholstery: Color, yaw := 0.0) -> void:
	_anchor(map, label, at, size, wood)
	var model := _model(map, label, at, yaw)
	var frame: StandardMaterial3D = map.finish_material(&"painted_metal", Color("#555b56"))
	var feet: StandardMaterial3D = map.finish_material(&"painted_metal", Color("#343634"))
	var ply: StandardMaterial3D = map.finish_material(&"oak", wood.lightened(0.12))
	var floor := -size.y * 0.5
	_pad(map, model, "Rounded seat pad", Vector3(0, 0.012, -0.025), Vector3(size.x * 0.82, 0.076, size.z * 0.83), 0.102, upholstery)
	_mesh(model, "Molded plywood seat pan", Upholstery.cushion(Vector3(size.x * 0.84, 0.032, size.z * 0.85), 0.101),
		Vector3(0, -0.036, -0.02), ply)
	_mesh(model, "Rounded plywood back", Upholstery.cushion(Vector3(size.x * 0.81, 0.052, size.y * 0.31), 0.106),
		Vector3(0, size.y * 0.342, size.z * 0.33), ply).rotation.x = -PI / 2.0 + 0.14
	for side: float in [-1.0, 1.0]:
		var top_x := side * size.x * 0.32
		for end: float in [-1.0, 1.0]:
			var foot := Vector3(side * size.x * 0.402, floor + 0.017, end * size.z * 0.407)
			var joint := Vector3(top_x, -0.047, end * size.z * 0.30)
			_rod(model, "Splayed tubular leg", foot, joint, 0.012, 0.015, frame)
			_rod(model, "Rubber glide", foot - Vector3.UP * 0.017, foot + Vector3.UP * 0.008, 0.019, 0.016, feet)
		var back_bottom := Vector3(top_x, -0.044, size.z * 0.29)
		var back_top := Vector3(side * size.x * 0.24, size.y * 0.30, size.z * 0.338)
		_rod(model, "Backrest standard", back_bottom, back_top, 0.014, 0.013, frame)


## Padded postwar faculty swivel chair with a separate curved back and arm pads.
static func faculty_chair(map, label: String, at: Vector3, size: Vector3, wood: Color, upholstery: Color, yaw := 0.0) -> void:
	_anchor(map, label, at, size, wood)
	var model := _model(map, label, at, yaw)
	var metal: StandardMaterial3D = map.finish_material(&"painted_metal", Color("#8a877b"))
	var timber: StandardMaterial3D = map.finish_material(&"oak", wood)
	var floor := -size.y * 0.5
	_pad(map, model, "Swivel seat cushion", Vector3(0, 0, -0.035), Vector3(size.x * 0.78, 0.121, size.z * 0.78), 0.11, upholstery)
	_pad(map, model, "Shaped upholstered back", Vector3(0, size.y * 0.274, size.z * 0.333),
		Vector3(size.x * 0.80, 0.105, size.y * 0.434), 0.119, upholstery, -PI / 2.0 + 0.165)
	var hub := Vector3(0, floor + 0.091, 0)
	_rod(model, "Swivel column", hub, Vector3(0, -0.053, 0), 0.032, 0.045, metal)
	for quadrant in range(4):
		var direction := Vector2.from_angle(quadrant * PI / 2.0 + PI / 4.0)
		var glide := Vector3(direction.x * size.x * 0.45, floor + 0.026, direction.y * size.z * 0.455)
		_rod(model, "Four-prong aluminum base", glide, hub, 0.019, 0.031, metal)
		_rod(model, "Base glide", glide - Vector3.UP * 0.026, glide, 0.022, 0.023, timber)
	for side: float in [-1.0, 1.0]:
		var x := side * size.x * 0.435
		_rod(model, "Arm bracket", Vector3(x * 0.8, -0.061, 0.096), Vector3(x, 0.167, 0.07), 0.015, 0.015, metal)
		_mesh(model, "Rounded timber arm pad", Upholstery.cushion(Vector3(0.064, 0.04, size.z * 0.61), 0.03),
			Vector3(x, 0.173, 0.017), timber)
	_rod(model, "Swivel back carrier", Vector3(0, -0.063, 0.052), Vector3(0, 0.16, size.z * 0.385), 0.021, 0.021, metal)


## Recessed plinth, splayed legs and individually upholstered loose cushions.
static func lounge(map, label: String, at: Vector3, size: Vector3, count: int, fabric: Color, wood: Color, yaw := 0.0) -> void:
	_anchor(map, label, at, size, fabric, &"fabric")
	var model := _model(map, label, at, yaw)
	var body := map.finish_material(&"fabric", fabric.darkened(0.15)) as StandardMaterial3D
	var timber: StandardMaterial3D = map.finish_material(&"oak", wood)
	var floor := -size.y * 0.5
	var arm := 0.158 if count > 1 else 0.176
	var inner := size.x - arm * 2.0 - 0.065
	var module := inner / count
	_mesh(model, "Recessed timber plinth", Upholstery.cushion(Vector3(size.x * 0.92, 0.107, size.z * 0.83), 0.083),
		Vector3(0, -0.214, 0.012), timber)
	_mesh(model, "Upholstered lower shell", Upholstery.cushion(Vector3(size.x * 0.975, 0.24, size.z * 0.94), 0.126),
		Vector3(0, -0.139, 0.015), body)
	for side: float in [-1.0, 1.0]:
		var x := side * (size.x * 0.5 - arm * 0.54)
		_pad(map, model, "Padded roll arm", Vector3(x, 0.059, -0.024), Vector3(arm, 0.29, size.z * 0.85), 0.076, fabric.darkened(0.07))
		for end: float in [-1.0, 1.0]:
			var foot := Vector3(side * size.x * 0.419, floor, end * size.z * 0.401)
			_rod(model, "Tapered lounge leg", foot, Vector3(side * size.x * 0.386, -0.228, end * size.z * 0.35), 0.018, 0.036, timber)
	_mesh(model, "Padded back shell", Upholstery.cushion(Vector3(size.x * 0.94, 0.232, 0.450), 0.145),
		Vector3(0, 0.232, size.z * 0.337), body).rotation.x = -PI / 2.0 + 0.14
	for index in range(count):
		var x := -inner * 0.5 + module * (index + 0.5)
		_pad(map, model, "Loose welted seat cushion", Vector3(x, -0.025, -size.z * 0.114),
			Vector3(module - 0.013, 0.147, size.z * 0.65), 0.121, fabric.lightened(0.07))
		_pad(map, model, "Loose welted back cushion", Vector3(x, 0.244, size.z * 0.23),
			Vector3(module - 0.016, 0.134, 0.431), 0.115, fabric.lightened(0.055), -PI / 2.0 + 0.17)


## Fixed house seat with rounded upholstery, side standards and a visible hinge.
static func theater_seat(map, label: String, at: Vector3, size: Vector3, wood: Color, cloth: Color, metal: Color) -> void:
	_anchor(map, label, at, size, cloth, &"fabric")
	var model := _model(map, label, at)
	var timber: StandardMaterial3D = map.finish_material(&"oak", wood)
	var iron: StandardMaterial3D = map.finish_material(&"painted_metal", Color("#44423e"))
	var hinge: StandardMaterial3D = map.finish_material(&"painted_metal", metal.darkened(0.25))
	var floor := -size.y * 0.5
	_pad(map, model, "Waterfall seat cushion", Vector3(0, -0.073, -size.z * 0.105),
		Vector3(size.x * 0.76, 0.153, size.z * 0.635), 0.124, cloth.lightened(0.07), 0.04)
	_mesh(model, "Curved back shell", Upholstery.cushion(Vector3(size.x * 0.794, 0.094, size.y * 0.548), 0.122),
		Vector3(0, size.y * 0.198, size.z * 0.345), timber).rotation.x = -PI / 2.0 + 0.13
	_pad(map, model, "Rolled shoulder upholstery", Vector3(0, size.y * 0.205, size.z * 0.269),
		Vector3(size.x * 0.759, 0.134, size.y * 0.522), 0.115, cloth, -PI / 2.0 + 0.13)
	for side: float in [-1.0, 1.0]:
		var x := side * size.x * 0.421
		_mesh(model, "Rolled timber arm cap", Upholstery.cushion(Vector3(0.106, 0.061, size.z * 0.718), 0.047),
			Vector3(x, size.y * 0.14, -0.047), timber)
		_mesh(model, "Cast standard", Upholstery.cushion(Vector3(0.072, size.y * 0.61, size.z * 0.17), 0.029),
			Vector3(x, floor + size.y * 0.305, 0.075), iron)
		_mesh(model, "Floor fixing", Upholstery.cushion(Vector3(0.121, 0.029, 0.19), 0.037),
			Vector3(x, floor + 0.015, 0.076), iron)
		_rod(model, "Seat hinge cover", Vector3(x * 0.81, -0.093, 0.121), Vector3(x * 1.06, -0.093, 0.121), 0.047, 0.047, hinge)


static func stool(map, label: String, at: Vector3, size: Vector3, fabric: Color, metal: Color) -> void:
	_anchor(map, label, at, size, fabric)
	var model := _model(map, label, at)
	var frame: StandardMaterial3D = map.finish_material(&"painted_metal", metal)
	_pad(map, model, "Round piped stool pad", Vector3(0, size.y * 0.37, 0), Vector3(size.x * 0.83, 0.10, size.z * 0.83), 0.22, fabric)
	for quadrant in range(4):
		var radial := Vector2.from_angle(quadrant * PI / 2.0 + PI / 4.0)
		var next := radial.rotated(PI / 2.0)
		var foot := Vector3(radial.x * size.x * 0.45, -size.y * 0.5, radial.y * size.z * 0.45)
		var seat := Vector3(radial.x * 0.145, size.y * 0.31, radial.y * 0.145)
		_rod(model, "Tubular stool leg", foot, seat, 0.014, 0.016, frame)
		_rod(model, "Stool stretcher", Vector3(radial.x * 0.177, -0.149, radial.y * 0.177),
			Vector3(next.x * 0.177, -0.149, next.y * 0.177), 0.011, 0.011, frame)


static func waiting_bench(map, label: String, at: Vector3, size: Vector3, wood: Color, fabric: Color) -> void:
	_anchor(map, label, at, size, wood)
	var model := _model(map, label, at)
	var timber: StandardMaterial3D = map.finish_material(&"oak", wood)
	var floor := -size.y * 0.5
	_mesh(model, "Rounded timber apron", Upholstery.cushion(Vector3(size.x * 0.96, 0.12, size.z * 0.89), 0.081),
		Vector3(0, -0.069, -0.01), timber)
	_mesh(model, "Curved back rail", Upholstery.cushion(Vector3(size.x * 0.95, 0.064, 0.18), 0.058),
		Vector3(0, size.y * 0.36, size.z * 0.327), timber).rotation.x = -PI / 2.0 + 0.14
	for i in range(3):
		var width := size.x * 0.916 / 3.0
		_pad(map, model, "Padded bench seat", Vector3((i - 1) * width, 0.022, -0.034),
			Vector3(width - 0.014, 0.095, size.z * 0.78), 0.095, fabric)
	for side: float in [-1.0, 1.0]:
		var x := side * size.x * 0.424
		_rod(model, "Front bench leg", Vector3(x, floor, -size.z * 0.38), Vector3(x, -0.066, -size.z * 0.32),
			0.027, 0.038, timber)
		_rod(model, "Back bench standard", Vector3(x, floor, size.z * 0.39), Vector3(x, size.y * 0.35, size.z * 0.332),
			0.027, 0.032, timber)


static func outdoor_bench(map, label: String, floor: Vector3, yaw: float, has_back: bool) -> void:
	var size := Vector3(2.01, 0.81 if has_back else 0.47, 0.54)
	var wood := Color("#9c7954") if has_back else Color("#827151")
	var iron: StandardMaterial3D = map.finish_material(&"painted_metal", Color("#494e46"))
	var slat: StandardMaterial3D = map.finish_material(&"oak", wood)
	var body: StaticBody3D = map.box(label, floor + Vector3.UP * size.y * 0.5, size, wood)
	body.rotation.y = yaw
	body.get_child(1).hide()
	var model := _model(map, label, floor, yaw)
	for x: float in [-0.73, 0.73]:
		for end: float in [-1.0, 1.0]:
			_rod(model, "Bench foot", Vector3(x, 0.018, end * 0.22), Vector3(x, 0.42, end * 0.133), 0.029, 0.023, iron)
		_rod(model, "Under-seat iron", Vector3(x, 0.421, -0.22), Vector3(x, 0.421, 0.21), 0.025, 0.025, iron)
		if has_back:
			_rod(model, "Angled back support", Vector3(x, 0.39, 0.15), Vector3(x, 0.79, 0.217), 0.024, 0.021, iron)
	for z: float in [-0.191, -0.093, 0.005, 0.103, 0.201]:
		var batten := Vector3(size.x, 0.036, 0.089)
		_mesh(model, "Radiused timber seat slat", Upholstery.cushion(batten, 0.022), Vector3(0, 0.45, z), slat)
	if has_back:
		for y: float in [0.57, 0.681, 0.788]:
			var batten := Vector3(size.x, 0.035, 0.098)
			var board := _mesh(model, "Radiused timber back slat", Upholstery.cushion(batten, 0.022),
				Vector3(0, y, 0.17 + (y - 0.45) * 0.15), slat)
			board.rotation.x = -PI / 2 + 0.14


static func _model(map, label: String, at: Vector3, yaw := 0.0) -> Node3D:
	var model := Node3D.new()
	model.name = label + " model"
	model.position = at
	model.rotation.y = yaw
	map.add_child(model, true)
	return model


static func _pad(map, model: Node3D, label: String, at: Vector3, size: Vector3, radius: float, color: Color,
		pitch := 0.0) -> void:
	var cushion := _mesh(model, label, Upholstery.cushion(size, radius), at, map.finish_material(&"fabric", color))
	cushion.rotation.x = pitch
	_mesh(cushion, "Stitched welt", Upholstery.welt(size, radius), Vector3.ZERO,
		map.finish_material(&"fabric", color.darkened(0.21)))


static func _rod(parent: Node3D, label: String, start: Vector3, end: Vector3, bottom: float, top: float,
		material: StandardMaterial3D) -> void:
	var key := Vector3(bottom, top, start.distance_to(end))
	if not _frames.has(key):
		var mesh := CylinderMesh.new()
		mesh.bottom_radius = bottom
		mesh.top_radius = top
		mesh.height = key.z
		mesh.rings = 0
		mesh.radial_segments = 12
		_frames[key] = mesh
	_mesh(parent, label, _frames[key], (start + end) * 0.5, material).quaternion = Quaternion(Vector3.UP, start.direction_to(end))


static func _mesh(parent: Node3D, label: String, geometry: Mesh, at: Vector3, material: StandardMaterial3D) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = geometry
	instance.material_override = material
	instance.position = at
	parent.add_child(instance, true)
	return instance
