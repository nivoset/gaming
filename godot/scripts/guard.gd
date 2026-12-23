class_name LedgerGuard
extends Node3D

const Player := preload("res://scripts/player.gd")

signal event_logged(message: String)
signal notice_confirmed(patrol_name: String, stimulus: String)

const CALM := Color("#a05b4b")
const SUSPICIOUS := Color("#e9a648")
const ALERT := Color("#ed5548")
const SPEED := 1.65

var patrol_name: String
var patrol: PackedVector3Array
var suspicion := 0.0
var _waypoint := 0
var _investigation_point: Vector3
var _investigation_stimulus := ""
var _investigation_timer := 0.0
var _notice_cooldown := 0.0
var _coat := StandardMaterial3D.new()


func _ready() -> void:
	_coat.albedo_color = CALM
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.height = 1.78
	capsule.radius = 0.36
	body.mesh = capsule
	body.material_override = _coat
	body.position.y = 0.89
	add_child(body)

	var facing_marker := MeshInstance3D.new()
	var visor := BoxMesh.new()
	visor.size = Vector3(0.32, 0.12, 0.14)
	facing_marker.mesh = visor
	facing_marker.position = Vector3(0.0, 1.51, -0.29)
	var visor_material := StandardMaterial3D.new()
	visor_material.albedo_color = Color("#303335")
	facing_marker.material_override = visor_material
	add_child(facing_marker)


func tick(delta: float, player: Player, mist_reduces_sight: bool) -> void:
	if _investigation_timer > 0.0:
		_move_toward(_investigation_point, SPEED * 1.25, delta)
		if position.distance_to(_investigation_point) < 0.65:
			_investigation_timer -= delta
			if _investigation_timer <= 0.0:
				event_logged.emit(patrol_name + " resumed patrol")
	else:
		_move_toward(patrol[_waypoint], SPEED, delta)
		if position.distance_to(patrol[_waypoint]) < 0.5:
			_waypoint = (_waypoint + 1) % patrol.size()

	_notice_cooldown = maxf(0.0, _notice_cooldown - delta)
	var offset := player.position - position
	var distance := offset.length()
	var sight_range := 8.0 if player.crouched else 12.0
	if mist_reduces_sight and distance < 9.0:
		sight_range = 5.0
	var facing := distance < 3.0 or -global_basis.z.dot(offset.normalized()) > 0.05
	if distance < sight_range and facing and _has_sight(player):
		suspicion = minf(100.0, suspicion + delta * (7.0 if player.crouched else 17.0))
		if suspicion >= 100.0 and _notice_cooldown <= 0.0:
			_notice_cooldown = 10.0
			notice_confirmed.emit(patrol_name, "player observed in the open")
	else:
		suspicion = maxf(0.0, suspicion - delta * 9.0)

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
	if not already_following:
		event_logged.emit(patrol_name + " investigating " + stimulus)


func _move_toward(target: Vector3, speed: float, delta: float) -> void:
	var direction := target - position
	if direction.length_squared() > 0.01:
		var heading := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, heading, minf(1.0, delta * 5.0))
		position = position.move_toward(target, speed * delta)


func _has_sight(player: Player) -> bool:
	var from := global_position + Vector3.UP * 1.7
	var to := player.camera.global_position - Vector3.UP * 0.12
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()
