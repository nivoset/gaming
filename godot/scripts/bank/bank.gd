extends "res://scripts/bank/safe_deposit.gd"

const Guard := preload("res://scripts/guard.gd")
const START := Vector3(-1.65, 0.045, 21.35)
const DIVIDEND := 0
const CUP := 1
enum Stage { PROGRAMME, CLUE, PROOF, ANNOUNCE, QUIZ, EXCHANGE, CLOSE, EXIT, FINISHED }
# The two lines of sight are independent. Posing, prompts and rulings all
# consult the same schedule. A cue advances only on a committed action.
const CUES := [
	[
		{"title": "Nell steps up", "ledger": false, "frame": false},
		{"title": "“Eleanor Ward, Finishing Room.”", "ledger": true, "frame": true},
		{"title": "Nell takes her cheque", "ledger": true, "frame": false}
	],
	[
		{"title": "The clerk studies the crest", "ledger": true, "frame": false},
		{"title": "The families rise", "ledger": false, "frame": false},
		{"title": "The detail shot", "ledger": true, "frame": true}
	]
]
const SCHEDULES := [
	"Watched   1  neither   /   2  both   /   3  ledger",
	"Watched   1  ledger   /   2  neither   /   3  both"
]
const ACTIONS := {
	"ledger": "Slip A 486 into my ledger",
	"frame": "Put my K 712 in the frame",
	"answer": "Tell Collins “Ten past ten.”"
}
var stage: Stage = Stage.PROGRAMME
var job := DIVIDEND
var interrupted := false
var moves: Array[String] = []
var clerk: Guard
var photographer: Guard
var collins: Guard
var nell: Guard
var engraver: Guard
var held := {}
var cheque: Node3D
var souvenir: Node3D
var target := ""
var grille_view: Camera3D
var viewing_from: Vector3


func build(m) -> void:
	job = m.route
	shell()
	furnish()
	_cast(m)


func _cast(m) -> void:
	m._add_guard("Hall porter", PackedVector3Array([Vector3(-5, 0, -5.9), Vector3(2, 0, -5.9)]), Color("#335047"), Guard.Model.HAROLD)
	m._add_guard("Bank steward", PackedVector3Array([Vector3(-18, 0, 8), Vector3(-10, 0, 8)]), Color("#695744"), Guard.Model.HAROLD)
	clerk = _guest(m, "Bank clerk", Vector3(1.25, 0, 2.28), "#377770", Guard.Model.CONNIE)
	photographer = _guest(m, "Photographer", Vector3(-1.38, 0, 2.3), "#805336", Guard.Model.HAROLD)
	collins = _guest(m, "Officer Collins", Vector3(1.98, 0, 5.2), "#354454", Guard.Model.COLLINS)
	collins.rotation.y = PI / 2
	nell = _guest(m, "Nell Price", Vector3(-14.5, 0, 1.46), "#a14630", Guard.Model.MARGARET)
	engraver = _guest(m, "Cup engraver", Vector3(17.4, 0, 3.25), "#785e44", Guard.Model.HAROLD)
	# The press photographer carries a box camera on a strap.
	trim(Vector3(0, 1.21, -0.234), Vector3(0.25, 0.167, 0.092), INK, &"", 0, photographer)
	trim(Vector3(0, 1.312, -0.222), Vector3(0.24, 0.045, 0.082), IVORY, &"bronze", 0, photographer)
	round_part(Vector3(0.026, 1.21, -0.294), 0.073, 0.084, BRASS, &"bronze", true, photographer)
	round_part(Vector3(0.026, 1.21, -0.342), 0.059, 0.026, INK, &"", true, photographer)
	for side in [-1, 1]:
		trim(Vector3(side * 0.084, 1.37, -0.185), Vector3(0.018, 0.234, 0.018), INK, &"", 0, photographer).rotation.x = 0.45
	cheque = cash(nell, 3)
	cheque.position = Vector3(0, 1.06, -0.28)
	cheque.rotation.y = PI
	cheque.hide()
	souvenir = cash(ceremony, 0)
	souvenir.position = BOOK + Vector3(0, 0.065, -0.038)
	souvenir.rotation.x = -PI / 2
	souvenir.scale = Vector3.ONE * 0.83
	_guest(m, "Deposit attendant", RECEPTION + Vector3(-0.35, 0, -1.02), "#764634", Guard.Model.MARGARET)
	_guest(m, "Trustee", Vector3(-15, TOP, -7.68), "#735139", Guard.Model.HAROLD)
	_guest(m, "Reader", Vector3(17.6, TOP, -10.7), "#7b4260", Guard.Model.MARGARET)
	_guest(m, "Appointments host", Vector3(-2, LOW, -7.64), "#304857", Guard.Model.HAROLD)
	_guest(m, "Emcee", Vector3(3.9, 0, -4.6), "#964631", Guard.Model.CONNIE)
	for i in 3:
		_guest(m, "Teller %d" % i, Vector3((i - 1) * 4.56, 0, -9.28), "#456358", Guard.Model.CONNIE)
	m.groups.add(m, ["Finisher", "Machinist"],
		["Who gets to hold the first dollar?", "Anyone with a guest ribbon. I’d be afraid to sneeze."],
		[Vector3(6, 0, 7), Vector3(7.6, 0, 7)], [Vector3(5, 0, 10), Vector3(9, 0, 9)], ["#935742", "#615344"])
	for person in m._guards + m._visitors:
		person.use_baked_navigation = false
		person.collision_mask |= GLASS
		_contact(Vector3.UP * 0.014, Vector2(0.22, 0.14), 0.37, 0.57, person)


func _guest(m, role: String, at: Vector3, suit: String, model: int) -> Guard:
	return m._add_visitor(role, PackedVector3Array([at]), Color(suit), "", model)


func restricted(at: Vector3) -> bool:
	return absf(at.y) < 1.0 and at.z < -8.55 and absf(at.x) < 6.25


func exchanging() -> bool:
	return stage in [Stage.EXCHANGE, Stage.CLOSE]


func objective_text() -> String:
	match stage:
		Stage.PROGRAMME:
			return "Take the programme at Arthur’s striped kiosk, outside the front doors."
		Stage.CLUE:
			return "Meet Nell at Payroll, left of the main hall." if job == DIVIDEND else "Inspect the cup in the arcade, right of the main hall."
		Stage.PROOF:
			return "Take the west stairs down and follow the green runner to Room 1, or go up the east stairs and cross to the hearing." if job == DIVIDEND else "Pick a dedication at rehearsal up the east stairs, or bring the engraver to the lectern below the clock."
		Stage.ANNOUNCE:
			return "Read the corrected dedication at the lectern below the hall clock."
		Stage.QUIZ:
			return "Face the clock at the red table. Match the last digits and fold in my ledger."
		Stage.EXCHANGE:
			return "Face the ledger, frame or Collins on my right. One move each.\n" + SCHEDULES[job]
		Stage.CLOSE:
			return "Close my green ledger to keep the first dollar."
		_:
			return "Leave through the clock doors or the east arcade. Press E outside."


func inventory_text() -> String:
	if stage == Stage.PROGRAMME:
		return "My dollar  K 712"
	if stage == Stage.CLUE:
		return "Eleanor Ward  /  K 712" if job == DIVIDEND else "Workers’ Relief Fund  /  K 712"
	if stage in [Stage.PROOF, Stage.ANNOUNCE]:
		return "E. Ward  /  Apron 47" if job == DIVIDEND else "Workers’ Relief Fund  /  1938"
	if stage == Stage.QUIZ:
		return "Guest ribbon  /  …86  /  Star fold"
	if stage == Stage.EXCHANGE:
		if first.visible and modern.visible:
			return "Both notes placed"
		return "In hand   " + ("A 486  " if not first.visible else "") + ("K 712" if not modern.visible else "")
	return "First dollar  /  A 486"


func cue_text() -> String:
	if stage == Stage.QUIZ and target.begins_with("bill"):
		return "My ledger   ·   Ends in 86   ·   Fold through the star"
	if stage != Stage.EXCHANGE:
		return ""
	var cue: Dictionary = CUES[job][moves.size()]
	var watch := "Both look away"
	if cue.ledger:
		watch = "Both watched" if cue.frame else "Ledger watched"
	elif cue.frame:
		watch = "Frame watched"
	return "%d/3   ·   %s   ·   %s" % [moves.size() + 1, cue.title, watch]


func tick(m) -> void:
	var pressed: bool = m._interact_requested
	m._interact_requested = false
	var at: Vector3 = m.player.position
	# Ease out the daylight fill on the stairs. The hall keeps its original
	# exposure and the basement takes its colour from the practical lights.
	var level := smoothstep(0, -LOW, -at.y)
	var fill := lerpf(0.30, 0.158, level)
	if not is_equal_approx(bank_environment.ambient_light_energy, fill):
		bank_environment.ambient_light_energy = fill
		bank_environment.ambient_light_color = Color("#d1d8df").lerp(Color("#b7cde6"), level)
	if exchanging() and (at.distance_to(DESKS.table) > 3.65 or at.z < 3.6):
		_restore(m, "I gave the notes back. They’ll let me try again.")
	if stage == Stage.QUIZ and at.z < DESKS.table.z and at.distance_to(DESKS.table) < 3.65:
		target = ""
		m.prompt = "Come round to the red sign, facing the clock."
		return
	if stage == Stage.EXIT and at.z >= 13.38 and (absf(at.x) < 2.6 or absf(at.x - 16) < 2.6):
		m.prompt = "E   Leave by the clock steps" if at.x < 8 else "E   Join the tram queue"
		if pressed:
			stage = Stage.FINISHED
			m.extracted.emit()
		return
	target = _focus(m.player)
	if grille_view and grille_view.current:
		if pressed or target != "gate" or at.distance_to(viewing_from) > 0.09 or m._aiming_coin:
			m.player.camera.make_current()
			m._message_until = m.elapsed
			pressed = false
	if pressed and not target.is_empty():
		_act(m)
		target = _focus(m.player)
	m.prompt = _hint()
	if m.elapsed < m._message_until:
		m.prompt = m._message + ("\n" + m.prompt if not m.prompt.is_empty() else "")


func _focus(player: Player) -> String:
	var points := {}
	match stage:
		Stage.PROGRAMME:
			points.kiosk = DESKS.kiosk + Vector3.UP * 1.24
		Stage.CLUE:
			if job == DIVIDEND:
				points.clinic = DESKS.clinic + Vector3.UP * 1.32
			else:
				points.cup = DESKS.cup + Vector3.UP * 1.34
		Stage.PROOF:
			var desks := ["viewing", "hearing"] if job == DIVIDEND else ["rehearsal"]
			for id in desks:
				for i in 3:
					points[id + str(i)] = DESKS[id] + Vector3((i - 1) * 0.91, 1.11, 0.12)
			if job == CUP:
				points.mic = DESKS.mic + Vector3.UP * 1.4
		Stage.ANNOUNCE:
			points.mic = DESKS.mic + Vector3.UP * 1.4
		Stage.QUIZ:
			for i in 3:
				points["bill" + str(i)] = mounts[i].position
		Stage.EXCHANGE:
			points = {"ledger": BOOK + Vector3.UP * 0.06, "frame": FRAME, "answer": collins.eye_position()}
		Stage.CLOSE:
			points.ledger = BOOK + Vector3.UP * 0.06
	if player.position.y < LOW + 0.5 and stage < Stage.EXIT:
		points.register = RECEPTION + Vector3(0.19, 1.12, 0.14)
		points.gate = Vector3(VAULT_X, LOW + 1.38, GRILLE_Z + 0.19)
	var camera := player.camera
	var eye := camera.global_position
	var best := 0.82
	var choice := ""
	for id in points:
		var delta: Vector3 = points[id] - eye
		if delta.length_squared() > 10.24:
			continue
		var score := -camera.global_basis.z.dot(delta.normalized())
		if score <= best:
			continue
		var ray := PhysicsRayQueryParameters3D.create(eye, points[id], GEOMETRY | GLASS)
		if get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			choice = id
			best = score
	return choice


func _hint() -> String:
	if target.is_empty():
		return ""
	match target:
		"register": return "E   Ask the attendant about appointments"
		"gate": return "E   Step back" if grille_view and grille_view.current else "E   Look through the locked grille"
		"kiosk": return "E   Take the anniversary programme"
		"clinic": return "E   Check Nell’s staff photograph"
		"cup": return "E   Compare the rubbing to the engraving"
		"mic": return "E   Call the engraver to the microphone" if stage == Stage.PROOF else "E   Read the corrected dedication"
	if stage == Stage.CLOSE:
		return "E   Close the ledger on A 486"
	if stage == Stage.EXCHANGE:
		return "Already done" if target in moves else "E   " + ACTIONS[target]
	var i := int(target.right(1))
	if stage == Stage.QUIZ:
		return "E   Choose %s  ·  Fold across the %s" % [NOTES[order[i]], FOLDS[order[i]]]
	return "E   " + (CLAIMS[i] if job == DIVIDEND else CARDS[i])


func _act(m) -> void:
	if target == "register":
		if job == DIVIDEND and stage == Stage.PROOF:
			m._say("“Finishing Room? I have you in Room 1. Follow the green carpet.”", 4.5)
		elif job == DIVIDEND and stage == Stage.CLUE:
			m._say("“The foundry claims start at Payroll, upstairs.”")
		else:
			m._say("“The anniversary party? Back upstairs, under the clock.”")
		return
	if target == "gate":
		# Frame the real room through a gap between two bars. The camera
		# stays in front of the collision plane and Kit never moves.
		if not grille_view:
			grille_view = Camera3D.new()
			grille_view.name = "Through the grille"
			grille_view.fov = 25
			grille_view.position = Vector3(VAULT_X + 0.653, LOW + 1.68, GRILLE_Z + 0.116)
			add_child(grille_view)
			grille_view.look_at(Vector3(-15.53, LOW + 1.6, -16.61))
		viewing_from = m.player.position
		grille_view.make_current()
		m._say("All that steel. And the dollar I want is upstairs in a picture frame.", 4.5)
		return
	match stage:
		Stage.PROGRAMME:
			stage = Stage.CLUE
			m._say("Marriage notices. Eleanor Ward became Mrs Price." if job == DIVIDEND else "W.R.F. stood for the Workers’ Relief Fund.")
		Stage.CLUE:
			stage = Stage.PROOF
			m._say("Nell points to her apron. “Forty-seven. They made us sew those on ourselves.”" if job == DIVIDEND else "W.R.F. 1938. The directors paid for the plinth thirty years later.", 5)
		Stage.PROOF, Stage.ANNOUNCE:
			_prove(m)
		Stage.QUIZ:
			var pick: int = order[int(target.right(1))]
			if pick == 0:
				_begin(m)
			else:
				m._say("“Right number. Check which way it was folded.”" if pick == 1 else "“Right fold. Read the last two figures again.”")
		Stage.EXCHANGE:
			_move(m)
		Stage.CLOSE:
			first.hide()
			trim(BOOK + Vector3.UP * 0.088, Vector3(0.77, 0.04, 0.55), GREEN, &"oak", 0, ceremony)
			m.primary_secured = true
			stage = Stage.EXIT
			m._log("Ledger closed on A 486")
			m._say("A girl holds up her souvenir. “Mine ends in eighty-six. Yours ends in twelve.”", 6)


func _prove(m) -> void:
	if job == DIVIDEND:
		if not target.ends_with("1"):
			m._say("“Seventy-four worked in Packing. I was in Finishing.”" if target.ends_with("0") else "“That’s my pay slip. I was still a Ward when I bought the shares.”")
			return
		nell.position = Vector3(2.8, 0, -3.8)
		m._say("“Forty-seven. That’s me.” Nell pins the guest ribbon to my coat.", 5)
		m._log("Nell’s dividend approved")
	else:
		if target != "mic":
			if not target.ends_with("2"):
				m._say("“The directors bought the plinth.”" if target.ends_with("0") else "“That’s the date on the plinth. Look at the bowl.”")
				return
			stage = Stage.ANNOUNCE
			m._say("“Take this one down to the reader.”")
			return
		engraver.position = Vector3(2.8, 0, -3.8)
		plaque("WORKERS’ RELIEF FUND    •    1938", Vector3(3.9, 1.78, -4.96), 3.85)
		m._say("“Workers’ Relief Fund, 1938.” The engraver hears his sister’s name and hands me the ribbon.", 6)
		m._log("Dedication corrected")
	stage = Stage.QUIZ


func _begin(m) -> void:
	stage = Stage.EXCHANGE
	moves.clear()
	for mount in mounts:
		mount.hide()
	ceremony.show()
	souvenir.show()
	first.hide()
	modern.hide()
	if held.is_empty():
		for id in ["ledger", "frame"]:
			var side := -1 if id == "ledger" else 1
			var bill := cash(m.player.camera, 0 if side < 0 else 3)
			bill.position = Vector3(0.352 * side, -0.227, -0.42)
			bill.rotation.z = -side * 0.21
			bill.scale = Vector3.ONE * 0.48
			held[id] = bill
	for bill in held.values():
		bill.show()
	_pose()
	m._say("Collins, on my right. “The time, miss?”   Tab  ·  Watch order", 5)


func _pose() -> void:
	var cue: Dictionary = CUES[job][moves.size()]
	cheque.visible = job == DIVIDEND and moves.size() == 2
	clerk.social_target = clerk.position
	photographer.social_target = photographer.position
	clerk.social_focus = BOOK if cue.ledger else DESKS.mic
	photographer.social_focus = FRAME if cue.frame else (DESKS.mic if job == DIVIDEND else DESKS.cup)


func _move(m) -> void:
	if target in moves:
		return
	var cue: Dictionary = CUES[job][moves.size()]
	if target == "answer":
		m._say("“Ten past ten.”   Collins winds his watch.")
	elif cue[target]:
		var witness := clerk if target == "ledger" else photographer
		interrupted = true
		witness.confirm_witness(m.player.camera.global_position)
		m._confirm_notice(witness.patrol_name, "interrupted exchange")
		_restore(m, "%s saw my hand at the %s. Both notes returned. Try again." % [witness.patrol_name, target])
		return
	else:
		held[target].hide()
		if target == "ledger":
			souvenir.hide()
			first.show()
		else:
			modern.show()
		m._say("A 486 in the ledger." if target == "ledger" else "K 712 in the frame.")
	moves.append(target)
	if moves.size() == 3:
		stage = Stage.CLOSE
		m._say("K 712 in the frame. A 486 in my book.")
	else:
		_pose()


func _restore(m, reason: String) -> void:
	for bill in held.values():
		bill.hide()
	ceremony.hide()
	first.hide()
	modern.hide()
	for mount in mounts:
		mount.show()
	for person in [clerk, photographer]:
		person.social_target = Vector3.INF
		person.social_focus = Vector3.INF
		person.rotation.y = PI
	moves.clear()
	stage = Stage.QUIZ
	m._say(reason, 5)
