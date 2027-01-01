extends RefCounted

const GARDEN := preload("res://scripts/college/vegetation.gd")

const TRIM := Color("#d9c5a0")
const SAGE := Color("#657360")
const WOOD := Color("#79533d")
const BRASS := Color("#a98650")


static func build(map) -> void:
	# Rear elevation is seen from the garden lane; details sit just outside the
	# wall face so the window glass, door swing and interior remain unobstructed.
	_rear_window(map, Vector3(21.2, 1.65, -20.14), 1.3, 1.2, true)
	_rear_window(map, Vector3(24.0, 4.85, -20.14), 1.5, 1.3, false)
	_door_canopy(map)
	map.box("Whitmore rear threshold sill", Vector3(24.0, 0.075, -20.21), Vector3(1.18, 0.12, 0.34),
		Color("#8c7860"), false, &"concrete")
	map.box("Whitmore rear door number plaque", Vector3(24.0, 2.31, -20.19), Vector3(0.40, 0.23, 0.035),
		SAGE, false, &"painted_metal")
	map.sign_text("03", Vector3(24.0, 2.31, -20.215), PI, 0.0023, false, &"cream")

	# Four broad, low pavers make the route to the service entrance readable.
	# They stay on the existing path centerline and end before the lane buffer.
	for z in [-20.72, -21.62, -22.52, -23.35]:
		map.box("Whitmore kitchen approach paver", Vector3(24.0, 0.045, z), Vector3(1.20, 0.07, 0.53),
			Color("#918674"), false, &"concrete")

	# Modest, kept planting at the back corners gives scale without narrowing
	# the kitchen approach or hiding the window and door from the garden.
	GARDEN.planting(map, "Whitmore rear kitchen herbs", Vector3(19.8, 0.02, -21.28), Vector2(1.35, 0.72), 303, true)
	GARDEN.planting(map, "Whitmore rear hydrangea border", Vector3(26.20, 0.02, -21.42), Vector2(1.10, 0.78), 307, true)
	_bed_rim(map, Vector3(19.8, 0.09, -21.28), Vector2(1.47, 0.84))
	_bed_rim(map, Vector3(26.20, 0.09, -21.42), Vector2(1.22, 0.90))
	_climbing_roses(map)


static func _climbing_roses(map) -> void:
	# Let the canes fan out above the first floor, clear of the kitchen pane.
	var trellis := Node3D.new()
	trellis.name = "Whitmore climbing roses"
	trellis.position = Vector3(19.36, 0.0, -20.27)
	map.add_child(trellis)
	for i in range(-2, 3):
		map._mesh_box("Trellis upright", Vector3(i * 0.29, 2.04, 0.0), Vector3(0.045, 4.08, 0.04),
			TRIM, trellis, &"matte_wood")
	for row in 11:
		map._mesh_box("Trellis slat", Vector3(0.0, 0.34 + 0.36 * row, -0.026), Vector3(1.36, 0.04, 0.036),
			TRIM, trellis, &"matte_wood")
	var rng := RandomNumberGenerator.new()
	rng.seed = 303
	var canes := GARDEN._surface()
	var leaves := GARDEN._surface()
	for stem in range(-2, 3):
		var point := Vector3(0.13 * stem, 0.04, -0.14)
		for step in range(1, 15 - absi(stem)):
			var height := step * 0.29
			var x := stem * minf(0.29, 0.12 + height * 0.11) + 0.1 * sin(step + stem)
			var tip := Vector3(x, height, rng.randf_range(-0.21, -0.105))
			GARDEN._limb(canes, point, tip, 0.017, 0.014, Color("#59613c"), 5)
			GARDEN._spray(leaves, tip, Vector3.FORWARD, 0.19, 15, 0.17, Color("#557046"), rng)
			if (stem + step) % 3 == 0:
				var bud := tip + Vector3.FORWARD * 0.15
				for petal in 7:
					var axis := Vector3.RIGHT.rotated(Vector3.FORWARD, TAU * petal / 7)
					GARDEN._leaf(leaves, bud + axis * 0.037, (axis + Vector3.FORWARD * 0.58).normalized(),
						0.098, 0.96, Color("#ed9982") if petal % 2 == 0 else Color("#ce645a"))
			point = tip
	GARDEN._install(trellis, "Rose canes", canes.commit(), false)
	GARDEN._install(trellis, "Leaves and blooms", leaves.commit(), true)


static func _door_canopy(map) -> void:
	var roof := Node3D.new()
	roof.name = "Whitmore kitchen storm hood"
	roof.position = Vector3(24.0, 2.67, -20.62)
	roof.rotation.x = -0.20
	map.add_child(roof)
	map._mesh_box("Copper canopy", Vector3.ZERO, Vector3(2.28, 0.10, 1.12), SAGE, roof, &"painted_metal")
	map._mesh_box("Painted fascia", Vector3(0, -0.075, -0.53), Vector3(2.26, 0.09, 0.065), TRIM, roof, &"matte_wood")
	for index in range(-3, 4):
		map._mesh_box("Raised seam", Vector3(index * 0.34, 0.06, 0), Vector3(0.023, 0.035, 1.12),
			SAGE.lightened(0.12), roof, &"painted_metal")
	for x in [23.34, 24.66]:
		var brace := Node3D.new()
		brace.name = "Whitmore kitchen bracket"
		brace.position = Vector3(x, 2.4, -20.49)
		brace.rotation.x = 0.46
		map.add_child(brace, true)
		map._mesh_box("Timber brace", Vector3.ZERO, Vector3(0.08, 0.08, 0.85), TRIM, brace, &"matte_wood")
		map.box("Bracket wall plate", Vector3(x, 2.34, -20.16), Vector3(0.12, 0.56, 0.10), TRIM, false, &"matte_wood")


static func _rear_window(map, at: Vector3, width: float, height: float, downstairs: bool) -> void:
	var sill_y := at.y - height * 0.5 - 0.04
	var head_y := at.y + height * 0.5 + 0.04
	map.box("Whitmore rear window sill", Vector3(at.x, sill_y, at.z - 0.035),
		Vector3(width + 0.28, 0.10, 0.23), TRIM, false, &"matte_wood")
	map.box("Whitmore rear window drip cap", Vector3(at.x, head_y, at.z - 0.025),
		Vector3(width + 0.22, 0.09, 0.14), TRIM, false, &"matte_wood")
	for side: float in [-1.0, 1.0]:
		map.box("Whitmore rear window casing", Vector3(at.x + side * (width * 0.5 + 0.035), at.y, at.z - 0.03),
			Vector3(0.085, height, 0.12), TRIM, false, &"matte_wood")
		if downstairs:
			var shutter := Vector3(at.x + side * (width * 0.5 + 0.23), at.y, at.z - 0.025)
			map.box("Whitmore kitchen window shutter", shutter, Vector3(0.31, height, 0.075), SAGE, false, &"matte_wood")
			for slat in range(7):
				map.box("Whitmore shutter louvre", shutter + Vector3(0.0, (slat - 3) * 0.145, -0.042),
					Vector3(0.26, 0.045, 0.025), SAGE.lightened(0.12), false, &"matte_wood")

	# Keep the center of the pane clear for a sightline into the garden.
	var curtain := Color("#c5b78f") if downstairs else Color("#aa8976")
	for side: float in [-1.0, 1.0]:
		var panel_x := at.x + side * width * 0.34
		map.box("Whitmore rear curtain panel", Vector3(panel_x, at.y, -19.95),
			Vector3(width * 0.30, height * 0.76, 0.025), curtain, false, &"fabric")
		for pleat in range(4):
			map.box("Whitmore rear curtain pleat", Vector3(panel_x + side * (pleat - 1.5) * 0.055, at.y, -19.925),
				Vector3(0.018, height * 0.76, 0.018), curtain.darkened(0.08), false, &"fabric")
	map.box("Whitmore rear curtain rod", Vector3(at.x, at.y + height * 0.42, -19.94),
		Vector3(width + 0.18, 0.035, 0.035), WOOD, false, &"matte_wood")
	for x_offset in [-width * 0.5 - 0.08, width * 0.5 + 0.08]:
		map.box("Whitmore rear curtain finial", Vector3(at.x + x_offset, at.y + height * 0.42, -19.94),
			Vector3(0.07, 0.07, 0.07), BRASS, false, &"painted_metal")


static func _bed_rim(map, center: Vector3, size: Vector2) -> void:
	var rail := 0.07
	for side: float in [-1.0, 1.0]:
		map.box("Whitmore rear timber bed edge", center + Vector3(side * size.x * 0.5, 0.0, 0.0),
			Vector3(rail, 0.15, size.y + rail), WOOD, false, &"matte_wood")
		map.box("Whitmore rear timber bed edge", center + Vector3(0.0, 0.0, side * size.y * 0.5),
			Vector3(size.x, 0.15, rail), WOOD, false, &"matte_wood")
