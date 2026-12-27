extends SceneTree

const Mission := preload("res://scripts/mission.gd")
const Guard := preload("res://scripts/guard.gd")
const Windows := preload("res://scripts/college/window_approaches.gd")
const DT := 1.0 / 60.0
const CENTER := Vector3(-1.8, 0.01, 7)
var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(description)


func _watch(guard: Guard, at: Vector3) -> void:
	guard.position = at
	guard.look_at(CENTER)
	guard.patrol = PackedVector3Array([at])


func _run() -> void:
	var m := Mission.new()
	root.add_child(m)
	m.set_physics_process(false)
	var p := m.player
	p.set_physics_process(false)
	p.position = CENTER
	var groups := m.groups
	var party := groups.parties[0]
	var south := m._guards[0]
	var north := m._guards[1]
	_watch(south, CENTER + Vector3.BACK * 6)
	_watch(north, CENTER + Vector3.FORWARD * 5)
	await physics_frame
	for frame in 40:
		groups.update(DT, p, false)
		south.tick(DT, p, false, true, groups.screen)
	_check(groups.screen.is_empty() and south.suspicion > 10, "Entering a group takes time")
	for frame in 15:
		groups.update(DT, p, false)
	_check(groups.screen.size() == 3 and not groups.dialogue.is_empty(), "Three calm companions and a conversation")
	var initial := south.suspicion
	for frame in 30:
		south.tick(DT, p, false, true, groups.screen)
		north.tick(DT, p, false, true, groups.screen)
	_check(south.screened and south.suspicion < initial, "Person between player and guard breaks distant recognition")
	_check(not north.screened and north.suspicion > 8, "An unobstructed observer still sees the same player")
	_check(south._has_sight(p), "Witness rays stay independent")
	_check(m.group_status() == "In group • still visible", "Mixed sightlines warn the player")
	var witnesses: Array[Guard] = [south]
	_check(Windows.new().witness(p, witnesses) == south, "Window climb witnesses ignore blending")
	south.confirm_witness(p.camera.global_position)
	south.tick(DT, p, false, true, groups.screen)
	_check(not south.screened and south.reaction.kind == Guard.Cue.CONFIRMED, "A witnessed theft stays confirmed")
	for frame in 115:
		south.tick(DT, p, false, false)
	south.suspicion = 68
	south.tick(DT, p, false, true, groups.screen)
	_check(not south.screened and south.suspicion > 68, "An alarmed guard keeps tracking")
	south.suspicion = 0
	_watch(south, CENTER + Vector3.BACK * 3)
	south.tick(DT, p, false, true, groups.screen)
	_check(not south.screened and south.suspicion > 0, "Close inspection beats cover")
	groups.update(DT, p, true)
	_check(groups.screen.is_empty(), "Interaction or coin throw breaks cover")
	for frame in 65:
		groups.update(DT, p, false)
	_check(groups.screen.is_empty(), "Acting prevents immediate re-entry")
	for frame in 85:
		groups.update(DT, p, false)
	_check(not groups.screen.is_empty(), "Calm standing restores cover")
	p.carrying_bulky = true
	groups.update(DT, p, false)
	_check(groups.screen.is_empty(), "Cannot hide a bulky case or mascot")
	p.carrying_bulky = false
	p.velocity = Vector3.RIGHT * p.RUN_SPEED
	groups.update(1.0, p, false)
	_check(groups.screen.is_empty(), "Running cannot blend")
	p.velocity = Vector3.ZERO
	p.crouched = true
	groups.update(1.0, p, false)
	_check(groups.screen.is_empty(), "Crouching cannot blend")
	p.crouched = false
	p.velocity = Vector3.LEFT * p.WALK_SPEED
	groups.update(1.0, p, false)
	_check(groups.screen.size() == 3, "Ordinary walking can blend")
	var listener := party.people[1]
	_watch(north, CENTER + Vector3.FORWARD * 2.5)
	listener.follow_attention(north, p.camera.global_position)
	groups.update(DT, p, false)
	_check(groups.screen.is_empty(), "A shared glance interrupts the conversation")
	listener._cancel_glance()
	var other := party.people[0]
	var home := other.position
	other.position.y += 3.2
	groups.update(1.0, p, false)
	_check(groups.screen.size() == 2, "A different floor is excluded, two people still work")
	var divider := m._solid("Glass divider", CENTER + Vector3(0,1,0.6), Vector3(1,2,0.1), m._wall)
	divider.collision_layer = 8
	await physics_frame
	groups.update(1.0, p, false)
	_check(groups.screen.is_empty(), "A glass partition leaves just one companion")
	divider.free()
	other.position = home
	p.position += Vector3.LEFT * 4
	groups.update(1.0, p, false)
	_check(groups.screen.is_empty() and groups.status.is_empty(), "Walking away removes cover")
	for person in party.people.duplicate():
		m.remove_child(person)
		person.queue_free()
	groups.update(DT, p, false)
	_check(party.people.is_empty(), "Removing a cast clears the group")
	m.free()
	await process_frame
	await _cycle()
	# Give the audio server time to release the last positional footsteps.
	for frame in 3:
		await process_frame
	print("Social groups • %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _cycle() -> void:
	var m := Mission.new()
	root.add_child(m)
	var party := m.groups.parties[0]
	var speakers := {}
	var split := false
	var rejoined := false
	var minimum_gap := INF
	for frame in 60 * 35:
		await physics_frame
		if party.stop == 0 and party.remaining > 1:
			speakers[party.speaker] = true
			if split:
				rejoined = true
				break
		if party.stop == 1 and party.remaining > 1:
			split = true
		for i in party.people.size():
			for j in i:
				minimum_gap = minf(minimum_gap, party.people[i].position.distance_to(party.people[j].position))
	_check(speakers.size() == 3, "Everyone gets a turn")
	_check(split and rejoined, "The group disperses and returns")
	_check(minimum_gap > Guard.BODY_RADIUS * 2, "Gallery group maintains personal space")
	m.free()
