extends RefCounted

# The four street meshes are baked shape-key clips. Skinning is applied after
# the clip, so the same rig can pose the face at any point in a stride.
const Motion := preload("res://scripts/maplewood_locomotion.gd")

enum Bone { BODY, HEAD, LIP, CORNER, WHITE_L, WHITE_R, IRIS_L, IRIS_R,
	LASH_L, LASH_R, BROW_L, BROW_R, TEMPLE_L, TEMPLE_R, FEET, SHINS, THIGHS, ARMS }
# Rest landmarks in metres, in the order of LedgerGuard.Model.
# Chin height, gap below the brow, mouth centre X and Y.
const MARKS := [
	Vector4(1.477, 1.650, -0.012, 1.540),
	Vector4(1.462, 1.618, 0.009, 1.512),
	Vector4(1.431, 1.608, 0.015, 1.493),
	Vector4(1.402, 1.578, -0.001, 1.460),
]
static var _cache := {}

var skeleton := Skeleton3D.new()
var _eyes: Array
var _model: int
var _motion: Motion
var _torso := Transform3D.IDENTITY


func _init(body: MeshInstance3D, model: int) -> void:
	_model = model
	var source := body.mesh as ArrayMesh
	if not _cache.has(source):
		_cache[source] = _prepare(source, model)
	var data: Dictionary = _cache[source]
	body.mesh = data.mesh
	_eyes = data.eyes
	skeleton.name = "ExpressionRig"
	var skin := Skin.new()
	for key in Bone.keys():
		var index := skeleton.add_bone(key)
		skin.add_bind(index, Transform3D.IDENTITY)
	body.get_parent().add_child(skeleton)
	body.skin = skin
	body.skeleton = body.get_path_to(skeleton)


# The iris and lash share dark ink. Only the iris extends to the lower
# edge of each eye. Flood the triangles from there, including split UV seams.
static func _irises(points: PackedVector3Array, indices: PackedInt32Array, mark: Vector4) -> Dictionary:
	var edges := {}
	var seeds := [Vector3.INF, Vector3.INF]
	for i in range(0, indices.size(), 3):
		for j in 3:
			var a := points[indices[i+j]]
			if a.y < mark.w or a.y >= mark.y:
				continue
			var side := int(a.x > 0)
			if a.y < seeds[side].y:
				seeds[side] = a
			if not edges.has(a):
				edges[a] = []
			edges[a].append(points[indices[i+(j+1)%3]])
	var found := {}
	while not seeds.is_empty():
		var v: Vector3 = seeds.pop_back()
		if found.has(v):
			continue
		found[v] = true
		seeds.append_array(edges.get(v, []))
	return found


static func _prepare(source: ArrayMesh, model: int) -> Dictionary:
	var mesh := ArrayMesh.new()
	mesh.blend_shape_mode = source.blend_shape_mode
	for i in source.get_blend_shape_count():
		mesh.add_blend_shape(source.get_blend_shape_name(i))
	var mark: Vector4 = MARKS[model]
	var eyes := []
	for s in source.get_surface_count():
		var arrays := source.surface_get_arrays(s)
		var poses := source.surface_get_blend_shape_arrays(s)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bones := PackedInt32Array()
		var weights := PackedFloat32Array()
		bones.resize(points.size() * 4)
		weights.resize(points.size() * 4)
		var irises := _irises(points, arrays[Mesh.ARRAY_INDEX], mark) if s == 2 else {}
		var eye_points := [[], []]
		var material := source.surface_get_material(s)
		var label := material.resource_name
		for i in points.size():
			var v := points[i]
			var side := int(v.x > 0)
			var bone := Bone.HEAD
			var weight := 1.0
			var other := Bone.BODY
			if s == 1 and v.y > 1.50 and v.z < -0.09:
				bone = Bone.WHITE_L + side
				eye_points[side].append(i)
			elif s == 2 and v.y > mark.w:
				if v.y >= mark.y:
					bone = Bone.BROW_L + side
					other = Bone.TEMPLE_L + side
					weight = 1.0 - smoothstep(0.018, 0.110, absf(v.x - mark.z))
				else:
					bone = (Bone.IRIS_L if irises.has(v) else Bone.LASH_L) + side
			elif (s == 3 and v.y < mark.w + 0.022) or (model >= 2 and s in [4, 5]):
				bone = Bone.CORNER
				other = Bone.LIP
				weight = pow(clampf(absf(v.x - mark.z) / 0.040, 0.0, 1.0), 1.65)
			elif s == 0:
				weight = smoothstep(mark.x - 0.078, mark.x + 0.002, v.y)
			elif label == "Connie_FFF4CA":
				# Let the earphone cords bend down to the unchanged collar.
				weight = smoothstep(1.30, 1.49, v.y)
			elif v.y < mark.x and label != "Connie_A44220":
				weight = 0.0
			# Blend the existing walk mesh across ankles, knees and waist.
			# These additional skin transforms are identity during locomotion.
			if v.y < 1.32:
				if v.y > 0.64 and absf(v.x) > 0.19:
					bone = Bone.ARMS
					other = Bone.BODY
					weight = smoothstep(0.19, 0.255, absf(v.x)) * (1.0 - smoothstep(1.22, 1.32, v.y))
				elif v.y < 0.27:
					bone = Bone.SHINS
					other = Bone.FEET
					weight = smoothstep(0.09, 0.22, v.y)
				elif v.y < 0.65:
					bone = Bone.THIGHS
					other = Bone.SHINS
					weight = smoothstep(0.39, 0.56, v.y)
				else:
					bone = Bone.BODY
					other = Bone.THIGHS
					weight = smoothstep(0.74, 0.97, v.y)
			bones[i*4] = bone
			bones[i*4+1] = other
			weights[i*4] = weight
			weights[i*4+1] = 1.0 - weight
		if s == 1:
			for frame in poses.size()+1:
				var vertices: PackedVector3Array = points if frame == 0 else poses[frame-1][Mesh.ARRAY_VERTEX]
				var pair := PackedVector3Array()
				for ids in eye_points:
					var center := Vector3.ZERO
					for id in ids:
						center += vertices[id]
					pair.append(center / ids.size())
				eyes.append(pair)
		arrays[Mesh.ARRAY_BONES] = bones
		arrays[Mesh.ARRAY_WEIGHTS] = weights
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, poses)
		mesh.surface_set_material(s, material)
	return {"mesh": mesh, "eyes": eyes}


func bind_motion(motion: Motion) -> void:
	_motion = motion


func _eye(side: int) -> Vector3:
	var center: Vector3 = _eyes[0][side]
	for frame in _motion._active_frames:
		var weight := _motion._body.get_blend_shape_value(frame)
		center += (_eyes[frame+1][side] - _eyes[0][side]) * weight
	return center


func _bone(index: int, transform: Transform3D) -> void:
	skeleton.set_bone_pose(index, transform)


static func _around(center: Vector3, basis: Basis, offset := Vector3.ZERO) -> Transform3D:
	return Transform3D(basis, center + offset - basis * center)


func stoop(amount: float) -> void:
	# Angles are relative to the previous joint. Keep the shoes planted
	# and let the hands hang below the shoulders while the spine folds.
	var shin := _around(Vector3(0, 0.12, 0), Basis(Vector3.RIGHT, -0.96 * amount))
	var thigh := shin * _around(Vector3(0, 0.48, 0), Basis(Vector3.RIGHT, 1.96 * amount))
	_torso = thigh * _around(Vector3(0, 0.88, 0), Basis(Vector3.RIGHT, -2.12 * amount))
	_bone(Bone.SHINS, shin)
	_bone(Bone.THIGHS, thigh)
	_bone(Bone.BODY, _torso)
	_bone(Bone.ARMS, _torso * _around(Vector3(0, 1.3, 0), Basis(Vector3.RIGHT, 1.30 * amount)))


func pose(turn: Vector2, gaze: Vector2, blink: float, smile: float, lift: float, focus: float, tilt: float) -> void:
	var left := _eye(0)
	var right := _eye(1)
	var center := (left + right) * 0.5
	var pivot := center + Vector3(0, -0.068, 0.125)
	var head := _torso * _around(pivot, Basis.from_euler(Vector3(turn.y, -turn.x, tilt)))
	_bone(Bone.HEAD, head)
	# Collins already smiles in the imported rest pose.
	var curve := smile - (0.42 if _model == 0 else 0.0)
	_bone(Bone.LIP, head * Transform3D(Basis.IDENTITY, Vector3(0, -0.005 * curve, -0.002 * absf(curve))))
	_bone(Bone.CORNER, head * Transform3D(Basis.IDENTITY, Vector3(0, 0.011 * curve, -0.005 * absf(curve))))
	for i in 2:
		var eye := left if i == 0 else right
		var side := -1.0 if i == 0 else 1.0
		var openness := clampf(1.0 + 0.16 * lift - 0.22 * focus, 0.7, 1.18)
		var scale_y := lerpf(openness, 0.035, blink)
		var drop := Vector3(0, -blink * 0.005, 0.024 * smoothstep(0.76, 1.0, blink))
		var lids := Basis.from_scale(Vector3(1, scale_y, 1))
		_bone(Bone.WHITE_L+i, head * _around(eye, lids, drop))
		var move := Vector3(gaze.x*0.009, gaze.y*0.004*scale_y, side*gaze.x*0.004 - 0.0015)
		_bone(Bone.IRIS_L+i, head * _around(eye, lids, drop + move))
		var lash := Basis.from_scale(Vector3(1, lerpf(openness, 0.39, blink), 1))
		_bone(Bone.LASH_L+i, head * _around(eye, lash, Vector3(0, -blink*0.012, -blink*0.006)))
		# Translate the two ends of a brow independently. Rotating these
		# curved strips around a flat pivot sinks their tips into the forehead.
		var brim := -0.023 if _model == 0 else 0.0
		var inner := brim + 0.019 * lift - 0.020 * focus
		var outer := brim + 0.003 * lift + 0.004 * focus
		var push := -0.004 if _model == 0 else -0.002
		_bone(Bone.BROW_L+i, head * Transform3D(Basis.IDENTITY, Vector3(0, inner, push)))
		_bone(Bone.TEMPLE_L+i, head * Transform3D(Basis.IDENTITY, Vector3(0, outer, push)))
