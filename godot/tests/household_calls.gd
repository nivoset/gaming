extends SceneTree

const Mission := preload("res://scripts/mission.gd")
const Calls := preload("res://scripts/maplewood/household_calls.gd")
const PORCHES := [Vector3(-2, 0.03, -25.2), Vector3(16.7, 0.03, -16.31), Vector3(1.25, 0.03, 22.7)]
var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failed = true
	else:
		print("PASS ", label)


func _swap(m: Mission) -> void:
	for i in 3:
		var item := m.clean.items[i]
		var supply: Vector3 = [Vector3(-6.85, 3.21, -10.9), Vector3(23.61, 0.03, -17.1), Vector3(-4.55, 0.03, 13.32)][i]
		var home: Vector3 = [Vector3(2.6, 0.04, -8.75), Vector3(19.11, 0.025, -15.2), Vector3(-5.2, 3.21, 14.35)][i]
		m.player.position = supply
		m.player.camera.look_at(item.model.global_position + Vector3.UP * 0.08)
		await physics_frame
		m._interact_requested = true
		m._physics_process(1.0 / 60)
		m.player.position = home
		m.player.camera.look_at(item.home + Vector3.UP * 0.032)
		await physics_frame
		m._interact_requested = true
		m._physics_process(1.0 / 60)
		_check(item.covered and m.notice.is_empty(), "Swap during call " + item.title + " " + m.notice)
	m.player.position = Mission.Maplewood.START


func _run() -> void:
	for route in 2:
		await _check_houses(route, false)
		await _check_houses(route, true)
	quit(1 if failed else 0)


func _check_houses(route: int, swap: bool) -> void:
	var m := Mission.new()
	m.job = Mission.Job.MAPLEWOOD
	m.route = route
	root.add_child(m)
	m.set_physics_process(false)
	m.player.set_physics_process(false)
	var map := m.maplewood
	await physics_frame
	_check(map.calls.used.is_empty() and map.calls.reports.is_empty(), "Fresh household memory")
	_check(map.calls.option(m, map.doors.bennett_rear).is_empty(), "No pretext before reading the listing")
	m.player.position = Vector3(-45.15, 0.0, -4.8)
	m.player.camera.look_at(map.get_node("Folded property listing").global_position)
	m._interact_requested = true
	m._physics_process(1.0 / 60)
	_check(map.listing_collected, "Listing acquired through interaction")
	for i in 3:
		var door: StaticBody3D = map.doors[Calls.DOORS[i]]
		var closed := door.visible
		var resident := m.get_node(Calls.RESIDENTS[i]) as Mission.Guard
		resident.position = resident.patrol[1]
		m.player.position = PORCHES[i]
		m.player.camera.look_at(door.global_position)
		await physics_frame
		Input.action_press("focus_view")
		m._message_until = 0
		m._physics_process(1.0 / 60)
		_check(Calls.CALLS[i] in m.prompt, "Discover call at " + door.name)
		m._interact_requested = true
		m._physics_process(1.0 / 60)
		_check(map.calls.used.has(i) and door.visible == closed, "Call leaves door unchanged")
		m._interact_requested = true
		m._physics_process(1.0 / 60)
		_check("again" in m.prompt, "Cannot repeat the call")
		Input.action_release("focus_view")
	m.player.position = Mission.Maplewood.START
	m.set_physics_process(true)
	for tick in 7 * 60:
		await physics_frame
	m.set_physics_process(false)
	for i in 3:
		var resident := m.get_node(Calls.RESIDENTS[i]) as Mission.Guard
		_check(resident.position.distance_to(resident.patrol[0]) < 0.7 and resident._stop_timer > 5,
			resident.patrol_name + " checks the other end of the room")
	_check(not m.evidence_recorded(), "Calling alone is not evidence")
	if swap:
		await _swap(m)
	m.set_physics_process(true)
	var returned := {}
	for tick in 24 * 60:
		await physics_frame
		if tick % 6 == 0:
			for label in Calls.RESIDENTS:
				var person := m.get_node(label) as Mission.Guard
				if person.position.distance_to(person.patrol[1]) < 0.55:
					returned[label] = true
	m.set_physics_process(false)
	for i in 3:
		var finder := m.get_node(Calls.RESIDENTS[i]) as Mission.Guard
		var contact := m.get_node(Calls.CONTACTS[i][route]) as Mission.Guard
		var item := m.clean.items[i]
		_check(not finder._answering and returned.has(finder.patrol_name),
			finder.patrol_name + " goes back to work")
		if swap:
			continue
		finder.position = finder.patrol[1]
		finder.look_at(Vector3(item.home.x, finder.position.y, item.home.z))
		map.keepsakes.take(map.keepsakes.items[i])
		m.clean.taken(i)
		for tick in 13:
			m.clean.update(0.12, false)
		_check(map.calls.reports.get(i) == contact and item.title in contact.remark,
			"Report reaches " + contact.patrol_name)
		_check(contact._listening > 0 and not contact.pursuing(), "Listener turns without pursuing Kit")
		_check(m.notice.is_empty() and m._guards[0].remark.is_empty(), "No accusation or streetwide alert")
	if swap:
		_check(m.clean.no_trace(), "No Trace after residents return " + m.clean.summary())
	m.free()
