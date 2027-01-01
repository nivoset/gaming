extends RefCounted

const Shared := preload("res://scripts/museum/finishes.gd")
# Pattern repeat in metres, surface relief, base colour, normal and roughness.
const SURFACES := {
	&"marble": [3.6, 1.15,
		preload("res://assets/bank/verde_albedo.png"),
		preload("res://assets/bank/verde_normal.png"),
		preload("res://assets/bank/verde_roughness.png")],
	&"oak": [1.46, 1.15,
		preload("res://assets/bank/walnut_albedo.png"),
		preload("res://assets/bank/walnut_normal.png"),
		preload("res://assets/bank/walnut_roughness.png")],
	&"brass": [0.53, 0.82,
		preload("res://assets/bank/brass_albedo.png"),
		preload("res://assets/bank/brass_normal.png"),
		preload("res://assets/bank/brass_roughness.png")],
	&"terrazzo": [1.42, 1.0,
		preload("res://assets/bank/pavement_albedo.png"),
		preload("res://assets/bank/pavement_normal.png"),
		preload("res://assets/bank/pavement_roughness.png")],
	&"carpet": [1.08, 1.25,
		preload("res://assets/bank/moquette_albedo.png"),
		preload("res://assets/bank/moquette_normal.png"),
		preload("res://assets/bank/moquette_roughness.png")]
}


static func make(key: StringName, tint: Color) -> StandardMaterial3D:
	if key == &"steel":
		# The door and cabinet steel share the fine scratch and roughness
		# maps with brass but retain a cooler, less reflective alloy colour.
		var steel := make(&"brass", tint)
		steel.resource_name = &"steel"
		steel.albedo_texture = null
		steel.albedo_color = tint
		steel.roughness = 1.0
		steel.metallic = 0.68
		steel.normal_scale = 0.71
		return steel
	if not SURFACES.has(key):
		var shared := Shared.make(key, tint)
		if key == &"lamp":
			shared.albedo_texture = null
			shared.albedo_color = tint.darkened(0.24)
			shared.emission_enabled = true
			shared.emission = tint
			shared.emission_energy_multiplier = 0.69
		elif key == &"ashlar":
			shared.uv1_scale = Vector3.ONE / 2.6
			shared.normal_scale = 1.5
		elif key == &"bronze":
			shared.metallic = 0.78
			shared.roughness = 0.31
		return shared
	var tile: Array = SURFACES[key]
	var mat := StandardMaterial3D.new()
	mat.resource_name = key
	mat.albedo_texture = tile[2]
	mat.normal_enabled = true
	mat.normal_texture = tile[3]
	mat.normal_scale = tile[1]
	mat.roughness_texture = tile[4]
	mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	mat.roughness = 1.0
	mat.uv1_scale = Vector3.ONE / float(tile[0])
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_triplanar_sharpness = 5.0
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	match key:
		&"brass":
			mat.metallic = 0.91
		&"oak":
			# Preserve the colour wash on painted door leaves and the ledger.
			if tint.g > tint.r:
				mat.albedo_color = Color("#30ceb3")
			elif tint.r < 0.5:
				mat.albedo_color = Color("#d9c7bc")
		&"marble":
			mat.metallic_specular = 0.46
		&"carpet":
			if tint.g > tint.r:
				mat.albedo_color = Color(0.25, 1.9, 1.6)
	return mat
