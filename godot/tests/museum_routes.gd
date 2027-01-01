extends SceneTree

const Game := preload("res://main.tscn")
const Mission := preload("res://scripts/mission.gd")
const Museum := Mission.Museum
var game: Node
var mission: Mission
var venue: Museum
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	game = Game.instantiate()
	root.add_child(game)
	await _walk_cup()
	await _walk_opening()
	await _start(Museum.CUP)
	await _walk_in()
	await _check_cover()
	await _check_stairs()
	await _cup("register","garden_exit",true)
	await _start(Museum.CUP)
	await _cup("demo","school_exit",false)
	await _start(Museum.CUP)
	await _cup("photo","garden_exit",false)
	await _opening(["label","print","label"],"main_exit")
	await _opening(["photo","projection","lecture"],"school_exit")
	await _opening(["library","register","curator","mic"],"garden_exit")
	print("Linden City Museum • %s failure(s)" % failures)
	quit(1 if failures else 0)


func _start(route: int) -> void:
	game._board()
	await process_frame
	game._brief(Mission.Job.MUSEUM)
	game._start(route)
	mission = game.mission
	venue = mission.museum
	await physics_frame
	await physics_frame
	_check(mission.player.position.distance_to(Museum.START)<0.08,"South fountain start")


func _check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1


func _walk_in() -> void:
	await _walk(Vector3(23,0,38))
	await _walk(Vector3(28,0,37))
	await _walk(Vector3(28,0,30))
	_check(venue.room_at(mission.player.position).contains("Sculpture"),"Enter court from main doors")


func _check_cover() -> void:
	var guard = venue.watches[0]
	var player := mission.player
	guard.position = Vector3(24,0,18)
	player.position = Vector3(26,0,18)
	_check(not guard._has_sight(player),"Gallery wall occludes")
	_check(player.test_move(player.global_transform,Vector3.LEFT*2),"Gallery wall stops player")
	_check(guard.test_move(guard.global_transform,Vector3.RIGHT*2),"Gallery wall stops attendant")
	player.position = Vector3(45,0,16)
	guard.position = Vector3(43,0,16)
	_check(guard._has_sight(player),"Glazing permits sight")
	_check(player.test_move(player.global_transform,Vector3.LEFT*2),"Glazing stops movement")
	guard.position = guard.patrol[0]
	player.position = Vector3(31,-4.2,11)
	var door: StaticBody3D = venue.doors["B Photography b-photo"]
	venue.operate(door)
	_check(player.test_move(player.global_transform,Vector3.BACK*3),"Closed door blocks")
	_aim(door.position)
	await _press()
	_check(door.collision_layer==0,"Open photography door")


func _check_stairs() -> void:
	var player := mission.player
	player.position = Vector3(42.18,0.04,8)
	player.velocity = Vector3.ZERO
	await _walk(Vector3(42.18,-2.1,1))
	await _walk(Vector3(38.82,-2.1,1))
	await _walk(Vector3(38.82,-4.2,8))
	await _walk(Vector3(38.82,-2.1,1))
	await _walk(Vector3(42.18,-2.1,1))
	await _walk(Vector3(42.18,0,8))
	await _walk(Vector3(38.82,0,8))
	await _walk(Vector3(38.82,2.7,1))
	await _walk(Vector3(42.18,2.7,1))
	await _walk(Vector3(42.18,5.4,8))
	await _visit("down")
	_check(absf(player.position.y)<0.1,"Visitor lift down")
	await _visit("lift")
	_check(absf(player.position.y-5.4)<0.1,"Visitor lift up")


func _walk(to: Vector3) -> void:
	var player := mission.player
	var start := player.position
	Input.action_press("move_forward")
	Input.action_press("run")
	for i in range(1000):
		var delta := to-player.position
		if Vector2(delta.x,delta.z).length()<0.21 and absf(delta.y)<0.2:
			break
		player.rotation.y = atan2(-delta.x,-delta.z)
		await physics_frame
	Input.action_release("run")
	Input.action_release("move_forward")
	player.velocity = Vector3.ZERO
	if player.position.distance_to(to)>=0.35:
		var hits := []
		for i in player.get_slide_collision_count():
			hits.append(player.get_slide_collision(i).get_collider().name)
		_check(false,"Walk %s to %s reached %s against %s" % [start,to,player.position,hits])


func _aim(at: Vector3) -> void:
	var offset := at-mission.player.camera.global_position
	mission.player.rotation.y = atan2(-offset.x,-offset.z)
	mission.player.camera.rotation.x = atan2(offset.y,Vector2(offset.x,offset.z).length())


func _press() -> void:
	mission._interact_requested = true
	await physics_frame
	await physics_frame


# Isolate the interaction chain from walking speed. Every stop still uses the
# real camera ray, interaction input, evidence state and extraction signal.
func _visit(id: String) -> void:
	mission.player.position = Museum.DESKS[id][0]+Vector3(0,0.04,2.0)
	mission.player.velocity = Vector3.ZERO
	_aim(venue.stations[id])
	await physics_frame
	_check(venue.at_station(mission.player)==id,"Target "+id)
	await _press()


func _cup(evidence: String, exit_id: String, interrupted: bool) -> void:
	var cart = venue.trolley
	await _visit(exit_id)
	_check(game.screen==game.Screen.PLAYING,"No early exit")
	await _visit(evidence)
	_check(venue.route_flags.get("evidence")==evidence,"Collect "+evidence)
	if not cart.stopped():
		for i in 850:
			await physics_frame
			if cart.stopped():
				break
	var player := mission.player
	player.position = cart.position+Vector3(0,0.04,2)
	var side := 1 if cart.original==1 else -1
	_aim(cart.position+Vector3(side*0.4,1.25,0))
	await _press()
	_aim(cart.position+Vector3(-side*0.4,1.25,0))
	await _press()
	await _press()
	_check(not mission.primary_secured and mission.prompt.contains("teaching copy"),"Reject copy")
	_aim(cart.position+Vector3(side*0.4,1.25,0))
	await _press()
	if interrupted:
		var witness = venue.watches[0]
		witness.position = player.position+Vector3.RIGHT
		await _press()
		_check(not mission.primary_secured and not cart.stopped() and not mission.notice.is_empty(),"Witness interrupts")
		witness.position = witness.patrol[0]
		# Stay out of sight while the attendant checks the interrupted lift.
		player.position = Museum.START
		player.velocity = Vector3.ZERO
		for i in 60 * 30:
			await physics_frame
			if cart.stopped() and not mission.exit_blocked():
				break
		_check(not mission.exit_blocked() and cart.stopped(), "Lose the attendant before the next handoff")
		player.position = cart.position+Vector3(0,0.04,2)
		_aim(cart.position+Vector3(side*0.4,1.25,0))
		await _press()
	for i in 560:
		if not venue.watched(player):
			break
		await physics_frame
	await _press()
	_check(mission.primary_secured and player.carrying_bulky,"Case original • "+evidence+" "+mission.prompt)
	_check(not cart._cups[cart.original].visible and cart._cups[1-cart.original].visible,"One original")
	if evidence=="photo" and not interrupted:
		var clerk = venue.watches[0]
		var original_position: Vector3 = clerk.position
		clerk.position = Museum.DESKS.ticket[0] + Vector3(1, 0, 2)
		await _visit("ticket")
		_check(not venue._case_stashed and player.carrying_bulky and "handoff" in mission.notice, "Witness stops the handoff")
		clerk.position = original_position
		await _visit("ticket")
		_check(venue._case_stashed and not player.carrying_bulky and is_instance_valid(venue._held),"Stash one visible fitted case and free both hands")
		_check(venue.inventory_text().contains("at information desk") and venue.objective_text().contains("Retrieve"),"Inventory and objective record the stashed case")
		_check(venue._held.get_parent() == venue and is_equal_approx(venue._held.position.y, 1.03), "Case rests on the desk")
		_check(venue.prompt_for("ticket",player).contains("Retrieve"),"Desk prompt offers case retrieval")
		_check(venue.prompt_for(exit_id,player).contains("Retrieve"),"Exit prompt requires case retrieval")
		await _visit(exit_id)
		_check(game.screen==game.Screen.PLAYING,"Cannot leave while case is stashed")
		await _visit("ticket")
		_check(not venue._case_stashed and player.carrying_bulky,"Retrieve case before departure")
		# These visits skip travel time. The attendant is still searching
		# for Kit after the interrupted handoff, even with the case recovered.
		await _visit(exit_id)
		_check(game.screen == game.Screen.PLAYING and mission.prompt == Mission.EXIT_BLOCKED, "Cannot take the case out during a search")
		# Let the attendant get to the last sighting before timing the search.
		for i in 60 * 10:
			if not mission._guards.any(func(g): return g.approaching_sighting() or (g.pursuing() and g.observing)):
				break
			await physics_frame
		for i in ceili(Mission.Guard.PURSUIT_MEMORY * 60) + 2:
			if not mission.exit_blocked():
				break
			await physics_frame
		_check(not mission.exit_blocked() and not mission.notice.is_empty(), "The search ends but the witness stays on record")
	await _visit(exit_id)
	_check(game.screen==game.Screen.DEBRIEF and not mission.attempt_lost(),"Exit with original via "+exit_id)
	print(evidence," • ",venue.method," • ",exit_id)


func _opening(sequence: Array, exit_id: String) -> void:
	await _start(Museum.OPENING)
	await _visit("lecture")
	_check(venue.method.is_empty(),"No early projection")
	for id in sequence:
		await _visit(id)
		if id=="print":
			_check(venue.inventory_text()=="LC 38 • Caption strip","Printed strip remains in inventory until mounted")
			_check(not venue.prompt_for("print",mission.player).contains("Set Ada Vale"),"Printed order no longer advertises printing")
		if id=="label" and venue.route_flags.has("printed"):
			# Alice may acknowledge the caption in the same tick.
			_check(venue.method == "Gallery caption" and not venue.inventory_text().contains("Caption strip"),"Mounted strip leaves inventory")
			_check(not venue.prompt_for("label",mission.player).contains("Mount the corrected strip"),"Mounted caption is not offered again")
		if id=="photo" or id=="demo":
			_check(venue.inventory_text()=="Frame 12","Frame remains in inventory until loaded")
		if id=="projection":
			_check(venue.inventory_text()=="Slide loaded","Loaded slide remains until cued")
		if id=="library":
			_check(venue.prompt_for("library",mission.player).contains("Proof examined"),"Examined proof prompt reflects completed task")
		if id=="register" and sequence.has("library"):
			_check(venue.prompt_for("register",mission.player).contains("Release collected"),"Collected release prompt reflects completed task")
		if id=="curator":
			_check(venue.prompt_for("curator",mission.player).contains("Approval granted"),"Approved correction prompt reflects completed task")
	for i in 900:
		if mission.primary_secured:
			break
		await physics_frame
	_check(mission.primary_secured and not venue._reader_name.is_empty(),"Visitor acknowledged "+str(sequence))
	_check(venue.inventory_text()=="Ada Vale credited","Completed opening does not show a waiting state")
	await _visit(exit_id)
	_check(game.screen==game.Screen.DEBRIEF,"Leave opening via "+exit_id)
	print(venue.method," • ",venue._reader_name," • ",exit_id)


func _path(points: Array) -> void:
	for point in points:
		await _walk(Vector3(point[0],0,point[1]))


func _use_here(id: String) -> void:
	_aim(venue.stations[id])
	_check(venue.at_station(mission.player)==id,"Reach "+id+" on foot")
	await _press()


func _walk_cup() -> void:
	await _start(Museum.CUP)
	await _walk_in()
	await _path([[28,18],[33,18],[33,11],[30,11],[30,7]])
	await _use_here("register")
	await _path([[30,11],[34.5,11],[34.5,16],[36,19],[36,24]])
	var cart = venue.trolley
	for frame in 1000:
		if cart.stopped() and cart.place()=="Sculpture court" and not venue.watched(mission.player):
			break
		await physics_frame
	_check(cart.place()=="Sculpture court","Catch trolley in court")
	var side := 1 if cart.original==1 else -1
	_aim(cart.position+Vector3(-side*0.4,1.25,0))
	await _press()
	_aim(cart.position+Vector3(side*0.4,1.25,0))
	await _press()
	await _press()
	_check(mission.player.carrying_bulky,"Collected original on foot • "+mission.prompt)
	await _path([[39,22.5],[49,22.5],[49,45.6]])
	await _use_here("garden_exit")
	_check(game.screen==game.Screen.DEBRIEF,"Continuous court run")
	print("Fountain → register → court → garden on foot")


func _walk_opening() -> void:
	await _start(Museum.OPENING)
	await _path([[23,37],[20,35],[20,30],[21,29],[21,25],[15,18]])
	await _use_here("label")
	await _path([[18,16],[18,11],[48,11],[74.5,11],[74.5,7]])
	await _use_here("print")
	await _path([[74.5,11],[48,11],[18,11],[18,16],[15,18]])
	await _use_here("label")
	await _path([[21,25],[21,29],[20,30],[20,35],[23,37],[23,48],[25,48]])
	await _use_here("main_exit")
	_check(game.screen==game.Screen.DEBRIEF,"Continuous print run")
	print("Fountain → caption → workshop → loan gallery → front doors on foot")
