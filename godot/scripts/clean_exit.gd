extends RefCounted

# Each real object has one location. The stand-in never becomes a second
# pickup, and the interior chute is strictly one-way.
enum Location { ORIGINAL, CARRIED, BIN }
const Fixtures := preload("res://scripts/stash_fixtures.gd")

class Item:
	var title: String
	var substitute: String
	var hint: String
	var address: String
	var home: Vector3
	var model: Node3D
	var hatch: StaticBody3D
	var bin: StaticBody3D
	var location := Location.ORIGINAL
	var prepared := false
	var covered := false
	var scrutiny := {}
	var discovered_by := {}

	func spot() -> Vector3:
		return home + offset()

	func offset() -> Vector3:
		return Vector3.UP * (0.53 if title == "Glass Moth" else 0.08)

var items: Array[Item] = []
var evidence := ""
var _doors := {}
var _mission
var _next_check := 0.0
var _watcher: Node3D
var _exposure := 0.0
var _recognised := false
var _action_watched := false


func _init(m) -> void:
	_mission = m
	if m.maplewood:
		for door in m.maplewood.doors.values():
			_doors[door] = door.visible
		var originals: Array = m.maplewood.keepsakes.items
		_place(originals[0], "Moonbound #6", "upstairs dresser", "02 rear",
			Vector3(-7.72, 4.02, -10.86), Vector3(-3.65, 1.13, -23.707), Vector3(-3.65, 0, -24.46), 0)
		_place(originals[1], "cake dome", "kitchen table", "03 rear",
			Vector3(23.55, 0.88, -18.08), Vector3(22.6, 1.12, -19.846), Vector3(22.6, 0, -20.58), 0)
		_place(originals[2], "sample ledger", "parlour sideboard", "05 west",
			Vector3(-4.57, 0.82, 14.4), Vector3(-8.396, 4.34, 12.04), Vector3(-9.18, 0, 12.04), PI / 2)
	else:
		_place(m._target_display, "study replica", "east shipping crate", "west of Collections",
			Vector3(9.18, 1.30, 4.36), Vector3(-9.96, 1.18, -2.2), Vector3(-12.39, 0, -2.2), PI / 2)


func _place(original: Node3D, substitute: String, hint: String, address: String, at: Vector3,
		hatch: Vector3, bin: Vector3, yaw: float) -> void:
	var item := Item.new()
	item.title = original.name if _mission.maplewood else "Glass Moth"
	item.substitute = substitute
	item.hint = hint
	item.address = address
	item.home = original.global_position
	item.model = Fixtures.stand_in(_mission, original, item.title, at)
	item.hatch = Fixtures.chute(_mission, hatch, yaw)
	item.bin = Fixtures.dustbin(_mission, bin, yaw + PI, address.left(2) if _mission.maplewood else "W")
	items.append(item)


func taken(index: int) -> void:
	var item := items[index]
	_move(item, Location.CARRIED)
	if item.prepared:
		_cover(item)
	_witness(item.spot(), "taking the " + item.title, index)


func _move(item: Item, destination: Location) -> void:
	item.location = destination
	_mission.primary_secured = items.all(func(entry): return entry.location == Location.CARRIED)
	item.bin.get_node("Tag").visible = destination == Location.BIN


func _cover(item: Item) -> void:
	item.covered = true
	item.model.global_position = item.home
	item.model.show()
	_mission._log("Left the " + item.substitute + " in place")


func _sees(person: Node3D, point: Vector3, reach: float) -> bool:
	if not person.is_visible_in_tree():
		return false
	var to: Vector3 = point - person.eye_position()
	return to.length_squared() < reach * reach and -person.global_basis.z.dot(to.normalized()) > 0.45 \
			and person._can_see_point(point)


func _can_identify(person: Node3D, point: Vector3, reach: float) -> bool:
	return _sees(person, point, reach) and person.sees_throw(_mission.player, _mission.in_mist())


func _observer(point: Vector3, reach: float) -> Node3D:
	for person in _mission._guards + _mission._visitors:
		if _can_identify(person, point, reach):
			return person
	return null


func watched() -> bool:
	return _action_watched or (_watcher != null and (_recognised or _exposure >= 0.3))


func action_prompt(label: String, point: Vector3) -> String:
	_action_watched = _observer(point, 4.0) != null
	return label + ("   •   WATCHED" if _action_watched else "")


func _identify(witness: Node3D, action: String) -> void:
	# Do not report the same lift again as carrying a second later.
	_watcher = witness
	_recognised = true
	witness.confirm_witness(_mission.player.camera.global_position)
	_mission._confirm_notice(witness.patrol_name, action, witness)


func _witness(point: Vector3, action: String, taken_index := -1) -> void:
	for person in _mission._guards + _mission._visitors:
		if _can_identify(person, point, 4.0):
			_identify(person, action)
			if taken_index >= 0:
				# The eyewitness already knows why the display is empty.
				items[taken_index].discovered_by[person] = true
				if _mission.maplewood:
					_mission.maplewood.calls.report(_mission, taken_index, person)


func _check_carry() -> void:
	# The public side of the chute bypasses close inspection inside.
	var player: Node3D = _mission.player
	var inside: bool = _mission.maplewood.indoors(player.position) if _mission.maplewood else player.position.x > -10.1
	var exposed := inside and items.any(func(item): return item.location == Location.CARRIED)
	var at: Vector3 = player.camera.global_position - Vector3.UP * 0.32
	var person := _observer(at, 3.6) if exposed else null
	if person == null or person != _watcher:
		_watcher = person
		_recognised = false
		_exposure = 0
		return
	if _recognised or person.pursuing():
		return
	_exposure += 0.1
	if is_equal_approx(_exposure, 0.3):
		_mission._say("They’re looking at what you’re carrying.", 1.1)
	if _exposure >= 1.2:
		_identify(person, "seen carrying stolen goods")
		_mission._say(person.patrol_name + " recognised the goods.")


func _inspect(delta: float) -> void:
	# A glimpse of a gap is not proof. The same person must keep looking.
	_next_check -= delta
	if _next_check > 0:
		return
	_next_check = 0.1
	_check_carry()
	for item in items:
		if item.location == Location.ORIGINAL or item.covered:
			continue
		for person in _mission._guards + _mission._visitors:
			if item.discovered_by.has(person):
				continue
			if not _sees(person, item.spot(), 3.7):
				item.scrutiny.erase(person)
				continue
			# Ten consecutive sightings span nine 0.1 second intervals.
			var sightings: int = item.scrutiny.get(person, 0) + 1
			item.scrutiny[person] = sightings
			if sightings < 10:
				continue
			item.scrutiny.erase(person)
			item.discovered_by[person] = true
			var report: String = person.patrol_name + " noticed the missing " + item.title
			if evidence.is_empty():
				evidence = report
			person.investigate(item.spot(), "missing " + item.title)
			_mission.sounds.alarm()
			_mission._say(report, 3.0)
			_mission._log(report)
			if _mission.maplewood:
				_mission.maplewood.calls.report(_mission, items.find(item), person)


func _aim(point: Vector3, body: Node3D = null, reach := 2.55) -> bool:
	var camera: Camera3D = _mission.player.camera
	var dir := point - camera.global_position
	if dir.length() > reach or -camera.global_basis.z.dot(dir.normalized()) < 0.977:
		return false
	var hit: Dictionary = _mission.throw_arc._hit(camera.global_position, point)
	return hit.is_empty() or hit.collider == body


func update(delta: float, available: bool) -> String:
	_action_watched = false
	_inspect(delta)
	if not available:
		return ""
	for item in items:
		if not item.prepared and _aim(item.model.global_position + item.offset()):
			if _use():
				item.prepared = true
				item.model.hide()
				return _report("Packed the " + item.substitute + " for the " + item.title)
			return "E   Pack " + item.substitute + " to cover the " + item.title
		if item.location == Location.ORIGINAL:
			continue
		if item.prepared and not item.covered and _aim(item.spot(), null, 3.0):
			if _use():
				_witness(item.spot(), "covering the gap")
				_cover(item)
				return _report("Placed the " + item.substitute)
			return action_prompt("E   Set down the " + item.substitute, item.spot())
		var bin := _aim(item.bin.position + Vector3.UP * 0.18, item.bin) or _aim(item.bin.position, item.bin)
		var hatch := _aim(item.hatch.position, item.hatch)
		if hatch and item.location == Location.BIN:
			_mission._interact_requested = false
			return cached_goal()
		if not bin and not hatch:
			continue
		var retrieving := item.location == Location.BIN
		var action := "Retrieve " if retrieving else ("Send down chute · " if hatch else "Hide in bin · ")
		var station := item.hatch if hatch else item.bin
		var face := station.position + station.basis.z * (0.08 if hatch else 0.34)
		if _use():
			_witness(face, "handling the " + item.title)
			_move(item, Location.CARRIED if retrieving else Location.BIN)
			Fixtures.open_and_close(station)
			_mission.sounds.gate(retrieving)
			return _report("Recovered the " + item.title if retrieving else cached_goal())
		return action_prompt("E   " + action + item.title, face)
	return ""


func _use() -> bool:
	if not _mission._interact_requested:
		return false
	_mission._interact_requested = false
	_mission.sounds.pocket()
	return true


func _report(text: String) -> String:
	_mission._log(text)
	_mission._say(text, 2.2)
	return text


func cached_goal() -> String:
	var goals := PackedStringArray()
	for item in items:
		if item.location == Location.BIN:
			goals.append("Retrieve %s · bin %s" % [item.title, item.address])
	return "\n".join(goals)


func _issue() -> String:
	if not evidence.is_empty():
		return evidence
	if _mission.evidence_recorded():
		return "Witness or alarm recorded"
	if _mission.throw_arc.flying or not _mission.throw_arc.dropped.is_empty():
		return "Recover every distraction"
	if _mission.coins != 3:
		return "A coin was lost"
	for door in _doors:
		if door.visible != _doors[door]:
			return "Restore " + str(door.name).replace("_", " ")
	for item in items:
		if not item.covered:
			if item.prepared:
				return item.substitute + (" ready" if item.location == Location.ORIGINAL else " · cover the gap")
			return item.substitute + " · " + item.hint
	return "Collect everything" if not _mission.primary_secured else ""


func no_trace() -> bool:
	return _mission.ghost_eligible() and _issue().is_empty()


func summary() -> String:
	var issue := _issue()
	var note := "No trace   /   " + ("Ready" if issue.is_empty() else issue)
	if not _mission.evidence_recorded() and not _mission.primary_secured:
		note += "\nUse the waste chute to pass empty-handed. Recover the goods from the bin."
	return note


func markers(focus) -> void:
	for item in items:
		if not item.prepared:
			focus._mark(item.model.global_position + item.offset(), item.substitute, 0.21)
		elif not item.covered and item.location != Location.ORIGINAL:
			focus._mark(item.spot(), "Place " + item.substitute, 0.22)
		if item.location == Location.CARRIED:
			focus._mark(item.hatch.position, "Chute · " + item.title, 0.25, item.hatch, focus.MINT)
		if item.location != Location.ORIGINAL:
			var title := "Retrieve " if item.location == Location.BIN else "Stash "
			focus._mark(item.bin.position, title + item.title, 0.34, item.bin, focus.MINT)
