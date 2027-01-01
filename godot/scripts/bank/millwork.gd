extends RefCounted

# Extrude a rounded rectangle around a quarter-round edge. Separate perimeter
# and edge radii allow broad slab corners with a much finer polished arris.
const QUADRANT := 5
const STRIDE := 4 * (QUADRANT + 1)


static func slab(size: Vector3, corner: float, arris: float) -> ArrayMesh:
	var half := size / 2
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	var tangents := PackedFloat32Array()
	for side in [-1, 1]:
		for step in 5:
			var angle := (step - 4 if side < 0 else step) * PI / 8
			var radius := corner - arris + arris * cos(angle)
			var elevation: float = side * (half.y - arris) + arris * sin(angle)
			for quadrant in 4:
				var sign_x := 1 if quadrant in [0, 3] else -1
				var sign_z := 1 if quadrant < 2 else -1
				var center := Vector3(sign_x * (half.x - corner), elevation, sign_z * (half.z - corner))
				for j in QUADRANT + 1:
					var a := (quadrant + float(j) / QUADRANT) * PI / 2
					var radial := Vector3(cos(a), 0, sin(a))
					vertices.append(center + radial * radius)
					normals.append(radial * cos(angle) + Vector3.UP * sin(angle))
					tangents.append_array([-sin(a), 0, cos(a), 1])
	for ring in 9:
		for i in STRIDE:
			var v := ring * STRIDE + i
			var w := ring * STRIDE + (i + 1) % STRIDE
			indices.append_array([v, w, v + STRIDE, w, w + STRIDE, v + STRIDE])
	var top := 9 * STRIDE
	for i in range(1, STRIDE - 1):
		indices.append_array([0, i + 1, i, top, top + i, top + i + 1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TANGENT] = tangents
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
