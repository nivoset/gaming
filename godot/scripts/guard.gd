class_name LedgerGuard
extends CharacterBody3D

const Player := preload("res://scripts/player.gd")
const NPCModel := preload("res://scenes/npc_model.tscn")

signal event_logged(message: String)
signal notice_confirmed(patrol_name: String, stimulus: String)

const CALM := Color("#a05b4b")
const SUSPICIOUS := Color("#e9a648")
const ALERT := Color("#ed5548")
const VISOR_DARK := Color("#303335")
const SPEED := 1.65
const BODY_RADIUS := 0.36
const BODY_HEIGHT := 1.78
const INVESTIGATION_TIMEOUT := 15.0

var patrol_name: String
var patrol: PackedVector3Array
var suspicion := 0.0
var skin_color := Color.TRANSPARENT
var skin_role: StringName = &""
var visitor := false
var remark := ""
var _waypoint := 0
var _investigation_point: Vector3
var _investigation_stimulus := ""
var _investigation_timer := 0.0
var _investigation_travel_elapsed := 0.0
var _notice_cooldown := 0.0
var _coat := StandardMaterial3D.new()
var _visor := StandardMaterial3D.new()
var _navigation_agent := NavigationAgent3D.new()
var _navigation_target := Vector3.INF
var _stop_timer := 0.0


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	floor_snap_length = 0.25
	_coat.albedo_color = CALM
	_visor.albedo_color = VISOR_DARK
	_visor.roughness = 0.96

	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = BODY_HEIGHT
	capsule.radius = BODY_RADIUS
	collision.shape = capsule
	collision.position.y = BODY_HEIGHT * 0.5
	add_child(collision)

	var model := NPCModel.instantiate()
	var body := model.get_node("Body") as MeshInstance3D
	var visor := model.get_node("Visor") as MeshInstance3D
	body.material_override = _coat
	visor.material_override = _visor
	add_child(model)
	if not skin_role.is_empty():
		_apply_skin()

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

	var alert_material := _coat if skin_role.is_empty() else _visor
	if suspicion > 65.0:
		alert_material.albedo_color = ALERT
	elif suspicion > 20.0:
		alert_material.albedo_color = SUSPICIOUS
	else:
		alert_material.albedo_color = CALM if skin_role.is_empty() else VISOR_DARK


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


func _apply_skin() -> void:
	var gradient := Gradient.new()
	gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	var hem := skin_color.darkened(0.34)
	match skin_role:
		&"security":
			gradient.offsets = PackedFloat32Array([0.0, 0.34, 0.40, 0.76])
			gradient.colors = PackedColorArray([skin_color, Color("#d0b785"), skin_color, hem])
		&"groundskeeper":
			gradient.offsets = PackedFloat32Array([0.0, 0.40, 0.52, 0.57, 0.80])
			gradient.colors = PackedColorArray([skin_color, Color("#b69268"), skin_color, Color("#53674d"), hem])
		&"host":
			gradient.offsets = PackedFloat32Array([0.0, 0.34, 0.57, 0.76])
			gradient.colors = PackedColorArray([skin_color, Color("#e3d3b2"), skin_color, hem])
		_:
			gradient.offsets = PackedFloat32Array([0.0, 0.50, 0.54, 0.76])
			gradient.colors = PackedColorArray([skin_color, skin_color.lightened(0.40), skin_color, hem])

	var texture := GradientTexture2D.new()
	texture.width = 2
	texture.height = 128
	texture.fill_to = Vector2.DOWN
	texture.gradient = gradient
	_coat.albedo_color = Color.WHITE
	_coat.albedo_texture = texture
