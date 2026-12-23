class_name LedgerMission
extends Node3D

const Player := preload("res://scripts/player.gd")
const Guard := preload("res://scripts/guard.gd")

signal extracted

enum Job { GALLERY, CONSERVATORY }
enum Interaction { PRIMARY, EXIT, VALVE, OPTIONAL }

const TITLES := ["The Museum Gallery", "The Conservatory"]
const TARGETS := ["Glass Moth", "Moon Orchid"]
const ROUTES := [["Service route", "Skylight route"], ["Dry perimeter", "Mist route"]]
const BRIEFINGS := [
	"Recover the Glass Moth and extract through the south gate. A pressure sensor surrounds the display.",
	"Recover the Moon Orchid and extract through the south gate. Mist shortens sightlines. Wet ground carries sound."
]
const ROUTE_NOTES := [
	["Enter from the west service side.", "Enter at the north landing using one silk line."],
	["Enter from the west on dry ground.", "Enter at the north landing, near the mist."]
]
const WALKWAY := Rect2(-1.5, -5.5, 5.0, 11.0)
const MIST_REACH := Rect2(-6.0, -6.0, 12.0, 11.0)
const SOLID_WORLD := 1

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
var notice := ""
var events: Array[String] = []
var prompt := ""

var _guards: Array[Guard] = []
var _interactables: Array[StaticBody3D] = []
var _message := ""
var _message_until := 0.0
var _interact_requested := false
var _coin_requested := false
var _mist: MeshInstance3D
var _walkway: MeshInstance3D
var _target_display: Node3D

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
	if route == 1:
		var approach := 1.0 if job == Job.GALLERY else 0.6
		player.position = Vector3(approach, 0.04, -13.0)
		player.rotation.y = PI
	else:
		var west := -11.0 if job == Job.GALLERY else -12.0
		player.position = Vector3(west, 0.04, 13.0)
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
	for guard in _guards:
		guard.tick(delta, player, in_mist)

	if _coin_requested:
		_coin_requested = false
		_throw_coin()
	var target := _interaction_target()
	if _interact_requested:
		_interact_requested = false
		_interact(target)
	prompt = _message if elapsed < _message_until else _context_prompt(target)


func tools_text() -> String:
	var coin_text := "1 coin" if coins == 1 else "%d coins" % coins
	var line_text := "1 silk line" if silk_lines == 1 else "0 silk lines"
	return "%s   /   %s" % [coin_text, line_text]


func ghost_eligible() -> bool:
	return primary_secured and notice.is_empty() and not sensor_triggered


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
			return TARGETS[job] + " secured" if primary_secured else "E   Secure " + TARGETS[job]
		Interaction.EXIT:
			return "E   Commit extraction" if primary_secured else "E   Check extraction gate"
		Interaction.VALVE:
			return "Valve already turned" if valve_used else "E   Turn irrigation valve"
		Interaction.OPTIONAL:
			return "Ledger page collected" if optional_secured else "E   Take optional ledger page"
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
	if crouched:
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

	_solid("Stone floor", Vector3(0, -0.35, 0), Vector3(34, 0.7, 34), _floor)
	_solid("North wall", Vector3(0, 2.2, -17), Vector3(34, 4.4, 0.6), _wall)
	_solid("South wall", Vector3(0, 2.2, 17), Vector3(34, 4.4, 0.6), _wall)
	_solid("West wall", Vector3(-17, 2.2, 0), Vector3(0.6, 4.4, 34), _wall)
	_solid("East wall", Vector3(17, 2.2, 0), Vector3(0.6, 4.4, 34), _wall)
	for side in [-1, 1]:
		_solid("Room divider", Vector3(side * 10, 1.5, -7), Vector3(14, 3, 0.4), _wall)
		_box("Divider trim", Vector3(side * 10, 3.05, -7), Vector3(14, 0.12, 0.48), accent)
		_box("Perimeter trim", Vector3(side * 16.65, 0.15, 0), Vector3(0.12, 0.3, 33), accent)
	for i in range(-2, 3):
		_box("Ceiling beam", Vector3(i * 5, 4.3, 0), Vector3(0.22, 0.18, 33), accent)
	for i in range(-3, 4):
		_box("Floor joint", Vector3(0, 0.004, i * 4), Vector3(33, 0.004, 0.022), _wall)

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
	_add_interactable("Extraction gate", Vector3(0, 1.3, 15.7), Vector3(3.2, 2.6, 0.5), _cool, Interaction.EXIT)
	for i in range(-3, 4):
		_box("Gate brace", Vector3(i * 0.46, 1.3, 15.42), Vector3(0.08, 2.6, 0.08), _floor)
	_sign("SOUTH GATE", Vector3(0, 2.9, 15.38), _cool.albedo_color.lightened(0.65))
	_add_interactable("Ledger page", Vector3(-8, 0.5, 3), Vector3(0.7, 1, 0.4), _trim, Interaction.OPTIONAL)
	_box("Ledger", Vector3(-8, 1.02, 3), Vector3(0.46, 0.05, 0.28), _gold)
	_landmark("ENTRY", Vector3(2.1, 1.1, 14.9), _cool)
	_landmark("DRY ROUTE" if conservatory else "SERVICE", Vector3(-13, 1.1, -1), accent)
	_landmark("MIST ROUTE" if conservatory else "SKYLIGHT", Vector3(-1.6, 1.1, -12), _cool)
	_build_navigation()

	_add_guard("Gallery patrol", [
		Vector3(-2, 0, 2), Vector3(8, 0, 2), Vector3(8, 0, -5), Vector3(-2, 0, -5)
	])
	_add_guard("Conservator patrol" if conservatory else "Night guard", [
		Vector3(10, 0, -10), Vector3(-9, 0, -10), Vector3(-9, 0, 9), Vector3(10, 0, 9)
	])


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
	for i in range(8):
		var at := Vector3(-13.0 + (i % 4) * 8.5, 0.45, 7.0 - (i / 4) * 8.0)
		_solid("Fern planter", at, Vector3(2.1, 0.9, 2.1), _trim)
		for leaf in range(5):
			var direction := Vector3(cos(leaf * TAU / 5.0), 0.0, sin(leaf * TAU / 5.0))
			var foliage := _oval(at + Vector3.UP * 0.85 + direction * 0.48, Vector3(0.8, 0.38, 0.42), _plant, self)
			foliage.rotation.y = -leaf * TAU / 5.0
	var haze := _material(Color(0.67, 0.84, 0.82, 0.10))
	haze.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	haze.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	haze.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mist = _box("Irrigation mist", Vector3(2, 1.3, 0), Vector3(7, 2.6, 9), haze)
	_mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_walkway = _box("Irrigation walkway", Vector3(1, 0.01, 0), Vector3(5, 0.01, 11), _material(Color("#405353")))
	_add_interactable("Irrigation valve", Vector3(-8, 0.9, -4), Vector3(0.75, 1.8, 0.75), _cool, Interaction.VALVE)
	_box("Valve handle", Vector3(-8, 1.65, -3.5), Vector3(0.83, 0.18, 0.36), _gold)
	_sign("IRRIGATION", Vector3(-8, 2.08, -4), Color("#bfd5cb"))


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
	world.environment = atmosphere
	add_child(world)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48, -28, 0)
	light.light_color = Color("#ffe1ae")
	light.light_energy = 0.92
	light.shadow_enabled = true
	add_child(light)


func _add_guard(patrol_name: String, points: PackedVector3Array) -> void:
	var guard := Guard.new()
	guard.name = patrol_name
	guard.patrol_name = patrol_name
	guard.patrol = points
	guard.position = points[0]
	guard.event_logged.connect(_log)
	guard.notice_confirmed.connect(_confirm_notice)
	add_child(guard)
	_guards.append(guard)


func _add_interactable(label: String, at: Vector3, size: Vector3, material: Material, use: Interaction) -> void:
	var body := _solid(label, at, size, material)
	body.set_meta(&"interaction", use)
	_interactables.append(body)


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
