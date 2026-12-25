extends RefCounted

const Trim := preload("res://scripts/college/stair_trim.gd")
const WINDOW_NAME := "Residence room window"
const WALL_FINISH := &"matte_plaster"

## West dorm blockout. Ground is y=0; upper walking surface is y=3.2.
static func build(map) -> void:
	var wall_color := Color("#a99b85")
	var floor_color := Color("#766c60")
	var upper_color := Color("#83786a")
	var roof_color := Color("#4e5b60")
	var stair_color := Color("#55483b")
	# Footprint x=-30..-12, z=-9..15. Leave a clear lounge approach at (-19,0,8).
	map.box("West dorm ground floor", Vector3(-21.0, -0.14, 3.0), Vector3(18.0, 0.28, 24.0), floor_color, true, &"linoleum")
	# Upper slab is split around the stairwell, x=-28.2..-25.8, z=-2..5.
	map.slab_with_ceiling("West dorm upper west slab", Vector3(-29.1, 3.08, 3.0), Vector3(1.8, 0.24, 24.0), upper_color, &"linoleum")
	map.slab_with_ceiling("West dorm upper east slab", Vector3(-18.9, 3.08, 3.0), Vector3(13.8, 0.24, 24.0), upper_color, &"linoleum")
	map.slab_with_ceiling("West dorm upper north slab", Vector3(-27.0, 3.08, -5.5), Vector3(2.4, 0.24, 7.0), upper_color, &"linoleum")
	map.slab_with_ceiling("West dorm upper south slab", Vector3(-27.0, 3.08, 10.0), Vector3(2.4, 0.24, 10.0), upper_color, &"linoleum")
	# Ground perimeter. Openings exactly match both entry leaves.
	map.facade("West dorm east wall", Vector3(-12.0, 1.55, 3.0), Vector3(0.30, 3.1, 24.0), wall_color,
		[Rect2(8.1, 0.0, 1.8, 2.1)], {
			Rect2(-5.9, 0.95, 1.8, 1.4): "", Rect2(0.85, 0.95, 1.8, 1.4): "", Rect2(11.9, 0.95, 1.8, 1.4): ""
		}, Vector3.RIGHT, WALL_FINISH)
	map.door("dorm_front", Vector3(-12.0, 1.05, 9.0), Vector3(0.18, 2.1, 1.8), true, true)
	map.facade("West dorm west wall", Vector3(-30.0, 1.55, 3.0), Vector3(0.30, 3.1, 24.0), wall_color,
		[], {Rect2(-5.9, 1.8, 1.8, 0.65): "", Rect2(11.5, 0.95, 1.8, 1.4): ""}, Vector3.LEFT, WALL_FINISH)
	map.wall("West dorm north wall", Vector3(-21.0, 1.55, -9.0), Vector3(18.0, 3.1, 0.30), wall_color,
		[Rect2(-21.9, 0.0, 1.8, 2.1)], 0, WALL_FINISH)
	map.door("dorm_side", Vector3(-21.0, 1.05, -9.0), Vector3(1.8, 2.1, 0.18), true, true)
	map.facade("West dorm south wall", Vector3(-21.0, 1.55, 15.0), Vector3(18.0, 3.1, 0.30), wall_color,
		[], {Rect2(-23.6, 0.95, 1.8, 1.4): "", Rect2(-20.1, 0.95, 1.8, 1.4): ""}, Vector3.BACK, WALL_FINISH)
	# A clear double-ended corridor links the east entry to the north side exit.
	# The common room has entries from the vestibule and the north corridor.
	map.wall("Dorm common room north wall", Vector3(-20.5, 1.5, 5.8), Vector3(7.0, 3.0, 0.22), wall_color,
		[Rect2(-21.7, 0.0, 1.4, 2.1)], 0, WALL_FINISH)
	map.door("dorm_common_room", Vector3(-21.0, 1.05, 5.8), Vector3(1.4, 2.1, 0.18), true, true)
	map.box("Dorm common room west wall", Vector3(-24.0, 1.5, 10.4), Vector3(0.22, 3.0, 9.2), wall_color, true, WALL_FINISH)
	map.wall("Dorm common room east wall", Vector3(-17.0, 1.5, 10.4), Vector3(0.22, 3.0, 9.2), wall_color,
		[Rect2(8.25, 0.0, 1.7, 2.1)], 0, WALL_FINISH)
	map.door("dorm_common_room_entry", Vector3(-17.0, 1.05, 9.1), Vector3(0.18, 2.1, 1.7), true, true)
	# Enclosed laundry and washroom occupy the west end, with a corridor door.
	map.wall("Dorm laundry east wall", Vector3(-24.5, 1.5, -2.0), Vector3(0.22, 3.0, 13.2), wall_color,
		[Rect2(-4.6, 0.0, 1.2, 2.1)], 0, WALL_FINISH)
	map.door("dorm_laundry", Vector3(-24.5, 1.05, -4.0), Vector3(0.18, 2.1, 1.2), true, true)
	map.box("Dorm laundry south wall", Vector3(-27.25, 1.5, -8.5), Vector3(5.5, 3.0, 0.22), wall_color, true, WALL_FINISH)
	map.wall("Dorm washroom divider", Vector3(-28.65, 1.5, -2.0), Vector3(0.22, 3.0, 13.0), wall_color,
		[Rect2(-0.6, 0.0, 1.2, 2.1)], 0, WALL_FINISH)
	map.door("dorm_washroom", Vector3(-28.65, 1.05, 0.0), Vector3(0.18, 2.1, 1.2), true, true)
	# Entry vestibule gives the exterior door a short, unobstructed interior approach.
	map.box("Dorm vestibule north return", Vector3(-13.3, 1.5, 10.35), Vector3(2.6, 3.0, 0.22), wall_color, true, WALL_FINISH)
	map.box("Dorm vestibule south return", Vector3(-13.3, 1.5, 7.65), Vector3(2.6, 3.0, 0.22), wall_color, true, WALL_FINISH)
	map.door("dorm_vestibule_inner", Vector3(-14.6, 1.05, 9.0), Vector3(0.18, 2.1, 1.4), true, true)
	# Landing at z=5; stair rises from z=-2 within the reserved void.
	map.stair_with_handrails("West dorm stair", Vector3(-27.0, 0.0, -2.0), Vector3(-27.0, 3.2, 5.0), 1.2, stair_color, &"oak")
	Trim.soffit(map, "Residence closed timber stair carriage", Vector3(-27.0, 0.0, -2.0),
		Vector3(-27.0, 3.2, 5.0), 1.19, stair_color, &"oak")
	Trim.residence_store(map, wall_color)
	for x: float in [-28.22, -25.78]:
		Trim.guard(map, "Residence stair paneled guard", Vector3(x, 3.2, 1.47), 7.06, 1.04, PI / 2.0,
			Trim.Style.RESIDENCE, 6)
	Trim.guard(map, "Residence stair end wall", Vector3(-27.0, 3.2, -2.03), 2.54, 1.04, 0.0,
		Trim.Style.RESIDENCE, 3)
	# Door leaves at the two stairwell landings stay clear of the stair run.
	map.door("dorm_stair_ground_door", Vector3(-27.0, 1.05, -2.75), Vector3(1.2, 2.1, 0.18), true, true)
	map.door("dorm_stair_upper_door", Vector3(-27.0, 4.25, 5.75), Vector3(1.2, 2.1, 0.18), true, true)
	map.wall("Residence stair head partition", Vector3(-27.4, 4.75, 5.75), Vector3(5.2, 3.10, 0.22), wall_color,
		[Rect2(-27.6, 3.2, 1.2, 2.1)], 0, WALL_FINISH)
	Trim.portal(map, "Residence upper stair millwork", Vector3(-27.0, 3.2, 5.75), 1.2, 2.1, Trim.Style.RESIDENCE)
	# Upper enclosure and three private rooms; ceilings close the second story.
	map.facade("West dorm upper east wall", Vector3(-12.0, 4.75, 3.0), Vector3(0.30, 3.1, 24.0), wall_color,
		[], {
			Rect2(-5.9, 4.05, 1.8, 2.08): "", Rect2(0.85, 4.05, 1.8, 2.08): "", Rect2(8.1, 4.05, 1.8, 2.08): "",
			Rect2(11.9, 4.05, 1.8, 2.08): WINDOW_NAME
		}, Vector3.RIGHT, WALL_FINISH)
	map.facade("West dorm upper west wall", Vector3(-30.0, 4.75, 3.0), Vector3(0.30, 3.1, 24.0), wall_color,
		[], {
			Rect2(-5.9, 4.05, 1.8, 2.08): "", Rect2(5.8, 4.05, 1.8, 2.08): "", Rect2(11.5, 4.05, 1.8, 2.08): ""
		}, Vector3.LEFT, WALL_FINISH)
	map.facade("West dorm upper north wall", Vector3(-21.0, 4.75, -9.0), Vector3(18.0, 3.1, 0.30), wall_color,
		[], {Rect2(-28.4, 4.05, 1.8, 2.08): "", Rect2(-18.1, 4.05, 1.8, 2.08): ""}, Vector3.FORWARD, WALL_FINISH)
	map.facade("West dorm upper south wall", Vector3(-21.0, 4.75, 15.0), Vector3(18.0, 3.1, 0.30), wall_color,
		[], {Rect2(-28.4, 4.05, 1.8, 2.08): "", Rect2(-18.1, 4.05, 1.8, 2.08): ""}, Vector3.BACK, WALL_FINISH)
	map.wall("West dorm upper corridor west", Vector3(-24.8, 4.75, 3.0), Vector3(0.22, 3.1, 24.0), wall_color,
		[Rect2(-5.0, 3.2, 1.2, 2.1), Rect2(5.8, 3.2, 1.4, 2.1), Rect2(10.1, 3.2, 1.2, 2.1)], 0, WALL_FINISH)
	map.door("dorm_west_room", Vector3(-24.8, 4.25, -4.4), Vector3(0.18, 2.1, 1.2), true, false)
	map.door("dorm_corridor_stair", Vector3(-24.8, 4.25, 6.5), Vector3(0.18, 2.1, 1.4), true, true)
	map.door("dorm_south_room", Vector3(-24.8, 4.25, 10.7), Vector3(0.18, 2.1, 1.2), false, false)
	map.box("Dorm stair landing room divider", Vector3(-27.4, 4.75, 8.6), Vector3(5.2, 3.1, 0.22), wall_color, true, WALL_FINISH)
	map.wall("West dorm upper corridor east", Vector3(-21.8, 4.75, 3.0), Vector3(0.22, 3.1, 24.0), wall_color,
		[Rect2(-4.8, 3.2, 1.2, 2.1), Rect2(3.6, 3.2, 1.2, 2.1), Rect2(11.0, 3.2, 1.2, 2.1)], 0, WALL_FINISH)
	for z in [-4.2, 4.2, 11.6]:
		map.door("dorm_east_room_" + str(roundi(z + 5.0)), Vector3(-21.8, 4.25, z), Vector3(0.18, 2.1, 1.2), false, false)
	for z in [-1.8, 7.8]:
		map.box("Dorm upper room divider", Vector3(-16.9, 4.75, z), Vector3(9.8, 3.1, 0.22), wall_color, true, WALL_FINISH)
	map.slab_with_ceiling("West dorm upper ceiling", Vector3(-21.0, 6.38, 3.0), Vector3(18.0, 0.24, 24.0), roof_color, &"concrete")
	map.box("Residence entry canopy", Vector3(-11.35, 2.55, 9), Vector3(1.8, 0.18, 3.5), roof_color, false)
	map.box("Residence fascia", Vector3(-11.06, 2.77, 9), Vector3(0.15, 0.42, 3.3), roof_color, false)
	map.sign_text("RESIDENCE", Vector3(-10.97, 2.77, 9), PI / 2.0, 0.007, false, &"cream")
