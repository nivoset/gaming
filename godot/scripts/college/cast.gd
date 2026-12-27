extends RefCounted

const Auditorium := preload("res://scripts/college/auditorium_layout.gd")
const Guard := preload("res://scripts/guard.gd")
const GROUND := 0.035


static func build(mission, prank: bool) -> void:
	# Keep the entrance promenade open so the player can cross the quad either way.
	var security_route := [Vector3(0, GROUND, 18.5), Vector3(0, GROUND, 9), Vector3(0, GROUND, -11.5), Vector3(0, GROUND, 9)]
	if prank:
		security_route = [Vector3(0, GROUND, -11.5), Vector3(9.2, GROUND, -2), Vector3(9.2, GROUND, 8), Vector3(0, GROUND, 18.5)]
	_guard(mission, "Campus security", security_route, Color("#566c78"), Guard.Model.COLLINS).security = true

	var service_route := [Vector3(37, GROUND, -30), Vector3(18, GROUND, -35), Vector3(8, GROUND, -35), Vector3(18, GROUND, -35)]
	if prank:
		service_route = [Vector3(8, GROUND, -35), Vector3(37, GROUND, -30), Vector3(37, GROUND, -12), Vector3(37, GROUND, -30)]
	_guard(mission, "Service lane security", service_route, Color("#4d5e68"), Guard.Model.COLLINS).security = true

	var clerk_route := [Vector3(-7, GROUND, -13), Vector3(-7, GROUND, -11.5), Vector3(-10, GROUND, -11.5), Vector3(-7, GROUND, -13)]
	if prank:
		clerk_route = [Vector3(8, GROUND, -34), Vector3(10, GROUND, -34), Vector3(8, GROUND, -34)]
	var clerk_remark := "The records office is closed for the evening." if prank else "Today’s course list is posted inside the hall."
	var clerk := _visitor(mission, "Academic office clerk", clerk_route, Color("#94765b"), clerk_remark, Guard.Model.MARGARET)
	clerk.linger_at(0, Vector3(8, 0, -32) if prank else Vector3(-5.4, 0, -14), 3.7)
	var terrace_route := [Vector3(0, GROUND, -10), Vector3(9.2, GROUND, -10), Vector3(9.2, GROUND, 3.5), Vector3(9.2, GROUND, -10)]
	if prank:
		terrace_route = [Vector3(9.2, GROUND, -5.5), Vector3(9.2, GROUND, -10), Vector3(0, GROUND, -10), Vector3(0, GROUND, -5.5)]
	_visitor(mission, "Evening class student" if prank else "Faculty assistant", terrace_route, Color("#64736b"), "I’m taking the east walk past Academic Hall.", Guard.Model.HAROLD)

	var student_route := [Vector3(-4, GROUND, 17.2), Vector3(-9.2, GROUND, 17.2), Vector3(-9.2, GROUND, 9), Vector3(-16, GROUND, 9), Vector3(-9.2, GROUND, 9), Vector3(-9.2, GROUND, 17.2)]
	if prank:
		student_route.reverse()
	_visitor(mission, "Student heading home", student_route, Color("#738267"), "I’m cutting across the quad before heading back to residence.")
	_visitor(mission, "Library student", [Vector3(0, GROUND, -11.5), Vector3(-9.2, GROUND, -9.2), Vector3(-9.2, GROUND, 8), Vector3(0, GROUND, 18.5)], Color("#8a7186"), "The north terrace is quieter after classes.", Guard.Model.CONNIE)

	var usher_route := [Vector3(14, GROUND, 9), Vector3(16, GROUND, 9), Vector3(16, GROUND, 12), Vector3(14, GROUND, 9)]
	if prank:
		usher_route = [Vector3(14, GROUND, 9), Vector3(16, GROUND, 12), Vector3(16, GROUND, 9)]
	var usher := _visitor(mission, "Auditorium usher", usher_route, Color("#895e52"), "The foyer is open; please keep the center aisle clear.", Guard.Model.HAROLD)

	usher.linger_at(0, Vector3(11, 0, 9), 4.6 if prank else 2.8)
	var crew_route := [Vector3(27.0, GROUND, -12.6), Vector3(26.45, GROUND, -8.5),
		Vector3(26.45, Auditorium.STAGE_HEIGHT + GROUND, -3.4), Vector3(26.45, GROUND, -8.5)]
	if prank:
		crew_route.reverse()
	var manager := _guard(mission, "Stage manager", crew_route, Color("#657d83"), Guard.Model.CONNIE)
	manager.linger_at(1 if prank else 2, Vector3(26.5, 0, 5.5), 4.0)
	_guard(mission, "Records supervisor", [Vector3(5.0, 3.2, -29), Vector3(7.4, 3.2, -29), Vector3(7.9, 3.2, -26.3), Vector3(4.7, 3.2, -26.3)], Color("#7f6c60"), Guard.Model.MARGARET)

	var resident_route := [Vector3(-33, GROUND, 17.2), Vector3(-22, GROUND, 17.2), Vector3(-17, GROUND, 17.2), Vector3(-22, GROUND, 17.2)]
	if prank:
		resident_route = [Vector3(-17, GROUND, 17.2), Vector3(-22, GROUND, 17.2), Vector3(-33, GROUND, 17.2)]
	_visitor(mission, "Residence porter", resident_route, Color("#a08160"), "Residents can still come in through the south walk.", Guard.Model.MARGARET)


static func _guard(mission, label: String, points: Array, tint: Color, model) -> Guard:
	var person: Guard = mission._add_guard(label, PackedVector3Array(points), tint, model)
	person.use_baked_navigation = false
	return person


static func _visitor(mission, label: String, points: Array, tint: Color, remark: String, model := Guard.Model.CONNIE) -> Guard:
	var person: Guard = mission._add_visitor(label, PackedVector3Array(points), tint, remark, model)
	person.use_baked_navigation = false
	return person
