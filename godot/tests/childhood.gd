extends SceneTree

const Game := preload("res://scripts/game.gd")
const Mission := Game.Mission
const FILE := "user://childhood-test.json"
const POSITIONS := [Vector3(2.6, 0.04, -8.75), Vector3(19.11, 0.025, -15.2), Vector3(-5.2, 3.21, 14.35)]
var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if ok:
		print("PASS ", message)
	else:
		failed = true
		push_error(message)


func _interact(m: Mission) -> void:
	m._interact_requested = true
	m._update_maplewood(1.0 / 60)


func _play(game: Game, route: int) -> void:
	game._brief(Mission.Job.MAPLEWOOD)
	game._start(route)
	var m := game.mission
	var finds := m.maplewood.keepsakes
	m.set_physics_process(false)
	m.player.set_physics_process(false)
	await physics_frame
	_check(m.player.standing_height < Mission.Player.STANDING_HEIGHT, "Kit starts at child height")
	_check(finds.items.size() == 3 and finds.items.all(func(item): return item.visible), "Three fresh objects")
	_check(finds.target(m.player) == null, "The market is out of reach")
	var order := [0, 1, 2] if route == 0 else [2, 0, 1]
	for index in order:
		var item := finds.items[index]
		m.player.position = POSITIONS[index]
		m.player.camera.look_at(item.global_position + Vector3.UP * 0.032)
		await physics_frame
		_check(finds.target(m.player) == item, "Clear line of sight to " + item.name)
		_interact(m)
		_check(not item.visible and finds.take(item).is_empty(), "Take once only: " + item.name)
		m.player.position = Mission.Maplewood.START
		await physics_frame
		if index != order.back():
			_interact(m)
			_check(not m.primary_secured and game.screen == Game.Screen.PLAYING, "No early finish")
	_check(m.primary_secured and finds.checklist().count("✓") == 3, "Every keepsake ticks off")
	_interact(m)
	_check(game.screen == Game.Screen.DEBRIEF, "Return to Arthur’s to hear the story")
	if game.screen != Game.Screen.DEBRIEF:
		return
	var next := game._ui._screen.find_children("*", "Button", true, false).back() as Button
	_check(next.text == "Next chapter", "Offer the college after Maplewood")
	next.pressed.emit()
	_check(game.screen == Game.Screen.BRIEFING and game.job == Mission.Job.COLLEGE and game.mission == null,
		"Leaving childhood clears the mission and opens Bellwether")


func _run() -> void:
	TranslationServer.set_locale("en")
	var game := Game.new()
	game._ui.clipping_path = FILE
	root.add_child(game)
	_check(root.gui_get_focus_owner().text == "Maplewood Crescent", "Start at the houses")
	for route in 2:
		await _play(game, route)
	game._brief(Mission.Job.COLLEGE)
	for job in [Mission.Job.GALLERY, Mission.Job.CONSERVATORY, Mission.Job.MUSEUM]:
		game._next_chapter()
		_check(game.job == job, "Next chapter is " + Mission.TITLES[job])
	game._next_chapter()
	_check(game.screen == Game.Screen.BRIEFING and game.job == Mission.Job.BANK and game.mission == null, "Finish with both bank jobs")
	game.free()
	if FileAccess.file_exists(FILE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
	await process_frame
	quit(1 if failed else 0)
