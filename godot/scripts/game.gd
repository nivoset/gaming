extends Node

const Mission := preload("res://scripts/mission.gd")
const FieldUI := preload("res://scripts/field_ui.gd")

enum Screen { BOARD, BRIEFING, PLAYING, PAUSED, DEBRIEF, ACCESSIBILITY, CLIPPING, CONTROLS, CONFIRM, DIARY }

var screen := Screen.BOARD
var _pending: FieldUI.Action
var _menu_origin := Screen.BOARD
var job := Mission.Job.MAPLEWOOD
var route := 0
var mission: Mission
var _ui := FieldUI.new()
var _triggers := {}
var _active_pad := -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_ui)
	_ui.mission_chosen.connect(_brief)
	_ui.next_chapter_requested.connect(_next_chapter)
	_ui.diary_requested.connect(_diary)
	_ui.route_chosen.connect(_start)
	_ui.board_requested.connect(_board)
	_ui.clipping_requested.connect(_clipping)
	_ui.controls_requested.connect(_controls)
	_ui.confirm_requested.connect(_confirm)
	_ui.quit_requested.connect(func(): get_tree().quit())
	_ui.cancel_requested.connect(_cancel)
	_ui.resume_requested.connect(_resume)
	_ui.restart_requested.connect(_replay)
	_ui.accessibility_requested.connect(_accessibility)
	_ui.settings_closed.connect(_close_settings)
	get_window().focus_exited.connect(_focus_lost)
	Input.joy_connection_changed.connect(_controller_changed)
	if OS.has_feature("linden_demo"):
		_brief(Mission.Job.MUSEUM)
	elif OS.has_feature("gallery_demo"):
		_brief(Mission.Job.GALLERY)
	else:
		_board()


func _process(_delta: float) -> void:
	if screen == Screen.PLAYING:
		_ui.update_hud(mission)


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.25):
		_ui.bindings.using_pad = true
		_active_pad = event.device
	elif event is InputEventKey or event is InputEventMouseButton or (event is InputEventMouseMotion and event.screen_relative.length() > 1.0):
		_ui.bindings.using_pad = false
	if screen == Screen.CONTROLS and _ui.control_sheet.capture(event):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadMotion and event.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
		# Pressure changes must not repeatedly toggle a stance or cycle items.
		var trigger := Vector2i(event.device, event.axis)
		var down: bool = event.axis_value >= InputMap.action_get_deadzone("throw_coin")
		if down == _triggers.get(trigger, false):
			get_viewport().set_input_as_handled()
			return
		_triggers[trigger] = down
	if screen == Screen.PLAYING:
		if not event.is_action_pressed("pause_mission"):
			return
	elif not event.is_action_pressed("ui_cancel") and not (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_START and event.pressed):
		return
	get_viewport().set_input_as_handled()
	match screen:
		Screen.PLAYING:
			_pause()
		Screen.PAUSED:
			_resume()
		Screen.ACCESSIBILITY:
			_close_settings()
		Screen.CONTROLS, Screen.CONFIRM:
			_cancel()
		Screen.BRIEFING, Screen.DEBRIEF, Screen.CLIPPING, Screen.DIARY:
			_board()


func _unhandled_input(event: InputEvent) -> void:
	# Give menu navigation priority when Pause has been moved to a UI key.
	if screen == Screen.PAUSED and event.is_action_pressed("pause_mission"):
		get_viewport().set_input_as_handled()
		_resume()


func _controller_changed(device: int, connected: bool) -> void:
	if not connected and device == _active_pad:
		_triggers.clear()
		if _ui.bindings.using_pad and screen == Screen.PLAYING:
			_pause()
		_ui.bindings.using_pad = false


func _controls() -> void:
	_menu_origin = screen
	screen = Screen.CONTROLS
	_ui.show_controls()


func _confirm(action: FieldUI.Action) -> void:
	_pending = action
	screen = Screen.CONFIRM
	_ui.show_confirmation(action)


func _cancel() -> void:
	if screen == Screen.CONFIRM:
		if _pending == FieldUI.Action.QUIT:
			_board()
			_ui.restore_quit_focus()
		else:
			_pause(_pending)
		return
	if _menu_origin == Screen.PAUSED:
		_pause()
	else:
		_board()
	_ui.restore_controls_focus()


func _accessibility() -> void:
	_menu_origin = screen
	# Preserve the pause state when opening settings during a mission.
	screen = Screen.ACCESSIBILITY
	_ui.show_accessibility(_menu_origin == Screen.PAUSED)


func _close_settings() -> void:
	if _ui.preferences.save_to() != OK:
		push_warning("Could not save character indicator preferences")
	match _menu_origin:
		Screen.PAUSED: _pause()
		Screen.BRIEFING: _brief(job)
		_: _board()
	_ui.restore_options_focus()


func _clipping() -> void:
	_set_screen(Screen.CLIPPING)
	_ui.show_clipping()


func _diary() -> void:
	_set_screen(Screen.DIARY)
	_ui.show_diary()


func _next_chapter() -> void:
	var slot := FieldUI.Ledger.ORDER.find(job) + 1
	_clear_mission()
	if slot == FieldUI.Ledger.ORDER.size():
		_set_screen(Screen.DIARY)
		_ui.show_diary(FieldUI.Ledger.ORDER.size() - 1)
	else:
		_brief(FieldUI.Ledger.ORDER[slot])


func _board() -> void:
	var previous := screen
	_clear_mission()
	_set_screen(Screen.BOARD)
	_ui.show_board(previous == Screen.CLIPPING)
	if previous == Screen.DIARY:
		_ui.restore_diary_focus()


func _brief(selection: Mission.Job) -> void:
	job = selection
	_set_screen(Screen.BRIEFING)
	_ui.show_briefing(job)


func _start(selection: int) -> void:
	_clear_mission()
	route = selection
	mission = Mission.new()
	mission.name = "Mission"
	mission.process_mode = Node.PROCESS_MODE_PAUSABLE
	mission.job = job
	mission.route = route
	mission.extracted.connect(_debrief)
	mission.attempt_failed.connect(_debrief)
	add_child(mission)
	_set_screen(Screen.PLAYING)
	_ui.show_hud(mission)


func _replay() -> void:
	_start(route)


func _pause(return_to := FieldUI.Action.NONE) -> void:
	mission.cancel_aim()
	_set_screen(Screen.PAUSED)
	_ui.show_pause(mission, return_to)


func _resume() -> void:
	_set_screen(Screen.PLAYING)
	_ui.show_hud(mission)


func _debrief() -> void:
	_set_screen(Screen.DEBRIEF)
	_ui.show_debrief(mission)
	_ui.keep_issue()


func _focus_lost() -> void:
	if screen == Screen.PLAYING:
		_pause()


func _set_screen(next: Screen) -> void:
	screen = next
	get_tree().paused = next == Screen.PAUSED or next == Screen.DEBRIEF
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if next == Screen.PLAYING else Input.MOUSE_MODE_VISIBLE


func _clear_mission() -> void:
	if is_instance_valid(mission):
		remove_child(mission)
		mission.queue_free()
		mission = null
