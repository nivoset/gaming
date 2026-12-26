extends RefCounted

# Radius/height sections in metres. Both castings share the same silver,
# turned stem and rolled lip. Only the workshop punches and repair differ.
const SILVER := Color("#d1d2cd")
const GILT := Color("#c5a469")
const STAMPS := [Vector2(-0.03,0.352), Vector2(0.03,0.352), Vector2(0,0.394)]


static func build(cup: Node3D, original: bool) -> void:
	var silver := _finish(SILVER, 0.85, 0.30)
	var gilt := _finish(GILT, 0.74, 0.34)
	_turn(cup, "Pedestal", [
		Vector2(0.17,0), Vector2(0.18,0.005), Vector2(0.18,0.013),
		Vector2(0.173,0.016), Vector2(0.133,0.08), Vector2(0.114,0.084),
		Vector2(0.108,0.09), Vector2(0.067,0.094), Vector2(0.052,0.109),
		Vector2(0.046,0.138), Vector2(0.062,0.155), Vector2(0.062,0.163),
		Vector2(0.052,0.17), Vector2(0.069,0.187), Vector2(0.117,0.19),
		Vector2(0.122,0.2), Vector2(0.114,0.205), Vector2(0.129,0.24)
	], silver)
	_turn(cup, "Foot bead", [Vector2(0.18,0.007), Vector2(0.182,0.009), Vector2(0.18,0.012)], gilt)
	_turn(cup, "Collar", [Vector2(0.061,0.155), Vector2(0.065,0.158), Vector2(0.061,0.163)], gilt)
	_bowl(cup, 3 if original else 2, silver)
	_turn(cup, "Rolled lip", [Vector2(0.216,0.45), Vector2(0.222,0.455),
		Vector2(0.223,0.465), Vector2(0.221,0.469), Vector2(0.217,0.471),
		Vector2(0.214,0.469), Vector2(0.213,0.465), Vector2(0.213,0.45)], gilt)
	_turn(cup, "Lining", [Vector2(0.213,0.45), Vector2(0.126,0.24),
		Vector2(0.112,0.212), Vector2(0.097,0.206), Vector2(0,0.206)], silver)
	for side: float in [-1.0, 1.0]:
		_handle(cup, side, silver)
	if original:
		_repair(cup)


static func _finish(color: Color, metal: float, rough: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = metal
	mat.roughness = rough
	mat.vertex_color_use_as_albedo = true
	return mat


static func _mount(parent: Node3D, label: String, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = mesh
	part.material_override = mat
	parent.add_child(part)
	return part


static func _turn(cup: Node3D, label: String, profile: Array[Vector2], mat: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(1, profile.size()):
		var slope := (profile[j] - profile[j-1]).normalized()
		for i in 72:
			for offset: int in [0, 2, 3, 0, 3, 1]:
				var section := profile[j - 1 + (offset >> 1)]
				var a := TAU * (i + (offset & 1)) / 72.0
				var radius := Vector3(sin(a), 0, cos(a))
				tool.set_normal(radius * slope.y - Vector3.UP * slope.x)
				tool.add_vertex(radius * section.x + Vector3.UP * section.y)
	tool.index()
	_mount(cup, label, tool.commit(), mat)


# Concentrate vertices around the die impressions, leaving the back plain.
# The three impressions are cut into the bowl itself, with a darkened recess.
static func _bowl(cup: Node3D, count: int, mat: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var angles := PackedFloat32Array()
	var levels := PackedFloat32Array([0.24])
	for i in 49:
		angles.append(lerpf(-0.32, 0.32, i / 48.0))
	for i in range(1, 65):
		angles.append(lerpf(0.32, TAU - 0.32, i / 64.0))
	for i in 37:
		levels.append(0.328 + i * 0.0025)
	levels.append(0.45)
	for j in levels.size():
		var h := levels[j]
		var r := lerpf(0.129, 0.216, (h - 0.24) / 0.21)
		for i in angles.size():
			var radius := Vector3(sin(angles[i]), 0, cos(angles[i]))
			var depth := 0.0
			if radius.z > 0.9:
				for k in count:
					var d := Vector2(radius.x * r, h).distance_to(STAMPS[k])
					depth = maxf(depth, 1.0 - smoothstep(0.008, 0.013, d))
			tool.set_color(Color.WHITE.lerp(Color("#393129"), depth))
			tool.add_vertex(radius * (r - depth * 0.0025) + Vector3.UP * h)
			if i > 0 and j > 0:
				var end := j * angles.size() + i
				var start := end - angles.size() - 1
				for index in [start, end-1, end, start, end, start+1]:
					tool.add_index(index)
	tool.generate_normals()
	_mount(cup, "Punched bowl", tool.commit(), mat)


# Open ears end on the outside of the bowl, just below the rim.
static func _handle(cup: Node3D, side: float, mat: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var curve := Curve3D.new()
	curve.add_point(Vector3(0.134,0.254,0), Vector3.ZERO, Vector3(0.159,0,0))
	curve.add_point(Vector3(0.209,0.436,0), Vector3(0.143,0.035,0))
	for i in 33:
		var t := i / 32.0
		var at := curve.sample(0,t)
		var tangent := curve.sample(0,minf(1,t+0.001)) - curve.sample(0,maxf(0,t-0.001))
		var across := Vector3.BACK.cross(tangent).normalized()
		for j in 13:
			var angle := TAU * j / 12.0
			var normal := across * cos(angle) + Vector3.BACK * sin(angle)
			var p := at + normal * (0.010 + 0.006 * pow(2*t-1,4))
			tool.set_normal(normal)
			tool.add_vertex(p)
			if i and j:
				var n := i * 13 + j
				for index in [n-14, n-1, n, n-14, n, n-13]:
					tool.add_index(index)
	var handle := _mount(cup, "Ear", tool.commit(), mat)
	handle.rotation.y = PI if side < 0 else 0.0


static func _repair(cup: Node3D) -> void:
	var seam := SurfaceTool.new()
	seam.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 49:
		var a := lerpf(-0.7, 0.7, i / 48.0)
		for side: float in [-1.0, 1.0]:
			var h := 0.027 + 0.069 * a * a + side * 0.0024
			var r := 0.1745 - (h - 0.016) * 0.625
			seam.add_vertex(Vector3(sin(a) * r, h, cos(a) * r))
		if i > 0:
			var n := 2 * i
			for index in [n-2, n-1, n+1, n-2, n+1, n]:
				seam.add_index(index)
	seam.generate_normals()
	_mount(cup, "Crescent solder", seam.commit(), _finish(Color("#896f50"), 0.55, 0.47))
