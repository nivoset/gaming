extends Node3D

# These imports have shape keys instead of skeletons. Track three points on
# the garment so the pin turns with the chest through every walk and idle pose.
const GARMENTS := ["OutfitPrimaryJacket", "OutfitPrimaryShirt", "OutfitPrimaryCardigan"]
static var _anchors: Dictionary[ArrayMesh, Array] = {}
var _body: MeshInstance3D
var _poses: Array


func _ready() -> void:
	_body = get_parent() as MeshInstance3D
	var mesh := _body.mesh as ArrayMesh
	if not _anchors.has(mesh):
		_anchors[mesh] = _sample_garment(mesh)
	_poses = _anchors[mesh]
	_part(Vector3.ZERO, Vector3(0.098, 0.049, 0.006), Color("#d3a653"))
	_part(Vector3(0, 0, -0.004), Vector3(0.091, 0.041, 0.003), Color("#fff0c8"))
	_part(Vector3(-0.032, 0, -0.006), Vector3(0.019, 0.041, 0.002), Color("#155452"))
	_part(Vector3(0.011, 0.004, -0.006), Vector3(0.049, 0.006, 0.002), Color("#343934"))
	_process(0.0)


func _part(at: Vector3, size: Vector3, color: Color) -> void:
	var part := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	var finish := StandardMaterial3D.new()
	finish.albedo_color = color
	finish.roughness = 0.65
	box.material = finish
	part.mesh = box
	part.position = at
	add_child(part)


static func _sample_garment(mesh: ArrayMesh) -> Array:
	var poses := []
	for surface in mesh.get_surface_count():
		if mesh.surface_get_material(surface).resource_name not in GARMENTS:
			continue
		# The cardigan has a raised lapel over the base garment.
		var lift := 0.024 if mesh.surface_get_material(surface).resource_name == "OutfitPrimaryCardigan" else 0.008
		var base: PackedVector3Array = mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
		var pins := PackedInt32Array()
		for mark in [Vector3(-0.116, 1.266, -0.113), Vector3(-0.057, 1.266, -0.125), Vector3(-0.085, 1.32, -0.10)]:
			var nearest := 0
			for i in base.size():
				if base[i].distance_squared_to(mark) < base[nearest].distance_squared_to(mark):
					nearest = i
			pins.append(nearest)
		var frames := mesh.surface_get_blend_shape_arrays(surface)
		for i in frames.size() + 1:
			var vertices: PackedVector3Array = base if i == 0 else frames[i - 1][Mesh.ARRAY_VERTEX]
			var center := (vertices[pins[0]] + vertices[pins[1]]) * 0.5
			var right := (vertices[pins[1]] - vertices[pins[0]]).normalized()
			var up := (vertices[pins[2]] - center).normalized()
			var axes := Basis(right, up, right.cross(up)).orthonormalized()
			poses.append(Transform3D(axes, center - axes.z * lift))
		break
	return poses


func _process(_delta: float) -> void:
	var rest: Transform3D = _poses[0]
	var pose := rest
	for i in _poses.size() - 1:
		var weight := _body.get_blend_shape_value(i)
		if weight > 0.0:
			var frame: Transform3D = _poses[i + 1]
			pose.origin += (frame.origin - rest.origin) * weight
			for axis in 3:
				pose.basis[axis] += (frame.basis[axis] - rest.basis[axis]) * weight
	transform = pose.orthonormalized()
