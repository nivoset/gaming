extends SceneTree

const Mission := preload("res://scripts/mission.gd")
const Game := preload("res://scripts/game.gd")
const Guard := Mission.Guard
const DT := 1.0 / 60.0
var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, detail: String) -> void:
	if not ok:
		failed = true
		push_error(detail)
	else:
		print("PASS ", detail)


func _run() -> void:
	var m := Mission.new()
	root.add_child(m)
	m.set_physics_process(false)
	var p := m.player
	p.set_physics_process(false)
	var guard := m._guards[0]
	var start := Vector3(0, 50, 8)
	m._solid("Test floor", Vector3(0, 49.9, 0), Vector3(30, 0.2, 30), m._floor)
	guard.use_baked_navigation = false
	guard.position = start
	guard.patrol = PackedVector3Array([start])
	guard.rotation.y = 0
	p.position = Vector3(0, 50, 0)
	await physics_frame
	await physics_frame
	guard.investigate(start, "coin sound")
	guard.suspicion = 99.8
	guard.tick(DT, p, false)
	_check(guard.pursuing() and m.pursuit_started and not m.notice.is_empty(), "Confirmed sight interrupts the coin search")
	var exits := []
	m.primary_secured = true
	m.extracted.connect(func(): exits.append(true))
	m._interact(m.gallery_gate)
	_check(exits.is_empty() and m._context_prompt(m.gallery_gate) == Mission.EXIT_BLOCKED, "A spotted thief cannot leave with the Moth")
	guard.investigate(start, "footsteps")
	_check(not guard.can_investigate_coin() and guard._investigation_timer == 0, "A pursuit outranks sound")
	for i in 60:
		guard.tick(DT, p, false)
		await physics_frame
	_check(guard.position.distance_to(start) > 3.8 and guard._move_speed > p.RUN_SPEED, "Guard closes at least 3.8 m in one second and outruns the player")
	var point := guard._last_seen
	m._solid("Test divider", Vector3(0, 51.6, 2), Vector3(20, 3.2, 0.2), m._wall)
	p.position.x += 4
	await physics_frame
	await physics_frame
	for i in 90:
		guard.tick(DT, p, false)
		await physics_frame
	_check(guard._last_seen == point and guard.position.z > 2.35 and not guard.observing, "Cover stops movement and live tracking")
	_check(guard.reaction.kind == Guard.Cue.SEARCHING, "A lost suspect gives a search cue")
	m._interact(m.gallery_gate)
	_check(guard.approaching_sighting() and guard.search_remaining() == Guard.PURSUIT_MEMORY and
		"checking last sighting" in m.pursuit_status(), "Travel to the last sighting spends no search time")
	# No navigation in this fixture. The new wall makes the sighting unreachable.
	for i in 120:
		if not guard.approaching_sighting():
			break
		guard.tick(DT, p, false)
		await physics_frame
	_check(exits.is_empty() and "Searching" in m.pursuit_status(), "The exit stays closed during the search")
	for i in ceili(Guard.PURSUIT_MEMORY / DT) - 2:
		guard.tick(DT, p, false)
		await physics_frame
	_check(m.exit_blocked(), "The guard searches for the full four seconds at the obstruction")
	for i in 2:
		guard.tick(DT, p, false)
		await physics_frame
	_check(not guard.pursuing() and guard.can_investigate_coin() and not (guard.collision_layer & p.PURSUER_LAYER), "Search expires and releases the path")
	m._interact(m.gallery_gate)
	_check(exits.size() == 1 and not m.ghost_eligible(), "Losing the patrol allows recovery without erasing the sighting")
	var staff := m._add_guard("Clerk", [start])
	staff.confirm_witness(p.camera.global_position)
	_check(not staff.pursuing(), "A civilian witness does not sprint")
	m._confirm_notice(staff.patrol_name, "witnessed a theft", staff)
	_check(guard.lookout_left > 0 and m._guards[1].lookout_left == 0, "Only nearby security hears an identification")
	guard.tick(DT, p, false, false)
	_check(not guard.pursuing() and "alerted" in m.pursuit_status(), "A report cannot reveal Kit through cover")
	guard.position = start
	guard.rotation.y = 0
	p.position = start + Vector3.FORWARD * 4
	guard.tick(DT, p, false, false)
	_check(guard.pursuing() and guard.lookout_left == 0, "An alerted officer must see Kit before giving chase in public")
	var last := guard._last_seen
	p.position = start + Vector3.BACK * 3
	for i in 300:
		guard.tick(DT, p, false, false)
		await physics_frame
		if not guard.approaching_sighting():
			break
	_check(guard.position.distance_to(last) < 0.45 and guard.search_remaining() >= 3.98,
		"An accessible sighting starts the countdown only on arrival")
	for i in 120:
		guard.tick(DT, p, false, false)
		await physics_frame
	p.position = guard.position + Vector3.FORWARD
	guard.tick(DT, p, false)
	_check(guard.observing and guard._last_seen != last, "Fresh sight updates the search destination")
	p.position = start + Vector3.BACK * 3
	guard.tick(DT, p, false, false)
	_check(guard.approaching_sighting() and guard.search_remaining() == Guard.PURSUIT_MEMORY,
		"Losing the suspect again resets the search budget")
	m.free()
	await _catch_at_display()
	quit(1 if failed else 0)


func _catch_at_display() -> void:
	var game := Game.new()
	root.add_child(game)
	game._ui.clipping_path = "user://pursuit-test.cfg"
	game._brief(Mission.Job.GALLERY)
	game._start(0)
	var m := game.mission
	m.set_physics_process(false)
	m.player.set_physics_process(false)
	var guard := m._guards[0]
	guard.use_baked_navigation = false
	guard.position = Vector3(1, 0.01, 3.7)
	guard.rotation.y = 0
	m.player.position = Vector3(1, 0.01, 2.38)
	m.player.camera.look_at(m.get_node("Exhibit/Glass Moth").global_position)
	await physics_frame
	await physics_frame
	_check("WATCHED" in m._context_prompt(m.gallery_display), "The take prompt warns about an eyewitness")
	m._interact_requested = true
	m._physics_process(DT)
	_check(m.primary_secured and guard.pursuing() and guard.suspicion < 5.0, "A witnessed lift starts pursuit immediately")
	_check(guard._investigation_timer == 0.0 and m.pursuit_started, "A guard follows the thief instead of inspecting the plinth")
	for i in 90:
		m._physics_process(DT)
		await physics_frame
	game._ui.update_hud(m)
	_check("Caught in" in game._ui._context.text and not m.attempt_lost(), "A close pursuit gives a visible chance to escape")
	_check(m.clean.items[0].discovered_by.has(guard) and m.clean.evidence.is_empty(), "An eyewitness does not rediscover the empty display")
	var glass := m._solid("Window", Vector3(1, 1, 2.88), Vector3(3, 2, 0.04), m._wall)
	glass.collision_layer = Mission.College.GLASS
	await physics_frame
	for i in 190:
		m._physics_process(DT)
		await physics_frame
	_check(guard.observing and guard.close_time == 0 and not m.attempt_lost(), "Clear glass interrupts physical contact without hiding Kit")
	glass.collision_layer = 0
	await physics_frame
	for i in 175:
		m._physics_process(DT)
		await physics_frame
	_check(game.screen == Game.Screen.PLAYING, "Contact before the break does not count toward a later catch")
	for i in 10:
		m._physics_process(DT)
		await physics_frame
	_check(m.caught_by == guard.patrol_name and game.screen == Game.Screen.DEBRIEF, "Three seconds in reach ends the attempt")
	_check(not m.try_extract() and not m.ghost_eligible(), "A catch cannot also be an extraction")
	game._replay()
	_check(not game.mission.attempt_lost() and not game.mission.exit_blocked() and game.mission.notice.is_empty(), "Retry clears pursuit, capture and evidence")
	game._board()
	game.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://pursuit-test.cfg"))
