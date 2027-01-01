extends RefCounted

const Guard := preload("res://scripts/guard.gd")
const Player := preload("res://scripts/player.gd")
const Venue := preload("res://scripts/venue_geometry.gd")
const JOIN_TIME := 0.75
const RADIUS := 1.85

# Each group has a meeting place and individual errands or viewing marks.
# Walk the same floor as everyone else. No warping stragglers back into formation.
class Party:
	var people: Array[Guard] = []
	var lines: Array
	var stop := 0
	var waiting := 0.0
	var remaining := 0.0
	var speaker := 0
	var turn_left := 0.0
	var round_number := 0
	var opening := 0.0

	func leave(person: Guard) -> void:
		var i := people.find(person)
		people.remove_at(i)
		lines.remove_at(i)
		speaker = 0
		if people.size() == 1:
			people[0].social_focus = Vector3.INF
			people[0].social_target = Vector3.INF


	func advance(delta: float) -> void:
		if people.size() < 2:
			return
		var arrived := 0
		for person in people:
			if person.position.distance_to(person.patrol[stop]) < 0.32:
				arrived += 1
		if remaining <= 0.0:
			if arrived > 0:
				waiting += delta
			if arrived == people.size() or waiting >= 5.0:
				remaining = (3.5 * people.size() + round_number % 3) if stop == 0 else 5.5
				if round_number == 0 and stop == 0:
					remaining += opening
				waiting = 0.0
				turn_left = 3.0
				speaker = 0
		else:
			remaining -= delta
			turn_left -= delta
			if remaining <= 0.0:
				stop = 1 - stop
				if stop == 0:
					round_number += 1
			elif turn_left <= 0.0 and speaker + 1 < people.size():
				speaker += 1
				turn_left = 3.5

		for i in people.size():
			var person := people[i]
			# One sets off first, another finishes the conversation and follows.
			var leaving := remaining > 0.0 and remaining < 0.48 * ((i + round_number) % 3)
			var target := person.patrol[1 - stop if leaving else stop]
			person.social_target = target
			person.social_focus = Vector3.INF
			if person.position.distance_to(target) >= 0.32:
				continue
			if stop == 0 and not leaving:
				var listener := (speaker + 1) % people.size() if i == speaker else speaker
				person.social_focus = people[listener].eye_position()
			else:
				var direction := (person.patrol[1] - person.patrol[0]).normalized()
				person.social_focus = target + direction * 2.0 + Vector3.UP * 1.4


var parties: Array[Party] = []
var screen: Array[Vector3] = []
var status := ""
var dialogue := ""
var _joining: Party
var _joined_for := 0.0
var _busy := 0.0


func add(mission, names: Array, lines: Array, meeting: Array, errands: Array, colors: Array) -> void:
	var party := Party.new()
	party.lines = lines
	party.opening = 2.25 * parties.size()
	var models := [Guard.Model.MARGARET, Guard.Model.HAROLD, Guard.Model.CONNIE, Guard.Model.HAROLD]
	for i in names.size():
		var route := PackedVector3Array([meeting[i], errands[i]])
		var person: Guard = mission._add_visitor(names[i], route, Color(colors[i]), "", models[i])
		person.use_baked_navigation = false
		person.collision_mask |= Venue.GLASS
		person.social_target = route[0]
		party.people.append(person)
		person.tree_exiting.connect(party.leave.bind(person), CONNECT_ONE_SHOT)
	parties.append(party)
	party.advance(0.0)
	for person in party.people:
		var focus := person.social_focus
		person.look_at(Vector3(focus.x, person.global_position.y, focus.z))


func update(delta: float, player: Player, acting: bool) -> void:
	_busy = 1.5 if acting else maxf(0.0, _busy - delta)
	screen.clear()
	status = ""
	dialogue = ""
	var candidate: Party
	for party in parties:
		party.advance(delta)
		if candidate == null and party.people.size() >= 2 and _inside(party, player):
			candidate = party
	if candidate != _joining:
		_joining = candidate
		_joined_for = 0.0
	if candidate == null:
		screen.clear()
		return
	if _busy > 0.0 or player.carrying_bulky or player.crouched or Vector2(player.velocity.x, player.velocity.z).length() > Player.WALK_SPEED + 0.05:
		_joined_for = 0.0
		screen.clear()
		status = "Too conspicuous to blend" if player.carrying_bulky else "Stand or walk to blend"
		if _busy > 0.0:
			status = ""
		return
	_joined_for += delta
	if _joined_for < JOIN_TIME:
		status = "Blending in…"
		screen.clear()
	else:
		status = "In the group"


func _inside(party: Party, player: Player) -> bool:
	screen.clear()
	var offset_sum := Vector3.ZERO
	var interrupted := false
	for person in party.people:
		var offset := person.position - player.position
		if absf(offset.y) > 0.55 or offset.length_squared() > RADIUS * RADIUS or not person.is_visible_in_tree():
			continue
		var query := PhysicsRayQueryParameters3D.create(player.camera.global_position, person.eye_position(), 1 | Venue.GLASS)
		query.hit_from_inside = true
		if not player.get_world_3d().direct_space_state.intersect_ray(query).is_empty():
			continue
		if person.distracted() or offset.length_squared() < 0.55 * 0.55:
			interrupted = true
		screen.append(person.position)
		offset_sum += offset
	if screen.size() < 2 or interrupted:
		return false
	# Standing next to a line of people is different from stepping between them.
	if (offset_sum / screen.size()).length() > 0.95:
		return false
	if party.stop == 0 and party.remaining > 1.0 and screen.size() == party.people.size():
		dialogue = party.people[party.speaker].patrol_name + "   “" + party.lines[party.speaker] + "”"
	return true
