extends SceneTree

const Game := preload("res://scripts/game.gd")
const Mission := Game.Mission
const Kind := Mission.Kind
const Gazette := preload("res://scripts/gazette.gd")
var game := Game.new()
var failed := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if ok:
		print("PASS ", message)
	else:
		push_error(message)
		failed += 1


func _wait(count := 3) -> void:
	for tick in count:
		await physics_frame


func _key(action: String, down: bool) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = down
	Input.parse_input_event(e)
	await _wait(2)


func _tap(action: String) -> void:
	await _key(action, true)
	await _key(action, false)


func _run() -> void:
	root.add_child(game)
	for job in Mission.Job.values():
		game._brief(job)
		game._start(0)
		var m := game.mission
		await _wait(4)
		var arc := m.throw_arc
		_check(arc.stock.size() >= 3 and arc.dropped.is_empty(), "Untouched props in " + Mission.TITLES[job])
		for item in arc.stock.duplicate():
			var at: Vector3 = item.global_position
			var surface := arc._hit(at + Vector3.UP * 0.05, at - Vector3.UP * 0.14)
			_check(not surface.is_empty() and surface.normal.y > 0.9, "%s supported at %s" % [item.name, at])
			# Approach the finished furniture from a clear side.
			var reachable := false
			for dir in [Vector3.BACK, Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD]:
				m.player.position = Vector3(at.x, 0.03, at.z) + dir * 1.12
				await _wait(2)
				m.player.camera.look_at(at)
				if arc.pickup_target(m.player.camera, m.player.position) == item:
					reachable = true
					break
			_check(reachable, "%s reachable at %s" % [item.name, at])
			if not reachable:
				continue
			var kind: int = item.kind
			var before: int = m.pocket_counts[kind]
			await _tap("interact")
			_check(m.pocket_counts[kind] == before + 1 and m.selected == kind, "E selects the item once")
			if m.maplewood and kind == Kind.PAPER:
				await _key("throw_coin", true)
				_check(m.reading and not m.player.blending, "Reading inside a private house gives no cover")
				await _key("throw_coin", false)
				var comic := m.maplewood.keepsakes.items[0]
				_check(comic.visible, "Gazette leaves the neighbouring comic alone")
				m.player.camera.look_at(comic.global_position + Vector3.UP * 0.03)
				await _tap("interact")
				_check(not comic.visible, "Comic still works on the next press")
				m.player.position = Vector3(-45.15, 0.04, -4.9)
				await _wait(12)
				await _key("throw_coin", true)
				_check(m.player.blending, "Reading by the public market listing gives cover")
				await _key("throw_coin", false)
		_check("Yo-yo" in m.tools_text() and "Mint tin" in m.tools_text() and "Gazette" in m.tools_text(), "Field notes show all pocket items")
		if job == Mission.Job.GALLERY:
			await _exercise(m)
		game._board()
		await _wait()
	print("Pocket items • ", failed, " failures")
	quit(1 if failed else 0)


func _exercise(m: Mission) -> void:
	var arc := m.throw_arc
	var p := m.player
	var patrol := m._guards[0]
	p.position = Vector3(-14.45, 0.02, 13.55)
	p.rotation.y = 0
	p.camera.rotation = Vector3.ZERO
	await _wait()
	var observer := m._add_guard("Attendant", [Vector3(-14.45, 0, 8.55)])
	observer.rotation.y = PI
	await _wait(20)
	var ordinary := observer.suspicion
	await _tap("cycle_item")
	await _key("throw_coin", true)
	_check(m.reading and p.blending and not arc.has_preview(), "Read in place without aiming")
	observer.suspicion = 0
	await _wait(20)
	_check(ordinary > 4 and observer.suspicion > 0 and observer.suspicion < ordinary * 0.5, "Reading buys time at a distance without making Kit invisible")
	observer.position.z = 11.55
	observer.suspicion = 0
	await _wait(20)
	_check(is_equal_approx(ordinary, observer.suspicion), "A close look defeats the newspaper")
	Input.action_press("move_forward")
	await _wait(5)
	_check(not p.blending, "Walking breaks cover")
	Input.action_release("move_forward")
	await _key("throw_coin", false)
	_check(not m.reading and not arc.flying, "Folding the paper is harmless")

	# An isolated platform keeps regular patrols from competing with this guest.
	m._solid("Platform", Vector3(0, 49.9, 0), Vector3(40, 0.2, 40), m._floor)
	p.position = Vector3(0, 50.03, 4)
	p.rotation.y = 0
	p.camera.rotation.x = -0.98
	await _wait()
	await _tap("cycle_item")
	await _tap("cycle_item")
	await _key("throw_coin", true)
	_check(m.selected == Kind.YOYO and arc.has_preview(), "Aim the yo-yo")
	await _tap("cycle_item")
	await _key("throw_coin", false)
	_check(m.selected == Kind.TIN and not arc.flying and m.pocket_counts[Kind.YOYO] == 1, "Changing items cancels a throw")
	p.carrying_bulky = true
	await _tap("place_item")
	_check(arc.dropped.is_empty() and m.pocket_counts[Kind.TIN] == 1, "Full hands prevent placement")
	p.carrying_bulky = false
	await _tap("place_item")
	_check(arc.dropped.size() == 1 and m.pocket_counts[Kind.TIN] == 0 and not m.throw_seen, "Quiet placement spends only the tin")
	if arc.dropped.is_empty():
		return
	await _tap("interact")
	_check(m.pocket_counts[Kind.TIN] == 1 and arc.dropped.is_empty() and m.coins == 3, "Recover the same tin without creating coins")
	p.camera.rotation.x = -0.36
	patrol.use_baked_navigation = false
	patrol.position = Vector3(12, 50, 0)
	patrol.patrol = PackedVector3Array([patrol.position])
	patrol.rotation.y = 0
	m._add_visitor("Reader", [Vector3(0, 50, -1)], Color.WHITE)
	await _wait()
	_check(m._nearest_guard(Vector3(0, 50, 0), 7.0, true) == null, "A soft knock cannot reach the patrol")
	await _tap("throw_coin")
	await _wait(48)
	_check(patrol._following_coin() and m.diversion_reported and m.coins == 3, "A rattling tin draws the distant patrol")
	var edition := Gazette.new(m, "", 42, "en")
	_check("mint tin" in edition.lead + edition.account, "A witness reports the actual object")
	if not arc.dropped.is_empty():
		var at := arc.dropped[0].global_position
		var guest := m._add_visitor("Finder", [at + Vector3.BACK * 0.38], Color.WHITE)
		await _wait(70)
		_check(arc.dropped.is_empty() and not guest.coin_target.is_finite() and m.pocket_counts[Kind.TIN] == 0, "NPC keeps the thrown tin")
