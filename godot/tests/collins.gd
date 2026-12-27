extends SceneTree

const Mission := preload("res://scripts/mission.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var failed := false
	var args := OS.get_cmdline_user_args()
	for route in 2:
		if ("--day" in args and route == 1) or ("--night" in args and route == 0):
			continue
		var mission := Mission.new()
		mission.job = Mission.Job.MAPLEWOOD
		mission.route = route
		root.add_child(mission)
		var officer := mission.get_node("Officer Collins") as Mission.Guard
		var anchor := officer.position
		var last := 0
		var arrivals := 0
		var target := officer._waypoint
		# Keep CI short. Pass -- --long to check both full 15-minute schedules.
		var seconds := 900 if "--long" in args else 130
		for frame in seconds * 60:
			await physics_frame
			if frame % 1800 == 0 and "--long" in args:
				print(route, " ", frame / 60, " ", officer.position, " ", officer._waypoint)
			if officer._waypoint != target:
				arrivals += 1
				target = officer._waypoint
			if officer.position.distance_to(anchor) > 0.5:
				last = frame
				anchor = officer.position
			# Allow the scheduled 3.5 s stop and the turn at each end.
			if frame - last > 8 * 60:
				push_error("Collins stalled on schedule %d at %.2fs near %s" % [route, last / 60.0, anchor])
				for i in officer.get_slide_collision_count():
					var hit := officer.get_slide_collision(i)
					print(hit.get_collider().name, " ", hit.get_normal(), " ", officer.velocity, " ", officer.position)
				failed = true
				break
		print("Schedule ", route, " arrivals ", arrivals)
		if arrivals <= officer.patrol.size():
			push_error("Collins did not complete the circuit")
			failed = true
		mission.free()
	quit(1 if failed else 0)
