extends RefCounted

const Shared := preload("res://scripts/college/surface_materials.gd")
# Metres per tile, sRGB colour, OpenGL normal and linear roughness.
const TILES := {
	&"parquet": [0.8,
		preload("res://assets/museum/linden_parquet_albedo.png"),
		preload("res://assets/museum/linden_parquet_normal.png"),
		preload("res://assets/museum/linden_parquet_roughness.png")],
	&"ashlar": [1.2,
		preload("res://assets/museum/linden_stone_albedo.png"),
		preload("res://assets/museum/linden_stone_normal.png"),
		preload("res://assets/museum/linden_stone_roughness.png")],
	&"cast_panel": [0.4,
		preload("res://assets/museum/linden_concrete_albedo.png"),
		preload("res://assets/museum/linden_concrete_normal.png"),
		preload("res://assets/museum/linden_concrete_roughness.png")],
	&"peacock": [0.16,
		preload("res://assets/museum/linden_plaster_albedo.png"),
		preload("res://assets/museum/linden_plaster_normal.png"),
		preload("res://assets/museum/linden_plaster_roughness.png")],
	&"chip_floor": [0.32,
		preload("res://assets/museum/linden_terrazzo_albedo.png"),
		preload("res://assets/museum/linden_terrazzo_normal.png"),
		preload("res://assets/museum/linden_terrazzo_roughness.png")],
	&"plum_cloth": [0.08,
		preload("res://assets/museum/linden_cloth_albedo.png"),
		preload("res://assets/museum/linden_cloth_normal.png"),
		preload("res://assets/museum/linden_cloth_roughness.png")],
}


static func make(key: StringName, tint: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.resource_name = key
	if TILES.has(key):
		var tile: Array = TILES[key]
		mat.albedo_texture = tile[1]
		if key == &"ashlar":
			# Keep the joints visible on the sun-facing wall beside the buff pilasters.
			mat.albedo_color = Color("#d0c8b8")
			mat.metallic_specular = 0.2
		mat.normal_enabled = true
		mat.normal_texture = tile[2]
		mat.roughness_texture = tile[3]
		mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		mat.roughness = 1.0
		mat.uv1_scale = Vector3.ONE / float(tile[0])
		mat.uv1_triplanar = true
		mat.uv1_world_triplanar = key != &"plum_cloth"
		mat.uv1_triplanar_sharpness = 6.0
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		return mat
	match key:
		&"grass":
			var field := NoiseTexture2D.new()
			var noise := FastNoiseLite.new()
			noise.frequency = 0.12
			field.noise = noise
			field.seamless = true
			var gradient := Gradient.new()
			gradient.colors = PackedColorArray([Color("#434e2c"), Color("#839253")])
			field.color_ramp = gradient
			mat.albedo_texture = field
			mat.roughness = 1.0
			mat.uv1_triplanar = true
			mat.uv1_world_triplanar = true
			mat.uv1_scale = Vector3.ONE * 0.25
		&"pool":
			mat.albedo_color = tint
			mat.roughness = 0.16
			mat.metallic_specular = 0.75
		&"bronze":
			mat.albedo_color = tint
			mat.metallic = 0.68
			mat.roughness = 0.39
		&"case_oak", &"velvet":
			mat = Shared.make_finish(&"oak" if key == &"case_oak" else &"fabric", tint)
			mat.uv1_world_triplanar = false
			mat.resource_name = key
		_:
			return Shared.make_finish(key, tint)
	return mat


# Reuse the existing box's vertices and collider. Assign each triangle once,
# including the reveals around window and door openings.
static func faces(body: StaticBody3D, positive: Vector3, front: Material, back: Material) -> void:
	var surface := body.get_node("Surface") as MeshInstance3D
	var edge := surface.material_override
	var arrays := surface.mesh.surface_get_arrays(0)
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var groups := [PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]
	for i in range(0, indices.size(), 3):
		var side := roundi(normals[indices[i]].dot(positive))
		groups[side + 1].append_array(indices.slice(i, i + 3))
	var mesh := ArrayMesh.new()
	for i in 3:
		arrays[Mesh.ARRAY_INDEX] = groups[i]
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(i, [back, edge, front][i])
	surface.material_override = null
	surface.mesh = mesh
