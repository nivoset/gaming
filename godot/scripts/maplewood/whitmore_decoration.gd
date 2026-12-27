extends RefCounted

const Domestic := preload("res://scripts/maplewood/domestic_fixtures.gd")
const Furniture := preload("res://scripts/college/furniture_models.gd")
const Casework := preload("res://scripts/college/casework.gd")
const Details := preload("res://scripts/maplewood/interior_details.gd")
const AUTUMN_PRINT := preload("res://assets/college/wall_art/autumn_sky.png")

# Lived-in furnishings for Whitmore No. 03. Keep the stair, hall and balcony
# threshold open so Margaret can make her circuit without clipping props.
static func build(map) -> void:
	var wood := Color("#654a36")
	var dark_wood := Color("#382b24")
	var fabric := Color("#9b7657")
	var cream := Color("#d6c7a7")
	var green := Color("#64704d")
	var brass := Color("#b18a4d")
	var paper := Color("#e4d9bd")
	_household_rooms(map)

	# Front porch: a small, worn mat beside the entry, clear of the approach.
	map.box("Whitmore worn porch mat", Vector3(21.55, 0.025, -9.55), Vector3(0.85, 0.04, 0.55), Color("#78634b"), false)
	# Margaret keeps a small garden kit by the door she uses to go outside.
	Details.cylinder(map, "Margaret enamel watering can body", Vector3(18.56, 0.20, -17.72), 0.21, 0.40, Color("#76866d"))
	Details.cylinder(map, "Margaret watering-can neck", Vector3(18.56, 0.44, -17.72), 0.105, 0.10, Color("#76866d"))
	map.box("Margaret watering-can handle", Vector3(18.56, 0.52, -17.72), Vector3(0.30, 0.08, 0.09), Color("#52644c"), false, &"painted_metal")
	map.box("Margaret watering-can spout", Vector3(18.32, 0.34, -17.72), Vector3(0.34, 0.07, 0.07), Color("#76866d"), false, &"painted_metal")
	Details.cylinder(map, "Margaret brass rose sprinkler", Vector3(18.14, 0.34, -17.72), 0.075, 0.045, Color("#b18a4d"))
	map.box("Margaret seed packet ledge", Vector3(18.34, 0.62, -17.23), Vector3(0.42, 0.06, 0.18), Color("#73543c"), false, &"matte_wood")
	for z: float in [-17.31, -17.15]:
		map.box("Margaret seed ledge wall bracket", Vector3(18.16, 0.51, z), Vector3(0.30, 0.18, 0.055), Color("#73543c"), false, &"matte_wood")
	map.box("Margaret seed packet nasturtium", Vector3(18.24, 0.73, -17.23), Vector3(0.12, 0.18, 0.025), Color("#c78b51"), false, &"matte_plaster")
	map.box("Margaret seed packet sweet pea", Vector3(18.40, 0.73, -17.22), Vector3(0.12, 0.18, 0.025), Color("#928c67"), false, &"matte_plaster")
	map.box("Margaret gardening gloves", Vector3(18.56, 0.08, -17.34), Vector3(0.34, 0.07, 0.22), Color("#b7a275"), false, &"fabric")

	# Breakfast furniture stays in the west room. Clear the setting after dark.
	Casework.table(map, "Whitmore breakfast table", Vector3(19.45, 0, -14.0), Vector3(1.35, 0.94, 0.85), wood, dark_wood)
	Furniture.chair(map, "Whitmore breakfast chair", Vector3(19.45, 0.46, -13.16), Vector3(0.51, 0.92, 0.5), wood, fabric)
	if not map.after_dark:
		map.box("Whitmore breakfast cloth", Vector3(19.45, 0.96, -14.0), Vector3(0.95, 0.025, 0.6), cream, false)
		var china := Color("#f2e2bf")
		Details.cylinder(map, "Whitmore breakfast teapot", Vector3(19.42, 1.062, -13.97), 0.088, 0.177, china)
		Details.cylinder(map, "Saucer lid", Vector3(19.42, 1.16, -13.97), 0.079, 0.028, green)
		Details.cylinder(map, "Lid knob", Vector3(19.42, 1.19, -13.97), 0.023, 0.035, brass)
		Details.torus(map, "Handle", Vector3(19.52, 1.064, -13.97), 0.063, 0.047, china, Vector3(PI/2, 0, 0))
		Details.tube(map, Vector3(19.36, 1.028, -13.97), Vector3(19.271, 1.134, -13.97), china)
		for z in [-14.14, -13.84]:
			Details.cylinder(map, "Saucer", Vector3(19.74, 0.98, z), 0.09, 0.016, green)
			Details.cylinder(map, "Cup", Vector3(19.74, 1.028, z), 0.052, 0.084, china)
			Details.cylinder(map, "Tea", Vector3(19.74, 1.071, z), 0.046, 0.003, dark_wood)
			Details.torus(map, "Handle", Vector3(19.79, 1.03, z), 0.031, 0.022, china, Vector3(PI/2, 0, 0))

	# Reading corner: armchair faces the front window; side table and book are
	# set back from the interior doorway and circulation line.
	Furniture.lounge(map, "Whitmore reading chair", Vector3(23.15, 0.46, -13.55), Vector3(1.05, 0.92, 0.85), 1, green, wood, PI)
	Casework.table(map, "Whitmore reading side table", Vector3(23.60, 0, -14.25), Vector3(0.55, 0.78, 0.5), wood, dark_wood)
	map.box("Whitmore open reading book", Vector3(23.60, 0.81, -14.25), Vector3(0.36, 0.035, 0.25), paper, false)
	map.box("Whitmore side table spectacles", Vector3(23.47, 0.85, -14.18), Vector3(0.17, 0.025, 0.08), brass, false)

	# Rear kitchen breakfast remnants stay away from the east kitchen door swing.
	Casework.table(map, "Whitmore kitchen work table", Vector3(23.2, 0, -18.1), Vector3(1.45, 0.88, 0.72), wood, dark_wood)
	map.box("Whitmore kitchen bread board", Vector3(22.95, 0.91, -18.08), Vector3(0.48, 0.035, 0.28), cream, false)

	# Margaret's bedroom, west of the balcony door and clear of the stair opening.
	map.box("Margaret bed base", Vector3(19.75, 3.58, -16.6), Vector3(2.1, 0.55, 2.8), dark_wood)
	map.box("Margaret mattress", Vector3(19.75, 3.9, -16.6), Vector3(1.95, 0.2, 2.65), cream, false)
	map.box("Margaret quilt", Vector3(19.75, 4.04, -15.95), Vector3(1.92, 0.12, 1.35), Color("#78805d"), false)
	map.box("Margaret pillows", Vector3(19.75, 4.05, -17.65), Vector3(1.45, 0.16, 0.48), paper, false)
	map.box("Margaret bedside table", Vector3(21.1, 3.72, -17.65), Vector3(0.55, 0.65, 0.5), wood)
	map.box("Margaret bedside book", Vector3(21.1, 4.08, -17.65), Vector3(0.28, 0.045, 0.2), paper, false)
	Furniture.chair(map, "Margaret dressing chair", Vector3(20.95, 3.65, -13.6), Vector3(0.55, 0.9, 0.55), wood, fabric, -PI/2)

	# Balcony tea and binoculars occupy the far west edge, leaving the full door
	# approach from (24.8, 4.25, -11) toward z=-9.7 open.
	map.box("Margaret balcony tea table", Vector3(22.95, 3.52, -9.85), Vector3(0.8, 0.12, 0.65), wood)
	map.box("Margaret balcony tea table leg", Vector3(22.95, 3.3, -9.85), Vector3(0.14, 0.34, 0.14), dark_wood, false)
	map.box("Margaret balcony teapot", Vector3(22.8, 3.68, -9.83), Vector3(0.22, 0.18, 0.2), Color("#eee6d4"), false)
	map.box("Margaret balcony teacup", Vector3(23.15, 3.64, -9.82), Vector3(0.14, 0.1, 0.14), brass, false)
	map.box("Margaret balcony binoculars", Vector3(23.0, 3.84, -9.83), Vector3(0.27, 0.11, 0.1), dark_wood, false)

	if map.after_dark:
		# Dusk reset: no breakfast setting; Margaret has turned her chair inward
		# and left her notebook open in the bedroom.
		map.box("Margaret balcony chair dusk seat", Vector3(23.62, 3.62, -10.65), Vector3(0.72, 0.18, 0.68), fabric)
		map.box("Margaret balcony chair dusk back", Vector3(23.45, 4.0, -10.65), Vector3(0.16, 0.75, 0.68), fabric)
		map.box("Margaret open notebook", Vector3(20.95, 4.08, -13.65), Vector3(0.34, 0.04, 0.24), paper, false)
	else:
		map.box("Margaret balcony watch chair seat", Vector3(23.62, 3.62, -10.35), Vector3(0.72, 0.18, 0.68), fabric)
		map.box("Margaret balcony watch chair back", Vector3(23.62, 4.0, -10.65), Vector3(0.72, 0.75, 0.16), fabric)
		map.box("Margaret morning watch notebook", Vector3(23.62, 3.74, -10.35), Vector3(0.3, 0.035, 0.22), paper, false)


static func _household_rooms(map) -> void:
	var walnut := Color("#704738")
	var paper := Color("#e4d9bd")
	map.box("Whitmore garden-room wool rug", Vector3(19.46, 0.022, -17.58), Vector3(2.48, 0.018, 2.10),
		Color("#96745e"), false, &"carpet")
	map.box("Whitmore rug kept-center", Vector3(19.48, 0.034, -17.60), Vector3(1.30, 0.009, 1.12),
		Color("#a58267"), false, &"carpet")
	Furniture.lounge(map, "Whitmore garden-room settee", Vector3(19.48, 0.43, -18.37), Vector3(2.30, 0.84, 0.90),
		2, Color("#944f43"), walnut, PI)
	Casework.table(map, "Whitmore side tea table", Vector3(20.36, 0.01, -17.49), Vector3(0.53, 0.52, 0.55), walnut, walnut)
	map.box("Whitmore tea tray", Vector3(20.35, 0.545, -17.49), Vector3(0.39, 0.022, 0.28),
		Color("#a7905d"), false, &"painted_metal")
	map.box("Whitmore tea cup", Vector3(20.30, 0.591, -17.53), Vector3(0.095, 0.075, 0.092),
		Color("#e3d9c0"), false, &"painted_metal")
	map.box("Margaret mending basket", Vector3(19.02, 0.20, -17.50), Vector3(0.44, 0.40, 0.40),
		Color("#98724c"), false, &"matte_wood")
	map.box("Margaret mending basket rim", Vector3(19.02, 0.42, -17.50), Vector3(0.48, 0.06, 0.44),
		Color("#ad895b"), false, &"matte_wood")
	map.box("Margaret folded blue wool", Vector3(19.04, 0.47, -17.50), Vector3(0.28, 0.10, 0.28),
		Color("#667e88"), false, &"fabric")
	Domestic.framed_print(map, "Whitmore framed autumn sky", Vector3(18.115, 1.69, -14.60), PI * 0.5,
		Vector2(0.64, 0.49), AUTUMN_PRINT)
	Domestic.lamp(map, "Whitmore garden-room standard lamp", Vector3(18.29, 0.01, -17.53), Color("#e0be92"), 1.52)

	map.box("Whitmore patterned kitchen linoleum", Vector3(25.93, 0.020, -18.97), Vector3(1.97, 0.012, 1.74),
		Color("#a9a48c"), false, &"linoleum")
	Domestic.kitchen(map, "Whitmore enamel kitchen", Vector3(25.64, 0.01, -19.52),
		Color("#9ba48c"), Color("#dac6a0"), 0.0, 0.79)
	Domestic.entry_trim(map, "Whitmore garden door casing", Vector3(17.884, 0.0, -16.31), Vector3.LEFT,
		Vector2(1.18, 2.10), Color("#d5b28f"))
	Domestic.door_light(map, "Whitmore garden door lamp", Vector3(17.885, 2.29, -16.31), Vector3.LEFT)
	Casework.table(map, "Margaret walnut dressing table", Vector3(19.42, 3.2, -13.12),
		Vector3(1.35, 0.75, 0.52), walnut, walnut)
	map.box("Margaret tied correspondence", Vector3(19.73, 4.02, -12.97), Vector3(0.36, 0.09, 0.25), paper, false, &"matte_plaster")
	map.box("Margaret letter ribbon", Vector3(19.73, 4.07, -12.97), Vector3(0.055, 0.02, 0.27), Color("#a66d5d"), false, &"fabric")
	map.box("Margaret fountain pen", Vector3(19.16, 4.00, -13.13), Vector3(0.035, 0.025, 0.31), Color("#343c3b"), false, &"painted_metal")
	# The long kept furniture has softened polish at the handles and an old clock on the wall.
	map.box("Margaret dressing-table polished top", Vector3(19.42, 3.958, -13.12), Vector3(1.24, 0.012, 0.43), Color("#80543c"), false, &"matte_wood")
	map.box("Margaret bedside water glass", Vector3(21.10, 4.20, -17.65), Vector3(0.12, 0.16, 0.12), Color("#9eaaa0"), false, &"painted_metal")
	map.box("Margaret small alarm clock case", Vector3(21.10, 4.22, -17.42), Vector3(0.22, 0.20, 0.12), Color("#765b42"), false, &"matte_wood")
	map.box("Margaret alarm clock face", Vector3(21.10, 4.22, -17.35), Vector3(0.16, 0.14, 0.025), Color("#ddd0ac"), false, &"painted_metal")
	map.box("Margaret dressing-table hand mirror", Vector3(19.55, 4.0, -13.19), Vector3(0.35, 0.093, 0.18),
		Color("#8c9795"), false, &"painted_metal")
	Domestic.lamp(map, "Margaret dressing lamp", Vector3(19.04, 3.95, -13.23), Color("#e1c79d"), 0.37)
