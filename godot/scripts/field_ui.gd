class_name LedgerFieldUI
extends CanvasLayer

const Mission := preload("res://scripts/mission.gd")

const Gazette := preload("res://scripts/gazette.gd")
const FieldStatus := preload("res://scripts/indicators/field_status.gd")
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
signal clipping_requested

const Paper := preload("res://scripts/den_paper.gd")
const Clipping := preload("res://scripts/clipping.gd")
const ISSUE_WIDTH := 940
const WALL := preload("res://assets/den/wall.png")
const ENGRAVING := preload("res://assets/den/engraving.png")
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
var _selected := 0
var preferences := Prefs.new()
var indicators: Indicators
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
	_kept = Clipping.load_saved(clipping_path)
	_mono.font_names = PackedStringArray(["DejaVu Sans Mono", "Menlo", "Consolas"])
	_serif.font_names = PackedStringArray(["Georgia", "DejaVu Serif", "Times New Roman"])


func _on_wall() -> Dictionary:
	return _kept if not _kept.is_empty() else Clipping.preview(TranslationServer.get_locale())


func keep_issue() -> void:
	_kept = Clipping.printed(_issue)
	if Clipping.save(_kept, clipping_path) != OK:
		push_warning("Could not save the framed Gazette for the next session")


func show_board(returning_from_clipping := false) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 38)
	_wall().add_child(row)
	var mount := MarginContainer.new()
	mount.add_theme_constant_override("margin_bottom", 64)
	mount.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(mount)
	var frame := _frame(mount, _on_wall(), 610)
	# The picture is also a pointer shortcut for the keyboard's Read action.
	for child in frame.find_children("*", "Control", true, false):
		child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	frame.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			frame.accept_event()
			clipping_requested.emit()
	)
	_stationery(row, 416)
	_heading("LINDEN CITY    /    AUTUMN 1972", "The Quiet Ledger")
	for job in Mission.Job.values():
		var entry := _button("%02d    %s" % [job + 1, Mission.TITLES[job]], mission_chosen.emit.bind(job))
		if job == _selected:
			entry.grab_focus()
	_rule(_body, 2)
	var labels: Dictionary = Gazette.Copy.for_job(_selected, TranslationServer.get_locale()).text
	var read := _button(labels.read, clipping_requested.emit)
	if returning_from_clipping:
		read.grab_focus()
	_options_button()


func show_clipping() -> void:
	_stack()
	_frame(_body, _on_wall(), ISSUE_WIDTH)
	var labels: Dictionary = Gazette.Copy.for_job(_selected, TranslationServer.get_locale()).text
	var row := _slip_actions(_body)
	_button(labels.back, board_requested.emit, row).grab_focus()


func show_briefing(job: Mission.Job) -> void:
	_selected = job
	_stationery(_wall(), 720)
	_heading("JOB NO. %02d     /     LINDEN CITY" % (job + 1), Mission.TITLES[job])
	_copy(Mission.BRIEFINGS[job])
	for entry in range(2):
		var route_button := _button(Mission.ROUTES[job][entry], route_chosen.emit.bind(entry))
		_copy(Mission.ROUTE_NOTES[job][entry])
		if entry == 0:
			route_button.grab_focus()
	_rule(_body, 1)
	var actions := _actions(_body)
	_button("Mission board", board_requested.emit, actions)
	_options_button(actions)


func _options_button(row: HBoxContainer = null) -> void:
	_options = _button("Options & accessibility", accessibility_requested.emit, row)


func restore_options_focus() -> void:
	_options.grab_focus()


func show_hud(mission: Mission) -> void:
	_reset()
	indicators = Indicators.new()
	indicators.mission = mission
	indicators.preferences = preferences
	_screen.add_child(indicators)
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
	var movement := "WASD Walk   Space Run"
	var controls := _add_label(footer, movement + "   Shift Crouch   Hold Q Aim   Tab Inventory   Esc Pause", 13, MUTED, _mono)
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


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
		if mission.job == Mission.Job.MAPLEWOOD and mission.maplewood.listing_collected:
			_objective.text += "\n" + mission.maplewood.listing_hint()
	if _slip != null:
		_slip.show_change(_change_title, _change_text, _change_until - mission.elapsed)


func update_hud(mission: Mission) -> void:
	var debug: bool = preferences.values.debug_display == 1
	var held := Input.is_action_pressed("inventory")
	_update_notes(mission, debug or held)
	if debug:
		_update_debug(mission)
		return
	_status.update(mission)
	if held:
		_objective.text += "\n" + FieldStatus.TITLES[_status.sight]
		_objective.text += "   /   " + ("Evidence recorded" if _status.evidence else "Clean")
		if mission.job == Mission.Job.MUSEUM:
			_objective.text += "\n" + mission.museum.readout()
		if not mission.group_status().is_empty():
			_objective.text += "\n" + mission.group_status()
	_prompt.text = mission.prompt
	_prompt.visible = not _prompt.text.is_empty()
	_context.text = _context_text(mission, held)
	_context.visible = not _context.text.is_empty()


func _context_text(mission: Mission, held: bool) -> String:
	var restricted := false
	match mission.job:
		Mission.Job.MAPLEWOOD:
			restricted = mission.maplewood.restricted(mission.player.position)
		Mission.Job.COLLEGE:
			restricted = mission.college.restricted(mission.player.position)
		Mission.Job.MUSEUM:
			restricted = mission.museum.restricted(mission.player.position)
		Mission.Job.CONSERVATORY:
			restricted = mission.is_staff_area()
	if restricted and not _restricted:
		_warning_until = mission.elapsed + 2.5
	_restricted = restricted
	if mission.job == Mission.Job.CONSERVATORY and not mission.primary_secured:
		var timers := PackedStringArray()
		if mission.case_release_remaining() > 0:
			timers.append("Latch open  %ds" % mission.case_release_remaining())
		if mission.tray_hold_remaining() > 0:
			timers.append("Tray isolated  %ds" % mission.tray_hold_remaining())
		if not timers.is_empty():
			return "   ·   ".join(timers)
	if restricted and (mission.elapsed < _warning_until or held):
		return "Restricted area"
	return ""


func _goal(mission: Mission) -> String:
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
	return goal


func _update_debug(mission: Mission) -> void:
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
	var group_status := mission.group_status()
	if not group_status.is_empty():
		state += "\n" + group_status
	_readout.text = state + "\nTime   %s" % _clock(mission.elapsed)
	_events.text = "\n".join(mission.events)
	_prompt.text = "Mouse look   /   E interact" if mission.prompt.is_empty() else mission.prompt


func show_pause() -> void:
	_stationery(_wall(), 580)
	_heading("FIELD NOTES     /     %02d" % (_selected + 1), "Paused")
	_copy("WASD to walk, Space to run, Shift to crouch. E interacts. Hold Q to aim a coin, release to throw or right-click to cancel. Hold Tab for notes.")
	_button("Resume", resume_requested.emit).grab_focus()
	_options_button()
	_button("Restart mission", restart_requested.emit)
	_button("Leave mission", board_requested.emit)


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
	preview.position.x -= 110
	var style := _choice(controls, "hud_style", "HUD style", Prefs.STYLE_NAMES, key)
	style.item_selected.connect(func(index):
		preview.style = index
		preview.queue_redraw()
	)
	_choice(controls, "mode", "NPC indicators", ["All reactions", "Alerts only", "Off"], key)
	_choice(controls, "size", "Icon and text size", scales, key)
	_choice(controls, "distance", "Viewing distance", scales, key)
	_choice(controls, "duration", "Smile and relief duration", scales, key)
	_choice(controls, "limit", "Maximum visible", ["1", "3", "5", "8", "12"], key)
	_choice(controls, "group", "Group crowds", toggle, key)
	_choice(controls, "labels", "Icon labels", toggle, key)
	_choice(controls, "names", "Character names", toggle, key)
	_copy("The eye opens when a guard watches you. An exclamation mark on the report means a witness or sensor recorded you. Debug display restores the full panels.")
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
	if mission.window_caught:
		result = copy.caught
	var facts := PackedStringArray([result, _clock(mission.elapsed), copy["route_" + str(mission.route)]])
	if mission.job == Mission.Job.MAPLEWOOD:
		facts.append(copy.survey)
	if mission.job == Mission.Job.MUSEUM:
		facts.append(_issue.museum_result(mission))
	if mission.job == Mission.Job.GALLERY:
		facts.append(copy.triggered if mission.sensor_triggered else copy.quiet)
	if mission.optional_secured:
		facts.append(copy.ledger)
	var record := _add_label(_body, "   /   ".join(facts), 17, Paper.INK, Paper.TYPE)
	record.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not mission.notice.is_empty():
		var notice := _add_label(_body, copy.notice + "   /   " + _issue.notice_text(mission), 16, Paper.RED, Paper.TYPE)
		notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var actions := _actions(_body)
	_button(copy.replay, restart_requested.emit, actions).grab_focus()
	_button(copy.board, board_requested.emit, actions)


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


func _heading(eyebrow: String, title: String) -> Label:
	_add_label(_body, eyebrow, 16, Paper.RED, Paper.TYPE)
	var heading := _add_label(_body, title, 40, Paper.INK, _title_face)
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


func _slip_actions(parent: Container) -> HBoxContainer:
	var panel := Paper.new(Paper.Kind.SLIP, 360)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	parent.add_child(panel)
	return _actions(panel)


func _button_ink(button: Button, px: int) -> void:
	button.add_theme_font_override("font", Paper.TYPE)
	button.add_theme_font_size_override("font_size", px)
	button.add_theme_color_override("font_color", Paper.INK)
	for state in ["hover", "pressed", "hover_pressed", "focus"]:
		button.add_theme_color_override("font_" + state + "_color", Paper.STOCK)
	var normal := _style(Color("#71401d0c"), Color("#825c3455"), 7)
	normal.set_border_width_all(0)
	normal.border_width_bottom = 1
	button.add_theme_stylebox_override("normal", normal)
	for state in ["hover", "pressed", "focus"]:
		var selected := _style(Paper.RED if state != "pressed" else Paper.INK, Color("#ecb653"), 7)
		selected.set_border_width_all(0)
		selected.border_width_left = 5 if state == "focus" else 0
		button.add_theme_stylebox_override(state, selected)


func _button(text: String, callback: Callable, row: HBoxContainer = null) -> Button:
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
