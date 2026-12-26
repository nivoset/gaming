extends RefCounted

const Rig := preload("res://scripts/face_rig.gd")

# Reactions follow the simulation. They never turn the collision body,
# change a witness ray or decide whether a notice has been confirmed.
enum Mood { CALM, FRIENDLY, CURIOUS, SUSPICIOUS, ALARMED, STERN, RELIEVED }
# Mouth curve, raised inner brow, knitted brow and head tilt (radians).
const POSES := [
	Vector4(0.08, 0.00, 0.00, 0.00),
	Vector4(0.86, 0.22, 0.00, 0.05),
	Vector4(-0.12, 0.88, 0.00, 0.10),
	Vector4(-0.43, 0.00, 0.68, -0.05),
	Vector4(-0.89, 1.00, 0.00, 0.00),
	Vector4(-0.80, 0.00, 1.00, 0.00),
	Vector4(0.46, 0.35, 0.00, -0.03),
]

var rig: Rig
var mood := Mood.CALM
var turn := Vector2.ZERO
var gaze := Vector2.ZERO
var blink := 0.0
var _pose: Vector4
var _clock := 0.0
var _next_blink := 0.0
var _rng := RandomNumberGenerator.new()
var _tilt_sign := 1.0
var _intensity := 1.0
var _rest_smile := 0.0
var _reaction := Mood.CALM
var _remaining := 0.0
var _attention := Vector3.INF


func _init(body: MeshInstance3D, model: int, identity: String) -> void:
	rig = Rig.new(body, model)
	# Local randomness keeps expressions independent of job RNG (e.g. the cups).
	_rng.seed = identity.hash()
	_clock = _rng.randf_range(0.0, 4.0)
	_next_blink = _clock + _rng.randf_range(0.5, 4.0)
	_tilt_sign = -1.0 if _rng.randf() < 0.5 else 1.0
	_intensity = _rng.randf_range(0.84, 1.1)
	_rest_smile = _rng.randf_range(-0.12, 0.14) + (0.34 if model == 0 else 0.0)
	_pose = Vector4(_rest_smile, 0, 0, 0)


func react(expression: Mood, seconds: float, at := Vector3.INF) -> void:
	_reaction = expression
	_remaining = seconds
	_attention = at


func is_looking_elsewhere() -> bool:
	return _remaining > 0.0 and _attention.is_finite()


func update(delta: float, base: Mood, eye: Vector3, basis: Basis, target := Vector3.INF) -> void:
	_clock += delta
	var elapsed := _clock - _next_blink
	blink = smoothstep(0.0, 0.065, elapsed) * (1.0 - smoothstep(0.090, 0.19, elapsed))
	if elapsed > 0.19:
		_next_blink = _clock + _rng.randf_range(2.6, 5.8)
	if _reaction == Mood.RELIEVED and base != Mood.CALM:
		_remaining = 0
	if _remaining > 0:
		_remaining -= delta
		mood = _reaction
		if _attention.is_finite():
			target = _attention
	else:
		mood = base
	var desired: Vector4 = POSES[mood]
	if mood == Mood.CALM:
		desired.x = _rest_smile
	else:
		desired *= _intensity
	desired.w *= _tilt_sign
	_pose = _pose.lerp(desired, 1.0 - exp(-delta * 9.5))

	# Eyes lead the chin. When contact breaks, settle rather than continuing
	# to follow a hidden player. Idle glances run at different phases.
	var angles := Vector2(0.095 * sin(_clock * 1.13), 0.027 * sin(_clock * 1.64))
	if target.is_finite():
		var local := basis.inverse() * (target - eye)
		angles.x = atan2(local.x, -local.z)
		angles.y = atan2(local.y, Vector2(local.x, local.z).length())
	var aim := angles.clamp(Vector2(-0.50, -0.23), Vector2(0.50, 0.18))
	turn = turn.lerp(aim * 0.81, 1.0 - exp(-delta * 6.2))
	var glance := ((angles - turn) * 3.8).limit_length()
	gaze = gaze.lerp(glance, 1.0 - exp(-delta * 18.0))
	rig.pose(turn, gaze, blink, _pose.x, _pose.y, _pose.z, _pose.w + 0.018 * sin(_clock * 1.27))
