extends SceneTree

const GameScene := preload("res://main.tscn")
const Mission := preload("res://scripts/mission.gd")
const Guard := preload("res://scripts/guard.gd")

var _game: Node
var _failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_game = GameScene.instantiate()
	root.add_child(_game)
	for job in [Mission.Job.GALLERY, Mission.Job.CONSERVATORY]:
		for route in range(2):
			await _check_entry(job, route)
		await _check_patrols(job)
	await _check_investigation()
	await _check_player_cover()
	await _check_conservatory_access()
	quit(0 if _failures == 0 else 1)


func _check_entry(job: Mission.Job, route: int) -> void:
	var mission := await _start_mission(job, route)
	var spawn := mission.player.position
	var forward := -mission.player.global_basis.z
	var camera := mission.player.camera
	var eye := camera.global_position
	var ray := PhysicsRayQueryParameters3D.create(eye, eye + forward * 5.0, 1)
	var name: String = Mission.ROUTES[job][route]
	_check(mission.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(), name + " opens with a clear view ahead")

	await _walk_forward(90)
	var travel := (mission.player.position - spawn).dot(forward)
	_check(travel > 5.5, name + " has a clear first stretch of movement")


func _check_patrols(job: Mission.Job) -> void:
	var mission := await _start_mission(job, 0)
	var waypoint_visits: Dictionary = {}
	var overlaps: Dictionary = {}
	var probe := SphereShape3D.new()
	probe.radius = 0.3
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = probe
	query.collision_mask = 1
	var space := mission.get_world_3d().direct_space_state
	for guard: Guard in mission._guards:
		waypoint_visits[guard] = {}

	for frame in range(60 * 55):
		await physics_frame
		for guard: Guard in mission._guards:
			waypoint_visits[guard][guard._waypoint] = true
			query.transform.origin = guard.global_position + Vector3.UP * 0.85
			if not space.intersect_shape(query, 1).is_empty():
				overlaps[guard] = true

	for guard: Guard in mission._guards:
		var name: String = Mission.TITLES[job] + " / " + guard.patrol_name
		_check(not overlaps.has(guard), name + " stays outside solid cover")
		_check(waypoint_visits[guard].size() == guard.patrol.size(), name + " navigates the full patrol")


func _check_investigation() -> void:
	var mission := await _start_mission(Mission.Job.GALLERY, 0)
	var guard: Guard = mission._guards[0]
	guard.position = Vector3(3.5, 0.03, -2.0)
	var sound := Vector3(6.5, 0, -2.0)
	guard.investigate(sound, "coin sound")
	var reached_sound := false
	var crossed_wall := false
	var query := PhysicsPointQueryParameters3D.new()
	query.collision_mask = 1
	var space := mission.get_world_3d().direct_space_state
	for frame in range(60 * 16):
		await physics_frame
		reached_sound = reached_sound or guard.position.distance_to(sound) < 0.65
		query.position = guard.global_position + Vector3.UP
		crossed_wall = crossed_wall or not space.intersect_point(query, 1).is_empty()
	_check(reached_sound and not crossed_wall, "Coin investigation routes around the display wall")
	_check(guard._investigation_timer == 0.0, "Guard resumes patrol after investigating")


func _check_player_cover() -> void:
	var mission := await _start_mission(Mission.Job.GALLERY, 0)
	var player := mission.player
	player.position = Vector3(6, 0.04, -9)
	player.rotation.y = PI
	await _walk_forward(110)
	_check(player.position.z < -7.5, "Room divider stops the player body")
	_check(player.camera.global_position.z < -7.2, "Player camera stays on the near side of the divider")

	var guard: Guard = mission._guards[0]
	player.position = Vector3(6, 0.04, -5)
	guard.position = Vector3(6, 0, -9)
	_check(not guard._has_sight(player), "Guard cannot see through the solid divider")
	guard.position.z = -7.0
	_check(not guard._has_sight(player), "Guard sight fails closed when its ray starts inside cover")
	guard.position = Vector3(0, 0, -9)
	player.position.x = 0
	_check(guard._has_sight(player), "Guard can see through the divider opening")

	player.position = Vector3(-8, 0.04, 4.4)
	player.rotation.y = 0.0
	await physics_frame
	var object := mission._interaction_target()
	_check(object != null and object.name == "Ledger page", "Clear view allows the ledger interaction")
	var barrier := mission._solid("Interaction test barrier", Vector3(-8, 1.3, 3.75), Vector3(2, 2.6, 0.2), StandardMaterial3D.new())
	await physics_frame
	_check(mission._interaction_target() == null, "Solid cover blocks both aimed and nearby interactions")
	player.position.z = barrier.position.z
	_check(mission._interaction_target() == null, "An interaction ray starting inside cover is blocked")
	barrier.queue_free()


func _check_conservatory_access() -> void:
	var mission := await _start_mission(Mission.Job.CONSERVATORY, 0)
	_check(mission.player.position.z > 48.0 and not mission.is_staff_area(), "Arrival starts on the public estate grounds")
	mission.player.position = Vector3(0, 0.04, 19)
	await physics_frame
	mission._interact(mission._interaction_target())
	_check(not mission.foyer_open, "Foyer door requires the visitor pass")
	await _walk_forward(80)
	_check(mission.player.position.z > 17.4, "Closed foyer door blocks movement")

	mission.player.position = Vector3(-6.1, 0.04, 25.3)
	await physics_frame
	mission._interact(mission._interaction_target())
	_check(mission.visitor_pass, "Reception desk issues a visitor pass")
	mission.player.position = Vector3(0, 0.04, 19)
	await physics_frame
	mission._interact(mission._interaction_target())
	_check(mission.foyer_open, "Visitor pass unlocks foyer door")
	await _walk_forward(115)
	_check(mission.player.position.z < 15.0 and not mission.is_staff_area(), "Open door leads into the public foyer")

	mission = await _start_mission(Mission.Job.CONSERVATORY, 1)
	mission.player.position = Vector3(-20, 0.04, 2.7)
	mission.player.rotation.y = -PI / 2.0
	await _walk_forward(85)
	_check(mission.player.position.x > -15.0 and mission.is_staff_area(), "Delivery court connects to the restricted collection")
	_check(not mission.visitor_pass and not mission.foyer_open, "Delivery entrance does not require public check-in")


func _start_mission(job: Mission.Job, route: int) -> Mission:
	_game._board()
	_game._brief(job)
	_game._start(route)
	await physics_frame
	await physics_frame
	return _game.mission


func _walk_forward(frames: int) -> void:
	Input.action_press("move_forward")
	for frame in range(frames):
		await physics_frame
	Input.action_release("move_forward")
	await physics_frame


func _check(passes: bool, description: String) -> void:
	if passes:
		print("PASS ", description)
	else:
		_failures += 1
		push_error("FAIL " + description)
