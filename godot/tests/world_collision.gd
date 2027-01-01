extends SceneTree

const GameScene := preload("res://main.tscn")
const Mission := preload("res://scripts/mission.gd")
const Guard := preload("res://scripts/guard.gd")
const MaplewoodLocomotion := preload("res://scripts/maplewood_locomotion.gd")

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
	await _check_orchid_case()
	await _check_guard_calibration()
	await _check_shared_npc_model()
	await _check_npc_locomotion()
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

	await _walk_forward(200)
	var travel := (mission.player.position - spawn).dot(forward)
	_check(travel > 5.5, name + " has a clear first stretch of movement")


func _check_patrols(job: Mission.Job) -> void:
	var mission := await _start_mission(job, 0)
	var cast := mission._guards + mission._visitors
	var waypoint_visits: Dictionary = {}
	var overlaps: Dictionary = {}
	var probe := CapsuleShape3D.new()
	probe.radius = 0.31
	probe.height = 1.66
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = probe
	query.collision_mask = 1
	var space := mission.get_world_3d().direct_space_state
	for actor: Guard in cast:
		waypoint_visits[actor] = {}

	for frame in range(60 * 55):
		await physics_frame
		for actor: Guard in cast:
			for waypoint in range(actor.patrol.size()):
				if actor.position.distance_squared_to(actor.patrol[waypoint]) < 0.25:
					waypoint_visits[actor][waypoint] = true
			query.transform.origin = actor.global_position + Vector3.UP * 0.89
			if not space.intersect_shape(query, 1).is_empty():
				overlaps[actor] = true

	for actor: Guard in cast:
		var name: String = Mission.TITLES[job] + " / " + actor.patrol_name
		_check(not overlaps.has(actor), name + " stays outside solid cover")
		_check(waypoint_visits[actor].size() == actor.patrol.size(), name + " reaches every patrol point")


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


func _check_shared_npc_model() -> void:
	var gallery := await _start_mission(Mission.Job.GALLERY, 0)
	var gallery_body := gallery._guards[0].get_node("NPCModel/Body") as MeshInstance3D
	var collins_mesh := gallery_body.mesh
	var conservatory := await _start_mission(Mission.Job.CONSERVATORY, 0)
	var security := conservatory._guards[0].get_node("NPCModel/Body") as MeshInstance3D
	_check(security.mesh == collins_mesh, "Gallery and Conservatory security share the Collins street mesh")
	var character_meshes := {}
	var dyed_materials := {}
	var skin_palettes := {}
	var only_outfits_dyed := true
	var textures_retained := true
	var actors_with_skins := 0
	var cast := conservatory._guards + conservatory._visitors
	for actor in cast:
		var body := actor.get_node("NPCModel/Body") as MeshInstance3D
		character_meshes[body.mesh] = true
		var has_skin := false
		for surface in range(body.mesh.get_surface_count()):
			var source := body.mesh.surface_get_material(surface) as StandardMaterial3D
			var dyed := body.get_surface_override_material(surface) as StandardMaterial3D
			var dyeable := source.resource_name.begins_with("Outfit") and source.resource_name != "OutfitHighlightBlouse"
			only_outfits_dyed = only_outfits_dyed and (dyed != null) == dyeable
			if dyed != null:
				has_skin = true
				only_outfits_dyed = only_outfits_dyed and dyed != source and not dyed_materials.has(dyed)
				dyed_materials[dyed] = true
				textures_retained = textures_retained and dyed.albedo_texture == source.albedo_texture and dyed.normal_texture == source.normal_texture
				if source.resource_name.begins_with("OutfitPrimary"):
					skin_palettes[dyed.albedo_color] = true
		if has_skin:
			actors_with_skins += 1
	_check(character_meshes.size() == 4, "Conservatory cast uses all four imported Maplewood street NPCs")
	_check(only_outfits_dyed and actors_with_skins == cast.size(), "Costume overrides are assigned per NPC and leave other materials intact")
	_check(textures_retained and skin_palettes.size() >= 4, "Alternate dyes retain original textures and distinguish the roles")


func _check_npc_locomotion() -> void:
	var mission := await _start_mission(Mission.Job.CONSERVATORY, 0)
	var connie: Guard = mission.get_node("Guest in green")
	var actors: Array[Guard] = [mission._guards[0], mission._groundskeeper, mission._society_member, connie]
	var bodies: Array[MeshInstance3D] = []
	var frame_counts := PackedInt32Array()
	for actor in actors:
		var body := actor.get_node("NPCModel/Body") as MeshInstance3D
		bodies.append(body)
		frame_counts.append(body.get_blend_shape_count())
	_check(frame_counts == PackedInt32Array([17, 16, 16, 32]), "Every street NPC has a walk cycle, with original stationary poses for Collins and Connie")
	var walked := {}
	var facing_motion_aligned := true
	for frame in range(240):
		await physics_frame
		for index in range(bodies.size()):
			var body := bodies[index]
			if _pose_weight(body, "Walk_") > 0.9:
				walked[body] = true
			var actor: Guard = actors[index]
			var horizontal_velocity := Vector2(actor.velocity.x, actor.velocity.z)
			if horizontal_velocity.length() > 0.5 and not actor.is_on_wall():
				var facing := Vector2(-actor.global_basis.z.x, -actor.global_basis.z.z)
				facing_motion_aligned = facing_motion_aligned and facing.normalized().dot(horizontal_velocity.normalized()) > 0.98
		if walked.size() == bodies.size():
			break
	_check(walked.size() == bodies.size(), "Collins, Harold, Margaret, and Connie walk on their routes")
	_check(facing_motion_aligned, "NPC turns keep travel aligned with the model's forward direction")
	connie._stop_timer = 1.0
	for frame in range(30):
		await physics_frame
	var connie_body := bodies.back() as MeshInstance3D
	var settled_phase := connie._locomotion._walk_phase
	for frame in range(15):
		await physics_frame
	_check(is_equal_approx(connie._locomotion._walk_phase, settled_phase) and _pose_weight(connie_body, "Idle_") > 0.99,
		"Connie's patrol stop eases into the original idle, then holds the stride")
	var gait := MaplewoodLocomotion.new(connie_body, connie._locomotion._stride, 0.0)
	gait.step(0.1, connie._locomotion._stride * 0.25)
	_check(is_equal_approx(gait._walk_phase, 0.25), "NPC walk cycle advances by measured travel distance")
	var first_person: Guard = actors[0]
	var second_person: Guard = actors[1]
	_check(not is_equal_approx(first_person._personal_pace, second_person._personal_pace)
		and not is_equal_approx(first_person._locomotion._idle_phase, second_person._locomotion._idle_phase),
		"NPCs keep distinct personal pace and idle phase")


func _pose_weight(body: MeshInstance3D, prefix: String) -> float:
	var mesh := body.mesh as ArrayMesh
	var weight := 0.0
	for frame in range(body.get_blend_shape_count()):
		if mesh.get_blend_shape_name(frame).begins_with(prefix):
			weight += body.get_blend_shape_value(frame)
	return weight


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
	player.rotation.y = PI
	await physics_frame
	_check(mission._interaction_target() == null, "Facing away keeps the nearby ledger inactive")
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
	await _use_near(mission, Vector3(0, 0.04, 19))
	_check(mission._foyer_door.collision_layer == 1, "Foyer begins closed to an unregistered visitor")
	await _walk_forward(90)
	_check(mission.player.position.z > 17.4, "Closed foyer door blocks movement")

	await _use_near(mission, Vector3(-6.1, 0.04, 25.3))
	_check(not mission.visitor_pass, "Reception asks for an invitation or group name")
	mission.player.position = Vector3(6.4, 0.04, 26.75)
	mission.player.rotation.y = PI
	await physics_frame
	_check(mission._interaction_target() == null, "Facing away keeps the nearby invitation inactive")
	await _use_near(mission, Vector3(6.4, 0.04, 26.75))
	_check(mission.has_invitation, "Terrace offers a spare invitation")
	await _use_near(mission, Vector3(-6.1, 0.04, 25.3))
	_check(mission.visitor_pass, "An invitation qualifies for the visitor pass")
	await _use_near(mission, Vector3(0, 0.04, 19))
	_check(mission.foyer_open, "Visitor pass unlocks foyer door")
	await _walk_forward(170)
	_check(mission.player.position.z < 15.0 and not mission.is_staff_area(), "Open door leads into the public foyer")

	mission = await _start_mission(Mission.Job.CONSERVATORY, 0)
	for frame in range(78):
		mission.player.position = mission._society_member.position + Vector3(2.45, 0.03, 0)
		await physics_frame
	await _use_near(mission, Vector3(-6.1, 0.04, 25.3))
	_check(mission.knows_society and mission.visitor_pass and not mission.has_invitation, "Overheard group name gets a pass without an invitation")

	mission = await _start_mission(Mission.Job.CONSERVATORY, 0)
	mission.player.position = Vector3(0, 0.04, 18.25)
	await _wait_for_door(mission._foyer_door)
	_check(mission._foyer_door.collision_layer == 0 and not mission.visitor_pass, "Usher opens the foyer without a visitor pass")
	await _walk_forward(125)
	_check(mission.player.position.z < 15.0, "Player can follow the usher through the foyer opening")
	mission.player.position = Vector3(10.45, 0.04, 10.7)
	await _walk_forward(95)
	_check(mission.player.position.z < 8.5 and mission.is_staff_area(), "East aisle bypasses the central collection checkpoint")

	mission = await _start_mission(Mission.Job.CONSERVATORY, 1)
	await _use_near(mission, Vector3(-19.2, 0.04, 2.8), -PI / 2.0)
	_check(mission._delivery_door.collision_layer == 1, "Potting door begins locked")
	await _use_near(mission, Vector3(-24.95, 0.04, 7.0), PI / 2.0)
	_check(mission.has_shift_tag, "Delivery sign-in offers the shift tag")
	await _use_near(mission, Vector3(-19.2, 0.04, 2.8), -PI / 2.0)
	_check(mission.delivery_open and not mission.visitor_pass, "Shift tag opens the potting door")
	await _walk_forward(160)
	_check(mission.player.position.x > -15.0 and mission.is_staff_area(), "Potting door connects to the restricted collection")

	mission = await _start_mission(Mission.Job.CONSERVATORY, 1)
	mission.player.position = Vector3(-19.2, 0.04, 2.8)
	mission.player.rotation.y = -PI / 2.0
	await _wait_for_door(mission._delivery_door)
	_check(mission._delivery_door.collision_layer == 0 and not mission.has_shift_tag, "Groundskeeper opens the potting door without a shift tag")
	await _walk_forward(160)
	_check(mission.player.position.x > -15.0, "Player can enter during the groundskeeper’s round")


func _check_orchid_case() -> void:
	var mission := await _start_mission(Mission.Job.CONSERVATORY, 0)
	var orchid := Vector3(1, 0.04, 1.75)
	var release := Vector3(8.3, 0.04, 7.5)
	var relay := Vector3(11.65, 0.04, -1.4)
	var keeper := Vector3(-4.9, 0.04, -3.0)
	var ballast := Vector3(-14.7, 0.04, -1.0)
	await _use_near(mission, orchid)
	_check(not mission.primary_secured, "The sealed case prevents an immediate orchid pickup")
	await _use_near(mission, release)
	_check(mission.case_release_remaining() == 0, "The console requires the release code")
	await _use_near(mission, Vector3(-7.5, 0.04, 10.75), PI)
	_check(mission.knows_release_code, "The foyer show orders teach the release code")
	await _use_near(mission, release)
	_check(mission.case_release_remaining() >= 17, "The exhibit release opens a timed pickup window")
	await _use_near(mission, orchid)
	_check(not mission.primary_secured, "An open latch still leaves the pressure tray armed")
	await _use_near(mission, relay)
	_check(mission.tray_hold_remaining() >= 11, "The relay temporarily isolates the pressure tray")
	await _use_near(mission, orchid)
	_check(mission.primary_secured and not mission.has_exhibit_key, "The overlapping timers permit a pickup without the key or ballast")

	mission = await _start_mission(Mission.Job.CONSERVATORY, 0)
	await _use_near(mission, keeper)
	_check(not mission.has_exhibit_key, "The key cabinet starts locked to visitors")
	await _use_near(mission, Vector3(-27.3, 0.04, 5.0), PI)
	_check(mission.knows_release_code, "The delivery records also teach the release code")
	await _use_near(mission, release)
	await _use_near(mission, relay)
	for frame in range(13 * 60):
		await physics_frame
	await _use_near(mission, orchid)
	_check(not mission.primary_secured and mission.tray_hold_remaining() == 0 and mission.case_release_remaining() > 0,
		"The tray rearms independently of the latch")
	await _use_near(mission, relay)
	for frame in range(6 * 60):
		await physics_frame
	await _use_near(mission, orchid)
	_check(not mission.primary_secured and mission.case_release_remaining() == 0 and mission.tray_hold_remaining() > 0,
		"The latch reseals independently of the tray")

	mission = await _start_mission(Mission.Job.CONSERVATORY, 1)
	var custody := Vector3(6.7, 0.04, 14.65)
	await _use_near(mission, custody, PI)
	_check(not mission.has_key_authorization, "The custody desk requires a shift tag")
	await _use_near(mission, Vector3(-25.05, 0.04, 7.0), PI / 2.0)
	await _use_near(mission, keeper)
	_check(mission.has_shift_tag and not mission.has_exhibit_key, "The shift tag alone leaves the key cabinet locked")
	await _use_near(mission, custody, PI)
	await _use_near(mission, keeper)
	_check(mission.has_key_authorization and mission.has_exhibit_key, "Signing out at the custody desk opens the key cabinet")
	await _use_near(mission, ballast)
	_check(mission.has_case_ballast, "A matched ballast is available in the potting room")
	await _use_near(mission, orchid)
	_check(mission.case_key_unlatched and not mission.primary_secured, "The key unlatches the case for a separate pickup")
	await _use_near(mission, orchid)
	_check(mission.primary_secured and not mission.has_case_ballast and mission.tray_hold_remaining() == 0,
		"The key and ballast permit a pickup without timed controls")

	mission = await _start_mission(Mission.Job.CONSERVATORY, 0)
	for frame in range(35 * 60):
		if mission._key_cabinet_open():
			break
		await physics_frame
	await _use_near(mission, keeper)
	_check(mission.has_exhibit_key and not mission.has_shift_tag, "The guard’s inspection briefly opens the key cabinet to visitors")
	await _use_near(mission, orchid)
	await _use_near(mission, relay)
	await _use_near(mission, orchid)
	_check(mission.primary_secured and mission.case_key_unlatched, "The mechanical latch also works with an inspection hold")

	mission = await _start_mission(Mission.Job.CONSERVATORY, 1)
	await _use_near(mission, Vector3(-27.3, 0.04, 5.0), PI)
	_check(mission.knows_release_code, "A level glance over the delivery clipboard reads the orders")
	await _use_near(mission, ballast)
	await _use_near(mission, release)
	await _use_near(mission, orchid)
	_check(mission.primary_secured and not mission.has_exhibit_key and mission.tray_hold_remaining() == 0,
		"The timed latch also works with the ballast swap")


func _check_guard_calibration() -> void:
	var mission := await _start_mission(Mission.Job.CONSERVATORY, 0)
	var handover := Vector3(13.05, 0.04, 16.0)
	await _use_near(mission, handover)
	_check(not mission.tray_inspection_requested, "A calibration request requires the show orders")
	await _use_near(mission, Vector3(-7.5, 0.04, 10.75), PI)
	await _use_near(mission, handover)
	_check(mission.tray_inspection_requested and mission.tray_hold_remaining() == 0,
		"Handover queues the request until the collection guard arrives")
	for frame in range(50 * 60):
		if mission.tray_hold_remaining() > 0:
			break
		await physics_frame
	_check(not mission.tray_inspection_requested and mission.tray_hold_remaining() >= 15 and mission._collection_guard._stop_timer > 0.0,
		"The collection guard pauses at the tray to perform the requested calibration")
	for frame in range(60):
		await physics_frame
	var guard_body := mission._collection_guard.get_node("NPCModel/Body") as MeshInstance3D
	_check(_pose_weight(guard_body, "Idle_") > 0.99, "Collins holds his original stop pose during the calibration")
	await _use_near(mission, Vector3(1, 0.04, 1.75))
	_check(not mission.primary_secured, "A guard calibration leaves the latch locked")


func _use_near(mission: Mission, at: Vector3, yaw := 0.0) -> void:
	mission.player.position = at
	mission.player.rotation.y = yaw
	await physics_frame
	mission._interact(mission._interaction_target())
	await physics_frame


func _wait_for_door(door: StaticBody3D) -> void:
	for frame in range(35 * 60):
		if door.collision_layer == 0:
			return
		await physics_frame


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
