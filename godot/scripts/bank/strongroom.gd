extends "res://scripts/bank/interior.gd"

const VAULT_X := -14.42
const RETURN_X := -11.26
const CLEAR_HEIGHT := 4.05
const PORTAL := Vector3(VAULT_X, LOW + 1.91, -11.28)


func _vault_chamber() -> void:
	# The strongroom continues below the north courtyard. Its only opening
	# is the circular passage in the reinforced wall, behind the public grille.
	_slab(-21, RETURN_X, -20.6, -13, LOW, &"tile")
	box("Vault ceiling", Vector3(-16.13, -0.18, -16.8), Vector3(9.74, 0.344, 7.6), STONE, true, &"cast_panel")
	for x in [-21, RETURN_X]:
		box("Vault side", Vector3(x, LOW + 2.025, -16.8), Vector3(0.36, CLEAR_HEIGHT, 7.6), STONE, true, &"cast_panel")
	box("Vault back", Vector3(-16.13, LOW + 2.025, -20.6), Vector3(9.74, CLEAR_HEIGHT, 0.4), STONE, true, &"cast_panel")
	wall("Vault surround", Vector3(-16.13, LOW + 2.025, -12.14), Vector3(9.74, CLEAR_HEIGHT, 1.72),
		STONE, [Rect2(VAULT_X - 1.91, LOW, 3.82, 3.82)], 0, &"ashlar")
	_portal()
	_open_door()
	_deposit_banks()
	_counting_table()
	_vault_lighting()


# Sweep a stepped steel lining between square masonry and the round door.
# Radii of zero denote the square outer edges. The mesh also defines collision.
func _portal() -> void:
	var profile := [Vector2(0, 0.06), Vector2(1.86, 0.06), Vector2(1.81, 0.13),
		Vector2(1.72, 0.13), Vector2(1.67, 0.07), Vector2(1.67, -0.24),
		Vector2(1.59, -0.27), Vector2(1.59, -1.61), Vector2(1.68, -1.78), Vector2(0, -1.78)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var previous := PackedVector3Array()
	var last := Vector2.ZERO
	for step: Vector2 in profile:
		var row := PackedVector3Array()
		for i in 65:
			var angle := TAU * i / 64
			var unit := Vector3(sin(angle), cos(angle), 0)
			var radius := step.x if step.x > 0 else 1.91 / maxf(absf(unit.x), absf(unit.y))
			row.append(unit * radius + Vector3.BACK * step.y)
			if i == 0 or previous.is_empty():
				continue
			# Smooth around the circumference, with sharp edges between the
			# machined steps. The first and last bands are flat square plates.
			var slope := step - last
			for point in [previous[i-1], previous[i], row[i], row[i], row[i-1], previous[i-1]]:
				var radial := Vector3(point.x, point.y, 0).normalized()
				var normal := (radial * slope.y - Vector3.BACK * slope.x).normalized()
				if last.x == 0 or step.x == 0:
					normal = Vector3.BACK if last.x == 0 else Vector3.FORWARD
				st.set_normal(normal)
				st.set_tangent(Plane(radial.y, -radial.x, 0, 1))
				st.add_vertex(point)
		previous = row
		last = step
	var liner := MeshInstance3D.new()
	liner.name = "Vault lining"
	liner.mesh = st.commit()
	liner.material_override = finish_material(&"bronze", STEEL)
	liner.position = PORTAL
	add_child(liner)
	liner.create_trimesh_collision()
	for i in 16:
		var a := TAU * (i + 0.5) / 16
		var center := PORTAL + Vector3(sin(a) * 1.788, cos(a) * 1.788, 0.14)
		round_part(center, 0.038, 0.03, GUNMETAL, &"bronze", true)
	for offset in [0.135, -0.23, -1.58]:
		_ring(PORTAL + Vector3.BACK * offset, 1.754 if offset > 0 else 1.6, 0.024, BRASS)
	for side in [-1, 1]:
		trim(PORTAL + Vector3(side * 2.04, 0, 0.055), Vector3(0.26, 3.82, 0.23), GREEN, &"marble")
	trim(PORTAL + Vector3(0, 2.02, 0.055), Vector3(4.34, 0.22, 0.23), GREEN, &"marble")
	# The removable tread bridge spans the bottom of the circular opening.
	box("Threshold bridge", Vector3(VAULT_X, LOW + 0.45, -12.14), Vector3(1.4, 0.12, 1.82), GUNMETAL, true, &"bronze")
	for side in [-1, 1]:
		var lip := Vector3(VAULT_X, LOW + 0.51, -12.14 + 0.91 * side)
		stair("Threshold", lip + Vector3(0, -0.51, side * 1.08), lip, 1.4, GUNMETAL, &"bronze")
		for i in 3:
			trim(lip + Vector3(0, 0.004 - i * 0.17, side * (0.338 + i * 0.36)), Vector3(1.38, 0.01, 0.036), BRASS)
	for i in range(-5, 6):
		trim(Vector3(VAULT_X, LOW + 0.515, -12.14 + i * 0.155), Vector3(1.36, 0.012, 0.03), STEEL, &"bronze")


func _ring(at: Vector3, radius: float, tube: float, tint: Color, parent: Node3D = self) -> void:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - tube
	mesh.outer_radius = radius + tube
	mesh.rings = 64
	mesh.ring_segments = 10
	var ring := MeshInstance3D.new()
	ring.mesh = mesh
	ring.position = at
	ring.rotation.x = PI / 2
	ring.material_override = finish_material(&"bronze", tint)
	parent.add_child(ring)


func _open_door() -> void:
	var hinge := PORTAL + Vector3(-1.97, 0, 0.45)
	var leaf := StaticBody3D.new()
	leaf.name = "Vault door"
	leaf.rotation.y = deg_to_rad(-141)
	leaf.position = hinge + leaf.basis * Vector3(1.97, 0, -0.43)
	add_child(leaf)
	var shape := CylinderShape3D.new()
	shape.radius = 1.8
	shape.height = 0.55
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.rotation.x = PI / 2
	leaf.add_child(collider)
	for y in [-0.86, 0.86]:
		var pin: Vector3 = hinge + Vector3.UP * y
		trim(pin + Vector3.FORWARD * 0.23, Vector3(0.41, 0.36, 0.5), STEEL, &"bronze")
		round_part(pin, 0.19, 0.76, STEEL)
		for side in [-1, 1]:
			round_part(pin + Vector3.UP * side * 0.36, 0.205, 0.064, BRASS)
		trim(Vector3(-1.45, y, 0.403), Vector3(1.12, 0.24, 0.28), STEEL, &"bronze", 0, leaf)
	round_part(Vector3.ZERO, 1.805, 0.46, STEEL, &"bronze", true, leaf)
	for side in [-1, 1]:
		var axis: Vector3 = Vector3.BACK * side
		round_part(axis * 0.255, 1.655, 0.125, GUNMETAL, &"bronze", true, leaf)
		_ring(axis * 0.312, 1.605, 0.04, BRASS, leaf)
		_ring(axis * 0.324, 1.51, 0.015, STEEL, leaf)
	# Handwheel outside, exposed boltwork and the maker's plate on the inside.
	round_part(Vector3.BACK * 0.54, 0.14, 0.5, STEEL, &"bronze", true, leaf)
	for i in 3:
		trim(Vector3.BACK * 0.72, Vector3(0.05, 1.19, 0.053), BRASS, &"brass", i * PI / 3, leaf)
	_ring(Vector3.BACK * 0.72, 0.6, 0.047, BRASS, leaf)
	for i in 16:
		var angle := TAU * i / 16
		var spoke := Vector3(-sin(angle), cos(angle), 0)
		trim(spoke * 1.05 + Vector3.FORWARD * 0.39, Vector3(0.104, 0.89, 0.127), STEEL, &"bronze", angle, leaf)
		trim(spoke * 1.23 + Vector3.FORWARD * 0.41, Vector3(0.207, 0.22, 0.177), BRASS, &"brass", angle, leaf)
		round_part(spoke * 1.23 + Vector3.FORWARD * 0.513, 0.058, 0.077, INK, &"bronze", true, leaf)
		round_part(spoke * 1.73, 0.091, 0.172, GUNMETAL, &"bronze", false, leaf).rotation.z = angle
	round_part(Vector3.FORWARD * 0.42, 0.766, 0.232, STEEL, &"bronze", true, leaf)
	_ring(Vector3.FORWARD * 0.544, 0.687, 0.049, BRASS, leaf)
	round_part(Vector3.FORWARD * 0.55, 0.62, 0.044, GREEN, &"bronze", true, leaf)
	lettering("UNION", Vector3(0, 0.091, -0.581), 0.251, IVORY, PI, leaf)
	lettering("•   1922   •", Vector3(0, -0.154, -0.581), 0.131, BRASS, PI, leaf)
	var shadow := Node3D.new()
	add_child(shadow)
	shadow.position = Vector3(leaf.position.x, LOW + 0.008, leaf.position.z)
	shadow.rotation.y = leaf.rotation.y
	_contact(Vector3.ZERO, Vector2(1.4, 0.56), 0.81, 0.73, shadow)
	_contact(Vector3(VAULT_X, LOW + 0.005, -12.14), Vector2(1.39, 3.74), 0.57, 0.83)


func _deposit_banks() -> void:
	# Batch the repeated hardware per wall. Each drawer has its own recessed
	# face, brass pull and pair of escutcheons, with a shared numbered header.
	var first := 1
	var numerals := {}
	for digit in 10:
		numerals[str(digit)] = []
	for run in [[Vector3(-16.13, LOW, -19.95), 0.0, 4],
			[Vector3(-20.36, LOW, -16.22), PI / 2, 3],
			[Vector3(-11.91, LOW, -16.22), -PI / 2, 3]]:
		var count: int = run[2]
		var center: Vector3 = run[0]
		var yaw: float = run[1]
		var basis := Basis(Vector3.UP, yaw)
		var width := count * 2.026
		box("Deposit cabinet", center + Vector3.UP * 1.66, Vector3(width, 3.32, 0.85), INK, true, &"bronze").rotation.y = yaw
		_contact(center + Vector3.UP * 0.01, Vector2(width, 0.86) if yaw == 0 else Vector2(0.86, width), 0.46, 0.72)
		var front := Node3D.new()
		add_child(front)
		front.transform = Transform3D(basis, center + basis.z * 0.428)
		for y in [0.16, 3.19]:
			trim(Vector3.UP * y, Vector3(width, 0.25, 0.16), GREEN, &"marble", 0, front)
		for i in count + 1:
			trim(Vector3(i * 2.026 - width / 2, 1.68, 0.05), Vector3(0.063, 2.8, 0.127), BRASS, &"brass", 0, front)
		var cells: Array[Vector3] = []
		for bay in count:
			var x := (bay + 0.5) * 2.026 - width / 2
			lettering("%03d   –   %03d" % [first, first + 35], Vector3(x, 3.179, 0.09), 0.153, IVORY, 0, front)
			for row in 9:
				for col in 4:
					var cell := Vector3(x + (col - 1.5) * 0.484, 2.884 - 0.303 * row, 0.035)
					cells.append(cell)
					var number := "%03d" % first
					for pos in 3:
						var mark := cell + Vector3((pos - 1) * 0.025, 0.062, 0.05)
						numerals[number[pos]].append(front.transform.translated_local(mark))
					first += 1
		_batch(front, cells, Vector3.ZERO, Vector3(0.468, 0.286, 0.07), STEEL)
		_batch(front, cells, Vector3(0, -0.042, 0.069), Vector3(0.139, 0.049, 0.072), BRASS)
		_batch(front, cells, Vector3(0, 0.062, 0.041), Vector3(0.118, 0.052, 0.013), INK)
		for side in [-1, 1]:
			_batch(front, cells, Vector3(0.151 * side, 0, 0.044), Vector3(0.041, 0.041, 0.024), BRASS, true)
			_batch(front, cells, Vector3(0.151 * side, 0, 0.059), Vector3(0.011, 0.042, 0.01), INK)

	# Ten instanced meshes carry all 1,080 numerals. Keep the small print
	# out of distant views where a single digit falls below one pixel.
	for digit in numerals:
		var glyph := TextMesh.new()
		glyph.font = Paper.TYPE
		glyph.text = digit
		glyph.font_size = 48
		glyph.pixel_size = 0.01
		glyph.depth = 0
		var marks := MultiMesh.new()
		marks.transform_format = MultiMesh.TRANSFORM_3D
		marks.mesh = glyph
		marks.instance_count = numerals[digit].size()
		for i in marks.instance_count:
			marks.set_instance_transform(i, numerals[digit][i].scaled_local(Vector3.ONE * 0.084))
		var text := MultiMeshInstance3D.new()
		text.multimesh = marks
		text.material_override = finish_material(&"", IVORY)
		text.visibility_range_end = 14
		add_child(text)


func _batch(parent: Node3D, cells: Array[Vector3], offset: Vector3, size: Vector3, tint: Color, circular := false) -> void:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	if circular:
		var disc := CylinderMesh.new()
		disc.top_radius = size.x
		disc.bottom_radius = size.x
		disc.radial_segments = 12
		disc.height = size.z
		batch.mesh = disc
	elif tint == STEEL:
		batch.mesh = Millwork.slab(size, 0.019, 0.008)
	else:
		var block := BoxMesh.new()
		block.size = size
		batch.mesh = block
	batch.instance_count = cells.size()
	var basis := Basis(Vector3.RIGHT, PI / 2) if circular else Basis.IDENTITY
	for i in cells.size():
		batch.set_instance_transform(i, Transform3D(basis, cells[i] + offset))
	var part := MultiMeshInstance3D.new()
	if tint == STEEL:
		part.name = "Drawer faces"
	part.multimesh = batch
	part.material_override = finish_material(&"bronze", tint)
	parent.add_child(part)


func _counting_table() -> void:
	var p := Vector3(-16.41, LOW, -16.62)
	var top := p + Vector3.UP * 0.99
	_contact(p + Vector3.UP * 0.008, Vector2(2.44, 1.02), 0.74, 0.72)
	box("Counting desk", p + Vector3.UP * 0.452, Vector3(2.51, 0.904, 1.1), WALNUT, true, &"oak")
	_profile(top + Vector3.DOWN * 0.048, Vector3(2.74, 0.096, 1.25), 0.078, 0.018, BRASS, &"brass")
	_profile(top, Vector3(2.68, 0.018, 1.19), 0.066, 0.006, GREEN, &"fabric")
	for y in [0.118, 0.807]:
		trim(p + Vector3.UP * y, Vector3(2.54, 0.028, 1.123), BRASS)
	for i in 3:
		var drawer := p + Vector3((i - 1) * 0.797, 0.592, 0.555)
		trim(drawer, Vector3(0.76, 0.299, 0.047), OAK, &"oak")
		trim(drawer + Vector3.BACK * 0.038, Vector3(0.192, 0.049, 0.052), BRASS)
	_lamp(top + Vector3(-1, 0.01, -0.31))
	_writing_set(top + Vector3(0.208, 0.01, -0.302))
	_paper(top + Vector3(-0.11, 0.024, 0.176), "CUSTODY")
	# An open document tin with banded paper packets and a hinged lid.
	var tin := top + Vector3(0.84, 0.067, 0.01)
	_profile(tin, Vector3(0.67, 0.113, 0.48), 0.038, 0.012, GUNMETAL, &"bronze")
	trim(tin + Vector3(0, 0.269, -0.294), Vector3(0.67, 0.46, 0.04), GUNMETAL, &"bronze").rotation.x = -0.28
	trim(tin + Vector3.BACK * 0.249, Vector3(0.173, 0.066, 0.02), BRASS)
	for i in 3:
		var packet := tin + Vector3((i - 1) * 0.19, 0.109, 0)
		trim(packet, Vector3(0.172, 0.104, 0.365), IVORY)
		trim(packet, Vector3(0.174, 0.107, 0.083), RED if i == 1 else GREEN)
	# Clerk's stool, tucked in under the narrow side of the worktop.
	var seat := p + Vector3(-0.88, 0, 0.841)
	_contact(seat + Vector3.UP * 0.014, Vector2(0.34, 0.34), 0.38, 0.73)
	for tier in [[0.035, 0.245, 0.07], [0.28, 0.054, 0.49], [0.491, 0.272, 0.05]]:
		round_part(seat + Vector3.UP * tier[0], tier[1], tier[2], BRASS)
	round_part(seat + Vector3.UP * 0.571, 0.283, 0.122, RED, &"painted_metal")
	var stool := StaticBody3D.new()
	stool.name = "Counting stool"
	stool.position = seat + Vector3.UP * 0.31
	var collider := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 0.276
	cylinder.height = 0.62
	collider.shape = cylinder
	stool.add_child(collider)
	add_child(stool)
	for i in 2:
		var book := top + Vector3(-0.796, 0.051 + i * 0.08, 0.21)
		trim(book, Vector3(0.53, 0.072, 0.356), IVORY)
		for side in [-1, 1]:
			trim(book + Vector3.UP * side * 0.037, Vector3(0.548, 0.009, 0.379), RED, &"fabric")
		trim(book + Vector3.BACK * 0.177, Vector3(0.548, 0.081, 0.017), RED, &"fabric")
		lettering("DEPOSITS     1972" if i == 1 else "RECEIPTS", book + Vector3.BACK * 0.19, 0.038)
	for dx in [-3.52, 3.52]:
		trim(Vector3(-16.13 + dx, LOW + 4, -16.76), Vector3(0.16, 0.143, 7.5), GUNMETAL, &"bronze")
	for z in [-19.12, -16.8, -14.48]:
		trim(Vector3(-16.13, LOW + 3.94, z), Vector3(9.38, 0.25, 0.145), GUNMETAL, &"bronze")


func _vault_lighting() -> void:
	_strip(Vector3(-14.44, LOW + 3.79, -9.37), Color("#ffdea6"), 1.18)
	_strip(Vector3(-16.22, LOW + 3.79, -17.86), Color("#c4dfe8"), 1.46)
	_strip(Vector3(-16.22, LOW + 3.79, -15.4), Color("#c4dfe8"), 1.02)
	_aim(Vector3(-14.88, LOW + 3.62, -9.23), PORTAL + Vector3(-2.9, -0.2, 2.76), Color("#ffdb9f"), 2.6, 4.5, 46)
	_aim(Vector3(-14.11, LOW + 3.62, -9.47), PORTAL + Vector3.DOWN * 0.65, Color("#ebe6c9"), 2.5, 5.3, 53)
	_aim(Vector3(-15.25, LOW + 3.67, -17.97), Vector3(-14.87, LOW + 1.4, -19.54), Color("#ffdea8"), 1.46, 4.8, 54)
	_aim(Vector3(-16.43, LOW + 3.62, -15.44), Vector3(-16.4, LOW + 1, -16.62), Color("#ffd28b"), 1.32, 4.92, 41, true)
	for side in [-1, 1]:
		var fill := Vector3(-16.13 + 1.25 * side, LOW + 3.64, -15.51)
		var lockers := Vector3(-16.13 + 3.85 * side, LOW + 1.61, -16.98)
		_aim(fill, lockers, Color("#cfebff"), 2.18, 5.46, 59, false, 0.14)


func _strip(at: Vector3, tint: Color, energy: float) -> void:
	for side in [-1, 1]:
		round_part(at + Vector3(side, 0.15, 0), 0.018, 0.32, BRASS)
	trim(at + Vector3.UP * 0.054, Vector3(2.87, 0.074, 0.58), INK, &"bronze")
	trim(at, Vector3(2.8, 0.09, 0.5), tint, &"lamp")
	_downlight(at + Vector3.DOWN * 0.093, tint, energy, 5.65, 61)


func _aim(at: Vector3, aim: Vector3, tint: Color, energy: float, reach: float, angle: float, shadows := false, specular := 0.36) -> void:
	var spot := SpotLight3D.new()
	add_child(spot)
	spot.position = at
	spot.look_at(aim)
	spot.light_color = tint
	spot.light_energy = energy
	spot.light_specular = specular
	spot.spot_range = reach
	spot.spot_angle = angle
	spot.spot_angle_attenuation = 1.75
	spot.spot_attenuation = 0.85
	spot.shadow_enabled = shadows
	spot.shadow_bias = 0.029
