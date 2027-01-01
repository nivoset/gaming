extends RefCounted

const Garden := preload("res://scripts/college/vegetation.gd")
const Bennett := preload("res://scripts/maplewood/bennett_layout.gd")
const Domestic := preload("res://scripts/maplewood/domestic_fixtures.gd")
const WhitmoreRear := preload("res://scripts/maplewood/whitmore_rear.gd")
const CREAM := Color("#eadcb8")
const SAGE := Color("#415d55")
const OXBLOOD := Color("#794237")
const BRICK := Color("#915543")

var map: Node3D


func build(venue: Node3D) -> void:
	map = venue
	_bennett()
	_whitmore()
	_viewing()
	# The other five mailboxes and their raised or lowered red flags are
	# part of the original street mesh. Fit the doors to their street side.
	_curb_mailbox("01", -17.8, -7.744, SAGE)
	_curb_mailbox("04", -17.8, 7.744, OXBLOOD)
	_curb_mailbox("06", 24.2, 7.48, Color("#753729"))
	_curb_mailbox("07", -46.8, -7.48, Color("#983b39"))
	_curb_mailbox("08", 45.2, 7.48, Color("#c97836"))
	# The first bungalow is recently painted. The one across the road has
	# salvaged downpipes and a television aerial on its older chimney.
	_television_aerial(Vector3(-25.7, 5.38, 20.5))
	_television_aerial(Vector3(16.3, 7.96, 20.5))
	_television_aerial(Vector3(-1.5, 8.1, -12.6))
	for x in [-28.28, -13.72]:
		_drain(x, 14.87, 3.55, -1, Color("#827568"))
	_garden_box(Vector3(-24.3, 0.77, -14.45), 2.45, SAGE, 103)
	_garden_box(Vector3(37.5, 0.76, 14.45), 2.6, CREAM, 808)
	Garden.tree(map, "Maple outside the estate sale", Vector3(-10.95, -0.04, 9.35), Garden.Species.MAPLE, 6.7, 1.93, 42)
	Garden.tree(map, "Locust by the market", Vector3(-33.05, -0.04, -9.9), Garden.Species.LOCUST, 6.35, 2.8, 57)
	Garden.tree(map, "Newly planted spruce", Vector3(46.9, -0.04, 10.95), Garden.Species.SPRUCE, 3.45, 1.14, 85)


func _bennett() -> void:
	# A postwar extension, with a mismatched replacement garage fascia.
	_facade(-8.3, 5.3, -7.05, 1, -2.0, 1.4, Color("#d1c29f"), Color("#706656"))
	_drain(-8.05, -7.05, 6.28, 1, Color("#76776a"))
	_drain(10.27, Bennett.GARAGE_FRONT + 0.15, 3.17, 1, Color("#a3a598"))
	for x in [-5.1, 2.5]:
		_window(Vector3(x, 1.65, -7.05), 1.5, 1.28, 1, Color("#b47a40"), true)
	for x in [-4.9, 2.1]:
		_window(Vector3(x, 4.7, -7.05), 1.4, 1.2, 1, Color("#d4af76"), false)
	map.box("Later garage fascia", Vector3(7.9, 2.99, Bennett.GARAGE_FRONT + 0.22), Vector3(5.55, 0.21, 0.2), SAGE, false)
	Domestic.entry_trim(map, "Garage door trim", Vector3(7.8, 0, Bennett.GARAGE_FRONT + 0.185), Vector3.BACK, Vector2(3.9, 2.32), CREAM)
	map.box("Painted porch frieze", Vector3(-2, 2.53, -6.04), Vector3(4.66, 0.19, 0.13), CREAM, false)
	for x in [-4.15, 0.15]:
		map.box("Boxed porch footing", Vector3(x, 0.33, Bennett.PORCH_POST), Vector3(0.28, 0.6, 0.28), BRICK, false)
		map.box("Stone post cap", Vector3(x, 0.66, Bennett.PORCH_POST), Vector3(0.32, 0.08, 0.32), CREAM, false)
		map.box("Canopy bracket", Vector3(x, 2.52, -6.47), Vector3(0.13, 0.17, 0.88), CREAM, false)
	_mailbox("Bennett", -0.82, 1.23, -7.05, 1.0, SAGE, "02", true)
	_garden_box(Vector3(2.5, 0.83, -6.85), 1.84, SAGE, 234)
	# Hopscotch squares on the pavement by the family window.
	for i in range(6):
		var half := 0.41 if i == 2 or i == 4 else 0.205
		var at := Vector3(0.92 + i * 0.415, 0.054, -5.93)
		var chalk := Color("#d5d8c9") if i % 2 == 0 else Color("#c59383")
		for side in [-1, 1]:
			map.box("Chalk edge", at + Vector3(0, 0, half * side), Vector3(0.41, 0.003, 0.022), chalk, false)
			map.box("Chalk edge", at + Vector3(0.205 * side, 0, 0), Vector3(0.021, 0.003, half * 2), chalk, false)
		if half > 0.3:
			map.box("Chalk centre", at, Vector3(0.41, 0.003, 0.023), chalk, false)


func _whitmore() -> void:
	# Pre-war porch with fretwork, restored shutters and tended planting.
	_facade(18.0, 27.0, -10.89, 1, 21.55, 1.1, CREAM, BRICK)
	_facade(18.0, 27.0, -20.11, -1, 24.0, 1.1, CREAM, BRICK)
	_drain(18.26, -20.11, 6.35, -1, CREAM)
	_garden_box(Vector3(24.0, 3.96, -20.32), 1.67, SAGE, 310)
	WhitmoreRear.build(map)
	_drain(26.82, -10.89, 6.4, 1, CREAM)
	_window(Vector3(19.55, 1.65, -10.89), 1.5, 1.3, 1, CREAM, true)
	_window(Vector3(20.8, 4.85, -10.89), 1.2, 1.35, 1, CREAM, true)
	_window(Vector3(24.2, 1.65, -10.89), 2.2, 1.35, 1, CREAM, false)
	# The old solid parapet is capped in painted wood.
	map.box("Whitmore balcony cap", Vector3(24.8, 4.135, -8.62), Vector3(4.33, 0.085, 0.29), CREAM, false)
	map.box("Veranda apron", Vector3(23.77, 2.87, -8.84), Vector3(6.14, 0.22, 0.2), CREAM, false)
	map.box("Porch roof over entrance", Vector3(21.65, 3.08, -9.8), Vector3(2.08, 0.24, 2.4), OXBLOOD, false)
	for i in 11:
		map.box("Recessed balcony panel", Vector3(22.99 + i * 0.36, 3.64, -8.53), Vector3(0.28, 0.61, 0.032), Color("#be9f76"), false)
	for x in [20.8, 23.8, 26.75]:
		for y in [0.24, 2.52]:
			map.box("Turned veranda collar", Vector3(x, y, -8.9), Vector3(0.24, 0.1, 0.24), CREAM, false)
		for side in [-1, 1]:
			if (x == 20.8 and side < 0) or (x == 26.75 and side > 0):
				continue
			var brace: StaticBody3D = map.box("Veranda brace", Vector3(x + side * 0.32, 2.48, -8.9),
				Vector3(0.10, 0.83, 0.12), CREAM)
			brace.rotation.z = -side * 0.8
	_garden_box(Vector3(19.55, 0.83, -10.68), 1.9, OXBLOOD, 31)
	_garden_box(Vector3(24.8, 3.93, -8.28), 2.1, OXBLOOD, 33)
	for x in [18.96, 25.48]:
		Garden.planting(map, "Margaret's front border", Vector3(x, -0.012, -8.36), Vector2(2.58, 1.50), int(x * 10), true)
	_mailbox("Whitmore", 26.05, 1.23, -10.89, 1.0, Color("#665247"), "03", false)
	Garden.tree(map, "Mature front yard maple", Vector3(29.55, -0.04, -9.18), Garden.Species.MAPLE, 7.3, 3.27, 12)


func _viewing() -> void:
	_facade(-8.6, 5.7, 7.64, -1, 2, 1.1, Color("#f1e7cf"), Color("#957052"))
	_drain(5.51, 7.64, 6.25, -1, Color("#836f5c"))
	for x in [-5.55, 0.63, 3.95]:
		_window(Vector3(x, 4.87, 7.64), 1.5, 1.4, -1, Color("#977c5c"), false)
	# A striped retractable canopy over the late picture-window conversion.
	map.box("Canopy roller", Vector3(-4.2, 2.86, 7.55), Vector3(6.44, 0.14, 0.14), SAGE, false)
	for i in 19:
		var width := 0.335
		var x := -4.2 + (i - 9) * width
		var fabric := SAGE if i % 2 == 0 else CREAM
		var awning := MeshInstance3D.new()
		var sheet := BoxMesh.new()
		sheet.size = Vector3(width + 0.001, 0.035, 1.27)
		awning.mesh = sheet
		awning.name = "Canvas stripe"
		awning.position = Vector3(x, 2.67, 6.95)
		awning.rotation.x = -0.29
		awning.material_override = map.finish_material(&"fabric", fabric)
		map.add_child(awning)
		map.box("Canvas valance", Vector3(x, 2.405, 6.35), Vector3(width, 0.18, 0.035), fabric, false)
	map.box("Picture window sill", Vector3(-4.2, 0.51, 7.54), Vector3(6.2, 0.09, 0.25), CREAM, false)
	_mailbox("Viewing house", 4.72, 1.23, 7.64, -1.0, Color("#665c4c"), "05", false)
	Garden.planting(map, "Uncut sale frontage", Vector3(4.32, -0.02, 7.33), Vector2(1.78, 0.57), 36)


func _mailbox(owner: String, x: float, y: float, wall_z: float, outward: float, paint: Color, number: String, paper: bool) -> void:
	# Keep the fitting flush to its wall. Depths below are measured from the metal face.
	var face := Vector3(x, y, wall_z + outward * 0.19)
	var away := Vector3.BACK * outward
	var brass := Color("#b49a67")
	var enamel := &"painted_metal"
	map.box(owner + " mailbox mounting plate", face - away * 0.172, Vector3(0.64, 0.49, 0.035),
		paint.darkened(0.27), false, enamel)
	map.box(owner + " mailbox body", face - away * 0.085, Vector3(0.56, 0.38, 0.17), paint, false, enamel)
	map.box(owner + " mailbox letter opening", face + Vector3.UP * 0.105 + away * 0.006,
		Vector3(0.37, 0.047, 0.012), Color("#23221e"), false, enamel)
	map.box(owner + " mailbox rain lip", face + Vector3.UP * 0.144 + away * 0.018,
		Vector3(0.45, 0.036, 0.054), OXBLOOD if paper else paint.lightened(0.17), false, enamel)
	map.box(owner + " mailbox lower door", face + Vector3.DOWN * 0.065 + away * 0.012,
		Vector3(0.45, 0.19, 0.018), paint.darkened(0.14), false, enamel)
	map.box(owner + " mailbox pull", face + Vector3(0.15 * outward, -0.064, 0) + away * 0.029,
		Vector3(0.046, 0.057, 0.026), brass, false, enamel)
	for dx in [-0.25, 0.25]:
		for dy in [-0.155, 0.155]:
			map.box(owner + " mailbox fixing screw", face + Vector3(dx, dy, 0) + away * 0.004,
				Vector3(0.019, 0.019, 0.012), brass, false, enamel)
	var facing := 0.0 if outward > 0.0 else PI
	map.sign_text(number, face + Vector3.DOWN * 0.064 + away * 0.024, facing, 0.0025, false, &"cream")
	if paper and not map.after_dark:
		var news := face + Vector3.UP * 0.215 + away * 0.018
		map.box("Folded morning Gazette", news, Vector3(0.31, 0.23, 0.025), CREAM, false)
		map.sign_text("GAZETTE", news + Vector3.UP * 0.058 + away * 0.015, facing, 0.00115, false, &"dark")
		for offset in [0.017, -0.002, -0.021]:
			map.box("Gazette fold", news + Vector3.UP * offset + away * 0.014, Vector3(0.25, 0.006, 0.004),
				Color("#95866b"), false)


func _curb_mailbox(number: String, x: float, z: float, paint: Color) -> void:
	var away := Vector3.FORWARD * signf(z)
	var body := Vector3(x, 1.15, z)
	var face := body + away * 0.32
	var enamel := &"painted_metal"
	var roof := CylinderMesh.new()
	roof.radial_segments = 20
	roof.rings = 1
	roof.top_radius = 0.195
	roof.bottom_radius = 0.195
	roof.height = 0.664
	var hood := MeshInstance3D.new()
	hood.name = "Rolled mailbox roof " + number
	hood.mesh = roof
	hood.position = body + Vector3.UP * 0.147
	hood.rotation.x = PI / 2.0
	hood.scale.z = 0.65
	hood.material_override = map.finish_material(enamel, paint)
	map.add_child(hood)
	map.box("Mailbox door rim", face + away * 0.016, Vector3(0.36, 0.29, 0.017), paint.darkened(0.5), false, enamel)
	map.box("Mailbox door", face + away * 0.026, Vector3(0.331, 0.26, 0.012), paint, false, enamel)
	map.box("Mailbox clasp", face + away * 0.04 + Vector3.UP * 0.145,
		Vector3(0.08, 0.063, 0.047), Color("#cfad72"), false, enamel)
	map.sign_text(number, face + away * 0.035, 0.0 if z < 0.0 else PI, 0.0032, false, &"cream")
	for dx in [-0.12, 0.12]:
		map.box("Mailbox hinge", face + away * 0.037 + Vector3(dx, -0.129, 0),
			Vector3(0.058, 0.036, 0.023), Color("#897964"), false, enamel)
	map.box("Mailbox saddle", body + Vector3.DOWN * 0.18, Vector3(0.33, 0.066, 0.55), CREAM, false, &"matte_wood")
	map.box("Mailbox post shoe", Vector3(x, 0.095, z), Vector3(0.225, 0.19, 0.225), SAGE, false, enamel)


func _facade(left: float, right: float, z: float, side: float, door: float, width: float, trim: Color, base: Color) -> void:
	Domestic.entry_trim(map, "Front door casing", Vector3(door, 0, z + side * 0.03), Vector3.BACK * side, Vector2(width, 2.1), trim)
	for x in [left, right]:
		var edge: float = door + signf(x - door) * (width * 0.5 + 0.075)
		var center := Vector3((x + edge) / 2.0, 0.18, z + side * 0.027)
		var span := absf(x - edge)
		map.box("Masonry foundation", center, Vector3(span, 0.36, 0.065), base, false)
		map.box("Drip moulding", center + Vector3.UP * 0.20, Vector3(span, 0.06, 0.115), trim, false)
		map.box("Painted corner board", Vector3(x, 3.31, z + side * 0.036), Vector3(0.18, 5.87, 0.086), trim, false)
	map.box("Floor band trim", Vector3((left + right) / 2.0, 3.11, z + side * 0.025), Vector3(right - left, 0.16, 0.09), trim, false)


func _window(at: Vector3, width: float, height: float, side: float, curtain: Color, shutters: bool) -> void:
	var outside := Vector3.BACK * side
	map.box("Projecting sill", at + outside * 0.064 - Vector3.UP * (height / 2.0 + 0.04), Vector3(width + 0.25, 0.095, 0.20), CREAM, false)
	map.box("Window head", at + outside * 0.034 + Vector3.UP * (height / 2.0 + 0.04), Vector3(width + 0.20, 0.10, 0.10), CREAM, false)
	for hand: float in [-1, 1]:
		var jamb := at + Vector3.RIGHT * hand * (width / 2.0 + 0.036)
		map.box("Window casing", jamb + outside * 0.04, Vector3(0.087, height, 0.094), CREAM, false)
		if shutters:
			var panel := jamb + outside * 0.05 + Vector3.RIGHT * hand * 0.23
			map.box("Painted shutter", panel, Vector3(0.35, height, 0.055), SAGE, false)
			for louver in range(9):
				map.box("Shutter louver", panel + outside * 0.034 + Vector3.UP * (louver - 4) * 0.119,
					Vector3(0.28, 0.062, 0.025), SAGE.lightened(0.12), false)
		# Open centre retains the clear sightline through the glass.
		var folds := 5 if map.after_dark else 3
		# A single opaque strip backs each pleated panel for sight rays.
		var pleat_center := at + Vector3.RIGHT * hand * (width * 0.49 - (folds - 1) * 0.033)
		map.box("Curtain lining", pleat_center - outside * 0.323, Vector3(folds * 0.066, height, 0.02), curtain)
		for i in folds:
			var fold := at + Vector3.RIGHT * hand * (width * 0.49 - i * 0.066)
			fold -= outside * (0.34 + 0.032 * (i % 2))
			map.box("Gathered drapery", fold, Vector3(0.082, height + 0.12, 0.06), curtain.darkened(0.08 * (i % 2)), false, &"fabric")
	map.box("Curtain rod", at - outside * 0.355 + Vector3.UP * (height * 0.5 + 0.08), Vector3(width + 0.28, 0.036, 0.05), SAGE, false)


func _garden_box(at: Vector3, width: float, timber: Color, seed_value: int) -> void:
	var back := Vector3.FORWARD if at.z < 0 else Vector3.BACK
	for side: float in [-1, 1]:
		var support := at + Vector3.RIGHT * side * width * 0.36 + back * 0.12
		map.box("Planter bracket", support - Vector3.UP * 0.14, Vector3(0.06, 0.055, 0.47), SAGE, false)
	map.box("Painted flower box", at, Vector3(width, 0.23, 0.36), timber)
	map.box("Planter rim", at + Vector3.UP * 0.105, Vector3(width + 0.06, 0.06, 0.41), timber.lightened(0.14), false)
	map.box("Potting soil", at + Vector3.UP * 0.14, Vector3(width - 0.09, 0.025, 0.31), Color("#46372c"), false)
	Garden.planting(map, "Window box annuals", at + Vector3.UP * 0.15, Vector2(width - 0.1, 0.32), seed_value, true)


func _drain(x: float, z: float, height: float, side: float, pipe: Color) -> void:
	var at := Vector3(x, height / 2.0, z + 0.12 * side)
	map.box("Downpipe", at, Vector3(0.10, height, 0.095), pipe, false)
	for y in [0.53, height * 0.75, height - 0.15]:
		map.box("Pipe strap", Vector3(x, y, at.z), Vector3(0.14, 0.064, 0.24), pipe.darkened(0.21), false)
	map.box("Downspout shoe", Vector3(x, 0.15, at.z + side * 0.14), Vector3(0.105, 0.094, 0.37), pipe, false)


func _television_aerial(at: Vector3) -> void:
	var alloy := Color("#54544d")
	map.box("Aerial mast", at + Vector3.UP * 0.94, Vector3(0.044, 2.1, 0.044), alloy, false)
	map.box("Aerial boom", at + Vector3.UP * 1.91, Vector3(2.32, 0.04, 0.04), alloy, false)
	for i in range(6):
		map.box("VHF element", at + Vector3(-1.05 + 0.42 * i, 1.91, 0), Vector3(0.032, 0.032, 1.95 - i * 0.20), alloy, false)
