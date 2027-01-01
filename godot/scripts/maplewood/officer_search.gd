extends RefCounted

## Collins knows the neighborhood and his last sighting. The search never
## receives a player reference or a destination updated behind cover.
const Paths := preload("res://scripts/maplewood/patrol_paths.gd")
const DOOR_SECONDS := 2.25
const SEARCH_SPEED := 4.8
const SCAN_SECONDS := 1.35

var returning := false
var _venue: Node3D
var _paths := Paths.new()
var _stops := PackedVector3Array()
var _scan_time := 0.0
var _door: StaticBody3D
var _door_time := 0.0
var _return_point := Vector3.INF
var _clearance_point := Vector3.INF
var _clearance_time := 0.0


func _init(venue) -> void:
	_venue = venue
	_paths.name = "Collins ground routes"
	venue.add_child(_paths)
	_paths.build(venue)


func waiting_at_door() -> bool:
	return is_instance_valid(_door) and _door_time > 0.0


func at_route_end(officer, target: Vector3) -> bool:
	return _paths.at_route_end(officer.position, target, officer.ARRIVAL_RADIUS)


func follow(officer, at: Vector3, delta: float) -> void:
	returning = true
	_return_point = Vector3.INF
	_go(officer, at, officer.PURSUIT_SPEED, delta, officer.observing)


func respond(source: Vector3) -> void:
	# Investigate a resident's report. Only direct sight can start pursuit.
	returning = true
	_return_point = Vector3.INF
	check_exits(source)
	_stops.insert(0, source)


func check_exits(last: Vector3) -> void:
	_scan_time = 0.0
	_stops.clear()
	var place := Vector2(last.x, last.z)
	if _venue.BENNETT.has_point(place):
		_stops.append(Vector3(-2, 0, -26))
	elif _venue.GARAGE.has_point(place):
		_stops.append(Vector3(12.16, 0, -26))
	elif _venue.WHITMORE.has_point(place):
		_stops.append(Vector3(24, 0, -26))
	elif _venue.VIEWING.has_point(place):
		_stops.append(Vector3(7.2, 0, 26))
	elif absf(last.z) > 10.0:
		_stops.append(Vector3(last.x, 0, signf(last.z) * 26.0))


func search(officer, delta: float) -> void:
	while not _stops.is_empty():
		var next := _stops[0]
		if officer.position.distance_to(next) > 0.4:
			_go(officer, next, SEARCH_SPEED, delta)
			return
		_stops.remove_at(0)
	# Look both ways down the lane. A stationary player behind solid
	# cover can wait this out, while an exposed runner can be picked up.
	_scan_time += delta
	officer._brake(delta)
	var heading := PI / 2 if int(_scan_time / SCAN_SECONDS) % 2 == 0 else -PI / 2
	officer.rotation.y = rotate_toward(officer.rotation.y, heading, 3.4 * delta)


func resume(officer, delta: float) -> void:
	if not _return_point.is_finite():
		var segment_end: int = officer._waypoint
		_return_point = Geometry3D.get_closest_point_to_segment(officer.position,
			officer.patrol[segment_end - 1], officer.patrol[segment_end])
	if officer.position.distance_to(_return_point) <= 0.36:
		returning = false
		officer._brake(delta)
		return
	_go(officer, _return_point, officer.SPEED, delta)


func _go(officer, target: Vector3, speed: float, delta: float, chasing := false) -> void:
	var corner := _paths.next_corner(officer.position, target)
	if _at_door(officer, corner, delta):
		return
	# Finish a short step clear of a glancing collision before steering back
	# onto the route. Turning immediately can pin a shoulder on a rail end.
	if _clearance_time <= 0.0 and officer.is_on_wall() and corner != target:
		var normal: Vector3 = officer.get_wall_normal()
		var toward: Vector3 = corner - officer.position
		var along := toward.slide(normal)
		if toward.dot(normal) < 0.0 and along.length() > 0.05:
			_clearance_point = officer.position + along.normalized() * 0.55 + normal * 0.22
			_clearance_time = 0.35
	if _clearance_time > 0.0:
		_clearance_time -= delta
		if officer.position.distance_to(_clearance_point) > 0.15:
			corner = _clearance_point
		else:
			_clearance_time = 0.0
	if chasing and corner == target:
		officer._move_toward(target, speed, delta, true)
	else:
		officer._move_toward(corner, speed, delta, false, true)


func _at_door(officer, corner: Vector3, delta: float) -> bool:
	var chest: Vector3 = officer.position + Vector3.UP
	var reach: Vector3 = (corner - officer.position).limit_length(1.1)
	var ray := PhysicsRayQueryParameters3D.create(chest, chest + reach, _venue.GEOMETRY | _venue.GLASS)
	var hit := _venue.get_world_3d().direct_space_state.intersect_ray(ray)
	var next := hit.get("collider") as StaticBody3D
	if not next or next.get_meta("locked", true):
		_door = null
		return false
	if next != _door:
		_door = next
		_door_time = DOOR_SECONDS
	officer._brake(delta)
	_door_time -= delta
	if _door_time <= 0.0:
		_venue.operate(_door)
		officer.event_logged.emit(officer.patrol_name + " opened " + String(_door.name).replace("_", " "))
		_door = null
	return true
