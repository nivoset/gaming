extends SceneTree

const Mission := preload("res://scripts/mission.gd")
const Guard := preload("res://scripts/guard.gd")
const Cue := Guard.Cue
const DT := 1.0 / 60.0
const START := Vector3(0, 50, 0)
const WATCH := START + Vector3(0, 0, -6)
var mission := Mission.new()
var checks := 0
var failures := 0
var broadcasts := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)


func _guest(label: String, offset: Vector3, heading := -PI/2) -> Guard:
	var person := mission._add_visitor(label, [WATCH + offset], Color.WHITE)
	person.rotation.y = heading
	return person


func _run() -> void:
	root.add_child(mission)
	mission.set_physics_process(false)
	var player := mission.player
	player.set_physics_process(false)
	player.position = START
	var source := mission._guards[0]
	var other := mission._guards[1]
	source.position = WATCH
	source.rotation.y = PI
	other.position = WATCH + Vector3(2, 0, 1)
	other.rotation.y = 0
	for guard in [source, other]:
		guard.patrol = PackedVector3Array([guard.position])
		guard.attention_drawn.connect(func(_who, _where): broadcasts += 1)
	var near := _guest("Reader", Vector3(-1.4, 0, 0))
	var edge := _guest("Usher", Vector3(-4.9, 0, 0))
	var far := _guest("Outside group", Vector3(-5.2, 0, 0))
	var above := _guest("Balcony", Vector3(-1, 3.2, 0))
	var rear := _guest("Back turned", Vector3(-1, 0, 1), PI/2)
	var behind_wall := _guest("Side room", Vector3(3, 0, 0), PI/2)
	var blocked := _guest("Obstructed view", Vector3(-2.1, 0, 2))
	mission._solid("Partition", WATCH + Vector3(1.5, 1.5, 0), Vector3(0.1, 3, 0.6), mission._wall)
	mission._solid("Pillar", WATCH + Vector3(-1.05, 1.5, 4), Vector3(0.35, 3, 0.35), mission._wall)
	await physics_frame
	for frame in 70:
		source.tick(DT, player, false)
	_check(broadcasts == 0 and not near._glance_point.is_finite(), "Mild curiosity stays private")
	source.tick(DT, player, false)
	_check(source.reaction.kind == Cue.SUSPICIOUS and broadcasts == 1, "First suspicion draws attention")
	var point := player.camera.global_position
	_check(near._glance_point == point and edge._glance_point == point, "Nearby visitors share a location")
	_check(near._glance_delay > 0 and near._glance_delay < edge._glance_delay, "Staggered response")
	for person in [far, above, rear, behind_wall, blocked]:
		_check(not person._glance_point.is_finite(), person.patrol_name + " excluded")
	_check(other._glance_point == point and other.suspicion == 0, "Second guard has no inherited suspicion")
	var old_heading := near.rotation.y
	player.position.x = 2
	for frame in 65:
		near.tick(DT, player, false, false)
		edge.tick(DT, player, false, false)
	_check(near.reaction.kind == Cue.CURIOUS and near.face.mood == Guard.Face.Mood.CURIOUS, "Curious pose and icon")
	_check(near.suspicion == 0 and near._glance_point == point, "Visitor never tracks a moving player")
	_check(-near.global_basis.z.dot((point-near.eye_position()).normalized()) > 0.9, "Turn towards the original location")
	_check(absf(near.face.turn.x) > 0.08, "Head turns with the body")
	_check(not far._glance_point.is_finite(), "No spread from a curious visitor")
	player.position = START
	for frame in 65:
		other.tick(DT, player, false, false)
	_check(other.suspicion == 0 and other.reaction.kind == Cue.CURIOUS, "Access rules still apply")
	for frame in 80:
		other.tick(DT, player, false)
		source.tick(DT, player, false)
	_check(other.suspicion > 20 and other.suspicion < source.suspicion, "Second guard builds independent suspicion")
	_check(broadcasts == 1, "No relay or repeated broadcast during continuous sight")
	var cover := mission._solid("Closing screen", WATCH + Vector3(-0.7, 1.5, 3), Vector3(0.45, 3, 0.1), mission._wall)
	await physics_frame
	near.tick(DT, player, false, false)
	_check(near.reaction.kind == Cue.NONE and not near._glance_point.is_finite(), "New cover ends a glance")
	cover.collision_layer = 0
	for frame in 140:
		near.tick(DT, player, false, false)
		edge.tick(DT, player, false, false)
	_check(is_equal_approx(near.rotation.y, old_heading) and edge.reaction.kind == Cue.NONE, "Return to routine")
	var fresh := _guest("New arrival", Vector3(-1, 0, -0.5))
	var witness := mission._add_guard("New witness", [WATCH])
	witness.confirm_witness(point)
	_check(fresh._glance_point == point, "A witnessed theft also draws attention")
	fresh.investigate(fresh.position, "coin sound")
	_check(not fresh._glance_point.is_finite(), "Investigation takes priority")
	# A moving bystander should brake, glance, then continue to the same waypoint.
	var start := Vector3(-3, 0, 9.5)
	var walker := mission._add_visitor("Walker", [start, start + Vector3.RIGHT * 7], Color.WHITE)
	walker.use_baked_navigation = false
	walker.rotation.y = -PI/2
	walker._waypoint = 1
	var attendant := mission._add_guard("Attendant", [Vector3(0, 0, 9.5)])
	player.position = Vector3(0, 0, 14)
	await physics_frame
	for frame in 30:
		walker.tick(DT, player, false)
	_check(walker.position.x > start.x, "The visitor is walking")
	attendant.confirm_witness(player.camera.global_position)
	for frame in 65:
		walker.tick(DT, player, false)
	_check(walker._move_speed == 0 and walker.reaction.kind == Cue.CURIOUS, "Walker brakes for a glance")
	var stopped := walker.position
	for frame in 175:
		walker.tick(DT, player, false)
	_check(walker.position.x > stopped.x + 0.6 and walker._waypoint == 1, "Walker resumes the same leg")
	print("Shared attention • %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
