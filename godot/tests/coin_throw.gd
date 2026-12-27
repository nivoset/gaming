extends SceneTree

const Game := preload("res://scripts/game.gd")
const Mission := Game.Mission
const Guard := Mission.Guard
const START := Vector3(0, 50.03, 4)
var game := Game.new()
var m: Mission
var failed := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if ok:
		print("PASS ", label)
	else:
		push_error(label)
		failed += 1


func _wait(frames := 3) -> void:
	for i in frames:
		await physics_frame


func _key(pressed: bool, code := KEY_Q) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	await _wait()


func _place(guard: Guard, at: Vector3, yaw: float) -> void:
	guard.position = at
	guard.rotation.y = yaw
	guard.patrol = PackedVector3Array([at])
	guard.use_baked_navigation = false


func _run() -> void:
	seed(1972)
	root.add_child(game)
	game._brief(Mission.Job.GALLERY)
	game._start(0)
	m = game.mission
	# Keep physics, actual input, actor ticking and the HUD. Isolate sightlines
	# above the gallery without moving unrelated actors or changing the map.
	m._solid("Test floor", Vector3(0, 49.9, 0), Vector3(40, 0.2, 40), m._floor)
	var p := m.player
	p.position = START
	p.rotation = Vector3.ZERO
	var watcher := m._guards[0]
	var listener := m._guards[1]
	_place(watcher, Vector3(1, 50, -3), PI)
	_place(listener, Vector3(-4, 50, -3), 0)
	var guest := m._add_visitor("Test visitor", [Vector3(2, 50, 0)], Color.WHITE)
	var arc := m.throw_arc
	await _wait(8)
	await _key(true)
	var landing := arc.path[-1]
	_check(arc.has_preview() and not arc.flying and m.coins == 3, "Hold to preview without spending")
	_check(landing.z < -2 and absf(landing.y - 50.0) < 0.01 and arc.path[10].y > arc.path[0].y, "Ballistic rise and fall")
	p.camera.rotation.x = -0.5
	await _wait()
	_check(arc.path[-1].z > landing.z + 2, "Aiming down shortens the throw")
	var cancel := InputEventMouseButton.new()
	cancel.button_index = MOUSE_BUTTON_RIGHT
	cancel.pressed = true
	Input.parse_input_event(cancel)
	await _key(false)
	_check(not arc.has_preview() and not arc.flying and m.coins == 3, "Cancel then release keeps coin")
	_check(not m.throw_seen and not m.diversion_reported, "Cancelled aim leaves no report for the paper")
	_check(m._throw_witnesses.is_empty() and not guest.face.is_looking_elsewhere() and m.groups._busy == 0.0, "Cancelling causes no witness or loss of cover")
	cancel.pressed = false
	Input.parse_input_event(cancel)
	await _key(true)
	game._pause()
	game._resume()
	await _key(false)
	_check(not arc.has_preview() and not arc.flying and m.coins == 3, "Pause cancels a pending aim")
	p.camera.rotation = Vector3.ZERO
	var wall := m._solid("Partition", Vector3(0, 51.6, 1), Vector3(8, 3.2, 0.1), m._wall)
	await _key(true)
	_check(arc.path[-1].z > 1 and not watcher.sees_throw(p, false), "Wall stops path and hides thrower")
	wall.collision_layer = Mission.College.GLASS
	await _wait()
	_check(arc.path[-1].z > 1 and watcher.sees_throw(p, false), "Glass stops coin but permits sight")
	wall.collision_layer = 0
	await _wait()
	landing = arc.path[-1]
	await _key(false)
	_check(arc.flying and not arc.has_preview() and m.coins == 2, "Release launches one coin")
	_check(watcher in m._throw_witnesses and guest in m._throw_witnesses and listener not in m._throw_witnesses, "Witnesses sampled individually at release")
	_check(guest.face.is_looking_elsewhere() and listener._investigation_timer == 0, "Visitor looks at thrower before impact")
	watcher.rotation.y = 0
	await _key(true)
	await _key(false)
	_check(m.coins == 2, "Cannot queue a second coin in flight")
	await _wait(65)
	_check(not arc.flying and watcher._investigation_timer == 0, "Watching guard ignores impact even after turning away")
	_check(listener._investigation_stimulus == "coin sound" and listener._investigation_point.distance_to(landing) < 0.04, "Unaware guard investigates the previewed landing spot")
	_check(m._throw_witnesses.is_empty(), "Witness list ends with this throw")
	_check(m.throw_seen and m.diversion_reported, "The newspaper retains the witnessed diversion")
	watcher.position = Vector3(40, 50, 0)
	await _key(true)
	await _key(false)
	_check(m.coins == 2 and not arc.flying and "kept" in m.prompt, "A busy listener cannot waste another coin")
	_place(watcher, Vector3(1, 50, -3), 0)
	await _key(true)
	await _key(false)
	_check(arc.flying and watcher not in m._throw_witnesses, "Turning away before the next release works")
	_check(arc._clink.stream != null and arc._clink.position.distance_to(landing) < 0.04, "The first coin sounded at the predicted impact")
	wall.collision_layer = 1
	await _wait(35)
	_check(watcher._investigation_point.z > 1 and watcher._investigation_timer > 0, "Closing door intercepts moving coin")
	wall.collision_layer = 0
	p.carrying_bulky = true
	await _key(true)
	await _key(false)
	_check(m.coins == 1 and not arc.has_preview() and not arc.flying, "Full hands prevent aiming and spending")
	p.carrying_bulky = false
	m.coins = 0
	await _key(true)
	await _key(false)
	_check(not arc.flying and "No coins" in m.prompt, "Empty pocket")
	await _check_invitation()
	game._board()
	await process_frame
	print("Throwing and admission • ", failed, " failures")
	quit(1 if failed else 0)


func _check_invitation() -> void:
	game._brief(Mission.Job.CONSERVATORY)
	game._start(0)
	m = game.mission
	await _wait()
	await _key(true)
	await _key(false)
	_check(not m.throw_arc.flying and m.coins == 3, "No listener at the drive preserves all coins")
	m.knows_society = true
	m.player.position = Vector3(-6.1, 0.03, 25.3)
	await _wait()
	m.player.camera.look_at(m.get_node("Reception desk").global_position)
	await _key(true, KEY_E)
	await _key(false, KEY_E)
	var stand := m.get_node("Spare invitation") as StaticBody3D
	m.player.position = Vector3(6.4, 0.03, 27.15)
	await _wait()
	m.player.camera.look_at(stand.global_position)
	await _key(true, KEY_E)
	await _key(false, KEY_E)
	_check(m.visitor_pass and not m.has_invitation and m._interaction_target() != stand and stand.get_node("Pickup").visible,
		"Already registered guests leave spare invitations for others")
