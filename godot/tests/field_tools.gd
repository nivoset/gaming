extends SceneTree

const Game := preload("res://scripts/game.gd")
const Mission := Game.Mission
const Prefs := preload("res://scripts/indicators/preferences.gd")
const Focus := preload("res://scripts/indicators/focus.gd")
var failed := 0
var game := Game.new()


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failed += 1
		push_error(label)


func _wait(frames := 3) -> void:
	for i in frames:
		await physics_frame


func _tap(action: String) -> void:
	for down in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		Input.parse_input_event(event)
		await _wait(2)


func _run() -> void:
	root.add_child(game)
	var prefs := Prefs.new()
	game._ui.preferences = prefs
	game._accessibility()
	for id in ["toggle_crouch", "toggle_sprint", "audio_alerts"]:
		var option := game._ui._screen.find_child(id, true, false) as OptionButton
		option.item_selected.emit(0 if id == "audio_alerts" else 1)
	prefs.save_to("user://field-tools.cfg")
	var saved := Prefs.new()
	saved.load_from("user://field-tools.cfg")
	_check(saved.values == prefs.values, "Movement settings persist")
	game._brief(Mission.Job.MAPLEWOOD)
	game._start(0)
	var m := game.mission
	var p := m.player
	var focus := game._ui._screen.get_node("KitFocus") as Focus
	await _wait()
	_check(not m.sounds.alerts and m.sounds._street.stream == m.sounds.MORNING, "Saved alerts option and morning ambience")
	m.sounds.alarm()
	_check(m.sounds._alarm_delay <= 0, "Disabled alerts stay silent")
	m.sounds.alerts = true
	m.sounds.watch(true)
	_check(m.sounds._warning_delay > 0, "Watching triggers a warning")
	m._confirm_notice("Watchman", "observed")
	_check(m.sounds._alarm_delay > 0, "Confirmed detection triggers an alarm")
	await _tap("crouch")
	await _wait(10)
	_check(p.crouched, "Tap Shift stays crouched")
	Input.action_press("move_forward")
	await _tap("run")
	await _wait(28)
	_check(not p.crouched and p.sprinting and p.velocity.length() > 3.8, "Tap Space releases crouch and sprints")
	await _tap("run")
	Input.action_release("move_forward")
	await _wait(12)
	_check(not p.sprinting and not p._keep_running, "Second tap returns to walk")
	for door in m.maplewood.doors.values():
		var shape := (door.get_child(0) as CollisionShape3D).shape as BoxShape3D
		_check(minf(shape.size.x, shape.size.z) < 0.07, "Thin door " + door.name)
	var comic := m.maplewood.keepsakes.items[0]
	p.position = Vector3(2.6, 0.04, -8.75)
	await _wait()
	p.camera.look_at(comic.global_position + Vector3.UP * 0.03)
	Input.action_press("focus_view")
	await _wait()
	_check(m.sounds._inside and focus.marks.any(func(mark): return mark.title == "COMIC"), "Kit sees the comic inside Bennett's")
	var divider := m._solid("Divider", Vector3(2.6, 1, -9.3), Vector3(2, 2, 0.06), m._wall)
	for layer in [1, 8]:
		divider.collision_layer = layer
		await _wait()
		_check(not focus.marks.any(func(mark): return mark.title == "COMIC"), "Focus respects walls and glass")
	divider.collision_layer = 0
	await _wait()
	await _tap("interact")
	_check(not comic.visible and not focus.marks.any(func(mark): return mark.title == "COMIC"), "Collected items disappear from focus")
	for job in Mission.Job.values():
		game._brief(job)
		game._start(1)
		await _wait()
		focus = game._ui._screen.get_node("KitFocus")
		_check(focus._active, "Focus in " + Mission.TITLES[job])
		if job == Mission.Job.MAPLEWOOD:
			_check(game.mission.sounds._street.stream == Mission.MissionAudio.NIGHT, "Night ambience")
	Input.action_release("focus_view")
	await _wait()
	_check(not focus._active and focus.marks.is_empty(), "Releasing F clears the view")
	game._board()
	await _wait()
	print("Field controls, alerts and focus • ", failed, " failures")
	quit(1 if failed else 0)
