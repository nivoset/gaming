extends RefCounted

const _TEXTURES := {
	&"plaster": preload("res://assets/college/materials/plaster.png"),
	&"oak": preload("res://assets/college/materials/oak.png"),
	&"terrazzo": preload("res://assets/college/materials/terrazzo.png"),
	&"linoleum": preload("res://assets/college/materials/linoleum.png"),
	&"brick": preload("res://assets/college/materials/brick.png"),
	&"fabric": preload("res://assets/college/materials/fabric.png"),
	&"carpet": preload("res://assets/college/materials/carpet.png"),
	&"painted_metal": preload("res://assets/college/materials/painted_metal.png"),
	&"concrete": preload("res://assets/college/materials/concrete.png"),
	&"tile": preload("res://assets/college/materials/tile.png"),
}

# PNGs describe a one metre square surface when projected in world space.
const _SCALE := {
	&"plaster": 1.0, &"oak": 0.72, &"terrazzo": 0.90, &"linoleum": 0.85,
	&"brick": 1.0, &"fabric": 0.55, &"carpet": 0.60, &"painted_metal": 0.75,
	&"concrete": 1.25, &"tile": 0.90,
}
const _ROUGHNESS := {
	&"plaster": 0.91, &"oak": 0.72, &"terrazzo": 0.60, &"linoleum": 0.58,
	&"brick": 0.90, &"fabric": 0.96, &"carpet": 0.98, &"painted_metal": 0.48,
	&"concrete": 0.94, &"tile": 0.52,
}

const _MATTE_FINISHES := {
	&"theater_carpet": &"carpet", &"stage_timber": &"oak", &"auditorium_terrazzo": &"terrazzo",
	&"backstage_linoleum": &"linoleum", &"matte_wood": &"oak",
	&"matte_plaster": &"plaster",
}


static func make_finish(finish: StringName, tint: Color) -> StandardMaterial3D:
	var key: StringName = _MATTE_FINISHES.get(finish, finish)
	if not _TEXTURES.has(key):
		key = &"plaster"
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.albedo_texture = _TEXTURES[key]
	material.roughness = _ROUGHNESS[key]
	if _MATTE_FINISHES.has(finish):
		material.roughness = 1.0
		material.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_triplanar_sharpness = 4.0
	var scale := 1.0 / float(_SCALE[key])
	material.uv1_scale = Vector3(scale, scale, scale)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return material
