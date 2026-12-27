extends SceneTree

const Game := preload("res://scripts/game.gd")
const Clipping := Game.FieldUI.Clipping
const FILE := "user://den-test.json"
var failed := false


class TestPrefs extends Game.FieldUI.Prefs:
	func save_to(_path := "") -> Error:
		return OK


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error(message)
	else:
		print("PASS ", message)


func _key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.pressed = down
		event.keycode = code
		event.physical_keycode = code
		root.push_input(event)
		await process_frame


func _game() -> Game:
	var game := Game.new()
	game._ui.clipping_path = FILE
	game._ui.preferences = TestPrefs.new()
	root.add_child(game)
	game._board()
	return game


func _run() -> void:
	TranslationServer.set_locale("en")
	var bad := FileAccess.open(FILE, FileAccess.WRITE)
	bad.store_string('{"headline": 42}')
	bad.close()
	var game := _game()
	var ui := game._ui
	for i in 5:
		await process_frame
	_check(ui._on_wall() == Clipping.preview("en"), "Missing or damaged clipping shows the illustrated preview")
	var frame := ui._screen.find_child("FramedGazette", true, false) as Control
	var click := InputEventMouseButton.new()
	click.position = frame.get_global_rect().get_center()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click, true)
	await process_frame
	click.pressed = false
	root.push_input(click, true)
	await process_frame
	_check(game.screen == Game.Screen.CLIPPING, "Clicking the picture opens the reader")
	await _key(KEY_ESCAPE)
	_check(game.screen == Game.Screen.BOARD and root.gui_get_focus_owner().text == "Read clipping", "Escape restores the reader action")
	await _key(KEY_ENTER)
	_check(game.screen == Game.Screen.CLIPPING, "Keyboard opens the same clipping")
	await _key(KEY_ENTER)
	_check(game.screen == Game.Screen.BOARD, "Reader back button returns to the index")
	for origin in [Game.Screen.BOARD, Game.Screen.BRIEFING, Game.Screen.PAUSED]:
		if origin == Game.Screen.BRIEFING:
			game._brief(Game.Mission.Job.GALLERY)
		if origin == Game.Screen.PAUSED:
			game._start(0)
			game._pause()
		ui._options.grab_focus()
		await _key(KEY_ENTER)
		_check(game.screen == Game.Screen.ACCESSIBILITY and root.gui_get_focus_owner().name == "debug_display", "Options takes focus from %d" % origin)
		await _key(KEY_ESCAPE)
		_check(game.screen == origin and root.gui_get_focus_owner() == ui._options, "Options restores focus on %d" % origin)
	game.mission.primary_secured = true
	game._debrief()
	var article := Clipping.printed(ui._issue)
	_check(article == Clipping.load_saved(FILE) and article.keys().size() == 6, "Only the public newspaper is saved")
	game._board()
	game.free()
	await process_frame
	game = _game()
	_check(game._ui._on_wall() == article, "The same newspaper survives a fresh game instance")
	game.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
	await process_frame
	quit(1 if failed else 0)
