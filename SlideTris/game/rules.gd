extends RefCounted

const SHAPES = [
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1)],
	[Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
	[Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1)],
]
const NEIGHBORS = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const COLORS = ["86e6b9", "efbd70", "beabfe", "f4a383", "8ed2ef", "f18fac", "a6d985"]

static func new_run(side: int, id: int, rng_seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	var run := {
		"id": id, "side": side, "score": 0, "turns": 0, "pieces": [],
		"piece_id": 0, "bag": [], "next": 0, "rotation": 0, "lost": false,
		"rng": rng.state, "summary": "",
	}
	var opening := draw(run, rng)
	var shape := oriented(opening, 0)
	var fits := anchors(side, [], shape)
	place(run, opening, shape, fits[rng.randi_range(0, fits.size() - 1)])
	run.next = draw(run, rng)
	run.rng = rng.state
	return run

static func draw(run: Dictionary, rng: RandomNumberGenerator) -> int:
	if run.bag.is_empty():
		run.bag = range(SHAPES.size())
		for index in range(SHAPES.size() - 1, 0, -1):
			var other := rng.randi_range(0, index)
			var kind: int = run.bag[index]
			run.bag[index] = run.bag[other]
			run.bag[other] = kind
	return run.bag.pop_back()

static func oriented(kind: int, rotation: int) -> Array:
	var shape: Array = SHAPES[kind].duplicate()
	for step in rotation:
		var left := 0
		for index in shape.size():
			var cell: Vector2i = shape[index]
			shape[index] = Vector2i(-cell.y, cell.x)
			left = mini(left, -cell.y)
		for index in shape.size():
			shape[index].x -= left
	return shape

static func occupancy(pieces: Array) -> Dictionary:
	var occupied := {}
	for piece in pieces:
		for cell in piece.cells:
			occupied[cell] = piece.id
	return occupied

static func inside(cell: Vector2i, side: int) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < side and cell.y < side

static func anchors(side: int, pieces: Array, shape: Array) -> Array:
	var occupied := occupancy(pieces)
	var fits := []
	for y in side:
		for x in side:
			var anchor := Vector2i(x, y)
			var valid := true
			for cell in shape:
				var target: Vector2i = cell + anchor
				if not inside(target, side) or occupied.has(target):
					valid = false
					break
			if valid:
				fits.append(anchor)
	return fits

static func place(run: Dictionary, kind: int, shape: Array, anchor: Vector2i) -> void:
	var cells := []
	for cell in shape:
		cells.append(cell + anchor)
	run.piece_id += 1
	run.pieces.append({"id": run.piece_id, "kind": kind, "cells": cells})

static func slide_step(run: Dictionary, direction: Vector2i) -> bool:
	var occupied := occupancy(run.pieces)
	var moving := []
	for piece in run.pieces:
		var can_move := true
		for cell in piece.cells:
			var target: Vector2i = cell + direction
			if not inside(target, run.side) or occupied.get(target, piece.id) != piece.id:
				can_move = false
				break
		if can_move:
			moving.append(piece)
	for piece in moving:
		for index in piece.cells.size():
			piece.cells[index] += direction
	return not moving.is_empty()

static func clear_lines(run: Dictionary, marks: Dictionary = {}) -> int:
	var rows := []
	var columns := []
	rows.resize(run.side)
	columns.resize(run.side)
	rows.fill(0)
	columns.fill(0)
	for piece in run.pieces:
		for cell in piece.cells:
			rows[cell.y] += 1
			columns[cell.x] += 1
	var count := rows.count(run.side) + columns.count(run.side)
	if count == 0:
		return 0
	var surviving := []
	for piece in run.pieces:
		var cells := []
		for cell in piece.cells:
			var row: bool = rows[cell.y] == run.side
			var column: bool = columns[cell.x] == run.side
			if row or column:
				marks[cell] = (1 if row else 0) | (2 if column else 0)
			else:
				cells.append(cell)
		var first := true
		while not cells.is_empty():
			var component := [cells.pop_front()]
			var cursor := 0
			while cursor < component.size():
				for delta in NEIGHBORS:
					var neighbor: Vector2i = component[cursor] + delta
					var index := cells.find(neighbor)
					if index != -1:
						component.append(neighbor)
						cells.remove_at(index)
				cursor += 1
			var id: int = piece.id
			if not first:
				run.piece_id += 1
				id = run.piece_id
			surviving.append({"id": id, "kind": piece.kind, "cells": component})
			first = false
	run.pieces = surviving
	run.score += count * run.side * 25
	return count

static func resolve(run: Dictionary, direction: Vector2i) -> Dictionary:
	assert(direction in NEIGHBORS)
	var slides := 0
	var frames := []
	while slide_step(run, direction):
		slides += 1
		frames.append({"pieces": run.pieces.duplicate(true), "time": 0.027, "cue": "slide" if slides == 1 else "", "shift": direction})
	run.turns += 1
	var cleared_cells := {}
	var lines := clear_lines(run, cleared_cells)
	if lines > 0:
		frames.append({"pieces": run.pieces.duplicate(true), "time": 0.13, "cue": "clear",
			"lines": lines, "marks": cleared_cells, "score": run.score})
	var shape := oriented(run.next, run.rotation)
	var fits := anchors(run.side, run.pieces, shape)
	if fits.is_empty():
		run.lost = true
	else:
		var rng := RandomNumberGenerator.new()
		rng.state = run.rng
		place(run, run.next, shape, fits[rng.randi_range(0, fits.size() - 1)])
		var placed: Dictionary = run.pieces.back()
		frames.append({"pieces": run.pieces.duplicate(true), "time": 0.11, "cue": "place",
			"placed": placed.cells.duplicate(), "placed_id": placed.id})
		var drop_marks := {}
		var placed_lines := clear_lines(run, drop_marks)
		if placed_lines > 0:
			lines += placed_lines
			frames.append({"pieces": run.pieces.duplicate(true), "time": 0.16, "cue": "clear",
				"lines": placed_lines, "marks": drop_marks, "score": run.score})
		run.next = draw(run, rng)
		run.rotation = 0
		run.rng = rng.state
	return {"slides": slides, "lines": lines, "frames": frames}
