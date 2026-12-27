extends Node3D

# World-space preview and projectile share a fixed-step path. Never draw through
# a wall. Glass blocks the object even though it does not block a witness.
const Player := preload("res://scripts/player.gd")
const MissionAudio := preload("res://scripts/mission_audio.gd")
const Props := preload("res://scripts/pocket_props.gd")
const Kind := Props.Kind
const STEP := 1.0 / 60.0
const GRAVITY := Vector3(0, -9.81, 0)
const SPEED := 7.8
const MAX_STEPS := 150
const WORLD := 1 | 8
const GOLD := Color("#ffd17a")
const CREAM := Color("#fff3ca")

signal item_found(person: Node3D, at: Vector3, kind: int)

class LooseItem extends Node3D:
	var kind := Kind.COIN
	var fall_speed := 0.0
	var settled := false
	var finder: Node3D
	var scan_delay := 0.35
	var approach := 0.0
	var reaching := 0.0

# Untouched objects stay where they belong. NPCs only claim displaced ones.
var stock: Array[LooseItem] = []
var reading_spot := Vector3.INF
var flight_kind := Kind.COIN
var _models: Array[Node3D] = []
var _sounds := {}
var dropped: Array[LooseItem] = []
var path := PackedVector3Array()
var normal := Vector3.ZERO
var flying := false
var _age := 0.0
var _mesh := ImmediateMesh.new()
var _guide := MeshInstance3D.new()
var _projectile: Node3D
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
	var _coin := MeshInstance3D.new()
	_coin.mesh = disk
	_coin.material_override = brass
	add_child(_coin)
	_models.append(_coin)
	for kind in [Kind.YOYO, Kind.TIN]:
		var model := Node3D.new()
		Props.dress(model, kind)
		add_child(model)
		_models.append(model)
	for model in _models:
		model.hide()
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


func launch(kind := Kind.COIN) -> void:
	flight_kind = kind
	_projectile = _models[kind]
	hide_preview()
	_age = 0.0
	flying = true
	_projectile.position = path[0]
	_projectile.show()


# Return the actual impact once. Recheck for doors closing during flight.
func advance(delta: float) -> Vector3:
	_age += delta
	var index := minf(_age / STEP, path.size() - 1)
	var i := floori(index)
	var end := path[i].lerp(path[mini(i + 1, path.size() - 1)], index - i)
	var hit := _hit(_projectile.position, end)
	_projectile.position = hit.get("position", end)
	_projectile.rotation = Vector3(_age * 24.0, _age * 9.0, 0.45)
	if not hit.is_empty() or i == path.size() - 1:
		flying = false
		_projectile.hide()
		_drop(_projectile.position, hit.get("normal", normal), flight_kind)
		if not _sounds.has(flight_kind):
			_sounds[flight_kind] = _impact_sound() if flight_kind == Kind.COIN else Props.impact(flight_kind)
		_clink.stream = _sounds[flight_kind]
		_clink.max_distance = Props.REACH[flight_kind]
		_clink.position = _projectile.position
		if MissionAudio.playback_enabled():
			_clink.play()
		return _projectile.position
	return Vector3.INF


# The first impact attracts attention. A wall or ceiling strike then drops
# on the near side, independently of later previews and throws.
func furnish(kind: int, at: Vector3) -> void:
	var item := _make(kind)
	stock.append(item)
	item.settled = true
	item.global_position = at + Vector3.UP * Props.LIFT[kind]
	item.rotation.y = -0.12
	if kind == Kind.PAPER:
		reading_spot = item.global_position


func _make(kind: int) -> LooseItem:
	var item := LooseItem.new()
	item.name = Props.NAMES[kind]
	item.kind = kind
	if kind == Kind.PAPER:
		Props.dress(item, kind)
	else:
		var model := _models[kind].duplicate() as Node3D
		model.transform = Transform3D.IDENTITY
		model.show()
		item.add_child(model)
	if kind == Kind.COIN:
		item.scale = Vector3.ONE * 1.2
	add_child(item)
	return item


func place(camera: Camera3D, kind: int) -> bool:
	var eye := camera.global_position
	var hit := _hit(eye, eye - camera.global_basis.z * 2.25)
	if hit.is_empty() or hit.normal.y < 0.9:
		return false
	_drop(hit.position, hit.normal, kind)
	return true


func _drop(at: Vector3, surface: Vector3, kind := Kind.COIN) -> void:
	var coin := _make(kind)
	dropped.append(coin)
	if surface.y >= 0.55:
		_settle(coin, at, surface)
	else:
		coin.global_position = at + surface * maxf(0.045, Props.RADIUS[kind])


func _settle(coin: LooseItem, at: Vector3, surface: Vector3) -> void:
	coin.settled = true
	coin.global_position = at + surface * Props.LIFT[coin.kind]
	coin.quaternion = Quaternion(Vector3.UP, surface)
	if coin.kind != Kind.COIN:
		return
	# A narrow, warm glint keeps the coin legible on patterned floors.
	var rim := TorusMesh.new()
	rim.inner_radius = 0.016
	rim.outer_radius = 0.021
	rim.rings = 20
	rim.ring_segments = 6
	var highlight := MeshInstance3D.new()
	highlight.mesh = rim
	highlight.position.y = 0.003
	var metal := StandardMaterial3D.new()
	metal.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	metal.albedo_color = CREAM
	highlight.material_override = metal
	coin.add_child(highlight)


func update_drops(delta: float) -> void:
	for coin in dropped:
		if coin.settled:
			continue
		coin.fall_speed += 9.81 * delta
		var end := coin.global_position + Vector3.DOWN * coin.fall_speed * delta
		var hit := _hit(coin.global_position, end)
		if hit.is_empty():
			coin.global_position = end
			coin.rotation.x += delta * 16
		else:
			_settle(coin, hit.position, hit.normal)


func pickup_target(camera: Camera3D, feet: Vector3) -> LooseItem:
	var eye := camera.global_position
	var best := -1.0
	var choice: LooseItem
	for coin: LooseItem in stock + dropped:
		if not coin.settled:
			continue
		var at := coin.global_position
		var offset := at - feet
		if absf(offset.y) > 1.45 or Vector2(offset.x, offset.z).length() > 1.65:
			continue
		var focus := -camera.global_basis.z.dot(eye.direction_to(at))
		# A narrow target on the tabletop keeps a neighbouring objective usable.
		var toward := at - eye
		var miss := camera.global_basis.z.cross(toward).length()
		var tolerance := 0.18 if coin.kind == Kind.PAPER else 0.135
		if focus <= 0 or miss > tolerance:
			continue
		if focus > best and _hit(eye, at).is_empty():
			best = focus
			choice = coin
	return choice


# Reserve a single approach so a crowd won't pile onto a coin. Kit can
# still take it until the hand actually reaches it.
func update_finders(delta: float, people: Array) -> void:
	for index in range(dropped.size() - 1, -1, -1):
		var coin := dropped[index]
		if not coin.settled:
			continue
		var at := coin.global_position
		if not is_instance_valid(coin.finder):
			coin.scan_delay -= delta
			if coin.scan_delay > 0:
				continue
			coin.scan_delay = 0.16
			var nearest := INF
			for person in people:
				if person.coin_target.is_finite() or person.coin_bend > 0 or not person.is_visible_in_tree():
					continue
				var offset: Vector3 = at - person.global_position
				var gap := Vector2(offset.x, offset.z).length()
				if gap >= nearest or gap > person.coin_range() or offset.y < -0.32 or offset.y > 1.1:
					continue
				if gap > 0.62 and -person.global_basis.z.dot(offset) < gap * 0.25:
					continue
				if _hit(person.eye_position(), at).is_empty():
					nearest = gap
					coin.finder = person
			if coin.finder:
				coin.finder.coin_target = at
				coin.approach = 0.0
				coin.reaching = 0.0
			continue
		var finder = coin.finder
		coin.approach += delta
		var to_coin: Vector3 = at - finder.global_position
		var distance := Vector2(to_coin.x, to_coin.z).length()
		if coin.approach > 3.5 or not finder.is_visible_in_tree() or finder.coin_range() <= 0 \
				or distance > finder.coin_range() + 0.1 or not _hit(finder.eye_position(), at).is_empty():
			_release(coin)
			continue
		if distance > 0.62 or finder.coin_bend <= 0:
			coin.reaching = 0.0
			continue
		coin.reaching += delta
		if coin.reaching >= 0.54:
			collect(coin)
			item_found.emit(finder, at, coin.kind)


func _release(coin: LooseItem) -> void:
	if is_instance_valid(coin.finder):
		coin.finder.coin_target = Vector3.INF
	coin.finder = null
	coin.scan_delay = 0.6


func collect(coin: LooseItem) -> void:
	_release(coin)
	stock.erase(coin)
	dropped.erase(coin)
	coin.queue_free()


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


func can_blend(player: Player) -> bool:
	if player.crouched or player.velocity.length_squared() > 0.04 or Input.get_vector("move_left", "move_right", "move_forward", "move_back") != Vector2.ZERO:
		return false
	var eye: Vector3 = player.camera.global_position
	return eye.distance_to(reading_spot) <= 2.6 and _hit(eye, reading_spot).is_empty()
