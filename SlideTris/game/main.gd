extends Control

const Rules = preload("res://game/rules.gd")
const Storage = preload("res://game/storage.gd")
const Soundtrack = preload("res://game/soundtrack.gd")
const Board = preload("res://game/board.gd")
const TouchExplorer = preload("res://game/touch_explorer.gd")
const Speech = preload("res://game/spoken_phrases.gd")
const REGULAR = preload("res://assets/OpenSans-Regular.ttf")
const APP_MARK = preload("res://icon.svg")
const SETTINGS_ICON = preload("res://assets/settings.png")
const BOLD = preload("res://assets/OpenSans-Bold.ttf")
const TEXT = Color("#f0f4fb")
const MUTED = Color("#afc0d3")
const ACCENT = Color("#c2c9ff")
const SCRIM = Color("#090f20")
const INK = Color("#12243b")
const PANEL = Color("#202f46")
const BORDER = Color("#425875")
const DIRECTIONS = [Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN, Vector2i.RIGHT]
const EFFECTS_BUS = "SlideTris Effects"
const EFFECT_LEVELS = {"slide": -15.0, "place": -10.0, "clear": -3.0}
const NAMES = ["Left", "Up", "Down", "Right"]

var store := Storage.new()
var explorer := TouchExplorer.new()
var run: Dictionary
var board: Control
var preview: Control
var status_line: Label
var mode_label: Label
var score_button: Button
var settings_button: Button
var info_button: Button
var next_button: Button
var direction_buttons: Array[Button] = []
var result_button: Button
var dim: ColorRect
var help_layer: Control
var swipe_hint: Panel
var rotate_hint: Panel
var help_board_ring: StyleBoxFlat
var help_preview_ring: StyleBoxFlat
var dialog: Panel
var dialog_scroll: ScrollContainer
var scores_back: Button
var page_style: StyleBoxFlat
var sheet_style: StyleBoxFlat
var dialog_style: StyleBoxFlat
var dialog_content: VBoxContainer
var dialog_kind := ""
var dialog_origins: Array[String] = []
var gameplay_focus: Control
var turn_feedback := ""
var score_side := 10
var reset_side := 10
var locked := false
var inspecting := false
var save_failed := false
var soundtrack: AudioStreamPlayer
var effects := {}
var audio_save_timer: Timer
var audio_settings_dirty := false
var score_reset_message := ""
var volume_sliders: Array[HSlider] = []
var touch_slider: HSlider
var sliding_volume := false
var effects_suspended := false

var touches := {}
var touch_owner := -1
var start := Vector2.ZERO
var touch_target: Button
var swipe_armed := false
var explore_drag := false
var explored_board := false
var scroll_target: ScrollContainer
var scrolled := false
var scroll_remainder := 0.0
var mouse_tracking := false

func _ready() -> void:
	if OS.has_feature("android"):
		_resize_android()
		get_window().size_changed.connect(_resize_android)
	run = store.data.run
	add_child(explorer)
	_create_view()
	soundtrack = Soundtrack.new()
	add_child(soundtrack)
	audio_save_timer = Timer.new()
	audio_save_timer.one_shot = true
	audio_save_timer.wait_time = 0.25
	audio_save_timer.timeout.connect(_flush_audio_settings)
	add_child(audio_save_timer)
	if AudioServer.get_bus_index(EFFECTS_BUS) < 0:
		AudioServer.add_bus(AudioServer.bus_count)
		AudioServer.set_bus_name(AudioServer.bus_count - 1, EFFECTS_BUS)
	for cue in EFFECT_LEVELS:
		var player := AudioStreamPlayer.new()
		player.stream = load("res://assets/sfx/%s.wav" % cue)
		player.bus = EFFECTS_BUS
		add_child(player)
		effects[cue] = player
	explorer.utterance.connect(_duck_for_speech)
	_apply_audio_settings()
	resized.connect(_layout)
	_layout()
	_refresh()
	if run.is_empty():
		_open("home")
	elif run.lost:
		_open("result")
	elif store.data.explore_by_touch:
		explorer.say("Game resumed. " + _next_piece_text())

func _resize_android() -> void:
	var window := get_window()
	var pixels := Vector2(window.size)
	var density := clampf(DisplayServer.screen_get_dpi() / 160.0, 1.0, maxf(1.0, minf(pixels.x, pixels.y) / 320.0))
	var logical_size := Vector2i((pixels / density).round())
	if logical_size.x > 0 and logical_size.y > 0 and logical_size != window.content_scale_size:
		window.content_scale_size = logical_size

func _create_view() -> void:
	settings_button = _button("", func(): _open("settings"))
	settings_button.icon = SETTINGS_ICON
	settings_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	settings_button.accessibility_name = "Settings"
	settings_button.tooltip_text = "Settings"
	add_child(settings_button)
	info_button = _button("i", func(): _open("help"), false, true)
	info_button.accessibility_name = "How to play"
	info_button.tooltip_text = "How to play"
	info_button.add_theme_font_size_override("font_size", 22)
	add_child(info_button)
	mode_label = _label("", 14, MUTED)
	add_child(mode_label)
	score_button = _button("", _show_scores, false, true)
	score_button.tooltip_text = "High scores"
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var style := score_button.get_theme_stylebox(state)
		style.content_margin_left = 8
		style.content_margin_right = 8
	score_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	add_child(score_button)
	board = Board.new()
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(board)
	next_button = _button("", _rotate)
	next_button.accessibility_name = "Rotate next piece"
	next_button.add_theme_stylebox_override("normal", _style(Color("#242e44"), Color("#687598")))
	next_button.add_theme_stylebox_override("hover", _style(Color("#303b55"), ACCENT))
	next_button.add_theme_stylebox_override("pressed", _style(Color("#1b2438"), ACCENT))
	add_child(next_button)
	preview = Board.new()
	preview.preview = true
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	next_button.add_child(preview)
	for index in DIRECTIONS.size():
		var direction: Vector2i = DIRECTIONS[index]
		var button := _button(NAMES[index], _turn.bind(direction), false, true)
		button.add_theme_font_size_override("font_size", 14)
		button.accessibility_name = Speech.direction_label(NAMES[index])
		direction_buttons.append(button)
		add_child(button)
	status_line = _label("", 14, MUTED)
	status_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(status_line)
	result_button = _button("Result", func(): _open("result"))
	result_button.accessibility_name = "Return to result"
	add_child(result_button)
	dim = ColorRect.new()
	dim.color = Color(SCRIM, 0.78)
	add_child(dim)
	dialog = Panel.new()
	dialog_style = _style(PANEL, BORDER, 20)
	sheet_style = _style(PANEL, BORDER, 0)
	sheet_style.corner_radius_top_left = 24
	sheet_style.corner_radius_top_right = 24
	sheet_style.border_width_bottom = 0
	page_style = _style(Color("#101b2c"), Color.TRANSPARENT, 0)
	add_child(dialog)
	dialog_scroll = ScrollContainer.new()
	dialog_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dialog_scroll.follow_focus = true
	dialog.add_child(dialog_scroll)
	scores_back = _button("Back", _back)
	dialog.add_child(scores_back)
	help_layer = Control.new()
	help_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	help_layer.draw.connect(_draw_help)
	add_child(help_layer)
	help_board_ring = _style(Color.TRANSPARENT, Color(ACCENT, 0.65), 12)
	help_board_ring.set_border_width_all(2)
	help_preview_ring = _style(Color.TRANSPARENT, ACCENT)
	help_preview_ring.set_border_width_all(2)
	swipe_hint = _help_hint("Swipe here to move, or turn on buttons in Settings.")
	rotate_hint = _help_hint("Click here to rotate before placement.")
	help_layer.hide()

func _style(fill: Color, edge: Color, radius := 10) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 12
	style.content_margin_right = 12
	return style

func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_override("font", BOLD if font_size >= 22 else REGULAR)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _button(value: String, action: Callable, accent := false, quiet := false) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 48
	var fill := ACCENT if accent else (Color("#142034") if quiet else PANEL)
	var color := INK if accent else TEXT
	var edge := ACCENT if accent else (Color("#303f56") if quiet else BORDER)
	button.add_theme_stylebox_override("normal", _style(fill, edge))
	button.add_theme_stylebox_override("hover", _style(fill.lightened(0.08), ACCENT))
	button.add_theme_stylebox_override("pressed", _style(fill.darkened(0.14), ACCENT))
	button.add_theme_stylebox_override("disabled", _style(Color("#192638"), Color("#2e415b")))
	var focus := _style(Color.TRANSPARENT, ACCENT)
	focus.set_border_width_all(2)
	button.add_theme_stylebox_override("focus", focus)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, color)
	button.add_theme_color_override("font_disabled_color", MUTED)
	button.add_theme_font_override("font", BOLD)
	button.add_theme_font_size_override("font_size", 15)
	button.pressed.connect(action)
	return button

func _rect(control: Control, x: float, y: float, width: float, height: float) -> void:
	control.position = Vector2(x, y)
	control.size = Vector2(width, height)

func _area() -> Rect2:
	var area := Rect2(Vector2.ZERO, size)
	if OS.has_feature("android"):
		var safe := Rect2(DisplayServer.get_display_safe_area())
		var screen := Vector2(DisplayServer.screen_get_size())
		if screen.x > 0 and screen.y > 0 and safe.has_area():
			area = Rect2(safe.position / screen * size, safe.size / screen * size)
	return area

func _uses_side_rail(area: Rect2) -> bool:
	return area.size.x >= 485 and area.size.x > area.size.y * 1.15

func _directions_visible() -> bool:
	return store.data.direction_buttons or store.data.explore_by_touch

func _layout() -> void:
	_cancel_pointer()
	var area := _area().grow(-16)
	var side_by_side := _uses_side_rail(area)
	var preview_side := 70 if _directions_visible() else 110
	var directions_y := preview_side + 6
	var status_y := (directions_y + 48 if _directions_visible() else preview_side) + 5
	var board_size: float
	var rail_x: float
	var controls_y: float
	var rail_width: float
	var board_x: float
	var board_y: float
	var header_y: float
	if side_by_side:
		board_size = clampf(minf(area.size.y, area.size.x - 256), 120, 560)
		rail_width = minf(360, area.size.x - board_size - 16)
		board_x = area.get_center().x - (board_size + 16 + rail_width) * 0.5
		board_y = area.get_center().y - board_size * 0.5
		rail_x = board_x + board_size + 16
		header_y = area.get_center().y - 101
		controls_y = header_y + 66
	else:
		var footer_height := status_y + 35
		var controls_height := 0 if inspecting else footer_height + 12
		board_size = clampf(minf(area.size.x, area.size.y - 62 - controls_height), 120, 540)
		rail_width = board_size
		board_x = area.get_center().x - board_size * 0.5
		rail_x = board_x
		controls_y = area.end.y - footer_height
		var spare := maxf(0, area.size.y - 62 - controls_height - board_size)
		# On tall phones, spend more of the spare height above the board.
		var top_space := spare * 0.25 if inspecting else maxf(spare * 0.5, spare - 50)
		header_y = area.position.y + top_space
		board_y = header_y + 62
	const SIDE_BUTTON := 48
	const SCORE_WIDTH := 100
	const HEADER_GAP := 6
	var header_end := rail_x + rail_width
	var settings_x := header_end - SIDE_BUTTON
	var info_x := settings_x - HEADER_GAP - SIDE_BUTTON
	var score_x := (header_end - 88 if inspecting else info_x) - HEADER_GAP - SCORE_WIDTH
	_rect(mode_label, rail_x + 1, header_y + 15, score_x - rail_x - HEADER_GAP - 1, 20)
	_rect(score_button, score_x, header_y + 1, SCORE_WIDTH, SIDE_BUTTON)
	_rect(info_button, info_x, header_y + 1, SIDE_BUTTON, SIDE_BUTTON)
	_rect(settings_button, settings_x, header_y + 1, SIDE_BUTTON, SIDE_BUTTON)
	_rect(result_button, header_end - 88, header_y + 1, 88, 48)
	_rect(board, board_x, board_y, board_size, board_size)
	_rect(next_button, rail_x + (rail_width - preview_side) * 0.5, controls_y, preview_side, preview_side)
	const PREVIEW_PADDING := 8
	var inner_side := preview_side - 2 * PREVIEW_PADDING
	_rect(preview, PREVIEW_PADDING, PREVIEW_PADDING, inner_side, inner_side)
	var button_width := (rail_width - 18) / 4
	for index in direction_buttons.size():
		_rect(direction_buttons[index], rail_x + index * (button_width + 6), controls_y + directions_y, button_width, 48)
	_rect(status_line, rail_x + 1, controls_y + status_y, rail_width - 2, 35)
	_rect(dim, 0, 0, size.x, size.y)
	_rect(help_layer, 0, 0, size.x, size.y)
	_layout_dialog()
	_fit_text(score_button, score_button.text, 23, int(score_button.size.x) - 16)
	board.queue_redraw()
	preview.queue_redraw()

func _refresh() -> void:
	var active := not run.is_empty()
	var lost: bool = active and run.lost
	var side: int = run.get("side", 10)
	var playing := active and not lost
	var modal := not dialog_kind.is_empty()
	mode_label.text = "Final board" if inspecting else _mode_name(side)
	mode_label.visible = playing or inspecting
	_display_score(run.get("score", 0))
	score_button.visible = playing or inspecting
	info_button.accessibility_name = "Play exploration instructions" if store.data.explore_by_touch else "How to play"
	info_button.tooltip_text = info_button.accessibility_name
	settings_button.visible = playing
	info_button.visible = playing
	board.visible = active
	board.side = side
	board.pieces = run.get("pieces", [])
	if store.data.explore_by_touch:
		explorer.update_board(board.pieces)
	board.accessibility_description = run.get("summary", "")
	preview.kind = run.get("next", 0)
	preview.pieces = [Rules.oriented(run.next, run.rotation)] if playing else []
	next_button.accessibility_name = "Rotate next piece"
	if playing and store.data.explore_by_touch:
		next_button.accessibility_name += ". " + _next_piece_text()
	next_button.visible = playing
	result_button.visible = inspecting
	for button in [next_button, settings_button, info_button, score_button, result_button] + direction_buttons:
		button.disabled = locked or modal
		button.focus_mode = Control.FOCUS_NONE if modal else Control.FOCUS_ALL
	for button in direction_buttons:
		button.visible = playing and _directions_visible()
	status_line.visible = playing and not modal
	status_line.text = turn_feedback
	status_line.accessibility_name = run.get("summary", "")
	if save_failed and playing:
		status_line.text = "Couldn’t save progress. The next action will retry."
		status_line.accessibility_name = status_line.text
	board.queue_redraw()
	preview.queue_redraw()

func _display_score(score: int) -> void:
	score_button.text = _number(score)
	score_button.accessibility_name = "Score %d. Open high scores." % score
	_fit_text(score_button, score_button.text, 23, int(score_button.size.x) - 16)

func _fit_text(control: Control, value: String, target: int, width: int) -> void:
	var font_size := target
	while font_size > 12 and BOLD.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width:
		font_size -= 1
	control.add_theme_font_size_override("font_size", font_size)

func _mode_name(side: int) -> String:
	return "Classic" if side == 10 else "Wide open"

func _number(value: int) -> String:
	var digits := str(value)
	for index in range(digits.length() - 3, 0, -3):
		digits = digits.insert(index, ",")
	return digits

func _start_run(side: int) -> void:
	store.data.run_order += 1
	run = Rules.new_run(side, store.data.run_order, randi())
	store.data.run = run
	turn_feedback = ""
	inspecting = false
	_persist()
	_close()
	if store.data.explore_by_touch:
		explorer.say("%s board. %s" % [_mode_name(side), _next_piece_text()])

func _next_piece_text() -> String:
	return Speech.next_piece(run.next, run.rotation)

func _rotate() -> void:
	if not _can_play():
		return
	run.rotation = (run.rotation + 1) % 4
	_persist()
	_refresh()
	if store.data.explore_by_touch:
		explorer.say(_next_piece_text())

func _can_play() -> bool:
	return not locked and dialog_kind.is_empty() and not run.is_empty() and not run.lost

func _turn(direction: Vector2i) -> void:
	if not _can_play():
		return
	locked = true
	_cancel_pointer()
	explorer.selected_control = null
	var started: Array = run.pieces.duplicate(true)
	var previous_score: int = run.score
	var outcome := Rules.resolve(run, direction)
	var move: String = NAMES[DIRECTIONS.find(direction)]
	var motion := move if outcome.slides > 0 else "%s · Nothing slid" % move
	var placement := "No room" if run.lost else "NEXT placed"
	var cleared := " · %d cleared" % outcome.lines if outcome.lines > 0 else ""
	run.summary = motion + " · " + placement + cleared
	turn_feedback = ""
	if outcome.lines > 0:
		var lines := "1 line cleared" if outcome.lines == 1 else "%d lines cleared" % outcome.lines
		turn_feedback = "%s  ·  +%s" % [lines, _number(run.score - previous_score)]
	elif outcome.slides == 0 and not run.lost:
		turn_feedback = "Board stayed put. Piece placed."
	if run.lost:
		store.record(run)
	_persist()
	if not store.data.reduced_motion:
		next_button.disabled = true
		score_button.disabled = true
		settings_button.disabled = true
		info_button.disabled = true
		for button in direction_buttons:
			button.disabled = true
		board.pieces = started
		for frame in outcome.frames:
			board.present_frame(frame, not effects_suspended)
			if frame.has("score"):
				_display_score(frame.score)
			_play_effect(frame.cue, frame.get("lines", 0))
			await get_tree().create_timer(frame.time).timeout
	else:
		board.pieces = run.pieces
		if not effects_suspended:
			board.present_reduced_motion(outcome.frames)
		_play_reduced_motion_effect(outcome)
	if store.data.haptics and OS.has_feature("android") and (run.lost or outcome.lines > 0):
		Input.vibrate_handheld(45 if run.lost else 25)
	locked = false
	_refresh()
	if run.lost:
		_open("result")
	if store.data.explore_by_touch:
		var next := "" if run.lost else _next_piece_text()
		explorer.say(Speech.turn(move, outcome, run.score, run.lost, next))

func _duck_for_speech(message: String) -> void:
	if not effects_suspended and DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		soundtrack.duck(12.0, clampf(message.length() / 17.0, 0.75, 12.0))

func _play_reduced_motion_effect(outcome: Dictionary) -> void:
	if outcome.lines > 0:
		_play_effect("clear", outcome.lines)
	elif not run.lost:
		_play_effect("place")
	elif outcome.slides > 0:
		_play_effect("slide")

func _play_effect(cue: String, lines := 0) -> void:
	if cue.is_empty() or not store.data.sound_effects or store.data.effects_volume <= 0.0 or effects_suspended:
		return
	var player: AudioStreamPlayer = effects[cue]
	player.volume_db = EFFECT_LEVELS[cue]
	if cue == "clear":
		effects.slide.stop()
		player.pitch_scale = 0.91 if lines > 1 else 1.0
		if lines > 1:
			player.volume_db += 2.0
		soundtrack.duck(6.0, 0.38 if lines > 1 else 0.34)
	elif cue == "place":
		if effects.clear.playing:
			player.volume_db -= 7.0
		soundtrack.duck(3.0, 0.09)
	player.play()

func _apply_audio_settings() -> void:
	var effects_bus := AudioServer.get_bus_index(EFFECTS_BUS)
	var effects_gain := clampf(store.data.effects_volume, 0.0, 1.0)
	AudioServer.set_bus_volume_db(effects_bus, linear_to_db(maxf(effects_gain, 0.0001)))
	AudioServer.set_bus_mute(effects_bus, not store.data.sound_effects or effects_gain == 0.0)
	soundtrack.configure(store.data.music_enabled, store.data.music_volume, store.data.music_track)

func _flush_audio_settings() -> void:
	if audio_settings_dirty:
		_persist()

func _persist() -> void:
	if is_instance_valid(audio_save_timer):
		audio_save_timer.stop()
	save_failed = store.save() != OK
	if not save_failed:
		audio_settings_dirty = false

func _retry() -> void:
	_persist()
	_open("result")

func _show_scores() -> void:
	score_side = run.get("side", 10)
	_push("scores")

func _change_score_side(side: int) -> void:
	score_side = side
	_open("scores")

func _push(kind: String) -> void:
	dialog_origins.append(dialog_kind)
	_open(kind)

func _open(kind: String) -> void:
	if locked:
		return
	if kind == "help" and store.data.explore_by_touch:
		explorer.say(Speech.EXPLORE_HELP)
		return
	_cancel_pointer()
	explorer.selected_control = null
	board.reset_effects()
	if dialog_kind.is_empty():
		gameplay_focus = get_viewport().gui_get_focus_owner()
	dialog_kind = kind
	volume_sliders.clear()
	if kind == "result":
		inspecting = false
	if is_instance_valid(dialog_content):
		dialog_scroll.remove_child(dialog_content)
		dialog_content.queue_free()
	dialog_content = VBoxContainer.new()
	dialog_content.add_theme_constant_override("separation", 8)
	dialog_scroll.add_child(dialog_content)
	dialog_scroll.set_deferred("scroll_vertical", 0)
	dialog_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var initial_focus: Button
	scores_back.visible = kind == "scores"
	match kind:
		"home", "new_run":
			var replacing: bool = kind == "new_run" and not run.lost
			if kind == "home":
				_home_header()
			else:
				_heading("New run")
			if replacing:
				_copy("Choosing a board ends your current run without a score entry.")
			_mode_action("Classic", 10, not replacing)
			_mode_action("Wide open", 12)
			if kind == "home":
				_link_row(_button("Scores", _show_scores, false, true),
					_button("Settings", _push.bind("settings"), false, true))
			else:
				_action("Cancel", _back)
		"settings":
			_heading("Settings")
			_action("Explore by touch   " + ("On" if store.data.explore_by_touch else "Off"), _toggle.bind("explore_by_touch"))
			_action("Music   " + ("On" if store.data.music_enabled else "Off"), _toggle.bind("music_enabled"))
			_volume_control("Music volume", "music_volume")
			var track: int = clampi(store.data.music_track, 0, Soundtrack.TRACK_NAMES.size() - 1)
			_action("Track   " + Soundtrack.TRACK_NAMES[track], _push.bind("music_track"))
			_action("Sound effects   " + ("On" if store.data.sound_effects else "Off"), _toggle.bind("sound_effects"))
			_volume_control("Effects volume", "effects_volume")
			_action("Reduced motion   " + ("On" if store.data.reduced_motion else "Off"), _toggle.bind("reduced_motion"))
			_action("Haptics   " + ("On" if store.data.haptics else "Off"), _toggle.bind("haptics"))
			if not store.data.explore_by_touch:
				_action("Direction buttons   " + ("On" if store.data.direction_buttons else "Off"), _toggle.bind("direction_buttons"))
			_action("Reset high scores", _push.bind("reset_scores"))
			if not run.is_empty() and not run.lost:
				_action("New run", _push.bind("new_run"))
			if not score_reset_message.is_empty():
				_copy(score_reset_message)
			_action("Back", _back)
		"music_track":
			_heading("Music track")
			for index in Soundtrack.TRACK_NAMES.size():
				_action(Soundtrack.TRACK_NAMES[index], _pick_music_track.bind(index), store.data.music_track == index)
			_action("Back", _back)
		"reset_scores":
			_heading("Reset high scores")
			_action("Classic  ·  10 × 10", _choose_score_reset.bind(10))
			_action("Wide open  ·  12 × 12", _choose_score_reset.bind(12))
			_action("Back", _back)
		"confirm_score_reset":
			_heading("Reset high scores?")
			_copy("Clear the %s leaderboard on this device? Your current game is kept." % _mode_name(reset_side))
			_link_row(_button("Cancel", _back, true), _button("Reset scores", _confirm_score_reset))

		"scores":
			_heading("High scores")
			var tabs := HBoxContainer.new()
			tabs.add_theme_constant_override("separation", 8)
			dialog_content.add_child(tabs)
			for side in [10, 12]:
				var tab := _button("Classic" if side == 10 else "Wide open", _change_score_side.bind(side), side == score_side)
				tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				tabs.add_child(tab)
				if side == score_side:
					tab.accessibility_name = tab.text + ", selected"
					initial_focus = tab
			var scores: Array = store.data.scores[score_side]
			var entries := VBoxContainer.new()
			entries.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			entries.add_theme_constant_override("separation", 6)
			dialog_content.add_child(entries)
			if scores.is_empty():
				entries.add_child(_label("No finished runs yet.", 16, MUTED))
			else:
				_score_row(entries, "Rank", "Score", "Turns", true)
			for index in scores.size():
				var entry: Dictionary = scores[index]
				_score_row(entries, str(index + 1), _number(entry.score), str(entry.turns))
		"result":
			_heading("Game over")
			var rank := "Outside top 10" if run.rank == 0 else "Rank #%d" % run.rank
			if run.get("score_reset", false):
				rank = "High scores cleared"
			var outcome := _label("%s points" % _number(run.score), 27, TEXT)
			dialog_content.add_child(outcome)
			var details := _label("Score not saved" if save_failed else rank, 14, MUTED)
			dialog_content.add_child(details)
			var reason := HBoxContainer.new()
			reason.add_theme_constant_override("separation", 12)
			dialog_content.add_child(reason)
			var failed := Board.new()
			failed.preview = true
			failed.kind = run.next
			failed.pieces = [Rules.oriented(run.next, run.rotation)]
			failed.custom_minimum_size = Vector2(60, 46)
			failed.mouse_filter = Control.MOUSE_FILTER_IGNORE
			reason.add_child(failed)
			var explanation := _body("The next piece didn’t fit in this orientation.")
			explanation.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			explanation.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			reason.add_child(explanation)
			if save_failed:
				_action("Retry", _retry, true)
			else:
				_action("Play again", _start_run.bind(run.side), true)
			_link_row(_button("Scores", _show_scores, false, true),
				_button("Inspect board", _inspect, false, true))
	var showing_help := kind == "help"
	help_layer.visible = showing_help
	dim.visible = not showing_help
	dialog.visible = not showing_help
	_layout()
	_refresh()
	_layout_dialog.call_deferred()
	if not OS.has_feature("android"):
		if initial_focus == null:
			initial_focus = _first_button(dialog_content)
		if initial_focus != null:
			initial_focus.grab_focus()
	if store.data.explore_by_touch and kind != "result":
		var title: Node = dialog_content.get_child(0) if dialog_content.get_child_count() > 0 else null
		explorer.say("SlideTris. Choose a board." if kind == "home" else (title.text if title is Label else ""))

func _home_header() -> void:
	var mark := TextureRect.new()
	mark.texture = APP_MARK
	mark.custom_minimum_size = Vector2(72, 72)
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialog_content.add_child(mark)
	var heading := _label("SlideTris", 42, ACCENT)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialog_content.add_child(heading)
	var prompt := _label("Choose a board", 16, MUTED)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialog_content.add_child(prompt)

func _mode_action(name_text: String, side: int, accent := false) -> void:
	var button := _button("%s   ·   %d × %d" % [name_text, side, side], _start_run.bind(side), accent)
	button.custom_minimum_size.y = 60
	button.add_theme_font_size_override("font_size", 17)
	dialog_content.add_child(button)

func _score_row(entries: Control, rank: String, total: String, turns: String, heading := false) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(
		Color.TRANSPARENT if heading else Color("#19283d"), Color.TRANSPARENT, 10))
	panel.custom_minimum_size.y = 28 if heading else 46
	entries.add_child(panel)
	var row := HBoxContainer.new()
	panel.add_child(row)
	for column in [rank, total, turns]:
		var cell := _label(column, 13 if heading else 16, MUTED if heading else TEXT)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if column.length() > 8:
			cell.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			cell.accessibility_name = column
		row.add_child(cell)

func _first_button(parent: Control) -> Button:
	for child in parent.get_children():
		if child is Button:
			return child
		if child is Control:
			var nested := _first_button(child)
			if nested != null:
				return nested
	return null

func _link_row(left: Button, right: Button) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	dialog_content.add_child(row)
	for button in [left, right]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(button)

func _help_hint(message: String) -> Panel:
	var card := Panel.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_theme_stylebox_override("panel", _style(Color("#232d43"), Color("#8894be")))
	var text := _body(message)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card.add_child(text)
	help_layer.add_child(card)
	return card

func _layout_help() -> void:
	var field := board.get_rect()
	var target := next_button.get_rect()
	var safe := _area().grow(-12)
	var swipe_width := minf(272, field.size.x - 14)
	var rotate_width := minf(242, safe.size.x)
	var rotate_x := clampf(target.get_center().x - rotate_width * 0.5, safe.position.x,
		safe.end.x - rotate_width)
	_rect(swipe_hint, field.get_center().x - swipe_width * 0.5, field.position.y + field.size.y * 0.18,
		swipe_width, 64)
	_rect(rotate_hint, rotate_x, target.position.y - 74, rotate_width, 60)
	for card in [swipe_hint, rotate_hint]:
		_rect(card.get_child(0), 10, 3, card.size.x - 20, card.size.y - 6)
	help_layer.queue_redraw()

func _draw_help() -> void:
	var target := next_button.get_rect()
	var bounds := help_layer.size
	# Keep the actual rotate square at its normal brightness.
	for shade in [
		Rect2(0, 0, bounds.x, target.position.y),
		Rect2(0, target.end.y, bounds.x, bounds.y - target.end.y),
		Rect2(0, target.position.y, target.position.x, target.size.y),
		Rect2(target.end.x, target.position.y, bounds.x - target.end.x, target.size.y),
	]:
		if shade.has_area():
			help_layer.draw_rect(shade, Color(SCRIM, 0.36))
	help_layer.draw_style_box(help_board_ring, board.get_rect())
	help_layer.draw_style_box(help_preview_ring, target)
	for card in [swipe_hint, rotate_hint]:
		var from := Vector2(card.get_rect().get_center().x, card.get_rect().end.y)
		help_layer.draw_colored_polygon(PackedVector2Array([
			from + Vector2(-6, 0), from + Vector2(6, 0), from + Vector2(0, 10),
		]), ACCENT)

func _layout_dialog() -> void:
	if dialog_kind == "help":
		_layout_help()
		return
	if not is_instance_valid(dialog_content):
		dim.visible = false
		dialog.visible = false
		return
	var area := _area()
	var portrait := area.size.y >= area.size.x
	var page := portrait and dialog_kind in ["home", "scores"]
	var sheet := portrait and not page
	var available_width := area.size.x if portrait else area.size.x - 28
	var panel_width := available_width if page else minf(available_width, 460 if sheet else 390)
	var inner_width := minf(panel_width - 32, 420)
	var footer := 58.0 if dialog_kind == "scores" else 0.0
	for child in dialog_content.get_children():
		if child is Label and child.autowrap_mode != TextServer.AUTOWRAP_OFF:
			child.size.x = inner_width - 10
	var content_height := dialog_content.get_combined_minimum_size().y
	var height := area.size.y if page else minf(area.size.y - (0.0 if sheet else 16.0), content_height + 34 + footer)
	var top := area.position.y if page else (area.end.y - height if sheet else area.get_center().y - height * 0.5)
	var inner_x := (panel_width - inner_width) * 0.5
	var inner_y := 16.0
	if page and dialog_kind == "home":
		inner_y = maxf(16, (height - content_height) * 0.45)
	elif page:
		inner_y = 24
	dialog.add_theme_stylebox_override("panel", page_style if page else (sheet_style if sheet else dialog_style))
	dim.color = page_style.bg_color if page else Color(SCRIM, 0.72)
	_rect(dialog, area.get_center().x - panel_width * 0.5, top, panel_width, height)
	_rect(dialog_scroll, inner_x, inner_y, inner_width, maxf(48, height - inner_y - 16 - footer))
	_rect(scores_back, inner_x, height - 64, inner_width, 48)

func _heading(value: String) -> void:
	dialog_content.add_child(_label(value, 26, ACCENT))

func _body(value: String) -> Label:
	var copy := _label(value, 16, TEXT)
	copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return copy

func _copy(value: String) -> void:
	dialog_content.add_child(_body(value))

func _action(value: String, action: Callable, accent := false) -> void:
	dialog_content.add_child(_button(value, action, accent))

func _volume_control(caption: String, key: String) -> void:
	var group := VBoxContainer.new()
	group.add_theme_constant_override("separation", 0)
	dialog_content.add_child(group)
	var label := _label("", 14, MUTED)
	group.add_child(label)
	var slider := HSlider.new()
	slider.max_value = 100
	slider.step = 5
	slider.value = roundf(100.0 * store.data[key])
	slider.custom_minimum_size.y = 48
	var track := _style(Color("#142034"), Color("#334662"), 5)
	var fill := _style(Color("#8f9ddb"), Color("#8f9ddb"), 5)
	for style in [track, fill]:
		style.set_content_margin_all(3)
		style.content_margin_left = 0
		style.content_margin_right = 0
	slider.add_theme_stylebox_override("slider", track)
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill)
	slider.accessibility_name = caption
	label.text = "%s   %d%%" % [caption, int(slider.value)]
	slider.value_changed.connect(func(value: float) -> void:
		label.text = "%s   %d%%" % [caption, int(value)]
		store.data[key] = value / 100.0
		_apply_audio_settings()
		audio_settings_dirty = true
		audio_save_timer.start()
	)
	group.add_child(slider)
	volume_sliders.append(slider)

func _pick_music_track(index: int) -> void:
	store.data.music_track = index
	_apply_audio_settings()
	_persist()
	_back()

func _choose_score_reset(side: int) -> void:
	reset_side = side
	_push("confirm_score_reset")

func _confirm_score_reset() -> void:
	if dialog_kind != "confirm_score_reset":
		return
	var error := store.reset_scores(reset_side)
	if error == OK:
		run = store.data.run
		save_failed = false
		score_reset_message = "%s high scores cleared." % _mode_name(reset_side)
	else:
		score_reset_message = "Couldn’t clear high scores. Please try again."
	dialog_origins.pop_back()
	_back()

func _toggle(key: String) -> void:
	store.data[key] = not store.data[key]
	if key == "sound_effects" and not store.data.sound_effects:
		for player in effects.values():
			player.stop()
		soundtrack.release_duck()
	_apply_audio_settings()
	_persist()
	_open("settings")
	if key == "explore_by_touch":
		if store.data.explore_by_touch:
			explorer.say(Speech.MODE_ON + " " + Speech.EXPLORE_HELP)
		else:
			explorer.quiet()
			soundtrack.release_duck()

func _close() -> void:
	_flush_audio_settings()
	score_reset_message = ""
	_cancel_pointer()
	explorer.selected_control = null
	dialog_kind = ""
	dialog_origins.clear()
	dim.hide()
	dialog.hide()
	help_layer.hide()
	_layout()
	_refresh()
	if is_instance_valid(gameplay_focus) and gameplay_focus.is_visible_in_tree() and not OS.has_feature("android"):
		gameplay_focus.grab_focus()
	gameplay_focus = null

func _back() -> void:
	_flush_audio_settings()
	if dialog_kind == "settings":
		score_reset_message = ""
	if not dialog_origins.is_empty():
		var origin: String = dialog_origins.pop_back()
		if origin.is_empty():
			_close()
		else:
			_open(origin)
		return
	match dialog_kind:
		"home": pass
		"result": _inspect()
		_: _close()

func _inspect() -> void:
	inspecting = true
	_close()
	if not OS.has_feature("android"):
		result_button.grab_focus()

func _cancel_pointer() -> void:
	touch_owner = -1
	swipe_armed = false
	explore_drag = false
	explored_board = false
	if explorer.is_inside_tree():
		explorer.end_contact()
	touch_target = null
	touch_slider = null
	sliding_volume = false
	scroll_target = null
	mouse_tracking = false

func _gesture(end: Vector2) -> void:
	if store.data.explore_by_touch:
		return
	var delta := end - start
	var horizontal := absf(delta.x) >= absf(delta.y)
	var major := absf(delta.x) if horizontal else absf(delta.y)
	var minor := absf(delta.y) if horizontal else absf(delta.x)
	if major < 24 or major < minor * 1.2:
		return
	var direction := Vector2i(signi(int(delta.x)), 0) if horizontal else Vector2i(0, signi(int(delta.y)))
	_turn(direction)

func _target_at(point: Vector2, parent: Node) -> Button:
	for index in range(parent.get_child_count() - 1, -1, -1):
		var child := parent.get_child(index)
		if not child is Control or not child.is_visible_in_tree():
			continue
		if child.clip_contents and not child.get_global_rect().has_point(point):
			continue
		if child is Button and not child.disabled and child.get_global_rect().has_point(point):
			return child
		var target := _target_at(point, child)
		if target != null:
			return target
	return null

func _slider_at(point: Vector2) -> HSlider:
	if dialog_kind != "settings" or not dialog_scroll.get_global_rect().has_point(point):
		return null
	for slider in volume_sliders:
		if slider.get_global_rect().has_point(point):
			return slider
	return null

func _set_touch_volume(slider: HSlider, point: Vector2) -> void:
	var rect := slider.get_global_rect().grow(-8)
	slider.value = 100.0 * clampf((point.x - rect.position.x) / rect.size.x, 0.0, 1.0)

func _can_explore() -> bool:
	return store.data.explore_by_touch and not locked and dialog_kind.is_empty() and board.visible

func _sample_board(point: Vector2) -> void:
	if not board.get_global_rect().has_point(point):
		explorer.end_contact()
		return
	explored_board = true
	explorer.sample(point, board.get_global_rect(), board.side)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var point: Vector2 = event.position
		if event.pressed:
			touches[event.index] = true
			if touches.size() == 1 and not locked:
				touch_owner = event.index
				start = point
				scroll_remainder = 0.0
				scrolled = false
				if not dialog_kind.is_empty() and dialog_scroll.get_global_rect().has_point(point):
					scroll_target = dialog_scroll
				touch_target = _target_at(point, self if dialog_kind.is_empty() else dialog)
				touch_slider = _slider_at(point)
				swipe_armed = not store.data.explore_by_touch and _can_play() and board.get_global_rect().has_point(point)
				explore_drag = _can_explore()
				if explore_drag:
					_sample_board(point)
			else:
				explorer.selected_control = null
				_cancel_pointer()
		else:
			touches.erase(event.index)
			if event.index == touch_owner:
				var button := touch_target
				var slider := touch_slider
				var was_swipe := swipe_armed
				var was_exploring := explored_board
				if was_exploring:
					explorer.end_contact(not event.canceled)
				_cancel_pointer()
				var button_tap := is_instance_valid(button) and point.distance_to(start) < 24 and button.get_global_rect().has_point(point)
				if not button_tap or event.canceled or scrolled:
					explorer.selected_control = null
				if not event.canceled and touches.is_empty() and not scrolled and not was_exploring:
					if dialog_kind == "help":
						if point.distance_to(start) < 24:
							_back()
					elif was_swipe:
						_gesture(point)
					elif is_instance_valid(slider):
						_set_touch_volume(slider, point)
						_flush_audio_settings()
					elif button_tap:
						if store.data.explore_by_touch:
							explorer.activate(button)
						else:
							button.pressed.emit()
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and touch_owner == event.index and explore_drag:
		_sample_board(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and touch_owner == event.index and is_instance_valid(scroll_target):
		if is_instance_valid(touch_slider):
			var delta: Vector2 = event.position - start
			if sliding_volume or (absf(delta.x) >= 8.0 and absf(delta.x) >= absf(delta.y)):
				sliding_volume = true
				_set_touch_volume(touch_slider, event.position)
				get_viewport().set_input_as_handled()
				return
			if absf(delta.y) < 8.0:
				get_viewport().set_input_as_handled()
				return
			touch_slider = null
		if scrolled or event.position.distance_to(start) >= 8:
			scrolled = true
			scroll_remainder -= event.relative.y
			var whole := int(scroll_remainder)
			scroll_target.scroll_vertical += whole
			scroll_remainder -= whole
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if _can_explore() and event.pressed and board.get_global_rect().has_point(event.position):
			mouse_tracking = true
			explore_drag = true
			_sample_board(event.position)
			get_viewport().set_input_as_handled()
		elif mouse_tracking and explore_drag and not event.pressed:
			explorer.end_contact(true)
			_cancel_pointer()
			get_viewport().set_input_as_handled()
		elif dialog_kind == "help":
			if event.pressed:
				start = event.position
				mouse_tracking = true
			elif mouse_tracking and event.position.distance_to(start) < 24:
				_back()
			get_viewport().set_input_as_handled()
		elif event.pressed and _can_play() and board.get_global_rect().has_point(event.position):
			mouse_tracking = true
			start = event.position
			get_viewport().set_input_as_handled()
		elif not event.pressed and mouse_tracking:
			mouse_tracking = false
			_gesture(event.position)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and mouse_tracking and explore_drag:
		_sample_board(event.position)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_navigate_back()
			get_viewport().set_input_as_handled()
		elif _can_play():
			match event.keycode:
				KEY_LEFT: _turn(Vector2i.LEFT)
				KEY_UP: _turn(Vector2i.UP)
				KEY_DOWN: _turn(Vector2i.DOWN)
				KEY_RIGHT: _turn(Vector2i.RIGHT)
				KEY_R: _rotate()
				_: return
			get_viewport().set_input_as_handled()

func _navigate_back() -> void:
	if locked:
		return
	if dialog_kind.is_empty():
		_open("result" if inspecting else "settings")
	else:
		_back()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_cancel_pointer()
		if is_instance_valid(explorer) and explorer.is_inside_tree() and store.data.explore_by_touch:
			explorer.quiet()
		touches.clear()
		if is_instance_valid(board):
			board.reset_effects()
		for player in effects.values():
			player.stop()
		if what == NOTIFICATION_APPLICATION_PAUSED:
			effects_suspended = true
			_flush_audio_settings()
			if is_instance_valid(soundtrack):
				soundtrack.stream_paused = true
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		effects_suspended = false
		if is_instance_valid(soundtrack):
			_apply_audio_settings()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		_flush_audio_settings()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST and is_instance_valid(dialog):
		_navigate_back()
