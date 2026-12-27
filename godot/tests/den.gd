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


func _navigation(game: Game) -> void:
	var ui := game._ui
	await _key(KEY_RIGHT)
	_check(root.gui_get_focus_owner().name == "Job0", "Right from the clipping reaches the ledger")
	await _key(KEY_DOWN)
	await _key(KEY_LEFT)
	await _key(KEY_RIGHT)
	_check(root.gui_get_focus_owner().name == "Job1", "A trip to the clipping keeps the focused job")
	await _key(KEY_ENTER)
	_check(game.screen == Game.Screen.BRIEFING and game.job == Game.Mission.Job.COLLEGE, "Open a job from its illustrated row")
	await _key(KEY_ESCAPE)
	_check(root.gui_get_focus_owner().name == "Job1", "Back returns to the chosen job")
	ui._controls.grab_focus()
	await _key(KEY_ENTER)
	_check(game.screen == Game.Screen.CONTROLS and not paused, "Controls opens from the board")
	await _key(KEY_ESCAPE)
	_check(game.screen == Game.Screen.BOARD and root.gui_get_focus_owner() == ui._controls, "Controls restores board focus")
	await _key(KEY_RIGHT)
	await _key(KEY_RIGHT)
	await _key(KEY_ENTER)
	_check(game.screen == Game.Screen.CONFIRM and root.gui_get_focus_owner().text == "Cancel", "Quit defaults to Cancel")
	await _key(KEY_ENTER)
	_check(game.screen == Game.Screen.BOARD and root.gui_get_focus_owner().text == "Quit", "Cancel restores Quit focus")
	for job in Game.Mission.Job.values():
		game._brief(job)
		for i in 5:
			await process_frame
		for index in 2:
			var route := ui._screen.find_child("Route%d" % index, true, false) as Button
			var note := route.find_child("RouteNote", true, false) as Label
			_check(route.get_global_rect().encloses(note.get_global_rect()) and note.text == Game.Mission.ROUTE_NOTES[job][index],
				"Route %d/%d includes its note in the hit area" % [job, index])
	game._board()


func _bank_preview(game: Game) -> void:
	var ui := game._ui
	game._brief(Game.Mission.Job.MUSEUM)
	game._board()
	var previous_job := game.job
	var edition := ui._on_wall()
	# Allow the newly rebuilt board to lay out before directional navigation.
	for i in 5:
		await process_frame
	_check(root.gui_get_focus_owner().text == "Linden City Museum", "Museum is the last playable row")
	await _key(KEY_DOWN)
	var bank := root.gui_get_focus_owner() as Button
	_check(bank.text == "Union Mercantile Bank", "Row six follows the museum")
	_check(ui._screen.get_global_rect().encloses(ui._quit.get_global_rect()), "Board footer fits below the bank")
	await _key(KEY_ENTER)
	_check(game.screen == Game.Screen.BANK_PREVIEW and game.mission == null, "The bank opens a preview without starting a mission")
	_check(ui._screen.find_children("*", "Button", true, false).size() == 1 and root.gui_get_focus_owner().text == "Mission board", "Only the return action is available")
	await _key(KEY_ESCAPE)
	_check(game.screen == Game.Screen.BOARD and root.gui_get_focus_owner().text == "Union Mercantile Bank", "Escape restores the bank row")
	await _key(KEY_LEFT)
	await _key(KEY_ENTER)
	_check(game.screen == Game.Screen.CLIPPING, "Read the Gazette from bank focus")
	await _key(KEY_ESCAPE)
	await _key(KEY_RIGHT)
	_check(root.gui_get_focus_owner().text == "Union Mercantile Bank", "Right returns from the clipping to the preview row")
	var click := InputEventMouseButton.new()
	click.position = root.gui_get_focus_owner().get_global_rect().get_center()
	click.button_index = MOUSE_BUTTON_LEFT
	for down in [true, false]:
		click.pressed = down
		root.push_input(click, true)
		await process_frame
	_check(game.screen == Game.Screen.BANK_PREVIEW, "Clicking the bank opens the same preview")
	await _key(KEY_ENTER)
	_check(game.screen == Game.Screen.BOARD and game.job == previous_job and ui._on_wall() == edition,
		"Returning from the preview preserves the job and framed edition")


func _pause_actions(game: Game) -> void:
	var ui := game._ui
	var previous := game.mission
	var elapsed := previous.elapsed
	ui._controls.grab_focus()
	await _key(KEY_ENTER)
	_check(paused and game.screen == Game.Screen.CONTROLS, "Controls keeps the mission paused")
	await _key(KEY_ENTER)
	_check(paused and game.screen == Game.Screen.PAUSED and root.gui_get_focus_owner() == ui._controls, "Back restores pause focus")
	await _key(KEY_DOWN)
	await _key(KEY_DOWN)
	for action in ["Restart mission", "Leave mission"]:
		_check(root.gui_get_focus_owner().text == action, "Can navigate to " + action)
		await _key(KEY_ENTER)
		_check(paused and game.screen == Game.Screen.CONFIRM and root.gui_get_focus_owner().text == "Cancel", "Confirmation defaults to Cancel")
		await _key(KEY_ESCAPE)
		_check(paused and game.screen == Game.Screen.PAUSED and root.gui_get_focus_owner().text == action, "Escape cancels " + action)
		if action == "Restart mission":
			await _key(KEY_DOWN)
	_check(previous == game.mission and elapsed == previous.elapsed, "Cancelled actions preserve the attempt and clock")


func _confirm_actions(game: Game) -> void:
	var original_id := game.mission.get_instance_id()
	await _key(KEY_UP)
	await _key(KEY_ENTER)
	await _key(KEY_RIGHT)
	await _key(KEY_ENTER)
	_check(game.screen == Game.Screen.PLAYING and not paused and game.mission.get_instance_id() != original_id
		and game.mission.job == Game.Mission.Job.GALLERY and game.mission.route == 0, "Confirmed restart begins the same route")
	await _key(KEY_ESCAPE)
	for i in 4:
		await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	await _key(KEY_RIGHT)
	await _key(KEY_ENTER)
	_check(game.screen == Game.Screen.BOARD and game.mission == null and not paused, "Confirmed leave clears the mission")
	_check(game._ui._kept.is_empty(), "Leaving does not print an edition")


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
	await _key(KEY_LEFT)
	await _key(KEY_ENTER)
	_check(game.screen == Game.Screen.DIARY, "Open Kit’s ledger from the board")
	for page in 6:
		for i in 4:
			await process_frame
		var next := root.gui_get_focus_owner() as Button
		_check(next.get_global_rect().end.y <= root.get_visible_rect().end.y, "Ledger page %d fits" % (page + 1))
		if page == 4:
			_check(next.text == "Read ending", "The last page warns of the ending")
		if page < 5:
			await _key(KEY_ENTER)
	await _key(KEY_ESCAPE)
	_check(root.gui_get_focus_owner() == ui._diary, "Closing the story restores the diary button")
	await _key(KEY_RIGHT)
	await _navigation(game)
	await _bank_preview(game)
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
	await _pause_actions(game)
	await _confirm_actions(game)
	game._start(0)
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
