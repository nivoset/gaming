extends RefCounted

const Guard := preload("res://scripts/guard.gd")
const DAY_COLLINS := [Vector3(-35, 0, -4.98), Vector3(32.8, 0, -4.98)]
const NIGHT_COLLINS := [Vector3(32.8, 0, -4.98), Vector3(32.8, 0, 5.0), Vector3(-34.0, 0, 5.0), Vector3(-34.0, 0, -4.98)]


static func build(mission, dark: bool) -> Guard:
	var collins := _guard(mission, "Officer Collins", NIGHT_COLLINS if dark else DAY_COLLINS)
	collins.rotation.y = 0.0 if dark else -PI * 0.5
	var landing := Vector3(24.8, 3.2, -12.0)
	var balcony := Vector3(24.8, 3.2, -9.5)
	var bedroom := Vector3(21.2, 3.2, -11.95)
	var hallway := Vector3(23.2, 3.2, -12.0)
	var margaret_route := [bedroom, hallway, landing, balcony, landing, hallway] if dark else [balcony, landing, hallway, bedroom, hallway, landing]
	var margaret := _guard(mission, "Margaret Whitmore", margaret_route, Color.TRANSPARENT, Guard.Model.MARGARET)
	if not dark:
		margaret.pause_for_inspection(Vector3(26, 0, -5.0), 8.0)

	if dark:
		_guard(mission, "Viewing house caretaker", [Vector3(1.8, 0, 20.6), Vector3(1.8, 0, 18.7), Vector3(1.8, 0, 20.6), Vector3(1.25, 0, 22.2)], Color("#786246"), Guard.Model.HAROLD)
		_visitor(mission, "Evening walker", [Vector3(-32, 0, -5.0), Vector3(-17, 0, -5.0), Vector3(-8.8, 0, -5.0)], Color("#6e768c"), "The viewing ended before supper.")
		_visitor(mission, "Bennett resident", [Vector3(-2.4, 0, -22.05), Vector3(-2.4, 0, -19.85)], Color("#916b58"), "I locked up the garage for the night.", Guard.Model.HAROLD)
	else:
		_guard(mission, "Harold Bennett", [Vector3(7.8, 0, -7.3), Vector3(7.8, 0, -16), Vector3(7.8, 0, -20.1), Vector3(6.05, 0, -20.1), Vector3(7.8, 0, -20.1), Vector3(7.8, 0, -16)], Color.TRANSPARENT, Guard.Model.HAROLD)
		_guard(mission, "Viewing host", [Vector3(2.0, 0, 8.8), Vector3(2.0, 0, 11.55), Vector3(0.1, 0, 11.55), Vector3(2.0, 0, 11.55)], Color("#78514a"), Guard.Model.MARGARET)
		_visitor(mission, "Market delivery", [Vector3(-47.8, 0, -5.05), Vector3(-38, 0, -5.05), Vector3(-40.0, 0, -5.05)], Color("#8f7252"), "Harold keeps the garage bay open while he's working.", Guard.Model.HAROLD)
		_visitor(mission, "Viewing guest", [Vector3(-1.45, 0, 8.72), Vector3(-3.65, 0, 8.72)], Color("#596e78"), "We're welcome in the front rooms.")
		_visitor(mission, "Neighbor on the pavement", [Vector3(-18.5, 0, 5.08), Vector3(-12, 0, 5.08), Vector3(-5.6, 0, 5.08)], Color("#8a625e"), "The rear lane runs behind the houses.")
		_visitor(mission, "Market customer", [Vector3(-33, 0, -5.05), Vector3(-22.5, 0, -5.05)], Color("#69774c"), "")
	return margaret


static func _guard(mission, label: String, points: Array, tint := Color.TRANSPARENT, model := Guard.Model.COLLINS) -> Guard:
	var guard: Guard = mission._add_guard(label, PackedVector3Array(points), tint, model)
	guard.use_baked_navigation = false
	return guard


static func _visitor(mission, label: String, points: Array, tint: Color, remark: String, model := Guard.Model.CONNIE) -> void:
	var person: Guard = mission._add_visitor(label, PackedVector3Array(points), tint, remark, model)
	person.use_baked_navigation = false
