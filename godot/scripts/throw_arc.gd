extends Node3D

# World-space preview and projectile share a fixed-step path. Never draw through
# a wall. Glass blocks the object even though it does not block a witness.
const STEP := 1.0 / 60.0
const GRAVITY := Vector3(0, -9.81, 0)
const SPEED := 7.8
const MAX_STEPS := 150
const WORLD := 1 | 8
const GOLD := Color("#ffd17a")
const CREAM := Color("#fff3ca")

var path := PackedVector3Array()
var normal := Vector3.ZERO
var flying := false
var _age := 0.0
var _mesh := ImmediateMesh.new()
var _guide := MeshInstance3D.new()
var _coin := MeshInstance3D.new()
var _clink := AudioStreamPlayer3D.new()
var _query := PhysicsRayQueryParameters3D.new()


func _ready() -> void:
	name = "Throw arc"
	_query.collision_mask = WORLD
	_query.hit_from_inside = true
	var ink := StandardMaterial3D.new()
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.vertex_color_use_as_albedo = true
	ink.cull_mode = BaseMaterial3D.CULL_DISABLED
	_guide.mesh = _mesh
	_guide.material_override = ink
	_guide.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_guide)
	var disk := CylinderMesh.new()
	disk.top_radius = 0.023
	disk.bottom_radius = 0.023
	disk.height = 0.005
	disk.radial_segments = 20
	var brass := StandardMaterial3D.new()
	brass.albedo_color = GOLD
	brass.metallic = 0.55
	brass.roughness = 0.32
	brass.emission_enabled = true
	brass.emission = Color("#705226")
	_coin.mesh = disk
	_coin.material_override = brass
	add_child(_coin)
	_coin.hide()
	_guide.hide()
	_clink.max_distance = 14.0
	_clink.unit_size = 4.0
	add_child(_clink)


func _hit(a: Vector3, b: Vector3) -> Dictionary:
	_query.from = a
	_query.to = b
	return get_world_3d().direct_space_state.intersect_ray(_query)


func predict(camera: Camera3D) -> bool:
	var eye := camera.global_position
	var basis_ := camera.global_basis
	var start := eye + basis_ * Vector3(0.17, -0.21, -0.34)
	# Avoid spawning on the far side of a thin wall beside the throwing hand.
	if not _hit(eye, start).is_empty():
		start = eye
	var velocity := -basis_.z * SPEED + Vector3.UP * 2.35
	path = PackedVector3Array([start])
	normal = Vector3.ZERO
	for i in range(1, MAX_STEPS + 1):
		var t := i * STEP
		var point := start + velocity * t + GRAVITY * (0.5 * t * t)
		var hit := _hit(path[-1], point)
		if not hit.is_empty():
			normal = hit.normal
			path.append(hit.position)
			return normal != Vector3.ZERO and eye.distance_to(hit.position) > 0.42
		path.append(point)
	return false


func preview(camera: Camera3D) -> void:
	_guide.show()
	_mesh.clear_surfaces()
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var eye := camera.global_position
	# Space the dashes by viewing angle. Equal time intervals make the
	# nearest dash fill half the screen and the far end turn solid.
	const DASH := 0.033
	const PERIOD := 0.052
	var phase := 0.0
	for i in range(1, path.size()):
		var a := path[i - 1]
		var b := path[i]
		var span := (a - eye).angle_to(b - eye)
		var side := (b - a).cross(eye - a).normalized() * 0.0029
		var offset := 0.0
		while offset < span:
			var end := minf(span, offset + PERIOD - phase)
			if phase < DASH:
				var p := a.lerp(b, offset / span)
				var q := a.lerp(b, minf(end, offset + DASH - phase) / span)
				var u := side * p.distance_to(eye)
				var v := side * q.distance_to(eye)
				_quad(p - u, p + u, q + v, q - v, CREAM)
			phase = 0.0 if end < span else fmod(phase + end - offset, PERIOD)
			offset = end
	var center := path[-1] + normal * 0.014
	var u := normal.cross(Vector3.RIGHT if absf(normal.x) < 0.9 else Vector3.UP).normalized()
	var v := normal.cross(u)
	var radius := clampf(eye.distance_to(center) * 0.036, 0.07, 0.27)
	for i in 36:
		var angle := TAU * i / 36.0
		var next := TAU * (i + 1) / 36.0
		var a := (u * cos(angle) + v * sin(angle)) * radius
		var b := (u * cos(next) + v * sin(next)) * radius
		_quad(center + a, center + b, center + b * 0.76, center + a * 0.76, GOLD)
	_quad(center - (u + v) * radius * 0.14, center + (u - v) * radius * 0.14,
		center + (u + v) * radius * 0.14, center + (v - u) * radius * 0.14, CREAM)
	_mesh.surface_end()


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	_mesh.surface_set_color(color)
	for point in [a, b, c, a, c, d]:
		_mesh.surface_add_vertex(point)


func has_preview() -> bool:
	return _guide.visible


func hide_preview() -> void:
	_guide.hide()


func launch() -> void:
	hide_preview()
	_age = 0.0
	flying = true
	_coin.position = path[0]
	_coin.show()


# Return the actual impact once. Recheck for doors closing during flight.
func advance(delta: float) -> Vector3:
	_age += delta
	var index := minf(_age / STEP, path.size() - 1)
	var i := floori(index)
	var end := path[i].lerp(path[mini(i + 1, path.size() - 1)], index - i)
	var hit := _hit(_coin.position, end)
	_coin.position = hit.get("position", end)
	_coin.rotation = Vector3(_age * 24.0, _age * 9.0, 0.45)
	if not hit.is_empty() or i == path.size() - 1:
		flying = false
		_coin.hide()
		if not _clink.stream:
			_clink.stream = _impact_sound()
		_clink.position = _coin.position
		_clink.play()
		return _coin.position
	return Vector3.INF


# Short, inharmonic metal transients. Only the first contact alerts NPCs.
static func _impact_sound() -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	var pcm := PackedByteArray()
	pcm.resize(2 * int(sound.mix_rate * 0.32))
	for i in range(0, pcm.size(), 2):
		var t := i * 0.5 / sound.mix_rate
		var sample := 0.0
		for strike: float in [0.0, 0.073, 0.117]:
			var dt := t - strike
			if dt >= 0:
				var vibration := sin(TAU * 2357.0 * dt) + 0.63 * sin(TAU * 4103.0 * dt) + 0.37 * sin(TAU * 6839.0 * dt)
				sample += vibration * exp(-dt * 36.0 - strike * 15.0)
		pcm.encode_s16(i, roundi(sample * 9400))
	sound.data = pcm
	return sound
