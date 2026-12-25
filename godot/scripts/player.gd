class_name LedgerPlayer
extends CharacterBody3D

signal footstep(at: Vector3, crouched: bool)

const STANDING_HEIGHT := 1.8
const CROUCH_HEIGHT := 1.05
const RUN_SPEED := 4.1
const WALK_SPEED := 1.8
const CROUCH_SPEED := 1.12
const MOUSE_SENSITIVITY := 0.0022

var camera := Camera3D.new()
var crouched := false
var on_wet_walkway := false
var carrying_bulky := false
var _capsule := CapsuleShape3D.new()
var _shape := CollisionShape3D.new()
var walking_pace := false
var _step_progress := 0.0
var _bob := 0.0
var _step_timer := 0.0


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	_capsule.radius = 0.36
	_shape.shape = _capsule
	add_child(_shape)
	camera.name = "FirstPersonView"
	camera.fov = 76.0
	camera.near = 0.06
	add_child(camera)
	_set_height(STANDING_HEIGHT)
	camera.make_current()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.screen_relative.x * MOUSE_SENSITIVITY)
		camera.rotation.x = clampf(
			camera.rotation.x - event.screen_relative.y * MOUSE_SENSITIVITY,
			deg_to_rad(-82.0),
			deg_to_rad(82.0)
		)


func _physics_process(delta: float) -> void:
	var wants_crouch := not carrying_bulky and Input.is_action_pressed("crouch")
	var height := CROUCH_HEIGHT if wants_crouch else STANDING_HEIGHT
	if wants_crouch or _can_stand():
		_set_height(move_toward(_capsule.height, height, 4.0 * delta))
	crouched = wants_crouch or _capsule.height < STANDING_HEIGHT - 0.05

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var movement := transform.basis * Vector3(input.x, 0.0, input.y)
	var running := not walking_pace or Input.is_action_pressed("run")
	var speed := RUN_SPEED if running else WALK_SPEED
	if crouched:
		speed = CROUCH_SPEED if walking_pace else 2.1
	if carrying_bulky:
		speed *= 0.67
	if on_wet_walkway and not crouched:
		speed *= 0.92
	var desired := Vector2(movement.x, movement.z) * speed
	var planar := Vector2(velocity.x, velocity.z)
	var rate := 19.0 if desired.length_squared() < planar.length_squared() else 12.0
	planar = planar.move_toward(desired, delta * rate) if walking_pace else desired
	velocity.x = planar.x
	velocity.z = planar.y
	var start := position
	# Floor snap maintains contact on ramps without fighting the slower walk speed.
	velocity.y = (0.0 if walking_pace else -1.5) if is_on_floor() else velocity.y - 20.0 * delta
	move_and_slide()

	if walking_pace:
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
		return

	_step_timer -= delta
	if input.length_squared() > 0.1 and is_on_floor() and _step_timer <= 0.0:
		_step_timer = 0.65 if crouched else 0.42
		footstep.emit(global_position, crouched)


func _set_height(height: float) -> void:
	_capsule.height = height
	_shape.position.y = height * 0.5
	camera.position.y = height - 0.16


func _can_stand() -> bool:
	if is_equal_approx(_capsule.height, STANDING_HEIGHT):
		return true
	var standing := CapsuleShape3D.new()
	standing.radius = _capsule.radius
	standing.height = STANDING_HEIGHT
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = standing
	query.transform.origin = global_position + Vector3.UP * (STANDING_HEIGHT / 2.0 + 0.02)
	query.collision_mask = collision_mask
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()
