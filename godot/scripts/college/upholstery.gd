extends RefCounted

const CORNER_STEPS := 5
const WELT_STEPS := 6
const LOFT := [
	Vector2(-1.0, 0.64), Vector2(-0.95, 0.84), Vector2(-0.73, 0.964), Vector2(-0.31, 1.0),
	Vector2(0.26, 0.998), Vector2(0.63, 0.966), Vector2(0.87, 0.879), Vector2(0.974, 0.66),
	Vector2(1.0, 0.34),
]

static var _cushions: Dictionary[Vector4, ArrayMesh] = {}
static var _welts: Dictionary[Vector4, ArrayMesh] = {}


static func cushion(size: Vector3, radius: float) -> ArrayMesh:
	var profile := _profile_key(size, radius)
	if _cushions.has(profile):
		return _cushions[profile]
	var half := size * 0.5
	var outline := _outline(Vector2(half.x, half.z), profile.w)
	var count := outline.size()
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring: Vector2 in LOFT:
		for point: Vector2 in outline:
			surface.add_vertex(Vector3(point.x * ring.y, half.y * ring.x, point.y * ring.y))
	for ring in range(LOFT.size() - 1):
		_bridge(surface, ring * count, (ring + 1) * count, count)
	var bottom := count * LOFT.size()
	var top := bottom + 1
	surface.add_vertex(Vector3(0, -half.y, 0))
	surface.add_vertex(Vector3(0, half.y, 0))
	for i in range(count):
		var next := (i + 1) % count
		_face(surface, bottom, next, i)
		_face(surface, top, bottom - count + i, bottom - count + next)
	surface.generate_normals()
	var mesh := surface.commit()
	_cushions[profile] = mesh
	return mesh


static func welt(size: Vector3, radius: float) -> ArrayMesh:
	var profile := _profile_key(size, radius)
	if _welts.has(profile):
		return _welts[profile]
	var outline := _outline(Vector2(size.x, size.z) * 0.499, profile.w)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cord := minf(0.0045, size.y * 0.066)
	for i in range(outline.size()):
		var point := outline[i]
		var tangent := (outline[(i + 1) % outline.size()] - outline[posmod(i - 1, outline.size())]).normalized()
		var outward := Vector2(tangent.y, -tangent.x)
		for j in range(WELT_STEPS):
			var angle := TAU * float(j) / WELT_STEPS
			var edge := point + outward * (cos(angle) * cord)
			surface.add_vertex(Vector3(edge.x, size.y * 0.13 + sin(angle) * cord, edge.y))
	for i in range(outline.size()):
		_bridge(surface, ((i + 1) % outline.size()) * WELT_STEPS, i * WELT_STEPS, WELT_STEPS)
	surface.generate_normals()
	var mesh := surface.commit()
	_welts[profile] = mesh
	return mesh


static func _profile_key(size: Vector3, radius: float) -> Vector4:
	return Vector4(size.x, size.y, size.z, minf(radius, minf(size.x, size.z) * 0.495))


static func _outline(half: Vector2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for corner in range(4):
		var start := corner * PI * 0.5
		var direction := Vector2.from_angle(start + PI * 0.25).sign()
		var center := (half - Vector2.ONE * radius) * direction
		for step in range(CORNER_STEPS + 1):
			var angle := start + step * PI * 0.5 / CORNER_STEPS
			points.append(center + Vector2.from_angle(angle) * radius)
	return points


static func _bridge(surface: SurfaceTool, first: int, second: int, count: int) -> void:
	for i in range(count):
		var next := (i + 1) % count
		_face(surface, first + i, first + next, second + i)
		_face(surface, first + next, second + next, second + i)


static func _face(surface: SurfaceTool, a: int, b: int, c: int) -> void:
	surface.add_index(a)
	surface.add_index(b)
	surface.add_index(c)
