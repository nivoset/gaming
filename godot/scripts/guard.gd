class_name LedgerGuard
extends CharacterBody3D

const Player := preload("res://scripts/player.gd")

signal event_logged(message: String)
signal notice_confirmed(patrol_name: String, stimulus: String)

const CALM := Color("#a05b4b")
const SUSPICIOUS := Color("#e9a648")
const ALERT := Color("#ed5548")
const SPEED := 1.65
const BODY_RADIUS := 0.36
const BODY_HEIGHT := 1.78
const INVESTIGATION_TIMEOUT := 15.0

var patrol_name: String
var patrol: PackedVector3Array
var suspicion := 0.0
var jacket := Color.TRANSPARENT
var visitor := false
var remark := ""
var _waypoint := 0
var _investigation_point: Vector3
var _investigation_stimulus := ""
var _investigation_timer := 0.0
var _investigation_travel_elapsed := 0.0
var _notice_cooldown := 0.0
var _coat := StandardMaterial3D.new()
var _navigation_agent := NavigationAgent3D.new()
var _navigation_target := Vector3.INF
var _stop_timer := 0.0
var _stride := 0.0
var _limbs: Array[Node3D] = []


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	floor_snap_length = 0.25
	_coat.albedo_color = jacket if jacket.a > 0.0 else CALM

	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = BODY_HEIGHT
	capsule.radius = BODY_RADIUS
	collision.shape = capsule
	collision.position.y = BODY_HEIGHT * 0.5
	add_child(collision)

	if jacket.a > 0.0:
		_build_figure()
	else:
		var body := CapsuleMesh.new()
		body.height = BODY_HEIGHT
		body.radius = BODY_RADIUS
		_part(body, Vector3(0, BODY_HEIGHT * 0.5, 0), _coat, self)
		var visor := BoxMesh.new()
		visor.size = Vector3(0.32, 0.12, 0.14)
		_part(visor, Vector3(0.0, 1.51, -0.29), _fabric(Color("#303335")), self)

	# Baked paths sit slightly above the physics floor.
	_navigation_agent.path_desired_distance = 0.4
	_navigation_agent.target_desired_distance = 0.5
	add_child(_navigation_agent)


func tick(delta: float, player: Player, mist_reduces_sight: bool, can_notice := true) -> void:
	if _investigation_timer > 0.0:
		_move_toward(_investigation_point, SPEED * 1.25, delta)
		if position.distance_to(_investigation_point) < 0.65:
			_investigation_timer -= delta
		else:
			_investigation_travel_elapsed += delta
		if _investigation_timer <= 0.0 or _investigation_travel_elapsed >= INVESTIGATION_TIMEOUT:
			_investigation_timer = 0.0
			event_logged.emit(patrol_name + " resumed patrol")
	elif _stop_timer > 0.0:
		_stop_timer -= delta
	elif patrol.size() > 1:
		if position.distance_to(patrol[_waypoint]) < 0.5:
			_waypoint = (_waypoint + 1) % patrol.size()
			if visitor:
				_stop_timer = 0.75 + float(posmod(patrol_name.hash(), 8)) * 0.25
		if _stop_timer <= 0.0:
			_move_toward(patrol[_waypoint], 1.25 if visitor else SPEED, delta)
	if not _limbs.is_empty():
		_animate_walk(delta)
	if visitor:
		return

	_notice_cooldown = maxf(0.0, _notice_cooldown - delta)
	var offset := player.position - position
	var distance := offset.length()
	var sight_range := 8.0 if player.crouched else 12.0
	if mist_reduces_sight:
		sight_range = 5.0
	var facing := distance < 3.0 or -global_basis.z.dot(offset.normalized()) > 0.05
	if can_notice and distance < sight_range and facing and _has_sight(player):
		suspicion = minf(100.0, suspicion + delta * (7.0 if player.crouched else 17.0))
		if suspicion >= 100.0 and _notice_cooldown <= 0.0:
			_notice_cooldown = 10.0
			notice_confirmed.emit(patrol_name, "player observed in the open")
	else:
		suspicion = maxf(0.0, suspicion - delta * 9.0)

	_coat.albedo_color = jacket if jacket.a > 0.0 else CALM
	if suspicion > 65.0:
		_coat.albedo_color = ALERT
	elif suspicion > 20.0:
		_coat.albedo_color = SUSPICIOUS


func investigate(at: Vector3, stimulus: String) -> void:
	if _investigation_timer > 0.0 and _investigation_stimulus == "coin sound":
		return
	var already_following := _investigation_timer > 0.0 and _investigation_stimulus == stimulus
	_investigation_point = Vector3(at.x, position.y, at.z)
	_investigation_stimulus = stimulus
	_investigation_timer = 5.0
	_investigation_travel_elapsed = 0.0
	if not already_following:
		event_logged.emit(patrol_name + " investigating " + stimulus)


func _move_toward(target: Vector3, speed: float, delta: float) -> void:
	var direction := target - global_position
	var horizontal := Vector2(direction.x, direction.z)
	if horizontal.length_squared() <= 0.01:
		velocity = Vector3(0.0, -1.5, 0.0)
		move_and_slide()
		return

	var travel_direction := horizontal
	var map := _navigation_agent.get_navigation_map()
	var map_ready := map.is_valid() and NavigationServer3D.map_get_iteration_id(map) > 0
	if map_ready:
		if not _navigation_target.is_finite() or _navigation_target.distance_to(target) > 0.2:
			_navigation_target = target
			_navigation_agent.target_position = target
		if not _navigation_agent.is_navigation_finished():
			var next_position := _navigation_agent.get_next_path_position()
			var path_direction := Vector2(next_position.x - global_position.x, next_position.z - global_position.z)
			if path_direction.length_squared() > 0.01:
				travel_direction = path_direction
	else:
		_navigation_target = Vector3.INF

	var heading := atan2(-travel_direction.x, -travel_direction.y)
	rotation.y = lerp_angle(rotation.y, heading, minf(1.0, delta * 5.0))
	travel_direction = travel_direction.normalized()
	velocity.x = travel_direction.x * speed
	velocity.z = travel_direction.y * speed
	velocity.y = -1.5 if is_on_floor() else velocity.y - 20.0 * delta
	move_and_slide()


func _has_sight(player: Player) -> bool:
	var from := global_position + Vector3.UP * 1.7
	var to := player.camera.global_position - Vector3.UP * 0.12
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	query.hit_from_inside = true
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _build_figure() -> void:
	var palette := [Color("#bd8b65"), Color("#d0a07e"), Color("#8f614b"), Color("#d9b39c")]
	var skin := _fabric(palette[posmod(patrol_name.hash(), palette.size())])
	var hair := _fabric(Color("#453b33") if visitor else Color("#242d31"))
	var trousers := _fabric(jacket.darkened(0.52))
	var shoe := _fabric(Color("#383432"))
	var collar := _fabric(Color("#e3d7b9"))
	var torso := CylinderMesh.new()
	torso.top_radius = 0.239
	torso.bottom_radius = 0.194
	torso.height = 0.58
	torso.radial_segments = 8
	_part(torso, Vector3(0, 1.13, 0), _coat, self).scale.z = 0.7
	_ellipsoid(Vector3(0, 1.605, -0.025), Vector3(0.244, 0.31, 0.24), skin, self)
	_ellipsoid(Vector3(0, 1.733, -0.004), Vector3(0.247, 0.13, 0.252), hair, self)
	_ellipsoid(Vector3(0, 1.405, -0.039), Vector3(0.133, 0.12, 0.135), collar, self)
	if not visitor:
		var badge := BoxMesh.new()
		badge.size = Vector3(0.087, 0.12, 0.012)
		_part(badge, Vector3(0.103, 1.29, -0.143), _fabric(Color("#c9a776")), self)
	for side in [-1, 1]:
		var leg := Node3D.new()
		leg.position = Vector3(side * 0.105, 0.88, 0)
		add_child(leg)
		_ellipsoid(Vector3(0, -0.365, 0), Vector3(0.16, 0.77, 0.178), trousers, leg)
		_ellipsoid(Vector3(0, -0.812, -0.039), Vector3(0.15, 0.12, 0.3), shoe, leg)
		var arm := Node3D.new()
		arm.position = Vector3(side * 0.232, 1.33, 0)
		arm.rotation.z = side * 0.09
		add_child(arm)
		_ellipsoid(Vector3(0, -0.247, 0), Vector3(0.14, 0.54, 0.14), _coat, arm)
		_ellipsoid(Vector3(0, -0.492, 0), Vector3(0.12, 0.15, 0.11), skin, arm)
		_limbs.append(leg)
		_limbs.append(arm)


func _animate_walk(delta: float) -> void:
	var walking := _stop_timer <= 0.0 and (patrol.size() > 1 or _investigation_timer > 0.0)
	var speed := Vector2(get_real_velocity().x, get_real_velocity().z).length() if walking else 0.0
	_stride += speed * 5.7 * delta
	var swing := sin(_stride) * minf(speed * 0.23, 0.48)
	for i in range(_limbs.size()):
		var direction := 1.0 if i == 0 or i == 3 else -1.0
		_limbs[i].rotation.x = lerpf(_limbs[i].rotation.x, swing * direction, minf(1.0, delta * 13.0))


func _ellipsoid(at: Vector3, size: Vector3, material: Material, parent: Node3D) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 10
	mesh.rings = 5
	var part := _part(mesh, at, material, parent)
	part.scale = size
	return part


func _part(mesh: Mesh, at: Vector3, material: Material, parent: Node3D) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	node.material_override = material
	parent.add_child(node)
	return node


func _fabric(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.96
	return material
