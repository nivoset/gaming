extends RefCounted

# Warm, tightly ranged practicals let Whitmore read as occupied at dusk while
# keeping the street and balcony silhouette distinct.
static func build(map) -> void:
	var bronze := Color("#725335")
	var brass := Color("#b18a4d")
	var glass := Color("#f4d99b")
	var warm := Color("#ffd39a")

	# Porch downlight marks the front step and entry without washing the facade.
	map.box("Whitmore porch downlight canopy", Vector3(22.3, 2.92, -9.9), Vector3(0.42, 0.1, 0.28), bronze, false)
	map.box("Whitmore porch downlight lens", Vector3(22.3, 2.86, -9.9), Vector3(0.19, 0.025, 0.12), glass, false)
	if map.after_dark:
		map.practical("Whitmore porch light", Vector3(22.3, 2.72, -9.9), warm, 0.72, 3.6)

	# A shallow sitting-room ceiling lamp gives the front window a warm dusk glow.
	map.box("Whitmore sitting room lamp", Vector3(24.5, 2.82, -13.2), Vector3(0.34, 0.08, 0.34), brass, false)
	if map.after_dark:
		map.practical("Whitmore sitting room light", Vector3(24.5, 2.64, -13.2), Color("#ffe0ae"), 0.76, 3.5)

	# Landing lamp follows the east stair without spilling through the upper shell.
	map.box("Whitmore stair landing sconce", Vector3(26.82, 2.72, -15.0), Vector3(0.14, 0.34, 0.24), brass, false)
	map.practical("Whitmore stair landing light", Vector3(26.50, 2.55, -15.0), warm, 0.72, 3.0)

	# Kitchen light sits back from the rear threshold and catches the lane-facing window.
	map.box("Whitmore kitchen ceiling lamp", Vector3(23.0, 2.82, -18.5), Vector3(0.32, 0.08, 0.32), brass, false)
	if map.after_dark:
		map.practical("Whitmore kitchen light", Vector3(23.0, 2.63, -18.5), Color("#ffcf83"), 0.62, 3.4)

	# A compact period porch lantern on the rear kitchen approach helps read the
	# exit after dark without throwing a broad wash into the lane.
	map.box("Whitmore rear lantern backplate", Vector3(24.88, 2.13, -20.16), Vector3(0.16, 0.38, 0.07), bronze, false, &"painted_metal")
	map.box("Whitmore rear lantern crown", Vector3(24.88, 2.34, -20.23), Vector3(0.25, 0.07, 0.17), bronze, false, &"painted_metal")
	map.box("Whitmore rear lantern base", Vector3(24.88, 1.91, -20.23), Vector3(0.22, 0.06, 0.15), bronze, false, &"painted_metal")
	map.box("Whitmore rear lantern glass", Vector3(24.88, 2.12, -20.23), Vector3(0.12, 0.28, 0.09), glass, false, &"painted_metal")
	if map.after_dark:
		map.practical("Whitmore rear kitchen porch light", Vector3(24.88, 2.11, -20.38), warm, 0.52, 2.8)

	# Bedroom glow behind the street window leaves Margaret's balcony in silhouette.
	map.box("Whitmore bedroom window lamp", Vector3(20.8, 6.15, -13.0), Vector3(0.3, 0.08, 0.3), brass, false)
	if map.after_dark:
		map.practical("Whitmore bedroom window light", Vector3(20.8, 5.95, -13.0), Color("#ffe0ae"), 0.48, 2.8)
