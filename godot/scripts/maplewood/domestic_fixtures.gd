extends RefCounted

const PORCELAIN := Color("#e4dfca")
const CHROME := Color("#aeada3")
const WARM := Color("#ffd9a6")


# Three cabinets with a cooker and sink on the working face of the run.
static func kitchen(map, title: String, floor: Vector3, cabinets: Color, top: Color, facing: float, width_scale := 1.0) -> void:
	var run := Node3D.new()
	run.name = title
	run.position = floor
	run.rotation.y = facing
	run.scale.x = width_scale
	map.add_child(run)
	# A single collider gives the full worktop a continuous solid edge.
	map.box(title + " counter body", floor + Vector3.UP * 0.42, Vector3(2.94 * width_scale, 0.84, 0.66), cabinets, true, &"painted_metal")
	map._mesh_box("Laminate worktop", Vector3(0, 0.87, 0.012), Vector3(3.0, 0.07, 0.72), top, run, &"linoleum")
	map._mesh_box("Worktop chrome edge", Vector3(0, 0.88, 0.376), Vector3(3.0, 0.028, 0.016), CHROME, run, &"painted_metal")
	for x: float in [-0.98, 0.98]:
		for side: float in [-0.225, 0.225]:
			map._mesh_box("Cabinet door", Vector3(x + side, 0.43, 0.345), Vector3(0.43, 0.59, 0.032),
				cabinets.lightened(0.06), run, &"painted_metal")
			map._mesh_box("Chrome cabinet pull", Vector3(x + side * 0.55, 0.66, 0.377), Vector3(0.135, 0.027, 0.035),
				CHROME, run, &"painted_metal")
	map._mesh_box("Enamel oven front", Vector3(0, 0.39, 0.346), Vector3(0.83, 0.67, 0.042), PORCELAIN, run, &"painted_metal")
	map._mesh_box("Oven door window", Vector3(0, 0.43, 0.374), Vector3(0.61, 0.31, 0.025), Color("#343a38"), run, &"painted_metal")
	map._mesh_box("Oven handle", Vector3(0, 0.59, 0.401), Vector3(0.62, 0.038, 0.047), CHROME, run, &"painted_metal")
	for x: float in [-0.20, 0.20]:
		for z: float in [-0.14, 0.14]:
			_disc(run, "Electric range ring", Vector3(x, 0.914, z), 0.104, 0.014, Color("#46443c"))
	map._mesh_box("Sink inset", Vector3(0.98, 0.912, 0.015), Vector3(0.61, 0.028, 0.43), CHROME, run, &"painted_metal")
	map._mesh_box("Dark sink bowl", Vector3(0.98, 0.929, 0.015), Vector3(0.43, 0.012, 0.28), Color("#737c78"), run, &"painted_metal")
	map._mesh_box("Sink tap stem", Vector3(0.98, 1.0, -0.23), Vector3(0.052, 0.18, 0.052), CHROME, run, &"painted_metal")
	map._mesh_box("Sink tap spout", Vector3(0.98, 1.07, -0.156), Vector3(0.047, 0.045, 0.18), CHROME, run, &"painted_metal")
	map._mesh_box("Bread board", Vector3(-1.02, 0.927, 0.08), Vector3(0.45, 0.032, 0.28), Color("#ab8155"), run, &"oak")
	_disc(run, "Flour tin", Vector3(-1.27, 1.03, -0.20), 0.087, 0.18, PORCELAIN)


static func bathroom(map, title: String, tub: Vector3, basin: Vector3, toilet: Vector3,
		mirror_x: float, accent: Color) -> void:
	var inward := signf(basin.z - tub.z)
	map.box(title + " tile underfoot", tub + Vector3(0.0, 0.009, inward * 0.52), Vector3(2.20, 0.014, 1.75), accent, false, &"tile")
	# The dark well sits below the rim so the bath reads at standing height.
	map.box(title + " enamel bath", tub + Vector3.UP * 0.243, Vector3(1.56, 0.48, 0.69), PORCELAIN, true, &"painted_metal")
	map.box(title + " bath interior", tub + Vector3.UP * 0.487, Vector3(1.34, 0.011, 0.48), accent.lightened(0.2), false, &"painted_metal")
	map.box(title + " bath lip", tub + Vector3(0.0, 0.508, -inward * 0.303), Vector3(1.53, 0.046, 0.075), PORCELAIN, false, &"painted_metal")
	map.box(title + " bath spout", tub + Vector3(0.60, 0.577, -inward * 0.092), Vector3(0.052, 0.115, 0.16), CHROME, false, &"painted_metal")
	map.box(title + " basin pedestal", basin + Vector3.UP * 0.37, Vector3(0.25, 0.74, 0.30), PORCELAIN, true, &"painted_metal")
	map.box(title + " basin lip", basin + Vector3.UP * 0.77, Vector3(0.53, 0.13, 0.43), PORCELAIN, true, &"painted_metal")
	map.box(title + " basin tap", basin + Vector3(0.17, 0.88, 0.0), Vector3(0.08, 0.11, 0.065), CHROME, false, &"painted_metal")
	map.box(title + " toilet pedestal", toilet + Vector3.UP * 0.21, Vector3(0.52, 0.42, 0.35), PORCELAIN, true, &"painted_metal")
	map.box(title + " toilet tank", toilet + Vector3(-0.21, 0.50, 0.0), Vector3(0.23, 0.48, 0.41), PORCELAIN, true, &"painted_metal")
	map.box(title + " toilet seat lid", toilet + Vector3(0.075, 0.46, 0.0), Vector3(0.41, 0.07, 0.35), PORCELAIN, false, &"painted_metal")
	map.box(title + " medicine cabinet", Vector3(mirror_x, basin.y + 1.47, basin.z),
		Vector3(0.09, 0.56, 0.45), PORCELAIN, false, &"painted_metal")
	map.box(title + " cabinet mirror", Vector3(mirror_x - 0.050, basin.y + 1.47, basin.z),
		Vector3(0.012, 0.49, 0.38), Color("#abb5ae"), false, &"painted_metal")
	map.box(title + " towel bar", Vector3(mirror_x - 0.065, basin.y + 1.24, basin.z + inward * 0.54),
		Vector3(0.028, 0.025, 0.45), CHROME, false, &"painted_metal")
	map.box(title + " folded hand towel", Vector3(mirror_x - 0.074, basin.y + 1.08, basin.z + inward * 0.54),
		Vector3(0.045, 0.32, 0.28), accent.lightened(0.14), false, &"fabric")
	ceiling_light(map, title + " ceiling fixture", Vector3(tub.x - 0.18, tub.y + 3.0, tub.z + inward * 0.86), 0.72, 3.4)


static func framed_print(map, title: String, wall: Vector3, facing: float, size: Vector2, art: Texture2D) -> void:
	var frame := Node3D.new()
	frame.name = title
	frame.position = wall
	frame.rotation.y = facing
	map.add_child(frame)
	map._mesh_box("Walnut frame", Vector3(0, 0, 0.017), Vector3(size.x + 0.12, size.y + 0.12, 0.038),
		Color("#604630"), frame, &"matte_wood")
	map._mesh_box("Card mat", Vector3(0, 0, 0.039), Vector3(size.x + 0.053, size.y + 0.053, 0.009),
		Color("#dfd5b7"), frame, &"matte_plaster")
	var print_face := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = size
	print_face.mesh = quad
	print_face.position.z = 0.045
	var ink := StandardMaterial3D.new()
	ink.albedo_texture = art
	ink.roughness = 1.0
	ink.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	print_face.material_override = ink
	frame.add_child(print_face)


static func lamp(map, title: String, floor: Vector3, shade: Color, height: float) -> void:
	_disc(map, title + " footing", floor + Vector3.UP * 0.025, 0.17 if height > 1.0 else 0.095, 0.05, Color("#64513a"))
	_disc(map, title + " stem", floor + Vector3.UP * height * 0.46, 0.022, height * 0.88, Color("#886547"))
	var canopy := MeshInstance3D.new()
	canopy.name = title + " fabric shade"
	var form := CylinderMesh.new()
	form.top_radius = 0.12 if height > 1.0 else 0.09
	form.bottom_radius = 0.24 if height > 1.0 else 0.16
	form.height = 0.24
	form.radial_segments = 20
	canopy.mesh = form
	canopy.material_override = map.finish_material(&"fabric", shade)
	canopy.position = floor + Vector3.UP * height
	map.add_child(canopy)
	if map.after_dark:
		# A cloth shade scatters light. A point source under its rim casts
		# a hard cone from the stem across the entire wall.
		var lit := canopy.material_override.duplicate() as StandardMaterial3D
		lit.emission_enabled = true
		lit.emission = WARM
		lit.emission_energy_multiplier = 0.54
		canopy.material_override = lit
		map.practical(title + " glow", canopy.position, WARM, 0.65, 2.42)


static func door_light(map, title: String, wall: Vector3, normal: Vector3) -> void:
	var on_x := absf(normal.x) > 0.5
	var housing := Vector3(0.15, 0.28, 0.23) if on_x else Vector3(0.23, 0.28, 0.15)
	var lens := Vector3(0.03, 0.18, 0.14) if on_x else Vector3(0.14, 0.18, 0.03)
	map.box(title + " bronze housing", wall + normal * 0.07, housing, Color("#675039"), false, &"painted_metal")
	map.box(title + " glass lens", wall + normal * 0.15, lens, Color("#e5c584"), false, &"fabric")
	if map.after_dark:
		_glow(map, title, wall + normal * 0.29 - Vector3.UP * 0.06, 0.82, 3.8)


static func _glow(map, title: String, at: Vector3, energy: float, reach: float) -> void:
	var light := OmniLight3D.new()
	light.name = title + " light"
	light.position = at
	light.light_color = WARM
	light.light_energy = energy
	light.omni_range = reach
	light.omni_attenuation = 1.25
	light.shadow_enabled = true
	map.add_child(light, true)


static func _disc(parent: Node3D, title: String, at: Vector3, radius: float, height: float, color: Color) -> void:
	var piece := MeshInstance3D.new()
	piece.name = title
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	piece.mesh = mesh
	var finish := StandardMaterial3D.new()
	finish.albedo_color = color
	finish.roughness = 0.76
	piece.material_override = finish
	piece.position = at
	parent.add_child(piece, true)


static func ceiling_light(map, title: String, ceiling: Vector3, energy: float, reach: float) -> void:
	var fixture := Node3D.new()
	fixture.name = title
	fixture.position = ceiling
	map.add_child(fixture)
	_disc(fixture, "Ceiling rose", Vector3(0.0, -0.05, 0.0), 0.21, 0.075, Color("#88734e"))
	_disc(fixture, "Milk glass lens", Vector3(0.0, -0.125, 0.0), 0.17, 0.094, Color("#eadbb3"))
	_glow(map, title, ceiling - Vector3.UP * 0.205, energy, reach)


static func entry_trim(map, title: String, foot: Vector3, normal: Vector3, opening: Vector2, color: Color) -> void:
	var across := normal.cross(Vector3.UP).abs()
	var upright := across * 0.063 + normal.abs() * 0.045 + Vector3.UP * opening.y
	for side: float in [-1.0, 1.0]:
		var at := foot + across * side * (opening.x * 0.5 + 0.032) + Vector3.UP * opening.y * 0.5
		map.box(title + " jamb", at, upright, color, false, &"matte_wood")
	var head := across * (opening.x + 0.126) + normal.abs() * 0.051 + Vector3.UP * 0.072
	map.box(title + " lintel", foot + Vector3.UP * (opening.y + 0.036), head, color, false, &"matte_wood")
