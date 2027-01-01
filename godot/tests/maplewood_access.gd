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
	await _check_player_pace()
	await _check_stairs()
	await _check_listing()
	await _check_house_approaches(false)
	await _check_house_approaches(true)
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
		"bennett_garage_side": [false, false],
		"bennett_rear": [true, true],
		"whitmore_balcony": [true, true],
		"whitmore_garden": [false, false],
		"viewing_front": [true, false],
		"viewing_rear_kitchen": [true, true],
		"viewing_side_service": [false, true],
		"viewing_upper_service": [false, false],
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


func _check_listing() -> void:
	var map := await _new_map(false)
	var player := Player.new()
	map.add_child(player)
	player.set_physics_process(false)
	player.position = Vector3(-45.15, 0.0, -4.8)
	await physics_frame
	player.camera.look_at(map.get_node("Folded property listing").global_position)
	_check(not map.listing_collected and map.aiming_at_listing(player),
		"Arthur’s Market listing is available when deliberately aimed at")
	var hint: String = map.listing_hint()
	_check(hint.contains("lane, side door") and hint.contains("west garden door") and hint.contains("rear stair to office"),
		"The optional listing retains side and rear access directions")
	_check(map.visited.is_empty(), "The optional listing does not count as a surveyed house")
	player.rotation.y += PI
	player.camera.rotation = Vector3.ZERO
	_check(not map.aiming_at_listing(player), "Facing away leaves the market listing untargeted")
	map.collect_listing()
	_check(map.listing_collected and not map.aiming_at_listing(player)
		and map.get_node("Folded property listing").collision_layer == 0,
		"Collecting the listing records it and removes its target")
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
	# Look down each lane from beyond the far end of a piece of cover.
	# Test the guard's actual eye ray, including the player's change in height.
	var low_cover := [Vector3(3.7, 0.04, -24.7), Vector3(-6, 0.04, 27.1)]
	var screens := [Vector3(9.3, 0.04, -24.7), Vector3(4, 0.04, 27.1)]
	for at: Vector3 in low_cover + screens:
		guard.position = at + Vector3.RIGHT * 4.0
		player.position = at + Vector3.LEFT * 1.65
		player._set_height(Player.STANDING_HEIGHT)
		await physics_frame
		_check(player.test_move(player.transform, Vector3.RIGHT), "Solid lane cover at %s" % at)
		_check(guard._has_sight(player) == (at in low_cover), "Only low cover exposes a standing player at %s" % at)
		player._set_height(Player.CROUCH_HEIGHT)
		_check(not guard._has_sight(player), "Crouching breaks sight at %s" % at)
		player.position.z = signf(at.z) * 26.0
		_check(guard._has_sight(player), "Stepping out past the end restores sight at %s" % at)
	map.queue_free()
	await physics_frame


func _check_player_pace() -> void:
	var map := await _new_map(false)
	var player := Player.new()
	player.position = Maplewood.START
	map.add_child(player)
	player.collision_mask |= Maplewood.GLASS
	var steps: Array[Vector3] = []
	player.footstep.connect(func(at: Vector3, _quiet: bool) -> void: steps.append(at))
	await physics_frame
	Input.action_press("move_forward")
	for frame in range(60):
		await physics_frame
	_check(is_equal_approx(-player.velocity.z, Player.WALK_SPEED) and steps.size() == 2,
		"Walking from Arthur's Market emits steps by distance after accelerating")
	Input.action_press("run")
	for frame in range(24):
		await physics_frame
	_check(is_equal_approx(-player.velocity.z, Player.RUN_SPEED), "Holding run reaches full speed")
	Input.action_press("crouch")
	for frame in range(24):
		await physics_frame
	_check(player.crouched and is_equal_approx(-player.velocity.z, Player.CROUCH_SPEED),
		"Crouching overrides running")
	Input.action_release("crouch")
	Input.action_release("run")
	player.position = Vector3(-6.5, 0.01, -6.0)
	for frame in range(45):
		await physics_frame
	var at_wall := steps.size()
	for frame in range(60):
		await physics_frame
	Input.action_release("move_forward")
	_check(player.is_on_wall() and steps.size() == at_wall, "Pushing against Bennett's wall makes no footsteps")
	map.queue_free()
	await physics_frame


func _check_house_approaches(after_dark: bool) -> void:
	var map := await _new_map(after_dark)
	var player := Player.new()
	map.add_child(player)
	player.set_physics_process(false)
	player.collision_mask |= Maplewood.GLASS
	var state := "after dark" if after_dark else "in the morning"
	_check(map.has_node("Maplewood stars") == after_dark, "Star field follows the schedule " + state)
	_check(map.has_node("Folded morning Gazette") != after_dark, "Bennett mailbox follows the schedule " + state)
	var trees := map.find_children("Crescent tree*", "Node3D", false, false)
	_check(not trees.is_empty() and trees.all(func(plant): return absf(plant.position.z) > 7.5 and plant.has_node("Solid trunk")),
		"Street trees stay off the road and pavement with matching trunk collision " + state)
	var fences := map.find_children("Weathered rear fence planks*", "MultiMeshInstance3D", false, false)
	_check(fences.size() == 2, "Both rear boundaries have a visible fence " + state)
	var pavement := Transform3D(Basis.IDENTITY, Vector3(-8, 0.10, -5.85))
	_check(not player.test_move(pavement, Vector3.RIGHT * 22.0), "Walk past the porch and garage " + state)
	for side: float in [-1, 1]:
		var lane := Transform3D(Basis.IDENTITY, Vector3(-40.0, 0.1, 26.0 * side))
		_check(not player.test_move(lane, Vector3.RIGHT * 80.0), "Continuous rear lane %s %s" % [side, state])
		lane.origin.x = 1.25
		var hit := KinematicCollision3D.new()
		_check(player.test_move(lane, Vector3.BACK * 4.0 * side, hit) and "Rear lane fence" in hit.get_collider().name,
			"Player capsule stops at rear fence %s %s" % [side, state])
		_check(fences.any(func(batch):
			var board: Transform3D = batch.multimesh.get_instance_transform(0)
			return is_equal_approx(batch.position.z, 28.0 * side) and absf(board.origin.z) < 0.09),
			"Visible planks sit on the matching rear boundary %s %s" % [side, state])
	for public: Vector3 in [Vector3(7.8, 0, -6), Vector3(-2, 0, -6.8), Vector3(16.6, 0, -16.3),
			Vector3(21.55, 0, -9.7), Vector3(7.2, 0, 17.5), Vector3(1.25, 0, 22.7)]:
		_check(not map.restricted(public), "Public approach at %s %s" % [public, state])
	for private_room: Vector3 in [Vector3(7.8, 0, -9), Vector3(-2, 0, -8), Vector3(19, 0, -15),
			Vector3(4.3, 0, 16), Vector3(-5, 3.2, 11), Vector3(-4, 2.2, 22.6), Vector3(24, 3.2, -10)]:
		_check(map.restricted(private_room), "Private threshold at %s %s" % [private_room, state])
	_check(map.restricted(Vector3(-5, 0, 14.1)) == after_dark, "Viewing parlour follows opening hours " + state)
	player.position = Vector3(2.0, 0.04, 9.05)
	_check(await _walk_route(player, [Vector3(-1.8, 0, 9.05), Vector3(-2.73, 0, 10.1),
		Vector3(-3.0, 0, 10.97), Vector3(-3.0, 0, 12.56), Vector3(-4.55, 0, 13.32)]),
		"Showroom aisle reaches the sample ledger on the sideboard " + state)
	player.velocity = Vector3.ZERO
	player.position = Vector3(12.16, 0.04, -24.8)
	var approach := await _walk_route(player, [Vector3(12.16, 0.02, -21.85), Vector3(11.22, 0.02, -21.85)])
	_check(approach and _open_from_player(map, player, "bennett_garage_side"),
		"Bennett’s lane path leads to an operable garage side door %s" % state)
	_check(await _walk_route(player, [Vector3(9.72, 0.02, -21.85), Vector3(8.10, 0.02, -21.85),
		Vector3(8.1, 0.02, -20.1), Vector3(4.62, 0.02, -20.1), Vector3(-2.42, 0.02, -20.1),
		Vector3(-2.42, 0.02, -12.48), Vector3(-5.0, 0.02, -12.48), Vector3(-5.0, 3.2, -20.60)]),
		"Bennett’s side door, garage aisle and mudroom connect to the west stair %s" % state)

	player.position = Vector3(16.55, 0.04, -10.5)
	player.velocity = Vector3.ZERO
	approach = await _walk_route(player, [Vector3(16.55, 0.02, -16.31), Vector3(17.22, 0.02, -16.31)])
	_check(approach and _open_from_player(map, player, "whitmore_garden"),
		"Whitmore’s west walk reaches the garden door %s" % state)
	_check(await _walk_route(player, [Vector3(19.05, 0.02, -16.31), Vector3(24.45, 0.02, -16.31),
		Vector3(24.45, 0.02, -12.5), Vector3(25.9, 0.02, -12.5), Vector3(25.9, 3.2, -17.7)]),
		"Whitmore’s garden door connects through the sitting room to the east stair %s" % state)

	player.position = Vector3(0.82, 0.04, 25.5)
	player.velocity = Vector3.ZERO
	approach = await _walk_route(player, [Vector3(0.82, 0.02, 22.60), Vector3(-6.54, 3.20, 22.60)])
	_check(approach and map.visit_upper_floor(player.position).is_empty(),
		"Viewing House rear stair is walkable and the landing stays outside the survey %s" % state)
	_check(_open_from_player(map, player, "viewing_upper_service"),
		"Viewing House has an operable office door from the rear landing %s" % state)
	var inside := await _walk_route(player, [Vector3(-6.54, 3.2, 20.72)])
	_check(inside and map.visit_upper_floor(player.position) == "Viewing House No. 05",
		"Viewing House survey registers after crossing the office threshold %s" % state)
	_check(await _walk_route(player, [Vector3(-6.54, 3.2, 22.60), Vector3(0.82, 0.02, 22.60),
		Vector3(0.82, 0.02, 25.5)]), "Viewing House service stair also works as an exit %s" % state)
	await _check_rear_rooms(map, player, state)
	map.queue_free()
	await physics_frame


func _check_rear_rooms(map: Maplewood, player: Player, state: String) -> void:
	player.position = Vector3(24, 0.08, -26)
	player.velocity = Vector3.ZERO
	_check(await _walk_route(player, [Vector3(24, 0, -19.22), Vector3(24, 0, -26)]),
		"Whitmore’s open kitchen exit connects to the rear lane both ways " + state)

	player.position = Vector3(3.34, 3.25, -19.46)
	player.velocity = Vector3.ZERO
	_check(_open_from_player(map, player, "bennett_bath") and await _walk_route(player, [
		Vector3(3.34, 3.2, -21.24), Vector3(3.72, 3.2, -22.33),
		Vector3(3.34, 3.2, -21.24), Vector3(3.34, 3.2, -19.46)]),
		"Bennett’s bathroom is accessible from the hall and back " + state)

	player.position = Vector3(3.70, 3.25, 11.10)
	player.velocity = Vector3.ZERO
	var approach := await _walk_route(player, [Vector3(3.70, 3.2, 16.62), Vector3(4.535, 3.2, 16.62)])
	_check(approach and _open_from_player(map, player, "viewing_bath") and await _walk_route(player, [
		Vector3(4.535, 3.2, 18.01), Vector3(4.30, 3.2, 19.78), Vector3(4.535, 3.2, 18.01),
		Vector3(4.535, 3.2, 16.62), Vector3(3.70, 3.2, 16.62), Vector3(3.70, 3.2, 11.10)]),
		"Viewing House bathroom can be reached past the bed and exited " + state)


func _open_from_player(map: Maplewood, player: Player, id: String) -> bool:
	var door: StaticBody3D = map.doors[id]
	player.camera.look_at(door.global_position)
	if map.door_target(player) != door:
		return false
	map.operate(door)
	return door.collision_layer == 0


func _walk_route(player: Player, targets: Array[Vector3]) -> bool:
	for target: Vector3 in targets:
		var arrived := false
		for frame in range(1 + ceili(player.position.distance_to(target) * 35.0) + 65):
			var gap := target - player.position
			if Vector2(gap.x, gap.z).length() < 0.09 and absf(gap.y) < 0.27:
				arrived = true
				break
			var walk := Vector3(gap.x, 0.0, gap.z).limit_length(0.08) * 48.0
			player.velocity.x = walk.x
			player.velocity.z = walk.z
			player.velocity.y = -1.5 if player.is_on_floor() else player.velocity.y - 20.0 / 60.0
			player.move_and_slide()
			await physics_frame
		if not arrived:
			print("Route stopped at ", player.position, " approaching ", target)
			return false
	return true


func _check(passes: bool, description: String) -> void:
	if passes:
		print("PASS ", description)
	else:
		_failures += 1
		push_error("FAIL " + description)
