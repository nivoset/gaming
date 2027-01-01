extends SceneTree

const Game := preload("res://scripts/game.gd")
const Guard := preload("res://scripts/guard.gd")
const Kind := Guard.Cue
const Prefs := preload("res://scripts/indicators/preferences.gd")
const DT := 1.0 / 60.0
const ORIGIN := Vector3(0, 50, 0)

# Exercise the settings menu without overwriting the player's configuration.
class TestPreferences extends Prefs:
	func save_to(path := "user://indicators-test.cfg") -> Error:
		return super.save_to(path)

var game := Game.new()
var prefs := TestPreferences.new()
var failures := 0
var checks := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func _run() -> void:
	root.add_child(game)
	game._ui.preferences = prefs
	game._board()
	game._accessibility()
	var labels := game._ui._screen.find_child("labels", true, false) as OptionButton
	labels.item_selected.emit(1)
	game._close_settings()
	var loaded := Prefs.new()
	loaded.load_from("user://indicators-test.cfg")
	_check(game.screen == Game.Screen.BOARD and loaded.values.labels == 1, "Board settings persist")
	for job in Game.Mission.Job.values():
		game._brief(job)
		game._accessibility()
		game._close_settings()
		_check(game.screen == Game.Screen.BRIEFING and game.job == job, "Return to selected briefing")
		game._start(0)
		var mission := game.mission
		mission.set_physics_process(false)
		mission.player.set_physics_process(false)
		game._pause()
		game._accessibility()
		_check(paused, "Settings do not unpause the game")
		game._close_settings()
		_check(paused and game.screen == Game.Screen.PAUSED, "Return to pause menu")
		game._resume()
		var cam := mission.player.camera
		mission.player.position = ORIGIN
		mission.player.rotation = Vector3.ZERO
		cam.rotation = Vector3.ZERO
		var guard := mission._guards[0]
		if job == Game.Mission.Job.GALLERY:
			# This fixture sits 50 metres above the real gallery and its navmesh.
			mission._solid("Cue test floor", ORIGIN - Vector3.UP * 0.1, Vector3(30, 0.2, 30), mission._floor)
			guard.use_baked_navigation = false
		guard.position = ORIGIN + Vector3.FORWARD * 4
		guard.rotation.y = PI
		guard.patrol = PackedVector3Array([guard.position])
		guard.confirm_witness(cam.global_position)
		await process_frame
		await physics_frame
		await physics_frame
		var hud := game._ui.indicators
		_check(hud.markers.size() == 1 and hud.markers[0].kind == Kind.CONFIRMED, "Live HUD on map %d" % job)
		if job == Game.Mission.Job.GALLERY:
			_transitions(guard)
			await _visibility(guard, mission._guards[1])
		if job == Game.Mission.Job.MUSEUM:
			var porter = mission.museum.trolley
			porter.hold(2)
			porter.advance(DT)
			_check(porter in mission.indicator_actors() and porter.reaction.kind == Kind.CURIOUS, "Porter reacts to inspection")
			porter.advance(1.6)
			porter.advance(DT)
			_check(porter.reaction.kind == Kind.NONE, "Porter resumes work")
		game._board()
		await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://indicators-test.cfg"))
	print("Character indicators • %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _transitions(guard: Guard) -> void:
	var player := game.mission.player
	player.position = ORIGIN + Vector3.RIGHT * 5
	for i in 120:
		guard.tick(DT, player, false, false)
	_check(guard.reaction.kind == Kind.SEARCHING, "A pursuing guard searches the last sighting")
	for i in 60 * 6:
		if not guard.approaching_sighting():
			break
		guard.tick(DT, player, false, false)
	_check(guard.reaction.kind == Kind.SEARCHING and guard.search_remaining() > 0, "Search cue continues on arrival")
	for i in ceili(Guard.PURSUIT_MEMORY / DT) + 1:
		guard.tick(DT, player, false, false)
	_check(guard.reaction.kind == Kind.NONE, "Witness response clears")
	prefs.values.distance = 4
	# The previous pursuit moved the guard. Restore the isolated sight test pose.
	player.position = ORIGIN
	guard.position = ORIGIN + Vector3.FORWARD * 13
	guard.rotation.y = PI
	guard.tick(DT, player, false)
	_check(guard.suspicion == 0, "Double display distance cannot extend guard vision")
	guard.position.z = -4
	prefs.values.distance = 1
	var stages := {1: Kind.CURIOUS, 90: Kind.SUSPICIOUS, 240: Kind.ALARMED, 360: Kind.CONFIRMED}
	for i in range(1, 361):
		guard.tick(DT, player, false)
		if stages.has(i):
			_check(guard.reaction.kind == stages[i], "Detection stage at tick %d" % i)
	player.position = ORIGIN + Vector3.RIGHT * 5
	guard.tick(DT, player, false, false)
	_check(guard.reaction.kind == Kind.SEARCHING, "Lost sight ends direct confirmation")
	for i in 540:
		guard.tick(DT, player, false, false)
	_check(guard.reaction.kind == Kind.RELIEVED, "Relief when suspicion subsides")
	for i in 90:
		guard.tick(DT, player, false, false)
	_check(guard.reaction.opacity(1.0) == 0 and guard.reaction.opacity(2.0) > 0, "Relief duration")
	guard.investigate(guard.position, "coin sound")
	guard.tick(DT, player, false, false)
	_check(guard.reaction.kind == Kind.SEARCHING, "Investigating a distraction")
	player.position = ORIGIN
	var guest := game.mission._add_visitor("Visitor", [ORIGIN + Vector3.FORWARD * 2], Color.WHITE)
	guest.rotation.y = PI
	guest.tick(DT, player, false)
	_check(guest.reaction.kind == Kind.HAPPY, "A directed smile")
	for i in 124:
		guest.tick(DT, player, false)
	_check(guest.reaction.opacity(1.0) == 0, "A sustained smile expires without repeating")
	guest.remark = "Good evening."
	guest.position = ORIGIN + Vector3.FORWARD * 3.8
	guest.tick(DT, player, false)
	_check(guest.reaction.kind == Kind.FRIENDLY and game.mission._nearby_cue().contains(guest.remark), "Available remark")
	guest.rotation.y = 0
	guest.tick(DT, player, false)
	_check(guest.reaction.kind == Kind.NONE, "Greeting ends when facing away")


func _visibility(a: Guard, b: Guard) -> void:
	var hud := game._ui.indicators
	var cam := game.mission.player.camera
	for kind in range(1, Guard.Reaction.METRES.size()):
		var reach: float = Guard.Reaction.METRES[kind]
		a.reaction.set_kind(kind, 0)
		for step in 4:
			var offset: float = [0.1, -0.1, 0.1, 0.7][step]
			a.position = ORIGIN + Vector3.FORWARD * (reach + offset)
			hud.refresh(cam, [a])
			_check(hud.markers.size() == int(step in [1, 2]), "Distance cutoff %d" % kind)
	prefs.values.distance = 4
	hud.refresh(cam, [a])
	_check(hud.markers.size() == 1, "Double display distance extends cue")
	prefs.values.distance = 1
	var panel := hud.panels[0].get_rect()
	var top := panel.get_center()
	var box := hud._place(top, Vector2(44,44), [panel])
	_check(box.has_area() and not box.intersects(panel), "Warning moves clear of mission panel")
	var witness := Rect2(515, 275, 145, 46)
	var crowd := hud._place(Vector2(490, 350), Vector2(149, 42), [witness])
	_check(crowd.has_area() and crowd.end.y < witness.position.y, "Overlapping label clears the witness face")
	a.position = ORIGIN + Vector3(-0.4, 0, -9)
	b.position = ORIGIN + Vector3(0.4, 0, -9)
	for kind in [Kind.SEARCHING, Kind.ALARMED, Kind.CONFIRMED]:
		for actor in [a, b]:
			actor.reaction.set_kind(kind, 0, ORIGIN)
		hud.refresh(cam, [a, b])
		if kind == Kind.CONFIRMED:
			_check(hud.markers.size() == 2, "Separate direct witnesses")
		else:
			_check(hud.markers.size() == 1 and hud.markers[0].text.contains("×2"), "Same incident groups")
		if kind == Kind.SEARCHING:
			b.reaction.set_kind(kind, 0, ORIGIN + Vector3.RIGHT * 6)
			hud.refresh(cam, [a, b])
			_check(hud.markers.size() == 2, "Distinct search targets stay separate")
	prefs.values.names = 1
	prefs.values.size = 4
	hud.refresh(cam, [a, b])
	_check(hud.markers.size() == 2 and not hud.markers[0].box.intersects(hud.markers[1].box), "Large labels fit")
	b.reaction.set_kind(Kind.ALARMED, 0)
	prefs.values.limit = 0
	hud.refresh(cam, [b, a])
	_check(hud.markers.size() == 1 and hud.markers[0].text.contains(a.patrol_name), "Witness wins cap")
	prefs.values = Prefs.DEFAULTS.duplicate()
	a.reaction.set_kind(Kind.ALARMED, 0)
	prefs.values.group = 0
	hud.refresh(cam, [a, b])
	_check(hud.markers.size() == 2, "Grouping off")
	prefs.values.group = 1
	a.position.z = -5
	b.position.z = -5
	hud.refresh(cam, [a, b])
	_check(hud.markers.size() == 2, "Nearby people stay individual")
	b.reaction.set_kind(Kind.RELIEVED, 0)
	prefs.values.mode = Prefs.Mode.ALERTS
	hud.refresh(cam, [a, b])
	_check(hud.markers.size() == 1 and hud.markers[0].actor == a, "Alerts only")
	prefs.values.mode = Prefs.Mode.OFF
	hud.refresh(cam, [a, b])
	_check(hud.markers.is_empty(), "Off hides all")
	prefs.values.mode = Prefs.Mode.ALL
	cam.rotation.y = PI
	hud.refresh(cam, [a, b])
	_check(hud.markers.is_empty(), "Offscreen")
	cam.rotation.y = 0
	var wall := game.mission._solid("Occluder", ORIGIN + Vector3(0, 1.6, -3), Vector3(4, 3, 0.1), game.mission._wall)
	await physics_frame
	hud.refresh(cam, [a, b])
	_check(hud.markers.is_empty(), "Opaque wall")
	wall.collision_layer = 8
	await physics_frame
	hud.refresh(cam, [a, b])
	_check(hud.markers.size() == 2, "Transparent glass")
