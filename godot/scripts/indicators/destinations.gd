extends RefCounted

# Field notes point to the current job and known alternatives. Kit's Eye
# handles nearby doors, pocket items and other line-of-sight interactions.
const Mission := preload("res://scripts/mission.gd")
const Location := Mission.CleanExit.Location
const Symbols := preload("res://scripts/indicators/symbols.gd")

var points: Array[Dictionary] = []


func update(m: Mission) -> void:
	points.clear()
	if m.maplewood:
		_neighborhood(m)
	elif m.college:
		_campus(m.college)
	elif m.museum:
		_museum(m.museum)
	elif m.bank:
		_bank(m.bank)
	elif m.primary_secured:
		for item in m._interactables:
			if item.get_meta("interaction") == Mission.Interaction.EXIT:
				_add("South gate", item.global_position, Symbols.MINT)
	elif m.clean and m.clean.items[0].location == Location.BIN:
		_retrieve(m.clean.items[0])
	else:
		_add(m.TARGETS[m.job], m._target_display.global_position + Vector3.UP * 0.46)


func _add(title: String, at: Vector3, ink := Symbols.GOLD) -> void:
	points.append({"title": title, "at": at, "ink": ink})


func _retrieve(item: Mission.CleanExit.Item) -> void:
	_add("Bin · " + item.title, item.bin.global_position + Vector3.UP * 0.65, Symbols.MINT)


func _neighborhood(m: Mission) -> void:
	var block := m.maplewood
	if m.primary_secured:
		_add("Arthur’s Market", block.START + Vector3.UP, Symbols.MINT)
		return
	for item in m.clean.items:
		if item.location == Location.BIN:
			_retrieve(item)
		elif item.location == Location.ORIGINAL:
			_add(item.address.left(2) + "  " + item.title.capitalize(), item.spot())
	if not block.listing_collected:
		_add("Property listing", block._listing.global_position, Symbols.MINT)
	# Show useful nearby opportunities without drawing every door on the street.
	for i in m.clean.items.size():
		var item := m.clean.items[i]
		var door := block.doors[block.calls.DOORS[i]]
		if item.location == Location.ORIGINAL and block.listing_collected and not block.calls.used.has(i) \
				and m.player.position.distance_to(door.position) < 10.0:
			_add("Call at " + item.address.left(2), door.global_position, Symbols.MINT)
		if item.location == Location.CARRIED and m.player.position.distance_to(item.hatch.position) < 8.0:
			_add("Waste chute", item.hatch.global_position, Symbols.MINT)
		if not item.prepared and m.player.position.distance_to(item.model.global_position) < 8.0:
			_add(item.substitute.capitalize(), item.model.global_position + item.offset(), Symbols.PAPER)


func _campus(c: Mission.College) -> void:
	if c.solved:
		_add("Bus stop", c.Campus.START + Vector3.UP, Symbols.MINT)
		_add("Service lane", c.Campus.SERVICE_EXIT + Vector3.UP, Symbols.MINT)
		return
	var ids := []
	if c.scenario == c.EXAM:
		ids = ["exam_print", "exam_records"] if c.course_known else ["exam_notice", "print_docket"]
	else:
		if not c.mascot_placed and not c.mascot_carried:
			ids.append("prop_table" if c.mascot_staged else "mascot")
		if not c.diploma_placed and not c.diploma_carried:
			ids.append("diploma")
		if c.diploma_carried or c.mascot_carried:
			ids.append("podium")
	for id: String in ids:
		var station := c.stations[id]
		if station.visible:
			_add(station.name, station.global_position)


func _museum(m: Mission.Museum) -> void:
	var ids := []
	if m.solved:
		ids = ["garden_exit", "school_exit"]
		if m._case_stashed:
			ids = ["ticket"]
		elif m.scenario == m.OPENING:
			ids.append("main_exit")
	elif m.scenario == m.CUP:
		if m.route_flags.has("evidence"):
			_add("Silver trolley", m.trolley.global_position + Vector3.UP * 1.25)
		else:
			ids = ["register", "demo", "photo"]
	elif m.method.is_empty():
		ids = ["label", "photo", "library"]
		var next := {"printed": "label", "loaded": "lecture", "approved": "mic",
			"proof": "curator" if m.route_flags.has("release") else "register",
			"slide": "projection", "number": "print"}
		for flag: String in next:
			if m.route_flags.has(flag):
				ids = [next[flag]]
				break
	for id: String in ids:
		_add(m.DESKS[id][1], m.stations[id], Symbols.MINT if m.solved else Symbols.GOLD)


func _bank(b: Mission.Bank) -> void:
	var desks := {}
	match b.stage:
		b.Stage.PROGRAMME: desks = {"kiosk": "Programme"}
		b.Stage.CLUE: desks = {"clinic": "Payroll"} if b.job == b.DIVIDEND else {"cup": "Cup"}
		b.Stage.PROOF:
			desks = {"viewing": "Room 1", "hearing": "Hearing"} if b.job == b.DIVIDEND else {"rehearsal": "Rehearsal", "mic": "Lectern"}
		b.Stage.ANNOUNCE: desks = {"mic": "Lectern"}
		b.Stage.QUIZ: desks = {"table": "Red table"}
		b.Stage.CLOSE: _add("Ledger", b.BOOK)
		b.Stage.EXIT:
			_add("Clock doors", Vector3(0, 1, 13.5), Symbols.MINT)
			_add("East arcade", Vector3(16, 1, 13.5), Symbols.MINT)
	for id: String in desks:
		_add(desks[id], b.DESKS[id] + Vector3.UP * 1.18)
