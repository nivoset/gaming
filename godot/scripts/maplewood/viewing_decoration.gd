extends RefCounted

const Bathroom := preload("res://scripts/maplewood/bathroom.gd")
const Domestic := preload("res://scripts/maplewood/domestic_fixtures.gd")
const Furniture := preload("res://scripts/college/furniture_models.gd")
const Casework := preload("res://scripts/college/casework.gd")
const Vegetation := preload("res://scripts/college/vegetation.gd")
const MAPLE_PRINT := preload("res://assets/college/wall_art/maple_study.png")

## Public showroom and the lived-in rooms behind it.
static func build(map) -> void:
	var timber := Color(0.30, 0.20, 0.13)
	var wood_light := Color(0.52, 0.36, 0.23)
	var fabric := Color(0.58, 0.48, 0.36)
	var paper := Color(0.88, 0.83, 0.69)
	var brass := Color(0.68, 0.49, 0.20)
	var green := Color(0.22, 0.38, 0.24)
	var red := Color(0.48, 0.16, 0.12)
	_signs(map)
	map.box("Showroom welcome mat", Vector3(2.0, 0.025, 8.65), Vector3(1.7, 0.05, 1.1), fabric, false)

	# The public showroom occupies the front west side; keep the doorway and
	# screened stair approach open. A low rug edge marks the early stair boundary.
	map.box("Showroom runner", Vector3(-0.65, 0.025, 11.95), Vector3(2.2, 0.05, 3.0), red, false)
	map.box("Runner boundary edging", Vector3(-0.65, 0.06, 13.35), Vector3(2.2, 0.08, 0.10), brass, false)
	Furniture.lounge(map, "Showroom broker’s settee", Vector3(-6.45, 0.425, 10.15), Vector3(2.78, 0.85, 0.91),
		3, Color("#a97a54"), timber, PI)
	Casework.table(map, "Listing folio table", Vector3(-3.95, 0.0, 9.8), Vector3(1.25, 0.48, 0.8), wood_light, timber)
	map.box("Listing folio", Vector3(-3.95, 0.51, 9.8), Vector3(0.66, 0.04, 0.48), paper, false)
	map.box("Viewing brochure", Vector3(-3.45, 0.52, 9.8), Vector3(0.22, 0.03, 0.32), green, false)
	# A real four-legged plant stand and clay pot replace the floating block arrangement.
	for x: float in [-7.84, -7.46]:
		for z: float in [11.86, 12.24]:
			map.box("Showroom plant stand leg", Vector3(x, 0.22, z), Vector3(0.055, 0.44, 0.055), timber, false, &"matte_wood")
	map.box("Showroom plant stand top", Vector3(-7.65, 0.45, 12.05), Vector3(0.52, 0.07, 0.52), timber, true, &"matte_wood")
	var pot := MeshInstance3D.new()
	pot.name = "Showroom tapered terracotta pot"
	var pot_mesh := CylinderMesh.new()
	pot_mesh.top_radius = 0.21
	pot_mesh.bottom_radius = 0.16
	pot_mesh.height = 0.40
	pot_mesh.radial_segments = 18
	pot.mesh = pot_mesh
	pot.position = Vector3(-7.65, 0.70, 12.05)
	pot.material_override = map.finish_material(&"painted_metal", Color("#a87550"))
	map.add_child(pot, true)
	var soil := MeshInstance3D.new()
	soil.name = "Showroom potting soil"
	var soil_mesh := CylinderMesh.new()
	soil_mesh.top_radius = 0.185
	soil_mesh.bottom_radius = 0.185
	soil_mesh.height = 0.025
	soil_mesh.radial_segments = 18
	soil.mesh = soil_mesh
	soil.position = Vector3(-7.65, 0.90, 12.05)
	soil.material_override = map.finish_material(&"matte_plaster", Color("#493b2e"))
	map.add_child(soil, true)
	Vegetation.planting(map, "Showroom arranged flowering pot", Vector3(-7.65, 0.91, 12.05), Vector2(0.34, 0.34), 902, true)
	# Leave a full aisle between the chair and the return wall to the sideboard.
	Furniture.chair(map, "Showroom side chair", Vector3(-3.96, 0.44, 11.0), Vector3(0.62, 0.88, 0.61),
		wood_light, Color("#74795d"))
	map.box("Staged showroom area rug", Vector3(-5.98, 0.009, 11.5), Vector3(3.35, 0.012, 2.05),
		Color("#a49a7a"), false, &"carpet")
	Domestic.framed_print(map, "Showroom mounted maple study", Vector3(-8.431, 1.72, 10.80), PI * 0.5,
		Vector2(0.65, 0.56), MAPLE_PRINT)
	Domestic.lamp(map, "Showroom side floor lamp", Vector3(-7.95, 0.0, 10.46), Color("#dfceb1"), 1.62)
	if map.after_dark:
		# Folio is shut at closing; this small cover is visual only.
		map.box("Closed listing folio cover", Vector3(-3.95, 0.55, 9.8), Vector3(0.68, 0.05, 0.5), red, false)
	else:
		map.box("Folio open page", Vector3(-4.12, 0.54, 9.8), Vector3(0.30, 0.035, 0.46), paper, false)

	# Upstairs west room is a private working office, clearly distinct from the
	# staged public showroom below. Keep the office door swing clear at z=11.1.
	Casework.desk(map, "Walnut listing desk", Vector3(-6.2, 3.20, 13.1), Vector3(2.20, 0.75, 0.91), Casework.Desk.FACULTY)
	map.box("Office paperwork", Vector3(-6.35, 3.971, 13.05), Vector3(0.62, 0.035, 0.48), paper, false, &"matte_plaster")
	Furniture.faculty_chair(map, "Broker’s swivel chair", Vector3(-6.2, 3.67, 14.08), Vector3(0.70, 0.94, 0.73),
		timber, green)
	map.box("Office filing cabinet", Vector3(-8.0, 3.72, 16.2), Vector3(0.72, 1.04, 0.62), wood_light)
	map.box("Cabinet top papers", Vector3(-8.0, 4.28, 16.2), Vector3(0.42, 0.04, 0.38), paper, false)

	# The east domestic room has personal laundry and a small bed, making it read
	# as the household's private rear kitchen / living end rather than showroom.
	Casework.table(map, "Rear worktable", Vector3(4.45, 0.0, 19.45), Vector3(1.65, 0.78, 0.72), wood_light, timber)
	map.box("Kitchen crock", Vector3(4.55, 0.91, 19.45), Vector3(0.26, 0.26, 0.26), Color("#b39a73"), false, &"painted_metal")
	map.box("Folded household cloth", Vector3(4.1, 0.828, 19.45), Vector3(0.42, 0.08, 0.34), fabric, false, &"fabric")
	Domestic.kitchen(map, "Viewing rear scullery", Vector3(4.06, 0.0, 20.88), Color("#a49376"), Color("#d5c8a3"), PI, 0.95)
	map.box("Scullery linoleum", Vector3(3.92, 0.007, 20.05), Vector3(2.96, 0.012, 2.37),
		Color("#8d8d72"), false, &"linoleum")
	# The bedroom is the only way to the bath. Leave a metre beside the
	# bed and at its foot so Kit can turn and use the door from either side.
	map.box("Domestic bed frame", Vector3(4.83, 3.46, 15.03), Vector3(1.30, 0.34, 2.10), timber)
	map.box("Domestic mattress", Vector3(4.83, 3.68, 15.03), Vector3(1.22, 0.16, 2.02), fabric, false)
	map.box("Bedroom quilt", Vector3(4.83, 3.78, 15.23), Vector3(1.19, 0.08, 1.38), Color(0.42, 0.48, 0.38), false)
	map.box("Bedroom pillow", Vector3(4.83, 3.79, 14.31), Vector3(0.68, 0.12, 0.38), paper, false)
	Casework.table(map, "Bedside stool", Vector3(4.92, 3.2, 13.62), Vector3(0.5, 0.49, 0.5), wood_light, wood_light)
	map.box("Bedside keepsake", Vector3(4.9, 3.72, 13.49), Vector3(0.13, 0.06, 0.12), brass, false)
	Domestic.lamp(map, "Packing lamp", Vector3(4.94, 3.69, 13.72), Color("#d9a056"), 0.38)
	# A few packing traces remain in the private room behind the polished public rooms.
	map.box("Viewing partly packed carton", Vector3(4.9, 3.56, 12.80), Vector3(0.74, 0.70, 0.66), Color("#a98259"), true, &"matte_plaster")
	map.box("Carton open left flap", Vector3(4.50, 3.94, 12.80), Vector3(0.42, 0.045, 0.66), Color("#b89267"), false, &"matte_plaster")
	map.box("Carton open right flap", Vector3(5.30, 3.94, 12.80), Vector3(0.42, 0.045, 0.66), Color("#b89267"), false, &"matte_plaster")
	map.box("Carton packing paper", Vector3(4.90, 3.95, 12.80), Vector3(0.47, 0.035, 0.42), Color("#ddd0b2"), false, &"matte_plaster")
	var runner := MeshInstance3D.new()
	runner.name = "Viewing rolled hallway runner"
	var runner_mesh := CylinderMesh.new()
	runner_mesh.top_radius = 0.12
	runner_mesh.bottom_radius = 0.12
	runner_mesh.height = 1.18
	runner_mesh.radial_segments = 16
	runner.mesh = runner_mesh
	runner.position = Vector3(4.32, 3.33, 12.80)
	runner.rotation.x = PI * 0.5
	runner.material_override = map.finish_material(&"carpet", Color("#8b6553"))
	map.add_child(runner, true)
	map.box("Bedroom empty-picture paint ghost", Vector3(5.535, 5.05, 15.65), Vector3(0.018, 0.82, 1.10), Color("#e5e1d7"), false, &"matte_plaster")
	map.box("Picture nail left", Vector3(5.505, 5.49, 15.25), Vector3(0.022, 0.05, 0.035), Color("#7f7667"), false, &"painted_metal")
	map.box("Picture nail right", Vector3(5.505, 5.49, 16.05), Vector3(0.022, 0.05, 0.035), Color("#7f7667"), false, &"painted_metal")
	Bathroom.build(map, "Viewing upstairs bathroom", Vector3(4.20, 3.2, 20.68),
		Vector3(5.20, 3.2, 18.62), Vector3(3.46, 3.2, 19.18),
		Rect2(3.12, 17.42, 2.42, 3.82), Bathroom.Style.VIEWING)
	Domestic.ceiling_light(map, "Scullery milk-glass light", Vector3(3.83, 2.95, 19.85), 0.96, 3.80)
	Domestic.lamp(map, "Listing desk task lamp", Vector3(-6.96, 3.95, 13.11), Color("#d3ab77"), 0.42)
	Domestic.entry_trim(map, "Office landing door casing", Vector3(-6.54, 3.20, 21.566), Vector3.BACK,
		Vector2(1.16, 2.10), Color("#9d9074"))
	Domestic.door_light(map, "Office landing lantern", Vector3(-6.54, 5.48, 21.568), Vector3.BACK)


static func _signs(map) -> void:
	# The broker changes the card in the shallow frame above the porch door.
	var header := Vector3(2.0, 2.36, 7.617)
	var stain := Color("#604a34")
	map.box("Viewing card frame", header, Vector3(1.49, 0.34, 0.05), stain, false, &"oak")
	var card := Color("#d9b79e") if map.after_dark else Color("#e4d4ae")
	map.box("Printed viewing card", header + Vector3.FORWARD * 0.030, Vector3(1.35, 0.25, 0.012),
		card, false, &"plaster")
	for x: float in [-0.63, 0.63]:
		map.box("Viewing card brass clip", header + Vector3(x, 0.106, -0.039), Vector3(0.04, 0.06, 0.018),
			Color("#9f8452"), false, &"painted_metal")
	var state := "VIEWING CLOSED" if map.after_dark else "VIEWING OPEN"
	map.sign_text(state, header + Vector3.FORWARD * 0.039, PI, 0.0032, false, &"dark")

	# A small plaque on the public side of the stair screen marks the private rooms.
	var screen := Vector3(-0.588, 1.55, 12.16)
	map.box("Private stair plaque", screen, Vector3(0.022, 0.18, 0.44), stain, false, &"oak")
	map.sign_text("PRIVATE", screen + Vector3.LEFT * 0.015, -PI / 2.0, 0.00225, false, &"cream")
