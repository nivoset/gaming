class_name VenueCostume
extends RefCounted
## Static costume accents for VenueFigure. Adds visual meshes only; the figure
## keeps ownership of its collision, animation and role proportions.

const DARK := Color("#343a35")
const MID := Color("#657064")
const LIGHT := Color("#d8d0bd")
const OCHRE := Color("#aa8957")
const RUST := Color("#765145")


static func apply(figure: Node3D, role: StringName, variant: int = 0) -> Node3D:
	# Replace synchronously so repeated setup never leaves duplicate headwear or duplicate names.
	for previous in figure.find_children("CostumeBodyAccents", "Node3D", true, false):
		previous.free()
	for previous in figure.find_children("CostumeHeadAccents", "Node3D", true, false):
		previous.free()

	var rig := figure.get_node_or_null("FigureRig") as Node3D
	var body_parent := figure if rig == null else rig
	var body := Node3D.new()
	body.name = "CostumeBodyAccents"
	body_parent.add_child(body)
	var head_socket := _find_head_socket(figure)
	var head := Node3D.new()
	head.name = "CostumeHeadAccents"
	head_socket.add_child(head)
	match role:
		&"security":
			_security(body)
		&"groundskeeper":
			_groundskeeper(body)
		&"host":
			_host(body)
		&"guest":
			_guest(body, head, variant)
		_:
			push_warning("Unknown venue costume role: %s" % role)
	return body


static func _security(parent: Node3D) -> void:
	# VenueFigure already supplies the cap and badge; pale lapel bars sharpen the uniform in monochrome.
	_box(parent, "Security left lapel", Vector3(-0.105, 1.38, -0.164), Vector3(0.095, 0.32, 0.035), LIGHT, Vector3(0, 0, -0.3))
	_box(parent, "Security right lapel", Vector3(0.105, 1.38, -0.164), Vector3(0.095, 0.32, 0.035), LIGHT, Vector3(0, 0, 0.3))
	_box(parent, "Security name plate", Vector3(0.22, 1.3, -0.177), Vector3(0.1, 0.055, 0.025), OCHRE)


static func _groundskeeper(parent: Node3D) -> void:
	# VenueFigure supplies the work cap and apron; strap, pockets and belt build a broad workwear block.
	_box(parent, "Garden cross strap", Vector3(-0.02, 1.34, -0.213), Vector3(0.085, 0.56, 0.04), OCHRE, Vector3(0, 0, -0.48))
	_box(parent, "Garden pocket left", Vector3(-0.105, 1.02, -0.22), Vector3(0.12, 0.12, 0.045), DARK)
	_box(parent, "Garden pocket right", Vector3(0.105, 1.02, -0.22), Vector3(0.12, 0.12, 0.045), DARK)
	_box(parent, "Garden belt", Vector3(0, 0.87, -0.17), Vector3(0.43, 0.09, 0.035), DARK)
	_box(parent, "Garden belt buckle", Vector3(0, 0.87, -0.195), Vector3(0.09, 0.075, 0.025), OCHRE)


static func _host(parent: Node3D) -> void:
	# VenueFigure supplies the waistcoat and tie; broad pale lapels distinguish formal staff at distance.
	_box(parent, "Host left lapel", Vector3(-0.115, 1.38, -0.183), Vector3(0.17, 0.42, 0.045), LIGHT, Vector3(0, 0, -0.29))
	_box(parent, "Host right lapel", Vector3(0.115, 1.38, -0.183), Vector3(0.17, 0.42, 0.045), LIGHT, Vector3(0, 0, 0.29))
	_box(parent, "Host pocket square", Vector3(0.19, 1.32, -0.187), Vector3(0.1, 0.085, 0.035), LIGHT)


static func _guest(parent: Node3D, head: Node3D, variant: int) -> void:
	match posmod(variant, 3):
		0:
			# Pillbox and short veil: a compact, high 1960s evening profile.
			_box(head, "Guest pillbox crown", Vector3(0, 0.01, 0.015), Vector3(0.29, 0.1, 0.27), MID)
			_box(head, "Guest pillbox band", Vector3(0, -0.045, -0.105), Vector3(0.33, 0.045, 0.18), MID)
			_box(head, "Guest veil", Vector3(0, -0.15, 0.105), Vector3(0.24, 0.2, 0.025), LIGHT)
			_box(parent, "Guest brooch", Vector3(0.16, 1.38, -0.179), Vector3(0.085, 0.085, 0.035), OCHRE)
		1:
			# A raised scarf knot and wide collar make the alternate guest distinct without a hand prop.
			_capsule(parent, "Guest scarf collar", Vector3(0, 1.55, -0.03), Vector3(0.28, 0.17, 0.29), RUST)
			_box(parent, "Guest scarf point", Vector3(0, 1.38, -0.205), Vector3(0.13, 0.22, 0.04), RUST, Vector3(0, 0, 0.08))
			_box(head, "Guest hair roll", Vector3(0, -0.09, 0.04), Vector3(0.32, 0.1, 0.28), DARK)
		2:
			# Bowler cap and slim striped waistcoat suit a male eveningwear variant.
			_capsule(head, "Guest bowler crown", Vector3(0, 0.034, 0), Vector3(0.251, 0.145, 0.215), DARK)
			_box(head, "Guest bowler brim", Vector3(0, -0.022, 0), Vector3(0.34, 0.029, 0.30), DARK)
			_box(parent, "Guest waistcoat", Vector3(0, 1.15, -0.15), Vector3(0.26, 0.56, 0.035), LIGHT)
			for y in [1.31, 1.17, 1.03]:
				_box(parent, "Guest waistcoat button", Vector3(0, y, -0.174), Vector3(0.035, 0.035, 0.02), DARK)


static func _find_head_socket(figure: Node3D) -> Node3D:
	var socket := figure.find_child("SocketHead", true, false) as Node3D
	if socket != null:
		return socket
	# Fallback for simplified figures. New VenueFigure models should own this under the moving head.
	var fallback := Node3D.new()
	fallback.name = "SocketHead"
	fallback.position = Vector3(0, 1.78, 0)
	var rig := figure.get_node_or_null("FigureRig") as Node3D
	(rig if rig != null else figure).add_child(fallback)
	return fallback


static func _box(parent: Node3D, label: String, at: Vector3, size: Vector3, color: Color, rotation := Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = _material(color)
	node.position = at
	node.rotation = rotation
	parent.add_child(node)
	return node


static func _capsule(parent: Node3D, label: String, at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = size.x * 0.5
	mesh.height = size.y
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = _material(color)
	node.position = at
	node.scale = Vector3(1.0, 1.0, size.z / maxf(0.001, size.x))
	parent.add_child(node)
	return node


static func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	return material
