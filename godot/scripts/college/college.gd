extends "res://scripts/venue_geometry.gd"

const Wardrobe := preload("res://scripts/college/wardrobe.gd")
const Campus := preload("res://scripts/college/campus.gd")
const Dorm := preload("res://scripts/college/dorm_layout.gd")
const Auditorium := preload("res://scripts/college/auditorium_layout.gd")
const Academic := preload("res://scripts/college/academic_layout.gd")
const Items := preload("res://scripts/college/item_models.gd")
const Casework := preload("res://scripts/college/casework.gd")
const Decoration := preload("res://scripts/college/decoration.gd")
const Lighting := preload("res://scripts/college/lighting.gd")
const LightControls := preload("res://scripts/college/light_controls.gd")
const SurfaceMaterials := preload("res://scripts/college/surface_materials.gd")
const InteriorDetails := preload("res://scripts/college/interior_details.gd")
const PrintroomProps := preload("res://scripts/college/printroom_props.gd")
const WindowApproaches := preload("res://scripts/college/window_approaches.gd")

const EXAM := 0
const PRANK := 1
const PRINTS_COLLECTED_AT := 64.0
const EXAM_NAME := "History 204"
const DORM_PLAN := Rect2(-30, -9, 18, 24)
const ACADEMIC_PLAN := Rect2(-12, -32, 24, 18)
const AUDITORIUM_PLAN := Rect2(12, -10, 22, 26)
const LECTERN_POSITION := Vector3(25.45, Auditorium.STAGE_HEIGHT, -4.7)

var scenario := EXAM
var solved := false
var course_known := false
var printer_closed := false
var last_exam_location := ""
var diploma_carried := false
var diploma_placed := false
var mascot_carried := false
var mascot_staged := false
var mascot_placed := false
var wardrobe := Wardrobe.new()
var windows := WindowApproaches.new()
var light_controls := LightControls.new()
var stations: Dictionary[String, StaticBody3D] = {}
var _station_ids: Dictionary[StaticBody3D, String] = {}
var _held_mascot: Node3D
var _finishes: Dictionary[StringName, Dictionary] = {}


func build() -> void:
	after_dark = scenario == PRANK
	Campus.build(self)
	if after_dark:
		# Grounds receive outdoor fixtures without spill from open doors and windows.
		Campus.mark_outdoor_meshes(self, 0)
	Dorm.build(self)
	var elm_first_child := get_child_count()
	Campus.residence_tree(self, Dorm.WINDOW_NAME)
	if after_dark:
		Campus.mark_outdoor_meshes(self, elm_first_child)
	Auditorium.build(self)
	Academic.build(self)
	_build_stations()
	Decoration.build(self)
	PrintroomProps.build(self)
	InteriorDetails.build(self)
	light_controls.name = "LightSwitches"
	add_child(light_controls)
	Lighting.build(self)


func finish_material(finish: StringName, color: Color) -> StandardMaterial3D:
	if finish == &"" or color.a < 1.0:
		return super.finish_material(finish, color)
	if not _finishes.has(finish):
		_finishes[finish] = {}
	var palette := _finishes[finish]
	if not palette.has(color):
		palette[color] = SurfaceMaterials.make_finish(finish, color)
	return palette[color]


func wall(label: String, center: Vector3, size: Vector3, color: Color, openings: Array = [], siding_side := 0,
		finish: StringName = &"") -> Array[StaticBody3D]:
	return super.wall(label, center, size, color, openings, siding_side, &"plaster" if finish == &"" else finish)


func stair_with_handrails(label: String, lower: Vector3, upper: Vector3, width: float, color: Color,
		finish: StringName) -> void:
	stair(label, lower, upper, width, color, finish)
	InteriorDetails.stair_handrails(self, label, lower, upper, width)


func door(label: String, center: Vector3, size: Vector3, morning_open: bool, dark_open: bool,
		morning_locked := false, dark_locked := false) -> StaticBody3D:
	var leaf := super.door(label, center, size, morning_open, dark_open, morning_locked, dark_locked)
	var along_x := size.x > size.z
	var width := size.x if along_x else size.z
	var across := Vector3.RIGHT if along_x else Vector3.BACK
	var upright := Vector3(0.065, size.y + 0.08, size.z + 0.13) if along_x else Vector3(size.x + 0.13, size.y + 0.08, 0.065)
	var head := Vector3(width + 0.13, 0.075, upright.z) if along_x else Vector3(upright.x, 0.075, width + 0.13)
	var stain := Color("#675340")
	for side: float in [-1.0, 1.0]:
		var post := center + across * side * (width * 0.5 + 0.026) + Vector3.UP * 0.04
		box(label + " casing", post, upright, stain, false, &"oak")
	box(label + " casing head", center + Vector3.UP * (size.y * 0.5 + 0.031), head, stain, false, &"oak")
	return leaf


func facade(label: String, center: Vector3, size: Vector3, color: Color, doors: Array,
		casements: Dictionary, outside: Vector3, interior_finish: StringName = &"") -> void:
	var front_facing := absf(outside.z) > 0.5
	var plaster := Color("#c9bda6").lerp(color, 0.17)
	for section in wall(label, center, size, plaster, doors + casements.keys(), 0, interior_finish):
		var bounds := (section.get_child(0).shape as BoxShape3D).size
		var width := bounds.x if front_facing else bounds.z
		var depth := bounds.z if front_facing else bounds.x
		_finish_face(label + " exterior brick", section.position + outside * (depth * 0.5 + 0.002),
			Vector2(width, bounds.y), Vector3(0, atan2(outside.x, outside.z), 0), color, &"brick")
	for opening: Rect2 in casements:
		var mid := opening.get_center()
		var at := Vector3(mid.x, mid.y, center.z) if front_facing else Vector3(center.x, mid.y, mid.x)
		var pane_size := Vector3(opening.size.x, opening.size.y, 0.24) if front_facing else Vector3(0.24, opening.size.y, opening.size.x)
		var approach: String = casements[opening]
		_casement(label + " window", at, pane_size, outside, approach)


func slab_with_ceiling(label: String, center: Vector3, size: Vector3, color: Color, finish: StringName) -> void:
	box(label, center, size, color, true, finish)
	_finish_face(label + " painted soffit", center - Vector3.UP * (size.y * 0.5 + 0.002),
		Vector2(size.x, size.z), Vector3(PI * 0.5, 0, 0), Color("#b7b4a7"), &"plaster")


func _finish_face(label: String, center: Vector3, size: Vector2, angle: Vector3, tint: Color, finish: StringName) -> void:
	var surface := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = size
	surface.name = label
	surface.mesh = quad
	surface.position = center
	surface.rotation = angle
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	surface.material_override = finish_material(finish, tint)
	add_child(surface)


func _casement(label: String, center: Vector3, size: Vector3, outside: Vector3, approach: String) -> void:
	var along_x := absf(outside.z) > 0.5
	var across := Vector3.RIGHT if along_x else Vector3.BACK
	var width := size.x if along_x else size.z
	var sill := Vector3(width + 0.16, 0.08, 0.42) if along_x else Vector3(0.42, 0.08, width + 0.16)
	var jamb := Vector3(0.08, size.y + 0.14, 0.34) if along_x else Vector3(0.34, size.y + 0.14, 0.08)
	var trim := Color("#9a8e77")
	for side: float in [-1.0, 1.0]:
		box(label + " jamb", center + across * side * (width * 0.5 + 0.04), jamb, trim, false)
		box(label + " header and sill", center + Vector3.UP * side * (size.y * 0.5 + 0.04), sill, trim, false)
	if approach.is_empty():
		window(label, center, size)
		return
	windows.register(approach, center, size, outside)
	var leaf := width * 0.46
	var leaf_size := Vector3(0.13, size.y - 0.10, leaf) if along_x else Vector3(leaf, size.y - 0.10, 0.13)
	for side: float in [-1.0, 1.0]:
		var hinge := center + across * side * (width * 0.5 - 0.07) + outside * 0.155
		window(label + " open leaf", hinge + outside * leaf * 0.5, leaf_size)


func restricted(at: Vector3) -> bool:
	var point := Vector2(at.x, at.z)
	return (DORM_PLAN.has_point(point) and at.y > 2.45
		or ACADEMIC_PLAN.has_point(point) and (at.y > 2.45 or at.z < -25.65)
		or AUDITORIUM_PLAN.has_point(point) and at.z < -1.4
		or Auditorium.Backstage.PLAN.has_point(point))


func update_schedule(elapsed: float) -> bool:
	if scenario != EXAM or solved or printer_closed or elapsed < PRINTS_COLLECTED_AT:
		return false
	printer_closed = true
	_set_station_enabled("exam_print", false)
	return true


func at_exit(at: Vector3) -> bool:
	return at.distance_squared_to(Campus.START) < 5.76 or at.distance_squared_to(Campus.SERVICE_EXIT) < 5.76


func objective_text() -> String:
	if solved:
		return "Leave by the south bus stop or the service lane"
	if scenario == EXAM:
		if not course_known:
			return "Identify the %s final from the course notice or print job sheet" % EXAM_NAME
		if printer_closed:
			return "%s identified. Secure the faculty copy in Records" % EXAM_NAME
		return "%s identified. Secure the packet from the print room or Records" % EXAM_NAME
	return "Set the mascot and diploma on the auditorium stage\n%d / 2 props placed" % (int(mascot_placed) + int(diploma_placed))


func inventory_text() -> String:
	var carried := PackedStringArray()
	if not wardrobe.worn.is_empty():
		carried.append("Wearing " + Wardrobe.NAMES[wardrobe.worn].to_lower())
	if mascot_staged:
		carried.append("Owl on prop table")
	if mascot_carried:
		carried.append("Cardboard mascot")
	if diploma_carried:
		carried.append("Mock diploma")
	if solved and scenario == EXAM:
		carried.append("Final exam packet")
	return "   /   ".join(carried)


func station_target(player: Player) -> StaticBody3D:
	var eye := player.camera.global_position
	var forward := -player.camera.global_basis.z
	var query := PhysicsRayQueryParameters3D.create(eye, eye + forward * 2.65, GEOMETRY | GLASS)
	var space := get_world_3d().direct_space_state
	var target := space.intersect_ray(query).get("collider") as StaticBody3D
	if _station_ids.has(target):
		return target
	if mascot_staged:
		var prop_table: StaticBody3D = stations["prop_table"]
		var owl_point := _held_mascot.global_position + Vector3.UP * 0.82
		var owl_offset := owl_point - eye
		if owl_offset.length() < 2.55 and forward.dot(owl_offset.normalized()) > 0.28:
			query.to = owl_point
			var owl_sight := space.intersect_ray(query).get("collider") as StaticBody3D
			if owl_sight == null or owl_sight == prop_table:
				return prop_table
	var closest := 2.1
	var nearest: StaticBody3D
	for candidate: StaticBody3D in stations.values():
		if candidate.collision_layer == 0 or _station_ids[candidate] in Wardrobe.NAMES:
			continue
		var offset := candidate.global_position - eye
		if offset.length() < closest and forward.dot(offset.normalized()) > 0.28:
			query.to = candidate.global_position
			if space.intersect_ray(query).get("collider") == candidate:
				nearest = candidate
				closest = offset.length()
	return nearest


func station_prompt(body: StaticBody3D) -> String:
	if _station_ids[body] in Wardrobe.NAMES:
		return wardrobe.prompt(_station_ids[body])
	match _station_ids[body]:
		"exam_notice": return "E   Read the course notice"
		"print_docket": return "E   Read the print-room job sheet"
		"exam_print", "exam_records": return "E   Check the sealed exam packet"
		"mascot": return "E   Lift the cardboard owl"
		"diploma": return "E   Pocket the mock diploma"
		"prop_table":
			if mascot_carried:
				return "E   Set the owl on the prop table"
			if mascot_staged:
				return "E   Pick up the staged owl"
		"podium": return "E   Set the prank" if not solved else "Prank set"
	return ""


func use_station(body: StaticBody3D, player: Player) -> String:
	var id: String = _station_ids[body]
	if id in Wardrobe.NAMES:
		return wardrobe.change(id, player)
	match id:
		"exam_notice":
			course_known = true
			return "The course list identifies History 204. Exams are printed downstairs and a faculty copy is filed above."
		"print_docket":
			course_known = true
			return "History 204 is marked ready. A matching packet is in the upstairs records office."
		"exam_print", "exam_records":
			if solved:
				return "You already have the final."
			if not course_known:
				return "Several exams are sealed alike. Find the course list or the print-room job sheet."
			last_exam_location = id
			solved = true
			_set_station_enabled("exam_print", false)
			_set_station_enabled("exam_records", false)
			return "History 204 final secured. Head for the south bus stop or the service-lane exit."
		"mascot":
			if not _lift_mascot(player):
				return "Stand up to lift the owl."
			_set_station_enabled(id, false)
			return "Cardboard owl lifted. You can stage it on the backstage prop table."
		"diploma":
			diploma_carried = true
			_set_station_enabled(id, false)
			return "Mock diploma pocketed. Set it at the stage podium."
		"prop_table":
			if mascot_carried:
				# Leave the owl on the near edge, facing the loading passage. This
				# keeps its face visible and within reach from the west approach.
				_put_mascot_down(player, body.position + Vector3(-0.18, 0.27, 0.0), PI * 0.5)
				mascot_staged = true
				return "Owl staged. You can collect it here later."
			if mascot_staged:
				if not _lift_mascot(player):
					return "Stand up to lift the owl."
				mascot_staged = false
				return "Staged owl picked up."
			return "Use this table to stage the owl on your way to the podium."
		"podium":
			return _set_prank(player)
	return ""


func _set_prank(player: Player) -> String:
	if solved:
		return "The stage is ready. Head for an exit."
	if mascot_carried:
		_put_mascot_down(player, LECTERN_POSITION + Vector3(-0.90, 0.0, 0.45), _held_mascot.rotation.y)
		mascot_placed = true
	if diploma_carried:
		diploma_carried = false
		diploma_placed = true
		box("Placed mock diploma", LECTERN_POSITION + Vector3.UP * 0.97, Vector3(0.40, 0.045, 0.27), Color("#ebd59c"), false)
	solved = mascot_placed and diploma_placed
	return "Prank set. Leave before the awards rehearsal." if solved else _prank_missing_items_text()


func _lift_mascot(player: Player) -> bool:
	if player.crouched:
		return false
	if is_instance_valid(_held_mascot):
		_held_mascot.queue_free()
	_held_mascot = Items.mascot_visual()
	player.camera.add_child(_held_mascot)
	_held_mascot.position = Vector3(0.45, -1.02, -0.97)
	mascot_carried = true
	player.carrying_bulky = true
	return true


func _put_mascot_down(player: Player, at: Vector3, yaw: float) -> void:
	_held_mascot.reparent(self, false)
	_held_mascot.position = at
	_held_mascot.rotation = Vector3(0.0, yaw, 0.0)
	mascot_carried = false
	player.carrying_bulky = false


func _prank_missing_items_text() -> String:
	var owl_missing := not mascot_placed and not mascot_carried
	var diploma_missing := not diploma_placed and not diploma_carried
	if not owl_missing and not diploma_missing:
		return "Set the carried prop at the podium."
	if owl_missing and diploma_missing and not mascot_staged:
		return "Bring the owl and mock diploma from the residence common room."
	if owl_missing and diploma_missing:
		return "Collect the staged owl backstage and bring the mock diploma from the residence common room."
	if owl_missing:
		return "Collect the staged owl backstage." if mascot_staged else "Bring the owl from the residence common room."
	return "Bring the mock diploma from the residence common room."


func _build_stations() -> void:
	if scenario == EXAM:
		_station("exam_notice", "Office course notice", Vector3(-3.4, 0.73, -16.55), Vector3(0.93, 1.46, 0.55), "notice")
		stations["exam_notice"].rotation.y = PI
		_station("print_docket", "Printer job sheet", Vector3(9.85, 0.53, -28.5), Vector3(0.83, 1.06, 0.6), "docket")
		Casework.table(self, "Printer worktable", Vector3(8.0, 0, -27.2), Vector3(1.10, 0.76, 0.70),
			Color("#c2b9a1"), Color("#66716a"), true)
		_station("exam_print", "Sealed print-room packet", Vector3(8.0, 0.82, -27.2), Vector3(0.55, 0.12, 0.42), "record_copy")
		_station("exam_records", "Sealed records copy", Vector3(5.9, 4.36, -24.88), Vector3(0.55, 0.12, 0.42), "record_copy")
	else:
		_station("mascot", "Cardboard owl", Vector3(-19.0, 0.65, 7.5), Vector3(0.86, 1.30, 0.61), "mascot")
		Casework.table(self, "Residence craft table", Vector3(-20.7, 0, 7.6), Vector3(0.90, 0.86, 0.72),
			Color("#a58158"), Color("#765b43"))
		_station("diploma", "Mock diploma", Vector3(-20.7, 0.97, 7.6), Vector3(0.55, 0.22, 0.28), "diploma")
		_station("podium", "Awards podium", LECTERN_POSITION + Vector3.UP * 0.48, Vector3(0.90, 0.96, 0.70), "podium")
		_station("prop_table", "Backstage prop table", Vector3(29.15, 0.28, -7.6), Vector3(0.95, 0.54, 0.72), "prop_table")


func _station(id: String, label: String, at: Vector3, size: Vector3, model: String) -> void:
	var body := box(label, at, size, Color("#866b4e"))
	stations[id] = body
	_station_ids[body] = id
	Items.decorate(body, model)


func _set_station_enabled(id: String, enabled: bool) -> void:
	var body := stations[id]
	body.collision_layer = GEOMETRY if enabled else 0
	body.visible = enabled
