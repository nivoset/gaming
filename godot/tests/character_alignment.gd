extends SceneTree

const Mission := preload("res://scripts/mission.gd")
const Guard := preload("res://scripts/guard.gd")
const Player := preload("res://scripts/player.gd")
const UNIFORMED := [
	"Gallery patrol", "Night guard", "Foyer security", "Collection guard",
	"Officer Collins", "Campus security", "Service lane security",
]
# Measured from the four street GLBs independently of the runtime pose sampler.
const IDLE := [1.611, 1.595, 1.575, 1.552]
const WALK_00 := [1.529, 1.537, 1.524, 1.492]
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)


func _run() -> void:
	await _check_cover()
	for job in Mission.Job.values():
		for route in 2:
			await _check_cast(job, route)
	print("Cast and sightline failures: ", failures)
	quit(1 if failures else 0)


func _check_cover() -> void:
	var player := Player.new()
	root.add_child(player)
	player.set_physics_process(false)
	player.position.z = -3.0
	var screen := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.0, 1.65, 0.1)
	shape.shape = box
	screen.add_child(shape)
	root.add_child(screen)
	for model in Guard.Model.values():
		var actor := Guard.new()
		actor.character_model = model
		root.add_child(actor)
		screen.position = Vector3(0, 0.825, -0.45)
		await physics_frame
		var label: String = Guard.Model.keys()[model]
		var idle := actor.eye_position().y
		_check(absf(idle - IDLE[model]) < 0.006, label + " idle eye offset")
		var old_ray := PhysicsRayQueryParameters3D.create(
			actor.global_position + Vector3.UP * 1.70, player.camera.global_position - Vector3.UP * 0.12, 1)
		_check(actor.get_world_3d().direct_space_state.intersect_ray(old_ray).is_empty(), "Old sightline must clear the test screen")
		_check(not actor._has_sight(player), label + " saw over a 1.65 m screen")
		screen.position.y -= 0.25
		await physics_frame
		_check(actor._has_sight(player), label + " failed to see over low cover")
		player._set_height(Player.CROUCH_HEIGHT)
		screen.position.z = -1.5
		await physics_frame
		_check(not actor._has_sight(player), label + " saw a crouching player through cover")
		player._set_height(Player.STANDING_HEIGHT)
		actor._locomotion.step(0.4, Guard.STRIDES[model])
		var walk := actor.eye_position().y
		_check(absf(walk - WALK_00[model]) < 0.006, label + " walk eye offset")
		print(label, " idle=", idle, " walk_00=", walk)
		actor.free()
	screen.free()
	player.free()


func _check_cast(job: Mission.Job, route: int) -> void:
	var mission := Mission.new()
	mission.job = job
	mission.route = route
	root.add_child(mission)
	mission.set_physics_process(false)
	await process_frame
	await physics_frame
	var actors := mission._guards + mission._visitors
	for person: Guard in actors:
		var uniform := person.character_model == Guard.Model.COLLINS
		_check(uniform == (person.patrol_name in UNIFORMED), "Unexpected uniform on " + person.patrol_name)
		var eye := person.eye_position().y - person.global_position.y
		_check(eye > 1.53 and eye < 1.63, "Eye offset at spawn for " + person.patrol_name)
		if job == Mission.Job.MUSEUM:
			var pin := person.get_node_or_null("NPCModel/Body/StaffPin") as Node3D
			_check((pin != null) == mission.museum.watches.has(person), "Staff pin on " + person.patrol_name)
			if pin:
				var start := pin.position
				for i in 32:
					person._locomotion.step(0.4, Guard.STRIDES[person.character_model] / 32.0)
					pin._process(0.0)
					_check(pin.transform.is_finite() and pin.position.y > 1.10 and pin.position.y < person.eye_position().y - person.global_position.y, "Staff pin out of place")
				_check(not pin.position.is_equal_approx(start), "Pin did not move with " + person.patrol_name)
		if person.character_model == Guard.Model.MARGARET:
			var body := person.get_node("NPCModel/Body") as MeshInstance3D
			_check(body.get_surface_override_material(1) == null, "Dyed eye whites on " + person.patrol_name)
	if job == Mission.Job.MUSEUM and route == 0:
		var porter: MeshInstance3D = mission.museum.trolley._porter.get_child(0).get_node("Body")
		var shirt := porter.get_surface_override_material(10) as StandardMaterial3D
		_check(shirt != null and shirt.albedo_color.is_equal_approx(Color("#507674")), "Missing porter outfit")
		_check(mission.museum.trolley._motion._stride == Guard.STRIDES[Guard.Model.HAROLD], "Porter stride")
	print(Mission.TITLES[job], " / ", Mission.ROUTES[job][route], " actors=", actors.size())
	mission.queue_free()
	await process_frame
