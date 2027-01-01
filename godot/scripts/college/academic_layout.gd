extends RefCounted

const Furniture := preload("res://scripts/college/furniture_models.gd")
const Trim := preload("res://scripts/college/stair_trim.gd")
const Casework := preload("res://scripts/college/casework.gd")
const WALL_FINISH := &"matte_plaster"


static func build(map) -> void:
	var brick := Color("#81786f")
	var interior := Color("#d8d0bd")
	var floor := Color("#766f63")
	var roof := Color("#454e50")
	var stair_color := Color("#564c41")
	var concrete := Color("#77736b")

	# Ground floor hall footprint: x -12..12, z -32..-14.
	map.box("Academic ground floor", Vector3(0, -0.16, -23), Vector3(24, 0.34, 18), floor, true, &"terrazzo")
	map.facade("Academic south facade", Vector3(0, 1.55, -14), Vector3(24, 3.1, 0.30), brick,
		[Rect2(-1.0, 0, 2.0, 2.2)], {
			Rect2(-9.3, 0.85, 1.8, 1.93): "", Rect2(-4.9, 0.85, 1.8, 1.93): "",
			Rect2(3.1, 0.85, 1.8, 1.93): "", Rect2(7.5, 0.85, 1.8, 1.93): ""
		}, Vector3.BACK, WALL_FINISH)
	map.door("academic_front", Vector3(0, 1.1, -14), Vector3(2.0, 2.2, 0.22), true, false)
	map.facade("Academic north facade", Vector3(0, 1.55, -32), Vector3(24, 3.1, 0.30), brick,
		[Rect2(7.0, 0, 2.0, 2.2)], {Rect2(-10.9, 0.85, 1.8, 1.93): "", Rect2(-2.5, 0.85, 1.8, 1.93): ""}, Vector3.FORWARD, WALL_FINISH)
	map.door("academic_service", Vector3(8, 1.1, -32), Vector3(2.0, 2.2, 0.22), true, true)
	map.facade("Academic west wall", Vector3(-12, 1.55, -23), Vector3(0.30, 3.1, 18), brick,
		[], {Rect2(-30.9, 0.85, 1.8, 1.93): "", Rect2(-26.9, 0.85, 1.8, 1.93): ""}, Vector3.LEFT, WALL_FINISH)
	map.box("Academic east wall", Vector3(12, 1.55, -23), Vector3(0.30, 3.1, 18), brick)

	# Front lobby stays open to both the public stair and the rear service route.
	# Advising and faculty rooms sit off a west-side corridor beyond the lobby.
	map.wall("Academic advising corridor west wall", Vector3(-8.0, 1.5, -25.9), Vector3(0.22, 3.0, 11.8), interior,
		[Rect2(-26.8, 0, 1.2, 2.1), Rect2(-30.6, 0, 1.2, 2.1)], 0, WALL_FINISH)
	map.door("academic_advising", Vector3(-8.0, 1.05, -26.2), Vector3(0.22, 2.1, 1.2), true, true)
	map.door("academic_faculty", Vector3(-8.0, 1.05, -30.0), Vector3(0.22, 2.1, 1.2), true, true)
	map.wall("Academic advising office divider", Vector3(-10.0, 1.5, -24.2), Vector3(4.0, 3.0, 0.22), interior, [], 0, WALL_FINISH)
	map.wall("Academic faculty office divider", Vector3(-10.0, 1.5, -28.1), Vector3(4.0, 3.0, 0.22), interior, [], 0, WALL_FINISH)

	# Lobby, noticeboard zone, and clear east-west route to the rear printroom.
	Casework.counter(map, "Academic information desk", Vector3(0, 0, -17.7), Vector3(3.0, 1.04, 0.65), Casework.Counter.INFORMATION)
	map.box("Academic printroom south partition", Vector3(8.75, 1.5, -25.5), Vector3(5.5, 3.0, 0.22), interior, true, WALL_FINISH)
	map.box("Academic printroom east partition", Vector3(11.5, 1.5, -28.65), Vector3(0.22, 3.0, 6.3), interior, true, WALL_FINISH)
	map.wall("Academic printroom west partition", Vector3(6.0, 1.5, -28.65), Vector3(0.22, 3.0, 6.3), interior,
		[Rect2(-27.7, 0, 1.4, 2.1)], 0, WALL_FINISH)
	map.door("academic_printroom", Vector3(6.0, 1.05, -27.0), Vector3(0.22, 2.1, 1.4), true, true)

	# Two separated stair runs. Their slab voids match the 1.6 m stair width and run extents.
	map.stair_with_handrails("Academic public stair", Vector3(-5.0, 0.01, -17.0), Vector3(-5.0, 3.2, -25.0), 1.6, stair_color, &"terrazzo")
	map.stair_with_handrails("Academic service stair", Vector3(2.5, 0.01, -30.0), Vector3(2.5, 3.2, -22.0), 1.6, stair_color, &"terrazzo")
	Trim.soffit(map, "Academic public stair concrete carriage", Vector3(-5.0, 0.01, -17.0),
		Vector3(-5.0, 3.2, -25.0), 1.58, floor, &"concrete")
	Trim.soffit(map, "Academic service stair concrete carriage", Vector3(2.5, 0.01, -30.0),
		Vector3(2.5, 3.2, -22.0), 1.58, floor, &"concrete")
	for x: float in [-5.91, -4.09]:
		Trim.guard(map, "Academic public stair paneled guard", Vector3(x, 3.2, -21.0), 8.0, 1.0, PI / 2.0,
			Trim.Style.ACADEMIC, 7)
	map.box("Academic service stair west rail", Vector3(1.58, 3.7, -26.0), Vector3(0.12, 1.0, 8.0), stair_color, true, &"terrazzo")
	map.box("Academic service stair east rail", Vector3(3.42, 3.7, -26.0), Vector3(0.12, 1.0, 8.0), stair_color, true, &"terrazzo")

	# Upper slab is split around both stair apertures, leaving continuous connecting walkways.
	map.slab_with_ceiling("Academic upper slab west strip", Vector3(-8.9, 3.08, -23.0), Vector3(6.2, 0.24, 18.0), floor, &"linoleum")
	map.slab_with_ceiling("Academic upper slab center strip", Vector3(-1.25, 3.08, -23.0), Vector3(5.9, 0.24, 18.0), floor, &"linoleum")
	map.slab_with_ceiling("Academic upper slab east strip", Vector3(7.65, 3.08, -23.0), Vector3(8.7, 0.24, 18.0), floor, &"linoleum")
	map.slab_with_ceiling("Academic public stair north slab", Vector3(-5.0, 3.08, -28.5), Vector3(1.6, 0.24, 7.0), floor, &"linoleum")
	map.slab_with_ceiling("Academic public stair south slab", Vector3(-5.0, 3.08, -15.5), Vector3(1.6, 0.24, 3.0), floor, &"linoleum")
	map.slab_with_ceiling("Academic service stair north slab", Vector3(2.5, 3.08, -31.0), Vector3(1.6, 0.24, 2.0), floor, &"linoleum")
	map.slab_with_ceiling("Academic service stair south slab", Vector3(2.5, 3.08, -18.0), Vector3(1.6, 0.24, 8.0), floor, &"linoleum")
	Trim.guard(map, "Academic public stair end wall", Vector3(-5.0, 3.2, -16.97), 1.86, 1.0, 0.0, Trim.Style.ACADEMIC, 2)
	map.box("Academic service stair foot rail", Vector3(2.5, 3.7, -30.03), Vector3(1.84, 1.0, 0.12), stair_color, true, &"terrazzo")
	# A centered backdrop sits beyond the turning landing, with a passage on either side.
	Trim.end_wall(map, "Academic public stair landing wall", Vector3(-5.0, 3.2, -27.70), Vector3(2.53, 3.03, 0.22),
		0.0, Trim.Style.ACADEMIC)

	# Records are accessible from either stair via a broad, unobstructed upper landing.
	Casework.table(map, "Academic records table", Vector3(6.0, 3.2, -25.2), Vector3(3.0, 1.10, 1.20),
		Color("#c2b9a1"), Color("#6e766c"), true)
	map.facade("Academic upper west wall", Vector3(-12, 4.75, -23), Vector3(0.30, 3.1, 18), brick,
		[], {Rect2(-30.9, 4.05, 1.8, 2.08): "", Rect2(-26.9, 4.05, 1.8, 2.08): ""}, Vector3.LEFT, WALL_FINISH)
	map.facade("Academic upper east wall", Vector3(12, 4.75, -23), Vector3(0.30, 3.1, 18), brick,
		[], {Rect2(-18.2, 4.05, 1.8, 2.08): ""}, Vector3.RIGHT, WALL_FINISH)
	map.facade("Academic upper south wall", Vector3(0, 4.75, -14), Vector3(24, 3.1, 0.30), brick,
		[], {
			Rect2(-9.3, 4.05, 1.8, 2.08): "", Rect2(-4.9, 4.05, 1.8, 2.08): "",
			Rect2(3.1, 4.05, 1.8, 2.08): "", Rect2(7.5, 4.05, 1.8, 2.08): "Academic office window"
		}, Vector3.BACK, WALL_FINISH)
	map.facade("Academic upper north wall", Vector3(0, 4.75, -32), Vector3(24, 3.1, 0.30), brick,
		[], {Rect2(-10.9, 4.05, 1.8, 2.08): "", Rect2(-2.5, 4.05, 1.8, 2.08): ""}, Vector3.FORWARD, WALL_FINISH)
	# Upper staff corridor connects both stairs and the tested records approach.
	map.wall("Academic upper office corridor west wall", Vector3(-8.0, 4.75, -25.85), Vector3(0.24, 3.1, 10.7), interior,
		[Rect2(-22.6, 3.2, 1.4, 2.1), Rect2(-30.65, 3.2, 1.4, 2.1)], 0, WALL_FINISH)
	map.door("academic_upper_advising", Vector3(-8.0, 4.25, -21.9), Vector3(0.24, 2.1, 1.4), true, true)
	map.door("academic_upper_faculty", Vector3(-8.0, 4.25, -29.95), Vector3(0.24, 2.1, 1.4), true, true)
	map.wall("Academic upper advising divider", Vector3(-10.0, 4.75, -24.2), Vector3(4.0, 3.1, 0.24), interior, [], 0, WALL_FINISH)
	map.wall("Academic upper faculty divider", Vector3(-10.0, 4.75, -28.1), Vector3(4.0, 3.1, 0.24), interior, [], 0, WALL_FINISH)
	# Records room bounded on three sides; its controlled door faces the corridor at x=4.1.
	map.wall("Records office west partition", Vector3(4.1, 4.75, -25.85), Vector3(0.24, 3.1, 10.7), interior,
		[Rect2(-22.35, 3.2, 1.5, 2.1)], 0, WALL_FINISH)
	map.door("academic_records", Vector3(4.1, 4.25, -21.6), Vector3(0.24, 2.1, 1.5), true, true)
	map.wall("Records office south partition", Vector3(6.4, 4.75, -20.5), Vector3(4.6, 3.1, 0.24), interior, [], 0, WALL_FINISH)
	map.wall("Records office north partition", Vector3(6.4, 4.75, -31.8), Vector3(4.6, 3.1, 0.24), interior, [], 0, WALL_FINISH)
	map.wall("Records office east partition", Vector3(8.7, 4.75, -26.15), Vector3(0.24, 3.1, 11.3), interior, [], 0, WALL_FINISH)
	map.wall("Faculty office rear partition", Vector3(8.7, 4.75, -19.0), Vector3(6.6, 3.1, 0.24), interior, [], 0, WALL_FINISH)
	map.wall("Faculty office corridor partition", Vector3(5.4, 4.75, -16.5), Vector3(0.24, 3.1, 5.0), interior,
		[Rect2(-18.2, 3.2, 1.4, 2.1)], 0, WALL_FINISH)
	map.door("academic_faculty_office", Vector3(5.4, 4.25, -17.5), Vector3(0.18, 2.1, 1.4), false, false)
	_staff_furniture(map)
	map.box("Academic entrance fascia", Vector3(0, 2.57, -13.77), Vector3(4.1, 0.53, 0.20), Color("#535a51"), false)
	map.sign_text("ACADEMIC HALL", Vector3(0, 2.57, -13.65), 0.0, 0.007, false, &"cream")
	map.slab_with_ceiling("Academic roof", Vector3(0, 6.35, -23), Vector3(24.4, 0.24, 18.4), roof, &"concrete")
	map.box("Academic front approach", Vector3(0, -0.08, -12.9), Vector3(4.0, 0.16, 2.0), concrete)
	map.box("Academic service approach", Vector3(8, -0.08, -33.1), Vector3(4.0, 0.16, 2.0), concrete)
	# Staff have kept the south entrance useful through a few rounds of repair.
	map.box("Academic entrance stone water table west", Vector3(-6.65, 0.36, -13.77), Vector3(10.7, 0.60, 0.12), Color("#655d54"), false, &"brick")
	map.box("Academic entrance stone water table east", Vector3(6.65, 0.36, -13.77), Vector3(10.7, 0.60, 0.12), Color("#655d54"), false, &"brick")
	map.box("Academic public noticeboard frame", Vector3(6.20, 1.48, -13.78), Vector3(2.38, 1.50, 0.14), Color("#584738"), false, &"oak")
	map.box("Academic public noticeboard", Vector3(6.20, 1.48, -13.695), Vector3(2.23, 1.27, 0.025), Color("#a67e55"), false, &"oak")
	map.box("Academic notice paper yellow", Vector3(5.48, 1.56, -13.675), Vector3(0.70, 0.91, 0.018), Color("#efe2c4"), false)
	map.box("Academic notice paper blue", Vector3(6.23, 1.50, -13.674), Vector3(0.62, 0.98, 0.018), Color("#c6d0c7"), false)
	map.box("Academic notice paper cream", Vector3(6.93, 1.57, -13.673), Vector3(0.62, 0.76, 0.018), Color("#e5d5b8"), false)
	map.box("Office notice header", Vector3(6.20, 2.17, -13.66), Vector3(1.76, 0.21, 0.045), Color("#3a524a"), false, &"painted_metal")
	map.sign_text("REGISTRAR", Vector3(6.20, 2.17, -13.63), 0.0, 0.0029, false, &"cream")
	map.sign_text("REGISTRATION\nROOM 104", Vector3(5.48, 1.55, -13.65), 0.0, 0.0020, false, &"dark")
	map.sign_text("FINAL EXAMS\nJUNE  8–12", Vector3(6.23, 1.54, -13.65), 0.0, 0.0020, false, &"dark")
	map.sign_text("LOST BOOK", Vector3(6.93, 1.54, -13.65), 0.0, 0.0020, false, &"dark")
	map.box("Academic west facade downspout", Vector3(-12.22, 3.18, -22.2), Vector3(0.15, 6.29, 0.13), Color("#686c65"), false, &"painted_metal")
	map.box("Academic downspout offset", Vector3(-12.32, 0.22, -22.2), Vector3(0.35, 0.36, 0.18), Color("#686c65"), false, &"painted_metal")
	# A pale limestone string course marks this building's stricter academic facade.
	map.box("Academic south limestone string course", Vector3(0, 3.16, -13.77), Vector3(23.7, 0.19, 0.16), Color("#b7aa91"), false, &"concrete")
	map.box("Academic north limestone string course", Vector3(0, 3.16, -32.17), Vector3(23.7, 0.19, 0.16), Color("#b7aa91"), false, &"concrete")


static func _staff_furniture(map) -> void:
	var wood := Color("#775b45")
	var green := Color("#647560")
	var rust := Color("#845141")
	var blue := Color("#5d727b")
	var steel := Color("#7d8179")

	Casework.desk(map, "Ground advising desk", Vector3(-10.39, 0, -26.89), Vector3(1.48, 0.75, 0.69), Casework.Desk.INSTITUTIONAL, PI)
	Casework.telephone(map, Vector3(-10.86, 0.75, -26.76), PI)
	Furniture.chair(map, "Ground advising work chair", Vector3(-10.39, 0.43, -27.60), Vector3(0.51, 0.86, 0.51), wood, green, PI)
	Furniture.chair(map, "Ground advising visitor chair", Vector3(-10.39, 0.43, -25.96), Vector3(0.52, 0.86, 0.52), wood, rust)

	Casework.desk(map, "Ground faculty writing desk", Vector3(-10.80, 0, -29.0), Vector3(1.65, 0.76, 0.73), Casework.Desk.FACULTY, PI)
	Casework.books(map, Vector3(-10.24, 0.76, -28.88), rust, 0.09)
	Furniture.faculty_chair(map, "Ground faculty chair", Vector3(-10.80, 0.43, -29.75), Vector3(0.52, 0.86, 0.52), wood, blue, PI)
	Casework.filing(map, "Ground faculty file cabinet", Vector3(-8.67, 0, -31.46), Vector3(0.62, 1.31, 0.59), steel, 1)

	Casework.desk(map, "Upper advising writing desk", Vector3(-10.74, 3.2, -23.05), Vector3(1.46, 0.75, 0.67), Casework.Desk.STUDENT, PI)
	Furniture.chair(map, "Upper advising work chair", Vector3(-10.74, 3.63, -23.70), Vector3(0.51, 0.86, 0.51), wood, rust, PI)
	Furniture.chair(map, "Upper advising visitor chair", Vector3(-10.38, 3.63, -22.24), Vector3(0.52, 0.86, 0.52), wood, green)
	Casework.shelf(map, "Upper advising reference books", Vector3(-11.55, 3.2, -21.37), Vector3(1.26, 1.29, 0.43), wood,
		[Color("#a98a5a"), rust, blue], PI / 2.0)

	Casework.desk(map, "North faculty desk", Vector3(-10.67, 3.2, -28.96), Vector3(1.58, 0.75, 0.72), Casework.Desk.INSTITUTIONAL, PI)
	Furniture.chair(map, "North faculty chair", Vector3(-10.67, 3.63, -29.71), Vector3(0.51, 0.86, 0.51), wood, blue, PI)
	Casework.filing(map, "North faculty file cabinet", Vector3(-8.67, 3.2, -31.49), Vector3(0.58, 1.29, 0.54), steel, 1)

	Casework.desk(map, "Faculty office desk", Vector3(9.8, 3.2, -17.8), Vector3(1.89, 0.76, 0.82), Casework.Desk.FACULTY)
	Casework.telephone(map, Vector3(9.11, 3.96, -17.96), 0.19)
	Casework.books(map, Vector3(9.52, 3.96, -17.69), green, 0.14)
	Furniture.faculty_chair(map, "Faculty office chair", Vector3(10.09, 3.63, -16.85), Vector3(0.55, 0.85, 0.53), wood, green)
	Casework.filing(map, "Faculty office filing cabinet", Vector3(11.39, 3.2, -15.80), Vector3(0.69, 1.48, 0.74), steel, 1, -PI / 2.0)
