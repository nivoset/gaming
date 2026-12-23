extends SceneTree

const Maplewood := preload("res://scripts/maplewood/maplewood.gd")
const Player := preload("res://scripts/player.gd")
const Guard := preload("res://scripts/guard.gd")

var _failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await _check_doors(false)
	await _check_doors(true)
	await _check_glass_layers()
	await _check_solid_sight_and_movement()
	await _check_stairs()
	quit(0 if _failures == 0 else 1)


func _new_map(after_dark: bool) -> Node3D:
	var map := Maplewood.new()
	map.after_dark = after_dark
	root.add_child(map)
	map.build()
	await physics_frame
	await physics_frame
	return map


func _check_doors(after_dark: bool) -> void:
	var map := await _new_map(after_dark)
	var expected := {
		"bennett_garage_bay": [true, false],
		"bennett_rear": [true, true],
		"whitmore_balcony": [true, true],
		"viewing_front": [true, false],
		"viewing_rear_kitchen": [true, true],
		"viewing_side_service": [false, true],
	}
	for label: String in expected:
		if not map.doors.has(label):
			_check(false, "%s door exists in %s state" % [label, "dark" if after_dark else "morning"])
			continue
		var door: StaticBody3D = map.doors[label]
		# The arrays are indexed [morning_open, dark_open].
		var should_open: bool = expected[label][1] if after_dark else expected[label][0]
		_check((door.collision_layer == 0) == should_open, "%s starts with correct access in %s" % [label, "dark" if after_dark else "morning"])
		var locked: bool = door.get_meta("locked")
		_check(locked == (after_dark and label in ["bennett_garage_bay", "viewing_front"]), "%s starts with correct lock state" % label)
		var before := door.collision_layer
		var result: String = map.operate(door)
		if locked:
			_check(door.collision_layer == before and result.contains("locked"), "%s rejects operation while locked" % label)
		else:
			_check(door.collision_layer != before, "%s toggles while unlocked" % label)
	map.queue_free()
	await physics_frame


func _check_glass_layers() -> void:
	var map := await _new_map(false)
	# Bennett's street window is centered on z=-7.2; cast through the pane.
	var from := Vector3(-5.1, 1.65, -6.0)
	var to := Vector3(-5.1, 1.65, -8.0)
	var space := map.get_world_3d().direct_space_state
	var solid_ray := PhysicsRayQueryParameters3D.create(from, to, 1)
	var glass_ray := PhysicsRayQueryParameters3D.create(from, to, 8)
	var both_ray := PhysicsRayQueryParameters3D.create(from, to, 1 | 8)
	var glass_hit := space.intersect_ray(glass_ray)
	var both_hit := space.intersect_ray(both_ray)
	_check(space.intersect_ray(solid_ray).is_empty(), "geometry ray passes through glass")
	_check(not glass_hit.is_empty() and String(glass_hit.get("collider").name).contains("window"), "glass ray detects the window pane")
	_check(not both_hit.is_empty() and String(both_hit.get("collider").name).contains("window"), "combined geometry and glass ray detects glass")
	map.queue_free()
	await physics_frame


func _check_stairs() -> void:
	var map := await _new_map(false)
	var player := Player.new()
	map.add_child(player)
	await physics_frame
	player.set_physics_process(false)
	var stairs := [
		[Vector3(-5.0, 0.05, -13.0), Vector3(-5.0, 3.25, -20.0), "Bennett west stair"],
		[Vector3(25.9, 0.05, -12.85), Vector3(25.9, 3.25, -17.55), "Whitmore east stair"],
		[Vector3(0.45, 0.05, 16.5), Vector3(0.45, 3.25, 12.1), "Viewing House stair"],
	]
	for item in stairs:
		var lower: Vector3 = item[0]
		var upper: Vector3 = item[1]
		var label: String = item[2]
		player.global_position = lower
		player.velocity = Vector3.ZERO
		for frame in range(240):
			var horizontal := Vector3(upper.x - player.global_position.x, 0, upper.z - player.global_position.z).normalized()
			player.velocity.x = horizontal.x * 3.0
			player.velocity.z = horizontal.z * 3.0
			player.velocity.y = -1.5 if player.is_on_floor() else player.velocity.y - 20.0 / 60.0
			player.move_and_slide()
			await physics_frame
			if player.global_position.distance_to(upper) < 0.8:
				break
		_check(player.global_position.distance_to(upper) < 0.8, "%s ramp is traversable by the player capsule" % label)
		_check(player.global_position.y < upper.y + 0.25, "%s does not launch the player through the upper wall" % label)
	map.queue_free()
	await physics_frame


func _check_solid_sight_and_movement() -> void:
	var map := await _new_map(true)
	var player := Player.new()
	var guard := Guard.new()
	map.add_child(player)
	map.add_child(guard)
	player.set_physics_process(false)
	player.collision_mask |= Maplewood.GLASS
	guard.collision_mask |= Maplewood.GLASS
	player.position = Vector3(2.0, 0.0, 8.8)
	guard.position = Vector3(2.0, 0.0, 6.8)
	await physics_frame
	_check(not guard._has_sight(player), "Closed viewing door blocks NPC sight")
	for frame in range(40):
		player.velocity = Vector3(0, -1.5, -3)
		guard.velocity = Vector3(0, -1.5, 3)
		player.move_and_slide()
		guard.move_and_slide()
		await physics_frame
	_check(player.position.z > 8.1 and guard.position.z < 7.53, "Closed viewing door blocks player and NPC capsules")
	player.position = Vector3(-5.1, 0.01, -8.0)
	guard.position = Vector3(-5.1, 0.0, -6.0)
	await physics_frame
	_check(guard._has_sight(player), "NPC can see through Bennett's designated clear window")
	player.position.x = -6.5
	guard.position.x = -6.5
	await physics_frame
	_check(not guard._has_sight(player), "Opaque exterior beside the clear window blocks NPC sight")
	map.queue_free()
	await physics_frame


func _check(passes: bool, description: String) -> void:
	if passes:
		print("PASS ", description)
	else:
		_failures += 1
		push_error("FAIL " + description)
