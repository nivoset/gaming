extends "res://scripts/bank/architecture.gd"

const OPAL := Color("#ffe6b0")
const TASK := Color("#ffdaa0")
var _local_lights: Array[Light3D] = []
var _lower_lights: Dictionary[Light3D, float] = {}
var _upper_lights: Dictionary[Light3D, float] = {}
var _last_descent := -1.0


# Keep both ends of the west stairs illuminated. Beyond the stairwell the
# slab hides the other floor, so its lights can leave the OpenGL light list.
func _zone_lights() -> void:
	for node in get_children():
		if not node is Light3D or node is DirectionalLight3D:
			continue
		var light := node as Light3D
		var p := light.position
		if p.y < 0:
			if p.z < -7 and p.x > -11 and p.x < -4:
				continue
			_lower_lights[light] = light.light_energy
			light.hide()
		elif absf(p.x) > 11 or p.z > 13 or (light is SpotLight3D and light.spot_range < 1.0):
			# Small reading lights and the distant wings fade before culling.
			# Run the short pools on a tighter radius than the ceiling fittings.
			var task_lamp: bool = light is SpotLight3D and light.spot_range < 1.0
			light.distance_fade_enabled = true
			light.distance_fade_begin = 3.8 if task_lamp else 13
			light.distance_fade_length = 2.1 if task_lamp else 4.5
			_local_lights.append(light)
			_upper_lights[light] = light.light_energy
			light.hide()
		elif p.x > -4 or p.z < -6 or p.y > 6:
			_upper_lights[light] = light.light_energy


func _light_floor(height: float, eye: Vector3) -> void:
	# While walking down the west stair, the landing and the two adjacent
	# pendants stay on as the rooms beyond the stairwell fade out of sight.
	var descent := clampf(-height, 0.0, -LOW)
	if not is_equal_approx(_last_descent, descent):
		_last_descent = descent
		var blend := smoothstep(0, -LOW, descent)
		bank_environment.ambient_light_energy = lerpf(HALL_ENERGY, 0.158, blend)
		bank_environment.ambient_light_color = HALL_FILL.lerp(Color("#b7cde6"), blend)
		var hall := 1.0 - smoothstep(1.2, 2.0, descent)
		var basement := smoothstep(2.0, 2.8, descent)
		for light in _upper_lights:
			light.light_energy = _upper_lights[light] * hall
			light.visible = hall > 0
		for light in _lower_lights:
			light.light_energy = _lower_lights[light] * basement
			light.visible = basement > 0
	if descent < 2.0:
		for light in _local_lights:
			var limit := light.distance_fade_begin + light.distance_fade_length + 0.4
			light.visible = eye.distance_squared_to(light.position) < limit * limit


func _lights() -> void:
	super._lights()
	# The aisle is lit by the high windows. Lower drums mark the two seating
	# runs and the larger central shades mark the lectern and the exhibition.
	for x in [-6.5, 6.5]:
		for z in [-3.62, 3.1, 9.2]:
			var p := Vector3(x, 5.54, z)
			_drum(p, 0.47)
			_downlight(p + Vector3.DOWN * 0.45, TASK, 2.15, 7.21, 46)
		# Rake each hanging banner and the edge of the clock surround.
		_aim(Vector3(x, 5.11, -3.74), Vector3(x * 0.84, 6.82, -8.15), Color("#ffd48f"), 3.16, 7.45, 42)
	for z in [-3.62, 3.6, 9.2]:
		var p := Vector3(0, 8.52, z)
		_drum(p, 0.57)
		_bounce(p + Vector3.UP * 0.57, Color("#ffdb9f"), 1.12, 4.96)
	# Tilt the key toward the displayed bills and keep specular off the paper.
	_aim(Vector3(-0.32, 8, 3.92), Vector3(0, 1.1, 3.49), Color("#ffdfae"), 2.56, 9.57, 23, true, 0.12)
	_aim(Vector3(0.17, 7.99, -3.46), Vector3(0, 3.85, -8.09), Color("#ffe2af"), 3.12, 9.21, 36, false, 0.12)
	_aim(Vector3(0, 7.98, 9.07), Vector3(0, 1.45, 2.32), Color("#ffdbaf"), 4.44, 13.08, 32, false, 0.15)
	# A little diffuse daylight at the glass keeps the room legible when
	# looking back toward the entrance.
	for x in [-6, 6]:
		_aim(Vector3(x, 5.52, 12.6), Vector3(x * 0.5, 1.4, 6.15), Color("#c7e5ff"), 1.88, 11.6, 54, false, 0.16)
	# Warm cross-light on Collins and the velvet queue ropes.
	_aim(Vector3(6.46, 5.08, 3.25), Vector3(2.08, 1.45, 5.11), Color("#ffda9d"), 2.44, 7.95, 36)
	_teller_canopy()


func _drum(center: Vector3, radius: float) -> void:
	var suspension := 10 - center.y
	round_part(center + Vector3.UP * suspension / 2, 0.032, suspension, BRASS)
	round_part(Vector3(center.x, 9.94, center.z), 0.237, 0.132, BRASS)
	round_part(center + Vector3.UP * 0.415, radius * 0.51, 0.089, BRASS)
	round_part(center, radius, 0.693, OPAL, &"lamp")
	for side in [-1, 1]:
		round_part(center + Vector3.UP * side * 0.35, radius + 0.052, 0.084, BRASS)
		round_part(center + Vector3.UP * side * 0.274, radius + 0.01, 0.019, BRASS)
	round_part(center + Vector3.DOWN * 0.397, radius * 0.89, 0.028, OPAL, &"lamp")
	round_part(center + Vector3.DOWN * 0.42, 0.084, 0.043, BRASS)
	for i in 8:
		var angle := i * TAU / 8
		round_part(center + Vector3(sin(angle), 0, cos(angle)) * radius, 0.013, 0.67, BRASS)


func _bounce(at: Vector3, tint: Color, energy: float, reach: float) -> void:
	var spill := OmniLight3D.new()
	spill.position = at
	spill.light_color = tint
	spill.light_energy = energy
	spill.light_specular = 0.16
	spill.omni_range = reach
	spill.omni_attenuation = 0.76
	add_child(spill)


func _teller_canopy() -> void:
	var p := Vector3(0, 3.72, -7.96)
	_profile(p, Vector3(12.36, 0.328, 1.59), 0.11, 0.022, WALNUT, &"oak")
	for y in [-0.155, 0.155]:
		_profile(p + Vector3.UP * y, Vector3(12.45, 0.045, 1.66), 0.107, 0.014, BRASS, &"brass")
	for x in [-5.7, -2.28, 2.28, 5.7]:
		round_part(Vector3(x, 3.978, -8.6), 0.069, 0.21, BRASS)
	for x in [-3.9, 3.9]:
		_aim(Vector3(x, 3.71, -10.19), Vector3(x * 0.77, 1.89, -12.59), Color("#ffd595"), 2.45, 5.22, 54)
		_strip(Vector3(x, 3.81, -10.19), Color("#ffdfb4"), 0.78)
		# Cast the shadow of the speaking grilles onto the customer tiles.
		_aim(Vector3(x, 3.66, -10.04), Vector3(x * 1.14, 0, -5.62), Color("#ffd894"), 2.91, 7.7, 31, true, 0.11)
		var lamp := Vector3(x * 1.872, 2.76, -12.55)
		round_part(lamp + Vector3.FORWARD * 0.24, 0.21, 0.13, BRASS, &"brass", true)
		round_part(lamp + Vector3.FORWARD * 0.137, 0.054, 0.27, BRASS, &"brass", true)
		round_part(lamp, 0.148, 0.72, OPAL, &"lamp")
		for side in [-1, 1]:
			round_part(lamp + Vector3.UP * side * 0.365, 0.171, 0.06, BRASS)
		_bounce(lamp + Vector3.BACK * 0.19, Color("#ffcc80"), 0.93, 4.87)


func _teller_light(x: float, number: int) -> void:
	var staffed := number % 2 == 1
	var sign_at := Vector3(x, 2.79, -7.921)
	for side in [-1, 1]:
		round_part(sign_at + Vector3(0.307 * side, 0.506, 0), 0.013, 0.52, BRASS)
	plaque("%02d" % number, sign_at, 0.91, 0.531)
	var hood := Vector3(x, 3.507, -7.48)
	_profile(hood, Vector3(1.64, 0.124, 0.418), 0.046, 0.014, INK, &"bronze")
	_profile(hood + Vector3.DOWN * 0.069, Vector3(1.55, 0.036, 0.35), 0.04, 0.012, OPAL, &"lamp")
	# Keep the customer's side of each tray bright, with softer pools
	# at the two untended windows. The centre light throws the pen shadow.
	_downlight(hood + Vector3(0, -0.112, 0.1), TASK, 2.35 if staffed else 0.98, 4.88, 36, number == 3)
	if staffed:
		_aim(Vector3(x - 0.41, 3.24, -7.4), Vector3(x, 1.54, -9.06), Color("#ffe3b9"), 2.89, 4.01, 36, false, 0.17)


func _light_wings() -> void:
	for side in [-1, 1]:
		var x := -14.5 if side < 0 else 16.7
		var z := 2.5 if side < 0 else 4.5
		var work := Vector3(x, 3.81, z + 1.08)
		_strip(work, Color("#ffdfaf"), 1.2)
		_aim(work + Vector3.DOWN * 0.14, Vector3(x, 1.32, z - 0.84), TASK, 1.84, 5.22, 43, true, 0.2)
		_strip(Vector3(x, 3.81, -4.1), Color("#ffdfac"), 1.95)
		# The back wall and posters get light from the last row of fittings.
		for y in [3.81, 9.3]:
			var fitting := Vector3(side * 16, y, -9.45)
			_strip(fitting, OPAL, 1.62)
			_aim(fitting + Vector3.DOWN * 0.15, Vector3(side * 16, y - 1.84, -12.67), TASK, 2.54, 6.1, 41)
		var hearing := Vector3(-15, 9.3, -5.1) if side < 0 else Vector3(17.5, 9.3, -7.42)
		_strip(hearing, Color("#ffe7bd"), 1.23)
		_aim(hearing + Vector3.DOWN * 0.16, hearing + Vector3(0, -3.68, -2.8), TASK, 2.77, 7.41, 37, true)
		for depth in [4.95, 9.3]:
			_strip(Vector3(side * 15.8, 9.3, depth), Color("#f7e5c4"), 3.02)
		_aim(Vector3(side * 20.41, 7.36, 7.66), Vector3(side * 15, 5.2, 6.8), Color("#d4ebff"), 2.12, 8.73, 52, false, 0.08)
		_side_wall(side)
	# The arcade stairs and the centre of the bridge borrow light from
	# cylinders recessed into the ceiling between the walnut beams.
	for p in [Vector3(13, 9.93, -2.7), Vector3(0, 9.93, -9.91)]:
		round_part(p, 0.275, 0.16, INK)
		round_part(p + Vector3.DOWN * 0.077, 0.232, 0.039, OPAL, &"lamp")
	_downlight(Vector3(13, 9.81, -2.7), TASK, 3.15, 10.25, 30, true)
	# Reading lamps next to the stairs.
	for x in [-12.15, 7.65]:
		_bounce(Vector3(x, 1.96, 3.77), Color("#ffca7d"), 1.18, 3.14)
	_aim(Vector3(6.28, 5.06, -3.64), Vector3(3.9, 1.45, -4.15), OPAL, 2.32, 6.35, 34)
	_aim(Vector3(-6.36, 5.07, 3), Vector3(-8, 1.4, 1.97), TASK, 1.91, 6.63, 39)
	_aim(Vector3(0, 9.8, -9.91), Vector3(0, 6.18, -12.73), TASK, 2.18, 6.91, 56)


func _side_wall(side: int) -> void:
	# The walnut dado and stone skirting return behind the benches.
	for level in [0.0, TOP]:
		var length := 25.58 if level == 0 else 12.78
		var center := Vector3(side * 20.748, level, 0 if level == 0 else -6.44)
		trim(center + Vector3.UP * 0.57, Vector3(0.11, 1.14, length), WALNUT, &"oak")
		trim(center + Vector3.UP * 0.13, Vector3(0.157, 0.26, length), GREEN, &"marble")
		trim(center + Vector3.UP * 1.17, Vector3(0.15, 0.061, length), BRASS)
		_contact(center + Vector3.UP * 0.009, Vector2(0.17, length), 0.51, 0.61)
		for z in ([-6.7, 1.65, 9.04] if level == 0 else [-6.7]):
			var fixture := Vector3(side * 20.51, level + 2.66, z)
			trim(fixture + Vector3.RIGHT * side * 0.25, Vector3(0.109, 0.86, 0.296), WALNUT, &"oak")
			trim(fixture + Vector3.RIGHT * side * 0.091, Vector3(0.21, 0.075, 0.067), BRASS)
			round_part(fixture, 0.121, 0.647, OPAL, &"lamp")
			for end in [-1, 1]:
				round_part(fixture + Vector3.UP * end * 0.33, 0.145, 0.066, BRASS)
			_bounce(fixture - Vector3.RIGHT * side * 0.17, Color("#ffbe6e"), 0.87, 3.86)
		var back := Vector3(side * 15.36, level, -12.769)
		trim(back + Vector3.UP * 0.123, Vector3(10.84, 0.246, 0.15), GREEN, &"marble")
		_contact(back + Vector3.UP * 0.008, Vector2(10.84, 0.162), 0.47, 0.6)


func _strip(at: Vector3, tint: Color, energy: float) -> void:
	var drop := 10 - at.y if at.y > TOP else 0.32
	for side in [-1, 1]:
		round_part(at + Vector3(side, drop / 2, 0), 0.018, drop, BRASS)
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
