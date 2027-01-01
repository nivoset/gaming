extends SceneTree

const Game := preload("res://scripts/game.gd")
const Mission := Game.Mission
const SPOT := Vector3(0, 50, 0)
var failed := 0
var game := Game.new()


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if ok:
		print("PASS ", label)
	else:
		push_error(label)
		failed += 1


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _run() -> void:
	seed(1972)
	root.add_child(game)
	game._brief(Mission.Job.GALLERY)
	game._start(0)
	var m: Mission = game.mission
	var arc := m.throw_arc
	m._solid("Floor", SPOT - Vector3.UP * 0.1, Vector3(36, 0.2, 36), m._floor)
	m.player.position = SPOT + Vector3(0, 0.02, 7)
	var guest := m._add_visitor("Alice", [SPOT + Vector3.BACK * 1.9, SPOT + Vector3.FORWARD * 3], Color.WHITE)
	guest.use_baked_navigation = false
	var glass := m._solid("Glass", SPOT + Vector3(0, 1, 0.25), Vector3(4, 2, 0.03), m._wall)
	glass.collision_layer = Mission.College.GLASS
	m.coins = 2
	arc._drop(SPOT, Vector3.UP)
	await _wait(42)
	_check(arc.dropped.size() == 1 and not guest.coin_target.is_finite(), "Visitor cannot reach through glass")
	glass.collision_layer = 0
	var bend := 0.0
	for i in 155:
		await physics_frame
		bend = maxf(bend, guest.coin_bend)
	_check(arc.dropped.is_empty() and m.coins == 2 and bend > 0.9, "Visitor walks over, bends and keeps the coin")
	_check(not guest.coin_target.is_finite() and guest.coin_bend < 0.05, "Visitor stands and resumes the route")

	guest.patrol = PackedVector3Array([SPOT + Vector3.BACK * 0.45])
	guest.position = guest.patrol[0]
	guest.rotation.y = 0
	m.player.position = SPOT + Vector3(0, 0.02, 1.2)
	m.player.camera.look_at(SPOT)
	m.coins = 1
	arc._drop(SPOT, Vector3.UP)
	await _wait(39)
	_check(guest.coin_bend > 0.25 and not arc.dropped.is_empty(), "Coin stays available during the reach")
	m._interact_requested = true
	await _wait(55)
	_check(m.coins == 2 and arc.dropped.is_empty() and guest.coin_bend == 0, "Kit wins the race exactly once")
	guest.hide()
	m.player.position = SPOT + Vector3(0, 0.02, 14)
	var guard := m._add_guard("Doorman", [SPOT + Vector3.BACK * 4])
	guard.use_baked_navigation = false
	m.coins = 1
	arc._drop(SPOT, Vector3.UP)
	m._land_coin(SPOT)
	await _wait(230)
	_check(arc.dropped.is_empty() and m.coins == 1 and not guard._following_coin(), "Guard follows the clink and pockets the coin")
	await _wait(225)
	_check(guard.position.distance_to(guard.patrol[0]) < 0.35 and not is_finite(guard._post_yaw), "Guard returns to the original post")
	arc._drop(guard.position + Vector3.FORWARD * 0.4, Vector3.UP)
	await _wait(32)
	_check(guard.coin_target.is_finite(), "Guard starts reaching")
	guard._pursue(m.player.position)
	await _wait(26)
	_check(not guard.coin_target.is_finite() and arc.dropped.size() == 1 and guard.pursuing(), "Pursuit interrupts a pickup")
	game._board()
	await _wait(3)

	game._brief(Mission.Job.BANK)
	game._start(0)
	m = game.mission
	await _wait(10)
	var customers := m.bank.customers
	for visit in customers.people:
		if not visit.body.walking:
			continue
		var start := visit.body.global_position
		var at := start - visit.body.global_basis.z * 0.5
		at.y = 0
		m.throw_arc._drop(at, Vector3.UP)
		await _wait(38)
		_check(visit.body.coin_bend > 0, "Passing bank customer stops for change")
		await _wait(100)
		_check(m.throw_arc.dropped.is_empty() and visit.body.coin_bend == 0 and visit.body.global_position.distance_to(start) > 0.65, "Customer pockets the coin and continues the visit")
		break
	_check(m.events.any(func(line): return "customer pocketed" in line), "Bank customer pickup logged")
	game._board()
	await _wait(3)
	print("Coin finders • ", failed, " failures")
	quit(1 if failed else 0)
