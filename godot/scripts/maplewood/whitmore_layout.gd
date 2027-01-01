extends RefCounted


static func build(map) -> void:
	var siding := Color("#bc8069")
	var interior := Color("#d2bc9b")
	var floor := Color("#826347")
	var roof := Color("#67443b")
	var cream := Color("#e4cfad")
	map.box("Whitmore ground floor", Vector3(22.5, -0.11, -15.5), Vector3(9.0, 0.24, 9.0), floor)
	map.wall("Whitmore street wall", Vector3(22.5, 1.6, -11.0), Vector3(9.0, 3.2, 0.22), siding,
		[Rect2(18.8, 1.0, 1.5, 1.3), Rect2(21.0, 0, 1.1, 2.1), Rect2(23.1, 0.975, 2.2, 1.35)], 1)
	map.window("Whitmore sitting room window", Vector3(19.55, 1.65, -11.0), Vector3(1.5, 1.3, 0.16))
	map.window("Whitmore hall street window", Vector3(24.2, 1.65, -11.0), Vector3(2.2, 1.35, 0.16))
	map.door("whitmore_front", Vector3(21.55, 1.05, -11.0), Vector3(1.1, 2.1, 0.16), true, false)
	map.wall("Whitmore west wall", Vector3(18.0, 1.6, -15.5), Vector3(0.22, 3.2, 9.0), siding,
		[Rect2(-16.90, 0.0, 1.18, 2.1)], -1)
	map.door("whitmore_garden", Vector3(18.0, 1.05, -16.31), Vector3(0.16, 2.1, 1.18), false, false)
	map.wall("Whitmore east wall", Vector3(27.0, 1.6, -15.5), Vector3(0.22, 3.2, 9.0), siding,
		[Rect2(-16.55, 0.0, 1.1, 2.1)])
	map.door("whitmore_kitchen_rear", Vector3(27.0, 1.05, -16.0), Vector3(0.16, 2.1, 1.1), true, true)
	map.wall("Whitmore rear wall", Vector3(22.5, 1.6, -20.0), Vector3(9.0, 3.2, 0.22), siding,
		[Rect2(20.55, 1.05, 1.3, 1.2), Rect2(23.45, 0, 1.1, 2.1)])
	map.window("Whitmore rear kitchen window", Vector3(21.2, 1.65, -20.0), Vector3(1.3, 1.2, 0.16))
	map.door("whitmore_rear_exit", Vector3(24.0, 1.05, -20.0), Vector3(1.1, 2.1, 0.16), true, true)
	map.wall("Whitmore sitting room divider", Vector3(21.0, 1.5, -15.85), Vector3(0.18, 3.0, 7.8), interior,
		[Rect2(-16.8, 0.0, 1.6, 2.2), Rect2(-12.0, 0.0, 1.0, 2.2)])
	map.box("Whitmore stair screen", Vector3(25.08, 1.48, -14.35), Vector3(0.16, 2.96, 2.7), interior)
	map.house_stair("Whitmore east stair", Vector3(25.9, 0.01, -13.0), Vector3(25.9, 3.2, -17.0), 1.35, floor)
	map.box("Whitmore upper floor west", Vector3(21.55, 3.08, -15.5), Vector3(7.1, 0.24, 9.0), floor)
	map.box("Whitmore upper floor east strip", Vector3(26.86, 3.08, -15.5), Vector3(0.28, 0.24, 9.0), floor)
	map.box("Whitmore upper floor east front", Vector3(25.95, 3.08, -12.0), Vector3(1.7, 0.24, 2.0), floor)
	map.box("Whitmore upper floor east rear", Vector3(25.95, 3.08, -18.50), Vector3(1.7, 0.24, 3.0), floor)
	map.box("Whitmore stair side rail", Vector3(25.045, 3.68, -15.0), Vector3(0.11, 0.96, 4.0), cream)
	map.box("Whitmore stair foot rail", Vector3(25.9, 3.68, -12.94), Vector3(1.68, 0.96, 0.12), cream)
	map.wall("Whitmore upper street wall", Vector3(22.5, 4.8, -11.0), Vector3(9.0, 3.2, 0.22), siding,
		[Rect2(20.2, 4.175, 1.2, 1.35), Rect2(24.22, 3.2, 1.16, 2.1)], 1)
	map.window("Margaret bedroom street window", Vector3(20.8, 4.85, -11.0), Vector3(1.2, 1.35, 0.16))
	map.door("whitmore_balcony", Vector3(24.8, 4.25, -11.0), Vector3(1.16, 2.1, 0.16), true, true)
	map.box("Whitmore upper west wall", Vector3(18.0, 4.8, -15.5), Vector3(0.22, 3.2, 9.0), siding)
	map.box("Whitmore upper east wall", Vector3(27.0, 4.8, -15.5), Vector3(0.22, 3.2, 9.0), siding)
	map.wall("Whitmore upper rear wall", Vector3(22.5, 4.8, -20.0), Vector3(9.0, 3.2, 0.22), siding,
		[Rect2(23.25, 4.2, 1.5, 1.3)])
	map.window("Whitmore upstairs lane window", Vector3(24.0, 4.85, -20.0), Vector3(1.5, 1.3, 0.16))
	map.wall("Margaret room partition", Vector3(22.0, 4.8, -14.55), Vector3(0.18, 3.2, 7.1), interior,
		[Rect2(-12.68, 3.2, 1.32, 2.10)])
	map.door("whitmore_margaret_room", Vector3(22.0, 4.25, -12.02), Vector3(0.14, 2.1, 1.32), true, true)
	map.box("Whitmore balcony deck", Vector3(24.8, 3.08, -9.8), Vector3(4.2, 0.24, 2.4), floor)
	map.box("Whitmore balcony parapet", Vector3(24.8, 3.65, -8.62), Vector3(4.2, 0.90, 0.16), cream)
	for x in [22.8, 26.8]:
		map.box("Whitmore balcony return", Vector3(x, 3.65, -9.8), Vector3(0.16, 0.9, 2.4), cream)
	map.box("Whitmore porch", Vector3(22.3, -0.06, -9.9), Vector3(3.0, 0.12, 2.2), floor)
	for x in [20.8, 23.8, 26.75]:
		map.box("Whitmore veranda post", Vector3(x, 1.5, -8.9), Vector3(0.16, 3.0, 0.16), cream)
	map.box("Whitmore roof cap", Vector3(22.5, 6.47, -15.5), Vector3(9.5, 0.24, 9.5), roof)
	map.gable("Whitmore shingle roof", Vector3(22.5, 6.57, -15.5), 9.5, 9.5, 2.0, roof)
