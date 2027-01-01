extends RefCounted

enum Species { MAPLE, LOCUST, SPRUCE }

const BARK := [Color("#675347"), Color("#796755"), Color("#655044")]
const LEAVES := [Color("#557449"), Color("#708350"), Color("#425d4c")]
const FLOWERS := [Color("#c9ad74"), Color("#b89b99"), Color("#d3c5a4")]

static var _bark_material: StandardMaterial3D
static var _leaf_material: StandardMaterial3D
static var _tree_meshes: Dictionary[Vector4, Array] = {}


static func tree(map, title: String, at: Vector3, species: Species, height: float, radius: float, seed_value: int) -> void:
	var trunk_width := height * (0.045 if species == Species.MAPLE else 0.031)
	var key := Vector4(height, radius, species, seed_value)
	if not _tree_meshes.has(key):
		_tree_meshes[key] = _build_tree_meshes(species, height, radius, trunk_width, seed_value)
	_plant(map, title, at, height, trunk_width, _tree_meshes[key])


static func _plant(map, title: String, at: Vector3, height: float, trunk_width: float, geometry: Array) -> Node3D:
	var plant := Node3D.new()
	plant.name = title
	plant.position = at
	map.add_child(plant, true)
	_install(plant, "Forks, bark and root flare", geometry[0], false)
	_install(plant, "Layered leaf sprays", geometry[1], true)

	var body := StaticBody3D.new()
	body.name = "Solid trunk"
	body.collision_layer = map.GEOMETRY
	body.collision_mask = 0
	body.position.y = height * 0.21
	var shape := CylinderShape3D.new()
	shape.radius = trunk_width * 0.82
	shape.height = height * 0.42
	var solid := CollisionShape3D.new()
	solid.shape = shape
	body.add_child(solid)
	plant.add_child(body)
	return plant


static func _build_tree_meshes(species: Species, height: float, radius: float, trunk_width: float, seed_value: int) -> Array[ArrayMesh]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var wood := _surface()
	var foliage := _surface()
	var bark: Color = BARK[species]
	var color: Color = LEAVES[species].lightened(rng.randf_range(-0.03, 0.07))
	var lean := Vector3(rng.randf_range(-0.32, 0.32), 0, rng.randf_range(-0.32, 0.32))
	var knee := lean * 0.35 + Vector3.UP * height * 0.42
	_limb(wood, Vector3(0, -0.05, 0), knee, trunk_width, trunk_width * 0.65, bark, 14, true)
	_limb(wood, knee, lean * 0.74 + Vector3.UP * height * 0.68, trunk_width * 0.65, trunk_width * 0.32, bark, 11)
	_limb(wood, lean * 0.74 + Vector3.UP * height * 0.68, lean + Vector3.UP * height * 0.98,
		trunk_width * 0.32, 0.017, bark, 9)
	for root_index in range(4):
		var direction := _direction(root_index * TAU / 4 + rng.randf_range(-0.24, 0.24))
		_limb(wood, Vector3.UP * trunk_width * 0.72, direction * trunk_width * rng.randf_range(1.8, 2.7),
			trunk_width * 0.36, 0.012, bark.darkened(0.08), 6)

	if species == Species.SPRUCE:
		_spruce(wood, foliage, height, radius, lean, bark, color, rng)
	else:
		_broadleaf(wood, foliage, height, radius, lean, bark, color, rng, species == Species.LOCUST)
	return [wood.commit(), foliage.commit()]


static func elm_crown(map, canopy_tips: PackedVector3Array) -> void:
	var crown := Node3D.new()
	crown.name = "Residence elm canopy"
	map.add_child(crown)
	var wood := _surface()
	var leaves := _surface()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1973
	var bark := Color("#6d5747")
	var color := Color("#5a7749")
	for tip in canopy_tips:
		var start_angle := rng.randf_range(0, TAU)
		for index in range(6):
			var axis := _direction(start_angle + index * TAU / 6)
			var arm := tip - Vector3.UP * rng.randf_range(0.25, 0.46)
			var end := tip + axis * rng.randf_range(0.46, 1.28) + Vector3.UP * rng.randf_range(0.10, 0.85)
			_limb(wood, arm, end, 0.042, 0.011, bark, 6)
			_spray(leaves, end, axis, rng.randf_range(0.65, 1.07), 82, 0.30, color, rng)
	_install(crown, "Elm twig forks", wood.commit(), false)
	_install(crown, "Elm leaves", leaves.commit(), true)


static func bark_limb(length: float, bottom: float, top: float, bark: Color) -> ArrayMesh:
	var wood := _surface()
	_limb(wood, Vector3.DOWN * length * 0.5, Vector3.UP * length * 0.5, bottom, top, bark, 14, bottom > 0.4)
	return wood.commit()


static func bark_material() -> StandardMaterial3D:
	if _bark_material == null:
		_bark_material = StandardMaterial3D.new()
		_bark_material.vertex_color_use_as_albedo = true
		_bark_material.roughness = 0.96
	return _bark_material


static func planting(parent: Node3D, title: String, at: Vector3, size: Vector2, seed_value: int,
		floral := false) -> void:
	var bed := Node3D.new()
	bed.name = title
	bed.position = at
	parent.add_child(bed, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var leaves := _surface()
	var soil := _surface()
	var clump_count := maxi(5, roundi(size.x * size.y * 7.0))
	if at.y < 0.2:
		_mulch(soil, size, rng)
		_install(bed, "Leaf mulch and soil", soil.commit(), false, false)
	for index in range(clump_count):
		var angle := rng.randf_range(0, TAU)
		var spread := sqrt(rng.randf()) * 0.88
		var point := _direction(angle) * Vector3(size.x * 0.5, 0, size.y * 0.5) * spread
		var tint := Color("#62784a").lightened(rng.randf_range(-0.09, 0.10))
		var tuft := rng.randf_range(0.23, 0.56)
		for shoot in range(6):
			var lean := _direction(angle + shoot * TAU / 6 + rng.randf_range(-0.3, 0.3))
			var tip := point + lean * rng.randf_range(0.098, 0.29) + Vector3.UP * tuft * rng.randf_range(0.44, 1.0)
			_leaf(leaves, point.lerp(tip, 0.55), point.direction_to(tip), tip.distance_to(point),
				rng.randf_range(0.18, 0.37), tint)
		if floral and index % 3 == 0:
			var flower_top := point + Vector3.UP * tuft
			_leaf(leaves, point.lerp(flower_top, 0.5), Vector3.UP, tuft, 0.054, tint)
			var flower_color: Color = FLOWERS[index % FLOWERS.size()]
			for petal in range(5):
				var direction := _direction(petal * TAU / 5 + angle)
				_leaf(leaves, flower_top + direction * 0.034, direction + Vector3.UP * 0.14, 0.073, 0.82, flower_color)
	_install(bed, "Grasses and perennials", leaves.commit(), true)


static func _broadleaf(wood: SurfaceTool, foliage: SurfaceTool, height: float, radius: float, lean: Vector3,
		bark: Color, color: Color, rng: RandomNumberGenerator, airy: bool) -> void:
	var turn := rng.randf_range(0, TAU)
	var main_count := 8 if airy else 9
	for limb in range(main_count):
		var portion := float(limb) / float(main_count - 1)
		var direction := _direction(turn + limb * 2.39996)
		var inside := lean * portion + Vector3.UP * height * (0.39 + 0.36 * portion)
		var arm := inside + direction * radius * rng.randf_range(0.28, 0.44) + Vector3.UP * height * 0.105
		var outer := inside + direction * radius * rng.randf_range(0.69, 0.98) * (1.0 - portion * 0.48)
		outer.y += height * rng.randf_range(0.16, 0.24)
		var branch_radius := height * lerpf(0.022, 0.010, portion)
		_limb(wood, inside, arm, branch_radius, branch_radius * 0.58, bark, 8)
		_limb(wood, arm, outer, branch_radius * 0.58, 0.012, bark, 7)
		for twig in range(4):
			var split := arm.lerp(outer, rng.randf_range(0.24, 0.86))
			var angle := rng.randf_range(0.4, 1.1) * (-1.0 if twig % 2 == 0 else 1.0)
			var axis := direction.rotated(Vector3.UP, angle)
			var tip := split + axis * radius * rng.randf_range(0.16, 0.27)
			tip.y += height * rng.randf_range(0.024, 0.105)
			_limb(wood, split, tip, branch_radius * 0.26, 0.009, bark, 6)
			var leaf_color := color.lerp(Color("#a0a561"), portion * 0.23).lightened(rng.randf_range(-0.065, 0.08))
			_spray(foliage, tip, axis, radius * rng.randf_range(0.20, 0.29),
				56 if airy else 82, radius * (0.10 if airy else 0.12), leaf_color, rng)


static func _spruce(wood: SurfaceTool, foliage: SurfaceTool, height: float, radius: float, lean: Vector3,
		bark: Color, color: Color, rng: RandomNumberGenerator) -> void:
	for tier in range(6):
		var fraction := float(tier) / 5.0
		var start := lean * fraction + Vector3.UP * height * lerpf(0.23, 0.86, fraction)
		for branch in range(5):
			var angle := branch * TAU / 5 + tier * 0.78
			var axis := _direction(angle)
			var end := start + axis * radius * lerpf(0.91, 0.23, fraction) * rng.randf_range(0.85, 1.12)
			end.y -= height * lerpf(0.058, 0.018, fraction)
			_limb(wood, start, end, lerpf(0.056, 0.018, fraction), 0.008, bark, 7)
			for twig in range(3):
				var tip := start.lerp(end, 0.47 + 0.25 * twig)
				var branch_span := radius * lerpf(0.32, 0.14, fraction)
				_spray(foliage, tip, axis, branch_span, 26, radius * 0.12, color.lightened(fraction * 0.14), rng, true)
	_spray(foliage, lean + Vector3.UP * height * 0.91, Vector3.UP, radius * 0.24, 36, radius * 0.13, color, rng, true)


static func _spray(surface: SurfaceTool, at: Vector3, axis: Vector3, radius: float, count: int, leaf_size: float,
		color: Color, rng: RandomNumberGenerator, needle := false) -> void:
	var sideways := axis.cross(Vector3.UP).normalized() if absf(axis.y) < 0.95 else Vector3.RIGHT
	for index in range(count):
		var offset := Vector3(rng.randfn(0, 0.46), rng.randfn(0, 0.31), rng.randfn(0, 0.46)).limit_length(1.12) * radius
		var tilt := (axis * rng.randf_range(0.2, 0.95) + sideways * rng.randf_range(-0.92, 0.92)
			+ Vector3.UP * rng.randf_range(-0.43, 0.66)).normalized()
		var tint := color.lightened(rng.randf_range(-0.16, 0.23))
		var blade := leaf_size * rng.randf_range(0.69, 1.42)
		_leaf(surface, at + offset + axis * radius * 0.17, tilt, blade,
			rng.randf_range(0.15, 0.27) if needle else rng.randf_range(0.48, 0.75), tint)


static func _leaf(surface: SurfaceTool, at: Vector3, axis: Vector3, length: float, width: float, tint: Color) -> void:
	var side := axis.cross(Vector3.UP).normalized() if absf(axis.y) < 0.95 else Vector3.RIGHT
	var normal := side.cross(axis).normalized()
	var lead := at - axis * length * 0.53
	var tip := at + axis * length * 0.52
	var left := at + side * length * width * 0.49
	var right := at - side * length * width * 0.49
	var ridge := at + normal * length * 0.12
	_triangle(surface, lead, ridge, left, (normal + side * 0.25).normalized(), tint.darkened(0.06))
	_triangle(surface, left, ridge, tip, (normal + side * 0.25).normalized(), tint)
	_triangle(surface, tip, ridge, right, (normal - side * 0.25).normalized(), tint.lightened(0.065))
	_triangle(surface, right, ridge, lead, (normal - side * 0.25).normalized(), tint)


static func _limb(surface: SurfaceTool, start: Vector3, end: Vector3, bottom: float, top: float,
		bark: Color, segments: int, flared := false) -> void:
	var axis := start.direction_to(end)
	var across := axis.cross(Vector3.FORWARD).normalized() if absf(axis.z) < 0.95 else Vector3.RIGHT
	var around := axis.cross(across)
	var rings := 4 if flared else 2
	for ring in range(rings - 1):
		var t0 := _ring_offset(ring, rings)
		var t1 := _ring_offset(ring + 1, rings)
		for section in range(segments):
			var a := float(section) * TAU / segments
			var b := float(section + 1) * TAU / segments
			var ra := across * cos(a) + around * sin(a)
			var rb := across * cos(b) + around * sin(b)
			var grooved := 1.0 + 0.095 * cos(a * 5.0) + 0.055 * sin(a * 9.0)
			var next_groove := 1.0 + 0.095 * cos(b * 5.0) + 0.055 * sin(b * 9.0)
			var radius0 := lerpf(bottom, top, t0) * (1.24 if flared and ring == 0 else 1.0)
			var radius1 := lerpf(bottom, top, t1)
			var point0 := start.lerp(end, t0) + ra * radius0 * grooved
			var point1 := start.lerp(end, t0) + rb * radius0 * next_groove
			var point2 := start.lerp(end, t1) + rb * radius1 * next_groove
			var point3 := start.lerp(end, t1) + ra * radius1 * grooved
			var normal := (ra + rb).normalized()
			var grain := bark.lightened(0.095 * cos(a * 5.0) + 0.055 * sin(a * 9.0 + ring * 0.7))
			_triangle(surface, point0, point2, point1, normal, grain)
			_triangle(surface, point0, point3, point2, normal, grain)
			if ring == rings - 2:
				_triangle(surface, end, point2, point3, axis, bark.darkened(0.10))


static func _ring_offset(index: int, rings: int) -> float:
	const FLARE := [0.0, 0.085, 0.31, 1.0]
	return FLARE[index] if rings == 4 else float(index)


static func _mulch(surface: SurfaceTool, size: Vector2, rng: RandomNumberGenerator) -> void:
	var center := Vector3.UP * 0.014
	const SECTIONS := 20
	for index in range(SECTIONS):
		var a := _direction(index * TAU / SECTIONS) * Vector3(size.x * 0.5, 0, size.y * 0.5)
		var b := _direction((index + 1) * TAU / SECTIONS) * Vector3(size.x * 0.5, 0, size.y * 0.5)
		var shade := Color("#655442").lightened(rng.randf_range(-0.07, 0.12))
		_triangle(surface, center, a + center, b + center, Vector3.UP, shade)


static func _direction(angle: float) -> Vector3:
	return Vector3(cos(angle), 0, sin(angle))


static func _surface() -> SurfaceTool:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	return surface


static func _triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, normal: Vector3, color: Color) -> void:
	for point in [a, b, c]:
		surface.set_normal(normal)
		surface.set_color(color)
		surface.add_vertex(point)


static func _install(parent: Node3D, title: String, mesh: ArrayMesh, foliage: bool, cast := true) -> void:
	var instance := MeshInstance3D.new()
	instance.name = title
	instance.mesh = mesh
	if foliage and _leaf_material == null:
		_leaf_material = StandardMaterial3D.new()
		_leaf_material.vertex_color_use_as_albedo = true
		_leaf_material.cull_mode = BaseMaterial3D.CULL_DISABLED
		_leaf_material.roughness = 0.90
	instance.material_override = _leaf_material if foliage else bark_material()
	if not cast:
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
