extends "res://scripts/venue_geometry.gd"

const Finishes := preload("res://scripts/bank/finishes.gd")
const Millwork := preload("res://scripts/bank/millwork.gd")
const Paper := preload("res://scripts/den_paper.gd")
const HALL_FILL := Color("#c2d2e4")
const HALL_ENERGY := 0.145
const TOP := 4.4
const LOW := -4.4
const STONE := Color("#e8d6ac")
const WALNUT := Color("#6c3926")
const OAK := Color("#a36942")
const GREEN := Color("#19493f")
const BRASS := Color("#e3b35e")
const RED := Color("#8c3030")
const INK := Color("#222f32")
const IVORY := Color("#fff0bf")
const GLARE := Color("#ffeab0")
const STEEL := Color("#abbab9")
const GUNMETAL := Color("#415257")
const ORANGE := Color("#d96527")
var finishes := {}
var bank_environment := Environment.new()
var display_font := Paper.face(Paper.TITLE, 740)


var _profiles := {}
var _footprints := {}


func _profile(at: Vector3, size: Vector3, corner: float, arris: float, tint: Color, finish: StringName, parent: Node3D = self) -> MeshInstance3D:
	var key := [size, corner, arris]
	if not _profiles.has(key):
		_profiles[key] = Millwork.slab(size, corner, arris)
	var part := MeshInstance3D.new()
	part.mesh = _profiles[key]
	part.material_override = finish_material(finish, tint)
	part.position = at
	parent.add_child(part)
	return part


func _contact(at: Vector3, area: Vector2, spread: float, opacity: float, parent: Node3D = self) -> void:
	var key := [area, spread, opacity]
	if not _footprints.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://scripts/bank/contact.gdshader")
		mat.set_shader_parameter("footprint", area)
		mat.set_shader_parameter("spread", spread)
		mat.set_shader_parameter("opacity", opacity)
		var plane := PlaneMesh.new()
		plane.size = area + Vector2.ONE * spread * 2
		plane.material = mat
		_footprints[key] = plane
	var node := MeshInstance3D.new()
	node.mesh = _footprints[key]
	node.position = at
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)


func finish_material(key: StringName, tint: Color) -> StandardMaterial3D:
	# Brass is used for railings, frames, lettering surrounds and hardware.
	# Other bronze requests include iron, clock hands and the steel vault.
	if key == &"bronze" and tint in [STEEL, GUNMETAL]:
		key = &"steel"
	if tint == BRASS and key in [&"", &"bronze"]:
		key = &"brass"
	if key == &"":
		return super.finish_material(key, tint)
	if not finishes.has(key):
		finishes[key] = {}
	if not finishes[key].has(tint):
		finishes[key][tint] = Finishes.make(key, tint)
	return finishes[key][tint]


func trim(at: Vector3, size: Vector3, tint: Color, key := &"", angle := 0.0, parent: Node3D = self) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.position = at
	part.rotation.z = angle
	part.material_override = finish_material(key, tint)
	parent.add_child(part)
	return part


func round_part(at: Vector3, r: float, h: float, tint: Color, key := &"bronze", face := false, parent: Node3D = self) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = r
	mesh.bottom_radius = r
	mesh.height = h
	mesh.radial_segments = 48 if r > 0.25 else 24
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	node.material_override = finish_material(key, tint)
	if face:
		node.rotation.x = PI / 2
	parent.add_child(node)
	return node


func lettering(words: String, at: Vector3, height: float, tint := IVORY, yaw := 0.0, parent: Node3D = self) -> Label3D:
	var label := Label3D.new()
	label.position = at
	label.rotation.y = yaw
	label.text = words
	label.modulate = tint
	label.font = display_font
	label.font_size = 74
	label.outline_size = 0
	label.pixel_size = height / 74.0
	parent.add_child(label)
	return label


func plaque(words: String, at: Vector3, width: float, height := 0.46, yaw := 0.0, tint := GREEN) -> void:
	var plate := Node3D.new()
	plate.position = at
	plate.rotation.y = yaw
	add_child(plate)
	trim(Vector3.ZERO, Vector3(width, height, 0.075), BRASS, &"bronze", 0, plate)
	trim(Vector3(0, 0, 0.04), Vector3(width - 0.055, height - 0.055, 0.02), tint, &"", 0, plate)
	lettering(words, Vector3(0, 0, 0.055), minf(height * 0.58, (width - 0.16) / (0.68 * words.length())), IVORY, 0, plate)


func _lights() -> void:
	var sky := ShaderMaterial.new()
	sky.shader = preload("res://scripts/bank/hall_sky.gdshader")
	var env := bank_environment
	env.sky = Sky.new()
	env.sky.sky_material = sky
	env.sky.process_mode = Sky.PROCESS_MODE_QUALITY
	env.background_mode = Environment.BG_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = HALL_FILL
	env.ambient_light_energy = HALL_ENERGY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.94
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-31, -12, 0)
	sun.light_color = Color("#ffdfac")
	sun.light_energy = 0.52
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 42
	sun.shadow_bias = 0.05
	add_child(sun)


# A cone limits spill between the public floor and the basement.
func _downlight(at: Vector3, tint: Color, energy: float, reach: float, angle: float, shadows := false) -> void:
	var pool := SpotLight3D.new()
	pool.position = at
	pool.rotation.x = -PI / 2
	pool.light_color = tint
	pool.light_energy = energy
	pool.spot_angle = angle
	pool.spot_angle_attenuation = 1.45
	pool.spot_range = reach
	pool.spot_attenuation = 0.88
	pool.shadow_enabled = shadows
	pool.shadow_bias = 0.028
	pool.light_specular = 0.72
	add_child(pool)


# Each floor is cut around its own staircase. Only the treads are decorative.
func _slab(x0: float, x1: float, z0: float, z1: float, y: float, mat := &"terrazzo") -> void:
	if y >= 0.0 and mat != &"concrete":
		trim(Vector3((x0 + x1) / 2, y - 0.333, (z0 + z1) / 2), Vector3(x1 - x0, 0.025, z1 - z0), Color("#d5c4a4"), &"plaster")
	box("Floor", Vector3((x0 + x1) / 2, y - 0.16, (z0 + z1) / 2), Vector3(x1 - x0, 0.32, z1 - z0), Color("#b7aca0") if y == LOW else STONE, true, mat)


func _stairs(x: float, top: float, up: bool) -> void:
	var lower := Vector3(x, top - TOP, 2 if up else -6.8)
	var higher := Vector3(x, top, -6.8 if up else 2)
	stair("Community" if up else "Appointments", lower, higher, 3.2, RED, &"carpet")
	for side in [-1, 1]:
		var edge: float = x + side * 1.6
		var rail := box("Rail", Vector3(edge, top - 1.64, -2.4), Vector3(0.12, 1.12, 9.84), WALNUT, true, &"oak")
		rail.rotation.x = atan(0.5 if up else -0.5)
		var cap := _profile(Vector3(edge, top - 1, -2.4), Vector3(0.16, 0.08, 9.88), 0.05, 0.035, BRASS, &"brass")
		cap.rotation.x = rail.rotation.x
		# Close the well at the high floor and the underside of the rising stair.
		if up:
			box("Stringer", Vector3(edge, 1.35, -2.4), Vector3(0.12, 2.7, 8.8), GREEN, true, &"marble")
		else:
			box("Well", Vector3(edge, -1.5, -2.4), Vector3(0.12, 3, 8.8), GREEN, true, &"marble")
		_balustrade(Vector3(edge, top, -2.4), 8.8, true)
	if up:
		_balustrade(Vector3(x, top, 2.05), 3.24, false)
		box("Under stair", Vector3(x, 1.55, -6.81), Vector3(3.2, 3.1, 0.11), WALNUT, true, &"oak")
	else:
		_balustrade(Vector3(x, top, -6.8), 3.24, false)
		box("Under stair", Vector3(x, LOW + 1.7, 2), Vector3(3.2, 3.4, 0.11), WALNUT, true, &"oak")
	var at := Vector3(x, 2.78, 2.23)
	plaque("UP   /   HEARING   •   REHEARSAL" if up else "DOWN   /   PRIVATE VIEWING", at, 4.1, 0.48)
	for side in [-1, 1]:
		trim(at + Vector3(side * 1.58, -0.95, 0), Vector3(0.055, 1.91, 0.055), BRASS, &"bronze")


func _balustrade(at: Vector3, length: float, along_z: bool) -> void:
	var axis := Vector3.BACK if along_z else Vector3.RIGHT
	box("Brass rail", at + Vector3.UP * 0.51, axis * (length - 0.12) + Vector3(0.12, 1.02, 0.12), GREEN, true, &"marble")
	_profile(at + Vector3.UP * 1.06, axis * length + Vector3(0.16, 0.09, 0.16), 0.065, 0.039, BRASS, &"brass")
	_profile(at + Vector3.UP * 0.15, axis * length + Vector3(0.15, 0.055, 0.15), 0.04, 0.023, BRASS, &"brass")
	for i in ceili(length):
		_profile(at + axis * (i + 0.5 - length / 2) + Vector3.UP * 0.58, Vector3(0.14, 0.89, 0.14), 0.029, 0.008, BRASS, &"brass")


func shell() -> void:
	_lights()
	# Keep the window, counter and wing pools on separate floor sections.
	for bay in [[-21, -9.6], [-6.4, 10], [10, 21]]:
		for run in [[-13, -5], [-5, 2], [2, 8], [8, 13]]:
			_slab(bay[0], bay[1], run[0], run[1], 0)
	_slab(-9.6, -6.4, -13, -6.8, 0)
	_slab(-9.6, -6.4, 2, 13, 0)
	# Split the public floor at the stairwell to keep the local light lists
	# within the Compatibility renderer's per-mesh limit.
	for bay in [[-21, -11.26], [-11.26, -4.55], [-4.55, 4]]:
		_slab(bay[0], bay[1], -13, -2.56, LOW, &"tile")
		_slab(bay[0], bay[1], -2.56, 8, LOW, &"tile")
	_slab(-21, -10, -13, 13, TOP, &"parquet")
	_slab(-10, 10, -13, -8.4, TOP, &"parquet")
	_slab(10, 11.4, -13, 13, TOP, &"parquet")
	_slab(14.6, 21, -13, 13, TOP, &"parquet")
	_slab(11.4, 14.6, -13, -6.8, TOP, &"parquet")
	_slab(11.4, 14.6, 2, 13, TOP, &"parquet")
	_stairs(-8, 0, false)
	_stairs(13, TOP, true)
	_balustrade(Vector3(0, TOP, -8.4), 20, false)
	for side in [-1, 1]:
		_balustrade(Vector3(side * 10, TOP, 2.3), 21.4, true)
		trim(Vector3(side * 10, 4.2, 2.3), Vector3(0.22, 0.43, 21.4), BRASS, &"bronze")
		for z in [-8.1, 3.7, 10.8]:
			var p := Vector3(side * 10, 0, z)
			box("Fluted pier", p + Vector3.UP * 4.95, Vector3(0.86, 9.9, 0.84), STONE, true, &"ashlar")
			for d in [-0.26, 0, 0.26]:
				trim(p + Vector3(d, 5, 0.426), Vector3(0.08, 9.7, 0.038), Color("#beaa84"))
			for h in [0.26, 3.84, 9.6]:
				trim(p + Vector3.UP * h, Vector3(1.13, 0.36, 1.13), GREEN, &"marble")
				trim(p + Vector3.UP * (h + 0.21), Vector3(1.18, 0.07, 1.18), BRASS, &"bronze")
		box("Outside wall", Vector3(side * 21, 5, 0), Vector3(0.4, 10, 26), STONE, true, &"ashlar")
		# Windows looking into the two upper wings.
		for z in [5.4, 9.7]:
			trim(Vector3(side * 20.76, 6.81, z), Vector3(0.055, 3.37, 3.65), Color("#d9e8ed"), &"lamp")
			trim(Vector3(side * 20.65, 5.095, z), Vector3(0.32, 0.103, 3.79), GREEN, &"marble")
			# Partly lowered blinds break up the frosted upper-office glass.
			var slats := 9 if z < 8 else 5
			for k in slats:
				trim(Vector3(side * 20.575, 8.395 - k * 0.123, z), Vector3(0.143, 0.024, 3.58), STONE, &"painted_metal").rotation.z = side * 0.59
			for dz in [-1.31, 1.31]:
				trim(Vector3(side * 20.49, 8.48 - slats * 0.0615, z + dz), Vector3(0.021, slats * 0.123, 0.04), OAK, &"fabric")
			for y in [6.23, 7.86, 8.5]:
				trim(Vector3(side * 20.68, y, z), Vector3(0.14, 0.083, 3.7), INK)
			for dz in [-1.8, -0.9, 0, 0.9, 1.8]:
				trim(Vector3(side * 20.68, 6.81, z + dz), Vector3(0.14, 3.4, 0.085), INK)
	for x in [-15.5, 0, 15.5]:
		for y in [2.2, 7.2]:
			box("North wall", Vector3(x, y, -13), Vector3(20 if x == 0 else 11, 4.4 if y < 4 else 5.6, 0.34), STONE, true, &"ashlar")
	box("Ceiling", Vector3(0, 10.15, 0), Vector3(42.4, 0.3, 26.4), STONE, true, &"plaster")
	for x in range(-10, 11, 5):
		trim(Vector3(x, 9.79, 0), Vector3(0.32, 0.43, 26), WALNUT, &"oak")
	for z in range(-12, 13, 4):
		trim(Vector3(0, 9.85, z), Vector3(21, 0.31, 0.28), OAK, &"oak")
	# Inlaid border and a pair of runners leading into the building.
	for x in [-8.85, -7, 7, 8.85]:
		trim(Vector3(x, 0.003, 7.5), Vector3(0.09, 0.006, 11), GREEN)
	for z in [-7, 8, 11.5]:
		trim(Vector3(0, 0.004, z), Vector3(19, 0.008, 0.09), GREEN)
	for x in [0, 16]:
		trim(Vector3(x, 0.012, 10.7), Vector3(3.66, 0.018, 4.65), RED, &"carpet")
		for dx in [-1.67, 1.67]:
			trim(Vector3(x + dx, 0.023, 10.7), Vector3(0.045, 0.008, 4.65), BRASS)
	_front()
	_clock()
	_street()


func _front() -> void:
	var openings := [Rect2(-2, 0, 4, 3.5), Rect2(14, 0, 4, 3.5)]
	for x in [-16, -6, 6]:
		openings.append(Rect2(x - 2.7, 1.1, 5.4, 7.7))
		var glass := box("Cathedral glass", Vector3(x, 4.95, 13), Vector3(5.4, 7.7, 0.06), Color(0.82, 0.92, 0.96, 0.22))
		glass.collision_layer = GLASS
		var pane := glass.get_node("Surface").material_override as StandardMaterial3D
		pane.emission_enabled = true
		pane.emission = Color("#c5e2f4")
		pane.emission_energy_multiplier = 0.62
		glass.get_node("Surface").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for dx in [-2.65, -1.32, 0, 1.32, 2.65]:
			trim(Vector3(x + dx, 4.95, 13), Vector3(0.098, 7.8, 0.24), INK)
		for y in [1.1, 4.4, 7.65, 8.8]:
			trim(Vector3(x, y, 13), Vector3(5.4, 0.13, 0.26), INK)
	wall("Facade", Vector3(0, 5, 13), Vector3(42, 10, 0.32), STONE, openings, 0, &"ashlar")
	for x in [0, 16]:
		plaque("CLOCK STEPS" if x == 0 else "ARCADE EXIT", Vector3(x, 3.75, 12.76), 3.96, 0.51, PI, RED)
		plaque("MAIN HALL" if x == 0 else "EXHIBITION", Vector3(x, 3.82, 13.25), 4.1, 0.6)
		for dx in [-2, 2]:
			trim(Vector3(x + dx, 1.76, 13), Vector3(0.15, 3.52, 0.49), BRASS, &"bronze")
	for x in [-20, -11, -2.6, 2.6, 11, 19.6]:
		box("Limestone column", Vector3(x, 4.6, 13.46), Vector3(0.88, 9.2, 0.74), STONE, true, &"ashlar")
		for y in [0.35, 8.85]:
			trim(Vector3(x, y, 13.46), Vector3(1.25, 0.7, 1.1), GREEN, &"marble")
	trim(Vector3(0, 9.6, 13.38), Vector3(42.66, 1.11, 0.86), GREEN, &"marble")
	lettering("U N I O N    M E R C A N T I L E    B A N K", Vector3(0, 9.6, 13.85), 0.84, BRASS)
	for h in [9, 10.2]:
		trim(Vector3(0, h, 13.39), Vector3(42.9, 0.15, 1.1), BRASS, &"bronze")
	plaque("UNION   MERCANTILE", Vector3(0, 5.08, 13.24), 4.2, 0.76)
	lettering("1922    •    1972", Vector3(0, 6.27, 13.2), 0.51, GREEN)


func _clock() -> void:
	trim(Vector3(0, 6.96, -8.22), Vector3(7.6, 6, 0.25), GREEN, &"marble")
	for side in [-1, 1]:
		for d in [3.48, 3.7]:
			trim(Vector3(side * d, 7, -8.03), Vector3(0.07, 6, 0.09), BRASS, &"bronze")
	for i in 3:
		round_part(Vector3(0, 7.35, -8 + i * 0.1), [2.08, 1.98, 1.89][i], 0.13, [BRASS, INK, GLARE][i], &"lamp" if i == 2 else &"bronze", true)
	for i in 60:
		var a := i * TAU / 60
		var length := 0.25 if i % 5 == 0 else 0.086
		trim(Vector3(-sin(a), cos(a), 0) * (1.82 - length / 2) + Vector3(0, 7.35, -7.7), Vector3(0.07 if i % 5 == 0 else 0.024, length, 0.045), INK, &"", a)
	for hand in [[-PI / 3, 1.56], [PI * 11 / 36, 1.14]]:
		var a: float = hand[0]
		trim(Vector3(-sin(a), cos(a), 0) * (hand[1] * 0.5) + Vector3(0, 7.35, -7.64), Vector3(0.106, hand[1], 0.07), INK, &"", a)
	round_part(Vector3(0, 7.35, -7.58), 0.135, 0.08, BRASS, &"bronze", true)
	lettering("U N I O N   M E R C A N T I L E", Vector3(0, 4.85, -7.99), 0.34, BRASS)


func _street() -> void:
	_slab(-24, 24, 13, 25, 0, &"concrete")
	box("Road", Vector3(0, -0.22, 32), Vector3(92, 0.4, 14), INK)
	for x in [-21, 21]:
		box("Street corner", Vector3(x, 1, 19), Vector3(1.1, 2, 12), STONE, true, &"ashlar")
	box("Tram rail", Vector3(0, 0.53, 24.35), Vector3(42, 1.06, 0.12), GREEN)
	trim(Vector3(0, 1.1, 24.35), Vector3(42, 0.085, 0.16), BRASS, &"bronze")
	for x in range(-40, 41, 8):
		var h := 8.4 + posmod(x, 7)
		trim(Vector3(x, h / 2, 38), Vector3(7.98, h, 6), [RED, OAK, STONE, GREEN][posmod(x / 8, 4)], &"brick")
		for y in range(2, int(h), 3):
			for dx in [-2.45, 0, 2.45]:
				trim(Vector3(x + dx, y, 34.9), Vector3(1.52, 2.1, 0.13), INK)
				trim(Vector3(x + dx, y - 1.06, 34.9), Vector3(1.7, 0.12, 0.24), IVORY)
	for x in [-16, -7, 7, 17]:
		round_part(Vector3(x, 1.85, 21), 0.078, 3.7, INK)
		round_part(Vector3(x, 3.92, 21), 0.27, 0.69, GLARE, &"lamp")
		round_part(Vector3(x, 4.3, 21), 0.36, 0.1, INK)
		box("Planter", Vector3(x, 0.39, 21), Vector3(1.3, 0.78, 1.3), STONE, true, &"ashlar")
