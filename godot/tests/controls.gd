extends SceneTree

const Game := preload("res://scripts/game.gd")
const FILE := "user://controls-test.cfg"
var game: Game
var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if ok:
		print("PASS ", message)
	else:
		failed = true
		push_error(message)


func _start() -> void:
	game = Game.new()
	game._ui.bindings.path = FILE
	root.add_child(game)
	await process_frame
	await process_frame


func _send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await process_frame
	await process_frame


func _key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = down
		await _send(event)


func _button(code: JoyButton, down: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 1
	event.button_index = code
	event.pressed = down
	await _send(event)


func _tap(code: JoyButton) -> void:
	await _button(code, true)
	await _button(code, false)


func _axis(axis: JoyAxis, amount: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = 1
	event.axis = axis
	event.axis_value = amount
	await _send(event)


func _select(cell: String) -> void:
	game._ui.control_sheet.find_child(cell, true, false).grab_focus()
	await _key(KEY_ENTER)


func _run() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
	await _start()
	game._ui._controls.grab_focus()
	await _tap(JOY_BUTTON_A)
	_check(game.screen == Game.Screen.CONTROLS, "Controller opens Controls from the board")
	if game.screen != Game.Screen.CONTROLS:
		quit(1)
		return
	var sheet := game._ui.control_sheet
	var keys := game._ui.bindings
	_check(game._ui._screen.get_global_rect().encloses(sheet.get_global_rect()), "All bindings fit on the sheet")
	await _tap(JOY_BUTTON_DPAD_UP)
	_check(root.gui_get_focus_owner().name == "pause_mission_pad", "D-pad reaches controller bindings")
	await _tap(JOY_BUTTON_A)
	await _tap(JOY_BUTTON_START)
	_check(game.screen == Game.Screen.CONTROLS and keys.label("pause_mission", -1) == "Start", "Start cancels capture")
	await _select("interact_0")
	await _key(KEY_ESCAPE)
	_check(game.screen == Game.Screen.CONTROLS and keys.hint("interact") == "E", "Escape cancels capture without closing Controls")
	await _select("interact_0")
	await _key(KEY_F)
	_check(keys.prompt("F + E   Call") == "E + F   Call" and keys.prompt("Use E stair.") == "Use E stair.", "A key conflict swaps commands and updates hints")
	await _select("move_forward_1")
	await _key(KEY_DOWN)
	_check(keys.label("move_forward", 1) == "Down" and keys.label("move_back", 1) == "Up", "Direction keys bind without moving focus")
	await _select("inventory_0")
	await _key(KEY_I)
	await _select("place_item_0")
	for down in [true, false]:
		var mouse := InputEventMouseButton.new()
		mouse.button_index = MOUSE_BUTTON_MIDDLE
		mouse.pressed = down
		await _send(mouse)
	_check(keys.label("place_item", 0) == "Middle-click", "A mouse press binds without clicking through")
	sheet.find_child("interact_pad", true, false).grab_focus()
	await _tap(JOY_BUTTON_A)
	await _tap(JOY_BUTTON_X)
	_check(keys.hint("interact") == "X" and keys.hint("place_item") == "A", "Swap pad buttons independently")
	await _tap(JOY_BUTTON_B)
	_check(game.screen == Game.Screen.BOARD and root.gui_get_focus_owner() == game._ui._controls, "Controller back restores focus")
	game.free()
	await _start()
	keys = game._ui.bindings
	_check(keys.hint("interact") == "F" and keys.label("interact", -1) == "X" and keys.hint("inventory") == "I"
		and keys.hint("place_item") == "Middle-click", "A fresh game loads keyboard, mouse and controller bindings")
	game._brief(Game.Mission.Job.GALLERY)
	await _tap(JOY_BUTTON_A)
	_check(game.screen == Game.Screen.PLAYING, "Controller selects a route")
	var m := game.mission
	var p := m.player
	var notes := InputEventKey.new()
	notes.physical_keycode = KEY_I
	notes.pressed = true
	await _send(notes)
	_check(game._ui._notes.visible, "The saved inventory key opens field notes during play")
	notes.pressed = false
	await _send(notes)
	_check(not game._ui._notes.visible, "Releasing the remapped key closes field notes")
	var start := p.position
	var yaw := p.rotation.y
	await _axis(JOY_AXIS_RIGHT_X, 0.1)
	_check(is_equal_approx(p.rotation.y, yaw), "Stick drift stays inside the dead zone")
	await _axis(JOY_AXIS_RIGHT_X, 0.75)
	await _axis(JOY_AXIS_RIGHT_Y, -0.6)
	_check(p.rotation.y < yaw and p.camera.rotation.x > 0, "Right stick looks horizontally and vertically")
	await _axis(JOY_AXIS_RIGHT_X, 0)
	await _axis(JOY_AXIS_RIGHT_Y, 0)
	await _axis(JOY_AXIS_LEFT_Y, -1)
	await _button(JOY_BUTTON_LEFT_SHOULDER, true)
	for i in 15:
		await physics_frame
	_check(p.sprinting and p.position.distance_to(start) > 0.3, "Left stick and bumper sprint")
	await _axis(JOY_AXIS_LEFT_Y, 0)
	await _button(JOY_BUTTON_LEFT_SHOULDER, false)
	await _button(JOY_BUTTON_Y, true)
	_check(game._ui._notes.visible and keys.prompt("E   Check") == "X   Check", "Pad shows markers and the remapped interact prompt")
	await _button(JOY_BUTTON_Y, false)
	await _axis(JOY_AXIS_TRIGGER_LEFT, 0.85)
	_check(game._ui._screen.get_node("KitFocus")._active, "Left trigger holds Kit’s eye")
	await _axis(JOY_AXIS_TRIGGER_LEFT, 0)
	await _axis(JOY_AXIS_TRIGGER_RIGHT, 0.7)
	_check(m._aiming_coin, "Right trigger aims")
	await _tap(JOY_BUTTON_B)
	await _axis(JOY_AXIS_TRIGGER_RIGHT, 0.95)
	await _axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	_check(not m._aiming_coin and not m.throw_arc.flying and m.coins == 3, "Cancel survives continued pressure until release")
	await _tap(JOY_BUTTON_START)
	_check(paused and game.screen == Game.Screen.PAUSED, "Start pauses play")
	game._ui._controls.grab_focus()
	await _tap(JOY_BUTTON_A)
	await _select("inventory_0")
	await _key(KEY_TAB)
	_check(paused and game.screen == Game.Screen.CONTROLS and keys.hint("inventory") == "Tab", "Tab is captured while the mission stays paused")
	await _select("inventory_pad")
	await _axis(JOY_AXIS_TRIGGER_LEFT, 0.8)
	await _axis(JOY_AXIS_TRIGGER_LEFT, 0)
	_check(keys.hint("inventory") == "LT" and keys.hint("focus_view") == "Y", "Triggers can trade places with buttons")
	game._ui.control_sheet._restore()
	_check(keys.label("interact", 0) == "E" and keys.label("interact", -1) == "A" and keys.label("place_item", 0) == "G", "Restore defaults resets both devices")
	await _tap(JOY_BUTTON_B)
	await _tap(JOY_BUTTON_START)
	_check(not paused and game.screen == Game.Screen.PLAYING, "Controller returns from Controls and resumes")
	game._controller_changed(1, false)
	_check(paused and game.screen == Game.Screen.PAUSED, "Losing the active controller pauses safely")
	game._controls()
	await _select("pause_mission_0")
	await _key(KEY_P)
	await _key(KEY_ESCAPE)
	await _key(KEY_P)
	_check(game.screen == Game.Screen.PLAYING, "A remapped Pause key resumes play")
	await _key(KEY_P)
	_check(game.screen == Game.Screen.PAUSED, "A remapped Pause key pauses play")
	keys.reset()
	game._board()
	game.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
	quit(1 if failed else 0)
