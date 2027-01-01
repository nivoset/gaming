extends RefCounted

const ENAMEL := Color("#226665")
const BRASS := Color("#dfac57")
const STEEL := Color("#919b97")


static func stand_in(m, original: Node3D, title: String, at: Vector3) -> Node3D:
	var model: Node3D
	if title == "cherry pie":
		model = Node3D.new()
		_round(m, model, 0.014, 0.242, 0.242, 0.028, BRASS)
		_round(m, model, 0.094, 0.226, 0.194, 0.14, ENAMEL)
		_round(m, model, 0.175, 0.194, 0.10, 0.024, ENAMEL)
		_round(m, model, 0.201, 0.025, 0.038, 0.036, BRASS)
	else:
		model = original.duplicate()
		if model is StaticBody3D:
			model.collision_layer = 0
			for label in model.get_children():
				if label is Label3D:
					if label.text == "7":
						label.text = "6"
					elif label.text == "LEDGER":
						label.text = "SAMPLE"
	model.name = "Stand-in " + title
	m.add_child(model)
	model.position = at
	return model


static func _round(m, parent: Node3D, y: float, base: float, top: float, height: float, color: Color) -> void:
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = top
	cylinder.bottom_radius = base
	cylinder.height = height
	cylinder.radial_segments = 32
	var mesh := MeshInstance3D.new()
	mesh.mesh = cylinder
	mesh.position.y = y
	mesh.material_override = m._material(color)
	mesh.material_override.metallic = 0.38
	mesh.material_override.roughness = 0.39
	parent.add_child(mesh)


static func _letter(parent: Node3D, text: String, at: Vector3) -> void:
	var sign := Label3D.new()
	sign.text = text
	sign.font_size = 42
	sign.pixel_size = 0.0018
	sign.position = at
	sign.modulate = Color("#ffe9ba")
	parent.add_child(sign)


static func chute(m, at: Vector3, yaw: float) -> StaticBody3D:
	var panel: StaticBody3D = m._solid("Waste chute", at, Vector3(0.56, 0.42, 0.09), m._material(BRASS))
	panel.rotation.y = yaw
	var pivot := Node3D.new()
	pivot.name = "Hinge"
	pivot.position = Vector3(0, 0.185, 0.05)
	panel.add_child(pivot)
	m._box("Flap", Vector3(0, -0.185, 0), Vector3(0.51, 0.37, 0.022), m._material(ENAMEL), pivot)
	m._box("Lip", Vector3(0, -0.301, 0.034), Vector3(0.28, 0.025, 0.066), m._material(BRASS), pivot)
	_letter(pivot, "WASTE", Vector3(0, -0.15, 0.014))
	return panel


static func dustbin(m, at: Vector3, yaw: float, number: String) -> StaticBody3D:
	var bin: StaticBody3D = m._solid("Dustbin " + number, at + Vector3.UP * 0.42,
		Vector3(0.59, 0.84, 0.59), m._material(STEEL))
	bin.rotation.y = yaw
	bin.get_node("Surface").hide()
	_round(m, bin, -0.025, 0.26, 0.294, 0.76, STEEL)
	_round(m, bin, 0.333, 0.302, 0.302, 0.073, ENAMEL)
	var pivot := Node3D.new()
	pivot.name = "Hinge"
	pivot.position = Vector3(0, 0.36, -0.30)
	bin.add_child(pivot)
	var lid := Node3D.new()
	lid.position = -pivot.position
	pivot.add_child(lid)
	_round(m, lid, 0.39, 0.32, 0.23, 0.06, STEEL)
	_round(m, bin, 0.37, 0.278, 0.278, 0.006, Color("#292621"))
	_round(m, bin, -0.39, 0.27, 0.27, 0.04, STEEL)
	var metal: Material = m._material(Color("#687677"))
	for i in 20:
		var angle := i * TAU / 20
		var rib: Node3D = m._box("Rib", Vector3(0, -0.054, 0.278).rotated(Vector3.UP, angle),
			Vector3(0.017, 0.61, 0.012), metal, bin)
		rib.rotation = Vector3(0.042, angle, 0)
	for side in [-1, 1]:
		m._box("Riser", Vector3(0.075 * side, 0.448, 0), Vector3(0.02, 0.056, 0.03), metal, lid)
	m._box("Grip", Vector3(0, 0.48, 0), Vector3(0.167, 0.02, 0.03), metal, lid)
	m._box("Number", Vector3(0, 0.11, 0.29), Vector3(0.19, 0.146, 0.027), m._material(ENAMEL), bin)
	_letter(bin, number, Vector3(0, 0.11, 0.306))
	m._box("Tag", Vector3(0.07, 0.29, 0.314), Vector3(0.083, 0.17, 0.018), m._material(BRASS), bin).hide()
	if number == "05":
		var pipe: Node3D = m._box("Waste pipe", at + Vector3(0.52, 2.53, 0), Vector3(0.31, 3.85, 0.36), metal)
		m._box("Outlet", Vector3(-0.18, -1.76, 0), Vector3(0.37, 0.29, 0.33), metal, pipe)
	return bin


static func open_and_close(station: Node3D) -> void:
	var hinge := station.get_node("Hinge") as Node3D
	var last: Tween = hinge.get_meta("motion") if hinge.has_meta("motion") else null
	if last and last.is_valid():
		last.kill()
	var tween := hinge.create_tween()
	hinge.set_meta("motion", tween)
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(hinge, "rotation:x", -1.1, 0.17)
	tween.tween_property(hinge, "rotation:x", 0.0, 0.26).set_delay(0.14)
