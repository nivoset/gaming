extends RefCounted

const ORIGINAL_STREET := preload("res://assets/maplewood/review80_street.glb")
const StreetTrees := preload("res://scripts/maplewood/street_trees.gd")
const VehicleFinish := preload("res://scripts/maplewood/vehicle_finish.gd")
const Surfaces := preload("res://scripts/maplewood/street_surfaces.gd")
const CurbDetails := preload("res://scripts/maplewood/curb_details.gd")
const GRAVEL := Color("#b2a38b")
const HEDGE := Color("#5d763b")
const WOOD := Color("#d9cbac")


static func build(map, surfaces: Surfaces) -> MeshInstance3D:
	var street := ORIGINAL_STREET.instantiate() as Node3D
	street.name = "Maplewood Review 80 street"
	map.add_child(street)
	var vehicle_materials: Dictionary[Material, StandardMaterial3D] = {}
	for item: Node in street.find_children("*", "MeshInstance3D", true, false):
		var mesh := item as MeshInstance3D
		if item.name == &"Crescent" or Surfaces.EXPOSURE.has(item.name):
			StreetTrees.build(map, mesh)
		if item.name == &"Crescent":
			_rear_fences(map, mesh)
		if item.name == &"Street details":
			_trim_street_mesh(mesh, false)
		if item.name == &"Arthur Market" and map.after_dark:
			_trim_street_mesh(mesh, true)
		if map.after_dark and item.name.begins_with("Enamel ") and "c" in item.name:
			mesh.hide()
		if item.name.begins_with("Enamel ARTHUR"):
			# Move the enamel lettering onto a real fascia clear of the gable vent.
			mesh.position += Vector3(0, -0.12, 0.54)
		surfaces.imported(mesh, map.after_dark)
		if item.name in [&"Coupe", &"GoldCar", &"Patrol", &"Cherry", &"Spruce", &"Honey"]:
			VehicleFinish.apply_to(mesh, vehicle_materials)
		if item.name == &"Arthur Market":
			_market_collision(mesh)
		elif item.name != &"Crescent" and not item.name.begins_with("Enamel"):
			mesh.create_trimesh_collision()
	# Shared flat walkable grade. The imported Crescent includes a distant backdrop.
	var grade: StaticBody3D = map.box("Neighborhood grade", Vector3(0, -0.35, 0), Vector3(110, 0.7, 66), HEDGE)
	(grade.get_child(1) as MeshInstance3D).hide()
	var boundaries := [
		[Vector3(-55, 1.5, 0), Vector3(0.4, 3, 66)],
		[Vector3(55, 1.5, 0), Vector3(0.4, 3, 66)],
		[Vector3(0, 1.5, -33), Vector3(110, 3, 0.4)],
		[Vector3(0, 1.5, 33), Vector3(110, 3, 0.4)],
	]
	for boundary: Array in boundaries:
		var border: StaticBody3D = map.box("Neighborhood boundary", boundary[0], boundary[1], HEDGE)
		(border.get_child(1) as MeshInstance3D).hide()

	_lane(map, "North rear lane", Vector3(0, 0.016, -26), 92.0)
	_lane(map, "South rear lane", Vector3(4, 0.016, 26), 92.0)
	_path(map, "Bennett rear path", Vector3(-2, 0.022, -25.0), Vector3(1.7, 0.018, 3.0))
	_path(map, "Bennett side door pad", Vector3(11.41, 0.022, -21.85), Vector3(1.65, 0.018, 1.30))
	_path(map, "Bennett side lane path", Vector3(12.16, 0.022, -23.43), Vector3(1.18, 0.018, 3.4))
	_path(map, "Whitmore west garden walk", Vector3(16.55, 0.022, -11.35), Vector3(1.18, 0.018, 10.88))
	_path(map, "Whitmore west threshold", Vector3(17.23, 0.022, -16.31), Vector3(1.42, 0.018, 1.25))
	_path(map, "Whitmore side path", Vector3(28.45, 0.022, -16.4), Vector3(1.8, 0.018, 19.0))
	_path(map, "Whitmore rear garden path", Vector3(24, 0.022, -23.5), Vector3(1.65, 0.018, 7.0))
	_path(map, "Viewing house side path", Vector3(7.2, 0.022, 16.15), Vector3(1.5, 0.018, 20.2))
	_path(map, "Viewing kitchen path", Vector3(1.25, 0.022, 23.95), Vector3(1.7, 0.018, 5.4))
	_path(map, "Viewing porch path", Vector3(2.0, 0.022, 6.5), Vector3(1.6, 0.018, 2.8))
	_path(map, "Whitmore approach", Vector3(21.55, 0.022, -7.7), Vector3(1.8, 0.018, 6.6))

	_hedge(map, Vector3(-8.7, 0.53, -11.1), Vector3(0.56, 1.06, 6.3))
	_hedge(map, Vector3(11.25, 0.52, -23.35), Vector3(0.55, 1.04, 1.4))
	_hedge(map, Vector3(11.25, 0.52, -18.30), Vector3(0.55, 1.04, 5.5))
	_hedge(map, Vector3(30.5, 0.57, -16.9), Vector3(0.64, 1.14, 10.4))
	_hedge(map, Vector3(-9.25, 0.53, 16.7), Vector3(0.60, 1.06, 8.1))
	_fence(map, Vector3(-7.0, 0, -24.25), 5.7)
	_fence(map, Vector3(20.6, 0, -24.2), 4.4)
	_fence(map, Vector3(-4.4, 0, 23.5), 7.1)
	_fence(map, Vector3(4.5, 0, 23.5), 3.5)
	_address(map, "02", Vector3(-3.15, 1.65, -7.05), 1.0, Color("#52675d"), &"cream")
	_address(map, "03", Vector3(22.56, 1.65, -10.89), 1.0, Color("#4d4337"), &"engraved")
	_address(map, "05", Vector3(3.12, 1.65, 7.64), -1.0, Color("#e2d5b5"), &"dark")
	_market_state(map)
	CurbDetails.build(map)
	if map.after_dark:
		_night_sky(map)
		# Centers of the eight glass globes in the imported Crescent mesh.
		for x in [-36.0, -12.0, 12.0, 36.0]:
			for z in [-6.0, 6.0]:
				map.practical("Street lamp pool", Vector3(x, 4.87, z), Color("#ffd492"), 2.3, 10.8)
	return street.get_node("Coupe") as MeshInstance3D


static func _night_sky(map) -> void:
	# One draw call for distant spheres. Buildings and foliage occlude them
	# normally, but the street's short-range fog would erase them entirely.
	var light := StandardMaterial3D.new()
	light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	light.disable_fog = true
	light.vertex_color_use_as_albedo = true
	var star := SphereMesh.new()
	star.radial_segments = 6
	star.rings = 2
	star.material = light
	var stars := MultiMesh.new()
	stars.transform_format = MultiMesh.TRANSFORM_3D
	stars.use_colors = true
	stars.mesh = star
	stars.instance_count = 430
	var rng := RandomNumberGenerator.new()
	rng.seed = 1972
	for i in stars.instance_count:
		var bearing := rng.randf_range(0.0, TAU)
		var height := rng.randf_range(0.12, 1.0)
		var radius := sqrt(1.0 - height * height)
		var direction := Vector3(radius * cos(bearing), height, radius * sin(bearing))
		var distance := rng.randf_range(1050, 2900)
		var glow := pow(rng.randf(), 3.0)
		var diameter := distance * (0.0024 + 0.0023 * glow)
		stars.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * diameter), direction * distance))
		var tint := Color("#bdcde5").lerp(Color("#ffe1b1"), rng.randf())
		stars.set_instance_color(i, Color("#38455f").lerp(tint, (0.32 + 0.66 * glow) * smoothstep(0.10, 0.46, height)))
	var sky := MultiMeshInstance3D.new()
	sky.name = "Maplewood stars"
	sky.multimesh = stars
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	map.add_child(sky)


static func _rear_fences(map, street: MeshInstance3D) -> void:
	# Review 80's continuous walnut walls cut across every gate at z = ±25.
	# Replace only this instance. The two playable lanes run along z = ±26.
	var crescent := street.mesh.duplicate() as ArrayMesh
	for i in crescent.get_surface_count():
		if crescent.surface_get_material(i).resource_name == "Walnut • b18c61":
			crescent.surface_remove(i)
			break
	street.mesh = crescent
	var cedar := Color("#966b4d")
	var rng := RandomNumberGenerator.new()
	rng.seed = 197208
	for side: float in [-1, 1]:
		var at := Vector3(0, 0, 28.0 * side)
		var blocker: StaticBody3D = map.box("Rear lane fence", at + Vector3.UP * 0.82,
			Vector3(110, 1.64, 0.18), cedar, true, &"matte_wood")
		(blocker.get_node("Surface") as MeshInstance3D).hide()
		# Place each batch in the same local frame as its continuous collider.
		const COUNT := 340
		const PITCH := 110.0 / COUNT
		var boards := box_batch(map, "Weathered rear fence planks", at, COUNT,
			Vector3(PITCH - 0.003, 1.59, 0.07), Color.WHITE, true)
		var nails := box_batch(map, "Rear fence nail heads", at, COUNT * 2,
			Vector3(0.02, 0.02, 0.009), Color("#594934"))
		for i in COUNT:
			var x := (float(i) + 0.5) * PITCH - 55.0
			var height := rng.randf_range(0.977, 1.02)
			boards.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(1, height, 1)),
				Vector3(x, 0.80 * height, 0)))
			var tint := cedar.lerp(Color("#c09a72"), rng.randf_range(0.0, 0.43))
			if rng.randf() < 0.13:
				tint = tint.darkened(rng.randf_range(0.08, 0.18))
			boards.set_instance_color(i, tint)
			for row in 2:
				nails.set_instance_transform(2 * i + row, Transform3D(Basis.IDENTITY,
					Vector3(x, 0.30 + 0.90 * row, -side * 0.092)))
		for face: float in [-1.0, 1.0]:
			for y: float in [0.30, 1.20]:
				map.box("Rear fence cross rail", at + Vector3(0, y, face * 0.061),
					Vector3(110, 0.105, 0.055), cedar.darkened(0.11), false, &"matte_wood")
		# One capped post at every tenth board.
		var posts := box_batch(map, "Rear fence posts", at, 35, Vector3(0.18, 1.75, 0.20), cedar.darkened(0.16))
		var caps := box_batch(map, "Rear fence post caps", at, 35, Vector3(0.25, 0.07, 0.25), cedar.lightened(0.16))
		for i in posts.instance_count:
			var x := float(i - 17) * PITCH * 10
			posts.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(x, 0.86, 0)))
			caps.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(x, 1.755, 0)))


static func box_batch(map, label: String, at: Vector3, count: int, size: Vector3,
		tint: Color, varied := false, finish_name: StringName = &"matte_wood") -> MultiMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	var finish: StandardMaterial3D = map.finish_material(finish_name, tint)
	if varied:
		finish = finish.duplicate()
		finish.vertex_color_use_as_albedo = true
		finish.vertex_color_is_srgb = true
	mesh.material = finish
	var parts := MultiMesh.new()
	parts.transform_format = MultiMesh.TRANSFORM_3D
	parts.use_colors = varied
	parts.mesh = mesh
	parts.instance_count = count
	var batch := MultiMeshInstance3D.new()
	batch.name = label
	batch.position = at
	batch.multimesh = parts
	map.add_child(batch, true)
	return parts


static func _lane(map, label: String, center: Vector3, width: float) -> void:
	_path(map, label, center, Vector3(width, 0.025, 2.5))
	for offset in [-0.64, 0.64]:
		map.box(label + " wheel track", center + Vector3(0, 0.015, offset), Vector3(width, 0.012, 0.22), GRAVEL.darkened(0.13), false)


static func _path(map, label: String, center: Vector3, size: Vector3) -> void:
	map.box(label, center, size, GRAVEL, false)


static func _hedge(map, center: Vector3, size: Vector3) -> void:
	map.box("Trimmed privet", center, size, HEDGE)
	var count := roundi(size.z / 0.34)
	for i in range(count):
		var top := center + Vector3(0, size.y * 0.48, (float(i) + 0.5) * size.z / count - size.z * 0.5)
		map.box("Privet crown", top, Vector3(size.x * 0.89, 0.13, 0.35), HEDGE.lightened(0.04 + 0.035 * (i % 3)), false)


static func _fence(map, at: Vector3, length: float) -> void:
	# A continuous low collider keeps the gaps between pickets purely decorative.
	var body: StaticBody3D = map.box("Garden fence collision", at + Vector3.UP * 0.45, Vector3(length, 0.9, 0.12), WOOD)
	(body.get_child(1) as MeshInstance3D).hide()
	var rng := RandomNumberGenerator.new()
	rng.seed = int(round((at.x + 100.0) * 1000.0 + (at.z + 100.0) * 10000.0 + length * 7919.0))
	for y in [0.25, 0.68]:
		map.box("Garden fence rail", at + Vector3.UP * y, Vector3(length, 0.085, 0.115), WOOD.darkened(0.13), false, &"matte_wood")
	# Finish the tops of the pickets with a continuous painted cap.
	map.box("Garden fence top cap", at + Vector3.UP * 0.91, Vector3(length + 0.04, 0.075, 0.14),
		WOOD.lightened(0.06), false, &"matte_wood")
	var count := roundi(length / 0.24)
	var pickets := box_batch(map, "Garden pickets", at, count, Vector3(0.115, 0.86, 0.075), Color.WHITE, true)
	var screws := box_batch(map, "Garden fence screws", at, count * 2, Vector3(0.018, 0.018, 0.009), Color("#85775d"))
	for i in count:
		var x := (float(i) + 0.5) * length / count - length * 0.5
		var height := rng.randf_range(0.98, 1.02)
		pickets.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(rng.randf_range(0.92, 1.08), height, 1)),
			Vector3(x, 0.47, 0.065)))
		pickets.set_instance_color(i, WOOD.lerp(Color("#eee1c3"), rng.randf_range(0.0, 0.35)))
		for row in 2:
			screws.set_instance_transform(2 * i + row, Transform3D(Basis.IDENTITY, Vector3(x, 0.25 + 0.43 * row, 0.106)))
	# Post blocks and caps finish the ends without changing the existing collider.
	for x: float in [-length * 0.5, length * 0.5]:
		map.box("Garden fence end post", at + Vector3(x, 0.47, 0.055), Vector3(0.16, 0.94, 0.14),
			WOOD.darkened(0.08), false, &"matte_wood")
		map.box("Garden fence post cap", at + Vector3(x, 0.99, 0.055), Vector3(0.21, 0.075, 0.18),
			WOOD.lightened(0.10), false, &"matte_wood")


static func _address(map, number: String, wall: Vector3, outward: float, enamel: Color, lettering: StringName) -> void:
	var face := Vector3(0, 0, outward)
	map.box("Screwed house number plate " + number, wall + face * 0.012, Vector3(0.34, 0.19, 0.028),
		enamel, false, &"painted_metal")
	for x: float in [-0.137, 0.137]:
		map.box("House number fastener", wall + Vector3(x, 0, outward * 0.029), Vector3(0.015, 0.015, 0.009),
			Color("#b29d70"), false, &"painted_metal")
	var facing := 0.0 if outward > 0.0 else PI
	map.sign_text(number, wall + face * 0.030, facing, 0.0032, false, lettering)


static func _market_state(map) -> void:
	map.box("Shop sign surround", Vector3(-42, 3.83, -14.25), Vector3(6.51, 0.76, 0.30), Color("#d5b686"), false)
	map.box("Market painted nameboard", Vector3(-42, 3.83, -14.08), Vector3(6.38, 0.63, 0.052), Color("#265447"), false)
	if map.after_dark:
		for x in [-45.5, -38.5]:
			map.box("Market bin cover", Vector3(x, 0.87, -12.83), Vector3(4.85, 0.10, 1.19), Color("#60533d"), false)
			map.box("Market canvas apron", Vector3(x, 0.56, -12.17), Vector3(4.85, 0.66, 0.05), Color("#756650"), false)
	var board := Vector3(-44.5, 0.89, -6.25)
	var stain := Color("#604836")
	for side: float in [-1.0, 1.0]:
		map.box("Market sign upright", Vector3(board.x + side * 0.60, 0.50, board.z),
			Vector3(0.09, 1.00, 0.09), stain, false, &"oak")
		map.box("Market sign foot", Vector3(board.x + side * 0.60, 0.045, board.z),
			Vector3(0.15, 0.09, 0.53), stain, false, &"oak")
	map.box("Market hours sign frame", board, Vector3(1.40, 0.43, 0.10), stain, true, &"oak")
	var card := Color("#d8be9e") if map.after_dark else Color("#e4d6ae")
	map.box("Market hours card", board + Vector3.BACK * 0.054, Vector3(1.26, 0.31, 0.012),
		card, false, &"plaster")
	for x: float in [-0.58, 0.58]:
		map.box("Market hours card clip", board + Vector3(x, 0.14, 0.063), Vector3(0.045, 0.06, 0.013),
			Color("#9f8c63"), false, &"painted_metal")
	var hours := "MARKET CLOSED" if map.after_dark else "MARKET OPEN"
	map.sign_text(hours, board + Vector3.BACK * 0.064, 0.0, 0.0030, false, &"dark")
	if not map.after_dark:
		for x in [-46.75, -46.15, -45.55]:
			map.box("Market delivery crate", Vector3(x, 0.21, -6.7), Vector3(0.50, 0.42, 0.42), Color("#a0784d"))


# Trim only this instance before creating the collider. Old side windows at
# x=13.5 and -7.5 belonged to the Review 80 shells. The market's mixed
# enamel surfaces contain the price cards and the ends of the rolled papers.
static func _trim_street_mesh(source: MeshInstance3D, closing: bool) -> void:
	var kept := ArrayMesh.new()
	for i in source.mesh.get_surface_count():
		var material := source.mesh.surface_get_material(i)
		if closing and material.resource_name.get_slice(" • ", 1) in ["d74b31", "f4ad30", "89ad44", "b8322a", "fff0d3", "b44330", "c4aa83"]:
			continue
		var arrays := source.mesh.surface_get_arrays(i)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var remaining := PackedInt32Array()
		for j in range(0, indices.size(), 3):
			var v := (vertices[indices[j]] + vertices[indices[j + 1]] + vertices[indices[j + 2]]) / 3.0
			if closing:
				var papers := v.z > -10.46 and v.z < -9.51 and v.y > 1.07 and v.y < 1.71
				var price_card := v.z > -12.235 and v.z < -12.15 and v.y > 0.38 and v.y < 0.92
				if papers or price_card:
					continue
			elif (absf(v.x - 13.5) < 0.14 and v.z < -15.8) or (absf(v.x + 7.5) < 0.14 and v.z > 15.8):
				continue
			elif v.x > 4.2 and v.x < 5.45 and v.z < -14.0 and v.z > -18.0:
				# Old pennants and shelving projected through the family room wall.
				continue
			remaining.append_array(indices.slice(j, j + 3))
		if remaining.is_empty():
			continue
		arrays[Mesh.ARRAY_INDEX] = remaining
		kept.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		kept.surface_set_material(kept.get_surface_count() - 1, source.mesh.surface_get_material(i))
	source.mesh = kept


# The GLB includes grout strips only a few millimetres high. Their triangle
# edges snagged the shopper's capsule. Use the existing shared grade under
# the forecourt, retaining the counters, newspaper box, glass and awnings.
static func _market_collision(shop: MeshInstance3D) -> void:
	var solid := ArrayMesh.new()
	for i in shop.mesh.get_surface_count():
		var mat := shop.mesh.surface_get_material(i)
		if mat.resource_name in ["Enamel • d8b690", "Walnut • b29172"]:
			continue
		solid.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, shop.mesh.surface_get_arrays(i))
	var body := StaticBody3D.new()
	body.name = "Shop and stalls"
	var shape := CollisionShape3D.new()
	shape.shape = solid.create_trimesh_shape()
	body.add_child(shape)
	shop.add_child(body)
