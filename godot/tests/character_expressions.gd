extends SceneTree

const Guard := preload("res://scripts/guard.gd")
const Player := preload("res://scripts/player.gd")
const Mood := Guard.Face.Mood
const Bone := Guard.Face.Rig.Bone
const DT := 1.0 / 60.0
var failures := 0
var player := Player.new()


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1


func _run() -> void:
	root.add_child(player)
	player.set_physics_process(false)
	for model in Guard.Model.values():
		await _test(model)
	print("Expression failures: ", failures)
	quit(1 if failures else 0)


func _test(model: int) -> void:
	var actor := Guard.new()
	actor.character_model = model
	actor.patrol_name = Guard.Model.keys()[model]
	root.add_child(actor)
	var guest := Guard.new()
	guest.visitor = true
	guest.character_model = model
	guest.patrol_name = "Guest " + actor.patrol_name
	root.add_child(guest)
	player.position = Vector3(1, 0, -2)
	await physics_frame
	var rig := actor.face.rig.skeleton
	var body := actor.get_node("NPCModel/Body") as MeshInstance3D
	var other := guest.get_node("NPCModel/Body") as MeshInstance3D
	_check(body.mesh == other.mesh and rig != guest.face.rig.skeleton, "Shared mesh, separate poses")
	_check(body.get_node(body.skeleton) == rig and body.skin.get_bind_count() == Bone.size(), "Skin binding")
	var influences := {}
	for surface in body.mesh.get_surface_count():
		var arrays := body.mesh.surface_get_arrays(surface)
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		for j in bones.size():
			if weights[j] > 0.0:
				influences[bones[j]] = true
	_check(influences.size() == Bone.size(), "Some facial controls have no vertices")
	var first_blink := -1
	var guest_blink := -1
	var moods := {}
	var notice := [0]
	actor.notice_confirmed.connect(func(_name, _reason): notice[0] += 1)
	for frame in 420:
		actor.tick(DT, player, false)
		guest.tick(DT, player, false, false)
		moods[actor.face.mood] = true
		if actor.face.blink > 0.95 and first_blink < 0:
			first_blink = frame
			_check(rig.get_bone_pose(Bone.WHITE_L).basis.y.length() < 0.12, "Eye must close")
		if guest.face.blink > 0.95 and guest_blink < 0:
			guest_blink = frame
		if frame == 29:
			_check(actor.face.turn.x > 0.25 and actor.face.gaze.x > 0.1, "Head and eyes track player")
			_check(actor.rotation == Vector3.ZERO, "Looking does not rotate collision body")
	_check(first_blink >= 0 and guest_blink >= 0 and first_blink != guest_blink, "Independent blinks")
	for state in [Mood.CURIOUS, Mood.SUSPICIOUS, Mood.ALARMED, Mood.STERN]:
		_check(moods.has(state), "Missing mood " + Mood.keys()[state])
	_check(notice[0] == 1 and guest.suspicion == 0 and guest.face.mood == Mood.FRIENDLY, "Guard and visitor roles")
	_check(actor.face._pose.x < -0.5 and guest.face._pose.x > 0.5, "Different mouths on the same mesh")
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(5, 3, 0.2)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(0, 1.5, -1)
	root.add_child(wall)
	await physics_frame
	for frame in 710:
		actor.tick(DT, player, false)
		guest.tick(DT, player, false, false)
		moods[actor.face.mood] = true
		if frame == 59:
			_check(absf(actor.face.turn.x) < 0.12 and guest.face.mood == Mood.CALM, "No tracking through solid cover")
	_check(moods.has(Mood.RELIEVED) and actor.face.mood == Mood.CALM, "Cooldown returns to calm")
	for frame in 32:
		actor._locomotion.step(0.05, Guard.STRIDES[model] / 32.0)
		actor.face.update(0.05, Mood.CURIOUS, actor.eye_position(), actor.global_basis)
		for i in Bone.size():
			_check(rig.get_bone_pose(i).is_finite(), "Finite expression through a stride")
	print(actor.patrol_name, " blink ticks ", first_blink, " / ", guest_blink, " states ", moods.keys())
	wall.free()
	guest.free()
	actor.free()
