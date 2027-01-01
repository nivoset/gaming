extends RefCounted

const Guard := preload("res://scripts/guard.gd")
# Stay on the pavement past the parked cars and the recessed garage.
const WEST := Vector3(-35, 0, -4.98)
const EAST := Vector3(32.8, 0, -4.98)
const GARAGE_WEST := Vector3(2, 0, -5.8)
const GARAGE_EAST := Vector3(14, 0, -5.8)
const WEST_CARS := Vector3(-5, 0, -5.16)
const EAST_CARS := Vector3(19, 0, -5.16)
const DAY_COLLINS := [WEST, WEST_CARS, GARAGE_WEST, GARAGE_EAST, EAST_CARS, EAST,
	EAST_CARS, GARAGE_EAST, GARAGE_WEST, WEST_CARS]
const NIGHT_COLLINS := [EAST, Vector3(32.8, 0, 5.0), Vector3(-34.0, 0, 5.0),
	Vector3(-34.0, 0, -5.16), WEST_CARS, GARAGE_WEST, GARAGE_EAST, EAST_CARS]


static func build(mission, dark: bool) -> Guard:
	var collins := _guard(mission, "Officer Collins", NIGHT_COLLINS if dark else DAY_COLLINS)
	collins.security = true
	collins.street_search = Guard.OfficerSearch.new(mission.maplewood)
	# Keep the capsule clear of sub-centimetre floor contacts on the long pavement.
	collins.safe_margin = 0.01
	collins.rotation.y = 0.0 if dark else -PI * 0.5
	collins.linger_at(0, Vector3(25, 0, -3.5) if dark else Vector3(-42, 0, -13), 3.5)
	var landing := Vector3(24.8, 3.2, -12.0)
	var balcony := Vector3(24.8, 3.2, -9.5)
	var bedroom := Vector3(21.2, 3.2, -11.95)
	var hallway := Vector3(23.2, 3.2, -12.0)
	var margaret_route := [bedroom, hallway, landing, balcony, landing, hallway] if dark else [balcony, landing, hallway, bedroom, hallway, landing]
	var margaret := _guard(mission, "Margaret Whitmore", margaret_route, Color.TRANSPARENT, Guard.Model.MARGARET)
	margaret.linger_at(0 if dark else 3, Vector3(19.4, 3.2, -13.1), 6.5 if dark else 3.5)
	if not dark:
		margaret.pause_for_inspection(Vector3(26, 0, -5.0), 8.0)

	if dark:
		_guard(mission, "Viewing house caretaker", [Vector3(1.8, 0, 20.6), Vector3(1.8, 0, 18.7), Vector3(1.8, 0, 20.6), Vector3(1.25, 0, 22.2)], Color("#786246"), Guard.Model.HAROLD)
		_visitor(mission, "Evening walker", [Vector3(-32, 0, -5.0), Vector3(-17, 0, -5.0), Vector3(-8.8, 0, -5.0)], Color("#6e768c"), "The viewing ended before supper.")
		_visitor(mission, "Bennett resident", [Vector3(-2.4, 0, -22.05), Vector3(-2.4, 0, -19.85)], Color("#916b58"), "I locked up the garage for the night.", Guard.Model.HAROLD)
	else:
		var harold := _guard(mission, "Harold Bennett", [Vector3(7.8, 0, -9.25), Vector3(7.8, 0, -12.5), Vector3(7.8, 0, -16), Vector3(7.8, 0, -20.1), Vector3(6.05, 0, -20.1), Vector3(7.8, 0, -20.1), Vector3(7.8, 0, -16)], Color.TRANSPARENT, Guard.Model.HAROLD)
		harold.linger_at(1, Vector3(9.55, 0, -12.5), 6.0)
		harold.linger_at(3, Vector3(9.95, 0, -19.4), 3.25)
		var host := _guard(mission, "Viewing host", [Vector3(2.0, 0, 8.8), Vector3(2.0, 0, 11.55), Vector3(0.1, 0, 11.55), Vector3(2.0, 0, 11.55)], Color("#78514a"), Guard.Model.MARGARET)
		host.linger_at(0, Vector3(2.0, 0, 5.0), 4.0)
		host.linger_at(2, Vector3(-3.95, 0, 9.8), 3.0)
		var delivery := _visitor(mission, "Market delivery", [
			Vector3(-45.92, 0.035, -8.25), Vector3(-45.92, 0.035, -11.42), Vector3(-43.8, 0, -11.42),
			Vector3(-45.92, 0.035, -11.42)], Color("#8f7252"), "Harold keeps the garage bay open while he's working.", Guard.Model.HAROLD)
		delivery.linger_at(0, Vector3(-46.75, 0, -6.7), 4.0)
		delivery.linger_at(2, Vector3(-43.8, 0, -12.85), 6.0)
		_visitor(mission, "Viewing guest", [Vector3(-1.45, 0, 8.72), Vector3(-3.65, 0, 8.72)], Color("#596e78"), "We're welcome in the front rooms.")
		_visitor(mission, "Neighbor on the pavement", [Vector3(-18.5, 0, 5.08), Vector3(-12, 0, 5.08), Vector3(-5.6, 0, 5.08)], Color("#8a625e"), "The rear lane runs behind the houses.")
		var shopper := _visitor(mission, "Market customer", [
			Vector3(-39.3, 0.035, -11.32), Vector3(-39.3, 0, -8.38), Vector3(-37.5, 0, -8.38),
			Vector3(-39.3, 0, -8.38)], Color("#69774c"), "I'll take the morning paper too.")
		shopper.linger_at(0, Vector3(-39.15, 0, -12.8), 5.3)
		shopper.linger_at(2, Vector3(-37.5, 0, -9.8), 4.0)
	# Residents look back at the surface between chores. A substitute keeps
	# the room looking ordinary when they return.
	var reader := _visitor(mission, "Bennett reader", [Vector3(0.56, 0, -14.6), Vector3(0.56, 0, -9.18)],
		Color("#91534a"), "I still need number seven.")
	reader.linger_at(1, Vector3(2.63, 0.44, -9.88), 3.2)
	reader.linger_at(0, Vector3(2.7, 0, -17.0), 8.0)
	var cook := _visitor(mission, "Whitmore baker", [Vector3(19.6, 0, -16.6), Vector3(19.6, 0, -15.24)],
		Color("#758d7c"), "Where did I put that cake dome?")
	cook.linger_at(0, Vector3(18.5, 0, -17.5), 10.0)
	cook.linger_at(1, Vector3(19.04, 0.95, -14.12), 3.6)
	var agent := _visitor(mission, "Estate agent", [Vector3(-4.35, 3.2, 18.7), Vector3(-4.35, 3.2, 13.4)],
		Color("#785d44"), "The sample books are downstairs.", Guard.Model.HAROLD)
	agent.linger_at(0, Vector3(-5, 3.2, 20), 7.0)
	agent.linger_at(1, Vector3(-5.65, 3.95, 13), 3.0)
	return margaret


static func _guard(mission, label: String, points: Array, tint := Color.TRANSPARENT, model := Guard.Model.COLLINS) -> Guard:
	var guard: Guard = mission._add_guard(label, PackedVector3Array(points), tint, model)
	guard.use_baked_navigation = false
	guard.challenges_trespass = true
	return guard


static func _visitor(mission, label: String, points: Array, tint: Color, remark: String, model := Guard.Model.CONNIE) -> Guard:
	var person: Guard = mission._add_visitor(label, PackedVector3Array(points), tint, remark, model)
	person.use_baked_navigation = false
	if label in mission.maplewood.calls.RESIDENTS or label == "Bennett resident":
		person.challenges_trespass = true
		person.notice_confirmed.connect(mission._confirm_notice.bind(person))
		person.attention_drawn.connect(mission._share_attention)
	return person
