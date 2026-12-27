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

var keepsakes := preload("res://scripts/maplewood/keepsakes.gd").new()
var visited: Array[String] = []
var calls := preload("res://scripts/maplewood/household_calls.gd").new()
var listing_collected := false
var _room_finishes: Dictionary = {}
var _listing: StaticBody3D


func build() -> void:
	var surfaces := Street.Surfaces.new()
	var street_coupe := Street.build(self, surfaces)
	_build_listing()
	BennettLayout.build(self)
	WhitmoreLayout.build(self)
	ViewingLayout.build(self)
	surfaces.house_walls(self)
	Frontages.new().build(self)
	BennettDecoration.build(self, street_coupe)
	WhitmoreDecoration.build(self)
	ViewingDecoration.build(self)
	preload("res://scripts/maplewood/household.gd").build(self)
	add_child(keepsakes)
	_build_lighting()
	BennettLighting.build(self)
	WhitmoreLighting.build(self)
	ViewingLighting.build(self)
	for sign: Label3D in find_children("*", "Label3D", true, false):
		sign.shaded = true


func listing_hint() -> String:
	return "F + E to call once at each door\nBennett: lane, side door · call at rear\nWhitmore: west garden door · call here\nViewing: rear stair to office · call at rear kitchen"


func collect_listing() -> void:
	listing_collected = true
	if _listing != null:
		_listing.collision_layer = 0
		_listing.visible = false


func aiming_at_listing(player: Player) -> bool:
	if _listing == null or listing_collected:
		return false
	var eye := player.camera.global_position
	var query := PhysicsRayQueryParameters3D.create(eye, eye - player.camera.global_basis.z * 2.65, GEOMETRY | GLASS)
	query.hit_from_inside = true
	return get_world_3d().direct_space_state.intersect_ray(query).get("collider") == _listing


func _build_listing() -> void:
	# A folded agent's copy sits beside the market hours board at the forecourt.
	box("Listing support shelf", Vector3(-45.15, 1.13, -6.25), Vector3(0.72, 0.08, 0.38),
		Color("#72543d"), true, &"oak")
	_listing = box("Folded property listing", Vector3(-45.15, 1.205, -6.25), Vector3(0.34, 0.07, 0.23),
		Color("#dfd2b3"), true, &"matte_plaster")
	_listing.rotation.y = -0.24
	_listing.set_meta(&"interaction", &"listing")
	var crease := MeshInstance3D.new()
	crease.name = "Listing fold crease"
	var crease_mesh := BoxMesh.new()
	crease_mesh.size = Vector3(0.08, 0.012, 0.23)
	crease.mesh = crease_mesh
	crease.position.y = 0.041
	crease.material_override = finish_material(&"matte_plaster", Color("#a6906b"))
	_listing.add_child(crease)
	var print := Label3D.new()
	print.name = "Listing printed house numbers"
	print.text = "02  ·  03  ·  05"
	print.font_size = 9
	print.pixel_size = 0.0019
	print.position.y = 0.042
	print.rotation.x = -PI / 2.0
	print.modulate = Color("#4d493d")
	print.shaded = true
	_listing.add_child(print)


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


func indoors(at: Vector3) -> bool:
	var p := Vector2(at.x, at.z)
	return Rect2(-8.3, -23.9, 13.6, 16.7).has_point(p) or Rect2(18, -20, 9, 9).has_point(p) or Rect2(-8.6, 7.8, 14.3, 13.6).has_point(p)


func wall(label: String, center: Vector3, size: Vector3, color: Color, openings: Array = [], siding_side := 0,
		finish: StringName = &"") -> Array[StaticBody3D]:
	var sections := super.wall(label, center, size, color, openings, siding_side, finish)
	# Fit the wood lining to the actual opening, including the room side of
	# exterior doors. It stays in place when the leaf is opened.
	var along_x := size.x > size.z
	var across := Vector3.RIGHT if along_x else Vector3.BACK
	var normal := Vector3.BACK if along_x else Vector3.RIGHT
	var depth := size.dot(normal)
	var paint := Color("#dbc79e")
	for hole: Rect2 in openings:
		if hole.size.y < 1.95 or hole.size.y > 2.4 or not is_equal_approx(hole.position.y, center.y - size.y * 0.5):
			continue
		var origin := normal * normal.dot(center) + across * hole.get_center().x + Vector3.UP * hole.position.y
		for side in [-1, 1]:
			var post: Vector3 = origin + across * side * (hole.size.x / 2 + 0.026)
			box("Door lining", post + Vector3.UP * hole.size.y / 2, across * 0.07 + normal * (depth + 0.038) + Vector3.UP * hole.size.y, paint, false, &"matte_wood")
		box("Door head", origin + Vector3.UP * (hole.size.y + 0.028), across * (hole.size.x + 0.122) + normal * (depth + 0.04) + Vector3.UP * 0.07, paint, false, &"matte_wood")
		box("Oak saddle", origin + Vector3.UP * 0.012, across * hole.size.x + normal * (depth + 0.045) + Vector3.UP * 0.024, Color("#95603f"), false, &"oak")
	return sections
