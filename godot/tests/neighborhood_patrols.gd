extends SceneTree

const Mission := preload("res://scripts/mission.gd")
const Guard := preload("res://scripts/guard.gd")
var problems := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	for mode in [0, 1]:
		await _check_schedule(Mission.Job.MAPLEWOOD, mode, 115)
		await _check_schedule(Mission.Job.COLLEGE, mode, 60)
		await _check_schedule(Mission.Job.MUSEUM, mode, 60)
	quit(problems)


func _check_schedule(job: Mission.Job, mode: int, seconds: int) -> void:
	var mission := Mission.new()
	mission.job = job
	mission.route = mode
	root.add_child(mission)
	var performers := mission._guards + mission._visitors
	var visits := {}
	var overlaps := {}
	# Probe inside the capsule so normal floor, wall and stair contact is allowed.
	var capsule := CapsuleShape3D.new()
	capsule.radius = Guard.BODY_RADIUS - 0.07
	capsule.height = Guard.BODY_HEIGHT - 0.12
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = capsule
	query.collision_mask = 1 | 8
	var space := mission.get_world_3d().direct_space_state
	for person: Guard in performers:
		visits[person] = {}
	for frame in range(Engine.physics_ticks_per_second * seconds):
		await physics_frame
		for person: Guard in performers:
			for i in range(person.patrol.size()):
				if person.position.distance_to(person.patrol[i]) < 0.57:
					visits[person][i] = true
			query.transform.origin = person.position + Vector3.UP * Guard.BODY_HEIGHT * 0.5
			if not overlaps.has(person) and not space.intersect_shape(query, 1).is_empty():
				overlaps[person] = person.position
	for person: Guard in performers:
		var valid: bool = visits[person].size() == person.patrol.size() and not overlaps.has(person)
		print("PASS " if valid else "FAIL ", Mission.Job.keys()[job], " ", mode, " ", person.patrol_name,
			" visited=", visits[person].keys(), "/", person.patrol.size(), " overlap=", overlaps.get(person))
		if not valid:
			problems += 1
	root.remove_child(mission)
	mission.queue_free()
	await physics_frame
