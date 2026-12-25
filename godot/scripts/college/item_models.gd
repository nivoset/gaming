extends RefCounted

const GREEN := Color("#244638")
const DARK_GREEN := Color("#172f27")
const IVORY := Color("#e9dfc4")
const PAPER := Color("#f1e8d0")
const MAROON := Color("#713445")
const WOOD := Color("#684832")
const WOOD_LIGHT := Color("#8b6747")
const INK := Color("#28251f")
const GOLD := Color("#c3a45d")


static func decorate(body: StaticBody3D, kind: String) -> void:
	if kind == "exit":
		return
	if kind != "docket":
		body.get_child(1).hide()
	var mount := Node3D.new()
	var shape := (body.get_child(0) as CollisionShape3D).shape as BoxShape3D
	body.add_child(mount)
	mount.position.y = -shape.size.y * 0.5

	match kind:
		"notice":
			_notice(mount)
		"docket":
			mount.position.y = shape.size.y * 0.5
			_docket(mount)
		"record_copy":
			_packet(mount)
		"mascot":
			mount.add_child(mascot_visual())
			mount.rotation.y = PI
		"diploma":
			_diploma(mount)
		"podium":
			_podium(mount)
		"prop_table":
			_table(mount)


static func mascot_visual() -> Node3D:
	var root := Node3D.new()
	# Friendly cardboard owl, 0.75 m wide and 1.1 m high, grounded at y=0.
	_box(root, Vector3(0, 0.45, 0), Vector3(0.62, 0.84, 0.18), MAROON)
	_box(root, Vector3(0, 0.47, -0.105), Vector3(0.54, 0.70, 0.035), IVORY)
	_box(root, Vector3(-0.28, 0.99, 0), Vector3(0.18, 0.22, 0.18), MAROON)
	_box(root, Vector3(0.28, 0.99, 0), Vector3(0.18, 0.22, 0.18), MAROON)
	_box(root, Vector3(-0.12, 0.68, -0.137), Vector3(0.14, 0.14, 0.05), DARK_GREEN)
	_box(root, Vector3(0.12, 0.68, -0.137), Vector3(0.14, 0.14, 0.05), DARK_GREEN)
	_box(root, Vector3(-0.12, 0.68, -0.17), Vector3(0.055, 0.055, 0.025), GOLD)
	_box(root, Vector3(0.12, 0.68, -0.17), Vector3(0.055, 0.055, 0.025), GOLD)
	_box(root, Vector3(0, 0.55, -0.16), Vector3(0.12, 0.09, 0.07), GOLD)
	_box(root, Vector3(-0.34, 0.35, -0.01), Vector3(0.12, 0.44, 0.12), MAROON)
	_box(root, Vector3(0.34, 0.35, -0.01), Vector3(0.12, 0.44, 0.12), MAROON)
	_box(root, Vector3(0, 0.055, 0), Vector3(0.75, 0.11, 0.28), WOOD)
	_box(root, Vector3(0, 0.12, -0.16), Vector3(0.62, 0.09, 0.035), GOLD)
	return root


static func _notice(parent: Node3D) -> void:
	# Upright framed exam schedule on a compact stand.
	_box(parent, Vector3(0, 0.10, 0), Vector3(0.78, 0.12, 0.55), WOOD)
	_box(parent, Vector3(0, 0.24, -0.17), Vector3(0.12, 0.34, 0.12), WOOD)
	_box(parent, Vector3(0, 0.58, -0.19), Vector3(0.68, 0.86, 0.07), WOOD)
	_box(parent, Vector3(0, 0.58, -0.145), Vector3(0.58, 0.76, 0.025), PAPER)
	_box(parent, Vector3(0, 0.86, -0.125), Vector3(0.40, 0.045, 0.02), GREEN)
	for i in range(4):
		_box(parent, Vector3(0, 0.70 - i * 0.115, -0.124), Vector3(0.42, 0.018, 0.018), INK)
	_box(parent, Vector3(0, 1.00, -0.125), Vector3(0.32, 0.055, 0.02), MAROON)


static func _docket(parent: Node3D) -> void:
	# Cream mimeograph work order, blue mimeograph rules and a maroon routing stamp.
	_box(parent, Vector3(0, 0.04, 0), Vector3(0.62, 0.045, 0.82), PAPER)
	_box(parent, Vector3(-0.16, 0.068, -0.25), Vector3(0.26, 0.025, 0.07), GREEN)
	for i in range(5):
		_box(parent, Vector3(-0.04, 0.068, -0.08 + i * 0.105), Vector3(0.38, 0.012, 0.014), INK)
	_box(parent, Vector3(0.17, 0.079, 0.27), Vector3(0.18, 0.025, 0.12), MAROON)
	_box(parent, Vector3(0, 0.0, 0.37), Vector3(0.60, 0.035, 0.035), IVORY)


static func _packet(parent: Node3D) -> void:
	_box(parent, Vector3(0, 0.031, 0), Vector3(0.47, 0.062, 0.35), PAPER)
	_box(parent, Vector3(0.01, 0.08, 0.01), Vector3(0.44, 0.035, 0.34), PAPER)
	_box(parent, Vector3(0, 0.103, 0), Vector3(0.12, 0.012, 0.35), MAROON)
	_box(parent, Vector3(0, 0.11, -0.11), Vector3(0.23, 0.012, 0.07), IVORY)


static func _diploma(parent: Node3D) -> void:
	# Rolled ivory certificate with maroon ribbon and small seal.
	_cylinder(parent, Vector3(0, 0.05, 0), 0.095, 0.48, IVORY, Vector3(0, 0, PI / 2))
	_cylinder(parent, Vector3(-0.25, 0.05, 0), 0.10, 0.035, PAPER, Vector3(0, 0, PI / 2))
	_cylinder(parent, Vector3(0.25, 0.05, 0), 0.10, 0.035, PAPER, Vector3(0, 0, PI / 2))
	_box(parent, Vector3(0, 0.15, 0), Vector3(0.10, 0.025, 0.10), MAROON)
	_box(parent, Vector3(0, 0.17, 0), Vector3(0.045, 0.012, 0.045), GOLD)


static func _podium(parent: Node3D) -> void:
	_box(parent, Vector3(0, 0.043, 0), Vector3(0.84, 0.086, 0.64), WOOD)
	for side: float in [-1.0, 1.0]:
		_box(parent, Vector3(side * 0.316, 0.45, 0), Vector3(0.064, 0.79, 0.49), WOOD)
	_box(parent, Vector3(0, 0.48, 0.24), Vector3(0.62, 0.76, 0.060), WOOD_LIGHT)
	_box(parent, Vector3(0, 0.18, -0.045), Vector3(0.60, 0.039, 0.41), WOOD)
	_box(parent, Vector3(0, 0.904, 0), Vector3(0.86, 0.07, 0.66), WOOD_LIGHT).rotation.x = -0.078
	_box(parent, Vector3(0, 0.933, -0.294), Vector3(0.82, 0.033, 0.026), WOOD)
	var crest_axis := Vector3(PI / 2.0, 0, 0)
	_cylinder(parent, Vector3(0, 0.57, 0.273), 0.132, 0.013, GOLD, crest_axis)
	_cylinder(parent, Vector3(0, 0.57, 0.282), 0.104, 0.012, MAROON, crest_axis)
	_box(parent, Vector3(0, 0.57, 0.291), Vector3(0.091, 0.061, 0.011), GOLD)

	_lectern_microphone(parent)


static func _lectern_microphone(parent: Node3D) -> void:
	var stem := Color("#33322e")
	var zinc := Color("#aaa9a0")
	var grille := Color("#868780")
	_cylinder(parent, Vector3(0.23, 0.948, 0.14), 0.047, 0.018, stem)
	_cylinder(parent, Vector3(0.23, 1.054, 0.14), 0.009, 0.205, stem)
	# The silver wired dynamic capsule points back toward the speaker.
	var tail := Vector3(0.23, 1.148, 0.163)
	var capsule := Vector3(0.23, 1.205, 0.020)
	_mic_rod(parent, tail, capsule, 0.019, zinc)
	_cylinder(parent, capsule, 0.023, 0.016, stem, Vector3(1.18, 0.0, 0.0))
	var mesh := SphereMesh.new()
	mesh.radius = 0.028
	mesh.height = 0.050
	mesh.radial_segments = 16
	mesh.rings = 8
	var head := MeshInstance3D.new()
	head.name = "Rounded microphone grille"
	head.mesh = mesh
	head.material_override = _material(grille)
	head.position = capsule + Vector3(0.0, 0.009, -0.017)
	head.rotation.x = 1.18
	parent.add_child(head)
	var lead := [tail, Vector3(0.23, 1.140, 0.196), Vector3(0.24, 1.106, 0.206),
		Vector3(0.25, 1.03, 0.18), Vector3(0.26, 0.953, 0.175), Vector3(0.37, 0.949, 0.13),
		Vector3(0.435, 0.930, 0.053), Vector3(0.436, 0.835, 0.020),
		Vector3(0.37, 0.77, 0.011), Vector3(0.361, 0.08, 0.015),
		Vector3(0.45, 0.018, 0.1), Vector3(0.55, 0.006, 0.28)]
	for i in range(lead.size() - 1):
		_mic_rod(parent, lead[i], lead[i + 1], 0.0032, stem)


static func _mic_rod(parent: Node3D, from: Vector3, to: Vector3, radius: float, tint: Color) -> void:
	var rod := _cylinder(parent, (from + to) * 0.5, radius, from.distance_to(to), tint)
	rod.quaternion = Quaternion(Vector3.UP, (to - from).normalized())


static func _table(parent: Node3D) -> void:
	_box(parent, Vector3(0, 0.516, 0), Vector3(0.95, 0.048, 0.72), WOOD_LIGHT)
	_box(parent, Vector3(0, 0.456, 0), Vector3(0.89, 0.075, 0.63), WOOD)
	_box(parent, Vector3(0, 0.132, 0), Vector3(0.85, 0.049, 0.60), WOOD)
	for x in [-0.36, 0.36]:
		for z in [-0.25, 0.25]:
			_box(parent, Vector3(x, 0.23, z), Vector3(0.079, 0.46, 0.079), WOOD)


static func _box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	node.material_override = _material(color)
	parent.add_child(node)
	return node


static func _cylinder(parent: Node3D, pos: Vector3, radius: float, height: float, color: Color, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	node.rotation = rotation
	node.material_override = _material(color)
	parent.add_child(node)
	return node


static func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material
