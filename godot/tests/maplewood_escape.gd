extends SceneTree

## Each run starts at Arthur's. Only steer Kit and use doors.
const Mission := preload("res://scripts/mission.gd")
var mission: Mission
var officer: Mission.Guard
var failed := false
var lost_frame := -1
var search_frame := -1
var clear_frame := -1
var last_sighting := Vector3.INF
var reached := false
var full_budget := true


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error(message)
	else:
		print("PASS ", message)


func _advance() -> void:
	await physics_frame
	if mission.route != 0:
		return
	var frame := Engine.get_physics_frames()
	if officer.approaching_sighting():
		if lost_frame < 0:
			lost_frame = frame
			last_sighting = officer._last_seen
		full_budget = full_budget and officer.search_remaining() == officer.PURSUIT_MEMORY
		full_budget = full_budget and officer._last_seen == last_sighting and mission.exit_blocked()
	elif officer.search_remaining() > 0 and search_frame < 0:
		search_frame = frame
		reached = officer.position.distance_to(last_sighting) < 0.45
	elif not officer.pursuing() and search_frame >= 0 and clear_frame < 0:
		clear_frame = frame


func _run_to(points: Array[Vector2]) -> void:
	Input.action_press("run")
	Input.action_press("move_forward")
	mission.player.camera.rotation = Vector3.ZERO
	for target in points:
		for i in 60 * 12:
			var p := mission.player
			var heading := target - Vector2(p.position.x, p.position.z)
			if heading.length() < (0.44 if target == points[-1] else 0.39) or mission.attempt_lost():
				break
			p.rotation.y = atan2(-heading.x, -heading.y)
			await _advance()
	Input.action_release("move_forward")
	Input.action_release("run")
	for i in 15:
		await _advance()


func _start(shift: int) -> void:
	seed(1972)
	mission = Mission.new()
	mission.job = Mission.Job.MAPLEWOOD
	mission.route = shift
	root.add_child(mission)
	officer = mission.get_node("Officer Collins")
	for i in 6:
		await _advance()
	await _run_to([Vector2(-39, 0)])
	if shift == 0:
		await _run_to([Vector2(-2, 0), Vector2(-2, -7.85)])
	else:
		await _run_to([Vector2(6, 0), Vector2(7.2, 3), Vector2(7.2, 17.5)])
		for point in [Vector2(4.33, 17.5), Vector2(4.33, 8.7), Vector2(-4.4, 8.7)]:
			await _run_to([point])
	for i in 60 * 25:
		if officer.pursuing():
			break
		await _advance()
	_check(officer.pursuing() and officer.observing, "Collins spots Kit from his regular patrol")


func _shut_behind(rear: StaticBody3D, direction: float, threshold: float) -> void:
	var p := mission.player
	Input.action_press("run")
	Input.action_press("move_forward")
	p.rotation.y = PI if direction > 0 else 0.0
	for i in 60 * 6:
		if p.position.z * direction >= threshold:
			break
		await _advance()
	# Press interact as soon as Kit clears the leaf. A resident can briefly
	# occupy the doorway, so keep moving and retry while still in reach.
	for i in 11:
		var toward := rear.global_position - p.camera.global_position
		p.rotation.y = atan2(-toward.x, -toward.z)
		p.camera.rotation.x = atan2(toward.y, Vector2(toward.x, toward.z).length())
		var interact := InputEventAction.new()
		interact.action = "interact"
		interact.pressed = true
		Input.parse_input_event(interact)
		Input.flush_buffered_events()
		await _advance()
		interact.pressed = false
		Input.parse_input_event(interact)
		Input.flush_buffered_events()
		if rear.collision_layer != 0:
			break


func _morning() -> void:
	await _start(0)
	var leg := officer._waypoint
	var rear: StaticBody3D = mission.maplewood.doors.bennett_rear
	await _shut_behind(rear, -1, 24.52)
	_check(rear.collision_layer != 0 and officer.position.z < -21, "Shut Bennett's rear door with Collins in pursuit")
	await _run_to([Vector2(-2, -25.65), Vector2(5.36, -25.72), Vector2(5.36, -24.65)])
	Input.action_press("crouch")
	for i in 60 * 10:
		if clear_frame >= 0:
			break
		await _advance()
	_check(lost_frame > 0 and search_frame - lost_frame > 2 * 60 and full_budget,
		"The closed door costs Collins time without spending the four seconds or revealing Kit")
	_check(rear.collision_layer == 0 and reached and officer.position.z < -25,
		"Collins opens the door, reaches the last sighting and searches the rear lane")
	_check(clear_frame - search_frame + 1 == 4 * 60 and not mission.exit_blocked() and not mission.attempt_lost(),
		"Staying behind the privet for the entire search earns an escape")
	for i in 60 * 24:
		if officer._waypoint != leg:
			break
		await _advance()
	_check(officer._waypoint != leg and absf(officer.position.z) < 6.0, "Collins rejoins the pavement patrol")
	Input.action_release("crouch")
	mission.free()


func _night(use_cover: bool) -> void:
	await _start(1)
	var front: StaticBody3D = mission.maplewood.doors.viewing_front
	for point in [Vector2(1.64, 8.72), Vector2(1.64, 17.32), Vector2(0, 17.32), Vector2(0, 19.8), Vector2(1.25, 19.8)]:
		await _run_to([point])
	_check(front.get_meta("locked") and front.collision_layer != 0 and officer.position.z > 16,
		"Collins goes around the locked showroom front and intercepts Kit inside")
	var rear: StaticBody3D = mission.maplewood.doors.viewing_rear_kitchen
	await _shut_behind(rear, 1, 21.93)
	_check(rear.collision_layer != 0 and officer.pursuing(), "Shut the kitchen door during pursuit")
	if use_cover:
		await _run_to([Vector2(1.25, 24.31), Vector2(-6.65, 24.58), Vector2(-7.68, 26.02), Vector2(-7.68, 27.12)])
	else:
		await _run_to([Vector2(1.25, 25.75), Vector2(-7.68, 25.75), Vector2(-7.68, 27.12)])
	Input.action_press("crouch")
	for i in 60 * 10:
		if not mission.exit_blocked() or mission.attempt_lost():
			break
		await _advance()
	_check(rear.collision_layer == 0 and officer.position.z > 25, "Collins checks the south lane beyond the stair rail")
	if use_cover:
		_check(not mission.exit_blocked() and officer._last_seen.z < 23, "The stair screens the turn to the planter")
	else:
		_check(mission.caught_by == officer.patrol_name, "Crossing the open lane to the same planter leads to a catch")
	Input.action_release("crouch")
	mission.free()


func _run() -> void:
	await _morning()
	await _night(false)
	await _night(true)
	quit(1 if failed else 0)
