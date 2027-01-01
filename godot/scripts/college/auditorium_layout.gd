extends RefCounted

const Backstage := preload("res://scripts/college/auditorium_backstage.gd")
const Trim := preload("res://scripts/college/stair_trim.gd")
const PLAYBILL_LOW_TIDE := preload("res://assets/college/wall_art/playbill_low_tide.png")
const PLAYBILL_MAYOR := preload("res://assets/college/wall_art/playbill_mayor.png")
const PLAYBILL_NIGHT_WATCH := preload("res://assets/college/wall_art/playbill_night_watch.png")
const STAGE_HEIGHT := 0.42
const STALL_ROWS := 6
const STALL_FRONT := 1.65
const STALL_REAR := 11.25
const STALL_RISE := 0.76


static func row_z(row: int) -> float:
	return 2.48 + row * 1.03


static func stalls_height(z: float) -> float:
	return STALL_RISE * clampf(inverse_lerp(STALL_FRONT, STALL_REAR, z), 0.0, 1.0)


## College auditorium shell: public west entry, north loading route, stage and balcony.
static func build(map) -> void:
	var masonry := Color("#786f67")
	var interior := Color("#b3a99a")
	var floor := Color("#574e46")
	var balcony_floor := Color("#665b50")
	var rail := Color("#49443e")
	# Ground footprint x=12..34, z=-10..16. High chamber clear to y=6.4.
	map.box("Auditorium ground floor", Vector3(23.0, -0.12, 3.0), Vector3(22.0, 0.24, 26.0), floor, true, &"auditorium_terrazzo")
	_stalls_floor(map)
	# Outer walls: west public entry, north crew/loading, and a separate house exit east.
	map.facade("Auditorium west exterior", Vector3(12.0, 3.2, 3.0), Vector3(0.32, 6.4, 26.0), masonry,
		[Rect2(8.25, 0.0, 1.5, 2.2)], {
			Rect2(5.5, 0.85, 1.8, 1.6): "", Rect2(10.7, 0.85, 1.8, 1.6): "",
			Rect2(-6.1, 4.05, 1.8, 2.08): "", Rect2(-1.3, 4.05, 1.8, 2.08): "", Rect2(5.5, 4.05, 1.8, 2.08): "",
			Rect2(10.7, 4.05, 1.8, 2.08): "Auditorium balcony window"
		}, Vector3.LEFT)
	map.door("auditorium_front", Vector3(12.0, 1.1, 9.0), Vector3(0.18, 2.2, 1.5), true, true)
	map.box("Auditorium marquee", Vector3(11.25, 2.77, 9.0), Vector3(1.8, 0.29, 4.2), Color("#7d5036"), false)
	map.box("Auditorium marquee fascia", Vector3(10.37, 3.02, 9.0), Vector3(0.16, 0.45, 4.1), Color("#553331"), false)
	map.sign_text("AUDITORIUM", Vector3(10.275, 3.02, 9.0), -PI / 2.0, 0.008, false, &"painted")
	map.wall("Auditorium east exterior", Vector3(34.0, 3.2, 3.0), Vector3(0.32, 6.4, 26.0), masonry,
		[Rect2(7.9, 0.0, 2.2, 2.4), Rect2(10.0, 3.2, 2.0, 2.1)])
	map.door("auditorium_side_exit", Vector3(34.0, 1.2, 9.0), Vector3(0.18, 2.4, 2.2), true, true)
	_exit_case(map, 34.0, 2.55, 9.0)
	map.wall("Auditorium north exterior", Vector3(23.0, 3.2, -10.0), Vector3(22.0, 6.4, 0.32), masonry,
		[Rect2(26.1, 0.0, 1.8, 2.4), Rect2(21.52, 0.0, 1.34, 2.14)])
	map.door("auditorium_loading", Vector3(27.0, 1.2, -10.0), Vector3(1.8, 2.4, 0.18), true, true)
	map.wall("Auditorium south exterior", Vector3(23.0, 3.2, 16.0), Vector3(22.0, 6.4, 0.32), masonry)
	_exit_case(map, 12.0, 2.55, 9.0)

	# Public foyer west of the chamber, enclosed and connected to the stalls through a closable throat.
	map.wall("Foyer north divider", Vector3(17.0, 1.55, 4.0), Vector3(10.0, 3.1, 0.24), interior,
		[Rect2(16.4, 0.0, 1.8, 2.2)])
	map.door("auditorium_balcony_stair", Vector3(17.3, 1.1, 4.0), Vector3(1.8, 2.2, 0.18), true, true)
	map.sign_text("BALCONY", Vector3(17.3, 2.42, 4.14), 0.0, 0.004, false, &"engraved")
	map.wall("Foyer south divider", Vector3(17.0, 1.55, 13.5), Vector3(9.5, 3.1, 0.24), interior)
	map.wall("Foyer to stalls", Vector3(21.75, 1.55, 8.75), Vector3(0.24, 3.1, 9.5), interior,
		[Rect2(7.65, 0.0, 2.2, 3.1)])
	map.door("auditorium_house_door", Vector3(21.75, 1.1, 8.75), Vector3(0.18, 2.2, 2.2), true, true)
	# The taller opening gives the whole stage a clear sightline from the rear rows.
	map.wall("Auditorium proscenium wall", Vector3(27.0, 3.2, 0.0), Vector3(13.7, 6.4, 0.24), interior,
		[Rect2(22.4, 0.0, 8.75, 4.88)])
	_stage(map, interior)
	# A long north-south route links loading to the stage, with over 2m clear width.
	map.wall("Loading passage west", Vector3(23.0, 1.55, -7.8), Vector3(0.24, 3.1, 4.2), interior,
		[Rect2(-9.33, 0.0, 1.22, 2.14)])
	map.wall("Loading passage east", Vector3(30.5, 1.55, -7.8), Vector3(0.24, 3.1, 4.2), interior)

	Backstage.build(map)

	# Balcony deck wraps the open chamber and stage.
	map.slab_with_ceiling("Balcony west deck left", Vector3(13.65, 3.08, 3.0), Vector3(3.3, 0.24, 26.0), balcony_floor, &"theater_carpet")
	map.slab_with_ceiling("Balcony west deck right", Vector3(19.85, 3.08, 3.0), Vector3(4.3, 0.24, 26.0), balcony_floor, &"theater_carpet")
	# Fill the center strip outside the stairwell, preserving a real x=15.3..17.7 void from z=-9..-1.
	map.slab_with_ceiling("Balcony stair front deck", Vector3(16.5, 3.08, 7.5), Vector3(2.4, 0.24, 17.0), balcony_floor, &"theater_carpet")
	map.slab_with_ceiling("Balcony stair rear deck", Vector3(16.5, 3.08, -9.25), Vector3(2.4, 0.24, 1.5), balcony_floor, &"theater_carpet")
	map.slab_with_ceiling("Balcony east deck", Vector3(32.5, 3.08, 3.0), Vector3(3.0, 0.24, 26.0), balcony_floor, &"theater_carpet")
	map.slab_with_ceiling("Balcony rear audience deck", Vector3(26.4, 3.08, 13.85), Vector3(9.2, 0.24, 4.3), balcony_floor, &"theater_carpet")
	map.slab_with_ceiling("Balcony rear deck", Vector3(26.5, 3.08, -8.0), Vector3(9.0, 0.24, 4.0), balcony_floor, &"theater_carpet")
	# Enclosed stair is approached from the south at foyer level and lands beyond the north end.
	map.wall("Balcony stair west", Vector3(15.0, 1.55, -5.25), Vector3(0.24, 3.1, 6.5), interior)
	map.wall("Balcony stair east", Vector3(18.0, 1.55, -5.25), Vector3(0.24, 3.1, 6.5), interior)
	map.stair_with_handrails("Auditorium balcony stair", Vector3(16.5, 0.0, -2.0), Vector3(16.5, 3.2, -8.5), 2.4, rail, &"auditorium_terrazzo")
	Trim.soffit(map, "Balcony stair concrete carriage", Vector3(16.5, 0.0, -2.0),
		Vector3(16.5, 3.2, -8.5), 2.38, floor, &"concrete")
	map.box("Balcony stair entrance lintel", Vector3(16.5, 2.95, -1.98), Vector3(3.24, 0.3, 0.24), interior, false)
	map.wall("Balcony stair head wall", Vector3(16.5, 4.75, -8.58), Vector3(3.65, 3.10, 0.24), interior,
		[Rect2(15.27, 3.2, 2.46, 2.16)])
	Trim.portal(map, "Balcony upper stair millwork", Vector3(16.5, 3.2, -8.58), 2.46, 2.16, Trim.Style.AUDITORIUM)
	Trim.end_wall(map, "Balcony landing paneled wall", Vector3(16.5, 3.2, -9.775), Vector3(3.28, 3.10, 0.14),
		0.0, Trim.Style.AUDITORIUM)
	# Independent upper escape stair from balcony to the east exterior walk.
	map.door("auditorium_balcony_exit", Vector3(34.0, 4.25, 11.0), Vector3(0.18, 2.1, 2.0), true, true)
	_exit_case(map, 34.0, 5.45, 11.0)
	map.box("Balcony exterior escape landing", Vector3(35.06, 3.12, 11.1), Vector3(2.12, 0.16, 2.4), floor)
	map.stair("Auditorium exterior balcony escape", Vector3(35.05, 0.0, 19.7), Vector3(35.05, 3.2, 12.25), 1.65, rail, &"painted_metal")
	map.box("Balcony escape landing guardrail", Vector3(36.08, 3.69, 11.1), Vector3(0.10, 1.0, 2.4), rail, true, &"painted_metal")
	map.box("Balcony escape landing end rail", Vector3(35.06, 3.69, 9.96), Vector3(2.12, 1.0, 0.1), rail, true, &"painted_metal")
	for x in [34.18, 35.92]:
		var handrail: StaticBody3D = map.box("Balcony escape stair guardrail", Vector3(x, 2.54, 15.98), Vector3(0.09, 0.10, 8.1), rail, true, &"painted_metal")
		handrail.rotation.x = atan2(3.2, 7.45)
		for z in [12.35, 15.96, 19.55]:
			var height: float = 3.2 * (19.7 - z) / 7.45
			map.box("Balcony escape guardrail post", Vector3(x, height + 0.47, z), Vector3(0.10, 0.94, 0.10), rail, true, &"painted_metal")
	map.box("Balcony void west rail", Vector3(21.94, 3.7, 2.88), Vector3(0.12, 1.0, 17.76), rail)
	map.box("Balcony void east rail", Vector3(31.06, 3.7, 2.88), Vector3(0.12, 1.0, 17.76), rail)
	map.box("Balcony void north rail", Vector3(26.5, 3.7, -6.1), Vector3(9.0, 1.0, 0.12), rail)
	Trim.guard(map, "Balcony walnut fascia", Vector3(26.5, 3.2, 11.78), 9.0, 0.94, 0.0, Trim.Style.AUDITORIUM, 8)
	for x: float in [15.23, 17.77]:
		Trim.guard(map, "Balcony stair paneled guard", Vector3(x, 3.2, -4.75), 7.50, 1.0, PI / 2.0, Trim.Style.AUDITORIUM, 6)
	Trim.guard(map, "Balcony stair end wall", Vector3(16.5, 3.2, -0.94), 2.54, 1.0, 0.0, Trim.Style.AUDITORIUM, 3)
	# High cap suggests the chamber volume while leaving the balcony void genuinely open below.
	map.box("Auditorium entry landing", Vector3(11.35, -0.08, 9.0), Vector3(1.3, 0.16, 2.4), floor, true, &"auditorium_terrazzo")
	map.slab_with_ceiling("Auditorium ceiling", Vector3(23.0, 6.45, 3.0), Vector3(22.0, 0.3, 26.0), masonry, &"concrete")
	# The entrance plaza carries the small practical traces of a heavily used hall.
	map.box("Auditorium event case frame", Vector3(11.77, 1.62, 1.65), Vector3(0.16, 1.60, 2.95), Color("#513e31"), true, &"oak")
	map.box("Auditorium event case cork", Vector3(11.675, 1.62, 1.65), Vector3(0.025, 1.36, 2.68), Color("#a77d54"), true, &"oak")
	_exterior_playbill(map, "Low Tide entrance playbill", PLAYBILL_LOW_TIDE, Vector3(11.642, 1.60, 0.78), 0.72, 1.16)
	_exterior_playbill(map, "Mayor entrance playbill", PLAYBILL_MAYOR, Vector3(11.642, 1.60, 1.65), 0.72, 1.16)
	_exterior_playbill(map, "Night Watch entrance playbill", PLAYBILL_NIGHT_WATCH, Vector3(11.642, 1.60, 2.52), 0.72, 1.16)
	map.box("Auditorium entry drainpipe", Vector3(11.77, 2.95, 15.35), Vector3(0.14, 5.85, 0.14), Color("#656a63"), false, &"painted_metal")
	map.box("Auditorium drain shoe", Vector3(11.70, 0.23, 15.35), Vector3(0.26, 0.42, 0.22), Color("#77736b"), false, &"painted_metal")
	# Old cast-iron campus ash urn by the public route; positioned off the clear landing.
	map.box("Auditorium cigarette urn pedestal", Vector3(11.21, 0.29, 13.2), Vector3(0.26, 0.58, 0.26), Color("#514a40"), true, &"painted_metal")
	map.box("Auditorium cigarette urn body", Vector3(11.21, 0.72, 13.2), Vector3(0.38, 0.28, 0.38), Color("#62665e"), true, &"painted_metal")
	map.box("Auditorium cigarette urn cap", Vector3(11.21, 0.88, 13.2), Vector3(0.40, 0.04, 0.40), Color("#454940"), false, &"painted_metal")
	# Broad concrete fins make the auditorium read as the later civic building from the quad.
	for z: float in [-8.25, -3.72, 14.45]:
		map.box("Auditorium west facade concrete fin", Vector3(11.77, 3.18, z), Vector3(0.18, 6.20, 0.38), Color("#a39a8d"), false, &"concrete")
	map.box("Auditorium west facade upper belt", Vector3(11.77, 3.48, 3.0), Vector3(0.16, 0.16, 25.7), Color("#645d55"), false, &"concrete")


static func _exterior_playbill(map, label: String, texture: Texture2D, at: Vector3, width: float, height: float) -> void:
	var poster := MeshInstance3D.new()
	poster.name = label
	var quad := QuadMesh.new()
	quad.size = Vector2(width, height)
	poster.mesh = quad
	poster.position = at
	poster.rotation.y = -PI / 2.0
	poster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.albedo_color = Color("#e2d6bc")
	material.roughness = 0.95
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	poster.material_override = material
	map.add_child(poster)


static func _stalls_floor(map) -> void:
	# Side approaches feather to grade at the foyer and exit. The center aisle
	# shares the seating rake all the way to the level space at the apron.
	var widths := [21.87, 22.80, 26.17, 27.22, 31.06, 33.86]
	var ends := [STALL_FRONT, STALL_REAR, 15.84]
	var broadloom := Color("#633d39")
	var aisle := Color("#4f3b38")
	for section in range(2):
		var front: float = ends[section]
		var rear: float = ends[section + 1]
		for strip in range(widths.size() - 1):
			var left: float = widths[strip]
			var right: float = widths[strip + 1]
			var low_left := 0.004 if strip == 0 else stalls_height(front) + 0.004
			var low_right := 0.004 if strip == widths.size() - 2 else stalls_height(front) + 0.004
			var high_left := 0.004 if strip == 0 else stalls_height(rear) + 0.004
			var high_right := 0.004 if strip == widths.size() - 2 else stalls_height(rear) + 0.004
			_floor_patch(map, [Vector3(left, low_left, front), Vector3(right, low_right, front),
				Vector3(left, high_left, rear), Vector3(right, high_right, rear)],
				broadloom if strip == 1 or strip == 3 else aisle)


static func _floor_patch(map, corners: Array[Vector3], tint: Color) -> void:
	var body := StaticBody3D.new()
	body.name = "Raked auditorium floor"
	body.collision_layer = map.GEOMETRY
	body.collision_mask = 0
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(map.finish_material(&"theater_carpet", tint))
	for face: Array in [[0, 1, 2], [1, 3, 2]]:
		var prism := PackedVector3Array()
		for index: int in face:
			var at := corners[index]
			surface.set_uv(Vector2(at.x, at.z))
			surface.add_vertex(at)
			prism.append(at)
			prism.append(at - Vector3.UP * 0.18)
		var collider := CollisionShape3D.new()
		var shape := ConvexPolygonShape3D.new()
		shape.points = prism
		collider.shape = shape
		body.add_child(collider)
	surface.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.mesh = surface.commit()
	body.add_child(mesh)
	map.add_child(body, true)


static func _stage(map, interior: Color) -> void:
	var deck := Color("#96714c")
	var black := Color("#38302e")
	map.box("Raised timber stage", Vector3(26.5, STAGE_HEIGHT * 0.5, -2.65),
		Vector3(10.2, STAGE_HEIGHT, 5.70), deck, true, &"stage_timber")
	map.box("Stage apron fascia", Vector3(26.5, 0.21, 0.207), Vector3(10.2, 0.42, 0.035), black, false, &"painted_metal")
	map.box("Stage apron nosing", Vector3(26.5, STAGE_HEIGHT - 0.022, 0.224),
		Vector3(10.2, 0.045, 0.055), deck.darkened(0.24), false, &"stage_timber")
	for x: float in [23.1, 26.6, 30.05]:
		map.stair("Stage apron stair", Vector3(x, 0.0, 1.65), Vector3(x, STAGE_HEIGHT, 0.20), 1.40, deck, &"stage_timber")
	map.stair("Upstage service steps", Vector3(26.0, 0.0, -7.0), Vector3(26.0, STAGE_HEIGHT, -5.50), 2.4, black, &"stage_timber")
	map.wall("Stage back wall", Vector3(26.5, 1.55, -6.0), Vector3(10.2, 3.1, 0.24),
		interior.darkened(0.26), [Rect2(24.8, 0.0, 2.4, 3.1)])
	for x: float in [21.4, 31.6]:
		map.wall("Stage wing wall", Vector3(x, 1.55, -3.1), Vector3(0.24, 3.1, 5.8), interior.darkened(0.26))


static func _exit_case(map, wall_x: float, center_y: float, z: float) -> void:
	# Compact red enamel case with a low-output opal lens, attached above the opening.
	var normal := -1.0 if wall_x > 23.0 else 1.0
	var case_center := Vector3(wall_x + normal * 0.22, center_y, z)
	map.box("Red enamel EXIT case", case_center, Vector3(0.12, 0.25, 0.96),
		Color("#8d4138"), false, &"painted_metal")
	var lens_center := case_center + Vector3(normal * 0.067, 0.0, 0.0)
	var lens := MeshInstance3D.new()
	lens.name = "Warm opal EXIT lens"
	var lens_mesh := BoxMesh.new()
	lens_mesh.size = Vector3(0.014, 0.19, 0.82)
	lens.mesh = lens_mesh
	lens.position = lens_center
	var lens_finish := StandardMaterial3D.new()
	lens_finish.albedo_color = Color("#e7d5aa")
	lens_finish.roughness = 0.78
	lens_finish.emission_enabled = true
	lens_finish.emission = Color("#cfb982")
	lens_finish.emission_energy_multiplier = 0.32
	lens.material_override = lens_finish
	map.add_child(lens)
	var facing := -PI / 2.0 if normal < 0.0 else PI / 2.0
	map.sign_text("EXIT", lens_center + Vector3(normal * 0.018, 0.0, 0.0), facing,
		0.004, false, &"exit")
