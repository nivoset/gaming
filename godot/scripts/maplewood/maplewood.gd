extends "res://scripts/venue_geometry.gd"

const BennettLayout := preload("res://scripts/maplewood/bennett_layout.gd")
const WhitmoreLayout := preload("res://scripts/maplewood/whitmore_layout.gd")
const ViewingLayout := preload("res://scripts/maplewood/viewing_layout.gd")
const BennettDecoration := preload("res://scripts/maplewood/bennett_decoration.gd")
const WhitmoreDecoration := preload("res://scripts/maplewood/whitmore_decoration.gd")
const ViewingDecoration := preload("res://scripts/maplewood/viewing_decoration.gd")
const BennettLighting := preload("res://scripts/maplewood/bennett_lighting.gd")
const WhitmoreLighting := preload("res://scripts/maplewood/whitmore_lighting.gd")
const ViewingLighting := preload("res://scripts/maplewood/viewing_lighting.gd")
const Street := preload("res://scripts/maplewood/street.gd")
const Frontages := preload("res://scripts/maplewood/frontages.gd")
const SurfaceMaterials := preload("res://scripts/college/surface_materials.gd")

const START := Vector3(-43.0, 0.035, -4.35)
const UPSTAIRS := {
	"Bennett No. 02": Rect2(-8.3, -23.9, 13.6, 16.7),
	"Whitmore No. 03": Rect2(12.7, -23.9, 18.9, 17.4),
	"Viewing House No. 05": Rect2(-8.44, 7.96, 13.98, 13.27),
}

var visited: Array[String] = []
var _room_finishes: Dictionary = {}


func build() -> void:
	var surfaces := Street.Surfaces.new()
	var street_coupe := Street.build(self, surfaces)
	BennettLayout.build(self)
	WhitmoreLayout.build(self)
	ViewingLayout.build(self)
	surfaces.house_walls(self)
	Frontages.new().build(self)
	BennettDecoration.build(self, street_coupe)
	WhitmoreDecoration.build(self)
	ViewingDecoration.build(self)
	_build_lighting()
	BennettLighting.build(self)
	WhitmoreLighting.build(self)
	ViewingLighting.build(self)
	for sign: Label3D in find_children("*", "Label3D", true, false):
		sign.shaded = true


func visit_upper_floor(at: Vector3) -> String:
	if at.y < 3.17 or at.y > 3.5:
		return ""
	for house: String in UPSTAIRS:
		if house not in visited and UPSTAIRS[house].has_point(Vector2(at.x, at.z)):
			visited.append(house)
			return house
	return ""


func restricted(at: Vector3) -> bool:
	var point := Vector2(at.x, at.z)
	return (at.y > 2.0
		or Rect2(-8.3, -23.9, 18.8, 18.7).has_point(point)
		or Rect2(12.7, -23.9, 18.9, 17.4).has_point(point)
		or (Rect2(-10.6, 6.5, 18.9, 17.4).has_point(point) and (after_dark or at.z > 12.5)))


func finish_material(finish: StringName, tint: Color) -> StandardMaterial3D:
	if finish not in [&"matte_wood", &"matte_plaster", &"fabric", &"carpet", &"tile", &"linoleum"]:
		return super.finish_material(finish, tint)
	var key := [finish, tint]
	if not _room_finishes.has(key):
		_room_finishes[key] = SurfaceMaterials.make_finish(finish, tint)
	return _room_finishes[key]


func _build_lighting() -> void:
	var environment := WorldEnvironment.new()
	var settings := Environment.new()
	var haze := Color("#303b54") if after_dark else Color("#bdcdd0")
	var sky := Sky.new()
	var gradient := ProceduralSkyMaterial.new()
	gradient.sky_top_color = Color("#222a44") if after_dark else Color("#6c919d")
	gradient.sky_horizon_color = haze
	gradient.ground_horizon_color = haze
	gradient.ground_bottom_color = Color("#26323b") if after_dark else Color("#82908a")
	sky.sky_material = gradient
	settings.sky = sky
	settings.background_mode = Environment.BG_SKY
	settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color = Color("#a9b8eb") if after_dark else Color("#e9e4d5")
	settings.ambient_light_energy = 0.36 if after_dark else 0.39
	settings.fog_enabled = true
	settings.fog_light_color = haze
	settings.fog_density = 0.008 if after_dark else 0.004
	environment.environment = settings
	add_child(environment)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-33, 36, 0) if after_dark else Vector3(-41, -48, 0)
	key.light_color = Color("#a0b5e0") if after_dark else Color("#ffdca7")
	key.light_energy = 0.25 if after_dark else 0.66
	key.shadow_enabled = not after_dark
	key.directional_shadow_max_distance = 75.0
	add_child(key)
