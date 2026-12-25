extends RefCounted

const STREET_MODELS := preload("res://assets/maplewood/review80_street.glb")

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


static func build(map: Node3D) -> void:
	var street := STREET_MODELS.instantiate()
	var finishes: Dictionary[Material, StandardMaterial3D] = {}
	# The mesh noses point along local +X. Face the parked cars with traffic.
	for placement: Array in [
		["Coupe", "Teal coupe", Vector3(-17.3, 0.023, 37.35), 0.0],
		["Patrol", "Police cruiser", Vector3(-1.4, 0.023, 37.35), 0.0],
		["GoldCar", "Gold coupe", Vector3(13.65, 0.023, 37.35), 0.0],
		["GoldCar", "Gold coupe", Vector3(-50.2, 0.023, 12.0), -PI / 2.0],
		["Coupe", "Teal coupe", Vector3(51.65, 0.023, -14.0), PI / 2.0],
		["GoldCar", "Gold coupe", Vector3(-8.4, 0.025, -50.7), PI],
	]:
		var original := street.get_node(placement[0]) as MeshInstance3D
		var parked := MeshInstance3D.new()
		parked.name = "Parked town " + String(placement[1])
		parked.mesh = original.mesh
		parked.position = placement[2]
		parked.rotation.y = placement[3]
		for surface in range(parked.mesh.get_surface_count()):
			var material := original.get_active_material(surface) as StandardMaterial3D
			if not finishes.has(material):
				finishes[material] = _vehicle_finish(material)
			parked.set_surface_override_material(surface, finishes[material])
		map.add_child(parked, true)
	street.free()


static func _vehicle_finish(original: StandardMaterial3D) -> StandardMaterial3D:
	var swatch := original.resource_name.get_slice(" • ", 1).get_slice(".", 0)
	if not SWATCHES.has(swatch):
		return original
	var finish := original.duplicate() as StandardMaterial3D
	finish.albedo_texture = null
	finish.albedo_color = SWATCHES[swatch]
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
