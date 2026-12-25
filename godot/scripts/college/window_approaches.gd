extends RefCounted

const Player := preload("res://scripts/player.gd")
const Guard := preload("res://scripts/guard.gd")
const START_RADIUS := 1.35
const CLIMB_SPEED := 1.8
const TREE_CLIMB_SPEED := 1.45
const WITNESS_RANGE := 12.0

class Approach:
	var path: PackedVector3Array
	var focus: Vector3
	var uses_line: bool

	func _init(points: PackedVector3Array, aim: Vector3, silk_line: bool) -> void:
		path = points
		focus = aim
		uses_line = silk_line

var approaches: Dictionary[String, Approach] = {}
var active_label := ""
var _path := PackedVector3Array()
var _point := 0


func register(label: String, center: Vector3, size: Vector3, outside: Vector3) -> void:
	var sill := center.y - size.y * 0.5
	var base := center + outside * 1.35
	base.y = 0.04
	var above := base
	above.y = sill + 0.09
	var inside := center - outside * 1.18
	inside.y = above.y
	var landing := inside
	landing.y = 3.24
	approaches[label] = Approach.new([base, above, inside, landing], center, true)


func register_tree(label: String, window: String, points: PackedVector3Array, focus: Vector3) -> void:
	var window_path := approaches[window].path
	points.append_array(window_path.slice(1))
	approaches[label] = Approach.new(points, focus, false)


func nearby(player: Player) -> String:
	if is_active() or player.position.y > 0.35:
		return ""
	var closest := START_RADIUS * START_RADIUS
	var nearest := ""
	for label: String in approaches:
		var distance := player.position.distance_squared_to(approaches[label].path[0])
		if distance < closest:
			closest = distance
			nearest = label
	return nearest


func is_looking_at(label: String, player: Player) -> bool:
	var direction := (approaches[label].focus - player.camera.global_position).normalized()
	return -player.camera.global_basis.z.dot(direction) > 0.87 and player.camera.rotation.x > 0.22


func begin(label: String, player: Player) -> bool:
	if is_active() or not approaches.has(label) or player.crouched or player.carrying_bulky:
		return false
	var path := approaches[label].path
	if player.position.distance_squared_to(path[0]) > START_RADIUS * START_RADIUS:
		return false
	# Check the entire climb before taking movement control from the player.
	var trial := player.global_transform
	for waypoint in path:
		if player.test_move(trial, waypoint - trial.origin):
			return false
		trial.origin = waypoint
	_path = path
	_point = 0
	active_label = label
	player.velocity = Vector3.ZERO
	player.set_physics_process(false)
	return true


func is_active() -> bool:
	return not active_label.is_empty()


func advance(player: Player, delta: float) -> String:
	var offset := _path[_point] - player.global_position
	var distance := offset.length()
	var speed := CLIMB_SPEED if approaches[active_label].uses_line else TREE_CLIMB_SPEED
	var motion := offset.limit_length(speed * delta)
	if player.move_and_collide(motion) != null:
		_finish(player)
		return "The climb was interrupted."
	if distance <= speed * delta:
		_point += 1
		if _point == _path.size():
			var label := active_label
			var uses_line := approaches[label].uses_line
			_finish(player)
			return "Climbed through the %s." % label.to_lower() if uses_line else "Reached the residence through the bedroom window."
	return ""


func witness(player: Player, people: Array[Guard]) -> Guard:
	for person in people:
		var offset := player.camera.global_position - (person.global_position + Vector3.UP * 1.7)
		if offset.length_squared() > WITNESS_RANGE * WITNESS_RANGE:
			continue
		if (offset.length_squared() < 4.0 or -person.global_basis.z.dot(offset.normalized()) > 0.3) and person._has_sight(player):
			return person
	return null


func _finish(player: Player) -> void:
	active_label = ""
	player.set_physics_process(true)
