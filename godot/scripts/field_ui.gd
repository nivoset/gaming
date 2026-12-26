class_name LedgerFieldUI
extends CanvasLayer

const Mission := preload("res://scripts/mission.gd")

const Indicators := preload("res://scripts/indicators/overlay.gd")
const IndicatorKey := preload("res://scripts/indicators/key.gd")
const Prefs := preload("res://scripts/indicators/preferences.gd")

signal mission_chosen(job: Mission.Job)
signal route_chosen(route: int)
signal board_requested
signal resume_requested
signal restart_requested
signal accessibility_requested
signal settings_closed

const INK := Color("#161e20")
const PANEL := Color("#202b2c")
const PAPER := Color("#eee5cb")
const MUTED := Color("#bcc5b8")
const GOLD := Color("#e7bc75")

var preferences := Prefs.new()
var indicators: Indicators
var _screen: Control
var _body: VBoxContainer
var _objective: Label
var _readout: Label
var _events: Label
var _prompt: Label
var _mono := SystemFont.new()
var _serif := SystemFont.new()


func _ready() -> void:
	preferences.load_from()
	_mono.font_names = PackedStringArray(["DejaVu Sans Mono", "Menlo", "Consolas"])
	_serif.font_names = PackedStringArray(["Georgia", "DejaVu Serif", "Times New Roman"])


func show_board() -> void:
	_overlay(false)
	_heading("MISSION BOARD", "The Quiet Ledger")
	_copy("A cat-burglar field trial")
	_button("Brief the Museum Gallery", mission_chosen.emit.bind(Mission.Job.GALLERY)).grab_focus()
	_button("Brief the Conservatory", mission_chosen.emit.bind(Mission.Job.CONSERVATORY))
	_button("Scout Maplewood Crescent", mission_chosen.emit.bind(Mission.Job.MAPLEWOOD))
	_button("Brief Bellwether College", mission_chosen.emit.bind(Mission.Job.COLLEGE))
	_button("Explore Linden City Museum", mission_chosen.emit.bind(Mission.Job.MUSEUM))
	_button("Accessibility", accessibility_requested.emit)


func show_briefing(job: Mission.Job) -> void:
	_overlay(false)
	_heading("JOB BRIEFING", Mission.TITLES[job])
	_copy(Mission.BRIEFINGS[job])
	for entry in range(2):
		var route_button := _button(Mission.ROUTES[job][entry], route_chosen.emit.bind(entry))
		_copy(Mission.ROUTE_NOTES[job][entry])
		if entry == 0:
			route_button.grab_focus()
	_button("Back to mission board", board_requested.emit)
	_button("Accessibility", accessibility_requested.emit)


func show_hud(mission: Mission) -> void:
	_reset()
	indicators = Indicators.new()
	indicators.mission = mission
	indicators.preferences = preferences
	_screen.add_child(indicators)
	var notes := _corner_panel(Control.PRESET_TOP_LEFT, Vector2(24, 24), 334.0)
	_add_label(notes, Mission.TITLES[mission.job], 20, GOLD)
	_objective = _add_label(notes, "", 16, PAPER)
	_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
	var movement := "WASD Walk   Space Run"
	var controls := _add_label(footer, movement + "   Shift Crouch   Q Coin   Tab Inventory   Esc Pause", 13, MUTED, _mono)
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	update_hud(mission)


func update_hud(mission: Mission) -> void:
	var goal: String = Mission.TARGETS[mission.job]
	if mission.job == Mission.Job.MUSEUM:
		goal = mission.museum.objective_text()
	elif mission.job == Mission.Job.COLLEGE:
		goal = mission.college.objective_text()
	elif mission.job == Mission.Job.MAPLEWOOD:
		var visited := mission.maplewood.visited
		goal = "Return to Arthur’s Market" if mission.primary_secured else "Scout the upper floors   %d / 3" % visited.size()
		for house: String in Mission.Maplewood.UPSTAIRS:
			goal += "\n%s %s" % ["✓" if house in visited else "○", house]
	elif mission.primary_secured:
		goal += " secured"
	else:
		goal = "Recover the " + goal
	_objective.text = goal + "\n" + mission.tools_text()
	var state := "No confirmed notice" if mission.notice.is_empty() else "NOTICE CONFIRMED"
	if mission.job == Mission.Job.MUSEUM:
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
	_readout.text = state + "\nTime   %s" % _clock(mission.elapsed)
	_events.text = "\n".join(mission.events)
	_prompt.text = "Mouse look   /   E interact" if mission.prompt.is_empty() else mission.prompt


func show_pause() -> void:
	_overlay(true)
	_heading("IN THE FIELD", "Paused")
	_button("Resume", resume_requested.emit).grab_focus()
	_button("Accessibility", accessibility_requested.emit)
	_button("Restart mission", restart_requested.emit)
	_button("Leave mission", board_requested.emit)


func show_accessibility(paused: bool) -> void:
	_overlay(paused)
	_heading("ACCESSIBILITY", "Character indicators")
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 48)
	_body.add_child(columns)
	var controls := VBoxContainer.new()
	controls.add_theme_constant_override("separation", 10)
	columns.add_child(controls)
	var key := IndicatorKey.new()
	key.preferences = preferences
	key.custom_minimum_size = Vector2(263, 378)
	columns.add_child(key)
	var scales := PackedStringArray(["75%", "100%", "125%", "150%", "200%"])
	var toggle := PackedStringArray(["Off", "On"])
	_choice(controls, "mode", "Show indicators", ["All reactions", "Alerts only", "Off"], key).grab_focus()
	_choice(controls, "size", "Icon and text size", scales, key)
	_choice(controls, "distance", "Viewing distance", scales, key)
	_choice(controls, "duration", "Smile and relief duration", scales, key)
	_choice(controls, "limit", "Maximum visible", ["1", "3", "5", "8", "12"], key)
	_choice(controls, "group", "Group crowds", toggle, key)
	_choice(controls, "labels", "Reaction labels", toggle, key)
	_choice(controls, "names", "Character names", toggle, key)
	_copy("Calm characters have no icon. Choose Alerts only to hide friendly reactions and relief. Viewing distance has no effect on who can detect you.")
	_button("Done", settings_closed.emit)


func _choice(parent: Container, id: String, title: String, options: PackedStringArray, key: Control) -> OptionButton:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var label := _add_label(row, title, 17, PAPER)
	label.custom_minimum_size.x = 236
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var choice := OptionButton.new()
	choice.name = id
	choice.custom_minimum_size = Vector2(178, 38)
	choice.add_theme_font_size_override("font_size", 16)
	choice.add_theme_color_override("font_color", PAPER)
	choice.add_theme_stylebox_override("normal", _style(Color("#273536"), Color("#65776d"), 7))
	choice.add_theme_stylebox_override("hover", _style(Color("#35463f"), GOLD, 7))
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
	_overlay(true)
	_heading("JOB DEBRIEF", "Ghost eligible" if mission.ghost_eligible() else "Recovery")
	_copy(Mission.TITLES[mission.job])
	var result := "Three houses scouted" if mission.job == Mission.Job.MAPLEWOOD else "%s secured" % Mission.TARGETS[mission.job]
	if mission.job == Mission.Job.MUSEUM:
		result = mission.museum.method
	elif mission.job == Mission.Job.COLLEGE:
		result = "Final paper secured" if mission.route == Mission.College.EXAM else "Prank set on stage"
	if mission.window_caught:
		result = "Caught making a window entry"
	_copy("%s   /   %s" % [result, _clock(mission.elapsed)])
	var notice := "No confirmed notice" if mission.notice.is_empty() else "Confirmed notice   " + mission.notice
	_copy(notice)
	if mission.job == Mission.Job.GALLERY:
		_copy("Pressure sensor   " + ("Triggered" if mission.sensor_triggered else "Quiet"))
	if mission.optional_secured:
		_copy("Optional ledger page secured")
	_button("Replay route", restart_requested.emit).grab_focus()
	_button("Mission board", board_requested.emit)


func _overlay(over_mission: bool) -> void:
	_reset()
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.04, 0.07, 0.07, 0.72) if over_mission else INK
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	_screen.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 532
	panel.add_theme_stylebox_override("panel", _style(PANEL, GOLD.darkened(0.46), 30))
	center.add_child(panel)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 12)
	panel.add_child(_body)


func _heading(eyebrow: String, title: String) -> void:
	_add_label(_body, eyebrow, 14, GOLD, _mono)
	_add_label(_body, title, 41, PAPER, _serif)
	var rule := ColorRect.new()
	rule.color = GOLD.darkened(0.35)
	rule.custom_minimum_size.y = 1
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body.add_child(rule)


func _copy(text: String) -> void:
	var label := _add_label(_body, text, 17, MUTED)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _button(text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 48
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", PAPER)
	button.add_theme_color_override("font_hover_color", PAPER)
	button.add_theme_color_override("font_pressed_color", PAPER)
	button.add_theme_stylebox_override("normal", _style(Color("#273536"), Color("#4d6058"), 13))
	button.add_theme_stylebox_override("hover", _style(Color("#32423e"), GOLD, 13))
	button.add_theme_stylebox_override("pressed", _style(Color("#3d483a"), GOLD, 13))
	var focus := _style(Color.TRANSPARENT, GOLD, 13)
	focus.draw_center = false
	button.add_theme_stylebox_override("focus", focus)
	button.pressed.connect(callback)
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
