extends "res://scripts/bank/hall_lighting.gd"

const Customers := preload("res://scripts/bank/customers.gd")
const Cup := preload("res://scripts/museum/founders_cup.gd")
const DESKS := {
	"kiosk": Vector3(-3, 0, 18.8),
	"clinic": Vector3(-14.5, 0, 2.5),
	"viewing": Vector3(-2, LOW, -6.5),
	"hearing": Vector3(-15, TOP, -6.5),
	"cup": Vector3(16.7, 0, 4.5),
	"rehearsal": Vector3(17.5, TOP, -9.6),
	"mic": Vector3(3.9, 0, -3.5),
	"table": Vector3(0, 0, 3.6)
}
const CLAIMS := ["E. WARD   74", "E. WARD   47", "E. PRICE   47"]
const CARDS := ["DIRECTORS   1938", "FUND   1968", "FUND   1938"]
const NOTES := ["A 486", "R 486", "A 468", "K 712"]
const FOLDS := ["star", "clock", "star", "edge"]
const FRAME := Vector3(-0.68, 1.23, 3.56)
const BOOK := Vector3(0.68, 1.04, 3.72)
var customers: Customers
var mounts: Array[Node3D] = []
var ceremony := Node3D.new()
var first: Node3D
var modern: Node3D
var order := [0, 1, 2]


func _paper(at: Vector3, title: String, tilt := 0.0) -> void:
	var card := Node3D.new()
	card.position = at
	card.rotation.x = tilt
	add_child(card)
	trim(Vector3.ZERO, Vector3(0.56, 0.024, 0.38), IVORY, &"", 0, card)
	trim(Vector3(0, 0.015, -0.146), Vector3(0.52, 0.005, 0.02), RED, &"", 0, card)
	lettering(title, Vector3(0, 0.018, -0.048), 0.042, INK, 0, card).rotation.x = -PI / 2
	for i in 4:
		trim(Vector3(-0.03, 0.015, 0.02 + 0.024 * i), Vector3(0.38, 0.003, 0.008), OAK, &"", 0, card)
	round_part(Vector3(0.19, 0.019, 0.108), 0.041, 0.008, RED, &"", false, card)


func _lamp(at: Vector3) -> void:
	_contact(at + Vector3.UP * 0.003, Vector2(0.13, 0.13), 0.17, 0.58)
	for tier in [[0.018, 0.144, 0.036], [0.049, 0.114, 0.03], [0.08, 0.047, 0.07], [0.228, 0.017, 0.29]]:
		round_part(at + Vector3.UP * tier[0], tier[1], tier[2], BRASS)
	# Emerald glass shade and rolled metal lip on a brass yoke.
	_profile(at + Vector3.UP * 0.444, Vector3(0.436, 0.153, 0.235), 0.083, 0.071, Color("#17634b"), &"pool")
	_profile(at + Vector3.UP * 0.379, Vector3(0.45, 0.026, 0.25), 0.062, 0.009, BRASS, &"brass")
	trim(at + Vector3.UP * 0.36, Vector3(0.36, 0.014, 0.18), GLARE, &"lamp")
	for side in [-1, 1]:
		round_part(at + Vector3(0.225 * side, 0.432, 0), 0.024, 0.039, BRASS).rotation.z = PI / 2
		trim(at + Vector3(0.12 * side, 0.364, 0), Vector3(0.252, 0.012, 0.014), BRASS, &"brass", side * 0.47)
	_downlight(at + Vector3(0, 0.34, 0.03), Color("#ffd293"), 1.48, 0.88, 68)


func _counter(p: Vector3, title: String, width := 3.7, tint := GREEN) -> void:
	# Keep the same footprint and interaction plane at 1 m. The stone and
	# joinery wrap a single collision body, including on the narrower lectern.
	var body := box(title, p + Vector3.UP * 0.48, Vector3(width - 0.16, 0.96, 0.92), WALNUT, true, &"oak")
	var cabinet := body.get_node("Surface") as MeshInstance3D
	cabinet.mesh = _carcass(width)
	_contact(p + Vector3.UP * 0.013, Vector2(width - 0.29, 0.78), 0.49, 0.68)
	trim(p + Vector3.UP * 0.071, Vector3(width - 0.32, 0.142, 0.76), Color("#241b16"))
	trim(p + Vector3.UP * 0.157, Vector3(width - 0.14, 0.074, 0.94), WALNUT, &"oak")
	trim(p + Vector3.UP * 0.196, Vector3(width - 0.135, 0.012, 0.945), BRASS)
	var bays := maxi(3, 2 * floori(width / 2.6) + 1)
	var spacing := (width - 0.26) / bays
	for i in bays + 1:
		var x := (i - 0.5 * bays) * spacing
		trim(p + Vector3(x, 0.489, 0.445), Vector3(0.094, 0.596, 0.064), OAK, &"oak")
		trim(p + Vector3(x, 0.489, 0.479), Vector3(0.012, 0.588, 0.008), BRASS)
		if i < bays:
			var panel := p + Vector3(x + spacing * 0.5, 0.48, 0.426)
			trim(panel, Vector3(spacing - 0.15, 0.488, 0.028), OAK, &"oak")
	for side in [-1, 1]:
		trim(p + Vector3(side * (width * 0.5 - 0.095), 0.48, 0), Vector3(0.053, 0.61, 0.91), WALNUT, &"oak")
	trim(p + Vector3.UP * 0.756, Vector3(width - 0.105, 0.064, 0.969), OAK, &"oak")
	trim(p + Vector3.UP * 0.784, Vector3(width - 0.146, 0.037, 0.938), Color("#211810"))
	_profile(p + Vector3.UP * 0.806, Vector3(width - 0.04, 0.033, 1.078), 0.064, 0.011, BRASS, &"brass")
	var top := _profile(p + Vector3.UP * 0.91, Vector3(width, 0.18, 1.13), 0.095, 0.032, GREEN, &"marble")
	top.name = "Verde slab"
	var sign_width := minf(width - 0.47, maxf(1.68, title.length() * 0.158))
	var board := p + Vector3(0, 0.489, 0.498)
	plaque(title, board, sign_width, 0.315, 0, tint.darkened(0.24))
	for side in [-1, 1]:
		round_part(board + Vector3(side * (sign_width / 2 - 0.066), 0, 0.052), 0.016, 0.009, BRASS, &"brass", true)
	_lamp(p + Vector3(-width / 2 + 0.33, 1, -0.30))


func _carcass(width: float) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(width - 0.21, 0.59, 0.844)
	return mesh


func _seats(at: Vector3, count: int, tint: Color) -> void:
	_contact(at + Vector3.UP * 0.012, Vector2(count * 0.69, 0.41), 0.49, 0.43)
	box("Vinyl seats", at + Vector3.UP * 0.37, Vector3(count * 0.75, 0.14, 0.62), INK)
	for i in count:
		var p := at + Vector3.RIGHT * (i - (count - 1) * 0.5) * 0.75
		_profile(p + Vector3.UP * 0.49, Vector3(0.69, 0.125, 0.68), 0.069, 0.05, tint, &"painted_metal")
		_profile(p + Vector3(0, 0.765, -0.26), Vector3(0.69, 0.11, 0.49), 0.053, 0.04, tint, &"painted_metal").rotation.x = PI / 2 - 0.16
		round_part(p + Vector3.UP * 0.17, 0.055, 0.34, BRASS)
		round_part(p + Vector3.UP * 0.03, 0.23, 0.06, INK)


func _poster(at: Vector3, words: String, tint: Color) -> void:
	trim(at, Vector3(2.3, 3.25, 0.08), BRASS, &"bronze")
	trim(at + Vector3.BACK * 0.052, Vector3(2.18, 3.14, 0.04), tint)
	round_part(at + Vector3(0, 0.38, 0.09), 0.87, 0.02, BRASS, &"", true)
	lettering("50", at + Vector3(0, 0.4, 0.12), 0.94, GREEN)
	lettering(words, at + Vector3(0, -0.82, 0.12), 0.22)
	lettering("1922   —   1972", at + Vector3(0, -1.21, 0.12), 0.16)
	for i in 3:
		trim(at + Vector3(0, 1.32 + 0.065 * i, 0.082), Vector3(2.1, 0.042, 0.02), [IVORY, ORANGE, BRASS][i])


func _kiosk() -> void:
	var p: Vector3 = DESKS.kiosk
	_counter(p, "THE GAZETTE", 3.4, RED)
	box("Newsstand", p + Vector3(0, 1.25, -0.57), Vector3(3.45, 2.5, 0.09), GREEN, true, &"oak")
	for i in 5:
		var q := p + Vector3((i - 2) * 0.59, 1.67, -0.49)
		trim(q, Vector3(0.52, 0.8, 0.065), [STONE, RED, IVORY, ORANGE, STONE][i])
		lettering(["POST", "LIFE", "Linden", "News", "Daily"][i], q + Vector3(0, 0.285, 0.04), 0.122, INK)
		for j in 9:
			trim(q + Vector3(0, -0.33 + j * 0.03, 0.038), Vector3(0.42, 0.009, 0.01), INK)
		trim(q + Vector3(0, 0.067, 0.04), Vector3(0.4, 0.23, 0.015), OAK)
	for i in range(-5, 6):
		trim(p + Vector3(0.34 * i, 2.57, 0.1), Vector3(0.34, 0.21, 1.75), RED if i % 2 == 0 else IVORY).rotation.x = 0.12
	plaque("ARTHUR’S   •   PRESS", p + Vector3(0, 2.44, 1), 3.78, 0.41)
	_paper(p + Vector3.UP * 1.03, "PROGRAMME")
	trim(p + Vector3(0, 2.36, 0.55), Vector3(2.56, 0.074, 0.195), INK, &"bronze")
	trim(p + Vector3(0, 2.314, 0.55), Vector3(2.46, 0.027, 0.152), OPAL, &"lamp")
	_aim(p + Vector3(0, 2.26, 0.57), p + Vector3(0, 1.32, -0.27), TASK, 1.27, 2.92, 63)


func _offices() -> void:
	for x in [-15, 16]:
		var left: bool = x < 0
		_poster(Vector3(x, TOP + 2.3, -12.79), "TRUST" if left else "FOUNDRY", RED if left else GREEN)
		wall("Office screen", Vector3(x, TOP + 2.8, 0), Vector3(10, 5.6, 0.16), GREEN, [Rect2(x - 1.4, TOP, 2.8, 2.65)], 0, &"oak")
		for s in [-1, 1]:
			plaque("TRUST OFFICES" if left else "TYPING POOL", Vector3(x, TOP + 2.98, s * 0.13), 3.7, 0.52, PI if s < 0 else 0.0)
		for z in [5.3, 9.4]:
			_counter(Vector3(x, TOP, z), "TRUST" if left else "SECRETARY", 3.9)
			_paper(Vector3(x, TOP + 1.02, z), "MINUTES")
			_seats(Vector3(x, TOP, z - 1.26), 3, RED if left else ORANGE)
	plaque("←   TRUST HEARING          COMMUNITY ROOM   →", Vector3(0, TOP + 1.87, -12.76), 9, 0.63)
	# West and east ground-floor waiting rooms.
	for x in [-16, 16.7]:
		_poster(Vector3(x, 2.14, -12.76), "SAVINGS" if x < 0 else "FOUNDERS", GREEN if x < 0 else RED)
		_seats(Vector3(x, 0, -6), 4, ORANGE)
		_seats(Vector3(x + 1, 0, -1.7), 3, GREEN)
	trim(Vector3(-19.1, 1.72, -12.77), Vector3(2.6, 2.18, 0.1), GLARE, &"lamp")
	plaque("DRIVE-IN", Vector3(-19.1, 2.86, -12.66), 2.58)
	for x in [-10, 10]:
		var words := "←   PAYROLL" if x < 0 else "CUP   →"
		plaque(words, Vector3(x, 2.31, 4.18), 2.85, 0.59)


func _writing_set(p: Vector3) -> void:
	# A bank pen in its weighted swivel socket with a short brass retainer.
	_contact(p + Vector3.UP * 0.003, Vector2(0.29, 0.17), 0.08, 0.54)
	_profile(p + Vector3.UP * 0.023, Vector3(0.325, 0.046, 0.19), 0.04, 0.012, INK, &"bronze")
	_profile(p + Vector3.UP * 0.049, Vector3(0.29, 0.012, 0.16), 0.023, 0.005, BRASS, &"brass")
	var socket := Node3D.new()
	add_child(socket)
	socket.position = p + Vector3(-0.058, 0.056, 0)
	socket.rotation.z = -0.48
	round_part(Vector3.UP * 0.042, 0.029, 0.088, BRASS, &"brass", false, socket)
	round_part(Vector3.UP * 0.177, 0.014, 0.203, INK, &"", false, socket)
	round_part(Vector3.UP * 0.257, 0.0165, 0.018, BRASS, &"brass", false, socket)
	_cord(p + Vector3(0.073, 0.3, 0), p + Vector3(0.104, 0.056, 0), Vector3.RIGHT * 0.14, 0.0035, BRASS)


func _cord(start: Vector3, end: Vector3, offset: Vector3, radius: float, tint: Color) -> void:
	var axis := (end - start).cross(offset).normalized()
	var tube := MeshInstance3D.new()
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 17:
		var t := i / 16.0
		var point := start.lerp(end, t) + offset * 4 * t * (1 - t)
		var along := end - start + offset * 4 * (1 - 2 * t)
		var up := along.normalized().cross(axis)
		for j in 9:
			var angle := j * TAU / 8
			var radial := axis * cos(angle) + up * sin(angle)
			surface.set_normal(radial)
			surface.set_uv(Vector2(t, j / 8.0))
			surface.add_vertex(point + radial * radius)
			if i > 0 and j > 0:
				var k := i * 9 + j
				for index in [k - 10, k - 1, k, k - 10, k, k - 9]:
					surface.add_index(index)
	surface.generate_tangents()
	tube.mesh = surface.commit()
	tube.material_override = finish_material(&"brass" if tint == BRASS else &"fabric", tint)
	add_child(tube)


func _teller_window(x: float, staffed: bool) -> void:
	# The pass-through tray sits below a speaking aperture.
	for j in range(-5, 6):
		var bottom := 1.0 if abs(j) > 2 else 1.97 - 0.055 * j * j
		round_part(Vector3(x + j * 0.18, (3.47 + bottom) / 2, -8.12), 0.028, 3.47 - bottom, BRASS)
		if abs(j) <= 2:
			round_part(Vector3(x + j * 0.18, bottom, -8.12), 0.042, 0.074, BRASS)
	var tray := Vector3(x, 1.013, -7.94)
	_profile(tray, Vector3(0.87, 0.026, 0.57), 0.054, 0.011, BRASS, &"brass")
	trim(tray + Vector3.UP * 0.014, Vector3(0.78, 0.005, 0.51), INK, &"fabric")
	_writing_set(Vector3(x + 0.73, 1, -7.76))
	# A flush arched rim ties the shortened grille bars together. Keep the
	# speaking opening clear from the tray to the clerk's eye line.
	_cord(Vector3(x - 0.54, 1.475, -8.12), Vector3(x + 0.54, 1.475, -8.12), Vector3.UP * 0.495, 0.034, BRASS)
	if not staffed:
		trim(tray + Vector3.UP * 0.035, Vector3(0.627, 0.038, 0.148), WALNUT, &"oak")
		plaque("CLOSED", tray + Vector3.UP * 0.139, 0.596, 0.181, 0, RED)
		return
	var slips := Vector3(x - 0.74, 1, -7.812)
	_contact(slips + Vector3.UP * 0.003, Vector2(0.32, 0.313), 0.078, 0.64)
	_profile(slips + Vector3.UP * 0.023, Vector3(0.411, 0.046, 0.37), 0.028, 0.009, WALNUT, &"oak")
	var form := slips + Vector3.UP * 0.071
	trim(form, Vector3(0.337, 0.066, 0.304), IVORY)
	for i in 4:
		trim(form + Vector3(-0.022, 0.034, -0.039 + 0.043 * i), Vector3(0.225, 0.001, 0.005), GREEN)
	lettering("DEPOSIT", form + Vector3(0, 0.035, -0.094), 0.041, RED).rotation.x = -PI / 2
	# Date stamp and ink pad on the staff side.
	var stamp := Vector3(x + 0.46, 1, -8.427)
	_profile(stamp + Vector3.UP * 0.026, Vector3(0.256, 0.052, 0.18), 0.024, 0.007, INK, &"bronze")
	trim(stamp + Vector3.UP * 0.063, Vector3(0.168, 0.028, 0.089), OAK, &"oak")
	round_part(stamp + Vector3.UP * 0.118, 0.024, 0.085, BRASS)
	round_part(stamp + Vector3.UP * 0.176, 0.052, 0.073, RED, &"painted_metal")


func _hall() -> void:
	# A continuous foot rail just below the writing shelf.
	round_part(Vector3(0, 0.163, -7.418), 0.034, 11.79, BRASS).rotation.z = PI / 2
	for i in range(-2, 3):
		var socket := Vector3(i * 2.28, 0.163, -7.418)
		round_part(socket, 0.051, 0.105, BRASS).rotation.z = PI / 2
		round_part(socket + Vector3.FORWARD * 0.112, 0.026, 0.212, BRASS, &"brass", true)
		_contact(socket + Vector3.DOWN * 0.151, Vector2(0.115, 0.3), 0.17, 0.41)
	# The queue sits behind the presentation, leaving a clear central aisle.
	_counter(Vector3(0, 0, -8.1), "UNION   •   1922", 12.2)
	for i in 6:
		var upright := Vector3((i - 2.5) * 2.28, 2.4, -8.1)
		_profile(upright, Vector3(0.119, 2.8, 0.166), 0.028, 0.012, BRASS, &"brass")
		for y in [1.09, 2.26, 3.47]:
			_profile(Vector3(upright.x, y, -8.1), Vector3(0.187, 0.116, 0.215), 0.032, 0.015, BRASS, &"brass")
	for i in 5:
		var x := (i - 2) * 2.28
		_teller_light(x, i + 1)
		_teller_window(x, i % 2 == 0)
	for y in [2.26, 3.47, 3.62]:
		_profile(Vector3(0, y, -8.05), Vector3(12.2, 0.065, 0.12), 0.04, 0.028, BRASS, &"brass")
	for side in [-1, 1]:
		for z in [-1.2, 1.1]:
			_seats(Vector3(side * 5.8, 0, z), 4, RED if z < 0 else ORANGE)
		for z in [3.35, 5.1, 6.85]:
			var p := Vector3(side * 3.3, 0, z)
			_contact(p + Vector3.UP * 0.012, Vector2(0.2, 0.2), 0.23, 0.59)
			round_part(p + Vector3.UP * 0.027, 0.207, 0.054, BRASS)
			round_part(p + Vector3.UP * 0.061, 0.163, 0.029, BRASS)
			round_part(p + Vector3.UP * 0.109, 0.073, 0.07, BRASS)
			round_part(p + Vector3.UP * 0.51, 0.035, 0.96, BRASS)
			round_part(p + Vector3.UP * 0.968, 0.074, 0.061, BRASS)
			var crown := MeshInstance3D.new()
			var ball := SphereMesh.new()
			ball.radius = 0.095
			ball.height = 0.19
			crown.mesh = ball
			crown.material_override = finish_material(&"brass", BRASS)
			crown.position = p + Vector3.UP * 1.06
			add_child(crown)
			if z < 6:
				_cord(p + Vector3.UP * 0.955, p + Vector3(0, 0.955, 1.75), Vector3.DOWN * 0.265, 0.036, RED)
		for x in [5.7, 8]:
			for dx in [-0.6, 0.6]:
				round_part(Vector3(side * x + dx, 9.31, -8.12), 0.017, 0.935, BRASS)
			round_part(Vector3(side * x, 8.855, -8.12), 0.048, 1.78, BRASS).rotation.z = PI / 2
			trim(Vector3(side * x, 6.65, -8.12), Vector3(1.55, 4.41, 0.065), RED, &"fabric")
			lettering("50", Vector3(side * x, 7.2, -8.07), 0.92, BRASS)
			lettering("YEARS", Vector3(side * x, 6.32, -8.07), 0.25)
	_counter(DESKS.mic, "DEDICATION", 2.1, RED)
	round_part(DESKS.mic + Vector3.UP * 1.22, 0.023, 0.44, INK)
	round_part(DESKS.mic + Vector3.UP * 1.47, 0.085, 0.17, INK, &"bronze", true)
	_counter(DESKS.clinic, "PAYROLL CLINIC")
	_paper(DESKS.clinic + Vector3.UP * 1.025, "STAFF ROLL")
	_counter(DESKS.cup, "FOUNDERS’ CUP", 3.7, RED)
	var cup := Node3D.new()
	add_child(cup)
	cup.position = DESKS.cup + Vector3.UP
	cup.scale = Vector3.ONE * 1.42
	Cup.build(cup, true)
	_paper(DESKS.cup + Vector3(0.83, 1.02, 0), "RUBBING")
	for id in ["viewing", "hearing", "rehearsal"]:
		var where: Vector3 = DESKS[id]
		_counter(where, "DEDICATION CARDS" if id == "rehearsal" else "SHARE CERTIFICATES")
		for i in 3:
			_paper(where + Vector3((i - 1) * 0.91, 1.095, 0.12), CARDS[i] if id == "rehearsal" else CLAIMS[i], 0.42)


func cash(parent: Node3D, id: int) -> Node3D:
	var bill := Node3D.new()
	parent.add_child(bill)
	trim(Vector3.ZERO, Vector3(0.44, 0.18, 0.008), Color("#f4ebbd"), &"", 0, bill)
	for y in [-0.078, 0.078]:
		trim(Vector3(0, y, 0.005), Vector3(0.418, 0.006, 0.003), GREEN, &"", 0, bill)
	round_part(Vector3(0, 0, 0.006), 0.063, 0.004, GREEN, &"", true, bill)
	lettering("1", Vector3(0, 0, 0.01), 0.107, IVORY, 0, bill)
	lettering("★", Vector3(-0.14, 0, 0.01), 0.072, GREEN, 0, bill).font = ThemeDB.fallback_font
	lettering(NOTES[id], Vector3(0.14, -0.042, 0.01), 0.039, RED, 0, bill)
	round_part(Vector3(0.14, 0.031, 0.01), 0.032, 0.004, GREEN, &"", true, bill)
	trim(Vector3(0.14, 0.043, 0.014), Vector3(0.003, 0.026, 0.003), IVORY, &"", 0, bill)
	trim(Vector3(0.15, 0.035, 0.014), Vector3(0.023, 0.004, 0.003), IVORY, &"", 0.4, bill)
	trim(Vector3([-0.14, 0.14, -0.14, -0.19][id], 0, 0.016), Vector3(0.007, 0.18, 0.002), OAK, &"", 0.13, bill)
	return bill


func _exhibition() -> void:
	_counter(DESKS.table, "THE FIRST DOLLAR", 4.5, RED)
	_writing_set(DESKS.table + Vector3(1.58, 1, 0.035))
	order.shuffle()
	for i in 3:
		var mount := Node3D.new()
		add_child(mount)
		mount.position = DESKS.table + Vector3(0.91 * (i - 1), 1.24, 0.07)
		mount.rotation.x = -0.45
		_profile(Vector3.ZERO, Vector3(0.84, 0.076, 0.49), 0.034, 0.014, BRASS, &"brass", mount).rotation.x = PI / 2
		# Counter-rotate the foot so its lower face sits on the 1 m worktop.
		var foot := Vector3(0, -0.2175, 0.095).rotated(Vector3.RIGHT, -mount.rotation.x)
		_profile(foot, Vector3(0.79, 0.045, 0.24), 0.035, 0.012, BRASS, &"brass", mount).rotation.x = 0.45
		trim(Vector3(0, 0, 0.035), Vector3(0.78, 0.45, 0.022), RED, &"fabric", 0, mount)
		var bill := cash(mount, order[i])
		bill.position = Vector3(0, 0.045, 0.055)
		bill.scale = Vector3.ONE * 1.43
		lettering("0" + str(i + 1), Vector3(0, -0.143, 0.055), 0.07, IVORY, 0, mount)
		mounts.append(mount)
	add_child(ceremony)
	ceremony.visible = false
	_profile(FRAME, Vector3(0.97, 0.086, 0.49), 0.036, 0.017, BRASS, &"brass", ceremony).rotation.x = PI / 2
	_profile(FRAME + Vector3(0, -0.20, 0), Vector3(1.04, 0.06, 0.24), 0.04, 0.014, BRASS, &"brass", ceremony)
	_contact(FRAME - Vector3.UP * 0.226, Vector2(1, 0.19), 0.11, 0.63, ceremony)
	_contact(BOOK - Vector3.UP * 0.036, Vector2(0.76, 0.53), 0.085, 0.58, ceremony)
	trim(FRAME + Vector3.BACK * 0.04, Vector3(0.88, 0.42, 0.04), RED, &"fabric", 0, ceremony)
	lettering("FRAME", FRAME + Vector3(0, -0.15, 0.065), 0.061, IVORY, 0, ceremony)
	trim(BOOK, Vector3(0.77, 0.065, 0.55), GREEN, &"oak", 0, ceremony)
	trim(BOOK + Vector3.UP * 0.038, Vector3(0.72, 0.025, 0.51), IVORY, &"", 0, ceremony)
	lettering("LEDGER", BOOK + Vector3(0, 0.06, 0.18), 0.056, GREEN, 0, ceremony).rotation.x = -PI / 2
	first = cash(ceremony, 0)
	first.position = BOOK + Vector3(0, 0.065, -0.038)
	first.rotation.x = -PI / 2
	modern = cash(ceremony, 3)
	modern.position = FRAME + Vector3(0, 0.044, 0.085)
	modern.scale = Vector3.ONE * 1.48


func furnish() -> void:
	_kiosk()
	_offices()
	_hall()
	_exhibition()
	_period_details()
	_light_wings()
	customers = Customers.new()
	add_child(customers)
	customers.build(self)


func _period_details() -> void:
	# Potted palms and standard lamps on both sides of the hall.
	for i in [-1, 1]:
		for z in [7.9, 11.5]:
			var at := Vector3(i * 11.75, 0, z)
			round_part(at + Vector3.UP * 0.3, 0.41, 0.6, OAK, &"oak")
			round_part(at + Vector3.UP * 0.59, 0.435, 0.062, BRASS)
			for k in 12:
				var stem := Node3D.new()
				add_child(stem)
				stem.position = at + Vector3.UP * 0.53
				stem.rotation.y = k * 2.4
				var leaf := trim(Vector3(0.15, 0.45, 0), Vector3(0.08, 0.82 + 0.12 * (k % 4), 0.22), GREEN.lightened(0.09 * (k % 3)), &"", -0.24 - 0.24 * (k % 3), stem)
				leaf.rotation.x = 0.18
		var p := Vector3(i * 7.65, 0, 3.78)
		if i == -1:
			p = Vector3(-12.15, 0, 3.7)
		round_part(p + Vector3.UP * 0.045, 0.23, 0.09, INK)
		round_part(p + Vector3.UP, 0.026, 1.95, BRASS)
		round_part(p + Vector3.UP * 2, 0.25, 0.37, GLARE, &"lamp")
		round_part(p + Vector3.UP * 2.21, 0.26, 0.052, BRASS)
	for side in [-1, 1]:
		var x: float = side * 17.5
		plaque("TRUST HEARING" if side < 0 else "REHEARSAL", Vector3(x, TOP + 2.75, -0.19), 3.78, 0.51, PI)
	# Base rail, work ledge and sorting shelves under the louvres.
	trim(Vector3(0, 0.46, -12.49), Vector3(12.44, 0.92, 0.664), WALNUT, &"oak")
	_profile(Vector3(0, 0.93, -12.47), Vector3(12.5, 0.082, 0.765), 0.05, 0.019, GREEN, &"marble")
	_contact(Vector3(0, 0.014, -12.49), Vector2(12.44, 0.67), 0.51, 0.78)
	for x in [-5.45, -2.12, 1.73, 4.09]:
		for i in 5:
			var height := 0.291 + 0.031 * (i % 3)
			var binder := Vector3(x + i * 0.113, 0.971 + height / 2, -12.31)
			trim(binder, Vector3(0.101, height, 0.234), [GREEN, RED, OAK][i % 3], &"fabric")
			trim(binder + Vector3(0, 0.032, 0.119), Vector3(0.067, 0.076, 0.006), IVORY)
	# Louvred cover behind the tellers.
	for x in [-4.5, 0, 4.5]:
		trim(Vector3(x, 2.12, -12.74), Vector3(3.82, 2.43, 0.13), GREEN, &"oak")
		for j in 11:
			trim(Vector3(x, 1.04 + j * 0.21, -12.59), Vector3(3.88, 0.11, 0.16), OAK, &"oak").rotation.x = 0.32
