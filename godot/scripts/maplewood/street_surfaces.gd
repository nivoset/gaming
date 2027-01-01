extends RefCounted

const WEATHER := preload("res://scripts/maplewood/street_finish.gdshader")
enum Kind { ROAD, PAVEMENT, LAWN, SIDING, SHINGLES, PAPER, BOARDS }
# Relative exposure since the last repaint or reroof, rather than a uniform dirt layer.
const EXPOSURE := {&"Lot01": 0.32, &"Lot04": 1.1, &"Lot06": 0.78, &"Lot07": 0.95, &"Lot08": 0.18}
var _grain: ImageTexture


func _init() -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 1971
	noise.frequency = 0.086
	noise.fractal_octaves = 4
	var image := noise.get_seamless_image(256, 256)
	image.generate_mipmaps()
	_grain = ImageTexture.create_from_image(image)


func _finish(tint: Color, kind: Kind, age: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = WEATHER
	mat.set_shader_parameter("grain", _grain)
	mat.set_shader_parameter("tint", tint)
	mat.set_shader_parameter("surface_kind", kind)
	mat.set_shader_parameter("age", age)
	return mat


func imported(mesh: MeshInstance3D, dark: bool) -> void:
	if mesh.name != &"Crescent" and not EXPOSURE.has(mesh.name):
		return
	for i in mesh.mesh.get_surface_count():
		var base := mesh.mesh.surface_get_material(i) as StandardMaterial3D
		var family := base.resource_name.get_slice(" • ", 0)
		var mat: Material
		if mesh.name == &"Crescent":
			match family:
				"Bitumen": mat = _finish(Color("#585860"), Kind.ROAD, 1.2)
				"Limestone": mat = _finish(Color("#c4b9a5"), Kind.PAVEMENT, 1.1)
				"Lawn": mat = _finish(Color("#829b54"), Kind.LAWN, 1.3)
				"Enamel":
					if dark and base.resource_name.ends_with("fff1cd"):
						var lens := base.duplicate() as StandardMaterial3D
						lens.emission_enabled = true
						lens.emission = Color("#ffdfab")
						lens.emission_energy_multiplier = 1.3
						mat = lens
		elif family in ["Clapboard", "Shingle"]:
			var age: float = EXPOSURE[mesh.name]
			var faded := base.albedo_color.lerp(Color("#b5ad94"), age * 0.23)
			mat = _finish(faded, Kind.SIDING if family == "Clapboard" else Kind.SHINGLES, age)
		if mat != null:
			mesh.set_surface_override_material(i, mat)


func house_walls(map: Node3D) -> void:
	var finishes := {}
	var paper := _finish(Color.WHITE, Kind.PAPER, 0.0)
	var boards := _finish(Color.WHITE, Kind.BOARDS, 0.0)
	for child in map.get_children():
		if not child is StaticBody3D:
			continue
		var wall_name := String(child.name)
		if wall_name.contains("ground floor") or wall_name.contains("upper floor") or wall_name.contains("upper front slab") or wall_name.contains("upper west slab") or wall_name.contains("upper rear slab") or wall_name.contains("upper east slab") or wall_name.contains("house cap") or wall_name.contains("roof cap"):
			child.get_node("Surface").material_override = boards
			continue
		if wall_name.contains("partition") or wall_name.contains("divider") or wall_name.contains("screen") or wall_name.contains("stair west wall") or wall_name.contains("Showroom west return"):
			child.get_node("Surface").material_override = paper
			continue
		if not wall_name.contains("wall") and not wall_name.contains("garage frontage"):
			continue
		var surface := child.get_child(1) as MeshInstance3D
		var tint := (surface.material_override as StandardMaterial3D).albedo_color
		var exposure := 0.0
		match tint:
			Color("#86a99f"): exposure = 0.98
			Color("#bc8069"): exposure = 0.61
			Color(0.78, 0.74, 0.66): exposure = 0.37
			_: continue
		var center := Vector3(-1.5, 0, -15.5) if child.position.z < 0.0 else Vector3(-1.45, 0, 14.6)
		if child.position.x > 12:
			center = Vector3(22.5, 0, -15.5)
		var along_x: bool = surface.mesh.size.x > surface.mesh.size.z
		var normal := Vector3.BACK * signf(child.position.z - center.z) if along_x else Vector3.RIGHT * signf(child.position.x - center.x)
		var key := [tint, normal]
		if not finishes.has(key):
			var mat := _finish(tint, Kind.SIDING, exposure)
			mat.set_shader_parameter("exterior", normal)
			finishes[key] = mat
		surface.material_override = finishes[key]
