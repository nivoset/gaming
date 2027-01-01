extends SceneTree

const Mission := preload("res://scripts/mission.gd")
const FieldStatus := preload("res://scripts/indicators/field_status.gd")
const Location := Mission.CleanExit.Location
const HOMES := [Vector3(2.6, 0.04, -8.75), Vector3(19.11, 0.025, -15.2), Vector3(-5.2, 3.21, 14.35)]
const SUPPLIES := [Vector3(-6.85, 3.21, -10.9), Vector3(23.61, 0.03, -17.1), Vector3(-4.55, 0.03, 13.32)]
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if ok:
		print("PASS ", message)
	else:
		failures += 1
		push_error(message)


func _press(m: Mission, from: Vector3, to: Vector3) -> void:
	m.player.position = from
	m.player.camera.look_at(to)
	await physics_frame
	var probe := PhysicsShapeQueryParameters3D.new()
	probe.collision_mask = 1 | 8
	probe.shape = m.player._capsule
	probe.transform = m.player._shape.global_transform
	probe.transform.origin.y += 0.04
	for hit in m.get_world_3d().direct_space_state.intersect_shape(probe):
		_check(false, "Player at %s intersects %s" % [from, hit.collider.name])
	m._interact_requested = true
	m._physics_process(1.0 / 60)


func _level(job: Mission.Job, mode: int) -> Mission:
	var m := Mission.new()
	m.job = job
	m.route = mode
	root.add_child(m)
	m.set_physics_process(false)
	m.player.set_physics_process(false)
	for person in m._guards + m._visitors:
		person.hide()
	await physics_frame
	return m


func _round_trip(m: Mission) -> void:
	var gallery := m.job == Mission.Job.GALLERY
	var finishes := []
	m.extracted.connect(func(): finishes.append(true))
	for i in m.clean.items.size():
		var item := m.clean.items[i]
		var home: Vector3 = Vector3(1, 0.04, 2.38) if gallery else HOMES[i]
		var supply: Vector3 = Vector3(9.4, 0.04, 5.88) if gallery else SUPPLIES[i]
		var take_first := m.route == 1
		if take_first:
			await _press(m, home, item.home + Vector3.UP * (0.56 if gallery else 0.032))
			_check(item.location == Location.CARRIED and not item.covered, "Ordinary take " + item.title)
		await _press(m, supply, item.model.global_position + Vector3.UP * (0.56 if gallery else 0.08))
		_check(item.prepared and not item.model.visible, "Prepare " + item.substitute)
		await _press(m, home, item.home + Vector3.UP * (0.56 if gallery else 0.032))
		_check(item.covered and item.model.visible and item.model.global_position.is_equal_approx(item.home), "Cover " + item.title)
		var drop := item.hatch.position + item.hatch.basis.z * 0.85
		drop.y = home.y
		await _press(m, drop, item.hatch.position)
		if gallery:
			m._interact(m.gallery_gate)
		else:
			await _press(m, Mission.Maplewood.START, Mission.Maplewood.START + Vector3(1, 1, 0))
		_check(finishes.is_empty(), "Stashed goods block extraction")
		m.player.position = drop
		_check(item.location == Location.BIN and not m.primary_secured, "Chute to " + item.address)
		m.player.camera.look_at(item.bin.position)
		_check(not m.clean._aim(item.bin.position, item.bin), "Wall blocks bin from chute")
		_check(item.location == Location.BIN, "No through-wall recovery")
		if gallery:
			m._interact(m.gallery_display)
			_check(not m.primary_secured, "Cannot take replica")
		var yard := item.bin.position + item.bin.basis.z * 1.23
		yard.y = 0.04
		for repeat in 3:
			await _press(m, yard, item.bin.position + Vector3.UP * 0.18)
			_check(item.location == (Location.BIN if repeat == 1 else Location.CARRIED), "Direct bin interaction " + item.address)
	_check(m.clean.no_trace(), "No trace on route %d %s" % [m.route, m.clean.summary()])
	m.coins -= 1
	_check(not m.clean.no_trace(), "Lost coin counts")
	m.coins += 1
	if not gallery:
		var door := m.maplewood.doors.bennett_rear
		m.maplewood.operate(door)
		_check(not m.clean.no_trace(), "Restore the original door position")
		m.maplewood.operate(door)
		_check(m.clean.no_trace(), "Restoring the door clears the trace")
	if gallery:
		m._interact(m.gallery_gate)
	else:
		await _press(m, Mission.Maplewood.START, Mission.Maplewood.START + Vector3(1, 1, 0))
	_check(finishes.size() == 1, "Real goods unlock extraction")
	m.free()


func _pie_after(prior: String) -> void:
	var m := await _level(Mission.Job.MAPLEWOOD, 0)
	if prior == "comic":
		var comic := m.clean.items[0]
		await _press(m, HOMES[0], comic.home + Vector3.UP * 0.032)
		m.player.position = Mission.Maplewood.START
		var reader := m.get_node("Bennett reader") as Mission.Guard
		reader.show()
		reader.position = Vector3(1.15, 0, -9.18)
		reader.look_at(Vector3(comic.home.x, 0, comic.home.z))
		for tick in 14:
			m.clean.update(0.12, false)
		_check(reader._investigation_stimulus == "missing " + comic.title, "Reader investigates first")
	elif prior == "distraction":
		m._npc_found_item(m._guards[0], m._guards[0].position, 0)
	var first := m.clean.evidence
	var pie := m.clean.items[1]
	await _press(m, HOMES[1], pie.home + Vector3.UP * 0.032)
	m.player.position = Mission.Maplewood.START
	var baker := m.get_node("Whitmore baker") as Mission.Guard
	baker.show()
	baker.position = Vector3(19.6, 0, -15.24)
	baker.look_at(Vector3(pie.home.x, 0, pie.home.z))
	for tick in 14:
		m.clean.update(0.12, false)
	_check(baker._investigation_stimulus == "missing " + pie.title and m.notice.is_empty(),
		"Whitmore baker investigates after " + prior)
	_check(first.is_empty() or first == m.clean.evidence, "Original evidence retained")
	baker._investigation_timer = 0
	for tick in 15:
		m.clean.update(0.12, false)
	_check(baker._investigation_timer == 0, "No repeat alarm for the same discovery")
	if prior == "nothing":
		var second := m.get_node("Bennett reader") as Mission.Guard
		second.position = Vector3(19.15, 0, -15.35)
		second.show()
		second.look_at(Vector3(pie.home.x, 0, pie.home.z))
		for tick in 6:
			m.clean.update(0.12, false)
		second.rotate_y(PI)
		m.clean.update(0.12, false)
		second.rotate_y(PI)
		for tick in 6:
			m.clean.update(0.12, false)
		_check(second._investigation_timer == 0, "Interrupted glimpses do not accumulate")
		for tick in 6:
			m.clean.update(0.12, false)
		_check(second._investigation_stimulus == "missing " + pie.title, "Second observer discovers the same gap")
	m.free()


func _run() -> void:
	for prior in ["nothing", "comic", "distraction"]:
		await _pie_after(prior)
	for mode in 2:
		for job in [Mission.Job.MAPLEWOOD, Mission.Job.GALLERY]:
			var m := await _level(job, mode)
			await _round_trip(m)
	var scene := await _level(Mission.Job.MAPLEWOOD, 0)
	var item := scene.clean.items[0]
	await _press(scene, HOMES[0], item.home + Vector3.UP * 0.032)
	scene.player.position = Mission.Maplewood.START
	var reader: Node3D = scene.get_node("Bennett reader")
	reader.show()
	reader.position = Vector3(1.15, 0, -9.18)
	reader.look_at(Vector3(item.home.x, 0, item.home.z))
	scene.clean.update(0.12, false)
	_check(scene.clean.evidence.is_empty(), "A glimpse is not discovery")
	for i in 13:
		scene.clean.update(0.12, false)
	_check(not scene.clean.evidence.is_empty() and scene.notice.is_empty(), "Discovery without identifying Kit")
	await _press(scene, SUPPLIES[0], item.model.global_position + Vector3.UP * 0.08)
	scene.player.position = HOMES[0]
	scene.player.camera.look_at(item.spot())
	var hud := FieldStatus.new()
	var prompt := scene.clean.update(0.12, true)
	hud.update(scene)
	_check("WATCHED" in prompt and hud.sight == FieldStatus.Sight.WATCHED, "A civilian watching the swap changes the prompt and the eye")
	await _press(scene, HOMES[0], item.home + Vector3.UP * 0.032)
	hud.update(scene)
	_check(hud.sight == FieldStatus.Sight.IDENTIFIED and not scene.exit_blocked(), "The civilian identifies Kit without starting a pursuit alone")
	hud.free()
	_check(not scene.notice.is_empty() and not scene.clean.evidence.is_empty(), "Witness sees late cover and remembers discovery")
	scene.free()

	scene = await _level(Mission.Job.MAPLEWOOD, 1)
	item = scene.clean.items[0]
	await _press(scene, SUPPLIES[0], item.model.global_position + Vector3.UP * 0.08)
	await _press(scene, HOMES[0], item.home + Vector3.UP * 0.032)
	await _press(scene, item.hatch.position + Vector3(0, -1.1, 1.12), item.hatch.position)
	reader = scene.get_node("Bennett reader")
	reader.show()
	reader.position = Vector3(1.15, 0, -9.18)
	reader.look_at(Vector3(item.home.x, 0, item.home.z))
	scene.player.position = HOMES[0]
	for i in 20:
		scene.clean.update(0.12, false)
	_check(scene.notice.is_empty() and scene.clean.evidence.is_empty(), "Covered table and empty hands pass inspection")
	await _press(scene, Vector3(-3.65, 0.04, -25.6), item.bin.position)
	scene.player.position = HOMES[0]
	for i in 20:
		scene.clean.update(0.12, false)
	_check(not scene.notice.is_empty(), "Carrying the goods back past the reader is conspicuous")
	scene.free()
	quit(1 if failures else 0)
