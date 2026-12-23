extends Node3D
## Lightweight first-person-range venue figure. The parent owns collision and navigation.

const BODY := Color("#d7bfa0")
const DARK := Color("#343a35")
const GOLD := Color("#b99660")
const COMPLEXIONS := [Color("#bd9376"), Color("#d1a58a"), Color("#90694f"), Color("#d5b293")]

var role: StringName = &"guest"
var _coat: StandardMaterial3D
var _skin: StandardMaterial3D
var _head: Node3D
var _left_arm: Node3D
var _right_arm: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _alert_mark: MeshInstance3D
var _phase := 0.0
var _variant := 0


func setup(figure_role: StringName, jacket: Color, variant: int = 0) -> void:
	role = figure_role
	_variant = variant
	_coat = _mat(jacket)
	_skin = _mat(COMPLEXIONS[posmod(variant, COMPLEXIONS.size())])
	_build()


func pose(delta: float, speed: float, turning: float) -> void:
	_phase += delta * (4.8 if speed > 0.15 else 1.4)
	var stride := clampf(speed / 1.8, 0.0, 1.0) * 0.36
	var swing := sin(_phase) * stride
	_left_leg.rotation.x = swing
	_right_leg.rotation.x = -swing
	_left_arm.rotation.x = -swing * 0.62 - turning * 0.08
	_right_arm.rotation.x = swing * 0.62 + turning * 0.08
	_head.rotation.y = sin(_phase * 0.31 + _variant) * 0.035 - turning * 0.08
	rotation.z = sin(_phase * 2.0) * stride * 0.025


func set_alert(level: float) -> void:
	if is_instance_valid(_alert_mark):
		_alert_mark.visible = level > 0.28
		_alert_mark.scale = Vector3.ONE * (0.85 + clampf(level, 0.0, 1.0) * 0.3)


func eye_height() -> float:
	return (_head.position.y + 0.021) * _head.get_parent_node_3d().scale.y


func _build() -> void:
	var scale_height := 1.0
	var shoulder := 0.38
	var waist := 0.29
	var head_scale := Vector3(0.248, 0.29, 0.236)
	match role:
		&"security":
			scale_height = 1.04
			shoulder = 0.43
			waist = 0.31
			head_scale = Vector3(0.251, 0.277, 0.235)
		&"groundskeeper":
			scale_height = 0.98
			shoulder = 0.37
			waist = 0.32
			head_scale = Vector3(0.263, 0.276, 0.246)
		&"host":
			scale_height = 1.07
			shoulder = 0.34
			waist = 0.25
			head_scale = Vector3(0.229, 0.281, 0.218)
		&"guest":
			scale_height = 0.94 if _variant % 3 == 0 else 1.0
			shoulder = 0.39
			waist = 0.3
			head_scale = Vector3(0.243, 0.284, 0.231)
	var rig := Node3D.new()
	rig.name = "FigureRig"
	rig.scale = Vector3(scale_height, scale_height * 0.87, scale_height)
	add_child(rig)
	_box(rig, "Trouser waist", Vector3(0, 0.795, 0), Vector3(waist * 1.36, 0.23, 0.24), _mat(DARK))
	_tapered(rig, "Jacket", Vector3(0, 1.16, 0), shoulder * 0.83, waist * 0.73, 0.71, 0.51, _coat)
	_capsule(rig, "Neck", Vector3(0, 1.627, -0.005), Vector3(0.128, 0.24, 0.128), _skin)
	_box(rig, "Collar", Vector3(0, 1.562, -0.015), Vector3(0.177, 0.09, 0.165), _mat(BODY))
	_head = Node3D.new()
	_head.name = "Head"
	_head.position = Vector3(0, 1.78, 0)
	rig.add_child(_head)
	_sphere(_head, "Face", Vector3.ZERO, head_scale, _skin)
	_sphere(_head, "Nose", Vector3(0, -0.018, -head_scale.z * 0.495), Vector3(0.054, 0.055, 0.054), _skin)
	for side in [-1, 1]:
		_sphere(_head, "Eye", Vector3(side * 0.045, 0.024, -head_scale.z * 0.455), Vector3(0.026, 0.017, 0.014), _mat(DARK))
		_sphere(_head, "Ear", Vector3(side * 0.114, 0, 0.012), Vector3(0.034, 0.072, 0.043), _skin)
	var hair_color := Color("#51463a") if _variant % 2 == 0 else Color("#2f3937")
	_sphere(_head, "Hair", Vector3(0, 0.082, 0.034), Vector3(head_scale.x * 1.11, 0.153, head_scale.z * 0.87), _mat(hair_color))
	if role == &"security":
		_tapered(_head, "Service cap crown", Vector3(0, 0.148, 0.016), 0.143, 0.132, 0.108, 0.88, _mat(DARK))
		_box(_head, "Cap brim", Vector3(0, 0.103, -0.113), Vector3(0.263, 0.029, 0.135), _mat(DARK))
		_box(rig, "Badge", Vector3(0.22, 1.31, -0.16), Vector3(0.08, 0.11, 0.025), _mat(GOLD))
		_box(rig, "Uniform back yoke", Vector3(0, 1.39, 0.149), Vector3(0.41, 0.11, 0.043), _mat(Color("#c5b58c")))
	elif role == &"groundskeeper":
		_sphere(_head, "Canvas work cap", Vector3(0.011, 0.122, 0.007), Vector3(0.331, 0.144, 0.271), _mat(GOLD))
		_box(_head, "Canvas cap peak", Vector3(0.035, 0.086, -0.12), Vector3(0.19, 0.036, 0.124), _mat(GOLD))
		_box(rig, "Apron", Vector3(0, 1.0, -0.165), Vector3(0.34, 0.5, 0.035), _mat(Color("#59664c")))
		var strap := _box(rig, "Apron back strap", Vector3(0, 1.22, 0.137), Vector3(0.104, 0.56, 0.034), _mat(GOLD))
		strap.rotation.z = 0.57
	elif role == &"host":
		_box(rig, "Fitted waistcoat", Vector3(0, 1.18, -0.129), Vector3(0.27, 0.54, 0.055), _mat(Color("#eee0c4")))
		_box(rig, "Tie", Vector3(0, 1.33, -0.166), Vector3(0.06, 0.23, 0.03), _mat(Color("#8a493d")))
		for side in [-1, 1]:
			_box(rig, "Coat tail", Vector3(side * 0.111, 0.74, 0.132), Vector3(0.211, 0.26, 0.082), _coat)
	elif _variant % 3 == 0:
		_tapered(rig, "A-line skirt", Vector3(0, 0.743, 0), 0.216, 0.322, 0.48, 0.68, _coat)
	_add_arm(rig, true, shoulder)
	_add_arm(rig, false, shoulder)
	_add_leg(rig, true)
	_add_leg(rig, false)
	# Stable sockets let role accessories attach without guessing mesh transforms.
	_socket("SocketHead", Vector3(0, 0.16, 0), _head)
	_socket("SocketBack", Vector3(0, 1.18, 0.17), rig)
	_alert_mark = _sphere(rig, "AlertMark", Vector3(0, 2.18, 0), Vector3(0.08, 0.08, 0.08), _mat(Color("#df674d")))
	_alert_mark.visible = false


func _add_arm(parent: Node3D, left: bool, shoulder: float) -> void:
	var side := -1.0 if left else 1.0
	var pivot := Node3D.new()
	pivot.name = "LeftArmPivot" if left else "RightArmPivot"
	pivot.position = Vector3(side * shoulder * 0.82, 1.42, 0)
	parent.add_child(pivot)
	if left:
		_left_arm = pivot
	else:
		_right_arm = pivot
	_capsule(pivot, "Sleeve", Vector3(0, -0.21, 0), Vector3(0.154, 0.43, 0.141), _coat)
	_capsule(pivot, "Forearm", Vector3(0, -0.492, 0), Vector3(0.121, 0.34, 0.126), _coat)
	_box(pivot, "Cuff", Vector3(0, -0.625, 0), Vector3(0.113, 0.058, 0.112), _mat(BODY))
	_sphere(pivot, "Hand", Vector3(0, -0.684, -0.015), Vector3(0.101, 0.131, 0.079), _skin)
	_socket("SocketHandL" if left else "SocketHandR", Vector3(0, -0.684, -0.052), pivot)


func _add_leg(parent: Node3D, left: bool) -> void:
	var pivot := Node3D.new()
	pivot.name = "LeftLegPivot" if left else "RightLegPivot"
	pivot.position = Vector3(-0.14 if left else 0.14, 0.78, 0)
	parent.add_child(pivot)
	if left:
		_left_leg = pivot
	else:
		_right_leg = pivot
	_capsule(pivot, "Leg", Vector3(0, -0.353, 0), Vector3(0.191, 0.71, 0.204), _mat(DARK))
	_box(pivot, "Foot", Vector3(0, -0.729, -0.057), Vector3(0.162, 0.101, 0.266), _mat(DARK))


func _socket(socket_name: String, at: Vector3, parent: Node3D = null) -> void:
	var socket := Node3D.new()
	socket.name = socket_name
	socket.position = at
	(parent if parent != null else self).add_child(socket)


func _box(parent: Node3D, label: String, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = material
	node.position = at
	parent.add_child(node)
	return node


func _capsule(parent: Node3D, label: String, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = size.x * 0.5
	mesh.height = size.y
	mesh.radial_segments = 12
	mesh.rings = 4
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = material
	node.position = at
	node.scale = Vector3(1.0, 1.0, size.z / maxf(0.001, size.x))
	parent.add_child(node)
	return node


func _sphere(parent: Node3D, label: String, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 12
	mesh.rings = 7
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = material
	node.position = at
	node.scale = size
	parent.add_child(node)
	return node


func _tapered(parent: Node3D, label: String, at: Vector3, top: float, bottom: float, height: float, depth_scale: float, material: Material) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 10
	var shape := MeshInstance3D.new()
	shape.name = label
	shape.mesh = mesh
	shape.material_override = material
	shape.position = at
	shape.scale.z = depth_scale
	parent.add_child(shape)
	return shape


func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	return material
