extends SceneTree

const Mission := preload("res://scripts/mission.gd")
const CENTER := Vector3(1, 0, 0)
var failed := false
var escaped := false
var steps := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error(message)
	else:
		print("PASS ", message)


func _run() -> void:
	for route in 2:
		await _play_route(route)
	await _pressure()
	for job in Mission.TITLES.size():
		await _sound(job)
	quit(1 if failed else 0)


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _walk(p, goal: Vector3) -> void:
	var direction: Vector3 = goal - p.position
	p.rotation.y = atan2(-direction.x, -direction.z)
	p.camera.rotation = Vector3.ZERO
	Input.action_press("move_forward")
	for tick in 620:
		if Vector2(p.position.x - goal.x, p.position.z - goal.z).length() < 0.1:
			break
		await physics_frame
	Input.action_release("move_forward")
	await _wait(9)
	if p.position.distance_to(goal) > 0.16:
		_check(false, "Missed waypoint %s at %s" % [goal, p.position])


func _play_route(route: int) -> void:
	var m := Mission.new()
	m.route = route
	root.add_child(m)
	escaped = false
	m.extracted.connect(func(): escaped = true)
	await _wait(5)
	var p := m.player
	var gate := m.gallery_gate
	var shape := (gate.get_child(0) as CollisionShape3D).shape as BoxShape3D
	_check(shape.size.z <= 0.06 and absf(gate.position.z - 16.7) < 0.2, "Thin south doors recessed into the wall")
	var space := m.get_world_3d().direct_space_state
	for x in [-1.4, 0.0, 1.4]:
		var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 1.2, 14), Vector3(x, 1.2, 18), 1)
		_check(space.intersect_ray(ray).get("collider") == gate, "Both leaves block passage")
		ray.exclude = [gate.get_rid()]
		_check(space.intersect_ray(ray).is_empty(), "No masonry behind the doors")
	for x in [-1.72, -1.62, 1.62, 1.72]:
		var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 1.2, 14), Vector3(x, 1.2, 18), 1)
		_check(not space.intersect_ray(ray).is_empty(), "Jamb meets masonry")
	_check(m.sounds.AIR.loop, "Gallery ventilation loops")
	if route == 0:
		await _walk(p, Vector3(1, 0, 13))
	await _walk(p, Vector3(1, 0, 2.38 if route == 0 else -2.38))
	var moth_position: Vector3 = m.get_node("Exhibit/Glass Moth").global_position
	p.camera.look_at(moth_position)
	await _wait(2)
	_check(m._interaction_target() == m.gallery_display and "Outside pressure" in m.prompt,
		"Route %d has a safe prompt aiming at the moth at %s" % [route, p.position])
	m._interact_requested = true
	await _wait(3)
	_check(m.primary_secured and not m._target_display.visible, "Moth collected from route %d" % route)
	if route == 1:
		await _walk(p, Vector3(-1.5, 0, -2.38))
		await _walk(p, Vector3(-1.5, 0, 4))
	await _walk(p, Vector3(0, 0, 13.65))
	p.camera.look_at(m.get_node("Extraction gate").global_position)
	m._interact_requested = true
	await _wait(3)
	_check(escaped and not m.sensor_triggered, "Route %d reached south gate with mat clear" % route)
	print("Last notice on route ", route, " = ", m.notice)
	m.free()
	await process_frame


func _pressure() -> void:
	var m := Mission.new()
	root.add_child(m)
	var p := m.player
	await _wait(4)
	for direction in [Vector3.LEFT, Vector3.RIGHT, Vector3.BACK, Vector3.FORWARD]:
		var ok := true
		for i in 56:
			p.position = CENTER + direction * (3.0 - i * 0.02)
			p.camera.look_at(m.get_node("Exhibit/Glass Moth").global_position)
			await _wait(3)
			ok = ok and not m.sensor_triggered and (m._interaction_target() == m.gallery_display) == (i > 0)
		_check(ok, "Aimed pickup from 2.98 to 1.90 m, beyond reach at 3 m, side %s" % direction)
		p.position = CENTER + direction * 1.82
		await _wait(4)
		_check(m.sensor_triggered, "Mat detected capsule at 1.82 m, side %s" % direction)
		p.position = CENTER + direction * 3.4
		await _wait(4)
		m.sensor_triggered = false
	p.position = CENTER + Vector3.BACK * 2.04
	p.camera.look_at(p.camera.global_position + Vector3.BACK)
	await _wait(2)
	_check(m._interaction_target() == null, "Turning away at 2.04 m defeats proximity pickup")
	# A thin partition must stop both aimed and proximity interactions.
	p.position = CENTER + Vector3.BACK * 2.0
	p.camera.look_at(m.get_node("Exhibit/Glass Moth").global_position)
	m._solid("Test wall", Vector3(1, 1.5, 1.3), Vector3(3, 3, 0.1), m._wall)
	await _wait(4)
	_check(m._interaction_target() == null, "Wall blocks both moth and plinth targeting")
	m.free()
	await process_frame


func _sound(job: int) -> void:
	var m := Mission.new()
	m.job = job
	root.add_child(m)
	m.set_physics_process(false)
	# Isolate the same wall, listener and floor from each map's geometry.
	m._solid("Test floor", Vector3(0, 49.9, 0), Vector3(16, 0.2, 22), m._floor)
	m._solid("Test screen", Vector3(0, 51.6, -4), Vector3(4, 3.2, 0.2), m._wall)
	var p := m.player
	p.position = Vector3(0, 50.01, 3)
	p.rotation = Vector3.ZERO
	p.footstep.connect(func(_at, _low): steps += 1)
	var guard = m._guards[0]
	guard.position = Vector3(0, 50, -6)
	await _wait(4)
	var title: String = Mission.TITLES[job]
	_check(m._nearest_guard(p.position, 14.0) == null and not guard._has_sight(p), title + " blocks sight and distant coins")
	_check(m._nearest_guard(Vector3(0, 50, -1), 14.0) == guard, title + " muffled coin still audible at 5 m")
	guard.position = Vector3(0, 53, 1)
	_check(m._nearest_guard(p.position, 14.0) == null, title + " excludes listener upstairs")
	guard.position = Vector3(0, 50, -3)
	_check(m._nearest_guard(p.position, 14.0) == guard, title + " clear coin audible")
	steps = 0
	Input.action_press("move_forward")
	await _wait(48)
	_check(is_equal_approx(-p.velocity.z, 1.8) and steps > 0, title + " walks and makes steps")
	Input.action_press("run")
	await _wait(22)
	_check(is_equal_approx(-p.velocity.z, 4.1), title + " runs")
	Input.action_release("run")
	Input.action_press("crouch")
	await _wait(30)
	_check(is_equal_approx(-p.velocity.z, 1.12), title + " crouches")
	Input.action_release("crouch")
	p.position = Vector3(0, 50, -3.53)
	await _wait(24)
	var start := p.position
	steps = 0
	await _wait(90)
	_check(steps == 0 and p.position.distance_to(start) < 0.01, title + " stops silently at wall")
	Input.action_release("move_forward")
	m.free()
	await process_frame
