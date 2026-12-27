extends "res://scripts/bank/interior.gd"

# The stairs divide the customer floor. The west branch ends at reception,
# the east branch serves the viewing rooms without crossing the secure line.
const RECEPTION := Vector3(-18.12, LOW, -5.04)
const VAULT_X := -14.42
const GRILLE_Z := -7.65
const RETURN_X := -11.26
const CLEAR_HEIGHT := 4.05
const STEEL := Color("#929d9c")
const FROST := Color("#b1c7b9")


func furnish() -> void:
	super.furnish()
	for x in [-21, 4]:
		box("Lower side wall", Vector3(x, LOW / 2, -2.5), Vector3(0.24, 4.4, 21), STONE, true, &"plaster")
	for z in [-13, 8]:
		box("Lower wall", Vector3(-8.5, LOW / 2, z), Vector3(25, 4.4, 0.28), STONE, true, &"ashlar")
	_vault_chamber()
	_security_screen()
	_reception()
	_landing()
	_viewing_rooms()


func _vault_chamber() -> void:
	# The annular reveal recedes a full metre behind the masonry face.
	var at := Vector3(VAULT_X, LOW + 1.86, -12.72)
	wall("Vault surround", Vector3(-16.04, LOW + 2.03, -12.07), Vector3(9.68, 4.06, 1.49),
		STONE, [Rect2(VAULT_X - 1.96, LOW, 3.92, 3.76)], 0, &"ashlar")
	trim(at, Vector3(4.04, 3.79, 0.12), INK, &"bronze")
	for side in [-1, 1]:
		trim(at + Vector3(side * 1.94, 0, 0.74), Vector3(0.16, 3.76, 1.36), GREEN, &"marble")
		trim(at + Vector3(side * 2.1, 0, 1.43), Vector3(0.26, 3.73, 0.17), GREEN, &"marble")
		trim(at + Vector3(side * 1.979, 0, 1.54), Vector3(0.046, 3.74, 0.06), BRASS)
	trim(at + Vector3(0, 1.925, 1.42), Vector3(4.51, 0.25, 0.19), GREEN, &"marble")
	for i in 4:
		round_part(at + Vector3.BACK * (0.11 + i * 0.082), [1.82, 1.697, 1.62, 1.46][i], 0.135,
			[STEEL, INK, STEEL, Color("#526368")][i], &"bronze", true)
	_ring(at + Vector3.BACK * 0.435, 1.438, 0.039, BRASS)
	_ring(at + Vector3.BACK * 0.45, 1.08, 0.028, STEEL)
	for i in 16:
		var angle := TAU * i / 16
		var bolt := at + Vector3(1.26 * sin(angle), 1.26 * cos(angle), 0.45)
		round_part(bolt, 0.093, 0.105, INK, &"bronze", true)
		round_part(bolt + Vector3.BACK * 0.061, 0.06, 0.057, STEEL, &"bronze", true)
	for y in [-0.74, 0.74]:
		var pin := at + Vector3(-1.56, y, 0.57)
		trim(pin + Vector3(0.42, 0, 0), Vector3(0.93, 0.225, 0.14), STEEL, &"bronze")
		round_part(pin, 0.14, 0.53, STEEL, &"bronze")
		for sign_y in [-1, 1]:
			round_part(pin + Vector3.UP * sign_y * 0.24, 0.151, 0.054, BRASS)
	round_part(at + Vector3.BACK * 0.55, 0.17, 0.44, STEEL, &"bronze", true)
	for i in 3:
		trim(at + Vector3.BACK * 0.76, Vector3(0.053, 1.19, 0.045), BRASS, &"brass", i * PI / 3)
	_ring(at + Vector3.BACK * 0.76, 0.6, 0.047, BRASS)
	round_part(at + Vector3.BACK * 0.813, 0.116, 0.075, BRASS, &"brass", true)
	# All deposit drawers are on the chamber side of the grille.
	trim(Vector3(-18.78, LOW + 1.62, -11.12), Vector3(3.56, 3.23, 0.39), GREEN, &"marble")
	for i in 6:
		for j in 8:
			var slot := Vector3(-20.18 + 0.56 * i, LOW + 0.42 + j * 0.345, -10.9)
			trim(slot, Vector3(0.54, 0.328, 0.071), OAK, &"bronze")
			trim(slot + Vector3.BACK * 0.058, Vector3(0.185, 0.054, 0.054), BRASS)
	var wash := SpotLight3D.new()
	wash.position = Vector3(VAULT_X + 0.75, LOW + 3.62, -9.52)
	wash.light_color = Color("#ffe4b4")
	wash.light_energy = 2.7
	wash.spot_range = 5.48
	wash.spot_angle = 46
	wash.spot_attenuation = 0.85
	add_child(wash)
	wash.look_at(at + Vector3.BACK * 0.45)


func _ring(at: Vector3, radius: float, tube: float, tint: Color) -> void:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - tube
	mesh.outer_radius = radius + tube
	mesh.rings = 64
	mesh.ring_segments = 12
	var ring := MeshInstance3D.new()
	ring.mesh = mesh
	ring.position = at
	ring.rotation.x = PI / 2
	ring.material_override = finish_material(&"bronze", tint)
	add_child(ring)


func _security_screen() -> void:
	# One continuous collider for the thin rods and the locked double gate.
	# The return closes the end beside the foot of the public staircase.
	var barrier := StaticBody3D.new()
	barrier.name = "Locked grille"
	barrier.collision_layer = GEOMETRY
	var shape := BoxShape3D.new()
	shape.size = Vector3(RETURN_X + 21, CLEAR_HEIGHT, 0.11)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	barrier.position = Vector3((RETURN_X - 21) / 2, LOW + CLEAR_HEIGHT / 2, GRILLE_Z)
	barrier.add_child(collision)
	add_child(barrier)
	box("Vault return", Vector3(RETURN_X, LOW + 2.03, -10.32), Vector3(0.36, 4.06, 5.4), STONE, true, &"ashlar")
	var edges := [-20.88, -18.37, VAULT_X - 1.305, VAULT_X, VAULT_X + 1.305, RETURN_X]
	for i in edges.size():
		var column := Vector3(edges[i], LOW, GRILLE_Z)
		var gate := i in [2, 4]
		var width := 0.168 if gate else (0.07 if i == 3 else 0.117)
		_profile(column + Vector3.UP * 2.025, Vector3(width, CLEAR_HEIGHT, 0.148), 0.025, 0.009, BRASS, &"brass")
		if gate:
			for y in [0.15, 2.89, 3.88]:
				_profile(column + Vector3.UP * y, Vector3(0.26, 0.22, 0.225), 0.03, 0.016, BRASS, &"brass")
		if i == 0:
			continue
		var span: float = edges[i] - edges[i - 1]
		var bay := column - Vector3.RIGHT * span / 2
		var leaf := i in [3, 4]
		var base := 0.25 if leaf else 0.58
		trim(bay + Vector3.UP * base / 2, Vector3(span, base, 0.097), GREEN, &"marble")
		for y in [base, 2.85, 3.01, 3.9]:
			trim(bay + Vector3.UP * y, Vector3(span, 0.057, 0.116), BRASS)
		var count := roundi(span / 0.245)
		for k in range(1, count):
			var rod := bay + Vector3.RIGHT * span * (float(k) / count - 0.5)
			round_part(rod + Vector3.UP * (base + 2.85) / 2, 0.021, 2.85 - base, BRASS)
			round_part(rod + Vector3.UP * (base + 0.115), 0.033, 0.082, BRASS)
			round_part(rod + Vector3.UP * 2.72, 0.033, 0.083, BRASS)
		if leaf:
			var pull := column + Vector3(-0.123 if i == 3 else -span + 0.123, 1.13, 0.078)
			trim(pull, Vector3(0.175, 0.61, 0.041), INK, &"bronze")
			round_part(pull + Vector3.BACK * 0.115, 0.031, 0.418, BRASS)
			for y in [-0.18, 0.18]:
				round_part(pull + Vector3(0, y, 0.064), 0.037, 0.13, BRASS, &"brass", true)
		else:
			var diamonds := roundi(span / 0.55)
			for k in diamonds:
				var middle := bay + Vector3(span * ((k + 0.5) / diamonds - 0.5), 3.45, 0)
				for dx in [-1, 1]:
					for dy in [-1, 1]:
						trim(middle + Vector3(0.121 * dx, 0.221 * dy, 0), Vector3(0.033, 0.508, 0.048), BRASS, &"brass", dx * dy * 0.5)
	trim(Vector3(VAULT_X, LOW + 3.46, GRILLE_Z), Vector3(2.52, 0.85, 0.095), GREEN, &"marble")
	plaque("SAFE DEPOSIT", Vector3(VAULT_X, LOW + 3.46, GRILLE_Z + 0.08), 2.44, 0.5)
	plaque("STAFF ONLY", Vector3(-12.2, LOW + 1.5, GRILLE_Z + 0.075), 1.36, 0.31, 0, RED)


func _reception() -> void:
	_counter(RECEPTION, "APPOINTMENTS", 4.21)
	_writing_set(RECEPTION + Vector3(-0.6, 1, 0.14))
	# The register is open on a dark blotter beside the ledger stack.
	trim(RECEPTION + Vector3(0.23, 1.008, 0.084), Vector3(1.04, 0.016, 0.611), GREEN, &"fabric")
	for side in [-1, 1]:
		var page := RECEPTION + Vector3(0.23 + 0.217 * side, 1.04, 0.1)
		trim(page, Vector3(0.425, 0.048, 0.53), IVORY)
		for line in 9:
			trim(page + Vector3(0, 0.025, -0.12 + 0.038 * line), Vector3(0.36, 0.001, 0.004), OAK)
		lettering("DEC   1972" if side < 0 else "VISITORS", page + Vector3(0, 0.026, -0.199), 0.041, INK).rotation.x = -PI / 2
	for i in 4:
		var binder := RECEPTION + Vector3(1.48, 1.039 + i * 0.078, -0.06)
		trim(binder, Vector3(0.561, 0.078, 0.408), RED if i % 2 else GREEN, &"fabric")
		trim(binder + Vector3.BACK * 0.206, Vector3(0.23, 0.042, 0.008), IVORY)
	# Opal drums above the register and the waiting carpet.
	for x in [-17.87, -14.1]:
		var top := Vector3(x, LOW + CLEAR_HEIGHT, -4.47)
		round_part(top + Vector3.DOWN * 0.045, 0.16, 0.092, BRASS)
		round_part(top + Vector3.DOWN * 0.29, 0.023, 0.52, BRASS)
		round_part(top + Vector3.DOWN * 0.704, 0.364, 0.339, GLARE, &"lamp")
		for drop in [0.533, 0.871]:
			round_part(top + Vector3.DOWN * drop, 0.383, 0.043, BRASS)
		round_part(top + Vector3.DOWN * 0.893, 0.328, 0.016, GLARE, &"lamp")
		var over_desk: bool = x < -16
		_downlight(top + Vector3.DOWN * 0.912, Color("#ffdeb0"), 1.52 if over_desk else 0.83, 5.3, 53, over_desk)
	var carpet := Vector3(-16.2, LOW + 0.009, -2.4)
	trim(carpet, Vector3(8.4, 0.016, 3.86), RED, &"carpet")
	for side in [-1, 1]:
		trim(carpet + Vector3(4.03 * side, 0.011, 0), Vector3(0.036, 0.006, 3.6), BRASS)
		trim(carpet + Vector3(0, 0.011, 1.8 * side), Vector3(8.1, 0.006, 0.036), BRASS)
	# A public waiting area replaces the deposit drawers on the south wall.
	_seats(Vector3(-16.2, LOW, 1.82), 5, ORANGE)
	_seats(Vector3(0, LOW, 4), 5, GREEN)
	for y in [0.57, 1.18]:
		var height := 1.14 if y < 1 else 0.08
		trim(Vector3(-20.81, LOW + y, -0.05), Vector3(0.14, height, 15.12), WALNUT if y < 1 else BRASS, &"oak" if y < 1 else &"brass")
		trim(Vector3(-8.5, LOW + y, 7.8), Vector3(24.85, height, 0.14), WALNUT if y < 1 else BRASS, &"oak" if y < 1 else &"brass")
	plaque("UNION   MERCANTILE", Vector3(-16, LOW + 2.53, 7.74), 5.07, 0.56, PI)
	trim(Vector3(-20.78, LOW + 3.95, -0.05), Vector3(0.21, 0.22, 15.12), WALNUT, &"oak")
	trim(Vector3(-16.04, LOW + 3.98, GRILLE_Z + 0.11), Vector3(9.68, 0.15, 0.16), WALNUT, &"oak")
	_wall_clock()


func _wall_clock() -> void:
	# The side clock echoes the hands on the hall clock at ten past ten.
	var dial := Node3D.new()
	add_child(dial)
	dial.position = Vector3(-20.8, LOW + 2.59, -4.2)
	dial.rotation.y = PI / 2
	round_part(Vector3.ZERO, 0.47, 0.165, BRASS, &"brass", true, dial)
	round_part(Vector3.BACK * 0.092, 0.428, 0.025, IVORY, &"", true, dial)
	for i in 12:
		var a := i * TAU / 12
		var axis := Vector3(-sin(a), cos(a), 0)
		trim(axis * 0.658, Vector3(0.048, 0.399, 0.05), BRASS, &"brass", a, dial)
		trim(axis * 0.36 + Vector3.BACK * 0.11, Vector3(0.023, 0.078, 0.016), INK, &"", a, dial)
	for hand in [[-PI / 3, 0.343], [PI * 11 / 36, 0.24]]:
		var angle: float = hand[0]
		var midpoint: Vector3 = Vector3(-sin(angle), cos(angle), 0) * (0.5 * hand[1])
		trim(midpoint + Vector3.BACK * 0.13, Vector3(0.029, hand[1], 0.02), INK, &"", angle, dial)
	round_part(Vector3.BACK * 0.15, 0.04, 0.03, BRASS, &"brass", true, dial)


func _suspended_sign(words: String, at: Vector3, width: float, height: float, yaw := PI) -> void:
	plaque(words, at, width, height, yaw)
	var drop := LOW + CLEAR_HEIGHT - (at.y + height / 2)
	for side in [-1, 1]:
		round_part(at + Vector3(side * width * 0.39, (height + drop) / 2, 0), 0.014, drop + 0.02, BRASS)


func _landing() -> void:
	var panel := Vector3(-7.84, LOW, -12.785)
	trim(panel + Vector3.UP * 0.58, Vector3(6.48, 1.16, 0.15), WALNUT, &"oak")
	trim(panel + Vector3.UP * 1.17, Vector3(6.48, 0.053, 0.185), BRASS)
	trim(panel + Vector3.UP * 0.09, Vector3(6.48, 0.18, 0.19), GREEN, &"marble")
	trim(panel + Vector3.UP * 3.94, Vector3(6.48, 0.22, 0.23), WALNUT, &"oak")
	var seal := Vector3(-8, LOW + 2.95, -12.77)
	round_part(seal, 0.573, 0.185, BRASS, &"brass", true)
	round_part(seal + Vector3.BACK * 0.105, 0.52, 0.042, GREEN, &"marble", true)
	lettering("50", seal + Vector3(0, 0.057, 0.134), 0.56, BRASS)
	lettering("1922  –  1972", seal + Vector3(0, -0.228, 0.134), 0.101)
	plaque("APPOINTMENTS   ←     •     VIEWING   →", Vector3(-8, LOW + 1.97, -12.807), 5.72, 0.49)
	_suspended_sign("HALL   ↑", Vector3(-8, LOW + 2.86, -7.03), 2.2, 0.45)


func _viewing_rooms() -> void:
	# Full-height partitions. The open doorway lines up with the green runner.
	for x in [-4.55, 1.15]:
		box("Privacy partition", Vector3(x, LOW + 2.025, -7.71), Vector3(0.14, CLEAR_HEIGHT, 10.3), WALNUT, true, &"oak")
	wall("Viewing rooms", Vector3(-0.325, LOW + 2.025, -2.56), Vector3(8.45, CLEAR_HEIGHT, 0.16),
		WALNUT, [Rect2(-2.84, LOW, 1.68, 2.46), Rect2(1.87, LOW, 1.34, 2.46)], 0, &"oak")
	for i in 2:
		var x := -2.0 if i == 0 else 2.54
		var half := 0.84 if i == 0 else 0.67
		for side in [-1, 1]:
			trim(Vector3(x + side * half, LOW + 1.24, -2.53), Vector3(0.084, 2.48, 0.206), BRASS)
		trim(Vector3(x, LOW + 2.49, -2.53), Vector3(half * 2 + 0.08, 0.075, 0.204), BRASS)
		plaque("01   •   PRIVATE VIEWING" if i == 0 else "02   •   PRIVATE", Vector3(x, LOW + 2.847, -2.405), 3.45 if i == 0 else 2.33, 0.435)
	# Room 1 opens inward, leaving the runner and the sightline to the host clear.
	var open_leaf := Vector3(-2.84, LOW + 1.23, -3.448)
	box("Open viewing room", open_leaf, Vector3(0.093, 2.46, 1.66), OAK, true, &"oak")
	for side in [-1, 1]:
		trim(open_leaf + Vector3(0.054 * side, 0.382, 0), Vector3(0.039, 1.34, 1.42), FROST, &"plaster")
		round_part(open_leaf + Vector3(0.104 * side, -0.225, -0.64), 0.061, 0.135, BRASS).rotation.z = PI / 2
	# The second appointment is already in progress.
	var leaf := Vector3(2.54, LOW + 1.23, -2.56)
	box("Occupied viewing room", leaf, Vector3(1.34, 2.46, 0.093), OAK, true, &"oak")
	trim(leaf + Vector3(0, 0.382, 0.054), Vector3(1.1, 1.34, 0.039), FROST, &"plaster")
	plaque("OCCUPIED", leaf + Vector3(0, 0.39, 0.088), 0.97, 0.225, 0, RED)
	round_part(leaf + Vector3(-0.46, -0.225, 0.102), 0.061, 0.135, BRASS, &"brass", true)
	# Ribbed privacy glass flanks the public doorway.
	for x in [-3.675, -0.045]:
		var panel := Vector3(x, LOW + 1.745, -2.456)
		var width := 1.26 if x < -1 else 1.84
		trim(panel, Vector3(width, 1.306, 0.047), FROST, &"plaster")
		for j in 14:
			trim(panel + Vector3((j / 13.0 - 0.5) * width, 0, 0.026), Vector3(0.015, 1.31, 0.016), Color("#758a79"))
		for y in [-0.68, 0.68]:
			trim(panel + Vector3.UP * y, Vector3(width + 0.084, 0.055, 0.068), BRASS)
	trim(Vector3(-0.33, LOW + 3.27, -2.45), Vector3(8.39, 0.051, 0.081), BRASS)
	_downlight(Vector3(-1.98, LOW + 3.82, -4.99), Color("#ffdfaf"), 1.35, 5.92, 51)
	_suspended_sign("FINISHING ROOM", Vector3(-2, LOW + 2.38, -8.24), 3.14, 0.418, 0)
	plaque("PRIVATE VIEWING   →", Vector3(-8, LOW + 2.4, 2.11), 3.1, 0.46, 0)
	_suspended_sign("←   ROOM 1", Vector3(-5.52, LOW + 2.58, -6.45), 1.74, 0.39)
	for run in [[-6.55, -8.38, 3.54, 1.52], [-5.54, -4.135, 1.52, 6.97], [-3.76, -1.36, 2.04, 1.42], [-2, -2.95, 1.48, 4.6]]:
		trim(Vector3(run[0], LOW + 0.012, run[1]), Vector3(run[2], 0.017, run[3]), GREEN, &"carpet")
