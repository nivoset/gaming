extends SceneTree

const Rules = preload("res://game/rules.gd")
const Storage = preload("res://game/storage.gd")
const Scene = preload("res://game/main.tscn")
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error(description)

func _fixture(side: int) -> Dictionary:
	var run := Rules.new_run(side, 1, 42)
	run.pieces = []
	run.piece_id = 0
	return run

func _piece(run: Dictionary, cells: Array, kind := 0) -> void:
	Rules.place(run, kind, cells, Vector2i.ZERO)

func _test_cut() -> void:
	var run := _fixture(10)
	_piece(run, [Vector2i(4, 4), Vector2i(5, 4), Vector2i(6, 4), Vector2i(7, 4)], 1)
	_piece(run, [Vector2i(8, 3), Vector2i(8, 4), Vector2i(8, 5), Vector2i(8, 6)], 2)
	_piece(run, [Vector2i(9, 3), Vector2i(9, 4)], 5)
	var horizontal := Rules.oriented(0, 0)
	_check(Rules.anchors(10, run.pieces, horizontal).size() == 58, "Draft p. 3 horizontal fits")
	_check(Rules.anchors(10, run.pieces, Rules.oriented(0, 1)).size() == 42, "Draft p. 3 vertical fits")
	Rules.place(run, 0, horizontal, Vector2i(0, 4))
	_check(Rules.clear_lines(run) == 1 and run.score == 250, "Draft p. 3 line and points")
	_check(Rules.slide_step(run, Vector2i.RIGHT), "The lower fragment can slide")
	var occupied := Rules.occupancy(run.pieces)
	_check(occupied.size() == 4 and occupied.has(Vector2i(8, 3)) and occupied.has(Vector2i(9, 5)), "Draft p. 3 final cells")
	_check(occupied.get(Vector2i(8, 3)) != occupied.get(Vector2i(9, 5)), "Cut pieces retain distinct IDs")
	var two := _fixture(10)
	_piece(two, [Vector2i.ZERO])
	_piece(two, [Vector2i.RIGHT])
	Rules.slide_step(two, Vector2i.RIGHT)
	_check(Rules.occupancy(two.pieces).has(Vector2i.ZERO), "Adjacent body blocks this simultaneous step")
	Rules.slide_step(two, Vector2i.RIGHT)
	_check(Rules.occupancy(two.pieces).has(Vector2i.RIGHT), "Body follows into the gap on the next step")

func _test_size(side: int) -> void:
	var cross := _fixture(side)
	for index in side:
		_piece(cross, [Vector2i(index, 3)])
		if index != 3:
			_piece(cross, [Vector2i(2, index)])
	_piece(cross, [Vector2i(side - 2, side - 3)])
	_check(Rules.occupancy(cross.pieces).size() == side * 2, "Crossing contains 19 or 23 unique cleared cells")
	_check(Rules.clear_lines(cross) == 2 and cross.score == side * 50, "Cross scores each line once")
	_check(Rules.occupancy(cross.pieces).size() == 1, "Cross leaves unrelated square")
	var run := _fixture(side)
	for x in [2, 5, 8]:
		_piece(run, [Vector2i(x, 0), Vector2i(x, 1), Vector2i(x + 1, 1), Vector2i(x + 1, 2)], 1)
	for x in range(1, side):
		for y in range(3 if x in [2, 3, 5, 6, 8, 9] else 1, side):
			_piece(run, [Vector2i(x, y)], 1)
	run.next = 0
	var rotated := run.duplicate(true)
	rotated.rotation = 1
	var failed := Rules.resolve(run, Vector2i.DOWN)
	_check(failed.slides == 0 and run.lost and run.turns == 1 and run.next == 0 and run.rotation == 0, "Blocked swipe attempts the locked horizontal shape")
	var fit := Rules.resolve(rotated, Vector2i.DOWN)
	_check(not rotated.lost and rotated.turns == 1 and fit.lines > 0, "Same blocked swipe allows the vertical bar and clears")

	var path := "user://acceptance-%d.dat" % side
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var store := Storage.new(path)
	store.data.run = rotated
	_check(store.save() == OK, "Save state after the drop and clear")
	var reopened := Storage.new(path)
	_check(reopened.data.run == rotated, "Restart preserves the board, bag and 64-bit RNG")
	var steady := rotated.duplicate(true)
	Rules.resolve(steady, Vector2i.LEFT)
	Rules.resolve(reopened.data.run, Vector2i.LEFT)
	_check(reopened.data.run == steady, "Restart yields the same next draw and board")
	store.data.run = run
	store.record(run)
	_check(store.save() == OK, "Save the loss and result in one commit")
	for restart in 2:
		store = Storage.new(path)
		store.record(store.data.run)
		_check(store.data.run == run and store.data.scores[side].size() == 1, "Loss resumes without a duplicate score")
		_check(store.save() == OK, "Persist idempotent loss state")
	for id in range(2, 13):
		var tie := {"side": side, "id": id, "score": run.score, "turns": 1}
		store.record(tie)
		_check(tie.rank == (id if id <= 10 else 0), "Earlier ties stay ahead including at tenth")
	_check(store.data.scores[side].size() == 10 and store.data.scores[22 - side].is_empty(), "Ten entries in this board size only")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _touch(game: Control, index: int, pressed: bool, point: Vector2, canceled := false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.pressed = pressed
	event.position = point
	event.canceled = canceled
	game._input(event)

func _test_ui() -> void:
	var game := Scene.instantiate()
	root.add_child(game)
	await process_frame
	_check(game.has_method("_start_run"), "Main scene loads its gameplay controller")
	if not game.has_method("_start_run"):
		game.queue_free()
		return
	game.store = Storage.new("user://acceptance-ui.dat")
	game.store.data.reduced_motion = true
	game.run = {}
	game._start_run(12)
	game.size = Vector2(320, 640)
	await process_frame
	_check(is_equal_approx(game.board.size.x, 288), "At 320 wide, the Wide open square is 288")
	var point: Vector2 = game.board.get_global_rect().get_center()
	var before: Dictionary = game.run.duplicate(true)
	_touch(game, 0, true, point)
	_touch(game, 0, false, point + Vector2(8, 2))
	_touch(game, 0, true, point)
	_touch(game, 0, false, point + Vector2(60, 60))
	_touch(game, 0, true, point)
	_touch(game, 1, true, point)
	_touch(game, 1, false, point)
	_touch(game, 0, false, point + Vector2(90, 3))
	_touch(game, 0, true, point)
	_touch(game, 0, false, point + Vector2(90, 0), true)
	_check(game.run == before, "Short, diagonal, multi-touch and canceled gestures commit nothing")
	var next_point: Vector2 = game.next_button.get_global_rect().get_center()
	_touch(game, 0, true, next_point)
	_touch(game, 0, false, next_point)
	_check(game.run.rotation == 1 and game.run.rng == before.rng and game.run.pieces == before.pieces, "NEXT rotates only the preview")
	_touch(game, 0, true, point)
	_touch(game, 0, false, point + Vector2(80, 4))
	_check(game.run.turns == 1, "A deliberate swipe commits once")
	before = game.run.duplicate(true)
	game.size = Vector2(760, 420)
	await process_frame
	_check(game.run == before and game.next_button.position.x >= game.board.position.x + game.board.size.x, "Landscape puts controls beside the preserved board")
	_test_navigation(game)
	await _test_landscape_scores(game)
	await _test_phone_layout(game)
	game.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://acceptance-ui.dat"))

func _test_navigation(game: Control) -> void:
	var saved: Dictionary = game.run.duplicate(true)
	game.menu_button.pressed.emit()
	_check(game.dialog_kind == "menu" and game.next_button.focus_mode == Control.FOCUS_NONE, "Pause owns keyboard focus")
	game._push("new_run")
	game._navigate_back()
	_check(game.dialog_kind == "menu" and game.run == saved, "Canceling New run returns to Pause with run intact")
	game._push("settings")
	game._toggle("haptics")
	game._back()
	_check(game.dialog_kind == "menu", "Settings toggle preserves the Pause origin")
	game._close()
	game.best_button.pressed.emit()
	game._change_score_side(10)
	game._back()
	_check(game.dialog_kind.is_empty() and game.run == saved, "Scores opened from Best return to play")

	game.run.lost = true
	game.store.record(game.run)
	game._open("result")
	_check(not game.next_button.visible and not game.inspecting, "Game over shows only its failed-piece preview")
	game._inspect()
	_check(game.result_button.visible and game.inspecting and not game.menu_button.visible, "Inspection has one route to the result")
	game.result_button.pressed.emit()
	game._show_scores()
	game._change_score_side(10)
	game._navigate_back()
	_check(game.dialog_kind == "result" and not game.inspecting, "Back from Scores restores Game over after inspection")
	game._show_scores()
	game._back()
	_check(game.dialog_kind == "result", "On-screen Back uses the same origin as system Back")

	game._start_run(10)
	game.menu_button.pressed.emit()
	game._push("new_run")
	game._start_run(12)
	_check(game.run.side == 12 and game.dialog_kind.is_empty() and game.store.data.scores[10].is_empty(),
		"Choosing a replacement starts one run without recording the abandoned run")

func _test_landscape_scores(game: Control) -> void:
	for index in 10:
		game.store.data.scores[12].append({"score": 100 - index, "turns": 5})
	game.size = Vector2(320, 568)
	game._show_scores()
	await process_frame
	game.size = Vector2(640, 320)
	await process_frame
	await process_frame
	var point: Vector2 = game.dialog_scroll.get_global_rect().get_center()
	var drag := InputEventScreenDrag.new()
	drag.index = 0
	drag.position = point - Vector2(0, 65)
	drag.relative = Vector2(0, -65)
	_touch(game, 0, true, point)
	game._input(drag)
	_touch(game, 0, false, drag.position)
	_check(game.dialog_scroll.scroll_vertical > 0 and game.dialog_kind == "scores",
		"Dragging score rows after a landscape resize scrolls the dialog without activating a button")
	game._back()

func _test_phone_layout(game: Control) -> void:
	game.size = Vector2(390, 844)
	await process_frame
	var wide_board: Rect2 = game.board.get_rect()
	var bottom_controls: Rect2 = game.direction_buttons[0].get_rect()
	_check(bottom_controls.end.y <= 828 and bottom_controls.position.y >= 680,
		"Direction buttons sit in the lower phone reach zone")
	_check(wide_board.end.y <= game.next_button.position.y, "The bottom dock keeps the board clear")
	_check(game.menu_button.position.y == game.next_button.position.y, "Pause is reachable beside Rotate on a phone")
	_check(game.touch_dock.get_index() < game.menu_button.get_index(), "The dock background cannot cover Pause")
	game._open("menu")
	await process_frame
	_check(is_equal_approx(game.dialog.get_rect().end.y, 844.0), "Pause is a bottom sheet on a phone")
	game._close()
	game.size = Vector2(320, 568)
	await process_frame
	_check(game.board.size.x == 288 and game.board.get_rect().end.y < game.next_button.position.y,
		"Small phones keep a full-width board above the dock")
	game._show_scores()
	await process_frame
	var back: Rect2 = game.scores_back.get_global_rect()
	_check(game.dialog.size.x == 320 and game.dialog.size.y == 568 and back.end.y <= 568,
		"Phone Scores are full screen and keep Back within reach")
	_touch(game, 0, true, back.get_center())
	_touch(game, 0, false, back.get_center())
	_check(game.dialog_kind.is_empty(), "The fixed Scores footer handles touch")

func _run() -> void:
	_test_cut()
	_test_size(10)
	_test_size(12)
	await _test_ui()
	print("SlideTris acceptance checks: %d failures" % failures)
	quit(1 if failures > 0 else 0)
