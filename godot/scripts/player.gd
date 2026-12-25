class_name LedgerPlayer
extends CharacterBody3D

signal footstep(at: Vector3, crouched: bool)

const STANDING_HEIGHT := 1.8
const CROUCH_HEIGHT := 1.05
const WALK_SPEED := 4.1
const CROUCH_SPEED := 2.1
const MOUSE_SENSITIVITY := 0.0022

var camera := Camera3D.new()
var crouched := false
var on_wet_walkway := false
var carrying_bulky := false
var _capsule := CapsuleShape3D.new()
var _shape := CollisionShape3D.new()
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
	var speed := CROUCH_SPEED if crouched else WALK_SPEED
	if carrying_bulky:
		speed *= 0.67
	if on_wet_walkway and not crouched:
		speed *= 0.92
	velocity.x = movement.x * speed
	velocity.z = movement.z * speed
	velocity.y = -1.5 if is_on_floor() else velocity.y - 20.0 * delta
	move_and_slide()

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
