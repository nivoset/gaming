extends SceneTree

const Rules = preload("res://game/rules.gd")
const Storage = preload("res://game/storage.gd")
const Speech = preload("res://game/spoken_phrases.gd")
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
	var crossing_marks := {}
	_check(Rules.clear_lines(cross, crossing_marks) == 2 and cross.score == side * 50, "Cross scores each line once")
	_check(crossing_marks.size() == side * 2 - 1 and crossing_marks.get(Vector2i(2, 3)) == 3,
		"Crossing clear uses one two-axis mark at its intersection")
	_check(crossing_marks.get(Vector2i(0, 3)) == 1 and crossing_marks.get(Vector2i(2, 0)) == 2,
		"Row and column clears keep their direction for the effect")
	_check(Rules.occupancy(cross.pieces).size() == 1, "Cross leaves unrelated square")
	var run := _fixture(side)
	for x in [2, 5, 8]:
		_piece(run, [Vector2i(x, 0), Vector2i(x, 1), Vector2i(x + 1, 1), Vector2i(x + 1, 2)], 1)
	for x in range(1, side):
		for y in range(3 if x in [2, 3, 5, 6, 8, 9] else 1, side):
			_piece(run, [Vector2i(x, y)], 1)
	run.next = 0
	var two_clears := run.duplicate(true)
	_piece(two_clears, [Vector2i(0, side - 2)])
	var no_placement := two_clears.duplicate(true)
	no_placement.next = 1
	var no_fit := Rules.resolve(no_placement, Vector2i.DOWN)
	_check(no_placement.lost and _cues(no_fit) == ["slide", "clear"],
		"A pre-placement clear plays once even when placement fails")
	two_clears.rotation = 1
	var scoring := Rules.resolve(two_clears, Vector2i.DOWN)
	_check(not two_clears.lost and _cues(scoring) == ["slide", "clear", "place", "clear"],
		"Each clear is timed to its own committed phase")
	var rotated := run.duplicate(true)
	rotated.rotation = 1
	var failed := Rules.resolve(run, Vector2i.DOWN)
	_check(failed.slides == 0 and run.lost and run.turns == 1 and run.next == 0 and run.rotation == 0, "Blocked swipe attempts the locked horizontal shape")
	var fit := Rules.resolve(rotated, Vector2i.DOWN)
	var placed: Dictionary = fit.frames[0].pieces.back()
	_check(fit.frames[0].placed == placed.cells and fit.frames[0].placed_id == placed.id
		and not fit.frames[1].marks.is_empty(),
		"The placement and clear phases identify their exact cells")
	_check(fit.frames[1].score == rotated.score, "The clear effect can reveal the committed score")
	_check(_cues(failed).is_empty() and _cues(fit) == ["place", "clear"],
		"A blocked slide emits no slide sound, and placement depends on fit")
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

func _cues(outcome: Dictionary) -> Array:
	var cues := []
	for frame in outcome.frames:
		if not frame.cue.is_empty():
			cues.append(frame.cue)
	return cues

func _touch(game: Control, index: int, pressed: bool, point: Vector2, canceled := false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.pressed = pressed
	event.position = point
	event.canceled = canceled
	game._input(event)

func _test_ui() -> void:
	var game := Scene.instantiate()
	var path := "user://acceptance-ui.dat"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if not game.has_method("_start_run"):
		_check(false, "Main scene loads its gameplay controller")
		game.free()
		return
	game.store = Storage.new(path)
	game.store.data.reduced_motion = true
	game.store.data.sound_effects = false
	game.store.data.music_enabled = false
	root.add_child(game)
	await process_frame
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
	await _test_audio_and_scores_settings(game)
	await _test_swipe_only_help(game)
	await _test_touch_exploration(game)
	game.soundtrack.stop()
	game.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://acceptance-ui.dat"))

func _test_navigation(game: Control) -> void:
	var saved: Dictionary = game.run.duplicate(true)
	game.settings_button.pressed.emit()
	_check(game.dialog_kind == "settings" and game.next_button.focus_mode == Control.FOCUS_NONE, "Settings owns keyboard focus")
	game._push("new_run")
	game._navigate_back()
	_check(game.dialog_kind == "settings" and game.run == saved, "Canceling New run returns to Settings with run intact")
	game._toggle("haptics")
	game._back()
	_check(game.dialog_kind.is_empty(), "Back from Settings returns directly to play")
	_check(game.score_button.text == game._number(game.run.score)
		and game.score_button.accessibility_name.begins_with("Score "), "The header shows only the current score number with a spoken label")
	game.score_button.pressed.emit()
	game._change_score_side(10)
	game._back()
	_check(game.dialog_kind.is_empty() and game.run == saved, "Scores opened from Best return to play")

	game.run.lost = true
	game.store.record(game.run)
	game._open("result")
	_check(not game.next_button.visible and not game.inspecting, "Game over shows only its failed-piece preview")
	game._inspect()
	_check(game.result_button.visible and game.inspecting and not game.settings_button.visible, "Inspection has one route to the result")
	game.result_button.pressed.emit()
	game._show_scores()
	game._change_score_side(10)
	game._navigate_back()
	_check(game.dialog_kind == "result" and not game.inspecting, "Back from Scores restores Game over after inspection")
	game._show_scores()
	game._back()
	_check(game.dialog_kind == "result", "On-screen Back uses the same origin as system Back")

	game._start_run(10)
	game.settings_button.pressed.emit()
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
	var gap: float = game.next_button.position.y - wide_board.end.y
	_check(gap >= 12 and gap <= 62 and game.next_button.position.y == 664,
		"The tall portrait board sits closer while the rotate target stays thumb-reachable")
	game.store.data.direction_buttons = false
	game._layout()
	gap = game.next_button.position.y - game.board.get_rect().end.y
	_check(gap >= 12 and gap <= 62 and game.next_button.position.y == 678,
		"Swipe-only portrait layout keeps the square at its usual height")
	game.store.data.direction_buttons = true
	game._layout()
	_check(game.info_button.get_rect().end.y < game.board.position.y
		and game.settings_button.get_rect().end.y < game.board.position.y
		and not game.info_button.get_rect().intersects(game.score_button.get_rect())
		and not game.info_button.get_rect().intersects(game.settings_button.get_rect()),
		"Help and Settings have separate top-bar targets away from rotation")
	_check(game.next_button.size.x == game.next_button.size.y, "The direction-button layout has a square preview")
	game._open("settings")
	await process_frame
	_check(is_equal_approx(game.dialog.get_rect().end.y, 844.0), "Settings is a bottom sheet on a phone")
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

func _test_audio_and_scores_settings(game: Control) -> void:
	game.size = Vector2(320, 640)
	game.store.data.scores[10] = [{"score": 120, "turns": 2}]
	game.store.data.scores[12] = [{"score": 280, "turns": 3}]
	var active: Dictionary = game.run.duplicate(true)
	game._open("settings")
	await process_frame
	await process_frame
	_check(game.volume_sliders.size() == 2 and game.volume_sliders[0].size.y >= 48, "Both audio controls have a phone-size touch target")
	var music: HSlider = game.volume_sliders[0]
	var rect := music.get_global_rect()
	var start := rect.get_center()
	var end := Vector2(rect.position.x + rect.size.x * 0.24, start.y)
	_touch(game, 0, true, start)
	var drag := InputEventScreenDrag.new()
	drag.index = 0
	drag.position = end
	drag.relative = end - start
	game._input(drag)
	_touch(game, 0, false, end)
	var saved := Storage.new(game.store.path)
	_check(saved.data.music_volume > 0.15 and saved.data.music_volume < 0.35
		and saved.data.effects_volume == 1.0 and not saved.data.music_enabled,
		"Dragging the music slider changes only its saved level")
	game._push("reset_scores")
	game._choose_score_reset(12)
	game._back()
	_check(game.store.data.scores[10].size() == 1 and game.store.data.scores[12].size() == 1,
		"Cancel preserves both high-score lists")
	game._choose_score_reset(12)
	game._confirm_score_reset()
	saved = Storage.new(game.store.path)
	_check(saved.data.scores[10].size() == 1 and saved.data.scores[12].is_empty()
		and saved.data.run == active and is_equal_approx(saved.data.music_volume, game.store.data.music_volume),
		"Reset clears only the chosen scoreboard and keeps the active board and audio settings")
	var finished: Dictionary = saved.data.run
	finished.lost = true
	saved.record(finished)
	_check(finished.rank == 1, "A run in progress can score after a reset")
	_check(saved.reset_scores(10) == OK and saved.data.run.rank == 1 and saved.data.scores[12].size() == 1,
		"Resetting the other board preserves a completed run’s ranking")
	_check(saved.reset_scores(12) == OK, "Completed run score can be reset on its own board")
	var reopened := Storage.new(saved.path)
	reopened.record(reopened.data.run)
	_check(reopened.data.run.score_reset and reopened.data.run.rank == 0 and reopened.data.scores[12].is_empty(),
		"A cleared finished run does not show its former rank or record again")
	var failure := Storage.new("user://uncreated-test-folder/scores.dat")
	failure.data.scores[10] = [{"score": 55}]
	_check(failure.reset_scores(10) != OK and failure.data.scores[10].size() == 1,
		"A failed reset save leaves the old scores in memory")

func _test_swipe_only_help(game: Control) -> void:
	game._close()
	var original_height: float = game.preview.size.y
	game._open("settings")
	game._toggle("direction_buttons")
	game._push("music_track")
	game._pick_music_track(2)
	game._close()
	await process_frame
	var saved := Storage.new(game.store.path)
	_check(not saved.data.direction_buttons and saved.data.music_track == 2,
		"Swipe-only mode and the selected track persist")
	_check(not game.direction_buttons[0].visible and game.preview.size.y > original_height,
		"Hiding buttons gives the preview more height")
	_check(game.next_button.size.x == game.next_button.size.y and game.preview.size.x == game.preview.size.y,
		"The enlarged preview remains square")
	_check(is_equal_approx(game.preview.get_global_rect().get_center().x, game.board.get_global_rect().get_center().x),
		"The preview remains centered on the phone")
	var previous_turns: int = game.run.turns
	game.info_button.pressed.emit()
	var point: Vector2 = game.board.get_global_rect().get_center()
	_touch(game, 0, true, point)
	_touch(game, 0, false, point + Vector2(65, 0))
	_check(game.dialog_kind == "help" and game.run.turns == previous_turns,
		"The help overlay blocks accidental board moves")
	_check(game.help_layer.visible and not game.dialog.visible, "Help shows the two callouts over the game")
	_touch(game, 0, true, point)
	_touch(game, 0, false, point)
	_check(game.dialog_kind.is_empty() and not game.help_layer.visible, "A tap dismisses the callouts")
	_touch(game, 0, true, point)
	_touch(game, 0, false, point + Vector2(65, 0))
	_check(game.run.turns == previous_turns + 1, "Swiping still works with direction buttons off")

func _test_touch_exploration(game: Control) -> void:
	game._start_run(10)
	game.run.pieces = []
	game.run.piece_id = 0
	_piece(game.run, Rules.oriented(0, 0), 0)
	game._open("settings")
	game._toggle("explore_by_touch")
	game._close()
	await process_frame
	_check(Storage.new(game.store.path).data.explore_by_touch, "Explore by touch persists")
	_check(game.direction_buttons[0].visible and not game.store.data.direction_buttons,
		"Explore by touch shows direction buttons without replacing the previous preference")
	var traces: Array[String] = []
	var spoken: Array[String] = []
	var trace := func(message: String): traces.append(message)
	var utterance := func(message: String): spoken.append(message)
	game.explorer.tile_changed.connect(trace)
	game.explorer.utterance.connect(utterance)

	var info: Vector2 = game.info_button.get_global_rect().get_center()
	_touch(game, 0, true, info)
	_touch(game, 0, false, info)
	_check(spoken.back() == "Play exploration instructions", "The info button describes the spoken instructions")
	_touch(game, 0, true, info)
	_touch(game, 0, false, info)
	_check(spoken.back() == Speech.EXPLORE_HELP and game.dialog_kind.is_empty() and not game.help_layer.visible,
		"Explore help speaks the full instructions without opening an overlay")

	var bounds: Rect2 = game.board.get_global_rect()
	var cell_size: float = bounds.size.x / game.run.side
	var start_point := bounds.position + Vector2(0.5, 0.5) * cell_size
	_touch(game, 0, true, start_point)
	var drag := InputEventScreenDrag.new()
	drag.position = start_point + Vector2(cell_size, 0)
	game._input(drag)
	_check(traces.size() == 1 and traces[0].begins_with("Mint bar, piece 1."),
		"Crossing cells of one piece reports its color and stable ID once")
	drag.position = start_point + Vector2(cell_size * 5, 0)
	game._input(drag)
	_touch(game, 0, false, drag.position)
	_check(game.run.turns == 0 and traces.size() == 2 and traces[1] == "Empty. Row 1, column 6.",
		"Dragging to a gap reads its location and never commits a move")
	_check(not spoken.is_empty() and spoken.back() == traces.back(), "A quick touch release reads the last sampled tile")
	_touch(game, 0, true, start_point)
	drag.position = start_point + Vector2(cell_size, 0)
	game._input(drag)
	await create_timer(0.2).timeout
	_check(spoken.back() == "Mint bar, piece 1. Row 1, column 2.", "The first reading uses the resting cell")
	var spoken_count := spoken.size()
	drag.position = start_point + Vector2(cell_size * 2, 0)
	game._input(drag)
	await create_timer(0.62).timeout
	_check(spoken.size() == spoken_count + 1 and spoken.back() == "Row 1, column 3.",
		"A pause on another cell of the same piece reads its exact position without repeating the identity")
	_touch(game, 0, false, drag.position)

	var direction: Vector2 = game.direction_buttons.back().get_global_rect().get_center()
	_touch(game, 0, true, direction)
	_touch(game, 0, false, direction)
	_check(game.run.turns == 0 and spoken.back() == "Slide pieces right", "The first tap identifies a direction")
	_touch(game, 0, true, start_point)
	_touch(game, 0, false, start_point)
	_touch(game, 0, true, direction)
	_touch(game, 0, false, direction)
	_check(game.run.turns == 0, "Board exploration disarms a previously selected direction")
	_touch(game, 0, true, direction)
	_touch(game, 0, false, direction)
	_check(game.run.turns == 1 and "Next:" in spoken.back(), "The second tap commits exactly one turn and reads the outcome")
	var rotate_point: Vector2 = game.next_button.get_global_rect().get_center()
	_touch(game, 0, true, rotate_point)
	_touch(game, 0, false, rotate_point)
	_check(game.run.rotation == 0 and spoken.back().begins_with("Rotate next piece."), "The first preview tap identifies the next piece")
	_touch(game, 0, true, rotate_point)
	_touch(game, 0, false, rotate_point)
	_check(game.run.rotation == 1 and game.run.turns == 1, "The second preview tap rotates without moving")
	game.explorer.utterance.disconnect(utterance)
	game.explorer.tile_changed.disconnect(trace)
	game._open("settings")
	game._toggle("explore_by_touch")
	game._close()
	_check(not game.direction_buttons[0].visible, "Switching Explore by touch off restores swipe-only mode")
	_touch(game, 0, true, start_point)
	_touch(game, 0, false, start_point + Vector2(cell_size * 3, 0))
	_check(game.run.turns == 2, "Ordinary swipe controls work again")

func _test_spoken_phrases() -> void:
	var crossing := {Vector2i(1, 2): 3, Vector2i(1, 3): 2, Vector2i(2, 2): 1}
	var outcome := {"slides": 1, "frames": [{"marks": crossing}]}
	_check(Speech.turn("Down", outcome, 500, false, Speech.next_piece(0, 0))
		== "Slid down. Cleared one row and one column. Score 500. Next: horizontal bar.",
		"Speech distinguishes crossing rows and columns without counting the shared tile twice")
	_check(Speech.turn("Left", {"slides": 0, "frames": []}, 250, false, Speech.next_piece(2, 1))
		== "Nothing shifted. Piece placed. Next: T, stem left.", "A blocked slide still says the piece landed")
	_check(Speech.turn("Right", {"slides": 0, "frames": []}, 250, true, "")
		== "Game over. No room for the next piece. Final score 250.", "Loss speech explains why without a next-piece cue")
	_check(Speech.next_piece(3, 1) == "Next: L, hook bottom right."
		and Speech.next_piece(4, 1) == "Next: mirrored L, hook top right.", "Hook names distinguish the two rotated L pieces")
	_check(Speech.tile_label({"kind": 6, "id": 4, "cells": [Vector2i.ZERO]}) == "Lime Z, piece 4, 1-tile fragment",
		"An explored fragment keeps its piece ID and gives its size")

func _test_spawn_scale() -> void:
	var effects := preload("res://game/board_effects.gd").new()
	effects.place([Vector2i(0, 2), Vector2i(0, 3), Vector2i(0, 4), Vector2i(0, 5)], 12, Color.WHITE)
	_check(effects.spawn_scale(12) < 1.0 and effects.spawn_scale(11) == 1.0,
		"Only the newly placed piece starts below full size")
	effects.advance(0.065)
	_check(effects.spawn_scale(12) > 1.0, "The placed piece reaches its pop before the clear frame")
	effects.advance(0.045)
	_check(effects.spawn_scale(12) == 1.0, "The placed piece settles within its existing hold")
	effects.reset()
	_check(effects.spawn_scale(12) == 1.0, "Resetting effects leaves pieces at full size")

func _test_effect_lifecycle() -> void:
	var board := preload("res://game/board.gd").new()
	var run := _fixture(12)
	_piece(run, [Vector2i.ZERO], 0)
	_piece(run, [Vector2i.RIGHT], 2)
	board.pieces = run.pieces.duplicate(true)
	Rules.slide_step(run, Vector2i.RIGHT)
	board.present_frame({"cue": "slide", "pieces": run.pieces.duplicate(true), "shift": Vector2i.RIGHT, "time": 0.027}, true)
	var effects := board.turn_effects
	_check(effects.slide_offset(1) == Vector2.ZERO and effects.slide_offset(2) == Vector2.LEFT,
		"Only the moving piece interpolates from its source cell")
	effects.advance(0.0135)
	_check(effects.slide_offset(2).is_equal_approx(Vector2.LEFT * 0.5), "Slide reaches the midpoint halfway through its frame")
	Rules.slide_step(run, Vector2i.RIGHT)
	board.present_frame({"cue": "", "pieces": run.pieces.duplicate(true), "shift": Vector2i.RIGHT, "time": 0.027}, true)
	_check(effects.slide_offset(1) == Vector2.LEFT, "The blocked piece moves on its own subsequent step")
	board.present_frame({"cue": "", "pieces": run.pieces}, false)
	_check(not effects.active(), "Suppressed presentation clears the remaining offset and trails")

	var marks := {}
	for y in range(4):
		for x in range(12):
			marks[Vector2i(x, y)] = 1
	marks[Vector2i(3, 0)] = 3
	board.present_frame({"cue": "clear", "marks": marks, "pieces": []}, true)
	var first: Dictionary = effects.clears[0]
	_check(first.colors.get(Vector2i(3, 0)) == Color(Rules.COLORS[2]) and first.marks[Vector2i(3, 0)] == 3,
		"Clear captures the old tile color and preserves both axes at the intersection")
	_check(first.shards.size() == effects.MAX_SHARD_CELLS, "Multi-line clear caps debris sources independently of all line marks")
	effects.advance(0.13)
	var placed := {"kind": 5, "id": 3, "cells": [Vector2i(3, 0)]}
	board.present_frame({"cue": "place", "placed": placed.cells, "placed_id": placed.id, "pieces": [placed]}, true)
	_check(effects.placement_color == Color(Rules.COLORS[5]) and effects.slide_offset(3) == Vector2.ZERO,
		"Placement uses its own tint without inheriting a slide offset")
	effects.advance(0.11)
	board.present_frame({"cue": "clear", "marks": {Vector2i(3, 0): 2}, "pieces": []}, true)
	_check(effects.clears.size() == 2 and first.shards.is_empty()
		and effects.clears[1].colors[Vector2i(3, 0)] == Color(Rules.COLORS[5]),
		"The new clear uses the new tile color and owns the only moving debris")
	effects.advance(0.5)
	_check(not effects.active(), "Both clear phases expire after a long frame")
	board.present_reduced_motion([{"cue": "clear", "marks": marks}])
	_check(effects.clears[0].stationary and effects.clears[0].shards.is_empty(),
		"Reduced Motion shows stationary marks without shattering")
	board.reset_effects()
	_check(not effects.active(), "Reset removes stationary effects")
	board.free()

func _run() -> void:
	_test_spoken_phrases()
	_test_spawn_scale()
	_test_effect_lifecycle()
	_test_cut()
	_test_size(10)
	_test_size(12)
	await _test_ui()
	print("SlideTris acceptance checks: %d failures" % failures)
	quit(1 if failures > 0 else 0)
