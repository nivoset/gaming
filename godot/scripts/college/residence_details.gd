extends RefCounted

const Casework := preload("res://scripts/college/casework.gd")
const Furniture := preload("res://scripts/college/furniture_models.gd")

const HOUSE_NOTICE := preload("res://assets/college/wall_art/residence_house_notice.png")
const STUDENT_WEEKLY := preload("res://assets/college/wall_art/residence_student_weekly.png")
const OUTING_MAP := preload("res://assets/college/wall_art/residence_outing_map.png")
const LETTER := preload("res://assets/college/wall_art/residence_letter.png")

const OAK := Color("#786149")
const WALNUT := Color("#594638")
const CREAM := Color("#ded0ab")
const INK := Color("#3e3d39")
const BRASS := Color("#9d8760")
const OLIVE := Color("#646846")
const RUST := Color("#914e36")
const INDIGO := Color("#4a6271")


static func build(map) -> void:
	_common_room(map)
	_room_201(map)
	_room_202(map)
	_room_203(map)
	_room_204(map)
	_room_205(map)


static func _common_room(map) -> void:
	# Reading and games use the existing writing table. The lounge itself stays open
	# between the sofa and the shared coffee table.
	var coffee := Furniture._model(map, "Common room student weekly", Vector3(-20.82, 0.402, 12.08), -0.14)
	_print(coffee, "Folded student newspaper", STUDENT_WEEKLY, Vector3.ZERO,
		Vector2(0.28, 0.38), Vector3(-PI / 2.0, 0, 0))
	_mug(map, Vector3(-20.57, 0.401, 12.31), Color("#ac8966"), 0.75)
	_mug(map, Vector3(-21.53, 0.401, 12.33), Color("#7c866c"), PI)
	var cushions := Furniture._model(map, "Common room sofa textiles", Vector3(-21.8, 0.0, 13.8))
	Furniture._pad(map, cushions, "Welted square cushion", Vector3(-0.94, 0.595, 0.10),
		Vector3(0.31, 0.28, 0.13), 0.070, Color("#b08a51"), -0.24)
	Furniture._pad(map, cushions, "Welted lumbar cushion", Vector3(0.98, 0.56, 0.10),
		Vector3(0.38, 0.21, 0.12), 0.068, Color("#778160"), -0.21)

	Furniture.chair(map, "Common room chess visitor chair", Vector3(-22.46, 0.45, 9.64),
		Vector3(0.52, 0.9, 0.52), OAK, OLIVE, PI)
	_checkers(map, Vector3(-22.47, 0.741, 10.39))
	_notice_board(map)
	_record_player(map)
	_lounge_drapes(map)


static func _lounge_drapes(map) -> void:
	var bracket: StandardMaterial3D = map.finish_material(&"painted_metal", BRASS)
	var cloth := Color("#828166")
	for x: float in [-22.70, -19.20]:
		var window := Furniture._model(map, "Common room window treatment", Vector3(x, 0.0, 14.77))
		Furniture._rod(window, "Mounted curtain rod", Vector3(-1.12, 2.51, 0.0), Vector3(1.12, 2.51, 0.0),
			0.018, 0.018, bracket)
		for side: float in [-1.0, 1.0]:
			var edge := 1.045 * side
			map._mesh_box("Curtain rod wall bracket", Vector3(edge, 2.51, 0.06), Vector3(0.036, 0.068, 0.14),
				BRASS, window, &"painted_metal")
			map._mesh_box("Open curtain backing", Vector3(edge, 1.69, 0.012),
				Vector3(0.26, 1.53, 0.04), cloth, window, &"fabric")
			for pleat in range(6):
				var fold := edge + (pleat - 2.5) * 0.041
				Furniture._rod(window, "Curtain fold", Vector3(fold, 0.925, -0.012),
					Vector3(fold, 2.455, -0.012), 0.029, 0.021,
					map.finish_material(&"fabric", cloth.lightened((pleat % 3) * 0.038)))


static func _notice_board(map) -> void:
	var board := Furniture._model(map, "Residence noticeboard", Vector3(-23.884, 1.70, 9.38), PI / 2.0)
	map._mesh_box("Oak noticeboard frame", Vector3(0.0, 0.0, 0.012), Vector3(1.20, 0.85, 0.036),
		OAK, board, &"matte_wood")
	map._mesh_box("Cork noticeboard field", Vector3(0.0, 0.0, 0.034), Vector3(1.12, 0.77, 0.012),
		Color("#ae8d62"), board, &"fabric")
	var notes := [
		[HOUSE_NOTICE, Vector3(-0.34, 0.024, 0.043), Vector2(0.36, 0.49), -0.055],
		[OUTING_MAP, Vector3(0.07, -0.07, 0.043), Vector2(0.31, 0.42), 0.10],
		[STUDENT_WEEKLY, Vector3(0.385, 0.055, 0.043), Vector2(0.25, 0.34), -0.08],
	]
	for note: Array in notes:
		var at: Vector3 = note[1]
		var size: Vector2 = note[2]
		_print(board, "Pinned student notice", note[0], at, size, Vector3(0.0, 0.0, note[3]))
		map._mesh_box("Brass notice pin", at + Vector3.UP * (size.y * 0.45) + Vector3.BACK * 0.008,
			Vector3(0.014, 0.014, 0.013), BRASS, board, &"painted_metal")


static func _record_player(map) -> void:
	var base := Vector3(-23.54, 0.0, 12.71)
	Casework.table(map, "Common room record player stand", base, Vector3(0.54, 0.62, 0.48), OAK, WALNUT)
	var player := Furniture._model(map, "Portable suitcase record player", base + Vector3.UP * 0.62, PI / 2.0)
	var case_color := Color("#6e7167")
	map._mesh_box("Vinyl-covered case", Vector3(0.0, 0.032, 0.0), Vector3(0.426, 0.064, 0.346),
		case_color, player, &"fabric")
	map._mesh_box("Turntable deck", Vector3(0.0, 0.066, 0.0), Vector3(0.396, 0.014, 0.322),
		CREAM, player, &"linoleum")
	var lid := Furniture._model(player, "Propped record-player lid", Vector3(0.0, 0.068, -0.164))
	lid.rotation.x = -1.18
	map._mesh_box("Lid shell", Vector3(0.0, 0.0, 0.164), Vector3(0.426, 0.030, 0.342),
		case_color, lid, &"fabric")
	map._mesh_box("Lid lining", Vector3(0.0, 0.016, 0.164), Vector3(0.39, 0.008, 0.306),
		Color("#a9a080"), lid, &"fabric")
	Furniture._rod(player, "Vinyl record", Vector3(-0.044, 0.073, 0.004), Vector3(-0.044, 0.082, 0.004),
		0.133, 0.131, map.finish_material(&"painted_metal", INK))
	Furniture._rod(player, "Paper record label", Vector3(-0.044, 0.082, 0.004), Vector3(-0.044, 0.084, 0.004),
		0.038, 0.038, map.finish_material(&"matte_plaster", RUST))
	Furniture._rod(player, "Turntable tonearm", Vector3(0.158, 0.091, -0.114), Vector3(0.080, 0.093, 0.067),
		0.008, 0.007, map.finish_material(&"painted_metal", BRASS))
	map._mesh_box("Bakelite carry handle", Vector3(0.0, 0.027, 0.182), Vector3(0.13, 0.028, 0.027),
		INK, player, &"painted_metal")


static func _checkers(map, at: Vector3) -> void:
	var board := Furniture._model(map, "Checkers interrupted mid-game", at, -0.09)
	map._mesh_box("Folding games board", Vector3(0, 0.010, 0), Vector3(0.34, 0.02, 0.34),
		OAK, board, &"matte_wood")
	var pattern := Image.create_empty(8, 8, false, Image.FORMAT_RGB8)
	for rank in range(8):
		for file in range(8):
			var square := Color("#bfa879") if (rank + file) % 2 == 0 else Color("#51463a")
			pattern.set_pixel(file, rank, square)
	_print(board, "Checkerboard squares", ImageTexture.create_from_image(pattern), Vector3.UP * 0.022,
		Vector2(0.312, 0.312), Vector3(-PI / 2.0, 0.0, 0.0)).texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	for move: Vector3i in [
		Vector3i(0, 1, 0), Vector3i(2, 1, 0), Vector3i(3, 2, 0), Vector3i(5, 4, 0),
		Vector3i(1, 6, 1), Vector3i(3, 6, 1), Vector3i(4, 5, 1), Vector3i(6, 3, 1),
	]:
		var piece := Vector3((move.x - 3.5) * 0.039, 0.023, (move.y - 3.5) * 0.039)
		var color := RUST if move.z == 0 else INK
		Furniture._rod(board, "Wood checker", piece, piece + Vector3.UP * 0.010,
			0.015, 0.015, map.finish_material(&"matte_wood", color))


static func _room_201(map) -> void:
	var desk := Furniture._model(map, "Room 201 study materials", Vector3(-28.61, 3.947, -2.88), -0.07)
	_print(desk, "Student's evening notes", LETTER, Vector3(-0.02, 0.002, 0.0),
		Vector2(0.20, 0.27), Vector3(-PI / 2.0, 0, 0))
	_pencil(map, desk, Vector3(0.13, 0.008, 0.03))
	_mug(map, Vector3(-28.27, 3.944, -2.76), INDIGO, 0.2)
	_textile(map, "Room 201 folded blue blanket", Vector3(-27.78, 3.922, -4.34),
		Vector3(0.78, 0.072, 0.49), INDIGO.lightened(0.26))
	map.box("Room 201 small woven bedside rug", Vector3(-27.01, 3.206, -4.39),
		Vector3(0.69, 0.012, 1.34), Color("#785947"), false, &"carpet")


static func _room_202(map) -> void:
	var desk := Furniture._model(map, "Room 202 outing plans", Vector3(-13.96, 3.956, -3.28), 0.23)
	_print(desk, "Folded club walking map", OUTING_MAP, Vector3.ZERO,
		Vector2(0.25, 0.31), Vector3(-PI / 2.0, 0, 0))
	_pencil(map, desk, Vector3(0.148, 0.008, -0.045))
	var bag := Furniture._model(map, "Packed canvas weekend bag", Vector3(-18.20, 3.884, -7.91), 0.17)
	Furniture._pad(map, bag, "Canvas gussets", Vector3(0.0, 0.108, 0.0), Vector3(0.50, 0.22, 0.30), 0.071, OLIVE)
	for x: float in [-0.14, 0.14]:
		map._mesh_box("Webbing strap", Vector3(x, 0.216, 0.005), Vector3(0.029, 0.018, 0.26),
			WALNUT, bag, &"fabric")
		map._mesh_box("Webbing return", Vector3(x, 0.108, 0.146), Vector3(0.029, 0.18, 0.018),
			WALNUT, bag, &"fabric")
	Furniture._rod(bag, "Baggage carry handle", Vector3(-0.12, 0.231, 0.03), Vector3(0.12, 0.231, 0.03),
		0.016, 0.016, map.finish_material(&"fabric", WALNUT))


static func _room_203(map) -> void:
	_mug(map, Vector3(-21.37, 4.045, 5.53), Color("#8a9478"), 2.2)
	map.box("Wrapped bar of soap", Vector3(-21.33, 4.051, 6.16), Vector3(0.077, 0.028, 0.055),
		CREAM, false, &"matte_plaster")
	var towel := Furniture._model(map, "Room 203 washcloth hook", Vector3(-21.688, 4.43, 6.43), PI / 2.0)
	map._mesh_box("Enamel towel hook", Vector3(0.0, 0.12, 0.035), Vector3(0.058, 0.062, 0.061),
		BRASS, towel, &"painted_metal")
	for fold in range(3):
		map._mesh_box("Hanging towel fold", Vector3((fold - 1) * 0.052, -0.075, 0.039),
			Vector3(0.057, 0.31 - 0.012 * fold, 0.027), CREAM.darkened(fold * 0.035), towel, &"fabric")
	_textile(map, "Room 203 folded rust cardigan", Vector3(-15.36, 3.923, 0.76),
		Vector3(0.42, 0.072, 0.36), RUST)


static func _room_204(map) -> void:
	var desk := Furniture._model(map, "Room 204 letter writing", Vector3(-28.12, 3.945, 12.81), -0.20)
	_print(desk, "Letter home", LETTER, Vector3(0.0, 0.002, 0.0), Vector2(0.22, 0.28), Vector3(-PI / 2.0, 0, 0))
	_pencil(map, desk, Vector3(0.145, 0.009, 0.042))
	var envelope := Furniture._model(map, "Folded paper envelope", Vector3(-27.73, 3.944, 12.92), 0.14)
	map._mesh_box("Ivory envelope", Vector3.ZERO, Vector3(0.186, 0.005, 0.108), CREAM, envelope, &"matte_plaster")
	map._mesh_box("Postage stamp", Vector3(0.058, 0.006, -0.030), Vector3(0.022, 0.003, 0.026),
		RUST, envelope, &"matte_plaster")
	var case := Furniture._model(map, "Trunk stowed beneath the bed", Vector3(-28.10, 3.20, 9.57), PI / 2.0)
	map._mesh_box("Fibreboard luggage", Vector3(0.0, 0.132, 0.0), Vector3(0.55, 0.264, 0.37),
		Color("#77604a"), case, &"fabric")
	for x: float in [-0.172, 0.172]:
		map._mesh_box("Luggage reinforcement", Vector3(x, 0.138, 0.183), Vector3(0.032, 0.25, 0.016),
			WALNUT, case, &"matte_wood")


static func _room_205(map) -> void:
	var desk := Furniture._model(map, "Room 205 drafting materials", Vector3(-15.84, 3.944, 14.19), 0.14)
	_print(desk, "Map used for tracing", OUTING_MAP, Vector3(0.0, 0.002, 0.0),
		Vector2(0.25, 0.27), Vector3(-PI / 2.0, 0, 0))
	map._mesh_box("Boxwood ruler", Vector3(0.145, 0.008, 0.008), Vector3(0.029, 0.006, 0.25),
		Color("#b19a71"), desk, &"matte_wood")
	for index in range(13):
		var length := 0.016 if index % 4 == 0 else 0.009
		map._mesh_box("Ruler graduation", Vector3(0.151, 0.012, -0.115 + index * 0.018),
			Vector3(length, 0.001, 0.003), INK, desk, &"matte_wood")
	_textile(map, "Room 205 folded ochre blanket", Vector3(-14.75, 3.925, 9.14),
		Vector3(0.45, 0.077, 0.77), Color("#a17f49"))
	map.box("Room 205 bedside rag rug", Vector3(-15.4, 3.206, 10.03), Vector3(1.30, 0.012, 0.54),
		Color("#7c6b57"), false, &"carpet")


static func _textile(map, label: String, at: Vector3, size: Vector3, color: Color) -> void:
	var textile := Furniture._model(map, label, at)
	Furniture._pad(map, textile, "Folded cloth", Vector3.ZERO, size, 0.050, color)
	var fold := Vector3(0.0, size.y * 0.23, size.z * 0.47)
	Furniture._rod(textile, "Rolled hem", fold - Vector3.RIGHT * size.x * 0.43, fold + Vector3.RIGHT * size.x * 0.43,
		0.014, 0.014, map.finish_material(&"fabric", color.darkened(0.17)))


static func _mug(map, at: Vector3, color: Color, yaw: float) -> void:
	var model := Furniture._model(map, "Glazed stoneware mug", at, yaw)
	var finish: StandardMaterial3D = map.finish_material(&"tile", color)
	Furniture._rod(model, "Mug body", Vector3.ZERO, Vector3.UP * 0.090, 0.034, 0.042, finish)
	Furniture._rod(model, "Dark inner lip", Vector3.UP * 0.090, Vector3.UP * 0.091, 0.036, 0.036,
		map.finish_material(&"tile", color.darkened(0.45)))
	Furniture._rod(model, "Mug handle top", Vector3(0.037, 0.069, 0.0), Vector3(0.058, 0.060, 0.0), 0.008, 0.008, finish)
	Furniture._rod(model, "Mug handle grip", Vector3(0.058, 0.060, 0.0), Vector3(0.058, 0.035, 0.0), 0.008, 0.008, finish)
	Furniture._rod(model, "Mug handle base", Vector3(0.058, 0.035, 0.0), Vector3(0.036, 0.029, 0.0), 0.008, 0.008, finish)


static func _pencil(map, parent: Node3D, at: Vector3) -> void:
	var tip := at + Vector3(0.045, 0.0, -0.108)
	Furniture._rod(parent, "Pencil shaft", at, tip, 0.004, 0.004,
		map.finish_material(&"matte_wood", Color("#b38c50")))
	Furniture._rod(parent, "Graphite point", tip, tip + Vector3(0.005, 0.0, -0.012), 0.004, 0.0,
		map.finish_material(&"matte_wood", INK))


static func _print(parent: Node3D, label: String, texture: Texture2D, at: Vector3,
		size: Vector2, rotation: Vector3) -> StandardMaterial3D:
	var quad := QuadMesh.new()
	quad.size = size
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var paper := MeshInstance3D.new()
	paper.name = label
	paper.mesh = quad
	paper.material_override = material
	paper.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	paper.position = at
	paper.rotation = rotation
	parent.add_child(paper)
	return material
