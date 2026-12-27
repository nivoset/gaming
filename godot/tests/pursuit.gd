extends SceneTree

const Mission := preload("res://scripts/mission.gd")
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
	for i in 160:
		guard.tick(DT, p, false)
		await physics_frame
	_check(not guard.pursuing() and guard.can_investigate_coin() and not (guard.collision_layer & p.PURSUER_LAYER), "Search expires and releases the path")
	var staff := m._add_guard("Clerk", [start])
	staff.confirm_witness(p.camera.global_position)
	_check(not staff.pursuing(), "A civilian witness does not sprint")
	m.free()
	quit(1 if failed else 0)
