extends RefCounted

const OAK := Color("#745a40")
const WALNUT := Color("#4d3b30")
const BRASS := Color("#988152")
const BLACK := Color("#3e4140")
const IVORY := Color("#d4c5a6")
const CREAM := Color("#e1d4b5")

const RIVER := preload("res://assets/college/wall_art/river_etching.png")
const ABSTRACT := preload("res://assets/college/wall_art/block_study.png")
const MAPLE := preload("res://assets/college/wall_art/maple_study.png")
const STARS := preload("res://assets/college/wall_art/autumn_sky.png")
const OUTING := preload("res://assets/college/wall_art/outing_club.png")
const CONCERT := preload("res://assets/college/wall_art/concert_playbill.png")
const PLAYERS := preload("res://assets/college/wall_art/players_playbill.png")
const APPOINTMENT := preload("res://assets/college/wall_art/appointment.png")
const CREW := preload("res://assets/college/wall_art/crew_plot.png")
const LECTURES := preload("res://assets/college/wall_art/public_lectures.png")
const ACADEMIC := preload("res://assets/college/wall_art/academic_hall.png")
const RESIDENCE := preload("res://assets/college/wall_art/elm_residence.png")
const THEATER := preload("res://assets/college/wall_art/grand_theater.png")

const ACADEMIC_PAPER := preload("res://assets/college/wallpaper/academic_geometric.png")
const DECO_PAPER := preload("res://assets/college/wallpaper/auditorium_deco.png")
const RENOVATION_PAPER := preload("res://assets/college/wallpaper/renovated_1960s_texture.png")
const LOW_TIDE := preload("res://assets/college/wall_art/playbill_low_tide.png")
const MAYOR := preload("res://assets/college/wall_art/playbill_mayor.png")
const NIGHT_WATCH := preload("res://assets/college/wall_art/playbill_night_watch.png")
const QUAD := preload("res://assets/college/wall_art/playbill_scenes_from_the_quad.png")


static func build(map) -> void:
	# Frames sit on the solid part of each wall, clear of doors, glazing and switches.
	_hang(map, "Residence dedication photo", RESIDENCE, Vector3(-13.32, 1.75, 7.764), 0.0, 0.78, WALNUT, CREAM, 0.067, true)
	_hang(map, "Common room county etching", RIVER, Vector3(-23.887, 1.83, 11.75), PI / 2.0, 1.37, WALNUT, IVORY, 0.067, true)
	_hang(map, "Common room student block print", ABSTRACT, Vector3(-17.115, 1.78, 12.72), -PI / 2.0, 0.98, OAK, CREAM, 0.067, true)
	_hang(map, "Room 201 sky chart", STARS, Vector3(-29.846, 4.94, -6.80), PI / 2.0, 0.62, OAK, IVORY, 0.067, true)
	_hang(map, "Room 202 outing club print", OUTING, Vector3(-15.19, 4.93, -1.914), PI, 0.48, OAK, CREAM, 0.028, true)
	_hang(map, "Room 203 maple print", MAPLE, Vector3(-16.03, 4.93, -1.686), 0, 0.67, OAK, CREAM, 0.067, true)
	_hang(map, "Room 204 river print", RIVER, Vector3(-28.67, 4.92, 8.714), 0, 0.84, WALNUT, CREAM, 0.067, true)
	_hang(map, "Room 205 astronomy print", STARS, Vector3(-15.65, 4.97, 14.846), PI, 0.70, OAK, IVORY, 0.067, true)
	_hang(map, "Residence landing print", ABSTRACT, Vector3(-27.50, 4.95, 8.486), PI, 0.82, WALNUT, CREAM, 0.067, true)
	_hang(map, "Residence alumni residence photo", RESIDENCE, Vector3(-21.914, 4.90, 0.40), -PI / 2.0, 0.97, BLACK, CREAM, 0.067, true)
	_hang(map, "Second-floor common notice", OUTING, Vector3(-24.686, 4.89, 2.90), PI / 2.0, 0.43, OAK, IVORY, 0.027, true)

	_academic_walls(map)
	_hang(map, "Academic entrance campus photo", ACADEMIC, Vector3(1.99, 1.68, -14.154), PI, 1.17, WALNUT, CREAM, 0.067, true)
	_hang(map, "Academic lobby county drawing", RIVER, Vector3(11.846, 1.70, -17.68), -PI / 2.0, 1.29, WALNUT, IVORY, 0.067, true)
	_hang(map, "Ground advising lecture print", LECTURES, Vector3(-10.23, 1.70, -27.986), 0.0, 0.65, BLACK, IVORY, 0.067, true)
	_hang(map, "Ground faculty appointment", APPOINTMENT, Vector3(-10.47, 1.72, -28.214), PI, 0.72, WALNUT, CREAM, 0.067, true)
	_hang(map, "Upper advising campus photograph", ACADEMIC, Vector3(-10.30, 4.89, -24.076), 0.0, 0.84, OAK, CREAM, 0.067, true)
	_hang(map, "North faculty lecture print", LECTURES, Vector3(-10.10, 4.87, -28.224), PI, 0.65, BLACK, CREAM, 0.067, true)
	_hang(map, "East faculty appointment", APPOINTMENT, Vector3(9.92, 4.97, -18.876), 0.0, 0.76, WALNUT, CREAM, 0.067, true)
	_hang(map, "East faculty framed engraving", RIVER, Vector3(7.74, 4.98, -18.876), 0.0, 0.98, WALNUT, IVORY, 0.067, true)
	_hang(map, "Records archival photograph", ACADEMIC, Vector3(6.50, 5.28, -31.676), 0.0, 0.92, WALNUT, CREAM, 0.067, true)

	_auditorium_paper(map)
	_hang(map, "The House at Low Tide playbill", LOW_TIDE, Vector3(13.67, 1.72, 4.129),
		0.0, 0.94, BRASS, IVORY, 0.028, true)
	_hang(map, "A Chair for the Mayor playbill", MAYOR, Vector3(19.76, 1.69, 4.129),
		0.0, 0.89, WALNUT, CREAM, 0.025, true)
	_activity_board(map)
	_hang(map, "Foyer theater photograph", THEATER, Vector3(19.19, 1.79, 13.372), PI, 1.19, WALNUT, CREAM, 0.067, true)
	_hang(map, "The Night Watch playbill", NIGHT_WATCH, Vector3(23.95, 4.99, 15.833),
		PI, 0.83, BLACK, CREAM, 0.023, true)
	_hang(map, "Balcony theater photograph", THEATER, Vector3(26.28, 4.99, 15.833), PI, 1.22, BLACK, CREAM, 0.067, true)
	_hang(map, "Scenes from the Quad playbill", QUAD, Vector3(28.94, 4.99, 15.833),
		PI, 0.77, OAK, IVORY, 0.020, true)
	_hang(map, "Backstage framed stage plot", CREW, Vector3(30.376, 1.69, -8.63), -PI / 2.0, 0.62, BLACK, IVORY, 0.023)
	_hang(map, "Green room framed spring playbill", PLAYERS, Vector3(18.39, 1.64, -10.167), PI, 0.63, WALNUT, CREAM)
	_hang(map, "Green room concert playbill", CONCERT, Vector3(17.53, 1.64, -10.167), PI, 0.56, WALNUT, IVORY)


static func _academic_walls(map) -> void:
	for panel: Array in [
		["Registrar", Vector3(-11.847, 1.99, -19.42), Vector2(8.60, 1.89), PI / 2.0],
		["East faculty", Vector3(8.70, 5.19, -18.877), Vector2(6.24, 1.92), 0.0],
		["Upper advising", Vector3(-10.0, 5.19, -24.077), Vector2(3.68, 1.92), 0.0],
	]:
		var title: String = panel[0]
		var at: Vector3 = panel[1]
		var size: Vector2 = panel[2]
		var yaw: float = panel[3]
		_paper(map, title + " geometric wallcovering", at, size, yaw, ACADEMIC_PAPER, 0.72)
		var lower := at - Vector3.UP * (size.y + 1.02) * 0.5
		map._finish_face(title + " painted dado", lower, Vector2(size.x, 1.02),
			Vector3(0.0, yaw, 0.0), Color("#a6a68c"), &"matte_plaster")
		var rail := Node3D.new()
		rail.name = title + " wall rail"
		rail.position = at - Vector3.UP * size.y * 0.5
		rail.rotation.y = yaw
		map.add_child(rail)
		map._mesh_box("Low-profile oak wall rail", Vector3(0.0, 0.0, 0.016),
			Vector3(size.x, 0.052, 0.036), OAK, rail, &"matte_wood")


static func _auditorium_paper(map) -> void:
	# The foyer retains its older arch paper above stained wainscot. The upper
	# proscenium received a quieter covering in the college's later renovation.
	for span: Vector2 in [Vector2(12.17, 16.35), Vector2(18.25, 21.62)]:
		var width := span.y - span.x
		var x := (span.x + span.y) * 0.5
		_paper(map, "Foyer arch wallpaper", Vector3(x, 1.99, 4.124), Vector2(width, 1.98), 0.0, DECO_PAPER, 0.80)
		_wainscot(map, Vector3(x, 0, 4.12), width, 0.0)
	_paper(map, "Balcony door lintel paper", Vector3(17.30, 2.65, 4.124), Vector2(1.90, 0.66), 0.0, DECO_PAPER, 0.80)
	map.box("Balcony sign backing", Vector3(17.30, 2.42, 4.132), Vector3(0.72, 0.18, 0.012), WALNUT, false, &"oak")
	_paper(map, "Foyer lounge wallpaper", Vector3(16.82, 1.99, 13.376), Vector2(9.24, 1.98), PI, DECO_PAPER, 0.80)
	_wainscot(map, Vector3(16.82, 0, 13.38), 9.24, PI)

	_paper(map, "Balcony archive wallpaper", Vector3(26.42, 4.81, 15.836), Vector2(9.15, 2.97), PI, DECO_PAPER, 0.80)
	_wainscot(map, Vector3(26.42, 3.20, 15.84), 9.15, PI)
	_paper(map, "Upper house wallcovering", Vector3(33.836, 4.82, 5.07), Vector2(9.7, 2.94),
		-PI / 2.0, RENOVATION_PAPER, 0.68)
	_paper(map, "Upper exit return wallcovering", Vector3(33.836, 4.82, 14.01), Vector2(3.50, 2.94),
		-PI / 2.0, RENOVATION_PAPER, 0.68)
	_paper(map, "Proscenium frieze wallcovering", Vector3(26.75, 5.70, 0.124), Vector2(9.07, 1.08),
		0.0, RENOVATION_PAPER, 0.68)


static func _paper(map, title: String, at: Vector3, size: Vector2, angle: float,
		texture: Texture2D, repeat_metres: float) -> void:
	var piece := MeshInstance3D.new()
	piece.name = title
	var quad := QuadMesh.new()
	quad.size = size
	piece.mesh = quad
	piece.position = at
	piece.rotation.y = angle
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.albedo_color = Color("#e4dfd4")
	material.roughness = 1.0
	material.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
	material.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	material.uv1_scale = Vector3(size.x, size.y, 1.0) / repeat_metres
	var horizontal := Vector3(cos(angle), 0.0, -sin(angle))
	material.uv1_offset = Vector3(at.dot(horizontal) - size.x * 0.5, -(at.y + size.y * 0.5), 0.0) / repeat_metres
	piece.material_override = material
	map.add_child(piece)


static func _wainscot(map, at: Vector3, width: float, angle: float) -> void:
	var panel := Node3D.new()
	panel.name = "Auditorium wainscot"
	panel.position = at
	panel.rotation.y = angle
	map.add_child(panel)
	map._mesh_box("Walnut facing", Vector3(0.0, 0.51, 0.014), Vector3(width, 1.02, 0.028), WALNUT, panel, &"matte_wood")
	map._mesh_box("Chair rail", Vector3(0.0, 1.01, 0.032), Vector3(width + 0.02, 0.075, 0.059), OAK, panel, &"matte_wood")
	map._mesh_box("Low skirting", Vector3(0.0, 0.08, 0.023), Vector3(width, 0.16, 0.062), WALNUT.darkened(0.18), panel, &"matte_wood")
	var bays := maxi(1, roundi(width / 0.75))
	for index in range(1, bays):
		var x := width * (float(index) / bays - 0.5)
		map._mesh_box("Panel stile", Vector3(x, 0.55, 0.035), Vector3(0.046, 0.82, 0.024), OAK, panel, &"matte_wood")


static func _activity_board(map) -> void:
	var board := Node3D.new()
	board.name = "Student theater corkboard"
	board.position = Vector3(15.15, 1.75, 13.374)
	board.rotation.y = PI
	map.add_child(board)
	map._mesh_box("Oak noticeboard case", Vector3(0, 0, 0.027), Vector3(2.18, 1.15, 0.058), WALNUT, board, &"oak")
	map._mesh_box("Cork face", Vector3(0, 0, 0.061), Vector3(2.09, 1.06, 0.014),
		Color("#a3825d"), board, &"fabric")
	map.sign_text("BELLWETHER PLAYERS", Vector3(15.15, 2.165, 13.282), PI, 0.0037, false, &"cream")
	_pinned_flyer(map, board, QUAD, Vector2(-0.70, -0.09), 0.53, -0.105)
	_pinned_flyer(map, board, NIGHT_WATCH, Vector2(-0.03, -0.075), 0.47, 0.065)
	_pinned_flyer(map, board, LOW_TIDE, Vector2(0.61, -0.135), 0.41, -0.045)


static func _pinned_flyer(map, board: Node3D, texture: Texture2D, center: Vector2, width: float, tilt: float) -> void:
	var flyer := Node3D.new()
	flyer.name = "Pinned student playbill"
	flyer.position = Vector3(center.x, center.y, 0.075)
	flyer.rotation.z = tilt
	board.add_child(flyer)
	var height := width * float(texture.get_height()) / texture.get_width()
	var print_mesh := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(width, height)
	print_mesh.mesh = quad
	print_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var paper := StandardMaterial3D.new()
	paper.albedo_texture = texture
	paper.roughness = 0.97
	paper.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	paper.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	print_mesh.material_override = paper
	flyer.add_child(print_mesh)
	map._mesh_box("Brass thumbtack", Vector3(0.0, height * 0.44, 0.009),
		Vector3(0.021, 0.021, 0.016), BRASS, flyer, &"painted_metal")


static func _hang(map, title: String, print_texture: Texture2D, wall: Vector3, angle: float, width: float,
		frame_color: Color, mat_color: Color, mat_width := 0.067, shallow := false) -> void:
	var frame := Node3D.new()
	frame.name = title
	frame.position = wall
	frame.rotation.y = angle
	map.add_child(frame, true)
	var rim := 0.026
	var inset := rim + mat_width
	var print_width := width - inset * 2
	var print_height := print_width * float(print_texture.get_height()) / float(print_texture.get_width())
	var height := print_height + inset * 2
	var rail_finish := &"oak" if frame_color == OAK or frame_color == WALNUT else &"painted_metal"
	if shallow:
		rail_finish = &"matte_wood"
	map._mesh_box("Frame back", Vector3(0, 0, 0.013), Vector3(width, height, 0.026), frame_color.darkened(0.22), frame, rail_finish)
	map._mesh_box("Mat board", Vector3(0, 0, 0.030), Vector3(width - rim * 2, height - rim * 2, 0.010), mat_color, frame, &"plaster")
	for side: float in [-1.0, 1.0]:
		var x := side * (width - rim) * 0.5
		var y := side * (height - rim) * 0.5
		map._mesh_box("Vertical frame rail", Vector3(x, 0, 0.039), Vector3(rim, height - rim * 2, 0.039), frame_color, frame, rail_finish)
		map._mesh_box("Horizontal frame rail", Vector3(0, y, 0.039), Vector3(width, rim, 0.039), frame_color, frame, rail_finish)
		if not shallow:
			map._mesh_box("Frame sight edge", Vector3(x - side * 0.010, 0, 0.060),
				Vector3(0.008, height - rim * 2, 0.008), frame_color.lightened(0.17), frame, rail_finish)
			map._mesh_box("Frame sight edge", Vector3(0, y - side * 0.010, 0.060),
				Vector3(width - rim, 0.008, 0.008), frame_color.lightened(0.17), frame, rail_finish)

	var quad := QuadMesh.new()
	quad.size = Vector2(print_width, print_height)
	var paper := StandardMaterial3D.new()
	paper.albedo_texture = print_texture
	paper.roughness = 0.84
	if shallow:
		paper.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	paper.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var image := MeshInstance3D.new()
	image.name = "Printed image"
	image.mesh = quad
	image.material_override = paper
	image.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	image.position.z = 0.0375
	frame.add_child(image)
	if shallow:
		# Shallow display frames sit close to the papered wall and retain their own shading.
		frame.scale.z = 0.25
		for mesh: MeshInstance3D in frame.get_children():
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
