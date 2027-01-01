extends "res://scripts/college/vegetation.gd"
## Replant the imported trees in the same style as the garden maples.
## Tree bases come from the original trunk rings, including the five front lots.

const LEAF_COLORS := [Color("#526e43"), Color("#70854c"), Color("#909146"), Color("#ae783b")]
static var _grove: Dictionary[int, Array] = {}


static func build(map, source: MeshInstance3D) -> void:
	var rings: Array[PackedVector3Array] = []
	var kept := ArrayMesh.new()
	for i in source.mesh.get_surface_count():
		var material := source.mesh.surface_get_material(i)
		var arrays := source.mesh.surface_get_arrays(i)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		if material.resource_name.begins_with("Bark"):
			_collect_feet(vertices, rings)
			continue
		if material.resource_name.begins_with("Hedge"):
			# The original hedges end at 1.27 m and tree crowns start above 1.55 m.
			# Both share materials, so retain just the low garden geometry.
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var low := PackedInt32Array()
			for j in range(0, indices.size(), 3):
				if vertices[indices[j]].y < 1.4:
					low.append_array(indices.slice(j, j + 3))
			if low.is_empty():
				continue
			arrays[Mesh.ARRAY_INDEX] = low
		kept.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		kept.surface_set_material(kept.get_surface_count() - 1, material)
	source.mesh = kept
	for ring in rings:
		var base := Vector3.ZERO
		for point in ring:
			base += point
		base /= ring.size()
		# The source scales its trunk diameter and crown together.
		var height := clampf(base.distance_to(ring[0]) * 35.5, 5.0, 12.5)
		var seed_value := roundi(base.x * 37.0 + base.z * 101.0) + 7719
		if source.name != &"Crescent":
			tree(map, "Front garden maple", base, Species.MAPLE, height, height * 0.41, seed_value)
			continue
		# The old backdrop crossed both the asphalt and rear fences.
		if absf(base.z) < 1.0:
			base.x = signf(base.x) * 54.0
			base.z = 8.85
		elif absf(base.z) < 7.6:
			base.z = signf(base.z) * 8.95
		elif absf(base.z) >= 26.0:
			base.z = signf(base.z) * maxf(absf(base.z), 28.65)
		# Share a small set of lighter meshes along the perimeter. Each tree
		# is culled independently and its trunk collider follows the trunk.
		var style := seed_value % LEAF_COLORS.size()
		if not _grove.has(style):
			_grove[style] = _grove_meshes(style)
		var plant := _plant(map, "Crescent tree", base, 8.0, 0.25, _grove[style])
		plant.scale = Vector3.ONE * height / 8.0
		plant.rotation.y = deg_to_rad(seed_value % 360)


static func _collect_feet(vertices: PackedVector3Array, rings: Array[PackedVector3Array]) -> void:
	for point in vertices:
		if point.y > 0.22:
			continue
		var found := false
		for ring in rings:
			if point.distance_squared_to(ring[0]) < 1.0:
				ring.append(point)
				found = true
				break
		if not found:
			rings.append(PackedVector3Array([point]))


static func _grove_meshes(style: int) -> Array[ArrayMesh]:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7719 + style
	var wood := _surface()
	var leaves := _surface()
	var bark: Color = BARK[Species.MAPLE]
	var color: Color = LEAF_COLORS[style]
	var lean := _direction(rng.randf_range(0, TAU)) * 0.45
	var knee := lean * 0.35 + Vector3.UP * 2.78
	var apex := lean + Vector3.UP * 7.45
	_limb(wood, Vector3.DOWN * 0.05, knee, 0.25, 0.17, bark, 10, true)
	_limb(wood, knee, apex, 0.17, 0.035, bark, 8)
	var angle := rng.randf_range(0, TAU)
	for i in 11:
		var fraction := float(i) / 11.0
		var axis := _direction(angle + i * 2.39996 + rng.randf_range(-0.20, 0.20))
		var start := knee.lerp(apex, fraction * 0.84)
		var tip := start + axis * rng.randf_range(2.45, 3.15) * (1.0 - fraction * 0.55)
		tip.y += rng.randf_range(1.1, 1.7)
		var fork := start.lerp(tip, rng.randf_range(0.52, 0.73)) + Vector3.UP * 0.30
		var thick := lerpf(0.14, 0.05, fraction)
		_limb(wood, start, fork, thick, thick * 0.55, bark, 6)
		for j in range(-1, 2):
			var branch := axis.rotated(Vector3.UP, j * rng.randf_range(0.58, 1.0))
			var end := fork + branch * fork.distance_to(tip) + Vector3.UP * rng.randf_range(0.05, 0.72)
			_limb(wood, fork, end, thick * 0.44, 0.012, bark, 5)
			var tint := color.lightened(rng.randf_range(-0.09, 0.10) + fraction * 0.08)
			_spray(leaves, end, branch, 0.93, 35, 0.49, tint, rng)
	_spray(leaves, apex, Vector3.UP, 1.25, 65, 0.5, color.lightened(0.08), rng)
	return [wood.commit(), leaves.commit()]
