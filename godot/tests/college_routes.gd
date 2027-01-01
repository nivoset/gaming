extends SceneTree

const Game := preload("res://main.tscn")
const Mission := preload("res://scripts/mission.gd")
const Auditorium := preload("res://scripts/college/auditorium_layout.gd")
const College := preload("res://scripts/college/college.gd")
const Guard := preload("res://scripts/guard.gd")

var _game: Node
var _mission: Mission
var _failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_game = Game.instantiate()
	root.add_child(_game)
	await _exam_via_offices()
	await _exam_via_print_room()
	await _prank_via_foyer()
	await _prank_via_loading()
	await _prank_staged_owl_recovery()
	await _check_auditorium_rake()
	await _check_backstage_annex()
	await _check_stairs_and_cover()
	await _check_window_entries()
	await _check_closed_casements()
	await _exam_via_window()
	await _check_tree_entry()
	await _check_window_witness("Academic office window")
	await _check_window_witness("Residence elm")
	await _check_light_switches()
	quit(0 if _failures == 0 else 1)


func _start(job: int) -> void:
	_game._brief(Mission.Job.COLLEGE)
	_game._start(job)
	_mission = _game.mission
	await physics_frame
	await physics_frame
	_check(_mission.player.position.distance_to(College.Campus.START) < 0.12, "College job starts at the south bus stop")


func _exam_via_offices() -> void:
	await _start(College.EXAM)
	var initial_objective := _mission.college.objective_text()
	_check(initial_objective.contains("course notice or print job sheet"), "Exam objective directs the player to identify the packet")
	# Wait for the first pickup to close, so this route proves the office recovery.
	_mission.elapsed = College.PRINTS_COLLECTED_AT
	await physics_frame
	await physics_frame
	_check(_mission.college.printer_closed and not _mission.college.stations["exam_print"].visible,
		"Print collection ends and the office copy remains available")
	_check(not _mission.college.objective_text().contains("faculty copy in Records"),
		"Objective still asks the player to identify the packet after print collection ends")
	await _walk_path([Vector3(0, 0, -15.1), Vector3(-1.85, 0, -15.25)])
	await _use("exam_notice")
	_check(_mission.college.objective_text() != initial_objective
		and _mission.college.objective_text().contains("faculty copy in Records"),
		"Course notice identifies the packet and directs the player to Records after collection ends")
	await _walk_path([Vector3(-5, 0, -15.5), Vector3(-5, 3.2, -26.15), Vector3(-2, 3.2, -26.15),
		Vector3(-2, 3.2, -21.35), Vector3(4.7, 3.2, -21.35), Vector3(5.9, 3.2, -23.85)])
	await _use("exam_records")
	_check(_mission.primary_secured and _mission.college.last_exam_location == "exam_records", "Public stair leads to the upstairs final after print collection")
	await _walk_path([Vector3(4.7, 3.2, -21.35), Vector3(-2, 3.2, -21.35), Vector3(-2, 3.2, -26.15), Vector3(-5, 3.2, -26.15),
		Vector3(-5, 0, -15.5), Vector3(0, 0, -15.25), College.Campus.START])
	await _exit("Office route reaches debrief from the bus stop")


func _exam_via_print_room() -> void:
	await _start(College.EXAM)
	# The long east road needs a run to make the first collection.
	Input.action_press("run")
	await _walk_path([Vector3(0, 0, 24), Vector3(37.4, 0, 24), Vector3(37.4, 0, -35), Vector3(8, 0, -35), Vector3(8.2, 0, -29.25)])
	Input.action_release("run")
	await _use("print_docket")
	_check(_mission.college.course_known, "Print-room docket independently identifies the final")
	_check(_mission.college.objective_text().contains("print room or Records"),
		"Print job sheet updates the objective and preserves the Records route")
	await _walk(Vector3(7.65, 0, -28.55))
	await _use("exam_print")
	_check(_mission.primary_secured and _mission.college.last_exam_location == "exam_print", "Service entrance reaches the print packet before pickup")
	await _walk_path([Vector3(8, 0, -35), College.Campus.SERVICE_EXIT])
	await _exit("Print route reaches debrief from the service lane")


func _prank_via_foyer() -> void:
	await _start(College.PRANK)
	await _walk_path([Vector3(0, 0, 9), Vector3(-19.7, 0, 9.1)])
	await _use("diploma")
	await _use("mascot")
	_check(_mission.player.carrying_bulky and _mission.college.diploma_carried, "Owl uses bulky carry and the diploma fits in a pocket")
	await _walk_path([Vector3(-10.4, 0, 9.1), Vector3(0, 0, 9), Vector3(26.6, Auditorium.stalls_height(9), 9), Vector3(26.6, Auditorium.STAGE_HEIGHT, -3.25)])
	await _use("podium")
	_check(_mission.primary_secured and not _mission.player.carrying_bulky, "Both props can reach the podium from the public foyer")
	await _walk_path([Vector3(26.6, Auditorium.stalls_height(9), 9), Vector3(0, 0, 9), College.Campus.START])
	await _exit("Foyer prank route reaches debrief from the bus stop")


func _prank_via_loading() -> void:
	await _start(College.PRANK)
	await _walk_path([Vector3(0, 0, 9), Vector3(-19.7, 0, 9.1)])
	await _use("diploma")
	await _use("mascot")
	await _walk_path([Vector3(-21, 0, 9.1), Vector3(-22.4, 0, 8.25), Vector3(-22.4, 0, 6.55),
		Vector3(-21, 0, 6.55), Vector3(-21, 0, -11.6), Vector3(13.85, 0, -11.6),
		Vector3(13.85, 0, -19.05), Vector3(27, 0, -19.05), Vector3(27, 0, -7.7)])
	await _use("prop_table")
	_check(_mission.college.mascot_staged and not _mission.player.carrying_bulky, "Backstage table safely holds the bulky prop")
	await _use("prop_table")
	_check(_mission.college.mascot_carried and not _mission.college.mascot_staged, "Staged prop can be retrieved")
	await _walk_path([Vector3(26.45, 0, -7.4), Vector3(26.45, Auditorium.STAGE_HEIGHT, -5.35)])
	await _use("podium")
	_check(_mission.primary_secured, "Both props can reach the podium from the loading door")
	await _walk_path([Vector3(26.45, 0, -7.4), Vector3(27, 0, -12.55), Vector3(37.4, 0, -12.55), College.Campus.SERVICE_EXIT])
	await _exit("Backstage prank route reaches debrief from the service lane")


func _prank_staged_owl_recovery() -> void:
	await _start(College.PRANK)
	# Both routes are walked above. Isolate the split delivery and aim here.
	var player := _mission.player
	player.position = Vector3(-19.7, 0.04, 9.1)
	await physics_frame
	await _use("mascot")
	player.position = Vector3(27, 0.04, -7.7)
	await physics_frame
	await _use("prop_table")
	var staged_pos: Vector3 = _mission.college._held_mascot.global_position
	_check(staged_pos.x < _mission.college.stations["prop_table"].position.x
		and is_equal_approx(staged_pos.y, _mission.college.stations["prop_table"].position.y + 0.27)
		and is_equal_approx(_mission.college._held_mascot.rotation.y, PI * 0.5),
		"Staged owl rests on the tabletop near edge facing the loading passage")
	player.position = Vector3(26.45, Auditorium.STAGE_HEIGHT, -5.35)
	await physics_frame
	await _use("podium")
	var podium_instructions := _mission.prompt.to_lower()
	_check(podium_instructions.contains("collect the staged owl backstage")
		and podium_instructions.contains("bring the mock diploma from the residence common room")
		and not podium_instructions.contains("bring the owl and mock diploma"),
		"Instructions send the player to both correct locations after staging only the owl")
	_mission.player.position = Vector3(-19.7, 0.04, 9.1)
	_mission.player.velocity = Vector3.ZERO
	await physics_frame
	await _use("diploma")
	player.position = Vector3(26.45, Auditorium.STAGE_HEIGHT, -5.35)
	player.velocity = Vector3.ZERO
	await physics_frame
	await _use("podium")
	_check(_mission.college.diploma_placed and not _mission.primary_secured
		and _mission.prompt.to_lower().contains("collect the staged owl backstage"),
		"Podium instructions name the staged owl after placing the diploma")
	player.position = Vector3(27, 0.04, -7.7)
	player.velocity = Vector3.ZERO
	await physics_frame
	_look_at(staged_pos + Vector3.UP * 0.82)
	await physics_frame
	_check(_mission.college.station_target(player) == _mission.college.stations["prop_table"],
		"Owl body can be targeted from the loading passage")
	await _press_interact()
	_check(_mission.college.mascot_carried and not _mission.college.mascot_staged,
		"Staged owl can be picked up from its west approach")
	await _walk_path([Vector3(26.45, 0, -7.4), Vector3(26.45, Auditorium.STAGE_HEIGHT, -5.35)])
	await _use("podium")
	_check(_mission.primary_secured, "Staged owl and already placed diploma complete the prank")


func _check_auditorium_rake() -> void:
	await _start(College.EXAM)
	_clear_cast()
	_check(not _mission.college.stations.has("podium"), "The stage is clear when there is no awards setup")
	var player := _mission.player
	player.position = Vector3(26.6, 0.05, 2.1)
	player.velocity = Vector3.ZERO
	await physics_frame
	var first_row := player.position.y
	var rear_z := 11.10
	_check(await _walk(Vector3(26.6, Auditorium.stalls_height(rear_z), rear_z))
		and player.position.y > first_row + 0.60, "The center aisle walks continuously up the audience rake")
	await _walk_path([Vector3(26.6, Auditorium.stalls_height(9), 9), Vector3(34.5, 0, 9)])
	_check(player.position.x > 34.2, "The audience rake connects to the east exit at grade")


func _check_backstage_annex() -> void:
	await _start(College.PRANK)
	_clear_cast()
	_mission.player.position = Vector3(27.0, 0.05, -11.85)
	_mission.player.velocity = Vector3.ZERO
	await _walk_path([Vector3(27.0, 0.0, -8.72), Vector3(22.20, 0.0, -8.72),
		Vector3(22.20, 0.0, -11.26), Vector3(19.99, 0.0, -11.26)])
	_check(_mission.player.position.x < 20.25 and _mission.college.restricted(_mission.player.position),
		"The loading passage connects to the restricted green room")
	await _walk_path([Vector3(22.23, 0.0, -11.26), Vector3(22.23, 0.0, -13.47)])
	var controls := _mission.college.light_controls
	for index in [2, 1]:
		var x: float = Auditorium.Backstage.DRESSING_X[index - 1]
		await _walk(Vector3(x, 0.0, -13.47))
		var door_id := "dressing_room_%d" % index
		var door: StaticBody3D = _mission.college.doors[door_id]
		var query := PhysicsRayQueryParameters3D.create(Vector3(x, 1.60, -13.47), Vector3(x, 1.60, -15.82), College.GEOMETRY)
		_check(_mission.get_world_3d().direct_space_state.intersect_ray(query).get("collider") == door,
			"Closed dressing room %d door blocks sight" % index)
		await _use_door(door_id)
		_check(await _walk(Vector3(x, 0.0, -15.47)), "Dressing room %d is walkable from the call hall" % index)
		var switch := controls.get_node("DressingRoom%dSwitch" % index) as StaticBody3D
		_check(await _use_light_control(switch) and _circuit_matches(controls._switches[switch], false),
			"Dressing room %d switch cuts its ceiling and mirror lights" % index)
		var hall := controls.get_node("CallHallSwitch") as StaticBody3D
		_check(_circuit_matches(controls._switches[hall], true), "The call hall stays lit when a dressing room is off")
		await _walk(Vector3(x, 0.0, -13.47))


func _check_stairs_and_cover() -> void:
	await _start(College.EXAM)
	var stairs := [
		[Vector3(-27, 0, -2.8), Vector3(-27, 3.2, 5.8), "Residence"],
		[Vector3(16.5, 0, -1.3), Vector3(16.5, 3.2, -9.2), "Auditorium balcony"],
		[Vector3(2.5, 0, -30.85), Vector3(2.5, 3.2, -21.4), "Academic service"],
	]
	for stair: Array in stairs:
		_mission.player.position = stair[0]
		_mission.player.velocity = Vector3.ZERO
		await physics_frame
		_check(await _walk(stair[1]), "%s stair reaches its upper floor" % stair[2])

	_mission.set_physics_process(false)
	var player := _mission.player
	var guard: Guard = _mission._guards[0]
	player.position = Vector3(-10.7, 0.04, 6)
	guard.position = Vector3(-13.3, 0.04, 6)
	await physics_frame
	_check(not guard._has_sight(player), "Residence masonry blocks NPC sight")
	for frame in range(48):
		player.velocity = Vector3(-2.7, -1.5, 0)
		guard.velocity = Vector3(2.7, -1.5, 0)
		player.move_and_slide()
		guard.move_and_slide()
		await physics_frame
	_check(player.position.x > -11.7 and guard.position.x < -12.3, "Solid residence wall stops both player and NPC bodies")
	player.position = Vector3(-10.7, 0.04, 1.75)
	guard.position = Vector3(-13.3, 0.04, 1.75)
	await physics_frame
	_check(guard._has_sight(player), "Clear residence pane permits NPC sight")
	for frame in range(48):
		player.velocity = Vector3(-2.7, -1.5, 0)
		guard.velocity = Vector3(2.7, -1.5, 0)
		player.move_and_slide()
		guard.move_and_slide()
		await physics_frame
	_check(player.position.x > -11.7 and guard.position.x < -12.3, "Clear glass still stops both bodies")


func _check_window_entries() -> void:
	var labels := ["Residence room window", "Academic office window", "Auditorium balcony window"]
	for label: String in labels:
		await _start(College.EXAM)
		_clear_cast()
		var path := await _aim_at_window(label)
		if label == labels[0]:
			_mission.player.carrying_bulky = true
			await _press_interact()
			_check(_mission.silk_lines == 1 and not _mission.college.windows.is_active(), "Bulky props prevent climbing without spending the line")
			_mission.player.carrying_bulky = false
		await _press_interact()
		_check(_mission.college.windows.is_active() and _mission.silk_lines == 0, "%s starts a climb and spends one line" % label)
		for frame in range(350):
			if not _mission.college.windows.is_active():
				break
			await physics_frame
		_check(_mission.player.position.distance_to(path[3]) < 0.14, "%s lands on the upper floor" % label)
		if label == labels[0]:
			await _walk_path([Vector3(-20.7, 3.2, 11.6)])
			await _use_door("dorm_east_room_17")
			await _walk_path([Vector3(-23.3, 3.2, 11.6), Vector3(-23.3, 3.2, 6.5), Vector3(-27, 3.2, 6.5)])
			_check(await _walk(Vector3(-27, 0, -2.8)), "Residence window connects to the indoor stair via the bedroom door")
		elif label == labels[2]:
			await _walk_path([Vector3(13.4, 3.2, 14.2), Vector3(32.5, 3.2, 14.2), Vector3(32.5, 3.2, 11.0),
				Vector3(35.06, 3.2, 11.0), Vector3(35.06, 0, 20.4)])
			_check(_mission.player.position.distance_to(Vector3(35.06, 0, 20.4)) < 0.24, "Auditorium balcony has an independent outdoor stair to grade")


func _exam_via_window() -> void:
	await _start(College.EXAM)
	_clear_cast()
	await _walk_path([Vector3(0, 0, -15.1), Vector3(-1.85, 0, -15.25)])
	await _use("exam_notice")
	await _walk_path([Vector3(0, 0, -15.1), Vector3(0, 0, -12.65), Vector3(8.4, 0, -12.65)])
	_look_at(_mission.college.windows.approaches["Academic office window"].focus)
	await _press_interact()
	for frame in range(350):
		if not _mission.college.windows.is_active():
			break
		await physics_frame
	await _walk_path([Vector3(6.55, 3.2, -17.5)])
	await _use_door("academic_faculty_office")
	await _walk_path([Vector3(4.3, 3.2, -17.5), Vector3(-0.3, 3.2, -17.5), Vector3(-0.3, 3.2, -21.6),
		Vector3(5.1, 3.2, -21.6), Vector3(5.9, 3.2, -23.85)])
	await _use("exam_records")
	_check(_mission.primary_secured and _mission.silk_lines == 0, "Academic window provides a third full route to the final")
	await _walk_path([Vector3(4.7, 3.2, -21.35), Vector3(-2, 3.2, -21.35), Vector3(-2, 3.2, -26.15),
		Vector3(-5, 3.2, -26.15), Vector3(-5, 0, -15.5), Vector3(0, 0, -15.25), College.Campus.START])
	await _exit("Window exam route reaches debrief from the bus stop")


func _check_closed_casements() -> void:
	await _start(College.EXAM)
	var checks := [
		[Vector3(-12, 5.09, 1.75), Vector3.RIGHT, false],
		[Vector3(-12, 5.09, 12.8), Vector3.RIGHT, true],
		[Vector3(4, 5.09, -14), Vector3.BACK, false],
		[Vector3(8.4, 5.09, -14), Vector3.BACK, true],
		[Vector3(12, 5.09, 6.4), Vector3.LEFT, false],
		[Vector3(12, 5.09, 11.6), Vector3.LEFT, true],
	]
	var space := _mission.get_world_3d().direct_space_state
	for check: Array in checks:
		var at: Vector3 = check[0]
		var outside: Vector3 = check[1]
		var open: bool = check[2]
		var ray := PhysicsRayQueryParameters3D.create(at + outside, at - outside, College.GEOMETRY | College.GLASS)
		var hit := space.intersect_ray(ray)
		var closed_glass: bool = not hit.is_empty() and (hit["collider"] as StaticBody3D).collision_layer == College.GLASS
		_check(hit.is_empty() if open else closed_glass, "Casement at %s has %s" % [at, "clear opening" if open else "solid glass"])


func _check_tree_entry() -> void:
	await _start(College.PRANK)
	_clear_cast()
	var tree := _mission.college.windows.approaches["Residence elm"]
	await _walk_path([Vector3(0, 0, 16.5), Vector3(-5.4, 0, 12.3), tree.path[0]])
	_mission.silk_lines = 0
	_look_at(tree.focus)
	await _press_interact()
	_check(_mission.college.windows.active_label == "Residence elm" and _mission.silk_lines == 0, "The elm can be climbed without a silk line")
	for frame in range(500):
		if not _mission.college.windows.is_active():
			break
		await physics_frame
	_check(_mission.player.position.distance_to(tree.path[-1]) < 0.14, "The elm lands through the same open residence window")
	await _walk_path([Vector3(-20.7, 3.2, 11.6)])
	await _use_door("dorm_east_room_17")
	await _walk_path([Vector3(-23.3, 3.2, 11.6), Vector3(-23.3, 3.2, 6.5), Vector3(-27, 3.2, 6.5),
		Vector3(-27, 0, -3.3), Vector3(-27, 0, -4.0), Vector3(-21, 0, -4.0), Vector3(-21, 0, 6.55),
		Vector3(-22.4, 0, 6.55), Vector3(-22.4, 0, 8.25), Vector3(-19.7, 0, 9.1)])
	await _use("diploma")
	await _use("mascot")
	_check(_mission.college.diploma_carried and _mission.college.mascot_carried, "The climb connects to the prank supplies inside the residence")


func _check_window_witness(label: String) -> void:
	await _start(College.EXAM)
	_clear_cast()
	var path := await _aim_at_window(label)
	var spectator_at := path[0] + Vector3.BACK * 4.1
	var spectator := _mission._add_visitor("Student witness", [spectator_at], Color("#827357"), "", Guard.Model.COLLINS)
	spectator.rotation.y = PI
	await physics_frame
	await _press_interact()
	_check(_mission.college.windows.is_active() and not _mission.window_caught, "A nearby visitor looking away does not end the climb at " + label)
	spectator.rotation.y = 0.0
	for frame in range(8):
		await physics_frame
	_check(_mission.window_caught and _game.screen == _game.Screen.DEBRIEF and _mission.notice.begins_with("Student witness"),
		"A visitor who sees the climb at %s immediately ends the attempt" % label)


func _check_light_switches() -> void:
	await _start(College.PRANK)
	await _walk_path([Vector3(0, 0, 9), Vector3(-18.5, 0, 9.1), Vector3(-18.45, 0, 10.30)])
	var controls := _mission.college.light_controls
	var east := controls.get_node("LoungeEastSwitch") as StaticBody3D
	var north := controls.get_node("LoungeNorthSwitch") as StaticBody3D
	var lounge := controls._switches[east]
	var desk := controls._switches[controls.get_node("LoungeDeskSwitch") as StaticBody3D]
	_check(_circuit_matches(lounge, true) and _circuit_matches(desk, true), "Common room starts with ceiling lights and desk lamp powered at dusk")
	_check(await _use_light_control(east), "E targets the common room switch from the walking route")
	_check(_circuit_matches(lounge, false) and _circuit_matches(desk, true), "A wall switch cuts both ceiling beams and diffusers while the desk lamp stays lit")
	_check(east.get_node("Toggle").rotation.x > 0.0 and north.get_node("Toggle").rotation.x > 0.0, "Two wall switches display their shared circuit state")
	await _walk_path([Vector3(-19.15, 0, 9.7), Vector3(-22.05, 0, 9.2), Vector3(-22.05, 0, 7.1)])
	_check(await _use_light_control(north) and _circuit_matches(lounge, true), "Second wall switch restores both ceiling fixtures")
	var stage := controls.get_node("StageSwitch") as StaticBody3D
	var house := controls._switches[controls.get_node("HouseSwitch") as StaticBody3D]
	_mission.player.position = Vector3(23.78, 0.04, -7.55)
	_mission.player.velocity = Vector3.ZERO
	await physics_frame
	_check(await _use_light_control(stage), "Backstage switch is reachable from loading")
	_check(_circuit_matches(controls._switches[stage], false) and _circuit_matches(house, true), "Stage Fresnels switch independently of the audience lights")

	await _start(College.EXAM)
	controls = _mission.college.light_controls
	var faculty := controls.get_node("FacultySwitch") as StaticBody3D
	_mission.player.position = Vector3(4.36, 3.24, -16.38)
	_mission.player.velocity = Vector3.ZERO
	await physics_frame
	_look_at(faculty.global_position)
	await physics_frame
	_check(controls.target(_mission.player) == null, "Masonry prevents reaching an office switch through the wall")
	_mission.player.position = Vector3(9.20, 3.24, -16.78)
	_mission.player.velocity = Vector3.ZERO
	await physics_frame
	var faculty_desk := controls.get_node("FacultyDeskSwitch") as StaticBody3D
	_check(_circuit_matches(controls._switches[faculty_desk], true), "Desk lamp has a lit diffuser and downlight on a fresh attempt")
	_check(await _use_light_control(faculty_desk) and _circuit_matches(controls._switches[faculty_desk], false), "Lamp toggle switches off its own source")
	_check(_circuit_matches(controls._switches[faculty], true), "Toggling a desk lamp leaves the ceiling light on")


func _use_light_control(body: StaticBody3D) -> bool:
	_look_at(body.global_position)
	await physics_frame
	if _mission.college.light_controls.target(_mission.player) != body:
		return false
	var event := InputEventAction.new()
	event.action = &"interact"
	event.pressed = true
	_mission._unhandled_input(event)
	await physics_frame
	await physics_frame
	return true


func _circuit_matches(circuit, enabled: bool) -> bool:
	if circuit.enabled != enabled or circuit.lights.is_empty():
		return false
	for i in range(circuit.lights.size()):
		if circuit.lights[i].visible != enabled or (circuit.lenses[i].emission_energy_multiplier > 0.0) != enabled:
			return false
	return true


func _clear_cast() -> void:
	for observer in _mission._guards + _mission._visitors:
		_mission.remove_child(observer)
		observer.queue_free()
	_mission._guards.clear()
	_mission._visitors.clear()


func _aim_at_window(label: String) -> PackedVector3Array:
	var approach := _mission.college.windows.approaches[label]
	var actor := _mission.player
	actor.position = approach.path[0]
	actor.velocity = Vector3.ZERO
	await physics_frame
	_look_at(approach.focus)
	return approach.path


func _look_at(target: Vector3) -> void:
	var actor := _mission.player
	var offset := target - actor.camera.global_position
	actor.rotation.y = atan2(-offset.x, -offset.z)
	actor.camera.rotation.x = atan2(offset.y, Vector2(offset.x, offset.z).length())


func _press_interact() -> void:
	_mission._interact_requested = true
	await physics_frame
	await physics_frame


func _walk_path(points: Array) -> void:
	for point: Vector3 in points:
		if not await _walk(point):
			break


func _walk(to: Vector3) -> bool:
	var actor := _mission.player
	var start := actor.position
	var pace := LedgerPlayer.WALK_SPEED * (0.67 if actor.carrying_bulky else 1.0)
	var budget := ceili(start.distance_to(to) * Engine.physics_ticks_per_second / pace) + 120
	actor.camera.rotation.x = 0.0
	Input.action_press("move_forward")
	for frame in range(budget):
		var offset := to - actor.position
		if Vector2(offset.x, offset.z).length() < 0.18 and absf(offset.y) < 0.22:
			Input.action_release("move_forward")
			await physics_frame
			return true
		actor.rotation.y = atan2(-offset.x, -offset.z)
		await physics_frame
	Input.action_release("move_forward")
	var hits: Array[StringName] = []
	for index in range(actor.get_slide_collision_count()):
		hits.append(actor.get_slide_collision(index).get_collider().name)
	_check(false, "Walk %s to %s stopped at %s against %s" % [start, to, actor.position, hits])
	return false


func _use(id: String) -> void:
	var body: StaticBody3D = _mission.college.stations[id]
	_look_at(body.global_position)
	await physics_frame
	_check(_mission.college.station_target(_mission.player) == body, "Can target " + id + " at " + str(_mission.player.position))
	await _press_interact()


func _use_door(id: String) -> void:
	var door: StaticBody3D = _mission.college.doors[id]
	_look_at(door.global_position)
	await physics_frame
	await _press_interact()
	_check(door.collision_layer == 0, "Can open " + id.replace("_", " "))


func _exit(description: String) -> void:
	_mission._interact_requested = true
	await physics_frame
	await physics_frame
	_check(_game.screen == _game.Screen.DEBRIEF, description)


func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS ", description)
	else:
		_failures += 1
		push_error("FAIL " + description)
