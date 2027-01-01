extends RefCounted

const IDLE_CYCLE_SECONDS := 2.4

# All four street imports put the eye whites on surface 1. Sample its facial
# vertices once per mesh, then use the same blend weights as the rendered pose.
const EYE_SURFACE := 1
static var _profiles: Dictionary[ArrayMesh, PackedFloat32Array] = {}
var _heights: PackedFloat32Array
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
	if not _profiles.has(mesh):
		_profiles[mesh] = _measure_eyes(mesh)
	_heights = _profiles[mesh]
	for frame in range(body.get_blend_shape_count()):
		var pose_name := mesh.get_blend_shape_name(frame)
		if pose_name.begins_with("Walk_"):
			_walk_frames.append(frame)
		elif pose_name.begins_with("Idle_"):
			_idle_frames.append(frame)


static func _measure_eyes(mesh: ArrayMesh) -> PackedFloat32Array:
	var rest: PackedVector3Array = mesh.surface_get_arrays(EYE_SURFACE)[Mesh.ARRAY_VERTEX]
	var eyes := PackedInt32Array()
	for i in rest.size():
		var v := rest[i]
		if v.y > 1.50 and v.z < -0.09 and absf(v.x) < 0.13:
			eyes.append(i)
	if eyes.is_empty():
		push_error("No eye landmarks on " + mesh.resource_path)
		return PackedFloat32Array([1.58])
	var heights := PackedFloat32Array()
	var poses := mesh.surface_get_blend_shape_arrays(EYE_SURFACE)
	for pose in poses.size() + 1:
		var vertices: PackedVector3Array = rest if pose == 0 else poses[pose - 1][Mesh.ARRAY_VERTEX]
		var total := 0.0
		for i in eyes:
			total += vertices[i].y
		heights.append(total / eyes.size())
	return heights


func eye_height() -> float:
	var height := _heights[0]
	for frame in _active_frames:
		if frame + 1 < _heights.size():
			height += (_heights[frame + 1] - _heights[0]) * _body.get_blend_shape_value(frame)
	return height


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
