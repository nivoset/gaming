extends RefCounted

const Furniture := preload("res://scripts/college/furniture_models.gd")
const Casework := preload("res://scripts/college/casework.gd")
const Auditorium := preload("res://scripts/college/auditorium_layout.gd")
const ResidenceDetails := preload("res://scripts/college/residence_details.gd")

## Period dressing for residence, theater, and academic halls.
static func build(map) -> void:
	var wood := Color("#59483a")
	var pale_wood := Color("#927653")
	var cloth := Color("#713c39")
	var brass := Color("#b18b4e")
	var paper := Color("#d8cba8")
	var dark := Color("#343638")
	var green := Color("#52634a")

	# Dorm common room: lounge furnishings kept south/west of the (-19, 8) approach.
	Furniture.lounge(map, "Dorm lounge settee", Vector3(-21.8, 0.42, 13.8), Vector3(3.2, 0.84, 0.9), 3, cloth, wood)
	Furniture.lounge(map, "Dorm lounge armchair", Vector3(-18.3, 0.4, 12.4), Vector3(1.1, 0.8, 1.0), 1, green, wood, 1.18)
	Casework.table(map, "Dorm lounge low table", Vector3(-21.1, 0, 12.15), Vector3(1.50, 0.42, 0.76),
		pale_wood, wood)
	Casework.books(map, Vector3(-21.37, 0.42, 12.16), green, 0.24)
	Casework.table(map, "Dorm common writing table", Vector3(-22.8, 0, 10.4), Vector3(1.82, 0.74, 0.78),
		Color("#bbb094"), Color("#707268"), true)
	Furniture.chair(map, "Dorm desk chair", Vector3(-22.8, 0.45, 11.25), Vector3(0.55, 0.9, 0.55), wood, cloth)
	map.box("Dorm lounge rug", Vector3(-21.0, 0.015, 11.7), Vector3(3.8, 0.03, 2.6), cloth, false, &"carpet")
	map.sign_text("COMMON ROOM", Vector3(-16.87, 2.38, 9.1), PI / 2.0, 0.004, true, &"cream")

	# Five single rooms share college stock with different generations of furniture and bedding.
	var ochre := Color("#9c7944")
	var olive := Color("#64745a")
	var indigo := Color("#4d6680")
	Furniture.bed(map, "West bedroom bed", Vector3(-27.8, 3.65, -5.0), Vector3(0.98, 0.90, 2.10), wood, paper, indigo)
	Casework.wardrobe(map, "West bedroom wardrobe", Vector3(-29.0, 3.2, -7.75), Vector3(1.24, 1.90, 0.62), wood, true)
	Casework.desk(map, "West bedroom desk", Vector3(-28.65, 3.2, -3.0), Vector3(1.48, 0.74, 0.70), Casework.Desk.STUDENT)
	Casework.books(map, Vector3(-28.21, 3.94, -3.12), indigo, 0.05)
	Furniture.chair(map, "West bedroom chair", Vector3(-28.65, 3.63, -2.26), Vector3(0.55, 0.85, 0.55), wood, indigo)

	Furniture.bed(map, "Northeast bedroom bed", Vector3(-18.7, 3.65, -7.95), Vector3(2.06, 0.90, 0.96), wood, paper, ochre, true)
	Casework.wardrobe(map, "Northeast bedroom wardrobe", Vector3(-19.0, 3.2, -5.8), Vector3(1.32, 1.90, 0.66), pale_wood)
	Casework.desk(map, "Northeast bedroom desk", Vector3(-14.1, 3.2, -3.4), Vector3(1.38, 0.75, 0.68), Casework.Desk.INSTITUTIONAL)
	Casework.books(map, Vector3(-14.49, 3.95, -3.53), cloth, -0.19)
	Furniture.chair(map, "Northeast bedroom chair", Vector3(-14.1, 3.63, -2.62), Vector3(0.52, 0.84, 0.52), wood, cloth)

	Furniture.bed(map, "East bedroom bed", Vector3(-15.3, 3.65, 0.1), Vector3(0.97, 0.90, 2.07), wood, paper, olive, true)
	Casework.wardrobe(map, "East bedroom wardrobe", Vector3(-19.9, 3.2, -1.31), Vector3(1.26, 1.91, 0.62), Color("#817154"), true)
	Casework.washstand(map, Vector3(-21.405, 3.2, 5.83), PI / 2.0)
	Casework.desk(map, "East bedroom desk", Vector3(-14.2, 3.2, 6.94), Vector3(1.34, 0.74, 0.65), Casework.Desk.STUDENT, PI)
	Furniture.chair(map, "East bedroom chair", Vector3(-14.2, 3.63, 6.17), Vector3(0.52, 0.84, 0.52), wood, olive, PI)

	Furniture.bed(map, "Window room bed", Vector3(-15.4, 3.65, 9.15), Vector3(2.10, 0.90, 0.98), wood, paper, cloth)
	Casework.wardrobe(map, "Window room wardrobe", Vector3(-20.6, 3.2, 13.92), Vector3(1.31, 1.92, 0.68), pale_wood, true, PI)
	Casework.desk(map, "Window room desk", Vector3(-16.0, 3.2, 14.28), Vector3(1.53, 0.74, 0.78), Casework.Desk.STUDENT, PI)
	Casework.books(map, Vector3(-16.40, 3.94, 14.38), ochre, 0.21)
	Furniture.chair(map, "Window room chair", Vector3(-16.18, 3.63, 13.51), Vector3(0.52, 0.84, 0.52), wood, ochre, PI)

	Furniture.bed(map, "Southwest bedroom bed", Vector3(-28.72, 3.65, 9.48), Vector3(2.06, 0.90, 0.96), wood, paper, indigo)
	Casework.wardrobe(map, "Southwest bedroom wardrobe", Vector3(-29.44, 3.2, 14.04), Vector3(1.04, 1.89, 0.65), wood, false, PI / 2.0)
	Casework.desk(map, "Southwest bedroom desk", Vector3(-28.0, 3.2, 12.8), Vector3(1.52, 0.75, 0.68), Casework.Desk.INSTITUTIONAL, PI)
	Furniture.chair(map, "Southwest bedroom chair", Vector3(-28.0, 3.63, 12.04), Vector3(0.52, 0.84, 0.52), wood, cloth, PI)
	map.box("Dorm hall runner", Vector3(-23.3, 3.217, 5.0), Vector3(1.5, 0.03, 17.0), cloth, false, &"carpet")

	Casework.table(map, "Laundry folding table", Vector3(-26.5, 0, -7.82), Vector3(2.05, 0.88, 0.64), paper, dark, true)

	ResidenceDetails.build(map)

	# Stagger the fixed seats so a viewer looks between the heads in the previous row.
	var velvet := Color("#71303d")
	var walnut := Color("#5d3f30")
	var seat_size := Vector3(0.58, 1.0, 0.73)
	for row in range(Auditorium.STALL_ROWS):
		var z := Auditorium.row_z(row)
		var y := Auditorium.stalls_height(z) + 0.504
		var stagger := 0.18 * (row % 2)
		for seat in range(5):
			var lx := 23.15 + seat * 0.61 + stagger
			var rx := 27.51 + seat * 0.61 + stagger
			Furniture.theater_seat(map, "Stalls left seat %d %d" % [row, seat], Vector3(lx, y, z),
				seat_size, walnut, velvet, brass)
			Furniture.theater_seat(map, "Stalls right seat %d %d" % [row, seat], Vector3(rx, y, z),
				seat_size, walnut, velvet, brass)
	_house_finishes(map, walnut, velvet)
	# Lobby sides; leave west door to stalls throat and route at z=9 open.
	Casework.counter(map, "Foyer ticket desk", Vector3(15.0, 0, 5.4), Vector3(2.8, 1.10, 0.75), Casework.Counter.BOX_OFFICE)
	Casework.foyer_fixtures(map)
	Furniture.waiting_bench(map, "Foyer bench", Vector3(19.4, 0.45, 12.0), Vector3(2.8, 0.9, 0.65), wood, cloth)
	map.box("Foyer runner", Vector3(17.0, 0.02, 8.7), Vector3(7.5, 0.04, 1.0), cloth, false, &"carpet")
	# Off-aisle crew store along north-east wall; center x=26 and loading entry stay clear.
	Casework.shelf(map, "Crew prop shelf", Vector3(32.2, 0, -7.6), Vector3(2.4, 1.92, 0.65), dark,
		[paper, green, cloth], 0.0, true)
	Casework.road_case(map, Vector3(32.14, 0, -5.8))
	map.box("Scenic roll wall brackets", Vector3(32.0, 1.36, -9.0), Vector3(2.24, 0.08, 0.33), dark, false, &"painted_metal")
	Furniture._rod(map, "Rolled scenic backdrop", Vector3(30.9, 1.50, -9), Vector3(33.10, 1.50, -9),
		0.118, 0.118, map.finish_material(&"fabric", cloth))
	var ladder := Furniture._model(map, "Stowed stage ladder", Vector3(33.52, 0.03, -3.91), -PI / 2)
	ladder.rotation.x = -0.09
	for x: float in [-0.20, 0.20]:
		map._mesh_box("Ladder rail", Vector3(x, 1.02, 0), Vector3(0.049, 2.04, 0.068), pale_wood, ladder, &"oak")
	for i in range(7):
		map._mesh_box("Ladder rung", Vector3(0, 0.20 + i * 0.26, 0), Vector3(0.38, 0.040, 0.050), pale_wood, ladder, &"oak")
	# Two short runs leave a gap behind the balcony rail and a rear cross aisle.
	for bank in range(2):
		for seat in range(5):
			var x := 23.22 + bank * 4.60 + seat * 0.60
			Furniture.theater_seat(map, "Balcony seat %d %d" % [bank, seat], Vector3(x, 3.70, 12.91),
				seat_size, walnut, velvet, brass)

	# Academic registrar and records: maintain clear service approach and both stair paths.
	Casework.counter(map, "Registrar counter", Vector3(-7.8, 0, -17.64), Vector3(3.2, 1.18, 0.70), Casework.Counter.REGISTRAR)
	Furniture.stool(map, "Registrar stool", Vector3(-7.73, 0.42, -18.53), Vector3(0.55, 0.84, 0.55), green, dark)
	map.box("Registrar ledger", Vector3(-8.0, 1.205, -17.64), Vector3(0.45, 0.05, 0.33), paper, false, &"plaster")
	Casework.telephone(map, Vector3(-8.88, 1.18, -17.74), PI)
	Furniture.waiting_bench(map, "Registrar queue bench", Vector3(-9.95, 0.45, -20.0), Vector3(3.2, 0.9, 0.65), wood, green)
	Casework.shelf(map, "Advising bookcase", Vector3(-11.49, 0, -25.1), Vector3(1.42, 1.92, 0.42), wood,
		[green, cloth, paper], PI / 2.0)
	Casework.filing(map, "Records archive cabinet", Vector3(6.60, 3.2, -31.20), Vector3(2.62, 1.44, 0.68),
		Color("#798376"), 4)
	Casework.desk(map, "Records sorting desk", Vector3(7.68, 3.2, -30.12), Vector3(1.58, 0.77, 0.83), Casework.Desk.INSTITUTIONAL)
	map.box("Records desk papers", Vector3(7.32, 3.982, -30.07), Vector3(0.35, 0.024, 0.30), paper, false, &"plaster")
	Casework.shelf(map, "Upper records shelf", Vector3(4.47, 3.2, -23.7), Vector3(1.28, 2.04, 0.42), Color("#686e5d"),
		[paper, green, pale_wood], PI / 2.0, true)
	map.box("Registrar counter nameplate", Vector3(-7.8, 0.81, -17.313), Vector3(0.69, 0.145, 0.039),
		Color("#4c4a3c"), false, &"painted_metal")
	map.sign_text("REGISTRAR", Vector3(-7.8, 0.81, -17.289), 0.0, 0.0022, false, &"engraved")



static func _house_finishes(map, walnut: Color, velvet: Color) -> void:
	var gold := Color("#9a7751")
	var lining := Color("#494037")
	for x: float in [22.38, 31.16]:
		map.box("Stained proscenium jamb", Vector3(x, 2.48, 0.151), Vector3(0.26, 4.96, 0.16), walnut, false, &"oak")
		map.box("Proscenium metal bead", Vector3(x, 2.48, 0.249), Vector3(0.039, 4.96, 0.019), gold, false, &"painted_metal")
	map.box("Stained proscenium header", Vector3(26.77, 4.94, 0.153), Vector3(9.05, 0.39, 0.19), walnut, false, &"oak")
	map.box("Proscenium header bead", Vector3(26.77, 4.82, 0.26), Vector3(9.05, 0.044, 0.019), gold, false, &"painted_metal")
	_pleats(map, "Wine velour valance", Vector3(26.78, 4.58, -0.20), 8.35, 0.50, velvet, 54)
	for x: float in [22.96, 30.55]:
		_pleats(map, "Gathered main curtain", Vector3(x, 2.52, -0.49), 0.83, 4.20, velvet, 8)
		_pleats(map, "Wing masking leg", Vector3(x, 2.38, -2.75), 1.0, 3.92, lining, 9)
	# Ribbed absorption panels sit against the walls, clear of door swings and switches.
	for z: float in [2.42, 4.50, 6.58, 11.24, 13.32]:
		_acoustic_bay(map, Vector3(33.81, 1.82, z), walnut, -PI / 2.0)
	for z: float in [4.90, 6.66, 11.40, 12.77]:
		_acoustic_bay(map, Vector3(21.90, 1.82, z), walnut, PI / 2.0)
	for x: float in [22.98, 25.06, 27.14, 29.22, 31.30, 33.10]:
		_acoustic_bay(map, Vector3(x, 1.99, 15.81), walnut, PI)


static func _acoustic_bay(map, at: Vector3, walnut: Color, facing: float) -> void:
	var model := Furniture._model(map, "Walnut acoustic wall bay", at, facing)
	map._mesh_box("Acoustic cloth", Vector3.ZERO, Vector3(1.62, 1.54, 0.052),
		Color("#8b7561"), model, &"fabric")
	for slat in range(11):
		map._mesh_box("Absorber face slat", Vector3(-0.74 + slat * 0.148, 0.0, 0.041),
			Vector3(0.052, 1.57, 0.055), walnut, model, &"oak")
	for y: float in [-0.79, 0.79]:
		map._mesh_box("Acoustic bay rail", Vector3(0.0, y, 0.048), Vector3(1.68, 0.078, 0.078),
			walnut, model, &"oak")


static func _pleats(map, label: String, at: Vector3, width: float, height: float, tint: Color, folds: int) -> void:
	var step := width / folds
	map.box(label + " backing", at, Vector3(width, height, 0.076), tint.darkened(0.17), false, &"fabric")
	for i in range(folds):
		var x := (i + 0.5) * step - width * 0.5
		var shade := 0.035 * (i % 3)
		Furniture._rod(map, label + " fold", at + Vector3(x, -height * 0.5, 0.042),
			at + Vector3(x, height * 0.5, 0.042), step * 0.47, step * 0.38,
			map.finish_material(&"fabric", tint.lightened(shade)))
