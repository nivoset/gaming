extends SceneTree

const Game := preload("res://scripts/game.gd")
const Mission := Game.Mission
const Bank := Mission.Bank
const Stage := Bank.Stage
const FILE := "user://bank-test.json"
var game := Game.new()
var m: Mission
var bank: Bank
var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failed = true


# Walk the entire route with the player's capsule, including the flights in
# both directions. Speed up the test by stepping the controller in batches.
func _walk(path: Array) -> void:
	var p := m.player
	Input.action_press("move_forward")
	Input.action_press("run")
	for point in path:
		var goal: Vector2 = point
		var distance := INF
		for i in 640:
			var delta := goal - Vector2(p.position.x, p.position.z)
			distance = delta.length()
			if distance < 0.08:
				break
			p.rotation.y = atan2(-delta.x, -delta.y)
			p._physics_process(1.0 / 60)
			if i % 60 == 0:
				await physics_frame
		_check(distance < 0.08, "Blocked walking to %s at %s" % [goal, p.position])
		p.velocity = Vector3.ZERO
		if distance >= 0.08:
			break
	Input.action_release("move_forward")
	Input.action_release("run")
	await physics_frame
	m._physics_process(1.0 / 60)


func _use(point: Vector3, expected: Stage) -> void:
	m.player.camera.look_at(point)
	var press := InputEventAction.new()
	press.action = "interact"
	press.pressed = true
	m._unhandled_input(press)
	m._physics_process(1.0 / 60)
	_check(bank.stage == expected, "Expected stage %d at %s, got %d / %s" % [expected, point, bank.stage, m.prompt])


func _pick(id: int, expected: Stage) -> void:
	_use(bank.mounts[bank.order.find(id)].position, expected)


func _visit_reception() -> void:
	await _walk([Vector2(-10.45, -8.6), Vector2(-10.45, -2.75), Vector2(Bank.RECEPTION.x, -2.75)])
	_use(Bank.RECEPTION + Vector3(0.19, 1.12, 0.14), Stage.PROOF)
	_check(bank.target == "register" and "Room 1" in m.prompt, "The attendant directs Kit to the certificate")
	await _walk([Vector2(Bank.VAULT_X, -2.75), Vector2(Bank.VAULT_X, -5.84)])
	_use(Vector3(Bank.VAULT_X, Bank.LOW + 1.38, Bank.GRILLE_Z + 0.19), Stage.PROOF)
	_check(bank.target == "gate" and "picture frame" in m.prompt, "The secure gate is a story beat")
	_check(bank.grille_view.current and bank.grille_view.position.z > Bank.GRILLE_Z, "Inspect from the customer side")
	_use(Vector3(Bank.VAULT_X, Bank.LOW + 1.38, Bank.GRILLE_Z + 0.19), Stage.PROOF)
	_check(m.player.camera.current, "Step back from the grille")
	_use(Vector3(Bank.VAULT_X, Bank.LOW + 1.38, Bank.GRILLE_Z + 0.19), Stage.PROOF)
	m.player.rotation.y = 0
	Input.action_press("move_forward")
	for i in 100:
		m.player._physics_process(1.0 / 60)
	Input.action_release("move_forward")
	m.player.velocity = Vector3.ZERO
	m._physics_process(1.0 / 60)
	_check(m.player.camera.current, "Moving cancels the close view")
	_check(m.player.position.z > Bank.GRILLE_Z and m.player.position.z < Bank.GRILLE_Z + 0.6,
		"The gate physically stops the player")
	var space := m.get_world_3d().direct_space_state
	for x in [-20.4, -18.7, -15.15, -13.7, -11.65]:
		var point := Vector3(x, Bank.LOW + 1.55, Bank.GRILLE_Z)
		var ray := PhysicsRayQueryParameters3D.create(point + Vector3.BACK, point + Vector3.FORWARD, Bank.GEOMETRY)
		_check(space.intersect_ray(ray).get("collider") == bank.get_node("Locked grille"), "Full grille span at %s" % x)
	var side := Vector3(Bank.RETURN_X, Bank.LOW + 1.55, -9.2)
	var query := PhysicsRayQueryParameters3D.create(side + Vector3.RIGHT, side + Vector3.LEFT, Bank.GEOMETRY)
	_check(not space.intersect_ray(query).is_empty(), "No passage around the grille from the stairs")
	_check(m.notice.is_empty() and not m.primary_secured, "Reception is public and cannot grant the first dollar")
	await _walk([Vector2(Bank.VAULT_X, -2.75), Vector2(-10.45, -2.75), Vector2(-10.45, -8.6), Vector2(-8, -8.6)])


# Test-only placement on the staff side. Walk the actual bridge and return,
# separately from the public routes that must never cross the locked grille.
func _check_strongroom() -> void:
	game._brief(Mission.Job.BANK)
	game._start(Bank.DIVIDEND)
	m = game.mission
	bank = m.bank
	m.set_physics_process(false)
	m.player.set_physics_process(false)
	m.player.position = Vector3(Bank.VAULT_X, Bank.LOW + 0.03, -8.56)
	await physics_frame
	var sight := m.player.camera.global_position
	var space := m.get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(sight, sight + Vector3.FORWARD * 13, Bank.GEOMETRY)
	var hit := space.intersect_ray(ray)
	_check(not hit.is_empty() and hit.position.z < -19 and hit.position.z > -20, "Open sightline to the rear boxes")
	await _walk([Vector2(Bank.VAULT_X, -12.14)])
	_check(absf(m.player.position.y - Bank.LOW - 0.51) < 0.07, "Standing on the threshold bridge")
	await _walk([Vector2(Bank.VAULT_X, -15), Vector2(-18.78, -15), Vector2(-18.78, -18.28),
		Vector2(Bank.VAULT_X, -18.28), Vector2(Bank.VAULT_X, -8.62)])
	_check(absf(m.player.position.y - Bank.LOW) < 0.08, "Return to the grille from inside")
	print("Checked strongroom passage, counting table aisles and return")


func _visit(job: int, alternate: bool) -> void:
	game._ui._screen.find_child("Job5", true, false).pressed.emit()
	game._ui._screen.find_child("Route%d" % job, true, false).pressed.emit()
	m = game.mission
	m.set_physics_process(false)
	m.player.set_physics_process(false)
	bank = m.bank
	await physics_frame
	if alternate:
		# Restarting discards evidence and keeps the selected job.
		m._confirm_notice("Hall porter", "player observed in the open")
		game._replay()
		m = game.mission
		m.set_physics_process(false)
		m.player.set_physics_process(false)
		bank = m.bank
		await physics_frame
	_check(bank.job == job and not bank.interrupted and m.notice.is_empty(), "Start fresh from board")
	_use(Bank.DESKS.kiosk + Vector3.UP, Stage.CLUE)
	await _walk([Vector2(0, 21), Vector2(0, 9)])
	var desk := "clinic" if job == Bank.DIVIDEND else "cup"
	var x: float = Bank.DESKS[desk].x
	await _walk([Vector2(x, 9), Vector2(x, Bank.DESKS[desk].z + 1.9)])
	_use(Bank.DESKS[desk] + Vector3.UP * 1.3, Stage.PROOF)
	if job == Bank.DIVIDEND and not alternate:
		await _walk([Vector2(x, 6), Vector2(-8, 6), Vector2(-8, -8.6)])
		await _visit_reception()
		await _walk([Vector2(-5.5, -8.6), Vector2(-5.5, -1), Vector2(-2, -1), Vector2(-2, -4.7)])
		_check(absf(m.player.position.y - Bank.LOW) < 0.1, "Descend to the booth")
		_use(Bank.DESKS.viewing + Vector3(-0.91, 1.1, 0.12), Stage.PROOF)
		_use(Bank.DESKS.viewing + Vector3(0, 1.1, 0.12), Stage.QUIZ)
		await _walk([Vector2(-2, -1), Vector2(-5.5, -1), Vector2(-5.5, -8.6), Vector2(-8, -8.6), Vector2(-8, 6)])
	elif job == Bank.DIVIDEND or not alternate:
		await _walk([Vector2(x, 8.5), Vector2(13, 8.5), Vector2(13, -9)])
		_check(absf(m.player.position.y - Bank.TOP) < 0.1, "Climb to the mezzanine")
		if job == Bank.DIVIDEND:
			await _walk([Vector2(13, -10.5), Vector2(-12, -10.5), Vector2(-12, -4.6), Vector2(-15, -4.6)])
			_use(Bank.DESKS.hearing + Vector3(0, 1.1, 0.12), Stage.QUIZ)
			await _walk([Vector2(-12, -4.6), Vector2(-12, -10.5), Vector2(13, -10.5)])
		else:
			await _walk([Vector2(15, -8), Vector2(17.5, -8)])
			_use(Bank.DESKS.rehearsal + Vector3(0, 1.1, 0.12), Stage.PROOF)
			_use(Bank.DESKS.rehearsal + Vector3(0.91, 1.1, 0.12), Stage.ANNOUNCE)
			await _walk([Vector2(15, -8), Vector2(13, -8)])
		await _walk([Vector2(13, 6)])
	if job == Bank.CUP:
		await _walk([Vector2(12, 6), Vector2(2.6, 6), Vector2(2.6, -2), Vector2(3.9, -2)])
		_use(Bank.DESKS.mic + Vector3.UP * 1.4, Stage.QUIZ)
		await _walk([Vector2(2.6, -2), Vector2(2.6, 6)])
	await _walk([Vector2(0, 5.6)])
	_check(absf(m.player.position.y) < 0.1, "Back on the hall floor")
	_pick(1, Stage.QUIZ)
	_pick(2, Stage.QUIZ)
	_check(m.notice.is_empty(), "Wrong answers are innocent")
	_pick(0, Stage.EXCHANGE)
	if alternate:
		await _walk([Vector2(0, 8)])
		_check(bank.stage == Stage.QUIZ and m.notice.is_empty(), "Walk away without a penalty")
		await _walk([Vector2(0, 5.6)])
		_pick(0, Stage.EXCHANGE)
		if job == Bank.DIVIDEND:
			_use(Bank.BOOK, Stage.EXCHANGE)
			_use(Bank.FRAME, Stage.QUIZ)
		else:
			_use(Bank.BOOK, Stage.QUIZ)
		_check(bank.interrupted and not m.notice.is_empty() and not bank.held.ledger.visible and not bank.held.frame.visible, "Stop a witnessed placement and restore notes")
		_pick(0, Stage.EXCHANGE)
	m._aiming_coin = true
	m._coin_requested = true
	m._physics_process(1.0 / 60)
	_check(not m._aiming_coin and not m.throw_arc.flying, "No coins while demonstrating")
	game._pause()
	await process_frame
	_check(bank.moves.is_empty() and bank.held.ledger.visible and bank.held.frame.visible, "Pause holds both dollars")
	game._resume()
	if job == Bank.DIVIDEND:
		_use(Bank.BOOK, Stage.EXCHANGE)
		_use(Bank.BOOK, Stage.EXCHANGE)
		_check(bank.moves.size() == 1, "One move per placement")
		_use(bank.collins.eye_position(), Stage.EXCHANGE)
		_use(Bank.FRAME, Stage.CLOSE)
	else:
		_use(Bank.FRAME, Stage.EXCHANGE)
		_use(Bank.BOOK, Stage.EXCHANGE)
		_use(bank.collins.eye_position(), Stage.CLOSE)
	_check(bank.first.visible and bank.modern.visible and not m.primary_secured, "Check both notes before closing")
	_use(Bank.BOOK, Stage.EXIT)
	_check(m.primary_secured and m.ghost_eligible() != alternate, "Recovery keeps evidence")
	var exit_x := 16 if job == Bank.CUP else 0
	await _walk([Vector2(0, 9), Vector2(exit_x, 9), Vector2(exit_x, 15)])
	_use(Vector3(exit_x, 1, 20), Stage.FINISHED)
	_check(game.screen == Game.Screen.DEBRIEF, "Print one Gazette on departure")
	game._next_chapter()
	_check(game.screen == Game.Screen.DIARY and game.mission == null, "Read the final memory")
	game._board()
	await process_frame


func _run() -> void:
	game._ui.clipping_path = FILE
	root.add_child(game)
	for job in 2:
		for alternate in [false, true]:
			await _visit(job, alternate)
			if failed:
				quit(1)
				return
			print("PASS ", Mission.ROUTES[Mission.Job.BANK][job], " alternate / interrupted = ", alternate)
	await _check_strongroom()
	game.free()
	if FileAccess.file_exists(FILE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
	await process_frame
	quit(1 if failed else 0)
