extends Node3D

const Player := preload("res://scripts/player.gd")
const GEOMETRY := 1
const GLASS := 8

signal door_moved(body: StaticBody3D)

var after_dark := false
var doors: Dictionary[String, StaticBody3D] = {}
var _materials: Dictionary[Color, StandardMaterial3D] = {}


func door(label: String, center: Vector3, size: Vector3, morning_open: bool, dark_open: bool,
		morning_locked := false, dark_locked := false) -> StaticBody3D:
	var open := dark_open if after_dark else morning_open
	var locked := dark_locked if after_dark else morning_locked
	var garage := maxf(size.x, size.z) > 2.4
	# Layouts supply the wall reveal depth. Only the moving leaf is thin.
	var depth := 0.065 if garage else 0.048
	if size.x > size.z:
		size.z = minf(size.z, depth)
	else:
		size.x = minf(size.x, depth)
	var body := box(label, center, size, Color("#55635c") if garage else Color("#5d4839"), true,
		&"painted_metal" if garage else &"oak")
	body.set_meta("locked", locked)
	body.collision_layer = 0 if open else GEOMETRY
	body.visible = not open
	doors[label] = body
	# Bands and hardware are children so they disappear with the closed leaf.
	var runs_x := size.x > size.z
	var detail_size := Vector3(size.x * 0.9, 0.035, size.z + 0.018) if runs_x else Vector3(size.x + 0.018, 0.035, size.z * 0.9)
	for fraction in ([-0.30, -0.10, 0.10, 0.30] if garage else [-0.28, 0.28]):
		_mesh_box("Door panel trim", Vector3(0, size.y * fraction, 0), detail_size, Color("#8c9184"), body)
	if not garage:
		var handle := Vector3(size.x * 0.29, -0.12, 0) if runs_x else Vector3(0, -0.12, size.z * 0.29)
		_mesh_box("Brass handle", handle, Vector3(0.16, 0.06, 0.16), Color("#c7a663"), body)
	return body


func door_target(player: Player) -> StaticBody3D:
	var eye := player.camera.global_position
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(eye, eye - player.camera.global_basis.z * 2.65, GEOMETRY | GLASS)
	var hit := space.intersect_ray(query)
	var body := hit.get("collider") as StaticBody3D
	if body != null and body in doors.values():
		return body
	# An open leaf has no collider. Select its threshold only while facing it.
	var nearest: StaticBody3D
	var closest := 2.25
	for candidate: StaticBody3D in doors.values():
		if candidate.collision_layer != 0:
			continue
		var offset := candidate.global_position - eye
		if offset.length() < closest and -player.camera.global_basis.z.dot(offset.normalized()) > 0.6:
			query.to = candidate.global_position
			if space.intersect_ray(query).is_empty():
				nearest = candidate
				closest = offset.length()
	return nearest


func door_prompt(body: StaticBody3D) -> String:
	if body.get_meta("locked"):
		return "%s • Locked" % String(body.name).capitalize()
	return "E   %s %s" % ["Close" if body.collision_layer == 0 else "Open", String(body.name).replace("_", " ")]


func operate(body: StaticBody3D) -> String:
	if body.get_meta("locked"):
		return "%s is locked. Try another entrance." % String(body.name).capitalize()
	var opening := body.collision_layer != 0
	if not opening:
		var leaf := body.get_child(0) as CollisionShape3D
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = leaf.shape
		query.transform = leaf.global_transform
		query.collision_mask = 2 | 4
		if not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
			return "The doorway is occupied."
	body.collision_layer = 0 if opening else GEOMETRY
	body.visible = not opening
	door_moved.emit(body)
	return "%s %s" % [String(body.name).capitalize(), "opened" if opening else "closed"]


func box(label: String, center: Vector3, size: Vector3, color: Color, solid := true, finish: StringName = &"") -> StaticBody3D:
	if not solid:
		_mesh_box(label, center, size, color, self, finish)
		return null
	var body := StaticBody3D.new()
	body.name = label
	body.position = center
	body.collision_layer = GEOMETRY
	body.collision_mask = 0
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	_mesh_box("Surface", Vector3.ZERO, size, color, body, finish)
	add_child(body, true)
	return body


func window(label: String, center: Vector3, size: Vector3) -> void:
	var tint := Color(0.53, 0.72, 0.71, 0.13)
	var runs_x := size.x > size.z
	var pane_size := Vector3(size.x, size.y, 0.035) if runs_x else Vector3(0.035, size.y, size.z)
	var pane := box(label, center, pane_size, tint)
	pane.collision_layer = GLASS
	var trim := Color("#e9d9b8")
	var cross := Vector3(size.x, 0.055, minf(size.z, 0.23)) if runs_x else Vector3(minf(size.x, 0.23), 0.055, size.z)
	for fraction in [-0.48, 0.0, 0.48]:
		box(label + " sash", center + Vector3.UP * size.y * fraction, cross, trim, false)
	var upright := Vector3(0.055, size.y, cross.z) if runs_x else Vector3(cross.x, size.y, 0.055)
	var axis := Vector3.RIGHT * size.x if runs_x else Vector3.BACK * size.z
	for fraction in [-0.48, 0.0, 0.48]:
		box(label + " stile", center + axis * fraction, upright, trim, false)


func wall(label: String, center: Vector3, size: Vector3, color: Color, openings: Array = [], siding_side := 0,
		finish: StringName = &"") -> Array[StaticBody3D]:
	# Openings use world horizontal and vertical coordinates in the wall plane.
	var runs_x := size.x > size.z
	var horizontal := center.x if runs_x else center.z
	var span := size.x if runs_x else size.z
	var min_x := horizontal - span * 0.5
	var max_x := horizontal + span * 0.5
	var min_y := center.y - size.y * 0.5
	var max_y := center.y + size.y * 0.5
	var columns: Array[float] = [min_x, max_x]
	var rows: Array[float] = [min_y, max_y]
	for hole: Rect2 in openings:
		for x in [hole.position.x, hole.end.x]:
			if x > min_x and x < max_x and x not in columns:
				columns.append(x)
		for y in [hole.position.y, hole.end.y]:
			if y > min_y and y < max_y and y not in rows:
				rows.append(y)
	columns.sort()
	rows.sort()
	var sections: Array[StaticBody3D] = []
	for i in range(1, columns.size()):
		for j in range(1, rows.size()):
			var midpoint := Vector2((columns[i] + columns[i - 1]) * 0.5, (rows[j] + rows[j - 1]) * 0.5)
			if openings.any(func(hole: Rect2) -> bool: return hole.has_point(midpoint)):
				continue
			var width := columns[i] - columns[i - 1]
			var height := rows[j] - rows[j - 1]
			var at := Vector3(midpoint.x, midpoint.y, center.z) if runs_x else Vector3(center.x, midpoint.y, midpoint.x)
			var section := Vector3(width, height, size.z) if runs_x else Vector3(size.x, height, width)
			sections.append(box(label, at, section, color, true, finish))
			if siding_side != 0:
				var outside := Vector3(0, 0, size.z * 0.5 + 0.004) if runs_x else Vector3(size.x * 0.5 + 0.004, 0, 0)
				var seam_size := Vector3(width, 0.023, 0.022) if runs_x else Vector3(0.022, 0.023, width)
				for board in range(ceili(rows[j - 1] / 0.24), ceili(rows[j] / 0.24)):
					var seam := at + outside * siding_side
					seam.y = board * 0.24
					box("Clapboard lip", seam, seam_size, color.darkened(0.17), false)
	return sections


func gable(label: String, base: Vector3, width: float, depth: float, rise: float, color: Color) -> void:
	var gable_mesh := PrismMesh.new()
	var fill := MeshInstance3D.new()
	gable_mesh.size = Vector3(width, rise, depth)
	fill.mesh = gable_mesh
	var finish := StandardMaterial3D.new()
	finish.albedo_color = color.lightened(0.17)
	fill.material_override = finish
	fill.position = base + Vector3.UP * rise * 0.5
	add_child(fill)
	var half_width := (width + 0.4) * 0.5
	var slope := atan2(rise, half_width)
	var length := Vector2(half_width, rise).length()
	for side in [-1, 1]:
		var roof := box(label, base + Vector3(side * half_width * 0.5, rise * 0.5, 0), Vector3(length, 0.16, depth + 0.55), color)
		roof.rotation.z = -side * slope


func stair(label: String, lower: Vector3, upper: Vector3, width: float, color: Color,
		finish: StringName = &"", nosing := Color.TRANSPARENT) -> void:
	var offset := upper - lower
	var run := Vector3(offset.x, 0, offset.z)
	var along_x := absf(run.x) > absf(run.z)
	var steps := ceili(offset.y / 0.18)
	for index in range(steps):
		var fraction := float(index + 1) / steps
		var middle := lower + run * ((index + 0.5) / steps)
		middle.y = lower.y + offset.y * fraction - 0.04
		var tread := run.length() / steps
		var tread_size := Vector3(tread + 0.004, 0.08, width) if along_x else Vector3(width, 0.08, tread + 0.004)
		box(label + " tread", middle, tread_size, color.lightened(0.035 * (index % 2)), false, finish)
		var riser := offset.y / steps
		var riser_center := lower + run * (float(index) / steps)
		riser_center.y = lower.y + riser * (index + 0.5)
		var riser_size := Vector3(0.04, riser, width) if along_x else Vector3(width, riser, 0.04)
		box(label + " riser", riser_center, riser_size, color.darkened(0.15), false, finish)
		if nosing.a > 0:
			var edge := riser_center - run.normalized() * 0.02 + Vector3.UP * (riser * 0.5 - 0.021)
			var lip := Vector3(0.07, 0.044, width) if along_x else Vector3(width, 0.044, 0.07)
			box(label + " nosing", edge, lip, nosing, false, finish)
	# Use a continuous ramp for the capsule, with a separate stepped finish.
	var ramp := StaticBody3D.new()
	ramp.name = label + " ramp"
	ramp.collision_layer = GEOMETRY
	ramp.collision_mask = 0
	var across := Vector3.BACK if along_x else Vector3.RIGHT
	var left := across * width * 0.5
	var shape := ConvexPolygonShape3D.new()
	shape.points = PackedVector3Array([
		lower - left, lower + left, upper - left, upper + left,
		lower - left - Vector3.UP * 0.12, lower + left - Vector3.UP * 0.12,
		upper - left - Vector3.UP * 0.12, upper + left - Vector3.UP * 0.12,
	])
	var collider := CollisionShape3D.new()
	collider.shape = shape
	ramp.add_child(collider)
	add_child(ramp)


func sign_text(label: String, center: Vector3, facing: float, pixel_size := 0.004,
		mounted := true, lettering: StringName = &"legacy") -> void:
	# A Label3D by itself reads like floating UI in the world. Give every
	# architectural label a small, period-appropriate mounted plaque. Callers
	# with a larger backing (store fascias, noticeboards, exit plates) still get
	# a shallow raised face so the lettering has a physical edge and shadow.
	var parent: Node3D = self
	var text_position := center
	var text_facing := facing
	if mounted:
		var plaque := Node3D.new()
		plaque.name = label.to_pascal_case().replace(" ", "") + " sign mount"
		plaque.position = center
		plaque.rotation.y = facing
		add_child(plaque)
		var width := maxf(0.24, label.length() * 40.0 * pixel_size * 0.60 + 0.10)
		var height := maxf(0.18, 40.0 * pixel_size * 1.40 + 0.055)
		var mount := MeshInstance3D.new()
		mount.name = "Dark stained timber plaque"
		var mount_mesh := BoxMesh.new()
		mount_mesh.size = Vector3(width, height, 0.034)
		mount.mesh = mount_mesh
		mount.position.z = -0.026
		mount.material_override = finish_material(&"oak", Color("#59483a"))
		plaque.add_child(mount)
		var face := MeshInstance3D.new()
		face.name = "Enamel sign face"
		var face_mesh := BoxMesh.new()
		face_mesh.size = Vector3(width - 0.026, height - 0.026, 0.008)
		face.mesh = face_mesh
		face.position.z = -0.006
		face.material_override = finish_material(&"painted_metal", Color("#46544a"))
		plaque.add_child(face)
		parent = plaque
		text_position = Vector3.ZERO
		text_facing = 0.0
	var sign := Label3D.new()
	sign.text = label
	sign.position = text_position
	sign.rotation.y = text_facing
	sign.font_size = 40
	sign.pixel_size = pixel_size
	sign.modulate = Color("#f3e4c3")
	sign.outline_modulate = Color("#333025")
	if lettering == &"legacy":
		sign.outline_size = 6
	else:
		sign.outline_size = 0
	if lettering == &"exit":
		sign.shaded = false
		sign.set_meta("self_lit_exit", true)
	if lettering == &"engraved":
		sign.modulate = Color("#b69a5e")
	elif lettering == &"cream":
		sign.modulate = Color("#f0e2c2")
	elif lettering == &"painted":
		sign.modulate = Color("#e8d7b3")
	elif lettering == &"dark":
		sign.modulate = Color("#18231d")
	elif lettering == &"exit":
		sign.modulate = Color("#893f35")
	parent.add_child(sign)


func practical(label: String, center: Vector3, tint: Color, energy: float, reach: float) -> void:
	var light := OmniLight3D.new()
	light.name = label
	light.position = center
	light.light_color = tint
	light.light_energy = energy
	light.omni_range = reach
	light.omni_attenuation = 1.35
	add_child(light, true)


func _mesh_box(label: String, center: Vector3, size: Vector3, color: Color, parent: Node3D, finish: StringName = &"") -> void:
	var surface := MeshInstance3D.new()
	surface.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	surface.mesh = mesh
	surface.material_override = finish_material(finish, color)
	surface.position = center
	parent.add_child(surface, true)


func finish_material(_finish: StringName, color: Color) -> StandardMaterial3D:
	if not _materials.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.82
		if color.a < 1.0:
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_materials[color] = material
	return _materials[color]
