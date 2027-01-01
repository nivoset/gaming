extends RefCounted

# Coordinates are local to the top of a desk. The stand stays solid after collection.
const IVORY := Color("#f2e5bf")
const BRASS := Color("#cc9a46")
const INK := Color("#233e3b")
const RED := Color("#993c32")


static func _part(parent: Node3D, mesh: PrimitiveMesh, p: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var finish := StandardMaterial3D.new()
	finish.albedo_color = color
	finish.roughness = 0.84
	if color == BRASS:
		finish.metallic = 0.38
		finish.roughness = 0.48
	node.mesh = mesh
	node.material_override = finish
	node.position = p
	parent.add_child(node)
	return node


static func _box(parent: Node3D, p: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _part(parent, mesh, p, color)


static func _disc(parent: Node3D, p: Vector3, radius: float, height: float, color: Color) -> void:
	var mesh := CylinderMesh.new()
	mesh.height = height
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	_part(parent, mesh, p, color)


static func _ring(parent: Node3D, p: Vector3, radius: float, width: float) -> void:
	var ring := TorusMesh.new()
	ring.inner_radius = radius - width
	ring.outer_radius = radius
	_part(parent, ring, p, BRASS)


static func _sheet(root: Node3D, ledger: bool) -> void:
	_box(root, Vector3(0,0.008,0), Vector3(0.35,0.016,0.25), IVORY)
	_box(root, Vector3(-0.04,0.017,-0.083), Vector3(0.21,0.002,0.018), INK)
	for i in (7 if ledger else 4):
		_box(root, Vector3(-0.04,0.017,-0.05+i*0.023), Vector3(0.21,0.002,0.004), INK)
	if ledger:
		for x: float in [-0.088,0.028,0.071]:
			_box(root,Vector3(x,0.018,0.018),Vector3(0.003,0.002,0.177),RED)
	else:
		_box(root, Vector3(0.117,0.018,0), Vector3(0.037,0.004,0.25), RED)
		_disc(root,Vector3(0.117,0.022,0.035),0.042,0.012,RED)
		_ring(root, Vector3(0.117,0.029,0.035),0.028,0.006)


static func build(stand: Node3D, kind: String, height: float) -> void:
	var root := Node3D.new()
	root.name = "Pickup"
	stand.add_child(root)
	root.position.y = height
	root.rotation.y = -0.18
	match kind:
		"Spare invitation", "Ledger page":
			_sheet(root, kind == "Ledger page")
		"Shift tag":
			_box(root,Vector3(0,0.014,0),Vector3(0.22,0.028,0.114),INK)
			_box(root,Vector3(0.018,0.03,0),Vector3(0.15,0.005,0.084),BRASS)
			_ring(root,Vector3(-0.134,0.014,0),0.06,0.012)
			for x: float in [-0.025,0.017,0.059]:
				_box(root,Vector3(x,0.034,0),Vector3(0.012,0.003,0.05),INK)
		"Exhibit key":
			_ring(root,Vector3(-0.094,0.031,0),0.065,0.023)
			_box(root,Vector3(0.048,0.03,0),Vector3(0.19,0.026,0.027),BRASS)
			for x: float in [0.083,0.13]:
				_box(root,Vector3(x,0.03,0.021),Vector3(0.024,0.026,0.042),BRASS)
		"Tray ballast":
			_disc(root,Vector3(0,0.055,0),0.175,0.11,INK)
			_disc(root,Vector3(0,0.083,0),0.177,0.021,BRASS)
			for x: float in [-0.086,0.086]:
				_disc(root,Vector3(x,0.152,0),0.019,0.084,BRASS)
			_box(root,Vector3(0,0.193,0),Vector3(0.207,0.038,0.046),BRASS)


static func key_box(stand: Node3D) -> Node3D:
	var wood := Color("#744427")
	_box(stand,Vector3(0,0.565,0),Vector3(0.55,0.02,0.35),wood)
	var tray := _box(stand,Vector3(0,0.578,0),Vector3(0.5,0.01,0.30),RED)
	tray.name = "Velvet lining"
	var lid := Node3D.new()
	lid.name = "Key box lid"
	stand.add_child(lid)
	lid.position = Vector3(0,0.68,-0.16)
	for side: float in [-1.0,1.0]:
		_box(stand,Vector3(side*0.26,0.625,0),Vector3(0.03,0.10,0.34),wood)
		_box(stand,Vector3(0,0.625,side*0.157),Vector3(0.50,0.10,0.026),wood)
		_box(lid,Vector3(side*0.26,0,0.16),Vector3(0.036,0.032,0.345),BRASS)
		_box(lid,Vector3(0,0,0.16+side*0.157),Vector3(0.49,0.032,0.031),BRASS)
	var window := _box(lid, Vector3(0,0,0.16),Vector3(0.49,0.012,0.29),Color(0.64,0.82,0.85,0.28))
	(window.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	window.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_box(lid,Vector3(0,-0.028,0.343),Vector3(0.086,0.085,0.014),BRASS)
	_box(lid,Vector3(0,-0.042,0.352),Vector3(0.014,0.032,0.004),INK)
	return lid


static func clipboard(stand: Node3D) -> void:
	var board := _box(stand, Vector3(0,0.572,0),Vector3(0.41,0.034,0.34),Color("#6b452d"))
	board.rotation.y = 0.19
	var page := Node3D.new()
	board.add_child(page)
	page.position.y = 0.017
	_sheet(page,true)
	_box(board,Vector3(0,0.044,-0.133),Vector3(0.16,0.024,0.05),BRASS)
	_box(board,Vector3(0.139,0.044,0.026),Vector3(0.017,0.018,0.19),INK).rotation.y = 0.27


static func controls(stand: Node3D) -> void:
	_box(stand,Vector3(0,0.61,0),Vector3(0.45,0.11,0.30),INK)
	for i in 3:
		for j in 3:
			_box(stand,Vector3(-0.155+i*0.058,0.674,-0.061+j*0.061),Vector3(0.048,0.021,0.048),IVORY)
	_disc(stand,Vector3(0.114,0.673,0),0.067,0.019,BRASS)
	_disc(stand,Vector3(0.114,0.698,0),0.051,0.037,RED)


# Move a visual copy into the player's pocket. The original belongs to the
# stand and must become inactive immediately, even during a second pickup.
static func pocket(model: Node3D, camera: Camera3D) -> void:
	var item := model.duplicate(0) as Node3D
	camera.add_child(item)
	item.global_transform = model.global_transform
	var motion := item.create_tween().set_trans(Tween.TRANS_SINE)
	motion.set_ease(Tween.EASE_OUT)
	motion.tween_property(item, "position", Vector3(0.24, -0.18, -0.60), 0.20)
	motion.parallel().tween_property(item, "rotation", Vector3(0.74, -0.18, -0.13), 0.20)
	motion.set_ease(Tween.EASE_IN)
	motion.tween_property(item, "position", Vector3(0.28, -0.66, -0.36), 0.20)
	motion.parallel().tween_property(item, "rotation:z", -0.45, 0.20)
	motion.tween_callback(item.queue_free)
