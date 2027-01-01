class_name LedgerGuard
extends CharacterBody3D

const LURE_SOUNDS := ["coin sound", "a knock", "a rattle"]
const Reaction := preload("res://scripts/indicators/reaction.gd")
const Cue := Reaction.Kind
const Face := preload("res://scripts/expressions.gd")
const Player := preload("res://scripts/player.gd")
const MaplewoodLocomotion := preload("res://scripts/maplewood_locomotion.gd")
const OfficerSearch := preload("res://scripts/maplewood/officer_search.gd")

enum Model { COLLINS, HAROLD, MARGARET, CONNIE }

const MODELS := {
	Model.COLLINS: preload("res://assets/characters/collins.glb"),
	Model.HAROLD: preload("res://assets/characters/harold.glb"),
	Model.MARGARET: preload("res://assets/characters/margaret.glb"),
	Model.CONNIE: preload("res://assets/characters/connie.glb"),
}
const STRIDES := {
	Model.COLLINS: 1.25,
	Model.HAROLD: 1.25,
	Model.MARGARET: 0.95,
	Model.CONNIE: 1.72,
}

signal attention_drawn(source: LedgerGuard, point: Vector3)
signal event_logged(message: String)
signal notice_confirmed(patrol_name: String, stimulus: String)

const SOCIAL_RANGE := 5.0
const GLANCE_SECONDS := 2.1
const GLANCE_COOLDOWN := 5.0
const SPEED := 1.65
const PURSUIT_SPEED := 5.3
const PURSUIT_ACCEL := 12.0
const SPRINT_TURN_RATE := 1.6
const BRAKE_ON_LOST_SIGHT := 0.65
const PURSUIT_MEMORY := 4.0
const ARRIVAL_RADIUS := 0.4
const STANDOFF := 1.0
const CATCH_RANGE := 1.6
const CATCH_SECONDS := 3.0
const REPORT_RANGE := 18.0
const LOOKOUT_SECONDS := 10.0
const TRESPASS := "ignored a trespass warning"
const BODY_RADIUS := 0.36
const BODY_HEIGHT := 1.78
const INVESTIGATION_TIMEOUT := 15.0
const DOOR_LISTEN_SECONDS := 3.0
const TURN_RATE := 5.5
const ACCELERATION := 2.8
const BRAKING := 5.5

var coin_target := Vector3.INF
var coin_bend := 0.0
var patrol_name: String
var patrol: PackedVector3Array
var suspicion := 0.0
var character_model := Model.COLLINS
var skin_color := Color.TRANSPARENT
var visitor := false
var security := false
var challenges_trespass := false
var challenge_left := 0.0
var _challenge_point := Vector3.INF
var close_time := 0.0
var lookout_left := 0.0
var _pursuit_left := 0.0
var _last_seen := Vector3.INF
var street_search: OfficerSearch
var _at_sighting := false
var _travel_anchor := Vector3.INF
var _stalled := 0.0
var _brake_left := 0.0
var social_target := Vector3.INF
var social_focus := Vector3.INF
var screened := false
var observing := false
var remark := ""
var use_baked_navigation := true
var _waypoint := 0
var _investigation_point: Vector3
var _investigation_via := Vector3.INF
var _investigation_stimulus := ""
var _investigation_timer := 0.0
var _listening_door: StaticBody3D
var _post_yaw := INF
var _investigation_travel_elapsed := 0.0
var _notice_cooldown := 0.0
var reaction := Reaction.new()
var _witness_time := 0.0
var _glance_point := Vector3.INF
var _glance_delay := 0.0
var _glance_left := 0.0
var _glance_cooldown := 0.0
var _resume_heading := INF
var face: Face
var _locomotion: MaplewoodLocomotion
var _navigation_agent := NavigationAgent3D.new()
var _navigation_target := Vector3.INF
var _stop_timer := 0.0
var _answering := false
var _listening := 0.0
var _move_speed := 0.0
var _personal_pace := 1.0
var _activities: Dictionary[int, Vector4] = {}
var _look_toward := Vector3.INF


# Route-specific pauses are interruptible by an investigation.
func linger_at(index: int, focus: Vector3, seconds: float) -> void:
	assert(index >= 0 and index < patrol.size())
	_activities[index] = Vector4(focus.x, focus.y, focus.z, seconds)


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	floor_snap_length = 0.25

	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = BODY_HEIGHT
	capsule.radius = BODY_RADIUS
	collision.shape = capsule
	collision.position.y = BODY_HEIGHT * 0.5
	add_child(collision)

	var model := (MODELS[character_model] as PackedScene).instantiate() as Node3D
	model.name = "NPCModel"
	var body := model.get_node("Body") as MeshInstance3D
	add_child(model)
	face = Face.new(body, character_model, patrol_name)
	if skin_color.a > 0.0:
		apply_outfit(body, skin_color)
	if STRIDES.has(character_model):
		var person_hash := patrol_name.hash()
		_personal_pace = 0.92 + float(posmod(person_hash, 17)) / 100.0
		var idle_offset := float(posmod(person_hash >> 4, 1000)) / 1000.0
		_locomotion = MaplewoodLocomotion.new(body, STRIDES[character_model], idle_offset)
		_locomotion.step(0.0, 0.0)
		face.rig.bind_motion(_locomotion)

	# Baked paths sit slightly above the physics floor.
	_navigation_agent.path_desired_distance = 0.4
	_navigation_agent.target_desired_distance = 0.5
	add_child(_navigation_agent)


func tick(delta: float, player: Player, mist_reduces_sight: bool, can_notice := true, screen: Array[Vector3] = [], in_role := false) -> void:
	var start := global_position
	_listening = maxf(0.0, _listening - delta)
	_advance_glance(delta)
	if _pursuit_left > 0.0:
		_tick_pursuit(delta)
	elif street_search and lookout_left > 0.0:
		street_search.search(self, delta)
	elif _challenge_point.is_finite() and can_notice:
		# Pause the route and face the last actual sighting during a warning.
		_brake(delta)
		var toward := _challenge_point - global_position
		rotation.y = rotate_toward(rotation.y, atan2(-toward.x, -toward.z), TURN_RATE * delta)
	elif coin_target.is_finite():
		var offset := coin_target - global_position
		var gap := Vector2(offset.x, offset.z).length()
		if gap > 0.48:
			_move_toward(coin_target, minf(1.35, 3.0 * (gap - 0.30)), delta)
		else:
			_brake(delta)
			if gap > 0.05:
				rotation.y = rotate_toward(rotation.y, atan2(-offset.x, -offset.z), TURN_RATE * delta)
	elif coin_bend > 0:
		_brake(delta)
	elif _investigation_timer > 0.0:
		if listening_at_door():
			_brake(delta)
			_investigation_timer -= delta
		else:
			_listening_door = null
			if _investigation_via.is_finite() and position.distance_squared_to(_investigation_via) < 0.04:
				_investigation_via = Vector3.INF
			var toward := _investigation_via if _investigation_via.is_finite() else _investigation_point
			_move_toward(toward, SPEED * 1.25 * _personal_pace, delta)
			if position.distance_to(_investigation_point) < 0.65:
				_investigation_timer -= delta
			else:
				_investigation_travel_elapsed += delta
				if challenges_trespass and _following_coin():
					_check_door_contact()
		if _investigation_timer <= 0.0 or _investigation_travel_elapsed >= INVESTIGATION_TIMEOUT:
			_investigation_timer = 0.0
			event_logged.emit(patrol_name + " resumed patrol")
	elif _glance_left > 0.0:
		# Brake along the current heading before pivoting. A small angle
		# remains for the head and eyes to cover independently.
		if _move_speed > 0.0:
			_brake(delta)
		else:
			var toward := _glance_point - global_position
			var heading := atan2(-toward.x, -toward.z)
			var turn := maxf(0.0, absf(angle_difference(rotation.y, heading)) - 0.23)
			rotation.y = rotate_toward(rotation.y, heading, minf(turn, TURN_RATE * delta))
	elif is_finite(_resume_heading):
		rotation.y = rotate_toward(rotation.y, _resume_heading, TURN_RATE * delta)
		if absf(angle_difference(rotation.y, _resume_heading)) < 0.001:
			_resume_heading = INF
	elif social_target.is_finite():
		if social_focus.is_finite():
			_brake(delta)
			var toward := social_focus - global_position
			rotation.y = rotate_toward(rotation.y, atan2(-toward.x, -toward.z), TURN_RATE * delta)
		else:
			_move_toward(social_target, 1.25 * _personal_pace, delta)
	elif _stop_timer > 0.0:
		_stop_timer -= delta
		_brake(delta)
		if _look_toward.is_finite():
			var toward := _look_toward - position
			rotation.y = rotate_toward(rotation.y, atan2(-toward.x, -toward.z), TURN_RATE * delta)
	elif is_finite(_post_yaw) and patrol.size() == 1:
		# A noise gives Kit a window. It must not vacate a post forever.
		var back := patrol[0] - global_position
		if Vector2(back.x, back.z).length() > 0.22:
			_move_toward(patrol[0], minf(SPEED, back.length() * 3), delta)
		else:
			_brake(delta)
			rotation.y = rotate_toward(rotation.y, _post_yaw, TURN_RATE * delta)
			if absf(angle_difference(rotation.y, _post_yaw)) < 0.01:
				_post_yaw = INF
	elif street_search and street_search.returning:
		street_search.resume(self, delta)
	elif patrol.size() > 1:
		if position.distance_to(patrol[_waypoint]) < 0.5:
			_look_toward = Vector3.INF
			var arrived := _waypoint
			_waypoint = (_waypoint + 1) % patrol.size()
			if _activities.has(arrived):
				var task := _activities[arrived]
				_stop_timer = maxf(14.0, task.w) if _answering else task.w
				_answering = false
				_look_toward = Vector3(task.x, task.y, task.z)
			elif visitor and _activities.is_empty():
				_stop_timer = 0.75 + float(posmod(patrol_name.hash(), 8)) * 0.25
		if _stop_timer <= 0.0:
			_move_toward(patrol[_waypoint], (1.25 if visitor else SPEED) * _personal_pace, delta)
	if coin_bend > 0 or coin_target.is_finite():
		var lower := 0.0
		if coin_target.is_finite() and not pursuing():
			var to_coin := coin_target - global_position
			if Vector2(to_coin.x, to_coin.z).length() <= 0.61:
				lower = clampf(1.0 - to_coin.y * 0.78, 0.22, 1.0)
		coin_bend = move_toward(coin_bend, lower, delta * 1.9)
		face.rig.stoop(smoothstep(0, 1, coin_bend))
	if _locomotion != null:
		var travel := global_position - start
		# The imported patrol cycle has a walking stride. Lengthen it at a
		# sprint so the feet do not cycle four times per second.
		var stride_scale := 1.0 + smoothstep(2.2, PURSUIT_SPEED, _move_speed)
		_locomotion.step(delta, Vector2(travel.x, travel.z).length() / stride_scale)
	if visitor and not challenges_trespass:
		_update_face(delta, player, false)
		return

	_notice_cooldown = maxf(0.0, _notice_cooldown - delta)
	lookout_left = maxf(0.0, lookout_left - delta)
	var offset := player.position - position
	var distance := offset.length()
	var sight_range := 8.0 if player.crouched else 12.0
	if mist_reduces_sight:
		sight_range = 5.0
	var forward := -global_basis.z.dot(offset.normalized())
	# A running guard commits to the turn. Cutting behind them can break
	# visual contact, even at distances where a patrol would notice movement.
	var facing := forward > 0.5 if pursuing() else (distance < 3.0 or forward > 0.05)
	if challenges_trespass and not pursuing():
		# Footsteps can draw a look. Passing behind someone is not a sighting.
		facing = forward > 0.05 and is_visible_in_tree()
	var seen := (can_notice or lookout_left > 0.0) and distance < sight_range and facing and _has_sight(player)
	screened = (seen and _pursuit_left <= 0.0 and distance >= 3.5 and suspicion <= 65.0 and _notice_cooldown <= 0.0
			and _witness_time <= 0.0 and _behind_group(player.position, screen))
	seen = seen and not screened
	observing = seen
	var previous := suspicion
	_challenge_point = Vector3.INF
	challenge_left = 0.0
	if seen:
		var identified := lookout_left > 0.0
		var continuing_chase := pursuing()
		var rate := 7.0 if player.crouched else 17.0
		if challenges_trespass:
			rate = 20.0 if player.crouched else 30.0
		# The uniform buys time at a distance. A close look or an alarm defeats it.
		# Reading only helps before this observer becomes suspicious.
		var casual := player.blending and suspicion < 20 and not pursuing()
		if (in_role or casual) and distance >= 3.5 and suspicion < 65 and _notice_cooldown <= 0 and _witness_time <= 0:
			rate *= 0.4
		suspicion = minf(100.0, suspicion + delta * rate)
		if identified:
			# A local witness supplied a description. Only a fresh sighting locates Kit.
			suspicion = 100.0
		if security and (suspicion >= 100.0 or _pursuit_left > 0.0):
			_pursue(player.position)
		if challenges_trespass and suspicion > 20.0 and _notice_cooldown <= 0.0 and not pursuing():
			_challenge_point = player.position
			challenge_left = (100.0 - suspicion) / rate
		if suspicion >= 100.0 and _notice_cooldown <= 0.0 and not continuing_chase:
			_notice_cooldown = 10.0
			face.react(Face.Mood.STERN, 1.2)
			var stimulus := TRESPASS if challenges_trespass else "player observed in the open"
			notice_confirmed.emit(patrol_name, "matched a witness description" if identified else stimulus)
	else:
		var fading := 18.0 if not screen.is_empty() and suspicion <= 65.0 else 9.0
		if player.blending and distance >= 3.5 and suspicion < 20 and _witness_time <= 0 and _notice_cooldown <= 0:
			fading = 18.0
		if challenges_trespass:
			fading = 30.0
		suspicion = maxf(0.0, suspicion - delta * fading)

	# Each pursuer must keep Kit in reach continuously. A window or counter
	# can leave a clear view of her face while still preventing a catch.
	if pursuing() and seen and distance <= CATCH_RANGE and _within_reach(player):
		close_time += delta
	else:
		close_time = 0.0
	# A sighting on the last frame still renews the pursuit.
	if _at_sighting and pursuing():
		_pursuit_left -= delta
		if _pursuit_left < 0.0001:
			_pursuit_left = 0.0
			collision_layer &= ~Player.PURSUER_LAYER
			collision_mask &= ~Player.PLAYER_LAYER

	# Only fresh, first-hand suspicion can draw a crowd. A guard turning
	# in response to a colleague must not immediately relay the same cue.
	if previous <= 20.0 and suspicion > 20.0 and _glance_cooldown <= 0.0:
		_draw_attention(player.camera.global_position)
	if previous > 20.0 and suspicion <= 20.0 and _investigation_timer <= 0:
		face.react(Face.Mood.RELIEVED, 1.1)
	_update_face(delta, player, seen)


func distracted() -> bool:
	return _pursuit_left > 0.0 or _glance_point.is_finite() or _investigation_timer > 0 or _witness_time > 0 or suspicion > 20


# Cover is directional and belongs to this observer. Leave the physical sight
# ray alone for explicit witnesses, window climbs and social attention.
func _behind_group(at: Vector3, screen: Array[Vector3]) -> bool:
	if screen.size() < 2 or absf(position.y - at.y) > 1.6:
		return false
	var direction := Vector2(position.x - at.x, position.z - at.z).normalized()
	for member in screen:
		var offset := Vector2(member.x - at.x, member.z - at.z)
		if offset.dot(direction) > 0.35 and absf(offset.cross(direction)) < 0.7:
			return true
	return false


func _draw_attention(point: Vector3) -> void:
	_glance_cooldown = GLANCE_COOLDOWN
	attention_drawn.emit(self, point)


func follow_attention(source: LedgerGuard, point: Vector3) -> void:
	if source == self or _pursuit_left > 0.0 or _glance_cooldown > 0 or suspicion > 20 or _investigation_timer > 0:
		return
	if _witness_time > 0 or face.is_looking_elsewhere() or not is_visible_in_tree():
		return
	var relative := source.global_position - global_position
	var distance := relative.length()
	if distance > SOCIAL_RANGE or absf(relative.y) > 1.6:
		return
	# A visible change in posture, including in peripheral vision.
	if -global_basis.z.dot(relative.normalized()) < -0.3:
		return
	if not _can_see_point(source.eye_position()) or not _can_see_point(point):
		return
	# Store a location, never a reference to a moving player.
	_glance_point = point
	_glance_delay = 0.16 + distance * 0.065 + posmod(patrol_name.hash(), 13) * 0.014
	_glance_cooldown = GLANCE_COOLDOWN


func _advance_glance(delta: float) -> void:
	_glance_cooldown = maxf(0.0, _glance_cooldown - delta)
	if not _glance_point.is_finite():
		return
	if _investigation_timer > 0 or _witness_time > 0 or face.is_looking_elsewhere():
		_cancel_glance()
		return
	if _glance_delay > 0:
		_glance_delay -= delta
		if _glance_delay > 0:
			return
		if suspicion > 20:
			_cancel_glance()
			return
		_glance_left = GLANCE_SECONDS
		if patrol.size() <= 1 or _stop_timer > 0:
			_resume_heading = rotation.y
	_glance_left -= delta
	if _glance_left <= 0 or not _can_see_point(_glance_point):
		_glance_point = Vector3.INF
		_glance_left = 0.0


func _cancel_glance() -> void:
	_glance_point = Vector3.INF
	_glance_left = 0.0
	_resume_heading = INF


func pursuing() -> bool:
	return _pursuit_left > 0.0


func approaching_sighting() -> bool:
	return pursuing() and not observing and not _at_sighting


func _tick_pursuit(delta: float) -> void:
	# Travel, including braking and opening a door, costs no search time.
	# Never update this destination from the player's hidden position.
	if not observing and not _at_sighting:
		var gap := _last_seen - position
		_at_sighting = Vector2(gap.x, gap.z).length() <= ARRIVAL_RADIUS
		if _travel_anchor.distance_to(position) > 0.18 or (street_search and street_search.waiting_at_door()):
			_travel_anchor = position
			_stalled = 0.0
		else:
			_stalled += delta
		# A newly blocked or unreachable sighting must not lock the exit forever.
		if not _at_sighting and _stalled >= 1.5:
			_stalled = 0.0
			_at_sighting = not street_search or street_search.at_route_end(self, _last_seen)
		if _at_sighting and street_search:
			street_search.check_exits(_last_seen)
	if _at_sighting:
		if street_search:
			street_search.search(self, delta)
		else:
			_brake(delta)
	elif street_search:
		street_search.follow(self, _last_seen, delta)
	elif observing:
		_move_toward(_last_seen, PURSUIT_SPEED, delta, true)
	elif _brake_left > 0.0:
		_brake_left -= delta
		_brake(delta)
	else:
		_move_toward(_last_seen, SPEED, delta, false, true)


func search_remaining() -> float:
	return _pursuit_left if not observing else 0.0


func _within_reach(player: Player) -> bool:
	var chest := global_position + Vector3.UP * 1.1
	var target := player.global_position + Vector3.UP * (0.6 if player.crouched else 0.95)
	var query := PhysicsRayQueryParameters3D.create(chest, target, 1 | 8)
	query.hit_from_inside = true
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func hear_identification(source: Vector3) -> bool:
	if not security or pursuing() or not is_visible_in_tree():
		return false
	if absf(source.y - global_position.y) > 2.0 or global_position.distance_to(source) > REPORT_RANGE:
		return false
	lookout_left = LOOKOUT_SECONDS
	if street_search:
		street_search.respond(source)
	else:
		hear_report(source)
	return true


func _pursue(at: Vector3) -> void:
	if _pursuit_left <= 0.0:
		lookout_left = 0.0
		# Only pursuing security can block the escape. Crowds stay passable.
		collision_layer |= Player.PURSUER_LAYER
		collision_mask |= Player.PLAYER_LAYER
		_cancel_glance()
		_investigation_timer = 0.0
		_investigation_stimulus = ""
		_stop_timer = 0.0
		_look_toward = Vector3.INF
	_pursuit_left = PURSUIT_MEMORY
	_at_sighting = false
	_brake_left = BRAKE_ON_LOST_SIGHT
	_travel_anchor = position
	_stalled = 0.0
	_last_seen = Vector3(at.x, position.y, at.z)


func confirm_witness(at: Vector3) -> void:
	# Seeing the act is direct evidence, even before the suspicion meter fills.
	if challenges_trespass:
		_notice_cooldown = 10.0
		challenge_left = 0.0
		_challenge_point = Vector3.INF
	_cancel_glance()
	if _glance_cooldown <= 0:
		_draw_attention(at)
	if security:
		observing = true
		_pursue(at)
	_witness_time = 1.8
	face.react(Face.Mood.STERN, _witness_time, at)
	reaction.set_kind(Cue.CONFIRMED, 0.0)


func _update_reaction(delta: float, seen: bool, greeting: bool) -> void:
	_witness_time = maxf(0.0, _witness_time - delta)
	if (_witness_time > 0 and not pursuing()) or (seen and (suspicion >= 100.0 or pursuing())):
		reaction.set_kind(Cue.CONFIRMED, delta)
	elif _pursuit_left > 0.0:
		reaction.set_kind(Cue.SEARCHING, delta, _last_seen)
	elif suspicion > 65.0:
		reaction.set_kind(Cue.ALARMED, delta)
	elif suspicion > 20.0 and (seen or _investigation_timer <= 0):
		reaction.set_kind(Cue.SUSPICIOUS, delta)
	elif _investigation_timer > 0:
		reaction.set_kind(Cue.SEARCHING, delta, _investigation_point)
	elif _listening > 0:
		reaction.set_kind(Cue.SEARCHING, delta, _look_toward)
	elif seen or face.mood == Face.Mood.CURIOUS:
		reaction.set_kind(Cue.CURIOUS, delta)
	elif greeting:
		reaction.set_kind(Cue.HAPPY if remark.is_empty() else Cue.FRIENDLY, delta)
	elif face.mood == Face.Mood.RELIEVED or (reaction.kind == Cue.RELIEVED and reaction.age < 3.0):
		# Keep the fade on the simulation clock through the end of the pose.
		reaction.set_kind(Cue.RELIEVED, delta)
	else:
		reaction.set_kind(Cue.NONE, delta)


func _update_face(delta: float, player: Player, seen: bool) -> void:
	var mood := Face.Mood.CALM
	var target := Vector3.INF
	if suspicion >= 100.0 or (seen and pursuing()):
		mood = Face.Mood.STERN
	elif suspicion > 65.0:
		mood = Face.Mood.ALARMED
	elif suspicion > 20.0:
		mood = Face.Mood.SUSPICIOUS
	elif seen or _investigation_timer > 0:
		mood = Face.Mood.CURIOUS

	var greeting := false
	var eye := eye_position()
	var offset := player.camera.global_position - eye
	if seen:
		target = player.camera.global_position
	elif approaching_sighting():
		target = _last_seen + Vector3.UP * 1.4
	elif _investigation_timer > 0:
		target = _investigation_point
	elif _glance_left > 0 and mood == Face.Mood.CALM:
		target = _glance_point
		mood = Face.Mood.CURIOUS
	elif social_focus.is_finite():
		target = social_focus
	elif (mood == Face.Mood.CALM and offset.length_squared() < (16.0 if visitor and not remark.is_empty() else 10.24)
			and -global_basis.z.dot(offset.normalized()) > 0.4 and _has_sight(player)):
		greeting = visitor and not face.is_looking_elsewhere()
		target = player.camera.global_position
		mood = Face.Mood.FRIENDLY if visitor else Face.Mood.CURIOUS
	elif _stop_timer > 0.0 and _look_toward.is_finite():
		target = _look_toward
	face.update(delta, mood, eye, global_basis, target)
	_update_reaction(delta, seen, greeting and face.mood == Face.Mood.FRIENDLY)


func sees_throw(player: Player, mist: bool) -> bool:
	# Public areas still have eyewitnesses. A close sound behind someone
	# is not visual evidence of who threw it.
	var offset := player.camera.global_position - eye_position()
	var reach := 5.0 if mist else (8.0 if player.crouched else 12.0)
	return is_visible_in_tree() and offset.length_squared() < reach * reach \
		and -global_basis.z.dot(offset.normalized()) > 0.05 and _has_sight(player)


func watch_thrower(at: Vector3) -> void:
	# No automatic crime report. Hold the glance on the release point, even
	# for a visitor, without tracking the player through cover.
	if _witness_time > 0.0 or suspicion > 65.0:
		return
	face.react(Face.Mood.CURIOUS, 1.6, at)


func found_coin(at: Vector3) -> void:
	var offset := at - _investigation_point
	if _following_coin() and Vector2(offset.x, offset.z).length() < 0.65:
		_investigation_timer = 0.0


func coin_range() -> float:
	if pursuing() or _witness_time > 0 or suspicion >= 65:
		return 0.0
	# People at a fixed post can reach down, but cannot desert the post.
	if (patrol.size() == 1 and not _following_coin()) or social_target.is_finite():
		return 0.55
	return 2.25


func can_investigate_coin() -> bool:
	return is_visible_in_tree() and _witness_time <= 0.0 and _pursuit_left <= 0.0 and not _following_coin()


func _following_coin() -> bool:
	return _investigation_timer > 0.0 and _investigation_stimulus in LURE_SOUNDS


func listening_at_door() -> bool:
	return is_instance_valid(_listening_door) and _listening_door.collision_layer != 0 and _following_coin()


func _check_door_contact() -> void:
	# A closed leaf stops a lure investigation. If Kit opens it during
	# the pause, keep the original sound position and continue inside.
	for i in get_slide_collision_count():
		var body := get_slide_collision(i).get_collider() as StaticBody3D
		if body and body.has_meta("locked"):
			_listening_door = body
			_investigation_timer = minf(_investigation_timer, DOOR_LISTEN_SECONDS)
			face.react(Face.Mood.CURIOUS, _investigation_timer, body.global_position)
			event_logged.emit(patrol_name + " listening at the door")
			break


func investigate(at: Vector3, stimulus: String, via := Vector3.INF) -> void:
	if _pursuit_left > 0.0 or _following_coin():
		return
	_cancel_glance()
	if stimulus in LURE_SOUNDS and patrol.size() == 1 and not is_finite(_post_yaw):
		_post_yaw = rotation.y
	var already_following := _investigation_timer > 0.0 and _investigation_stimulus == stimulus
	if not _activities.is_empty():
		_stop_timer = 0.0
		_look_toward = Vector3.INF
	_answering = false
	_listening = 0.0
	_investigation_point = Vector3(at.x, position.y, at.z)
	_investigation_via = via
	_listening_door = null
	_investigation_stimulus = stimulus
	_investigation_timer = 5.0
	_investigation_travel_elapsed = 0.0
	if not already_following:
		event_logged.emit(patrol_name + " investigating " + stimulus)


func answer_call() -> bool:
	if distracted() or coin_target.is_finite() or social_target.is_finite() or _listening > 0:
		return false
	_answering = true
	_stop_timer = 0.0
	_waypoint = 0
	return true


func hear_report(source: Vector3) -> void:
	if distracted() or coin_target.is_finite() or social_target.is_finite():
		return
	_listening = 4.0
	_stop_timer = maxf(_stop_timer, _listening)
	_look_toward = source


func pause_for_inspection(target: Vector3, seconds: float) -> bool:
	if _pursuit_left > 0.0 or _investigation_timer > 0.0:
		return false
	_cancel_glance()
	_stop_timer = maxf(_stop_timer, seconds)
	look_at(Vector3(target.x, global_position.y, target.z))
	return true


func _move_toward(target: Vector3, speed: float, delta: float, pursuing := false, routing := false) -> void:
	var direction := target - global_position
	var horizontal := Vector2(direction.x, direction.z)
	if horizontal.length_squared() <= 0.01:
		_brake(delta)
		return

	var travel_direction := horizontal
	var map := _navigation_agent.get_navigation_map()
	var map_ready := use_baked_navigation and map.is_valid() and NavigationServer3D.map_get_iteration_id(map) > 0
	if map_ready:
		if not _navigation_target.is_finite() or _navigation_target.distance_to(target) > 0.2:
			_navigation_target = target
			_navigation_agent.target_position = target
		if not _navigation_agent.is_navigation_finished():
			var next_position := _navigation_agent.get_next_path_position()
			var path_direction := Vector2(next_position.x - global_position.x, next_position.z - global_position.z)
			if path_direction.length_squared() > 0.01:
				travel_direction = path_direction
	else:
		_navigation_target = Vector3.INF

	var heading := atan2(-travel_direction.x, -travel_direction.y)
	var turn_rate := TURN_RATE
	if pursuing:
		turn_rate = lerpf(TURN_RATE, SPRINT_TURN_RATE, smoothstep(SPEED, Player.RUN_SPEED, _move_speed))
	rotation.y = rotate_toward(rotation.y, heading, turn_rate * delta)
	var alignment := cos(angle_difference(rotation.y, heading))
	var wanted_speed := speed if alignment > 0.05 else 0.0
	var rate := ACCELERATION if wanted_speed > _move_speed else BRAKING
	if pursuing:
		rate = PURSUIT_ACCEL
		# Brake within a stride of the suspect rather than circling the target.
		var gap := maxf(0.0, horizontal.length() - STANDOFF)
		wanted_speed = minf(wanted_speed, sqrt(2.0 * rate * gap)) * maxf(0.0, alignment)
	elif routing:
		# A corner or a last sighting must be reached, unlike a live suspect.
		rate = PURSUIT_ACCEL
		wanted_speed = minf(speed, sqrt(2.0 * rate * horizontal.length())) * maxf(0.0, alignment)
	_move_speed = move_toward(_move_speed, wanted_speed, rate * delta)
	_advance_body(delta)


func _brake(delta: float) -> void:
	_move_speed = move_toward(_move_speed, 0.0, BRAKING * delta)
	_advance_body(delta)


func _advance_body(delta: float) -> void:
	# Drive in the direction the model faces. This makes sharp turns resolve as
	# a turn in place followed by forward travel instead of lateral/backward drift.
	var facing := Vector2(-sin(rotation.y), -cos(rotation.y))
	velocity.x = facing.x * _move_speed
	velocity.z = facing.y * _move_speed
	# Floor snap follows the slight grade changes at Maplewood thresholds.
	# Driving into both overlapping floors can cancel horizontal travel.
	if is_on_floor():
		velocity.y = 0.0 if street_search else -1.5
	else:
		velocity.y -= 20.0 * delta
	move_and_slide()


func eye_position() -> Vector3:
	# Keep the ray on the capsule axis so a leaning face cannot peek through a wall.
	return global_position + Vector3.UP * _locomotion.eye_height()


func _has_sight(player: Player) -> bool:
	return _can_see_point(player.camera.global_position - Vector3.UP * 0.12)


func _can_see_point(point: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(eye_position(), point, 1)
	query.hit_from_inside = true
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


static func apply_outfit(body: MeshInstance3D, tint: Color) -> void:
	for surface in range(body.mesh.get_surface_count()):
		var source := body.mesh.surface_get_material(surface) as StandardMaterial3D
		# Margaret's ivory blouse and the whites of her eyes share a surface.
		if not source.resource_name.begins_with("Outfit") or source.resource_name == "OutfitHighlightBlouse":
			continue
		var dyed := source.duplicate() as StandardMaterial3D
		dyed.albedo_color = tint
		if source.resource_name.begins_with("OutfitShadow"):
			dyed.albedo_color = tint.darkened(0.38)
		elif source.resource_name.begins_with("OutfitHighlight"):
			dyed.albedo_color = tint.lightened(0.28)
		body.set_surface_override_material(surface, dyed)
