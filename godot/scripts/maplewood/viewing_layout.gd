extends RefCounted

## No. 05: public showroom with a screened, open stair and private rooms above.
static func build(map) -> void:
	var wall := Color(0.78, 0.74, 0.66)
	var floor := Color(0.68, 0.62, 0.51)
	var upper_floor := Color(0.72, 0.68, 0.59)
	var stair_color := Color(0.43, 0.34, 0.25)
	# Ground footprint: x=-8.6..5.7, z=7.8..21.4.
	map.box("Viewing ground floor", Vector3(-1.45, -0.12, 14.6), Vector3(14.3, 0.24, 13.6), floor)
	# Split upper deck leaves a true stairwell void x=-1.2..2.2, z=12.1..16.5.
	map.box("Viewing upper floor west", Vector3(-5.0, 3.08, 14.6), Vector3(7.2, 0.24, 13.6), upper_floor)
	map.box("Viewing upper floor east", Vector3(3.95, 3.08, 14.6), Vector3(3.5, 0.24, 13.6), upper_floor)
	map.box("Viewing upper floor front", Vector3(0.5, 3.08, 9.95), Vector3(3.4, 0.24, 4.3), upper_floor)
	map.box("Viewing upper floor rear", Vector3(0.5, 3.08, 18.95), Vector3(3.4, 0.24, 4.9), upper_floor)
	# Street front retains the centered door at x=2, with a matching clear opening.
	map.wall("Viewing front wall", Vector3(-1.45, 1.55, 7.8), Vector3(14.3, 3.1, 0.32), wall, [Rect2(1.45, 0.0, 1.1, 2.1), Rect2(-7.15, 0.55, 5.9, 1.8)], -1)
	map.window("Showroom front window", Vector3(-4.2, 1.45, 7.8), Vector3(5.9, 1.8, 0.12))
	map.door("viewing_front", Vector3(2.0, 1.05, 7.8), Vector3(1.1, 2.1, 0.18), true, false, false, true)
	map.wall("West exterior wall", Vector3(-8.6, 1.55, 14.6), Vector3(0.32, 3.1, 13.6), wall, [], -1)
	# East side service door connects the public/east passage to the exterior.
	map.wall("East exterior wall", Vector3(5.7, 1.55, 14.6), Vector3(0.32, 3.1, 13.6), wall, [Rect2(17.0, 0.0, 1.0, 2.1)])
	map.door("viewing_side_service", Vector3(5.7, 1.05, 17.5), Vector3(0.18, 2.1, 1.0), false, true, false, false)
	map.wall("Viewing rear wall", Vector3(-1.45, 1.55, 21.4), Vector3(14.3, 3.1, 0.32), wall, [Rect2(0.7, 0.0, 1.1, 2.1)])
	map.door("viewing_rear_kitchen", Vector3(1.25, 1.05, 21.4), Vector3(1.1, 2.1, 0.18), true, true)
	# Front showroom threshold and rear hall divider; both leave the stair approach open.
	map.wall("Showroom west return", Vector3(-2.3, 1.55, 13.2), Vector3(0.28, 3.1, 3.1), wall, [])
	map.box("Showroom stair screen", Vector3(-0.49, 1.52, 13.5), Vector3(0.18, 3.04, 3.4), wall)
	map.wall("Hall rear partition", Vector3(-1.45, 1.55, 15.0), Vector3(14.3, 3.1, 0.28), wall, [Rect2(-1.2, 0.0, 3.4, 3.1), Rect2(3.73, 0.0, 1.2, 2.15)])
	# Kitchen/service divider has an exact opening for its door leaf.
	map.wall("Kitchen service partition", Vector3(-0.2, 1.55, 18.1), Vector3(10.0, 3.1, 0.28), wall, [Rect2(-0.5, 0.0, 1.0, 2.1)])
	map.door("viewing_kitchen_service", Vector3(0.0, 1.05, 18.1), Vector3(1.0, 2.1, 0.18), true, true)
	# Rails flank the genuine void; stair runs north-south to the landing at z=12.1.
	map.box("Upper stair rail west", Vector3(-1.25, 3.72, 14.3), Vector3(0.12, 1.04, 4.4), wall)
	map.box("Upper stair rail east", Vector3(2.25, 3.72, 14.3), Vector3(0.12, 1.04, 4.4), wall)
	map.box("Upper stair rail rear", Vector3(0.5, 3.72, 16.55), Vector3(3.4, 1.04, 0.12), wall)
	map.house_stair("Viewing main stair", Vector3(0.45, 0.0, 16.5), Vector3(0.45, 3.2, 12.1), 1.25, stair_color)
	# Close the two unguarded gaps at the head of the flight.
	for x in [-0.72, 1.68]:
		map.box("Landing return", Vector3(x, 3.72, 12.10), Vector3(1.06, 1.04, 0.12), wall)
	# Upper enclosure walls include aligned doors at the exact existing coordinates.
	map.wall("Upper west exterior wall", Vector3(-8.6, 4.75, 14.6), Vector3(0.32, 3.1, 13.6), wall, [])
	map.wall("Upper east exterior wall", Vector3(5.7, 4.75, 14.6), Vector3(0.32, 3.1, 13.6), wall, [])
	map.wall("Upper front exterior wall", Vector3(-1.45, 4.75, 7.8), Vector3(14.3, 3.1, 0.32), wall,
		[Rect2(-6.3, 4.17, 1.5, 1.4), Rect2(-0.12, 4.17, 1.5, 1.4), Rect2(3.2, 4.17, 1.5, 1.4)], -1)
	for x in [-5.55, 0.63, 3.95]:
		map.window("Viewing upper street window", Vector3(x, 4.87, 7.8), Vector3(1.5, 1.4, 0.16))
	map.wall("Upper rear exterior wall", Vector3(-1.45, 4.75, 21.4), Vector3(14.3, 3.1, 0.32), wall,
		[Rect2(-7.12, 3.2, 1.16, 2.10)], 1)
	map.door("viewing_upper_service", Vector3(-6.54, 4.25, 21.4), Vector3(1.16, 2.1, 0.18), false, false)
	map.wall("Upper west room partition", Vector3(-3.0, 4.75, 14.6), Vector3(0.24, 3.1, 13.6), wall, [Rect2(10.6, 3.2, 1.0, 2.0)])
	map.wall("Upper east domestic partition", Vector3(3.0, 4.75, 14.6), Vector3(0.24, 3.1, 13.6), wall, [Rect2(10.6, 3.2, 1.0, 2.1)])
	map.wall("Upper bath partition", Vector3(4.35, 4.75, 17.3), Vector3(2.7, 3.1, 0.24), wall, [Rect2(4.06, 3.2, 0.95, 2.1)])
	map.door("viewing_office", Vector3(-3.0, 4.2, 11.1), Vector3(0.18, 2.0, 1.0), true, true)
	map.door("viewing_bedroom", Vector3(3.0, 4.25, 11.1), Vector3(0.18, 2.1, 1.0), true, true)
	map.door("viewing_bath", Vector3(4.535, 4.25, 17.3), Vector3(0.95, 2.1, 0.16), false, false)
	var roof := Color("#52685a")
	map.box("Viewing house cap", Vector3(-1.45, 6.36, 14.6), Vector3(14.65, 0.22, 13.95), roof)
	map.gable("Viewing upper roof", Vector3(-1.45, 6.46, 14.6), 14.65, 13.95, 2.25, roof)
	_service_stair(map)


static func _service_stair(map) -> void:
	var concrete := Color("#89877a")
	var iron := Color("#434c44")
	var lower := Vector3(0.10, 0.015, 22.60)
	var upper := Vector3(-5.88, 3.20, 22.60)
	map.box("Upper office service landing", Vector3(-6.66, 3.09, 22.36), Vector3(1.58, 0.22, 1.81), concrete)
	map.box("Upper office landing rear rail", Vector3(-6.66, 3.67, 23.23), Vector3(1.58, 0.94, 0.07), iron)
	map.box("Upper office landing west rail", Vector3(-7.42, 3.67, 22.36), Vector3(0.07, 0.94, 1.81), iron)
	for x: float in [-7.26, -6.04]:
		map.box("Office landing support", Vector3(x, 1.51, 22.92), Vector3(0.12, 3.02, 0.12), iron)
	map.stair("Rear office stair", lower, upper, 1.26, concrete, &"concrete", Color("#c7b994"))
	var rise := upper.y - lower.y
	var run := lower.x - upper.x
	var slope := atan2(-rise, run)
	var length := Vector2(run, rise).length()
	for side: float in [-1.0, 1.0]:
		var edge := Vector3(0.0, 0.0, side * 0.63)
		var center := (lower + upper) * 0.5 + edge
		var rail: StaticBody3D = map.box("Office stair handrail", center + Vector3.UP * 0.90,
			Vector3(length, 0.075, 0.060), iron)
		rail.rotation.z = slope
		var stringer: StaticBody3D = map.box("Office stair stringer", center - Vector3.UP * 0.105,
			Vector3(length, 0.235, 0.080), iron)
		stringer.rotation.z = slope
		for peg in range(12):
			var at := lower.lerp(upper, float(peg) / 11.0) + edge
			map.box("Office stair baluster", at + Vector3.UP * 0.46, Vector3(0.055, 0.92, 0.055), iron)
	map.box("Rear office stair foot pad", Vector3(0.10, 0.008, 23.72), Vector3(1.25, 0.016, 1.38), concrete, false)
