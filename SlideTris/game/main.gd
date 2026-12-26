extends Control

const Rules = preload("res://game/rules.gd")
const Storage = preload("res://game/storage.gd")
const Board = preload("res://game/board.gd")
const REGULAR = preload("res://assets/OpenSans-Regular.ttf")
const APP_MARK = preload("res://icon.svg")
const BOLD = preload("res://assets/OpenSans-Bold.ttf")
const TEXT = Color("#f0f4fb")
const MUTED = Color("#afc0d3")
const MINT = Color("#6cebc5")
const INK = Color("#12243b")
const PANEL = Color("#202f46")
const BORDER = Color("#425875")
const DIRECTIONS = [Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN, Vector2i.RIGHT]
const NAMES = ["Left", "Up", "Down", "Right"]

var store := Storage.new()
var run: Dictionary
var board: Control
var preview: Control
var status_line: Label
var mode_label: Label
var score_label: Label
var best_button: Button
var menu_button: Button
var touch_dock: Panel
var next_button: Button
var next_caption: Label
var rotate_label: Label
var direction_buttons: Array[Button] = []
var result_button: Button
var dim: ColorRect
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
var locked := false
var inspecting := false
var save_failed := false

var touches := {}
var touch_owner := -1
var start := Vector2.ZERO
var touch_target: Button
var swipe_armed := false
var scroll_target: ScrollContainer
var scrolled := false
var scroll_remainder := 0.0
var mouse_tracking := false

func _ready() -> void:
	if OS.has_feature("android"):
		_resize_android()
		get_window().size_changed.connect(_resize_android)
	run = store.data.run
	_create_view()
	resized.connect(_layout)
	_layout()
	_refresh()
	if run.is_empty():
		_open("home")
	elif run.lost:
		_open("result")

func _resize_android() -> void:
	var window := get_window()
	var pixels := Vector2(window.size)
	var density := clampf(DisplayServer.screen_get_dpi() / 160.0, 1.0, maxf(1.0, minf(pixels.x, pixels.y) / 320.0))
	var logical_size := Vector2i((pixels / density).round())
	if logical_size.x > 0 and logical_size.y > 0 and logical_size != window.content_scale_size:
		window.content_scale_size = logical_size

func _create_view() -> void:
	menu_button = _button("Ⅱ", func(): _open("menu"))
	menu_button.accessibility_name = "Pause"
	menu_button.tooltip_text = "Pause"
	add_child(menu_button)
	mode_label = _label("", 14, MUTED)
	add_child(mode_label)
	score_label = _label("", 25, TEXT)
	score_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	add_child(score_label)
	best_button = _button("", _show_scores, false, true)
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var style := best_button.get_theme_stylebox(state)
		style.content_margin_left = 8
		style.content_margin_right = 8
	best_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	add_child(best_button)
	board = Board.new()
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(board)
	touch_dock = Panel.new()
	touch_dock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	touch_dock.add_theme_stylebox_override("panel", _style(Color("#131f32"), Color("#26384d"), 22))
	add_child(touch_dock)
	move_child(touch_dock, 0)
	next_button = _button("", _rotate)
	next_button.accessibility_name = "Rotate next piece"
	next_button.add_theme_stylebox_override("normal", _style(Color("#1c3845"), Color("#44776f")))
	add_child(next_button)
	next_caption = _label("Next piece", 12, MUTED)
	next_button.add_child(next_caption)
	rotate_label = _label("↻  Rotate", 16, MINT)
	rotate_label.add_theme_font_override("font", BOLD)
	next_button.add_child(rotate_label)
	preview = Board.new()
	preview.preview = true
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	next_button.add_child(preview)
	for index in DIRECTIONS.size():
		var direction: Vector2i = DIRECTIONS[index]
		var button := _button(NAMES[index], _turn.bind(direction), false, true)
		button.add_theme_font_size_override("font_size", 14)
		direction_buttons.append(button)
		add_child(button)
	status_line = _label("", 14, MUTED)
	status_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(status_line)
	result_button = _button("Result", func(): _open("result"))
	result_button.accessibility_name = "Return to result"
	add_child(result_button)
	dim = ColorRect.new()
	dim.color = Color(0.02, 0.045, 0.045, 0.78)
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
	var fill := MINT if accent else (Color("#142034") if quiet else PANEL)
	var color := INK if accent else TEXT
	var edge := MINT if accent else (Color("#303f56") if quiet else BORDER)
	button.add_theme_stylebox_override("normal", _style(fill, edge))
	button.add_theme_stylebox_override("hover", _style(fill.lightened(0.08), MINT))
	button.add_theme_stylebox_override("pressed", _style(fill.darkened(0.14), MINT))
	button.add_theme_stylebox_override("disabled", _style(Color("#192638"), Color("#2e415b")))
	var focus := _style(Color.TRANSPARENT, MINT)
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

func _layout() -> void:
	_cancel_pointer()
	var area := _area().grow(-16)
	var side_by_side := _uses_side_rail(area)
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
		var dock_height := 150
		var controls_height := 0 if inspecting else dock_height + 12
		board_size = clampf(minf(area.size.x, area.size.y - 62 - controls_height), 120, 540)
		rail_width = board_size
		board_x = area.get_center().x - board_size * 0.5
		rail_x = board_x
		controls_y = area.end.y - dock_height
		var spare := area.size.y - 62 - controls_height - board_size
		header_y = area.position.y + maxf(0, spare) * (0.25 if inspecting else 0.5)
		board_y = header_y + 62
		touch_dock.position = Vector2(rail_x - 8, controls_y - 8)
		touch_dock.size = Vector2(rail_width + 16, dock_height + 16)
	touch_dock.visible = not side_by_side and board.visible and not inspecting and not run.get("lost", false)
	var best_offset := 150 if side_by_side else 96
	var score_inset := 92 if inspecting else best_offset + 6
	var next_width := rail_width if side_by_side else rail_width - 66
	_rect(mode_label, rail_x + 1, header_y, rail_width - score_inset, 20)
	_rect(score_label, rail_x, header_y + 22, rail_width - score_inset, 32)
	_rect(best_button, rail_x + rail_width - best_offset, header_y + 1, 96, 48)
	var pause_y := header_y + 1 if side_by_side else controls_y
	var pause_size := Vector2(48, 48) if side_by_side else Vector2(60, 56)
	_rect(menu_button, rail_x + rail_width - pause_size.x, pause_y, pause_size.x, pause_size.y)
	_rect(result_button, rail_x + rail_width - 88, header_y + 1, 88, 48)
	_rect(board, board_x, board_y, board_size, board_size)
	_rect(next_button, rail_x, controls_y, next_width, 56)
	_rect(next_caption, 13, 6, 90, 18)
	_rect(rotate_label, 13, 24, 100, 24)
	_rect(preview, next_width - 106, 5, 96, 46)
	var button_width := (rail_width - 18) / 4
	for index in direction_buttons.size():
		_rect(direction_buttons[index], rail_x + index * (button_width + 6), controls_y + 62, button_width, 48)
	_rect(status_line, rail_x + 1, controls_y + 115, rail_width - 2, 40)
	_rect(dim, 0, 0, size.x, size.y)
	_layout_dialog()
	_fit_text(score_label, score_label.text, 25, int(score_label.size.x))
	_fit_text(best_button, best_button.text, 15, int(best_button.size.x) - 16)
	board.queue_redraw()
	preview.queue_redraw()

func _refresh() -> void:
	var active := not run.is_empty()
	var lost: bool = active and run.lost
	var side: int = run.get("side", 10)
	var ranking: Array = store.data.scores[side]
	var best: int = ranking[0].score if not ranking.is_empty() else 0
	var playing := active and not lost
	var modal := not dialog_kind.is_empty()
	mode_label.text = "Final board" if inspecting else _mode_name(side)
	mode_label.visible = playing or inspecting
	score_label.text = "Score " + _number(run.get("score", 0))
	score_label.visible = playing or inspecting
	_fit_text(score_label, score_label.text, 25, int(score_label.size.x))
	best_button.text = "Best " + _number(best)
	best_button.accessibility_name = "Best score %s. Open scores" % _number(best)
	_fit_text(best_button, best_button.text, 15, int(best_button.size.x) - 16)
	best_button.visible = playing
	menu_button.visible = playing
	board.visible = active
	touch_dock.visible = playing and touch_dock.position.y > 0 and not _uses_side_rail(_area().grow(-16))
	board.side = side
	board.pieces = run.get("pieces", [])
	board.accessibility_description = run.get("summary", "")
	preview.kind = run.get("next", 0)
	preview.pieces = [Rules.oriented(run.next, run.rotation)] if playing else []
	next_button.visible = playing
	result_button.visible = inspecting
	for button in [next_button, menu_button, best_button, result_button] + direction_buttons:
		button.disabled = locked or modal
		button.focus_mode = Control.FOCUS_NONE if modal else Control.FOCUS_ALL
	for button in direction_buttons:
		button.visible = playing
	status_line.visible = playing and not modal
	status_line.text = turn_feedback
	status_line.accessibility_name = run.get("summary", "")
	if playing and not store.data.taught:
		status_line.text = "Swipe the board or tap a direction. A blocked move still places a piece."
		status_line.accessibility_name = status_line.text
	elif save_failed and playing:
		status_line.text = "Couldn’t save progress. The next action will retry."
		status_line.accessibility_name = status_line.text
	board.queue_redraw()
	preview.queue_redraw()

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

func _rotate() -> void:
	if not _can_play():
		return
	run.rotation = (run.rotation + 1) % 4
	_persist()
	_refresh()

func _can_play() -> bool:
	return not locked and dialog_kind.is_empty() and not run.is_empty() and not run.lost

func _turn(direction: Vector2i) -> void:
	if not _can_play():
		return
	locked = true
	_cancel_pointer()
	store.data.taught = true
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
		best_button.disabled = true
		menu_button.disabled = true
		for button in direction_buttons:
			button.disabled = true
		board.pieces = started
		for frame in outcome.frames:
			board.pieces = frame.pieces
			board.queue_redraw()
			await get_tree().create_timer(frame.time).timeout
	if store.data.haptics and OS.has_feature("android") and (run.lost or outcome.lines > 0):
		Input.vibrate_handheld(45 if run.lost else 25)
	locked = false
	_refresh()
	if run.lost:
		_open("result")

func _persist() -> void:
	save_failed = store.save() != OK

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
	_cancel_pointer()
	if dialog_kind.is_empty():
		gameplay_focus = get_viewport().gui_get_focus_owner()
	dialog_kind = kind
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
		"menu":
			_heading("Paused")
			var summary: String = run.get("summary", "")
			if not summary.is_empty():
				_copy(summary)
			_action("Resume", _close, true)
			_link_row(_button("New run", _push.bind("new_run")),
				_button("Settings", _push.bind("settings")))
		"settings":
			_heading("Settings")
			_action("Reduced motion   " + ("On" if store.data.reduced_motion else "Off"), _toggle.bind("reduced_motion"))
			_action("Haptics   " + ("On" if store.data.haptics else "Off"), _toggle.bind("haptics"))
			_action("Back", _back)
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
	dim.show()
	dialog.show()
	_layout()
	_refresh()
	_layout_dialog.call_deferred()
	if not OS.has_feature("android"):
		if initial_focus == null:
			initial_focus = _first_button(dialog_content)
		if initial_focus != null:
			initial_focus.grab_focus()

func _home_header() -> void:
	var mark := TextureRect.new()
	mark.texture = APP_MARK
	mark.custom_minimum_size = Vector2(72, 72)
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialog_content.add_child(mark)
	var heading := _label("SlideTris", 42, MINT)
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

func _layout_dialog() -> void:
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
	dim.color = page_style.bg_color if page else Color(0.02, 0.045, 0.045, 0.72)
	_rect(dialog, area.get_center().x - panel_width * 0.5, top, panel_width, height)
	_rect(dialog_scroll, inner_x, inner_y, inner_width, maxf(48, height - inner_y - 16 - footer))
	_rect(scores_back, inner_x, height - 64, inner_width, 48)

func _heading(value: String) -> void:
	dialog_content.add_child(_label(value, 26, MINT))

func _body(value: String) -> Label:
	var copy := _label(value, 16, TEXT)
	copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return copy

func _copy(value: String) -> void:
	dialog_content.add_child(_body(value))

func _action(value: String, action: Callable, accent := false) -> void:
	dialog_content.add_child(_button(value, action, accent))

func _toggle(key: String) -> void:
	store.data[key] = not store.data[key]
	_persist()
	_open("settings")

func _close() -> void:
	_cancel_pointer()
	dialog_kind = ""
	dialog_origins.clear()
	dim.hide()
	dialog.hide()
	_layout()
	_refresh()
	if is_instance_valid(gameplay_focus) and gameplay_focus.is_visible_in_tree() and not OS.has_feature("android"):
		gameplay_focus.grab_focus()
	gameplay_focus = null

func _back() -> void:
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
	touch_target = null
	scroll_target = null
	mouse_tracking = false

func _gesture(end: Vector2) -> void:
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
				swipe_armed = _can_play() and board.get_global_rect().has_point(point)
			else:
				_cancel_pointer()
		else:
			touches.erase(event.index)
			if event.index == touch_owner:
				var button := touch_target
				var was_swipe := swipe_armed
				_cancel_pointer()
				if not event.canceled and touches.is_empty() and not scrolled:
					if was_swipe:
						_gesture(point)
					elif is_instance_valid(button) and point.distance_to(start) < 24 and button.get_global_rect().has_point(point):
						button.pressed.emit()
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and touch_owner == event.index and is_instance_valid(scroll_target):
		if scrolled or event.position.distance_to(start) >= 8:
			scrolled = true
			scroll_remainder -= event.relative.y
			var whole := int(scroll_remainder)
			scroll_target.scroll_vertical += whole
			scroll_remainder -= whole
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _can_play() and board.get_global_rect().has_point(event.position):
			mouse_tracking = true
			start = event.position
			get_viewport().set_input_as_handled()
		elif not event.pressed and mouse_tracking:
			mouse_tracking = false
			_gesture(event.position)
			get_viewport().set_input_as_handled()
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
		_open("result" if inspecting else "menu")
	else:
		_back()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_cancel_pointer()
		touches.clear()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST and is_instance_valid(dialog):
		_navigate_back()
