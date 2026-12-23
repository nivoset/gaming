extends Node3D

const BennettLayout := preload("res://scripts/maplewood/bennett_layout.gd")
const WhitmoreLayout := preload("res://scripts/maplewood/whitmore_layout.gd")
const ViewingLayout := preload("res://scripts/maplewood/viewing_layout.gd")
const BennettDecoration := preload("res://scripts/maplewood/bennett_decoration.gd")
const WhitmoreDecoration := preload("res://scripts/maplewood/whitmore_decoration.gd")
const ViewingDecoration := preload("res://scripts/maplewood/viewing_decoration.gd")
const BennettLighting := preload("res://scripts/maplewood/bennett_lighting.gd")
const WhitmoreLighting := preload("res://scripts/maplewood/whitmore_lighting.gd")
const ViewingLighting := preload("res://scripts/maplewood/viewing_lighting.gd")
const Street := preload("res://scripts/maplewood/street.gd")
const Player := preload("res://scripts/player.gd")

const START := Vector3(-43.0, 0.035, -4.35)
const GEOMETRY := 1
const GLASS := 8
const UPSTAIRS := {
	"Bennett No. 02": Rect2(-8.3, -23.9, 13.6, 16.7),
	"Whitmore No. 03": Rect2(12.7, -23.9, 18.9, 17.4),
	"Viewing House No. 05": Rect2(-10.6, 6.5, 18.9, 17.4),
}

var after_dark := false
var doors: Dictionary[String, StaticBody3D] = {}
var visited: Array[String] = []
var _materials: Dictionary[Color, StandardMaterial3D] = {}


func build() -> void:
	Street.build(self)
	BennettLayout.build(self)
	WhitmoreLayout.build(self)
	ViewingLayout.build(self)
	BennettDecoration.build(self)
	WhitmoreDecoration.build(self)
	ViewingDecoration.build(self)
	_build_lighting()
	BennettLighting.build(self)
	WhitmoreLighting.build(self)
	ViewingLighting.build(self)


func visit_upper_floor(at: Vector3) -> String:
	if at.y < 3.17 or at.y > 3.5:
		return ""
	for house: String in UPSTAIRS:
		if house not in visited and UPSTAIRS[house].has_point(Vector2(at.x, at.z)):
			visited.append(house)
			return house
	return ""


func restricted(at: Vector3) -> bool:
	var point := Vector2(at.x, at.z)
	return (at.y > 2.0
		or Rect2(-8.3, -23.9, 18.8, 18.7).has_point(point)
		or Rect2(12.7, -23.9, 18.9, 17.4).has_point(point)
		or (Rect2(-10.6, 6.5, 18.9, 17.4).has_point(point) and (after_dark or at.z > 12.5)))


func door(label: String, center: Vector3, size: Vector3, morning_open: bool, dark_open: bool,
		morning_locked := false, dark_locked := false) -> StaticBody3D:
	var open := dark_open if after_dark else morning_open
	var locked := dark_locked if after_dark else morning_locked
	var garage := maxf(size.x, size.z) > 2.4
	var body := box(label, center, size, Color("#55635c") if garage else Color("#5d4839"))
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
	return "%s %s" % [String(body.name).capitalize(), "opened" if opening else "closed"]


func box(label: String, center: Vector3, size: Vector3, color: Color, solid := true) -> StaticBody3D:
	if not solid:
		_mesh_box(label, center, size, color, self)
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
	_mesh_box("Surface", Vector3.ZERO, size, color, body)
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


func wall(label: String, center: Vector3, size: Vector3, color: Color, openings: Array, siding_side := 0) -> void:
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
	for i in range(1, columns.size()):
		for j in range(1, rows.size()):
			var midpoint := Vector2((columns[i] + columns[i - 1]) * 0.5, (rows[j] + rows[j - 1]) * 0.5)
			if openings.any(func(hole: Rect2) -> bool: return hole.has_point(midpoint)):
				continue
			var width := columns[i] - columns[i - 1]
			var height := rows[j] - rows[j - 1]
			var at := Vector3(midpoint.x, midpoint.y, center.z) if runs_x else Vector3(center.x, midpoint.y, midpoint.x)
			var section := Vector3(width, height, size.z) if runs_x else Vector3(size.x, height, width)
			box(label, at, section, color)
			if siding_side != 0:
				var outside := Vector3(0, 0, size.z * 0.5 + 0.004) if runs_x else Vector3(size.x * 0.5 + 0.004, 0, 0)
				var seam_size := Vector3(width, 0.023, 0.022) if runs_x else Vector3(0.022, 0.023, width)
				for board in range(ceili(rows[j - 1] / 0.24), ceili(rows[j] / 0.24)):
					var seam := at + outside * siding_side
					seam.y = board * 0.24
					box("Clapboard lip", seam, seam_size, color.darkened(0.17), false)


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


func stair(label: String, lower: Vector3, upper: Vector3, width: float, color: Color) -> void:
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
		box(label + " tread", middle, tread_size, color.lightened(0.035 * (index % 2)), false)
		var riser := offset.y / steps
		var riser_center := lower + run * (float(index) / steps)
		riser_center.y = lower.y + riser * (index + 0.5)
		var riser_size := Vector3(0.04, riser, width) if along_x else Vector3(width, riser, 0.04)
		box(label + " riser", riser_center, riser_size, color.darkened(0.15), false)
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


func sign_text(label: String, center: Vector3, facing: float, pixel_size := 0.004) -> void:
	var sign := Label3D.new()
	sign.text = label
	sign.position = center
	sign.rotation.y = facing
	sign.font_size = 40
	sign.pixel_size = pixel_size
	sign.modulate = Color("#f3e4c3")
	sign.outline_modulate = Color("#333025")
	sign.outline_size = 6
	add_child(sign)


func practical(label: String, center: Vector3, tint: Color, energy: float, reach: float) -> void:
	var light := OmniLight3D.new()
	light.name = label
	light.position = center
	light.light_color = tint
	light.light_energy = energy
	light.omni_range = reach
	light.omni_attenuation = 1.35
	add_child(light, true)


func _mesh_box(label: String, center: Vector3, size: Vector3, color: Color, parent: Node3D) -> void:
	var surface := MeshInstance3D.new()
	surface.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	surface.mesh = mesh
	if not _materials.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.82
		if color.a < 1.0:
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_materials[color] = material
	surface.material_override = _materials[color]
	surface.position = center
	parent.add_child(surface, true)


func _build_lighting() -> void:
	var environment := WorldEnvironment.new()
	var settings := Environment.new()
	var haze := Color("#303b54") if after_dark else Color("#bdcdd0")
	var sky := Sky.new()
	var gradient := ProceduralSkyMaterial.new()
	gradient.sky_top_color = Color("#222a44") if after_dark else Color("#6c919d")
	gradient.sky_horizon_color = haze
	gradient.ground_horizon_color = haze
	gradient.ground_bottom_color = Color("#26323b") if after_dark else Color("#82908a")
	sky.sky_material = gradient
	settings.sky = sky
	settings.background_mode = Environment.BG_SKY
	settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color = Color("#a9b8eb") if after_dark else Color("#e9e4d5")
	settings.ambient_light_energy = 0.36 if after_dark else 0.39
	settings.fog_enabled = true
	settings.fog_light_color = haze
	settings.fog_density = 0.008 if after_dark else 0.004
	environment.environment = settings
	add_child(environment)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-33, 36, 0) if after_dark else Vector3(-41, -48, 0)
	key.light_color = Color("#a0b5e0") if after_dark else Color("#ffdca7")
	key.light_energy = 0.25 if after_dark else 0.66
	key.shadow_enabled = not after_dark
	key.directional_shadow_max_distance = 75.0
	add_child(key)
