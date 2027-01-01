class_name LedgerPlayer
extends CharacterBody3D

signal footstep(at: Vector3, crouched: bool)

const PLAYER_LAYER := 2
const PURSUER_LAYER := 1 << 5
const STANDING_HEIGHT := 1.8
const CROUCH_HEIGHT := 1.05
const RUN_SPEED := 4.1
const WALK_SPEED := 1.8
const CROUCH_SPEED := 1.12
const MOUSE_SENSITIVITY := 0.0022
const STICK_LOOK_SPEED := Vector2(3.3, 2.4)

var standing_height := STANDING_HEIGHT
var camera := Camera3D.new()
var blending := false
var crouched := false
var sprinting := false
var toggle_crouch := false
var toggle_sprint := false
var _stay_low := false
var _keep_running := false
var on_wet_walkway := false
var carrying_bulky := false
var _capsule := CapsuleShape3D.new()
var _shape := CollisionShape3D.new()
var _step_progress := 0.0
var _bob := 0.0


func _ready() -> void:
	collision_layer = PLAYER_LAYER
	collision_mask = 1 | PURSUER_LAYER
	_capsule.radius = 0.36
	_shape.shape = _capsule
	add_child(_shape)
	camera.name = "FirstPersonView"
	camera.fov = 76.0
	camera.near = 0.06
	add_child(camera)
	_set_height(standing_height)
	camera.make_current()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("crouch") and not carrying_bulky:
		_stay_low = toggle_crouch and not _stay_low
		_keep_running = false
	elif event.is_action_pressed("run"):
		_keep_running = toggle_sprint and not _keep_running
		_stay_low = false
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_look(event.screen_relative * MOUSE_SENSITIVITY)


func _look(offset: Vector2) -> void:
	rotate_y(-offset.x)
	camera.rotation.x = clampf(camera.rotation.x - offset.y, deg_to_rad(-82.0), deg_to_rad(82.0))


func _physics_process(delta: float) -> void:
	var stick := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	if not stick.is_zero_approx():
		# Fine adjustments near center, fast turns at the edge.
		_look(stick * stick.length() * STICK_LOOK_SPEED * delta)
	if carrying_bulky or not toggle_crouch:
		_stay_low = false
	if not toggle_sprint:
		_keep_running = false
	var wants_crouch := _stay_low if toggle_crouch else not carrying_bulky and Input.is_action_pressed("crouch")
	var height := CROUCH_HEIGHT if wants_crouch else standing_height
	if wants_crouch or _can_stand():
		_set_height(move_toward(_capsule.height, height, 4.0 * delta))
	crouched = wants_crouch or _capsule.height < standing_height - 0.05

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var movement := transform.basis * Vector3(input.x, 0.0, input.y)
	var running := _keep_running if toggle_sprint else Input.is_action_pressed("run")
	running = running and not crouched
	sprinting = running and not movement.is_zero_approx()
	var speed := RUN_SPEED if running else WALK_SPEED
	if crouched:
		speed = CROUCH_SPEED
	if carrying_bulky:
		speed *= 0.67
	if on_wet_walkway and not crouched:
		speed *= 0.92
	var desired := Vector2(movement.x, movement.z) * speed
	var planar := Vector2(velocity.x, velocity.z)
	var rate := 19.0 if desired.length_squared() < planar.length_squared() else 12.0
	planar = planar.move_toward(desired, delta * rate)
	velocity.x = planar.x
	velocity.z = planar.y
	var start := position
	# Floor snap maintains contact on ramps without fighting the slower walk speed.
	velocity.y = 0.0 if is_on_floor() else velocity.y - 20.0 * delta
	move_and_slide()

	# Advance by actual travel. Pushing against a wall is silent.
	var travel := Vector2(position.x - start.x, position.z - start.z).length() if is_on_floor() else 0.0
	var spacing := 0.54 if crouched else (1.25 if running else 0.77)
	_step_progress += travel / spacing
	if _step_progress >= 1.0:
		_step_progress = fmod(_step_progress, 1.0)
		footstep.emit(global_position, crouched)
	var amplitude := 0.006 if crouched else (0.022 if running else 0.012)
	_bob = move_toward(_bob, amplitude if travel > 0.0001 else 0.0, delta * 0.12)
	camera.position.y += _bob * sin(TAU * _step_progress)


func _set_height(height: float) -> void:
	_capsule.height = height
	_shape.position.y = height * 0.5
	camera.position.y = height - 0.16


func _can_stand() -> bool:
	if is_equal_approx(_capsule.height, standing_height):
		return true
	var standing := CapsuleShape3D.new()
	standing.radius = _capsule.radius
	standing.height = standing_height
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = standing
	query.transform.origin = global_position + Vector3.UP * (standing_height / 2.0 + 0.02)
	query.collision_mask = collision_mask
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()
