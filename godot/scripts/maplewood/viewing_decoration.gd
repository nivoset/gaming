extends RefCounted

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
	map.box("Showroom settee base", Vector3(-6.45, 0.28, 10.15), Vector3(3.0, 0.42, 0.9), timber)
	map.box("Showroom settee cushion", Vector3(-6.45, 0.55, 10.15), Vector3(2.85, 0.18, 0.82), fabric, false)
	map.box("Showroom settee back", Vector3(-6.45, 0.82, 9.78), Vector3(2.9, 0.72, 0.18), fabric)
	map.box("Listing folio table", Vector3(-3.95, 0.42, 9.8), Vector3(1.25, 0.12, 0.8), wood_light)
	map.box("Listing folio", Vector3(-3.95, 0.51, 9.8), Vector3(0.66, 0.04, 0.48), paper, false)
	map.box("Viewing brochure", Vector3(-3.45, 0.52, 9.8), Vector3(0.22, 0.03, 0.32), green, false)
	map.box("Showroom flower stand", Vector3(-7.65, 0.48, 12.05), Vector3(0.52, 0.12, 0.52), timber)
	map.box("Flower vase", Vector3(-7.65, 0.75, 12.05), Vector3(0.25, 0.42, 0.25), Color(0.76, 0.70, 0.56), false)
	map.box("Flower arrangement", Vector3(-7.65, 1.04, 12.05), Vector3(0.55, 0.28, 0.55), green, false)
	map.box("Showroom side chair", Vector3(-3.2, 0.30, 11.0), Vector3(0.72, 0.38, 0.72), timber)
	map.box("Showroom chair seat", Vector3(-3.2, 0.54, 11.0), Vector3(0.66, 0.12, 0.66), fabric, false)
	if map.after_dark:
		# Folio is shut at closing; this small cover is visual only.
		map.box("Closed listing folio cover", Vector3(-3.95, 0.55, 9.8), Vector3(0.68, 0.05, 0.5), red, false)
	else:
		map.box("Folio open page", Vector3(-4.12, 0.54, 9.8), Vector3(0.30, 0.035, 0.46), paper, false)

	# Upstairs west room is a private working office, clearly distinct from the
	# staged public showroom below. Keep the office door swing clear at z=11.1.
	map.box("Office desk", Vector3(-6.2, 3.68, 13.1), Vector3(2.2, 0.14, 0.95), timber)
	map.box("Office desk legs", Vector3(-6.2, 3.43, 13.1), Vector3(1.9, 0.48, 0.72), timber)
	map.box("Office paperwork", Vector3(-6.35, 3.77, 13.05), Vector3(0.62, 0.035, 0.48), paper, false)
	map.box("Office ledger", Vector3(-5.65, 3.78, 13.0), Vector3(0.38, 0.06, 0.5), red, false)
	map.box("Office chair", Vector3(-6.2, 3.48, 14.05), Vector3(0.72, 0.48, 0.72), timber)
	map.box("Office chair back", Vector3(-6.2, 3.95, 14.35), Vector3(0.68, 0.72, 0.16), fabric)
	map.box("Office filing cabinet", Vector3(-8.0, 3.72, 16.2), Vector3(0.72, 1.04, 0.62), wood_light)
	map.box("Cabinet top papers", Vector3(-8.0, 4.28, 16.2), Vector3(0.42, 0.04, 0.38), paper, false)

	# The east domestic room has personal laundry and a small bed, making it read
	# as the household's private rear kitchen / living end rather than showroom.
	map.box("Rear kitchen worktable", Vector3(4.45, 0.42, 19.45), Vector3(1.65, 0.12, 0.72), wood_light)
	map.box("Kitchen table legs", Vector3(4.45, 0.22, 19.45), Vector3(1.35, 0.38, 0.52), timber)
	map.box("Kitchen crock", Vector3(4.55, 0.69, 19.45), Vector3(0.26, 0.38, 0.26), Color(0.72, 0.69, 0.58), false)
	map.box("Folded household cloth", Vector3(4.1, 0.51, 19.45), Vector3(0.42, 0.08, 0.34), Color(0.68, 0.70, 0.62), false)
	map.box("Domestic bed frame", Vector3(4.35, 3.46, 15.7), Vector3(1.35, 0.34, 2.15), timber)
	map.box("Domestic mattress", Vector3(4.35, 3.68, 15.7), Vector3(1.27, 0.16, 2.05), fabric, false)
	map.box("Bedroom quilt", Vector3(4.35, 3.78, 15.9), Vector3(1.22, 0.08, 1.38), Color(0.42, 0.48, 0.38), false)
	map.box("Bedroom pillow", Vector3(4.35, 3.79, 14.95), Vector3(0.68, 0.12, 0.38), paper, false)
	map.box("Bedside stool", Vector3(3.55, 3.48, 15.05), Vector3(0.5, 0.42, 0.5), wood_light)
	map.box("Bedside keepsake", Vector3(3.55, 3.74, 15.05), Vector3(0.22, 0.22, 0.22), brass, false)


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
