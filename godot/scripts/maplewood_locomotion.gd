extends RefCounted

const IDLE_CYCLE_SECONDS := 2.4

var _body: MeshInstance3D
var _stride: float
var _walk_frames := PackedInt32Array()
var _idle_frames := PackedInt32Array()
var _active_frames := PackedInt32Array()
var _walk_phase := 0.0
var _idle_phase := 0.0
var _walk_weight := 0.0


func _init(body: MeshInstance3D, stride: float, idle_offset := 0.0) -> void:
	_body = body
	_stride = stride
	_idle_phase = fposmod(idle_offset, 1.0)
	var mesh := body.mesh as ArrayMesh
	for frame in range(body.get_blend_shape_count()):
		var pose_name := mesh.get_blend_shape_name(frame)
		if pose_name.begins_with("Walk_"):
			_walk_frames.append(frame)
		elif pose_name.begins_with("Idle_"):
			_idle_frames.append(frame)


func step(delta: float, travel: float) -> void:
	_walk_phase = fposmod(_walk_phase + travel / _stride, 1.0)
	_idle_phase = fposmod(_idle_phase + delta / IDLE_CYCLE_SECONDS, 1.0)
	# A short blend keeps the original clips while removing the abrupt pose pop
	# when an actor starts or finishes a patrol leg.
	_walk_weight = move_toward(_walk_weight, 1.0 if travel > 0.0001 else 0.0, delta * 3.5)

	for frame in _active_frames:
		_body.set_blend_shape_value(frame, 0.0)
	_active_frames.clear()
	_sample(_walk_frames, _walk_phase, _walk_weight)
	_sample(_idle_frames, _idle_phase, 1.0 - _walk_weight)


func _sample(frames: PackedInt32Array, phase: float, weight: float) -> void:
	if frames.is_empty() or weight <= 0.0:
		return
	if frames.size() == 1:
		_body.set_blend_shape_value(frames[0], weight)
		_active_frames.append(frames[0])
		return
	var sample := phase * frames.size()
	var first := int(sample)
	var next := (first + 1) % frames.size()
	var blend := sample - first
	_body.set_blend_shape_value(frames[first], weight * (1.0 - blend))
	_body.set_blend_shape_value(frames[next], weight * blend)
	_active_frames.append(frames[first])
	_active_frames.append(frames[next])
