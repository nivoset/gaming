class_name LedgerMission
extends Node3D

const Player := preload("res://scripts/player.gd")
const Guard := preload("res://scripts/guard.gd")
const ConservatoryGrounds := preload("res://scripts/conservatory_grounds.gd")

signal extracted

enum Job { GALLERY, CONSERVATORY }
enum Interaction {
	PRIMARY, EXIT, VALVE, OPTIONAL, RECEPTION, FOYER_DOOR,
	INVITATION, SHIFT_TAG, DELIVERY_DOOR, EXHIBIT_KEY, CASE_RELEASE
}

const TITLES := ["The Museum Gallery", "The Conservatory"]
const TARGETS := ["Glass Moth", "Moon Orchid"]
const ROUTES := [["Service route", "Skylight route"], ["Arrival drive", "Garden road"]]
const BRIEFINGS := [
	"Recover the Glass Moth and extract through the south gate. A pressure sensor surrounds the display.",
	"Recover the Moon Orchid and leave from the south gate. Listen to guests, check in, or watch for staff opening a door. The collection is staff only, and the orchid case is sealed."
]
const ROUTE_NOTES := [
	["Enter from the west service side.", "Enter at the north landing using one silk line."],
	["Start at the south driveway facing the public terrace.", "Start on the west road with a view of the delivery court."]
]
const WALKWAY := Rect2(-1.5, -5.5, 5.0, 11.0)
const MIST_REACH := Rect2(-1.5, -4.5, 7.0, 9.0)
const SOLID_WORLD := 1
const ADMISSION_HOLD := 4.5
const CASE_RELEASE_WINDOW := 18.0

var job: Job
var route: int
var player: Player
var coins := 3
var silk_lines := 1
var elapsed := 0.0
var primary_secured := false
var optional_secured := false
var sensor_triggered := false
var valve_used := false
var has_invitation := false
var knows_society := false
var visitor_pass := false
var foyer_open := false
var has_shift_tag := false
var delivery_open := false
var has_exhibit_key := false
var case_release_until := 0.0
var notice := ""
var events: Array[String] = []
var prompt := ""

var _guards: Array[Guard] = []
var _visitors: Array[Guard] = []
var _interactables: Array[StaticBody3D] = []
var _message := ""
var _message_until := 0.0
var _interact_requested := false
var _coin_requested := false
var _mist: MeshInstance3D
var _walkway: MeshInstance3D
var _target_display: Node3D
var _case_cover: Node3D
var _foyer_door: StaticBody3D
var _delivery_door: StaticBody3D
var _usher: Guard
var _groundskeeper: Guard
var _society_member: Guard
var _listening_time := 0.0
var _admission_until := 0.0
var _delivery_until := 0.0

var _floor := _material(Color("#293740"))
var _wall := _material(Color("#536067"))
var _trim := _material(Color("#8e704c"))
var _gold := _material(Color("#dbad53"))
var _cool := _material(Color("#4d9095"))
var _danger := _material(Color("#934f43"))
var _plant := _material(Color("#537356"))
var _secured := _material(Color("#70a87a"))


func _ready() -> void:
	_build_world()
	player = Player.new()
	player.name = "Burglar"
	if job == Job.CONSERVATORY:
		player.position = Vector3(-23.7, 0.04, 49.0) if route == 1 else Vector3(0, 0.04, 52.0)
	elif route == 1:
		player.position = Vector3(1.0, 0.04, -13.0)
		player.rotation.y = PI
	else:
		player.position = Vector3(-11, 0.04, 13.0)
		player.rotation_degrees.y = -24.0
	player.footstep.connect(_hear_footstep)
	add_child(player)

	_log("Attempt started • " + ROUTES[job][route])
	if job == Job.GALLERY and route == 1:
		silk_lines -= 1
		_log("Silk line used to reach the skylight landing")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_interact_requested = true
	elif event.is_action_pressed("throw_coin"):
		_coin_requested = true
	elif event.is_action_pressed("inventory"):
		_say("Inventory   %s" % tools_text())


func _physics_process(delta: float) -> void:
	elapsed += delta
	var floor_position := Vector2(player.position.x, player.position.z)
	player.on_wet_walkway = valve_used and WALKWAY.has_point(floor_position)
	var in_mist := job == Job.CONSERVATORY and MIST_REACH.has_point(floor_position)
	var restricted := job == Job.GALLERY or is_staff_area()
	for guard in _guards:
		guard.tick(delta, player, in_mist, restricted)
	for visitor in _visitors:
		visitor.tick(delta, player, false, false)
	if job == Job.CONSERVATORY:
		_update_venue_access(delta)

	if _coin_requested:
		_coin_requested = false
		_throw_coin()
	var target := _interaction_target()
	if _interact_requested:
		_interact_requested = false
		_interact(target)
	if elapsed < _message_until:
		prompt = _message
	else:
		prompt = _context_prompt(target) if target != null else _nearby_cue()


func tools_text() -> String:
	var coin_text := "1 coin" if coins == 1 else "%d coins" % coins
	var line_text := "1 silk line" if silk_lines == 1 else "0 silk lines"
	if job == Job.CONSERVATORY:
		var carried := PackedStringArray([coin_text])
		if visitor_pass:
			carried.append("Visitor pass")
		elif has_invitation:
			carried.append("Invitation")
		if has_shift_tag:
			carried.append("Shift tag")
		if has_exhibit_key:
			carried.append("Exhibit key")
		return "   /   ".join(carried)
	return "%s   /   %s" % [coin_text, line_text]


func ghost_eligible() -> bool:
	return primary_secured and notice.is_empty() and not sensor_triggered


func is_staff_area() -> bool:
	var at := player.position
	return at.z < (16.2 if at.x < -17.0 else 9.0)


func case_release_remaining() -> int:
	return ceili(maxf(0.0, case_release_until - elapsed))


func _update_venue_access(delta: float) -> void:
	if _usher.position.distance_squared_to(_foyer_door.position - Vector3.UP * 1.55) < 1.9 * 1.9:
		_admission_until = elapsed + ADMISSION_HOLD
	if _groundskeeper.position.distance_squared_to(_delivery_door.position - Vector3.UP * 1.38) < 1.85 * 1.85:
		_delivery_until = elapsed + ADMISSION_HOLD
	_set_door_open(_foyer_door, foyer_open or elapsed < _admission_until)
	_set_door_open(_delivery_door, delivery_open or elapsed < _delivery_until)
	_case_cover.visible = not primary_secured and case_release_remaining() == 0

	if not knows_society and not visitor_pass:
		if _society_member.position.distance_squared_to(player.position) < 3.2 * 3.2:
			_listening_time += delta
			if _listening_time >= 1.2:
				knows_society = true
				_log("Overheard the Briar Society check-in name")
				_say("Reception can look you up under the Briar Society.")
		else:
			_listening_time = 0.0


func _set_door_open(door: StaticBody3D, open: bool) -> void:
	if (door.collision_layer == 0) == open:
		return
	if not open:
		var shape := door.get_child(0) as CollisionShape3D
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = shape.shape
		query.transform = shape.global_transform
		query.collision_mask = 2 | 4
		if not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
			return
	door.collision_layer = 0 if open else SOLID_WORLD
	door.visible = not open


func _nearby_cue() -> String:
	if job == Job.CONSERVATORY:
		if not foyer_open and _foyer_door.collision_layer == 0 and _foyer_door.position.distance_squared_to(player.position) < 20.0:
			return "The usher is holding the foyer door."
		if not delivery_open and _delivery_door.collision_layer == 0 and _delivery_door.position.distance_squared_to(player.position) < 20.0:
			return "The groundskeeper’s round has opened the potting door."
	for visitor in _visitors:
		if not visitor.remark.is_empty() and visitor.position.distance_squared_to(player.position) < 10.24:
			return visitor.patrol_name + "   “" + visitor.remark + "”"
	return ""


func _interaction_target() -> StaticBody3D:
	var eye := player.camera.global_position
	var query := PhysicsRayQueryParameters3D.create(eye, eye - player.camera.global_basis.z * 2.7, SOLID_WORLD)
	query.hit_from_inside = true
	var space := get_world_3d().direct_space_state
	var hit := space.intersect_ray(query)
	var target := hit.get("collider") as StaticBody3D
	if target in _interactables and _target_distance(target) <= 3.0:
		return target

	var nearest: StaticBody3D
	var closest := 2.2
	for item in _interactables:
		var distance := _target_distance(item)
		if distance < closest:
			query.to = item.global_position
			if space.intersect_ray(query).get("collider") == item:
				closest = distance
				nearest = item
	return nearest


func _target_distance(item: StaticBody3D) -> float:
	return (player.global_position + Vector3.UP * 0.8).distance_to(item.global_position)


func _context_prompt(target: StaticBody3D) -> String:
	if target == null:
		return ""
	match int(target.get_meta(&"interaction")):
		Interaction.PRIMARY:
			if primary_secured:
				return TARGETS[job] + " secured"
			if job == Job.CONSERVATORY and not has_exhibit_key and case_release_remaining() == 0:
				return "E   Inspect the sealed case"
			return "E   Secure " + TARGETS[job]
		Interaction.EXIT:
			return "E   Commit extraction" if primary_secured else "E   Check extraction gate"
		Interaction.VALVE:
			return "Valve already turned" if valve_used else "E   Turn irrigation valve"
		Interaction.OPTIONAL:
			return "Ledger page collected" if optional_secured else "E   Take optional ledger page"
		Interaction.RECEPTION:
			return "Visitor pass issued" if visitor_pass else "E   Check in for the autumn preview"
		Interaction.FOYER_DOOR:
			return "E   Present visitor pass" if visitor_pass else "E   Check the foyer door"
		Interaction.INVITATION:
			return "" if has_invitation else "E   Take a spare invitation"
		Interaction.SHIFT_TAG:
			return "" if has_shift_tag else "E   Take the shift tag"
		Interaction.DELIVERY_DOOR:
			return "E   Unlatch the potting door" if has_shift_tag or player.position.x > target.position.x else "E   Check the locked potting door"
		Interaction.EXHIBIT_KEY:
			return "" if has_exhibit_key else "E   Take the keeper’s exhibit key"
		Interaction.CASE_RELEASE:
			return "E   Run the 18-second case release"
	return ""


func _interact(target: StaticBody3D) -> void:
	if target == null:
		_say("Nothing usable is within reach.")
		return
	match int(target.get_meta(&"interaction")):
		Interaction.PRIMARY:
			if primary_secured:
				_say(TARGETS[job] + " is already secured.")
				return
			if job == Job.CONSERVATORY and not has_exhibit_key and case_release_remaining() == 0:
				_say("Case sealed. Find the exhibit key or use the timed release on the east wall.")
				return
			primary_secured = true
			_target_display.hide()
			_mark_secured(target)
			_log(TARGETS[job] + " secured")
			_say(TARGETS[job] + " secured. Reach the south gate.")
		Interaction.EXIT:
			if not primary_secured:
				_log("Extraction attempted before objective secured")
				_say("Secure the primary objective to unlock extraction.")
				return
			_log("Extraction committed")
			extracted.emit()
		Interaction.VALVE:
			if valve_used:
				_say("The valve is already set.")
				return
			valve_used = true
			_walkway.material_override = _cool
			var mist_material := _mist.material_override as StandardMaterial3D
			mist_material.albedo_color.a = 0.18
			_mark_secured(target)
			_log("Irrigation valve turned • walkway wet")
			_say("Mist thickened. Walking on the wet path carries more sound.")
		Interaction.OPTIONAL:
			if optional_secured:
				_say("Ledger page already collected.")
				return
			optional_secured = true
			_mark_secured(target)
			_log("Optional objective secured • Ledger page")
			_say("Ledger page secured.")
		Interaction.RECEPTION:
			if visitor_pass:
				_say("Your visitor pass is ready. Use it at the foyer door.")
				return
			if not has_invitation and not knows_society:
				_say("For check-in, bring an invitation from the terrace or learn a group’s name from the guests.")
				return
			visitor_pass = true
			_log("Visitor pass issued • " + ("invitation" if has_invitation else "Briar Society"))
			_say("Visitor pass issued. Show it at the foyer door.")
		Interaction.FOYER_DOOR:
			if not visitor_pass and player.position.z > target.position.z:
				_say("Check in at reception, or watch for the usher to admit guests.")
				return
			foyer_open = true
			_log("Foyer door opened with visitor pass" if visitor_pass else "Foyer exit unlatched from inside")
			_say("Foyer open. The collection beyond is staff only.")
		Interaction.INVITATION:
			if not has_invitation:
				has_invitation = true
				_log("Spare invitation picked up on the terrace")
				_say("Take the invitation to reception.")
		Interaction.SHIFT_TAG:
			if not has_shift_tag:
				has_shift_tag = true
				_log("Potting shift tag taken in the delivery court")
				_say("Use the shift tag at the potting door.")
		Interaction.DELIVERY_DOOR:
			if not has_shift_tag and player.position.x < target.position.x:
				_say("Find the shift tag at the sign-in bench or watch the groundskeeper’s rounds.")
				return
			delivery_open = true
			_log("Potting door unlatched")
			_say("Potting door open. The collection lies beyond the workroom.")
		Interaction.EXHIBIT_KEY:
			if not has_exhibit_key:
				has_exhibit_key = true
				_log("Exhibit key taken from the keeper’s station")
				_say("Exhibit key secured. Use it at the Moon Orchid case.")
		Interaction.CASE_RELEASE:
			if not primary_secured:
				case_release_until = elapsed + CASE_RELEASE_WINDOW
				_log("Timed exhibit release activated")
				_say("The orchid case is open for 18 seconds.")


func _mark_secured(target: StaticBody3D) -> void:
	var surface := target.get_node("Surface") as MeshInstance3D
	surface.material_override = _secured


func _throw_coin() -> void:
	if coins == 0:
		_say("No coins remaining.")
		return
	var listener := _nearest_guard(player.position, 14.0)
	if listener == null:
		_say("No guard can hear a coin here. Coin preserved.")
		return
	coins -= 1
	_log("Coin thrown • sound stimulus recorded")
	listener.investigate(player.position, "coin sound")
	_say("Coin thrown. Nearest eligible listener investigates.")


func _hear_footstep(at: Vector3, crouched: bool) -> void:
	if crouched or (job == Job.CONSERVATORY and not is_staff_area()):
		return
	var listener := _nearest_guard(at, 7.0 if player.on_wet_walkway else 4.2)
	if listener != null:
		listener.investigate(at, "footsteps")


func _nearest_guard(at: Vector3, hearing_range: float) -> Guard:
	var closest := hearing_range
	var nearest: Guard
	for guard in _guards:
		var distance := guard.position.distance_to(at)
		if distance < closest:
			nearest = guard
			closest = distance
	return nearest


func _pressure_crossed(body: Node3D) -> void:
	if body != player or sensor_triggered:
		return
	sensor_triggered = true
	_log("Pressure sensor registered a crossing")
	_say("Pressure sensor registered the display boundary crossing.")


func _confirm_notice(patrol_name: String, stimulus: String) -> void:
	notice = patrol_name + " / " + stimulus
	_log("Confirmed notice • " + notice)


func _log(message: String) -> void:
	var seconds := int(elapsed)
	events.append("%02d:%02d   %s" % [seconds / 60, seconds % 60, message])
	if events.size() > 8:
		events.pop_front()


func _say(message: String) -> void:
	_message = message
	_message_until = elapsed + 3.1


func _build_world() -> void:
	var conservatory := job == Job.CONSERVATORY
	var accent := _plant if conservatory else _trim
	_build_lighting()

	if conservatory:
		ConservatoryGrounds.new(self).build()
	else:
		_solid("Stone floor", Vector3(0, -0.35, 0), Vector3(34, 0.7, 34), _floor)
		_solid("North wall", Vector3(0, 2.2, -17), Vector3(34, 4.4, 0.6), _wall)
		_solid("South wall", Vector3(0, 2.2, 17), Vector3(34, 4.4, 0.6), _wall)
		_solid("West wall", Vector3(-17, 2.2, 0), Vector3(0.6, 4.4, 34), _wall)
		_solid("East wall", Vector3(17, 2.2, 0), Vector3(0.6, 4.4, 34), _wall)
		for i in range(-2, 3):
			_box("Ceiling beam", Vector3(i * 5, 4.3, 0), Vector3(0.22, 0.18, 33), accent)
	for side in [-1, 1]:
		_solid("Room divider", Vector3(side * 10, 1.5, -7), Vector3(14, 3, 0.4), _wall)
		_box("Divider trim", Vector3(side * 10, 3.05, -7), Vector3(14, 0.12, 0.48), accent)
		_box("Perimeter trim", Vector3(side * 16.65, 0.15, 0), Vector3(0.12, 0.3, 33), accent)
	for i in range(-3, 4):
		var joint_height := 0.032 if conservatory else 0.004
		_box("Floor joint", Vector3(0, joint_height, i * 4), Vector3(33, 0.004, 0.022), _wall)

	_solid("Low plinth", Vector3(-5, 0.55, -1), Vector3(4, 1.1, 1.1), accent)
	_solid("Tall display wall", Vector3(5, 1.65, -2.5), Vector3(0.5, 3.3, 7), _wall)
	_solid("Crate cover", Vector3(9, 0.65, 4), Vector3(2, 1.3, 2), _trim)
	_solid("Service corridor", Vector3(-11, 1.4, -1), Vector3(1.8, 2.8, 11), accent)

	if conservatory:
		_build_conservatory()
	else:
		_build_gallery()

	_add_interactable("Primary display", Vector3(1, 0.65, 0), Vector3(1.4, 1.3, 1.4), _gold, Interaction.PRIMARY)
	_build_objective_display(conservatory)
	if conservatory:
		_add_interactable("South gate call box", Vector3(10, 0.91, 51.9), Vector3(0.7, 1.82, 0.56), _cool, Interaction.EXIT)
	else:
		_add_interactable("Extraction gate", Vector3(0, 1.3, 15.7), Vector3(3.2, 2.6, 0.5), _cool, Interaction.EXIT)
		for i in range(-3, 4):
			_box("Gate brace", Vector3(i * 0.46, 1.3, 15.42), Vector3(0.08, 2.6, 0.08), _floor)
		_sign("SOUTH GATE", Vector3(0, 2.9, 15.38), _cool.albedo_color.lightened(0.65))
		_landmark("ENTRY", Vector3(2.1, 1.1, 14.9), _cool)
		_landmark("SERVICE", Vector3(-13, 1.1, -1), accent)
		_landmark("SKYLIGHT", Vector3(-1.6, 1.1, -12), _cool)
	_add_interactable("Ledger page", Vector3(-8, 0.5, 3), Vector3(0.7, 1, 0.4), _trim, Interaction.OPTIONAL)
	_box("Ledger", Vector3(-8, 1.02, 3), Vector3(0.46, 0.05, 0.28), _gold)
	_build_navigation()

	if conservatory:
		_add_conservatory_cast()
	else:
		_add_guard("Gallery patrol", [Vector3(-2, 0, 2), Vector3(8, 0, 2), Vector3(8, 0, -5), Vector3(-2, 0, -5)])
		_add_guard("Night guard", [Vector3(10, 0, -10), Vector3(-9, 0, -10), Vector3(-9, 0, 9), Vector3(10, 0, 9)])


func _build_navigation() -> void:
	var mesh := NavigationMesh.new()
	mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.geometry_collision_mask = SOLID_WORLD
	mesh.agent_height = 2.0
	mesh.agent_radius = 0.5
	mesh.agent_max_climb = 0.0
	var geometry := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh, geometry, self)
	NavigationServer3D.bake_from_source_geometry_data(mesh, geometry)
	var region := NavigationRegion3D.new()
	region.name = "GuardNavigation"
	region.navigation_mesh = mesh
	add_child(region)


func _build_gallery() -> void:
	var area := Area3D.new()
	area.name = "PressureSensor"
	area.position = Vector3(1, 0.21, 0)
	area.collision_layer = 0
	area.collision_mask = 2
	var shape := CollisionShape3D.new()
	var bounds := BoxShape3D.new()
	bounds.size = Vector3(5, 0.42, 5)
	shape.shape = bounds
	area.add_child(shape)
	area.body_entered.connect(_pressure_crossed)
	add_child(area)
	var field := _material(Color("#543c37"))
	_box("Pressure field", Vector3(1, 0.009, 0), Vector3(5, 0.01, 5), field)
	for side in [-1, 1]:
		_box("Pressure boundary", Vector3(1, 0.02, side * 2.46), Vector3(5, 0.012, 0.08), _danger)
		_box("Pressure boundary", Vector3(1 + side * 2.46, 0.02, 0), Vector3(0.08, 0.012, 5), _danger)
	_sign("PRESSURE DISPLAY", Vector3(1, 2.23, 0), Color("#edab93"))
	_solid("Skylight landing", Vector3(0, 3.1, -11), Vector3(4, 0.25, 3), _cool)
	_solid("Silk-line anchor", Vector3(0, 3.4, -13), Vector3(0.5, 0.5, 0.5), _gold)


func _build_conservatory() -> void:
	var desk := _add_interactable("Reception desk", Vector3(-6.1, 0.55, 23.8), Vector3(3.4, 1.1, 1.05), _trim, Interaction.RECEPTION)
	_box("Reception countertop", Vector3(0, 0.58, 0), Vector3(3.6, 0.12, 1.2), _gold, desk)
	for i in range(3):
		_box("Invitation stock", Vector3(-0.85 + i * 0.63, 0.67, 0), Vector3(0.32, 0.055, 0.4), _secured, desk)
	_foyer_door = _add_interactable("Foyer door", Vector3(0, 1.55, 17.02), Vector3(5.02, 3.1, 0.34), _cool, Interaction.FOYER_DOOR)
	for i in range(-2, 3):
		_box("Bronze door mullion", Vector3(i * 0.96, 0, 0.195), Vector3(0.075, 3.1, 0.075), _trim, _foyer_door)
	_box("Brass pull", Vector3(0.23, -0.46, 0.2), Vector3(0.1, 0.55, 0.16), _gold, _foyer_door)
	_box("Brass pull", Vector3(-0.23, -0.46, 0.2), Vector3(0.1, 0.55, 0.16), _gold, _foyer_door)
	_delivery_door = _add_interactable("Potting door", Vector3(-17.0, 1.38, 2.8), Vector3(0.42, 2.76, 5.28), _plant, Interaction.DELIVERY_DOOR)
	for i in range(-2, 3):
		_box("Potting door slat", Vector3(-0.23, 0, i * 0.95), Vector3(0.08, 2.74, 0.12), _trim, _delivery_door)
	_sign("POTTING DOOR", Vector3(-17.28, 1.98, 2.8), Color("#f0e3bf"))
	_add_venue_station("Spare invitation", "INVITATIONS", Vector3(6.4, 0.5, 25.6), Interaction.INVITATION)
	_add_venue_station("Shift tag", "DELIVERY SIGN-IN", Vector3(-26.3, 0.5, 7.0), Interaction.SHIFT_TAG)
	_add_venue_station("Exhibit key", "KEEPER’S STATION", Vector3(-4.9, 0.5, -4.4), Interaction.EXHIBIT_KEY)
	_add_venue_station("Case release", "EXHIBIT RELEASE", Vector3(8.3, 0.5, 6.15), Interaction.CASE_RELEASE)
	for i in range(8):
		var at := Vector3(-13.0 + (i % 4) * 8.5, 0.45, 7.0 - (i / 4) * 8.0)
		_solid("Fern planter", at, Vector3(2.1, 0.9, 2.1), _trim)
		for leaf in range(5):
			var direction := Vector3(cos(leaf * TAU / 5.0), 0.0, sin(leaf * TAU / 5.0))
			var foliage := _oval(at + Vector3.UP * (0.94 + 0.11 * leaf) + direction * 0.48, Vector3(1.17, 0.97, 0.45), _plant, self)
			foliage.rotation.y = -leaf * TAU / 5.0
			foliage.rotation.z = 0.3
	var haze := _material(Color(0.67, 0.84, 0.82, 0.10))
	haze.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	haze.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	haze.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mist = _box("Irrigation mist", Vector3(2, 1.3, 0), Vector3(7, 2.6, 9), haze)
	_mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_walkway = _box("Irrigation walkway", Vector3(1, 0.036, 0), Vector3(5, 0.01, 11), _material(Color("#556758")))
	_add_interactable("Irrigation valve", Vector3(-8, 0.9, -4), Vector3(0.75, 1.8, 0.75), _cool, Interaction.VALVE)
	_box("Valve handle", Vector3(-8, 1.65, -3.5), Vector3(0.83, 0.18, 0.36), _gold)
	_sign("IRRIGATION", Vector3(-8, 2.08, -4), Color("#bfd5cb"))
	_sign("MOON ORCHID", Vector3(1, 2.42, 0), Color("#f8dfab"))


func _add_venue_station(label: String, sign_text: String, at: Vector3, use: Interaction) -> void:
	var stand := _add_interactable(label, at, Vector3(0.92, 1.0, 0.69), _trim, use)
	_box("Station cap", Vector3(0, 0.52, 0), Vector3(1.03, 0.07, 0.77), _cool, stand)
	_box("Handle or document", Vector3(0, 0.59, 0), Vector3(0.48, 0.08, 0.33), _gold, stand)
	_sign(sign_text, at + Vector3.UP * 0.95, Color("#f0e3bf"))


func _build_objective_display(conservatory: bool) -> void:
	_target_display = Node3D.new()
	_target_display.name = "Exhibit"
	_target_display.position = Vector3(1, 1.3, 0)
	add_child(_target_display)
	var exhibit := _material(Color("#ffcd72"))
	if conservatory:
		_box("Orchid stem", Vector3(0, 0.25, 0), Vector3(0.06, 0.50, 0.06), _plant, _target_display)
		var petal_material := _material(Color("#dfc4eb"))
		for i in range(5):
			var angle := i * TAU / 5.0
			var petal := _oval(Vector3(cos(angle) * 0.14, 0.56 + sin(angle) * 0.14, 0), Vector3(0.18, 0.10, 0.10), petal_material, _target_display)
			petal.rotation.z = angle
		_oval(Vector3(0, 0.56, 0.05), Vector3(0.09, 0.09, 0.09), exhibit, _target_display)
		_case_cover = Node3D.new()
		_case_cover.name = "Sealed orchid case"
		_case_cover.position = Vector3(1, 1.3, 0)
		add_child(_case_cover)
		var glass := _material(Color(0.65, 0.82, 0.77, 0.19))
		glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		glass.roughness = 0.21
		var pane := _box("Exhibit glass", Vector3(0, 0.48, 0), Vector3(1.2, 0.96, 1.2), glass, _case_cover)
		pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for x in [-0.61, 0.61]:
			for z in [-0.61, 0.61]:
				_box("Case upright", Vector3(x, 0.48, z), Vector3(0.06, 0.96, 0.06), _trim, _case_cover)
			_box("Roof rail", Vector3(x, 0.96, 0), Vector3(0.065, 0.06, 1.28), _trim, _case_cover)
			_box("Roof rail", Vector3(0, 0.96, x), Vector3(1.28, 0.06, 0.065), _trim, _case_cover)
	else:
		_box("Moth stand", Vector3(0, 0.19, 0), Vector3(0.08, 0.38, 0.08), _trim, _target_display)
		for side in [-1, 1]:
			var wing := _oval(Vector3(side * 0.23, 0.46, 0), Vector3(0.33, 0.14, 0.07), exhibit, _target_display)
			wing.rotation.z = side * 0.42
		_oval(Vector3(0, 0.43, 0.03), Vector3(0.08, 0.24, 0.08), _cool, _target_display)


func _build_lighting() -> void:
	var world := WorldEnvironment.new()
	var atmosphere := Environment.new()
	atmosphere.background_mode = Environment.BG_COLOR
	atmosphere.background_color = Color("#27373d")
	atmosphere.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	atmosphere.ambient_light_color = Color("#9aaeb6")
	atmosphere.ambient_light_energy = 0.69
	if job == Job.CONSERVATORY:
		var sky := Sky.new()
		var gradient := ProceduralSkyMaterial.new()
		gradient.sky_top_color = Color("#5b8393")
		gradient.sky_horizon_color = Color("#d8c1a4")
		gradient.ground_horizon_color = Color("#c0ab88")
		gradient.ground_bottom_color = Color("#5c6053")
		sky.sky_material = gradient
		atmosphere.sky = sky
		atmosphere.background_mode = Environment.BG_SKY
		atmosphere.ambient_light_color = Color("#d1d9c1")
		atmosphere.ambient_light_energy = 0.42
	world.environment = atmosphere
	add_child(world)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48, -28, 0)
	light.light_color = Color("#ffe1ae")
	light.light_energy = 0.92
	light.shadow_enabled = true
	if job == Job.CONSERVATORY:
		light.rotation_degrees = Vector3(-34, -132, 0)
		light.light_color = Color("#ffe9d1")
		light.light_energy = 0.90
		light.light_specular = 0.34
		light.directional_shadow_max_distance = 100.0
	add_child(light)


func _add_conservatory_cast() -> void:
	_add_guard("Collection guard", [Vector3(-2, 0, 2), Vector3(8, 0, 2), Vector3(8, 0, -5), Vector3(-2, 0, -5)], Color("#344d55"))
	_add_guard("Foyer security", [Vector3(3.6, 0, 12.3), Vector3(-6.1, 0, 12.2), Vector3(-1.5, 0, 8.25), Vector3(2, 0, 11.2)], Color("#344d55"))
	_groundskeeper = _add_guard("Groundskeeper", [Vector3(-22.5, 0, 12.7), Vector3(-25.7, 0, 10.0), Vector3(-23.1, 0, 3.5), Vector3(-18.2, 0, 2.65), Vector3(-19.4, 0, 6.8)], Color("#6b6147"), Guard.Model.HAROLD)
	_add_visitor("Reception host", [Vector3(-6.1, 0, 22.7)], Color("#80594f"), "May I see your invitation?", Guard.Model.MARGARET)
	_usher = _add_visitor("Preview usher", [Vector3(3.2, 0, 20.8), Vector3(0, 0, 18.3), Vector3(0.9, 0, 19.8), Vector3(4.9, 0, 23.9), Vector3(5.4, 0, 27.5)], Color("#80594f"), "I’ll hold the foyer door on my next round.", Guard.Model.HAROLD)
	_society_member = _add_visitor("Garden club member", [Vector3(-3.85, 0, 44), Vector3(-4.35, 0, 37.6), Vector3(-4.8, 0, 29.9), Vector3(-7.65, 0, 33.55)], Color("#ba784d"), "Tell reception you’re with the Briar Society.", Guard.Model.MARGARET)
	_add_visitor("Guest in green", [Vector3(4.7, 0, 40.9), Vector3(4.5, 0, 33), Vector3(5.7, 0, 28.4), Vector3(8.1, 0, 37.1)], Color("#69846a"))
	_add_visitor("Guest in blue", [Vector3(7.6, 0, 42.7), Vector3(9.6, 0, 36.0), Vector3(6.7, 0, 32.1)], Color("#667d96"), "", Guard.Model.HAROLD)
	_add_visitor("Committee member", [Vector3(-8.6, 0, 26.1), Vector3(-11.0, 0, 28.3), Vector3(-11.1, 0, 35.0), Vector3(-7.1, 0, 30.0)], Color("#d0ba89"), "The orchid is staying in the collection tonight.", Guard.Model.MARGARET)
	_add_visitor("Catering attendant", [Vector3(10.4, 0, 22.5), Vector3(8.2, 0, 23.7), Vector3(11.1, 0, 27.2), Vector3(8.8, 0, 30.5)], Color("#d8cebe"))
	_add_visitor("Preview guest", [Vector3(5.4, 0, 24.65), Vector3(4.4, 0, 23.6), Vector3(4.3, 0, 19.4)], Color("#a45d69"), "We’re early. Let’s wait on the terrace.")
	_add_visitor("Arriving guest", [Vector3(4.8, 0, 49.7), Vector3(3, 0, 44.7), Vector3(5.5, 0, 40.0), Vector3(2.7, 0, 46.4)], Color("#d5a252"))
	_add_visitor("Guest by the fountain", [Vector3(-2, 0, 37.55), Vector3(-0.4, 0, 37.7), Vector3(-3.7, 0, 36.4)], Color("#887285"), "", Guard.Model.MARGARET)
	_add_visitor("Guest in the foyer", [Vector3(-3.9, 0, 15.2), Vector3(0, 0, 13.4), Vector3(4.4, 0, 15.2)], Color("#b29169"), "The far doors lead to the staff collection.", Guard.Model.HAROLD)


func _add_guard(patrol_name: String, points: PackedVector3Array, skin_color := Color.TRANSPARENT, model := Guard.Model.COLLINS) -> Guard:
	var guard := Guard.new()
	guard.name = patrol_name
	guard.patrol_name = patrol_name
	guard.patrol = points
	guard.character_model = model
	guard.skin_color = skin_color
	guard.position = points[0]
	guard.event_logged.connect(_log)
	guard.notice_confirmed.connect(_confirm_notice)
	add_child(guard)
	_guards.append(guard)
	return guard


func _add_visitor(guest_name: String, points: PackedVector3Array, skin_color: Color, remark := "", model := Guard.Model.CONNIE) -> Guard:
	var guest := Guard.new()
	guest.name = guest_name
	guest.patrol_name = guest_name
	guest.patrol = points
	guest.position = points[0]
	if points.size() == 1:
		guest.rotation.y = PI
	guest.character_model = model
	guest.skin_color = skin_color
	guest.visitor = true
	guest.remark = remark
	add_child(guest)
	_visitors.append(guest)
	return guest


func _add_interactable(label: String, at: Vector3, size: Vector3, material: Material, use: Interaction) -> StaticBody3D:
	var body := _solid(label, at, size, material)
	body.set_meta(&"interaction", use)
	_interactables.append(body)
	return body


func _solid(label: String, at: Vector3, size: Vector3, material: Material) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = label
	body.position = at
	body.collision_layer = SOLID_WORLD
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	_box("Surface", Vector3.ZERO, size, material, body)
	add_child(body)
	return body


func _box(label: String, at: Vector3, size: Vector3, material: Material, parent: Node3D = null) -> MeshInstance3D:
	var surface := MeshInstance3D.new()
	surface.name = label
	var box := BoxMesh.new()
	box.size = size
	surface.mesh = box
	surface.material_override = material
	surface.position = at
	if parent == null:
		parent = self
	parent.add_child(surface)
	return surface


func _oval(at: Vector3, size: Vector3, material: Material, parent: Node3D) -> MeshInstance3D:
	var surface := MeshInstance3D.new()
	surface.mesh = SphereMesh.new()
	surface.scale = size / Vector3(1, 2, 1)
	surface.position = at
	surface.material_override = material
	parent.add_child(surface)
	return surface


func _landmark(label: String, at: Vector3, material: StandardMaterial3D) -> void:
	_solid(label, at, Vector3(0.16, 2.2, 0.16), material)
	_sign(label, at + Vector3.UP * 1.21, material.albedo_color.lightened(0.65))


func _sign(label: String, at: Vector3, color: Color) -> void:
	var sign := Label3D.new()
	sign.position = at
	sign.text = label
	sign.modulate = color
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.font_size = 42
	sign.pixel_size = 0.0045
	sign.outline_size = 10
	add_child(sign)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.85
	return material
