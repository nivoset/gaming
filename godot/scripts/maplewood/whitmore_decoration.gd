extends RefCounted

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

	# Front porch: a small, worn mat beside the entry, clear of the approach.
	map.box("Whitmore worn porch mat", Vector3(21.55, 0.025, -9.55), Vector3(0.85, 0.04, 0.55), Color("#78634b"), false)

	# Breakfast furniture stays in the west room. Clear the setting after dark.
	map.box("Whitmore breakfast table", Vector3(19.45, 0.88, -14.0), Vector3(1.35, 0.12, 0.85), wood)
	map.box("Whitmore breakfast table pedestal", Vector3(19.45, 0.48, -14.0), Vector3(0.18, 0.68, 0.18), dark_wood)
	map.box("Whitmore breakfast chair", Vector3(19.45, 0.52, -13.16), Vector3(0.42, 0.9, 0.42), fabric)
	if not map.after_dark:
		map.box("Whitmore breakfast cloth", Vector3(19.45, 0.96, -14.0), Vector3(0.95, 0.025, 0.6), cream, false)
		map.box("Whitmore breakfast teapot", Vector3(19.3, 1.08, -13.97), Vector3(0.22, 0.18, 0.2), Color("#eee6d4"), false)
		map.box("Whitmore breakfast cups", Vector3(19.68, 1.05, -13.97), Vector3(0.3, 0.1, 0.16), brass, false)

	# Reading corner: armchair faces the front window; side table and book are
	# set back from the interior doorway and circulation line.
	map.box("Whitmore reading chair seat", Vector3(23.15, 0.62, -13.55), Vector3(0.95, 0.38, 0.85), green)
	map.box("Whitmore reading chair back", Vector3(23.15, 1.15, -13.92), Vector3(0.95, 0.9, 0.2), green)
	map.box("Whitmore reading chair arms", Vector3(23.15, 0.88, -13.55), Vector3(1.08, 0.28, 0.78), fabric, false)
	map.box("Whitmore reading side table", Vector3(23.60, 0.72, -14.25), Vector3(0.55, 0.12, 0.5), dark_wood)
	map.box("Whitmore open reading book", Vector3(23.60, 0.81, -14.25), Vector3(0.36, 0.035, 0.25), paper, false)
	map.box("Whitmore side table spectacles", Vector3(23.47, 0.85, -14.18), Vector3(0.17, 0.025, 0.08), brass, false)

	# Rear kitchen breakfast remnants stay away from the east kitchen door swing.
	map.box("Whitmore kitchen work table", Vector3(23.2, 0.82, -18.1), Vector3(1.45, 0.12, 0.72), wood)
	map.box("Whitmore kitchen table legs", Vector3(23.2, 0.47, -18.1), Vector3(1.2, 0.7, 0.5), dark_wood, false)
	map.box("Whitmore kitchen bread board", Vector3(22.95, 0.91, -18.08), Vector3(0.48, 0.035, 0.28), cream, false)
	map.box("Whitmore kitchen fruit bowl", Vector3(23.55, 1.0, -18.08), Vector3(0.3, 0.16, 0.3), Color("#a25f3e"), false)

	# Margaret's bedroom, west of the balcony door and clear of the stair opening.
	map.box("Margaret bed base", Vector3(19.75, 3.58, -16.6), Vector3(2.1, 0.55, 2.8), dark_wood)
	map.box("Margaret mattress", Vector3(19.75, 3.9, -16.6), Vector3(1.95, 0.2, 2.65), cream, false)
	map.box("Margaret quilt", Vector3(19.75, 4.04, -15.95), Vector3(1.92, 0.12, 1.35), Color("#78805d"), false)
	map.box("Margaret pillows", Vector3(19.75, 4.05, -17.65), Vector3(1.45, 0.16, 0.48), paper, false)
	map.box("Margaret bedside table", Vector3(21.1, 3.72, -17.65), Vector3(0.55, 0.65, 0.5), wood)
	map.box("Margaret bedside book", Vector3(21.1, 4.08, -17.65), Vector3(0.28, 0.045, 0.2), paper, false)
	map.box("Margaret dressing chair", Vector3(20.95, 3.55, -13.6), Vector3(0.55, 0.8, 0.55), fabric)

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
