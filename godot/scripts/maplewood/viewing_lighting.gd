extends RefCounted

## Warm practicals for the public rooms and the home's evening routes.
static func build(map) -> void:
	var brass := Color("#76552d")
	var glass := Color("#e4bd72")
	var warm := Color("#ffd39a")
	# Small wall lanterns flank the north entrance. Their short pools mark the
	# porch and door without lighting the whole street frontage.
	for x in [0.85, 3.15]:
		map.box("Viewing porch lantern", Vector3(x, 2.16, 7.55), Vector3(0.20, 0.34, 0.14), brass, false)
		map.box("Viewing porch lantern glass", Vector3(x, 2.16, 7.46), Vector3(0.09, 0.20, 0.045), glass, false)
		if map.after_dark:
			map.practical("Viewing porch light", Vector3(x, 2.05, 7.1), warm, 0.62, 4.0)

	# A shaded showroom pendant sits over the folio and seating area. It is kept
	# low enough in reach to leave the screened stair and rear rooms distinct.
	map.box("Showroom pendant shade", Vector3(-5.1, 2.78, 10.3), Vector3(0.52, 0.12, 0.40), brass, false)
	if map.after_dark:
		map.practical("Showroom pendant", Vector3(-5.1, 2.55, 10.3), Color("#ffe0ae"), 0.82, 4.8)

	# A modest landing lamp picks out the first stair flight and upper landing.
	map.box("Stair landing sconce", Vector3(2.15, 4.55, 13.0), Vector3(0.14, 0.34, 0.24), brass, false)
	if map.after_dark:
		map.practical("Stair landing light", Vector3(1.95, 4.4, 13.0), warm, 0.58, 3.8)

	# Private office task light is deliberately localized around the desk.
	map.box("Office desk lamp shade", Vector3(-6.2, 4.30, 13.1), Vector3(0.32, 0.12, 0.28), brass, false)
	if map.after_dark:
		map.practical("Private office desk lamp", Vector3(-6.2, 4.50, 13.1), Color("#ffcf83"), 0.55, 3.2)

	# A rear door lantern helps find the kitchen exit and the start of its path.
	map.box("Rear kitchen lantern", Vector3(1.25, 2.18, 21.63), Vector3(0.20, 0.34, 0.14), brass, false)
	map.box("Rear kitchen lantern glass", Vector3(1.25, 2.18, 21.71), Vector3(0.09, 0.20, 0.045), glass, false)
	if map.after_dark:
		map.practical("Rear kitchen door light", Vector3(1.25, 2.05, 21.72), warm, 0.7, 4.0)
