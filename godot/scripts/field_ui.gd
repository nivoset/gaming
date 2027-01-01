class_name LedgerFieldUI
extends CanvasLayer

const Mission := preload("res://scripts/mission.gd")

const Ledger := preload("res://scripts/kit_ledger.gd")
const Gazette := preload("res://scripts/gazette.gd")
const FieldStatus := preload("res://scripts/indicators/field_status.gd")
const Indicators := preload("res://scripts/indicators/overlay.gd")
const Waypoints := preload("res://scripts/indicators/waypoints.gd")
const IndicatorKey := preload("res://scripts/indicators/key.gd")
const Prefs := preload("res://scripts/indicators/preferences.gd")

enum Action { NONE, RESTART, LEAVE, QUIT }

signal mission_chosen(job: Mission.Job)
signal diary_requested
signal next_chapter_requested
signal route_chosen(route: int)
signal board_requested
signal resume_requested
signal restart_requested
signal accessibility_requested
signal settings_closed
signal clipping_requested
signal controls_requested
signal confirm_requested(action: Action)
signal quit_requested
signal cancel_requested

const ControlSheet := preload("res://scripts/control_sheet.gd")
const Paper := preload("res://scripts/den_paper.gd")
const Clipping := preload("res://scripts/clipping.gd")
const ISSUE_WIDTH := 940
const WALL := preload("res://assets/den/wall.png")
const ENGRAVING := preload("res://assets/den/prints/pie.svg")
const KEY_MARK := preload("res://assets/den/key.svg")
const PRINTS := [
	preload("res://assets/den/prints/gallery.svg"),
	preload("res://assets/den/prints/conservatory.svg"),
	preload("res://assets/den/prints/maplewood.svg"),
	preload("res://assets/den/prints/college.svg"),
	preload("res://assets/den/prints/museum.svg"),
	preload("res://assets/den/prints/bank.svg"),
]
const FOREST := Color("#183e35")
const INK := Color("#161e20")
const PAPER := Color("#eee5cb")
const MUTED := Color("#bcc5b8")
const GOLD := Color("#e7bc75")
const PaperNote := preload("res://scripts/indicators/paper_note.gd")

var _title_face := Paper.face(Paper.TITLE, 800)
var _headline_face := Paper.face(Paper.ROMAN, 760)
var clipping_path := Clipping.PATH
var _kept := {}
var _options: Button
var _diary: Button
var _controls: Button
var _quit: Button
var _selected := 0  # Slot in Ledger.ORDER, independent of the stable job ID.
var bindings := preload("res://scripts/input_bindings.gd").new()
var control_sheet: ControlSheet
var _debug_controls: Label
var preferences := Prefs.new()
var indicators: Indicators
var _waypoints: Waypoints
var _screen: Control
var _body: VBoxContainer
var _status: FieldStatus
var _notes: Control
var _slip: PaperNote
var _notes_mission := 0
var _issue: Gazette
var _last_goal := ""
var _last_inventory := ""
var _change_title := ""
var _change_text := ""
var _change_until := 0.0
var _context: Label
var _restricted := false
var _warning_until := 0.0
var _objective: Label
var _readout: Label
var _events: Label
var _prompt: Label
var _mono := SystemFont.new()
var _serif := SystemFont.new()


func _ready() -> void:
	preferences.load_from()
	bindings.load_from()
	_kept = Clipping.load_saved(clipping_path)
	_mono.font_names = PackedStringArray(["DejaVu Sans Mono", "Menlo", "Consolas"])
	_serif.font_names = PackedStringArray(["Georgia", "DejaVu Serif", "Times New Roman"])


func _on_wall() -> Dictionary:
	return _kept if not _kept.is_empty() else Clipping.preview(TranslationServer.get_locale())


func keep_issue() -> void:
	_kept = Clipping.printed(_issue)
	if Clipping.save(_kept, clipping_path) != OK:
		push_warning("Could not save the framed Gazette for the next session")


func _clipping_labels() -> Dictionary:
	var job: int = Ledger.ORDER[_selected]
	return Gazette.Copy.for_job(job, TranslationServer.get_locale()).text


func show_board(returning_from_clipping := false) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 42)
	_wall().add_child(row)
	var mount := VBoxContainer.new()
	mount.add_theme_constant_override("separation", 16)
	mount.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(mount)
	var frame := _frame(mount, _on_wall(), 570)
	# The picture is also a pointer shortcut for the keyboard's Read action.
	for child in frame.find_children("*", "Control", true, false):
		child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	frame.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			frame.accept_event()
			clipping_requested.emit()
	)
	var labels := _clipping_labels()
	var slips := _slip_actions(mount, 456)
	_diary = _button("Kit’s ledger", diary_requested.emit, slips)
	var read := _button(labels.read, clipping_requested.emit, slips)
	_stationery(row, 560)
	_body.add_theme_constant_override("separation", 5)
	_heading("LINDEN CITY    /    1960–1972", "The Quiet Ledger", 43)
	for slot in Ledger.ORDER.size():
		var job: int = Ledger.ORDER[slot]
		_board_entry(read, slot, Mission.TITLES[job], PRINTS[job], mission_chosen.emit.bind(job))
	_rule(_body, 2)
	var actions := _actions(_body)
	_controls = _button("Controls", controls_requested.emit, actions)
	_controls.size_flags_stretch_ratio = 0.39
	_options_button(actions)
	_quit = _button("Quit", confirm_requested.emit.bind(Action.QUIT), actions)
	_quit.size_flags_stretch_ratio = 0.23
	if returning_from_clipping:
		read.grab_focus()


func _board_entry(read: Button, slot: int, title: String, art: Texture2D, callback: Callable) -> Button:
	var entry := _button(title, callback)
	entry.name = "Job%d" % slot
	entry.add_theme_font_override("font", _headline_face)
	entry.add_theme_font_size_override("font_size", 24)
	entry.custom_minimum_size.y = 60
	_inset(entry, 153)
	var vignette := _picture(art, Vector2(96, 48))
	entry.add_child(vignette)
	vignette.position = Vector2(43, 6)
	var number := _label("%02d" % (slot + 1), 17, Color.WHITE, Paper.TYPE)
	entry.add_child(number)
	number.position = Vector2(13, 20)
	_tint_with_button(entry, number, Paper.RED)
	entry.focus_neighbor_left = entry.get_path_to(read)
	entry.focus_entered.connect(func():
		_selected = slot
		read.focus_neighbor_right = read.get_path_to(entry)
	)
	if slot == _selected:
		entry.grab_focus()
	return entry


func restore_diary_focus() -> void:
	_diary.grab_focus()


func show_diary(page := 0, backwards := false) -> void:
	_stationery(_wall(), 880)
	_heading("KIT MERCER   /   %s   /   AGE %d" % [Ledger.DATES[page], Ledger.AGES[page]], Ledger.TITLES[page])
	for paragraph: String in Ledger.PAGES[page]:
		_sheet_note(_body, paragraph)
	_rule(_body, 1)
	var nav := _actions(_body)
	var previous: Button
	if page > 0:
		previous = _button("Previous page", show_diary.bind(page - 1, true), nav)
	var back := _button("Mission board", board_requested.emit, nav)
	var next := back
	if page < Ledger.PAGES.size() - 1:
		var caption := "Read ending" if page == Ledger.PAGES.size() - 2 else "Next page"
		next = _button(caption, show_diary.bind(page + 1), nav)
	if backwards and previous:
		previous.grab_focus()
	else:
		next.grab_focus()


func restore_quit_focus() -> void:
	_quit.grab_focus()


func restore_controls_focus() -> void:
	_controls.grab_focus()


func _picture(texture: Texture2D, extent: Vector2) -> TextureRect:
	var image := TextureRect.new()
	image.texture = texture
	image.custom_minimum_size = extent
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return image


func _tint_with_button(button: Button, label: Label, idle: Color) -> void:
	var update := func():
		var active := button.has_focus() or button.is_hovered() or button.button_pressed
		label.add_theme_color_override("font_color", Paper.STOCK if active else idle)
	for event in [button.focus_entered, button.focus_exited, button.mouse_entered, button.mouse_exited]:
		event.connect(update)
	update.call()


func _inset(button: Button, left: int) -> void:
	for state in ["normal", "hover", "pressed", "focus"]:
		button.get_theme_stylebox(state).content_margin_left = left


func show_clipping() -> void:
	_stack()
	_frame(_body, _on_wall(), ISSUE_WIDTH)
	var labels := _clipping_labels()
	var row := _slip_actions(_body)
	_button(labels.back, board_requested.emit, row).grab_focus()


func _briefing_sheet(slot: int, title: String, art: Texture2D, description: String) -> VBoxContainer:
	_selected = slot
	_stationery(_wall(), 966)
	_heading("CHAPTER %02d    /    %s    /    KIT, AGE %d" % [slot + 1, Ledger.DATES[slot], Ledger.AGES[slot]], title)
	var spread := HBoxContainer.new()
	spread.add_theme_constant_override("separation", 28)
	_body.add_child(spread)
	var summary := VBoxContainer.new()
	summary.add_theme_constant_override("separation", 12)
	summary.custom_minimum_size.x = 368
	spread.add_child(summary)
	summary.add_child(_picture(art, Vector2(368, 184)))
	_sheet_note(summary, description)
	_rule(spread, 1)
	var choices := VBoxContainer.new()
	choices.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choices.add_theme_constant_override("separation", 10)
	spread.add_child(choices)
	return choices


func _sheet_note(page: VBoxContainer, text: String) -> Label:
	var note := _add_label(page, text, 19, Paper.INK, Paper.ROMAN)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_constant_override("line_spacing", 0)
	return note


func show_briefing(job: Mission.Job) -> void:
	var choices := _briefing_sheet(Ledger.ORDER.find(job), Mission.TITLES[job], PRINTS[job], bindings.prompt(Mission.BRIEFINGS[job]))
	var prompt := "Choose a route to begin"
	if job == Mission.Job.MAPLEWOOD:
		prompt = "Choose a time to begin"
	elif job in [Mission.Job.COLLEGE, Mission.Job.MUSEUM, Mission.Job.BANK]:
		prompt = "Choose a job to begin"
	_add_label(choices, prompt, 18, Paper.RED, Paper.TYPE)
	for entry in range(2):
		var route := _button("", route_chosen.emit.bind(entry), choices)
		route.name = "Route%d" % entry
		route.accessibility_name = Mission.ROUTES[job][entry]
		route.accessibility_description = Mission.ROUTE_NOTES[job][entry]
		route.size_flags_vertical = Control.SIZE_EXPAND_FILL
		# A single focus target includes the entire description, even when it wraps.
		var copy := VBoxContainer.new()
		copy.alignment = BoxContainer.ALIGNMENT_CENTER
		copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
		route.add_child(copy)
		copy.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		copy.offset_left = 18
		copy.offset_right = -16
		var title := _add_label(copy, Mission.ROUTES[job][entry], 25, FOREST, _headline_face)
		var note := _sheet_note(copy, Mission.ROUTE_NOTES[job][entry])
		note.name = "RouteNote"
		copy.minimum_size_changed.connect(func():
			route.custom_minimum_size.y = copy.get_combined_minimum_size().y + 24
		)
		_tint_with_button(route, title, FOREST)
		_tint_with_button(route, note, Paper.INK)
		if entry == 0:
			route.grab_focus()
	_rule(_body, 2)
	var actions := _actions(_body)
	_button("Mission board", board_requested.emit, actions)
	_options_button(actions)


func _options_button(row: HBoxContainer = null) -> void:
	_options = _button("Options & accessibility", accessibility_requested.emit, row)


func restore_options_focus() -> void:
	_options.grab_focus()


func show_hud(mission: Mission) -> void:
	_reset()
	mission.player.toggle_sprint = preferences.values.toggle_sprint == 1
	mission.player.toggle_crouch = preferences.values.toggle_crouch == 1
	mission.sounds.alerts = preferences.values.audio_alerts == 1
	var focus := preload("res://scripts/indicators/focus.gd").new()
	focus.name = "KitFocus"
	focus.mission = mission
	focus.bindings = bindings
	_screen.add_child(focus)
	indicators = Indicators.new()
	indicators.mission = mission
	indicators.preferences = preferences
	_screen.add_child(indicators)
	_waypoints = Waypoints.new()
	_waypoints.indicators = indicators
	_screen.add_child(_waypoints)
	var notes := _corner_panel(Control.PRESET_TOP_LEFT, Vector2(24, 24), 334.0)
	_notes = notes.get_parent()
	var file: bool = not preferences.values.debug_display
	if file:
		var stock := _style(FieldStatus.STOCK, Color("#963d28"), 15)
		stock.border_width_top = 5
		(_notes as PanelContainer).add_theme_stylebox_override("panel", stock)
	_add_label(notes, Mission.TITLES[mission.job], 21, Color("#842b18") if file else GOLD, _serif)
	_objective = _add_label(notes, "", 16, INK if file else PAPER)
	_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if preferences.values.debug_display:
		_build_debug()
	else:
		_build_minimal()
	update_hud(mission)


func _build_minimal() -> void:
	_slip = PaperNote.new()
	_screen.add_child(_slip)
	_slip.configure(Paper.TYPE)
	indicators.panels.append(_slip)
	_status = FieldStatus.new()
	_screen.add_child(_status)
	_status.configure(preferences.factor("size"), preferences.values.labels == 1, preferences.values.hud_style)
	indicators.panels.append(_status)
	_restricted = false
	_warning_until = 0.0
	var dot := Control.new()
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(dot)
	dot.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	dot.draw.connect(func():
		dot.draw_circle(Vector2.ZERO, 2.6, Color("#142021b0"), true, -1, true)
		dot.draw_circle(Vector2.ZERO, 1.55, PAPER, true, -1, true)
	)
	_context = _caption(18, GOLD, 20)
	_prompt = _caption(19, PAPER, -36)


func _caption(font_size: int, color: Color, edge: float) -> Label:
	var caption := _label("", font_size, color)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.add_theme_color_override("font_outline_color", Color("#0d1517ed"))
	caption.add_theme_constant_override("outline_size", 6)
	caption.add_theme_constant_override("line_spacing", 3)
	_screen.add_child(caption)
	caption.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP if edge > 0 else Control.PRESET_CENTER_BOTTOM)
	caption.offset_left = -320
	caption.offset_right = 320
	caption.offset_top = edge
	caption.offset_bottom = edge
	caption.grow_vertical = Control.GROW_DIRECTION_END if edge > 0 else Control.GROW_DIRECTION_BEGIN
	indicators.panels.append(caption)
	return caption


func _build_debug() -> void:
	var stealth := _corner_panel(Control.PRESET_TOP_RIGHT, Vector2(-302, 24), 278.0)
	_add_label(stealth, "STEALTH READOUT", 14, GOLD, _mono)
	_readout = _add_label(stealth, "", 15, PAPER)
	var recent := _corner_panel(Control.PRESET_BOTTOM_LEFT, Vector2(24, -104), 418.0, true)
	_add_label(recent, "RECENT EVENTS", 13, GOLD, _mono)
	_events = _add_label(recent, "", 14, PAPER)
	_events.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var reticle := _label("+", 22, PAPER, _mono)
	reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_screen.add_child(reticle)
	reticle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var footer := _corner_panel(Control.PRESET_CENTER_BOTTOM, Vector2(-304, -20), 608.0, true)
	_prompt = _add_label(footer, "", 17, PAPER)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_debug_controls = _add_label(footer, "", 13, MUTED, _mono)
	_debug_controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_debug_controls.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _update_notes(mission: Mission, full: bool) -> void:
	# Compare durable entries only. Sightlines, room names and timers change frequently.
	var goal := _goal(mission)
	var inventory := mission.tools_text()
	if _notes_mission != mission.get_instance_id():
		_notes_mission = mission.get_instance_id()
		_change_until = 0.0
	elif goal != _last_goal or inventory != _last_inventory:
		_change_until = mission.elapsed + PaperNote.SECONDS
		if goal != _last_goal and inventory != _last_inventory:
			_change_title = "FIELD NOTES"
			_change_text = goal + "\n" + inventory
		elif goal != _last_goal:
			_change_title = "OBJECTIVE"
			_change_text = goal
		else:
			_change_title = "INVENTORY"
			_change_text = inventory
	_last_goal = goal
	_last_inventory = inventory

	_notes.visible = full
	if full:
		_change_until = 0.0
		_objective.text = goal + "\n" + inventory
		if mission.clean:
			_objective.text += "\n" + mission.clean.summary()
		if mission.job == Mission.Job.MAPLEWOOD and mission.maplewood.listing_collected:
			_objective.text += "\n" + mission.maplewood.listing_hint()
	if mission.bank and mission.bank.exchanging():
		# Keep the two banknotes unobstructed. Tab still shows the full schedule.
		_change_until = 0.0
	if _slip != null:
		_slip.show_change(_change_title, bindings.prompt(_change_text), _change_until - mission.elapsed)


func update_hud(mission: Mission) -> void:
	var debug: bool = preferences.values.debug_display == 1
	var held := Input.is_action_pressed("inventory")
	_update_notes(mission, debug or held)
	_waypoints.refresh(mission, held)
	if held or debug:
		_objective.text = bindings.prompt(_objective.text)
	if debug:
		_update_debug(mission)
		return
	_status.update(mission)
	if held:
		_objective.text += "\n" + FieldStatus.TITLES[_status.sight]
		_objective.text += "   /   " + ("Evidence recorded" if _status.evidence else "No evidence recorded")
		if mission.bank and mission.bank.exchanging():
			_objective.text += "\n" + mission.bank.cue_text()
		if mission.job == Mission.Job.MUSEUM:
			_objective.text += "\n" + mission.museum.readout()
		if not mission.group_status().is_empty():
			_objective.text += "\n" + mission.group_status()
	_prompt.text = bindings.prompt(mission.prompt)
	_prompt.position.y = _screen.size.y - _prompt.size.y - (226 if mission.reading else 36)
	_prompt.visible = not _prompt.text.is_empty()
	_context.text = bindings.prompt(_context_text(mission, held))
	_context.modulate = Color("#ffb3a3") if mission.exit_blocked() else Color.WHITE
	_context.visible = not _context.text.is_empty()


func _context_text(mission: Mission, held: bool) -> String:
	var restricted := mission.restricted_here()
	if restricted and not _restricted:
		_warning_until = mission.elapsed + 2.5
	_restricted = restricted
	var pursuit := mission.pursuit_status()
	if mission.job == Mission.Job.CONSERVATORY and not mission.primary_secured:
		var timers := PackedStringArray()
		if mission.case_release_remaining() > 0:
			timers.append("Latch open  %ds" % mission.case_release_remaining())
		if mission.tray_hold_remaining() > 0:
			timers.append("Tray isolated  %ds" % mission.tray_hold_remaining())
		if not timers.is_empty():
			return (pursuit + "\n" if pursuit else "") + "   ·   ".join(timers)
	if pursuit:
		return pursuit
	if mission.bank and not restricted and not held:
		return mission.bank.cue_text()
	if restricted and (mission.elapsed < _warning_until or held):
		if mission.maplewood:
			return mission.maplewood.private_area(mission.player.position) + "   •   Trespassing"
		return "Restricted area"
	return ""


func _goal(mission: Mission) -> String:
	if mission.clean:
		var cached := mission.clean.cached_goal()
		if not cached.is_empty():
			if mission.maplewood:
				for i in mission.maplewood.keepsakes.items.size():
					if mission.maplewood.keepsakes.items[i].visible:
						cached += "\n○ " + mission.maplewood.keepsakes.HINTS[i]
			return cached
	var goal: String = Mission.TARGETS[mission.job]
	if mission.bank:
		goal = mission.bank.objective_text()
	elif mission.job == Mission.Job.MUSEUM:
		goal = mission.museum.objective_text()
	elif mission.job == Mission.Job.COLLEGE:
		goal = mission.college.objective_text()
	elif mission.job == Mission.Job.MAPLEWOOD:
		goal = mission.maplewood.keepsakes.checklist()
	elif mission.primary_secured:
		goal += " secured"
	else:
		goal = "Recover the " + goal
	return goal


func _update_debug(mission: Mission) -> void:
	var state := "No confirmed notice" if mission.notice.is_empty() else "NOTICE CONFIRMED"
	var pursuit := mission.pursuit_status()
	if pursuit:
		state += "\n" + pursuit
	if mission.bank:
		state += "\n" + mission.bank.cue_text()
	elif mission.job == Mission.Job.MUSEUM:
		state += "\n" + mission.museum.readout()
	elif mission.job == Mission.Job.GALLERY:
		state += "\nPressure sensor " + ("triggered" if mission.sensor_triggered else "quiet")
	elif mission.job == Mission.Job.MAPLEWOOD:
		state += "\n" + Mission.ROUTES[mission.job][mission.route]
		state += "   /   Private" if mission.maplewood.restricted(mission.player.position) else "   /   Public"
	elif mission.job == Mission.Job.COLLEGE:
		state += "\n" + ("Staff or residents only" if mission.college.restricted(mission.player.position) else "Public campus")
	else:
		state += "\n" + ("STAFF ONLY" if mission.is_staff_area() else "Public grounds")
		if mission.visitor_pass and not mission.foyer_open:
			state += "   /   Visitor pass"
		if mission.in_mist():
			state += "\nMist • shorter sightlines"
		if mission.player.on_wet_walkway:
			state += "\nWet path • quiet crouch" if mission.player.crouched else "\nWet path • louder steps"
		var case_time := mission.case_release_remaining()
		var tray_time := mission.tray_hold_remaining()
		if not mission.primary_secured and case_time > 0:
			state += "\nLatch open   %ds" % case_time
		if not mission.primary_secured and tray_time > 0:
			state += "\nTray isolated   %ds" % tray_time
		elif mission.tray_inspection_requested:
			state += "\nTray calibration requested"
	var group_status := mission.group_status()
	if not group_status.is_empty():
		state += "\n" + group_status
	_readout.text = state + "\nTime   %s" % _clock(mission.elapsed)
	_events.text = bindings.prompt("\n".join(mission.events))
	var look := "Right stick" if bindings.using_pad else "Mouse"
	_prompt.text = look + " look   /   " + bindings.hint("interact") + " interact" if mission.prompt.is_empty() else bindings.prompt(mission.prompt)
	_debug_controls.text = "%s Sprint   %s Crouch   %s Focus   %s Aim   %s Notes   %s Pause" % [
		bindings.hint("run"), bindings.hint("crouch"), bindings.hint("focus_view"),
		bindings.hint("throw_coin"), bindings.hint("inventory"), bindings.hint("pause_mission")]


func show_pause(mission: Mission, return_to := Action.NONE) -> void:
	_stationery(_wall(), 584)
	_heading("FIELD NOTES    /    CHAPTER %02d" % (Ledger.ORDER.find(mission.job) + 1), "Paused")
	var summary := _actions(_body)
	summary.add_child(_picture(PRINTS[mission.job], Vector2(144, 72)))
	var details := VBoxContainer.new()
	summary.add_child(details)
	_add_label(details, Mission.TITLES[mission.job], 25, FOREST, _headline_face)
	_add_label(details, "%s  /  %s" % [Mission.ROUTES[mission.job][mission.route],
		_clock(mission.elapsed)], 18, Paper.INK, Paper.TYPE)
	_rule(_body, 1)
	var resume := _button("Resume", resume_requested.emit)
	_controls = _button("Controls", controls_requested.emit)
	_options_button()
	_rule(_body, 1)
	var restart := _button("Restart mission", confirm_requested.emit.bind(Action.RESTART))
	var leave := _button("Leave mission", confirm_requested.emit.bind(Action.LEAVE))
	match return_to:
		Action.RESTART: restart.grab_focus()
		Action.LEAVE: leave.grab_focus()
		_: resume.grab_focus()


func show_confirmation(action: Action) -> void:
	_stationery(_wall(), 600)
	var title := "Quit game"
	var message := "Your framed clipping will stay in the den."
	var accept: Callable = quit_requested.emit
	if action == Action.RESTART:
		title = "Restart mission"
		message = "You’ll lose this attempt and start the same route again."
		accept = restart_requested.emit
	elif action == Action.LEAVE:
		title = "Leave mission"
		message = "You’ll lose this attempt and return to the mission board."
		accept = board_requested.emit
	_heading("LINDEN CITY    /    1960–1972" if action == Action.QUIT else "FIELD NOTES    /    PAUSED", title + "?")
	_copy(message)
	var row := _actions(_body)
	_button("Cancel", cancel_requested.emit, row).grab_focus()
	_button(title, accept, row)


func show_controls() -> void:
	_stationery(_wall(), 862)
	_body.add_theme_constant_override("separation", 5)
	_heading("FIELD NOTES    /    LINDEN CITY", "Controls", 35)
	control_sheet = ControlSheet.new()
	_body.add_child(control_sheet)
	control_sheet.build(self)


func show_accessibility(paused: bool) -> void:
	_stationery(_wall(), 878)
	var title := _heading("IN THE FIELD    /    OPTIONS" if paused else "LEDGER    /    OPTIONS", "Display & accessibility")
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 48)
	_body.add_child(columns)
	var controls := VBoxContainer.new()
	controls.add_theme_constant_override("separation", 5)
	columns.add_child(controls)
	var key := IndicatorKey.new()
	key.preferences = preferences
	key.custom_minimum_size = Vector2(263, 378)
	var legend := PanelContainer.new()
	legend.add_theme_stylebox_override("panel", _style(Color("#23382e"), Color("#866032"), 12))
	columns.add_child(legend)
	legend.add_child(key)
	var scales := PackedStringArray(["75%", "100%", "125%", "150%", "200%"])
	var toggle := PackedStringArray(["Off", "On"])
	_choice(controls, "debug_display", "Debug display", toggle, key).grab_focus()
	var preview := FieldStatus.new()
	title.add_child(preview)
	preview.configure(1.0, false, preferences.values.hud_style)
	preview.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_KEEP_SIZE)
	preview.position.x -= 128
	var style := _choice(controls, "hud_style", "HUD style", Prefs.STYLE_NAMES, key)
	style.item_selected.connect(func(index):
		preview.style = index
		preview.queue_redraw()
	)
	_choice(controls, "toggle_crouch", "Crouch  /  Shift", ["Hold", "Toggle"], key)
	_choice(controls, "toggle_sprint", "Sprint  /  Space", ["Hold", "Toggle"], key)
	_choice(controls, "audio_alerts", "Audio alerts", toggle, key)
	_choice(controls, "mode", "NPC indicators", ["All reactions", "Alerts only", "Off"], key)
	_choice(controls, "size", "Icon and text size", scales, key)
	_choice(controls, "distance", "Viewing distance", scales, key)
	_choice(controls, "duration", "Smile and relief duration", scales, key)
	_choice(controls, "limit", "Maximum visible", ["1", "3", "5", "8", "12"], key)
	_choice(controls, "group", "Group crowds", toggle, key)
	_choice(controls, "labels", "Icon labels", toggle, key)
	_choice(controls, "names", "Character names", toggle, key)
	_copy("The eye opens when someone is watching. A countdown warns you when security is close enough to catch you. An exclamation mark means evidence was recorded. Debug display restores the full panels.")
	_button("Done", settings_closed.emit)


func _choice(parent: Container, id: String, title: String, options: PackedStringArray, key: Control) -> OptionButton:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var label := _add_label(row, title, 17, Paper.INK, Paper.TYPE)
	label.custom_minimum_size.x = 258
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var choice := OptionButton.new()
	choice.name = id
	choice.custom_minimum_size = Vector2(178, 35)
	_button_ink(choice, 16)
	choice.add_theme_color_override("icon_normal_color", Paper.INK)
	choice.add_theme_constant_override("modulate_arrow", 1)
	var popup := choice.get_popup()
	popup.add_theme_stylebox_override("panel", _style(Paper.STOCK, Paper.INK, 6))
	popup.add_theme_stylebox_override("hover", _style(Paper.RED, Paper.RED, 4))
	popup.add_theme_color_override("font_color", Paper.INK)
	popup.add_theme_font_override("font", Paper.TYPE)

	for option in options:
		choice.add_item(option)
	choice.select(preferences.values[id])
	choice.item_selected.connect(func(index):
		preferences.values[id] = index
		key.queue_redraw()
	)
	row.add_child(choice)
	return choice


func show_debrief(mission: Mission) -> void:
	_stack()
	if _issue == null or _issue.mission_id != mission.get_instance_id():
		_issue = Gazette.new(mission, _issue.headline if _issue != null else "")
	elif _issue.locale != TranslationServer.get_locale():
		_issue = Gazette.new(mission, "", _issue.seed_used, TranslationServer.get_locale(), _issue.omitted_index)
	var copy := _issue.copy.text
	_frame(_body, Clipping.printed(_issue), ISSUE_WIDTH)
	var slip := Paper.new(Paper.Kind.SLIP, ISSUE_WIDTH)
	_body.add_child(slip)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 6)
	slip.add_child(_body)

	# Keep the player's private record and controls off the printed page.
	var result: String = copy.ghost if mission.ghost_eligible() else copy.recovery
	if mission.clean and mission.clean.no_trace():
		result = "No trace"
	if mission.window_caught:
		result = copy.caught
	elif not mission.caught_by.is_empty():
		result = copy.stopped.format({"guard": _issue.copy.source(mission.caught_by)})
	var facts := PackedStringArray([result, _clock(mission.elapsed), copy["route_" + str(mission.route)]])
	if mission.job == Mission.Job.MAPLEWOOD and not mission.attempt_lost():
		facts.append(copy.keepsakes)
	if mission.job == Mission.Job.MUSEUM and not mission.attempt_lost():
		facts.append(_issue.museum_result(mission))
	if mission.job == Mission.Job.GALLERY:
		facts.append(copy.triggered if mission.sensor_triggered else copy.quiet)
	if mission.optional_secured and not mission.attempt_lost():
		facts.append(copy.ledger)
	var record := _add_label(_body, "   /   ".join(facts), 17, Paper.INK, Paper.TYPE)
	record.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not mission.notice.is_empty():
		var notice := _add_label(_body, copy.notice + "   /   " + _issue.notice_text(mission), 16, Paper.RED, Paper.TYPE)
		notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not mission.attempt_lost():
		var memory := "memory_" + str(mission.route) if mission.job in [Mission.Job.COLLEGE, Mission.Job.MUSEUM, Mission.Job.BANK] else "memory"
		_sheet_note(_body, copy[memory])
	elif not mission.caught_by.is_empty():
		_sheet_note(_body, copy.escape_tip)
	var actions := _actions(_body)
	_button(copy.replay, restart_requested.emit, actions).grab_focus()
	_button(copy.board, board_requested.emit, actions)
	if not mission.attempt_lost():
		var last: bool = mission.job == Ledger.ORDER.back()
		_button(copy.finale if last else copy.next_chapter, next_chapter_requested.emit, actions)


func _frame(parent: Container, article: Dictionary, width: int) -> Paper:
	var frame := Paper.new(Paper.Kind.FRAME, width)
	frame.name = "FramedGazette"
	parent.add_child(frame)
	var page := VBoxContainer.new()
	var full := width == ISSUE_WIDTH
	page.add_theme_constant_override("separation", 6 if full else 5)
	frame.add_child(page)
	var title := _add_label(page, article.masthead, 68 if full else 53, Paper.INK, Paper.BLACKLETTER)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rule(page, 3)
	var edition := HBoxContainer.new()
	page.add_child(edition)
	_add_label(edition, article.section, 16 if full else 14, Paper.RED, Paper.TYPE)
	var imprint := _add_label(edition, article.edition, 16 if full else 14, Paper.INK, Paper.TYPE)
	imprint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	imprint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_rule(page, 1)
	var px := 38 if full else 32
	var measure := width - 2 * Paper.FRAME_INSET
	while px > (30 if full else 26) and _headline_face.get_string_size(article.headline, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > measure:
		px -= 1
	var headline := _add_label(page, _balance(article.headline, measure, px), px, Paper.INK, _headline_face)
	headline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	headline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rule(page, 1)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 14)
	page.add_child(columns)
	if article.account.is_empty():
		var illustration := TextureRect.new()
		illustration.texture = ENGRAVING
		illustration.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		illustration.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		illustration.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		illustration.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		illustration.custom_minimum_size.y = 216 if full else 156
		var ink := CanvasItemMaterial.new()
		ink.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
		illustration.material = ink
		columns.add_child(illustration)
		_rule(columns, 1)
		_column(columns, article.lead, 24 if full else 19)
	else:
		_column(columns, article.lead, 20 if full else 18)
		_rule(columns, 1)
		_column(columns, article.account, 20 if full else 18)
	_rule(page, 2)
	return frame


# Newspaper decks read better with two even lines than a single trailing word.
# The break is local to this frame and never enters the saved edition.
func _balance(title: String, width: int, px: int) -> String:
	if _headline_face.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x <= width:
		return title
	var best := title
	var difference := INF
	for i in title.length():
		if title[i] != " ":
			continue
		var first := title.left(i)
		var second := title.substr(i + 1)
		var a := _headline_face.get_string_size(first, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var b := _headline_face.get_string_size(second, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		if maxf(a, b) <= width and absf(a - b) < difference:
			best = first + "\n" + second
			difference = absf(a - b)
	return best


func _column(row: HBoxContainer, text: String, px: int) -> void:
	var column := _add_label(row, text, px, Paper.INK, Paper.ROMAN)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	column.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_theme_constant_override("line_spacing", 0)


func _rule(parent: Container, thickness: float) -> void:
	var line := ColorRect.new()
	line.color = INK
	line.custom_minimum_size = Vector2(thickness, thickness)
	parent.add_child(line)


func _wall() -> CenterContainer:
	_reset()
	var wall := TextureRect.new()
	wall.texture = WALL
	wall.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wall.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(wall)
	wall.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Longer translations can scroll without reducing print to fit.
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_screen.add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	return center


func _stack() -> void:
	var center := _wall()
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 14)
	center.add_child(_body)


func _stationery(parent: Container, width: int) -> void:
	var panel := Paper.new(Paper.Kind.INDEX, width)
	parent.add_child(panel)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 8)
	panel.add_child(_body)


func _heading(eyebrow: String, title: String, px := 40) -> Label:
	_add_label(_body, eyebrow, 16, Paper.RED, Paper.TYPE)
	var line := _actions(_body)
	var heading := _add_label(line, title, px, FOREST, _title_face)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var mark := _picture(KEY_MARK, Vector2(81, 36))
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(mark)
	_rule(_body, 2)
	return heading


func _copy(text: String) -> void:
	var label := _add_label(_body, text, 19, Paper.INK, Paper.ROMAN)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _actions(parent: Container) -> HBoxContainer:
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	parent.add_child(actions)
	return actions


func _slip_actions(parent: Container, width := 360) -> HBoxContainer:
	var panel := Paper.new(Paper.Kind.SLIP, width)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	parent.add_child(panel)
	return _actions(panel)


func _button_ink(button: Button, px: int) -> void:
	button.add_theme_font_override("font", Paper.TYPE)
	button.add_theme_font_size_override("font_size", px)
	button.add_theme_color_override("font_color", Paper.INK)
	for state in ["hover", "pressed", "hover_pressed", "focus"]:
		button.add_theme_color_override("font_" + state + "_color", Paper.STOCK)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var normal := _style(Color("#71401d09"), Color("#825c3470"), 7)
	normal.set_border_width_all(0)
	normal.border_width_bottom = 1
	button.add_theme_stylebox_override("normal", normal)
	for state in ["hover", "pressed", "focus"]:
		var fill: Color = {"hover": Paper.RED, "focus": FOREST, "pressed": Paper.INK}[state]
		var selected := _style(fill, Color("#ecb653"), 7)
		selected.set_border_width_all(0)
		selected.border_width_left = 5 if state == "focus" else 0
		button.add_theme_stylebox_override(state, selected)


func _button(text: String, callback: Callable, row: BoxContainer = null) -> Button:
	var button := Button.new()
	button.text = text
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 44
	_button_ink(button, 19)
	button.pressed.connect(callback)
	if row != null:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.alignment = HORIZONTAL_ALIGNMENT_CENTER
		row.add_child(button)
	else:
		_body.add_child(button)
	return button


func _corner_panel(preset: int, offset: Vector2, width: float, grow_up := false) -> VBoxContainer:
	var panel := PanelContainer.new()
	indicators.panels.append(panel)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _style(Color(0.07, 0.12, 0.13, 0.94), Color("#566252"), 12))
	panel.custom_minimum_size.x = width
	_screen.add_child(panel)
	panel.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE)
	panel.offset_left = offset.x
	panel.offset_right = offset.x + width
	panel.offset_top = offset.y
	panel.offset_bottom = offset.y
	if grow_up:
		panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var content := VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", 6)
	panel.add_child(content)
	return content


func _reset() -> void:
	control_sheet = null
	_waypoints = null
	_slip = null
	_status = null
	indicators = null
	if is_instance_valid(_screen):
		remove_child(_screen)
		_screen.queue_free()
	_screen = Control.new()
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_screen)
	_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _add_label(parent: Container, text: String, size: int, color: Color, font: Font = null) -> Label:
	var label := _label(text, size, color, font)
	parent.add_child(label)
	return label


func _label(text: String, size: int, color: Color, font: Font = null) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	if font != null:
		label.add_theme_font_override("font", font)
	return label


func _style(fill: Color, border: Color, padding: float) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(1)
	box.set_content_margin_all(padding)
	return box


func _clock(seconds: float) -> String:
	var whole := int(seconds)
	return "%02d:%02d" % [whole / 60, whole % 60]
