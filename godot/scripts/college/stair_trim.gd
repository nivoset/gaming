extends RefCounted

enum Style { RESIDENCE, ACADEMIC, AUDITORIUM }

const WALL_COLOR := [Color("#695240"), Color("#b9a78d"), Color("#69534c")]
const WOOD_COLOR := [Color("#79583e"), Color("#6f513c"), Color("#594038")]
const MOLDING := [Color("#9b7652"), Color("#917353"), Color("#946746")]
const METAL := Color("#ac874e")
const DARK_METAL := Color("#514235")


static func soffit(map, label: String, lower: Vector3, upper: Vector3, width: float, color: Color,
		finish: StringName) -> void:
	var run := upper - lower
	var body: StaticBody3D = map.box(label, (lower + upper) * 0.5 - Vector3.UP * 0.19,
		Vector3(width, 0.18, run.length()), color, true, finish)
	body.rotation.x = -atan2(run.y, absf(run.z)) * signf(run.z)


static func residence_store(map, color: Color) -> void:
	# The door fits at the tall end of the stair, off the ground-floor laundry bay.
	var left := -27.58
	var right := -26.42
	var last := 4.98
	var opening_start := 3.53
	var opening_end := 4.39
	var door_height := 2.04
	_store_side(map, "Residence stair closed west stringer", left, -1.61, last, 0.0, color)
	_store_side(map, "Residence stair closed east stringer", right, -1.61, opening_start, 0.0, color)
	_store_side(map, "Residence stair store door header", right, opening_start, opening_end, door_height, color)
	_store_side(map, "Residence stair store east return", right, opening_end, last, 0.0, color)
	map.box("Residence stair store rear wall", Vector3(-27.0, 1.46, last), Vector3(1.26, 2.92, 0.13),
		color, true, &"matte_plaster")
	map.door("dorm_under_stair_store", Vector3(right, door_height * 0.5, (opening_start + opening_end) * 0.5),
		Vector3(0.115, door_height, opening_end - opening_start), false, false)
	map.box("Linen cupboard brass plate", Vector3(right + 0.074, 1.69, 4.64),
		Vector3(0.019, 0.12, 0.28), DARK_METAL, false, &"painted_metal")
	map.sign_text("LINEN", Vector3(right + 0.093, 1.69, 4.64), PI / 2.0, 0.0027, false, &"cream")
	var wood := Color("#746049")
	map.box("Linen store upper shelf", Vector3(-27.05, 1.65, 4.69), Vector3(0.98, 0.048, 0.42), wood, true, &"oak")
	map.box("Linen store lower shelf", Vector3(-27.05, 1.13, 4.69), Vector3(0.98, 0.048, 0.42), wood, true, &"oak")
	for y: float in [1.19, 1.71]:
		for x: float in [-27.26, -26.91]:
			map.box("Folded linen", Vector3(x, y, 4.68), Vector3(0.27, 0.083, 0.29), Color("#aa9d80"), false, &"fabric")


static func _store_side(map, label: String, x: float, start: float, end: float, low: float, color: Color) -> void:
	const WIDTH := 0.13
	var start_top := maxf(0.04, (start + 2.0) * 3.2 / 7.0 - 0.135)
	var end_top := maxf(0.04, (end + 2.0) * 3.2 / 7.0 - 0.135)
	var points := PackedVector3Array()
	for edge: float in [-WIDTH * 0.5, WIDTH * 0.5]:
		points.append_array(PackedVector3Array([
			Vector3(edge, low, start), Vector3(edge, low, end),
			Vector3(edge, end_top, end), Vector3(edge, start_top, start),
		]))
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	for face in [[3, 2, 1, 0], [4, 5, 6, 7], [1, 5, 4, 0], [3, 7, 6, 2], [4, 7, 3, 0], [2, 6, 5, 1]]:
		for vertex in [face[0], face[1], face[2], face[0], face[2], face[3]]:
			surface.add_vertex(points[vertex])
	surface.generate_normals()
	var body := StaticBody3D.new()
	body.name = label
	body.position.x = x
	body.collision_layer = map.GEOMETRY
	body.collision_mask = 0
	var collider := CollisionShape3D.new()
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	collider.shape = shape
	body.add_child(collider)
	var panel := MeshInstance3D.new()
	panel.mesh = surface.commit()
	panel.material_override = map.finish_material(&"matte_plaster", color)
	body.add_child(panel)
	map.add_child(body, true)


static func guard(map, label: String, base: Vector3, length: float, height: float, yaw: float, style: Style,
		bays: int) -> void:
	var wood: Color = WOOD_COLOR[style]
	var molding: Color = MOLDING[style]
	var wall := _wall(map, label, base, Vector3(length, height, 0.14), yaw, style)
	var low := -height * 0.5
	_panel_faces(map, wall, length, low, 0.14, height - 0.11, bays, wood, molding)
	_part(map, wall, "Guard coping", Vector3(0, height * 0.5 - 0.018, 0), Vector3(length + 0.08, 0.045, 0.235), molding)
	_part(map, wall, "Coping lower bead", Vector3(0, height * 0.5 - 0.053, 0), Vector3(length + 0.045, 0.025, 0.195), wood)
	_part(map, wall, "Coped crown", Vector3(0, height * 0.5 + 0.012, 0), Vector3(length + 0.058, 0.021, 0.209), molding.lightened(0.10))


static func end_wall(map, label: String, base: Vector3, size: Vector3, yaw: float, style: Style) -> void:
	var wall := _wall(map, label, base, size, yaw, style)
	var wood: Color = WOOD_COLOR[style]
	var molding: Color = MOLDING[style]
	_panel_faces(map, wall, size.x, -size.y * 0.5, size.z, 1.13, 3, wood, molding)
	for side: float in [-1.0, 1.0]:
		_part(map, wall, "Wall cornice", Vector3(0, size.y * 0.5 - 0.135, side * size.z * 0.51),
			Vector3(size.x, 0.105, 0.072), molding)
		_part(map, wall, "Cornice bead", Vector3(0, size.y * 0.5 - 0.211, side * size.z * 0.52),
			Vector3(size.x, 0.029, 0.05), wood)
		for edge: float in [-1.0, 1.0]:
			var x := edge * (size.x * 0.5 - 0.11)
			_part(map, wall, "Pilaster face", Vector3(x, 0.08, side * size.z * 0.55),
				Vector3(0.119, size.y - 0.28, 0.073), molding)
			for flute: int in [-1, 0, 1]:
				_part(map, wall, "Pilaster fluting", Vector3(x + flute * 0.027, 0.13, side * (size.z * 0.55 + 0.043)),
					Vector3(0.011, size.y - 0.66, 0.009), wood)
		_medallion(map, wall, Vector3(0, 0.48, side * (size.z * 0.5 + 0.05)), side, 0.23, wood)


static func portal(map, label: String, base: Vector3, width: float, clear_height: float, style: Style) -> void:
	var mount := Node3D.new()
	mount.name = label
	mount.position = base
	map.add_child(mount, true)
	var wood: Color = WOOD_COLOR[style]
	var molding: Color = MOLDING[style]
	for side: float in [-1.0, 1.0]:
		for end: float in [-1.0, 1.0]:
			var x := end * (width * 0.5 + 0.109)
			_part(map, mount, "Built-up door pilaster", Vector3(x, clear_height * 0.5, side * 0.159),
				Vector3(0.169, clear_height, 0.091), wood)
			for bead: int in [-1, 0, 1]:
				_part(map, mount, "Pilaster reeding", Vector3(x + bead * 0.036, clear_height * 0.53, side * 0.207),
					Vector3(0.011, clear_height - 0.37, 0.013), molding)
			for height: float in [0.12, clear_height - 0.13]:
				_part(map, mount, "Pilaster plinth", Vector3(x, height, side * 0.167),
					Vector3(0.192, 0.126, 0.105), molding)
		_part(map, mount, "Carved lintel", Vector3(0, clear_height + 0.092, side * 0.153),
			Vector3(width + 0.44, 0.149, 0.111), wood)
		_part(map, mount, "Pediment crown", Vector3(0, clear_height + 0.175, side * 0.160),
			Vector3(width + 0.53, 0.030, 0.145), molding)
		_part(map, mount, "Pediment upper step", Vector3(0, clear_height + 0.25, side * 0.145),
			Vector3(width * 0.64, 0.13, 0.102), wood)
		_medallion(map, mount, Vector3(0, clear_height + 0.245, side * 0.22), side, 0.091, molding)


static func _panel_faces(map, parent: Node3D, length: float, low: float, depth: float, height: float, bays: int,
		wood: Color, molding: Color) -> void:
	var bay := (length - 0.085) / bays
	for side: float in [-1.0, 1.0]:
		var face := side * depth * 0.5
		_part(map, parent, "Wainscot backing", Vector3(0, low + height * 0.5, face + side * 0.009),
			Vector3(length, height, 0.022), wood)
		_part(map, parent, "Dado cap", Vector3(0, low + height + 0.015, face + side * 0.023),
			Vector3(length + 0.025, 0.043, 0.060), molding)
		_part(map, parent, "Base molding", Vector3(0, low + 0.039, face + side * 0.024),
			Vector3(length, 0.075, 0.045), molding)
		for i in range(bays):
			var x := (i + 0.5 - bays * 0.5) * bay
			var y := low + height * 0.55
			var frame_size := Vector2(bay - 0.079, height - 0.25)
			var recess := Vector3(x, y, face + side * 0.021)
			_part(map, parent, "Shadow in panel recess", recess,
				Vector3(frame_size.x, frame_size.y, 0.013), wood.darkened(0.20))
			_part(map, parent, "Raised timber panel", recess + Vector3.BACK * side * 0.012,
				Vector3(frame_size.x - 0.063, frame_size.y - 0.069, 0.017), wood.lightened(0.067))
			for edge: float in [-1.0, 1.0]:
				var frame_face := face + side * 0.036
				_part(map, parent, "Panel frame bead", Vector3(x + edge * frame_size.x * 0.5, y, frame_face),
					Vector3(0.029, frame_size.y + 0.027, 0.026), molding)
				_part(map, parent, "Panel frame bead", Vector3(x, y + edge * frame_size.y * 0.5, frame_face),
					Vector3(frame_size.x + 0.027, 0.027, 0.028), molding)


static func _medallion(map, parent: Node3D, at: Vector3, side: float, radius: float, backing: Color) -> void:
	_disc(map, parent, "Cartouche surround", at, radius, backing)
	_disc(map, parent, "Cast bronze inset", at + Vector3.BACK * side * 0.019, radius * 0.80, DARK_METAL)
	for i in range(8):
		var angle := i * TAU / 8
		var petal := Vector3(cos(angle), sin(angle), 0) * radius * 0.43
		_disc(map, parent, "Cast bronze petal", at + petal + Vector3.BACK * side * 0.043, radius * 0.133, METAL)
	_disc(map, parent, "Cast bronze boss", at + Vector3.BACK * side * 0.049, radius * 0.22, METAL.lightened(0.16))


static func _disc(map, parent: Node3D, label: String, at: Vector3, radius: float, color: Color) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius * 0.93
	mesh.height = 0.028
	mesh.radial_segments = 18
	mesh.rings = 0
	var piece := MeshInstance3D.new()
	piece.name = label
	piece.mesh = mesh
	piece.material_override = map.finish_material(&"painted_metal", color)
	piece.position = at
	piece.rotation.x = PI / 2.0
	parent.add_child(piece, true)


static func _wall(map, label: String, base: Vector3, size: Vector3, yaw: float, style: Style) -> StaticBody3D:
	var finish := &"plaster" if style == Style.ACADEMIC else &"oak"
	var body: StaticBody3D = map.box(label, base + Vector3.UP * (size.y * 0.5), size, WALL_COLOR[style], true, finish)
	body.rotation.y = yaw
	return body


static func _part(map, parent: Node3D, label: String, at: Vector3, size: Vector3, color: Color) -> void:
	map._mesh_box(label, at, size, color, parent, &"oak")
