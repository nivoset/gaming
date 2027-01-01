extends "res://tests/college_routes.gd"

# Scripted input plus matched sightline fixtures. Run at 60 Hz.
func _run() -> void:
	seed(1972)
	_game = Game.instantiate()
	root.add_child(_game)
	await _pickups()
	await _start(College.PRANK)
	await _costume_rules()
	await _backstage_route()
	print("Wardrobe and pickups • %d failures" % _failures)
	quit(0 if _failures == 0 else 1)


func _pickups() -> void:
	for job in [Mission.Job.CONSERVATORY, Mission.Job.GALLERY]:
		_game._brief(job)
		_game._start(0)
		_mission = _game.mission
		var list := {"Ledger page":"Ledger page"}
		if job == Mission.Job.CONSERVATORY:
			list.merge({"Spare invitation":"Invitation", "Shift tag":"Shift tag", "Exhibit key":"Exhibit key", "Tray ballast":"Tray ballast"})
		for key in list:
			var stand := _mission.get_node(key) as StaticBody3D
			var asset := stand.get_node("Pickup" if stand.has_node("Pickup") else "Ledger") as Node3D
			_mission.player.position = stand.position + Vector3(0,-0.47,1.32)
			_mission.player.velocity = Vector3.ZERO
			await physics_frame
			_look_at(stand.global_position)
			await physics_frame
			_check(asset.visible and _mission._interaction_target() == stand, "Visible and targetable " + key)
			if key == "Exhibit key":
				await _press_interact()
				_check(asset.visible and not _mission.has_exhibit_key and _mission._key_lid.rotation.x == 0.0,"Locked cabinet keeps its key")
				_mission.has_key_authorization = true
				await physics_frame
				await physics_frame
				_check(_mission._key_lid.rotation.x < -1.5, "Sign-out lifts the glass lid")
			await _press_interact()
			_check(not asset.visible and list[key] in _mission.tools_text(), "Take and record " + key)
			_check(stand.visible and stand.collision_layer != 0 and _mission._interaction_target() != stand, "Keep empty stand solid and inactive")
			var prior := _mission.tools_text()
			await _press_interact()
			_check(_mission.tools_text() == prior, "Repeated E preserves count")


func _costume_rules() -> void:
	var player := _mission.player
	var college := _mission.college
	var w := college.wardrobe
	# A door and privacy partition must block targeting a rack across the hall.
	player.position = Vector3(18.12,0.03,-13.52)
	await physics_frame
	_look_at(college.stations.work_coat.global_position)
	await physics_frame
	_check(college.station_target(player) == null, "Cannot borrow a costume through the wall")
	player.position = Vector3(18.12,0.03,-15.68)
	await physics_frame
	_look_at(college.stations.work_coat.global_position)
	player.carrying_bulky = true
	await _use("work_coat")
	_check(w.worn == "" and w.garments.work_coat.visible, "Owl leaves no hands to change clothes")
	player.carrying_bulky = false
	_mission._confirm_notice("Observer","earlier incident")
	await _use("work_coat")
	_check(w.worn == "work_coat" and not w.garments.work_coat.visible and not _mission.notice.is_empty(), "Coat transfer preserves prior evidence")
	_game._pause()
	_game._resume()
	_check("Wearing crew coat" in _mission.tools_text(), "Worn status survives pause")
	player.position = Vector3(22.33,0.03,-15.68)
	await physics_frame
	_look_at(college.stations.academic_gown.global_position)
	await physics_frame
	await physics_frame
	_check("Wear the academic gown" in _mission.prompt, "Second rack replaces the previous confirmation")
	await _use("academic_gown")
	_check(_mission.prompt.begins_with("Academic gown on"), "Acknowledgement follows the correct garment")
	_check(w.worn == "academic_gown" and w.garments.work_coat.visible and not w.garments.academic_gown.visible, "Swap returns the previous garment")
	_check(w.garments.work_coat.get_parent() == w.hangers.academic_gown and "crew coat" in w.prompt("academic_gown"), "Coat stays on the rack where you changed")
	player.position = Vector3(18.12,0.03,-15.68)
	await physics_frame
	await _use("work_coat")
	_check(w.worn == "" and w.garments.academic_gown.visible, "Return restores street clothes")

	# Keep the four-second scene identical apart from the outfit or distance.
	var observer: Guard = _mission.get_node("Stage manager")
	_mission.set_physics_process(false)
	player.set_physics_process(false)
	player.position = Vector3(23.5,0.45,-3.0)
	observer.patrol = PackedVector3Array([Vector3(29,0.45,-3)])
	observer._waypoint = 0
	for id: String in ["", "work_coat", "academic_gown"]:
		w.worn = id
		observer.position = observer.patrol[0]
		observer.look_at(player.position)
		observer.suspicion = 0.0
		for i in 240:
			observer.tick(1.0/60.0, player, false, true, [], w.fits_role(player, 10.0))
		print("Stage, 5.5 m, four seconds • ", id, " ", observer.suspicion)
		_check(absf(observer.suspicion - (27.2 if id == "academic_gown" else 68.0)) < 0.1,"Only a matching gown slows a distant sighting")
	observer.position = Vector3(26,0.45,-3)
	observer.suspicion = 0
	for i in 60:
		observer.tick(1.0/60.0, player, false, true, [], w.fits_role(player,10.0))
	_check(absf(observer.suspicion - 17.0) < 0.1, "Close observer sees through a gown")
	player.carrying_bulky = true
	_check(not w.fits_role(player,10.0), "Gown cannot disguise the owl")
	w.worn = "work_coat"
	player.position = Vector3(27,0,-8)
	_check(w.fits_role(player,10.0), "Crew may carry props backstage")
	_check(not w.fits_role(player,0.0), "Changing breaks cover briefly")
	player.velocity = Vector3(0,0,4)
	_check(not w.fits_role(player,10.0),"Running defeats the costume")
	player.velocity = Vector3.ZERO
	player.position = Vector3(5.9,3.2,-24.88)
	_check(not w.fits_role(player,10.0),"Theatre costumes do not grant Records access")


func _backstage_route() -> void:
	await _start(College.PRANK)
	var w := _mission.college.wardrobe
	_check(w.worn.is_empty() and w.garments.work_coat.visible and _mission.notice.is_empty(),"Restart clears costume and notice")
	await _walk_path([Vector3(0,0,9), Vector3(-19.7,0,9.1)])
	await _use("diploma")
	_look_at(_mission.college.stations.mascot.global_position)
	await physics_frame
	await physics_frame
	_check("Lift the cardboard owl" in _mission.prompt, "Next pickup takes priority over previous confirmation")
	await _use("mascot")
	await _walk_path([Vector3(-21,0,9.1),Vector3(-22.4,0,8.25),Vector3(-22.4,0,6.55),
		Vector3(-21,0,6.55),Vector3(-21,0,-11.6),Vector3(13.85,0,-11.6),Vector3(13.85,0,-19.05),
		Vector3(27,0,-19.05),Vector3(27,0,-7.7)])
	await _use("prop_table")
	await _walk_path([Vector3(27,0,-8.72),Vector3(22.2,0,-8.72),Vector3(22.2,0,-13.47),Vector3(18.12,0,-13.47)])
	await _use_door("dressing_room_1")
	await _walk(Vector3(18.12,0,-15.68))
	await _use("work_coat")
	_check(w.worn == "work_coat" and "Owl on prop table" in _mission.tools_text(), "Wear coat while the owl waits")
	await _walk_path([Vector3(18.12,0,-13.47),Vector3(22.2,0,-13.47),Vector3(22.2,0,-8.72),Vector3(27,0,-8.72),Vector3(27,0,-7.7)])
	await _use("prop_table")
	await _walk_path([Vector3(26.45,0,-7.4),Vector3(26.45,Auditorium.STAGE_HEIGHT,-5.35)])
	await _use("podium")
	_check(_mission.primary_secured and not _mission.player.carrying_bulky, "Both props delivered after wardrobe detour")
	await _walk_path([Vector3(26.45,0,-7.4),Vector3(27,0,-12.55),Vector3(37.4,0,-12.55),College.Campus.SERVICE_EXIT])
	await _exit("Costume route reaches debrief")
