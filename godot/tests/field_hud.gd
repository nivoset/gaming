extends SceneTree

const Game := preload("res://scripts/game.gd")
const Mission := Game.Mission
const Prefs := Game.FieldUI.Prefs
const Sight := Game.FieldUI.FieldStatus.Sight
const TEST_FILE := "user://field-hud-test.cfg"

class TestPrefs extends Prefs:
	func save_to(path := TEST_FILE) -> Error:
		return super.save_to(path)

var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func _run() -> void:
	var game := Game.new()
	root.add_child(game)
	var ui := game._ui
	ui.preferences = TestPrefs.new()
	_check(ui.preferences.values.debug_display == 0, "Minimal gameplay is the default")
	for job in Mission.Job.values():
		game._brief(job)
		game._start(0)
		var m := game.mission
		m.set_physics_process(false)
		m.player.set_physics_process(false)
		await process_frame
		var status := ui._status
		_check(status.sight == Sight.QUIET and not status.evidence, "Fresh start on %d" % job)
		_check(not ui._slip.visible and not ui._notes.visible and not ui._prompt.visible and not ui._context.visible, "Idle screen on %d" % job)
		_check(ui._screen.get_rect().encloses(status.get_rect()), "Status in bounds on %d" % job)
		Input.action_press("inventory")
		ui.update_hud(m)
		_check(ui._notes.visible and m.tools_text() in ui._objective.text, "Inventory on %d" % job)
		Input.action_release("inventory")
		m.prompt = "E   Try the door"
		ui.update_hud(m)
		_check(not ui._notes.visible and ui._prompt.visible and ui._prompt.text == m.prompt, "Context prompt on %d" % job)
		m.groups.screen.assign([Vector3.RIGHT, Vector3.LEFT])
		ui.update_hud(m)
		_check(status.sight == Sight.BLENDING, "Accepted into group")
		m._guards[0].screened = true
		ui.update_hud(m)
		_check(status.sight == Sight.SCREENED, "Group cover")
		m._guards[1].observing = true
		ui.update_hud(m)
		_check(status.sight == Sight.WATCHED and not status.evidence, "Sight from another angle is temporary")
		m._guards[1].reaction.set_kind(Mission.Guard.Cue.CONFIRMED, 0.0)
		ui.update_hud(m)
		_check(status.sight == Sight.IDENTIFIED, "Confirmed sighting takes priority")
		m._guards[1].reaction.set_kind(Mission.Guard.Cue.NONE, 0.0)
		m._guards[1].observing = false
		m._guards[0].screened = false
		m.groups.screen.clear()
		m._confirm_notice("Test observer", "seen")
		ui.update_hud(m)
		_check(status.sight == Sight.QUIET and status.evidence, "Evidence persists after losing sight")
		_check(not ui._slip.visible and not ui._notes.visible, "Changing visibility and alert icons keeps the corner clear")
		if job == Mission.Job.GALLERY:
			m.notice = ""
			m._pressure_crossed(m.player)
			ui.update_hud(m)
			_check(status.evidence, "Sensor alone leaves evidence")
		if job == Mission.Job.CONSERVATORY:
			m.case_release_until = 12.0
			m.tray_hold_until = 9.0
			ui.update_hud(m)
			_check("12s" in ui._context.text and "9s" in ui._context.text, "Both timers remain readable")
			m.elapsed = 13.0
			ui.update_hud(m)
			_check(not ui._context.visible, "Expired timers disappear")
		m.coins -= 1
		ui.update_hud(m)
		_check(not ui._notes.visible and ui._slip.visible and ui._slip.body.text == m.tools_text(), "Inventory change only on %d" % job)
		await process_frame
		_check(ui._screen.get_rect().encloses(ui._slip.get_rect()) and not ui._prompt.get_rect().intersects(ui._slip.get_rect()), "Slip clears the action prompt")
		m.elapsed += 2.85
		ui.update_hud(m)
		_check(ui._slip.modulate.a > 0 and ui._slip.modulate.a < 1, "Notice fades")
		m.coins -= 1
		ui.update_hud(m)
		_check(ui._slip.modulate.a == 1 and ui._slip.body.text == m.tools_text(), "Rapid pickup refreshes the panel")
		m.elapsed += 1.0
		game._pause()
		game._resume()
		_check(ui._slip.visible, "Notice survives pause")
		m.elapsed += 2.01
		ui.update_hud(m)
		_check(not ui._slip.visible, "Notice expires on mission time")
		if job == Mission.Job.GALLERY:
			m.primary_secured = true
			ui.update_hud(m)
			_check(ui._slip.visible and "secured" in ui._slip.body.text, "Objective changes appear")
		if job == Mission.Job.MAPLEWOOD:
			m.player.position = Vector3(-45.15, 0.03, -4.8)
			m.player.camera.look_at(m.maplewood.get_node("Folded property listing").global_position)
			await physics_frame
			m._interact_requested = true
			m._update_maplewood(1.0 / 60)
			ui.update_hud(m)
			_check(m.maplewood.listing_collected and "Property listing" in ui._slip.body.text,
				"Listing enters the pocket notes without revealing all directions")
		if job == Mission.Job.COLLEGE:
			m.college.solved = true
			ui.update_hud(m)
			_check(ui._goal(m) in ui._slip.body.text and m.tools_text() in ui._slip.body.text, "Simultaneous changes share one panel")
		Input.action_press("inventory")
		m.elapsed += 4.0
		ui.update_hud(m)
		_check(ui._notes.visible and not ui._slip.visible and ui._goal(m) in ui._objective.text, "Tab shows full notes")
		await process_frame
		ui._waypoints._layout()
		var marks := ui._waypoints.markers
		_check(marks.size() > 0 and marks.size() == ui._waypoints.destinations.points.size(),
			"All initial destinations are marked on %d" % job)
		var used: Array[Rect2] = [ui._notes.get_rect()]
		for mark in marks:
			_check(ui._screen.get_rect().encloses(mark.box) and not used.any(func(other): return other.intersects(mark.box)),
				"Waypoint clears the notes and other labels on %d" % job)
			used.append(mark.box)
		if job == Mission.Job.MAPLEWOOD:
			_check(m.maplewood.listing_hint() in ui._objective.text, "Tab retains the three side entrance hints")
			_check(marks.size() == 3 and marks.any(func(mark): return "LEDGER  UP" in mark.text),
				"All three houses marked from the market, including the upper floor")
			var comic := m.clean.items[0]
			m.clean._move(comic, m.CleanExit.Location.BIN)
			ui.update_hud(m)
			_check(ui._waypoints.destinations.points.any(func(point): return point.at.distance_to(comic.bin.position) < 1.0),
				"A cached comic points to its bin")
			for item in m.clean.items:
				m.clean._move(item, m.CleanExit.Location.CARRIED)
			ui.update_hud(m)
			var points := ui._waypoints.destinations.points
			_check(points.size() == 1 and points[0].at.distance_to(m.Maplewood.START) <= 1.0,
				"Carrying the full haul points to Arthur’s")
		Input.action_release("inventory")
		ui.update_hud(m)
		_check(not ui._notes.visible and not ui._waypoints.visible and ui._waypoints.markers.is_empty(),
			"Releasing Tab clears notes and markers")
		game._pause()
		game._accessibility()
		var toggle := ui._screen.find_child("debug_display", true, false) as OptionButton
		var style: int = job % Prefs.Style.size()
		ui._screen.find_child("hud_style", true, false).item_selected.emit(style)
		toggle.item_selected.emit(1)
		game._close_settings()
		_check(paused, "Display changes preserve pause")
		game._resume()
		var prefs := Prefs.new()
		prefs.load_from(TEST_FILE)
		_check(prefs.values.debug_display == 1 and ui._notes.visible and ui._slip == null and ui._status == null, "Saved debug layout on %d" % job)
		_check(prefs.values.hud_style == style, "Saved instrument style")
		_check(ui._readout.text.contains("NOTICE CONFIRMED") or m.sensor_triggered, "Debug history")
		_check(ui._events.text == "\n".join(m.events), "Full events retained")
		game._pause()
		game._accessibility()
		ui._screen.find_child("debug_display", true, false).item_selected.emit(0)
		game._close_settings()
		game._resume()
		_check(ui._status.style == style, "Restored style on %d" % job)
		_check(ui._status.evidence and game.mission == m, "Toggling back preserves mission state")
		game._board()
		await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_FILE))
	print("Field HUD • %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
