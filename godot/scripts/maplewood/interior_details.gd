extends RefCounted

## Small shaped objects used to give the Maplewood rooms recognizable daily life.
static func cylinder(map: Node3D, title: String, at: Vector3, radius: float, height: float,
		color: Color, sides := 16) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.name = title
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	piece.mesh = mesh
	piece.material_override = map.finish_material(&"painted_metal", color)
	piece.position = at
	map.add_child(piece, true)
	return piece

static func torus(map: Node3D, title: String, at: Vector3, outer: float, inner: float, color: Color,
		rotation := Vector3.ZERO) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.name = title
	var mesh := TorusMesh.new()
	mesh.outer_radius = outer
	mesh.inner_radius = inner
	mesh.rings = 12
	mesh.ring_segments = 16
	piece.mesh = mesh
	piece.material_override = map.finish_material(&"painted_metal", color)
	piece.position = at
	piece.rotation = rotation
	map.add_child(piece, true)
	return piece

static func wheel_spokes(map: Node3D, title: String, at: Vector3, radius: float, color: Color) -> void:
	var hub := Node3D.new()
	hub.name = title
	hub.position = at
	map.add_child(hub, true)
	for index in range(8):
		var spoke := Node3D.new()
		spoke.name = "Spoke %02d" % index
		spoke.rotation.x = index * PI / 4.0
		hub.add_child(spoke, true)
		var mesh_instance := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.012, radius, 0.012)
		mesh_instance.mesh = mesh
		mesh_instance.position.y = radius * 0.5
		mesh_instance.material_override = map.finish_material(&"painted_metal", color)
		spoke.add_child(mesh_instance, true)


static func tube(map: Node3D, start: Vector3, end: Vector3, tint: Color) -> void:
	var section := cylinder(map, "Bicycle frame tube", start.lerp(end, 0.5), 0.022, start.distance_to(end), tint, 8)
	section.quaternion = Quaternion(Vector3.UP, start.direction_to(end))
