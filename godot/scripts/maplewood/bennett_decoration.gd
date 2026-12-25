extends RefCounted

const Domestic := preload("res://scripts/maplewood/domestic_fixtures.gd")
const Furniture := preload("res://scripts/college/furniture_models.gd")
const Casework := preload("res://scripts/college/casework.gd")
const Details := preload("res://scripts/maplewood/interior_details.gd")
const RIVER_PRINT := preload("res://assets/college/wall_art/river_etching.png")

static func build(map, street_coupe: MeshInstance3D) -> void:
	var timber := Color("#684b36")
	var dark_wood := Color("#43352c")
	var metal := Color("#555b5a")
	var cream := Color("#d9c9a6")
	var blue := Color("#526a78")
	var red := Color("#9b4935")
	var green := Color("#66745a")
	var cloth := Color("#c5b49a")
	# Garage work area is kept along the east wall; the middle lane at x=7.8 stays open.
	map.box("Bennett garage workbench frame", Vector3(9.65, 0.48, -12.50), Vector3(1.25, 0.9, 0.55), timber, true)
	map.box("Bennett garage bench top", Vector3(9.55, 0.98, -12.50), Vector3(1.55, 0.12, 0.85), Color("#876545"), true)
	map.box("Bennett bench lower shelf", Vector3(9.55, 0.34, -12.50), Vector3(1.35, 0.08, 0.62), dark_wood, false)
	map.box("Bennett pegboard", Vector3(10.24, 1.92, -12.50), Vector3(0.08, 1.35, 2.25), Color("#a78157"), false)
	# Neat hanging tools, intentionally shallow against the board.
	map.box("Bennett hanging spanner", Vector3(10.17, 2.18, -13.22), Vector3(0.06, 0.42, 0.09), metal, false)
	map.box("Bennett hanging mallet handle", Vector3(10.16, 1.92, -12.88), Vector3(0.06, 0.52, 0.08), timber, false)
	map.box("Bennett mallet head", Vector3(10.15, 2.19, -12.88), Vector3(0.1, 0.12, 0.34), dark_wood, false)
	map.box("Bennett screwdriver", Vector3(10.16, 1.83, -12.46), Vector3(0.06, 0.4, 0.07), red, false)
	map.box("Bennett pegboard tin", Vector3(10.14, 1.53, -11.97), Vector3(0.16, 0.28, 0.43), Color("#8c8c7c"), false)
	# Hand-me-down garage hobby: a bike half-dismantled for a weekend repair.
	Details.torus(map, "Bennett bicycle front wheel", Vector3(10.02, 1.03, -11.18), 0.43, 0.39, metal,
		Vector3(0.0, 0.0, PI * 0.5))
	Details.torus(map, "Bennett bicycle rear wheel", Vector3(10.02, 1.03, -10.14), 0.43, 0.39, metal,
		Vector3(0.0, 0.0, PI * 0.5))
	Details.wheel_spokes(map, "Bennett bicycle front spokes", Vector3(10.02, 1.03, -11.18), 0.39, Color("#aab0a8"))
	Details.wheel_spokes(map, "Bennett bicycle rear spokes", Vector3(10.02, 1.03, -10.14), 0.39, Color("#aab0a8"))
	# Two padded wall hooks carry the rims; the wheel centres sit just clear of the east wall.
	for z: float in [-11.18, -10.14]:
		map.box("Bennett bicycle wall hook stem", Vector3(10.18, 1.43, z), Vector3(0.34, 0.07, 0.07), metal, false, &"painted_metal")
		map.box("Bennett bicycle wall hook lip", Vector3(10.00, 1.48, z), Vector3(0.08, 0.13, 0.07), Color("#6f7773"), false, &"painted_metal")
	var crank := Vector3(9.99, 0.98, -10.55)
	var saddle := Vector3(9.99, 1.49, -10.34)
	var crown := Vector3(9.99, 1.39, -11.04)
	var rear := Vector3(9.99, 1.03, -10.14)
	Details.tube(map, rear, saddle, red)
	Details.tube(map, rear, crank, red)
	Details.tube(map, crank, saddle, red)
	Details.tube(map, crank, crown, red)
	Details.tube(map, saddle, crown, red)
	Details.tube(map, crown, Vector3(9.99, 1.03, -11.18), red)
	Details.tube(map, crown, Vector3(9.99, 1.54, -11.14), metal)
	map.box("Bennett bicycle handlebar", Vector3(10.00, 1.54, -11.14), Vector3(0.46, 0.055, 0.055), metal, false, &"painted_metal")
	map.box("Bennett bicycle saddle", Vector3(10.00, 1.51, -10.29), Vector3(0.30, 0.10, 0.16), dark_wood, false, &"matte_wood")
	map.box("Bennett folded repair rag", Vector3(9.52, 1.08, -12.08), Vector3(0.32, 0.035, 0.22), Color("#647b78"), false, &"fabric")
	map.box("Bennett pencilled repair card", Vector3(10.175, 1.53, -13.65), Vector3(0.035, 0.32, 0.48), Color("#eadab2"), false, &"matte_plaster")
	map.sign_text("BIKE / SAT", Vector3(10.14, 1.53, -13.65) + Vector3.LEFT * 0.025, -PI / 2.0,
		0.0016, false, &"dark")
	# Small work lamp and hardware on the bench.
	map.box("Bennett bench vise base", Vector3(9.18, 1.08, -12.76), Vector3(0.34, 0.12, 0.25), metal, false)
	map.box("Bennett bench vise jaws", Vector3(9.18, 1.2, -12.76), Vector3(0.28, 0.12, 0.12), metal, false)
	map.box("Bennett garage toolbox", Vector3(9.72, 1.2, -12.19), Vector3(0.52, 0.38, 0.42), red, false)
	if map.after_dark:
		map.box("Bennett toolbox lid", Vector3(9.72, 1.42, -12.19), Vector3(0.55, 0.08, 0.45), red, false)
	else:
		map.box("Bennett raised toolbox lid", Vector3(9.72, 1.59, -12.38), Vector3(0.55, 0.38, 0.08), red, false)
		map.box("Bennett toolbox tray", Vector3(9.72, 1.40, -12.15), Vector3(0.46, 0.04, 0.29), dark_wood, false)
	map.box("Bennett toolbox latch", Vector3(9.72, 1.37, -11.95), Vector3(0.1, 0.09, 0.035), Color("#d1b66c"), false)
	_garage_coupe(map, street_coupe)
	map.box("Bennett garage service mat", Vector3(8.0, 0.015, -16.0), Vector3(1.25, 0.03, 1.5), Color("#4b4b45"), false)
	map.box("Bennett garage oil can", Vector3(8.95, 0.36, -18.3), Vector3(0.32, 0.55, 0.32), Color("#8e6233"), false)
	map.box("Bennett garage oil can spout", Vector3(8.95, 0.68, -18.3), Vector3(0.08, 0.13, 0.22), metal, false)
	map.box("Bennett garage wall shelf", Vector3(10.12, 1.45, -19.5), Vector3(0.48, 0.1, 1.4), timber, false)
	map.box("Bennett garage paint tin", Vector3(9.95, 1.65, -19.85), Vector3(0.27, 0.3, 0.28), Color("#c3a84c"), false)
	map.box("Bennett garage paint tin green", Vector3(9.95, 1.65, -19.35), Vector3(0.27, 0.3, 0.28), green, false)
	map.box("Bennett garage broom shaft", Vector3(10.13, 1.25, -21.0), Vector3(0.09, 1.45, 0.09), timber, false)
	map.box("Bennett garage broom head", Vector3(10.12, 0.5, -21.0), Vector3(0.2, 0.15, 0.38), Color("#ad9a65"), false)
	# The shelves are stocked for the coupe and the family, not a showroom display.
	Details.cylinder(map, "Bennett tin of polishing wax", Vector3(10.07, 1.62, -19.00), 0.15, 0.22, Color("#d0b568"))
	map.box("Bennett upper garage shelf", Vector3(10.12, 1.85, -19.5), Vector3(0.48, 0.08, 1.4), timber, false, &"matte_wood")
	map.box("Bennett folded road atlas", Vector3(10.09, 1.92, -19.02), Vector3(0.38, 0.06, 0.30), Color("#7e986e"), false, &"fabric")
	map.box("Bennett coupe service manual", Vector3(10.09, 2.00, -19.02), Vector3(0.34, 0.10, 0.28), Color("#9b4935"), false, &"fabric")
	map.box("Bennett garage work stool", Vector3(8.93, 0.34, -12.44), Vector3(0.42, 0.08, 0.40), Color("#7d5d40"), true, &"matte_wood")
	map.box("Bennett stool legs", Vector3(8.93, 0.18, -12.44), Vector3(0.32, 0.30, 0.32), dark_wood, false, &"matte_wood")
	# Mudroom essentials sit against the east side, leaving the inner door approach clear.
	map.box("Bennett mudroom boot mat", Vector3(3.75, 0.02, -22.3), Vector3(1.25, 0.04, 0.85), Color("#55493d"), false)
	map.box("Bennett mudroom left boot", Vector3(3.5, 0.18, -22.2), Vector3(0.24, 0.32, 0.43), dark_wood, false)
	map.box("Bennett mudroom right boot", Vector3(3.85, 0.18, -22.2), Vector3(0.24, 0.32, 0.43), Color("#59402f"), false)
	map.box("Bennett mudroom lunch tin", Vector3(4.45, 0.3, -22.5), Vector3(0.38, 0.3, 0.3), Color("#75806d"), false)
	map.box("Bennett mudroom lunch tin handle", Vector3(4.45, 0.48, -22.5), Vector3(0.18, 0.05, 0.14), metal, false)
	map.box("Bennett mudroom coat hook rail", Vector3(4.45, 1.72, -23.68), Vector3(1.25, 0.12, 0.1), timber, false)
	map.box("Bennett mudroom keys", Vector3(4.35, 1.55, -23.58), Vector3(0.16, 0.08, 0.04), Color("#d1b66c"), false)
	map.box("Bennett mudroom hanging coat", Vector3(4.8, 1.1, -23.62), Vector3(0.48, 0.92, 0.12), blue, false)
	# Front bedroom: a restrained blue quilt, bedside table and folded blanket.
	map.box("Bennett upstairs front bed base", Vector3(-5.1, 3.48, -10.15), Vector3(2.25, 0.38, 2.65), dark_wood, true)
	map.box("Bennett upstairs front mattress", Vector3(-5.1, 3.72, -10.15), Vector3(2.12, 0.16, 2.5), cream, false)
	map.box("Bennett upstairs front quilt", Vector3(-5.1, 3.84, -10.4), Vector3(2.12, 0.12, 1.95), blue, false)
	map.box("Bennett upstairs front pillow", Vector3(-5.1, 3.86, -9.15), Vector3(1.25, 0.15, 0.52), cloth, false)
	map.box("Bennett front bedroom bedside", Vector3(-6.75, 3.55, -9.15), Vector3(0.58, 0.62, 0.58), timber, true)
	map.box("Bennett front bedroom book", Vector3(-6.75, 3.89, -9.15), Vector3(0.3, 0.07, 0.4), red, false)
	map.box("Bennett front bedroom rug", Vector3(-5.0, 3.23, -11.9), Vector3(2.2, 0.035, 1.25), Color("#8a6553"), false)
	# Rear room uses a warmer checked-looking layered bed and a small chest at the wall.
	map.box("Bennett upstairs rear bed base", Vector3(0.55, 3.48, -21.55), Vector3(2.25, 0.38, 2.7), timber, true)
	map.box("Bennett upstairs rear mattress", Vector3(0.55, 3.72, -21.55), Vector3(2.12, 0.16, 2.55), cloth, false)
	map.box("Bennett upstairs rear quilt", Vector3(0.55, 3.84, -21.8), Vector3(2.12, 0.12, 1.92), green, false)
	map.box("Bennett upstairs rear folded throw", Vector3(0.55, 3.92, -20.95), Vector3(2.12, 0.08, 0.32), red, false)
	map.box("Bennett upstairs rear pillow", Vector3(0.55, 3.86, -20.55), Vector3(1.25, 0.15, 0.5), cream, false)
	map.box("Bennett upstairs rear chest", Vector3(-1.18, 3.57, -23.04), Vector3(0.98, 0.58, 0.56), dark_wood, true)
	map.box("Bennett upstairs rear chest lid", Vector3(-1.18, 3.89, -23.04), Vector3(1.02, 0.08, 0.59), timber, false)
	map.box("Bennett upstairs rear rug", Vector3(0.5, 3.23, -19.95), Vector3(2.35, 0.035, 1.25), Color("#78634b"), false)
	_household_rooms(map)


static func _household_rooms(map) -> void:
	var oak := Color("#775139")
	var cloth := Color("#827954")
	map.box("Bennett family room woven rug", Vector3(2.28, 0.025, -10.1), Vector3(3.4, 0.022, 2.85),
		Color("#a08b69"), false, &"carpet")
	map.box("Bennett rug sun-faded center", Vector3(2.3, 0.038, -10.08), Vector3(1.86, 0.009, 1.2),
		Color("#b19d7a"), false, &"carpet")
	Furniture.lounge(map, "Bennett family settee", Vector3(2.3, 0.41, -11.25), Vector3(2.38, 0.80, 0.87),
		3, cloth, oak, PI)
	Casework.table(map, "Bennett low tea table", Vector3(2.3, 0.01, -9.90), Vector3(1.38, 0.43, 0.62), oak, oak)
	map.box("Folded evening paper", Vector3(2.08, 0.447, -9.94), Vector3(0.38, 0.022, 0.27),
		Color("#e1d5b8"), false, &"matte_plaster")
	map.box("Bennett walnut radio cabinet", Vector3(4.65, 0.44, -8.65), Vector3(0.55, 0.86, 1.10),
		oak, true, &"matte_wood")
	map.box("Radio cloth grille", Vector3(4.36, 0.53, -8.65), Vector3(0.026, 0.34, 0.89),
		Color("#aaa07c"), false, &"fabric")
	map.box("Radio tuning scale", Vector3(4.35, 0.77, -8.65), Vector3(0.030, 0.095, 0.76),
		Color("#cec18b"), false, &"painted_metal")
	Domestic.framed_print(map, "Bennett framed river print", Vector3(0.0, 1.65, -9.15), PI * 0.5,
		Vector2(0.65, 0.47), RIVER_PRINT)
	Domestic.lamp(map, "Bennett reading floor lamp", Vector3(3.96, 0.01, -11.3), Color("#dbcea0"), 1.46)
	Domestic.framed_print(map, "Bennett school keepsake", Vector3(5.145, 1.48, -9.92), -PI * 0.5,
		Vector2(0.58, 0.43), preload("res://assets/college/wall_art/elm_residence.png"))
	map.box("Bennett school ribbon", Vector3(4.65, 0.888, -8.65), Vector3(0.14, 0.035, 0.18), Color("#a34b3d"), false, &"fabric")

	map.box("Bennett kitchen linoleum", Vector3(0.72, 0.018, -22.34), Vector3(3.88, 0.012, 2.31),
		Color("#aca17d"), false, &"linoleum")
	Domestic.kitchen(map, "Bennett painted kitchen", Vector3(0.86, 0.01, -23.36),
		Color("#b2b09a"), Color("#d6c9a1"), 0.0)
	Domestic.bathroom(map, "Bennett upstairs bath", Vector3(3.93, 3.20, -23.31),
		Vector3(4.68, 3.20, -21.18), Vector3(2.56, 3.20, -22.42), 5.12, Color("#83a29a"))
	Domestic.ceiling_light(map, "Bennett kitchen ceiling fixture", Vector3(0.85, 2.95, -22.15), 1.10, 3.75)
	Domestic.entry_trim(map, "Bennett side garage door casing", Vector3(10.654, 0.0, -21.85), Vector3.RIGHT,
		Vector2(1.20, 2.12), Color("#9a9f82"))
	Domestic.door_light(map, "Bennett garage side bulkhead", Vector3(10.652, 2.29, -21.85), Vector3.RIGHT)


static func _garage_coupe(map, source: MeshInstance3D) -> void:
	var coupe := MeshInstance3D.new()
	coupe.name = "Bennett garage coupe"
	coupe.mesh = source.mesh
	coupe.position = Vector3(6.38, 0.012, -13.4)
	coupe.rotation.y = -PI * 0.5
	coupe.scale = Vector3.ONE * 0.92
	for surface in range(coupe.mesh.get_surface_count()):
		coupe.set_surface_override_material(surface, source.get_active_material(surface))
	map.add_child(coupe)
	coupe.create_trimesh_collision()
