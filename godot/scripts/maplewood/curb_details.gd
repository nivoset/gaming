extends RefCounted

# Flat details share a single draw call. Keep raised geometry out of the
# sidewalk and out of the path used by Collins.
static func build(map) -> void:
	var ground := SurfaceTool.new()
	ground.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1967
	for x: float in [-41.2, -26.4, -8.8, 5.1, 22.7, 37.5]:
		for side: float in [-1, 1]:
			var drain := Vector3(x + side * 1.8, 0.009, 4.61 * side)
			_rect(ground, drain, 0.84, 0.46, Color("#484846"))
			for i in range(9):
				_rect(ground, drain + Vector3((i - 4) * 0.083, 0.003, 0), 0.046, 0.36, Color("#242624"))
			for i in range(rng.randi_range(6, 23)):
				var at := drain + Vector3(rng.randfn(0, 1.22), 0.009, -side * rng.randf_range(-0.2, 0.5))
				var tint := Color("#a77a42").lerp(Color("#666136"), rng.randf())
				var axis := Vector3.RIGHT.rotated(Vector3.UP, rng.randf() * TAU) * rng.randf_range(0.04, 0.11)
				var across := axis.cross(Vector3.UP) * 0.49
				_quad(ground, [at - axis, at + across, at + axis, at - across], tint)
	for x: float in [-31.1, -14.4, 9.8, 31.2]:
		var at := Vector3(x, 0.008, rng.randf_range(-1.8, 2.6))
		# Ragged tar joins around old utility cuts.
		var end := at + Vector3(1.6, 0, 0.74)
		_quad(ground, [at, at + Vector3(1.63, 0, -0.05), end, at + Vector3(0.02, 0, 0.65)], Color("#49484a"))
		var point := end + Vector3.UP * 0.003
		for i in range(8):
			var next := point + Vector3(rng.randf_range(0.08, 0.24), 0, rng.randf_range(-0.17, 0.08))
			_quad(ground, [point, next, next + Vector3.BACK * 0.023, point + Vector3.BACK * 0.023], Color("#323336"))
			point = next
	var mesh := MeshInstance3D.new()
	mesh.name = "Patched asphalt, storm grates and windblown leaves"
	mesh.mesh = ground.commit()
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.roughness = 1.0
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material_override = finish
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	map.add_child(mesh)


static func _rect(surface: SurfaceTool, at: Vector3, w: float, d: float, tint: Color) -> void:
	var x := Vector3.RIGHT * w * 0.5
	var z := Vector3.BACK * d * 0.5
	_quad(surface, [at - x - z, at + x - z, at + x + z, at - x + z], tint)


static func _quad(surface: SurfaceTool, points: Array, tint: Color) -> void:
	for i in [0, 1, 2, 0, 2, 3]:
		surface.set_normal(Vector3.UP)
		surface.set_color(tint)
		surface.add_vertex(points[i])
