class_name LedgerGuard
extends CharacterBody3D

const Player := preload("res://scripts/player.gd")
const VenueFigure := preload("res://scripts/venue_figure.gd")
const VenueCostume := preload("res://scripts/venue_costume.gd")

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
var venue_role: StringName = &""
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
var _figure: VenueFigure


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	floor_snap_length = 0.25
	_coat.albedo_color = CALM

	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = BODY_HEIGHT
	capsule.radius = BODY_RADIUS
	collision.shape = capsule
	collision.position.y = BODY_HEIGHT * 0.5
	add_child(collision)

	if not venue_role.is_empty():
		var variant := posmod(patrol_name.hash(), 12)
		_figure = VenueFigure.new()
		_figure.name = "VenueFigure"
		_figure.setup(venue_role, jacket, variant)
		VenueCostume.apply(_figure, venue_role, variant)
		add_child(_figure)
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
	var previous := position
	var previous_yaw := rotation.y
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
	if _figure != null:
		var travel := Vector2(position.x - previous.x, position.z - previous.z)
		var turn := angle_difference(previous_yaw, rotation.y)
		_figure.pose(delta, travel.length() / delta, clampf(turn / (5.0 * delta), -1.0, 1.0))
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

	if _figure != null:
		_figure.set_alert(suspicion / 100.0)
	else:
		_coat.albedo_color = CALM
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
	var sight_height := 1.7 if _figure == null else _figure.eye_height()
	var from := global_position + Vector3.UP * sight_height
	var to := player.camera.global_position - Vector3.UP * 0.12
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	query.hit_from_inside = true
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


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
