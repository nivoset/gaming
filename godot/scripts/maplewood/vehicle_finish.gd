extends RefCounted

# Authored paint and trim swatches from Maplewood Night 80. The GLB carries
# grayscale material textures without the Blender color multipliers.
const SWATCHES := {
	"Amber": Color("#ffa12e"),
	"Blue glass": Color("#4a7076"),
	"Champagne": Color("#b3997b"),
	"Coupe Body Paint": Color("#38a7a0"),
	"Coupe Body Paint Shade": Color("#38a7a0"),
	"Deep petrol": Color("#121729"),
	"Garnet": Color("#b43824"),
	"GoldCar Body Paint": Color("#bb812e"),
	"GoldCar Body Paint Shade": Color("#bb812e"),
	"Ink": Color("#171619"),
	"Ivory": Color("#ffe6ba"),
	"Jade": Color("#32425a"),
	"Lagoon": Color("#1e2b42"),
	"Pearl": Color("#fff6dc"),
	"Rubber": Color("#242127"),
	"Seafoam": Color("#546080"),
	"Smoke": Color("#30434c"),
	"Vermilion": Color("#f85a33"),
}


static func apply_to(vehicle: MeshInstance3D, finishes: Dictionary[Material, StandardMaterial3D]) -> void:
	for surface in range(vehicle.mesh.get_surface_count()):
		var material := vehicle.get_active_material(surface) as StandardMaterial3D
		if not finishes.has(material):
			finishes[material] = _vehicle_finish(material)
		vehicle.set_surface_override_material(surface, finishes[material])


static func _vehicle_finish(original: StandardMaterial3D) -> StandardMaterial3D:
	var swatch := original.resource_name.get_slice(" • ", 1).get_slice(".", 0)
	var paint := Color.from_string(swatch, Color.TRANSPARENT)
	if not SWATCHES.has(swatch) and paint == Color.TRANSPARENT:
		return original
	var finish := original.duplicate() as StandardMaterial3D
	finish.albedo_texture = null
	finish.albedo_color = SWATCHES.get(swatch, paint)
	finish.normal_scale = 0.18
	finish.roughness = 0.43
	match swatch:
		"Ink", "Rubber":
			finish.roughness = 0.88
		"Blue glass", "Amber", "Garnet", "Vermilion":
			finish.roughness = 0.25
		"Champagne":
			finish.roughness = 0.30
			finish.metallic = 0.42
	return finish
