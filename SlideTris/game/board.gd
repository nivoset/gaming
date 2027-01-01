extends Control

const BoardEffects = preload("res://game/board_effects.gd")
const Rules = preload("res://game/rules.gd")
const FIELD = Color("#101a2b")
const WELL = Color("#223249")

var pieces := []
var side := 10
var preview := false
var kind := 0
var turn_effects := BoardEffects.new()

func _ready() -> void:
	set_process(false)

func present_frame(frame: Dictionary, effects_enabled: bool) -> void:
	if effects_enabled:
		if frame.has("shift"):
			turn_effects.slide(pieces, frame.pieces, frame.shift, frame.time)
		match frame.cue:
			"place":
				var piece: Dictionary = frame.pieces.back()
				turn_effects.place(frame.placed, frame.placed_id, Color(Rules.COLORS[piece.kind]))
			"clear":
				turn_effects.clear(frame.marks, pieces)
		set_process(turn_effects.active())
	else:
		reset_effects()
	pieces = frame.pieces
	queue_redraw()

func present_reduced_motion(frames: Array) -> void:
	var cleared := {}
	var occupied := Rules.occupancy(pieces)
	for frame in frames:
		if frame.cue == "clear":
			for cell in frame.marks:
				if not occupied.has(cell):
					cleared[cell] = cleared.get(cell, 0) | frame.marks[cell]
	reset_effects()
	if not cleared.is_empty():
		turn_effects.clear(cleared, [], true)
		set_process(true)
	queue_redraw()

func reset_effects() -> void:
	turn_effects.reset()
	set_process(false)
	queue_redraw()

func _process(delta: float) -> void:
	turn_effects.advance(delta)
	set_process(turn_effects.active())
	queue_redraw()

func _draw() -> void:
	if preview:
		_draw_preview()
		return
	var field := StyleBoxFlat.new()
	field.bg_color = FIELD
	field.border_color = Color("#425875")
	field.set_border_width_all(1)
	field.set_corner_radius_all(12)
	draw_style_box(field, Rect2(Vector2.ZERO, size))
	var origin := Vector2.ZERO
	var cell_size := size.x / side
	var well := StyleBoxFlat.new()
	well.bg_color = WELL
	well.set_corner_radius_all(3)
	for y in side:
		for x in side:
			var square := Rect2(origin + Vector2(x, y) * cell_size, Vector2.ONE * cell_size)
			draw_style_box(well, square.grow(-1.0))
	turn_effects.draw_under_pieces(self, side, cell_size)
	for piece in pieces:
		var scale := turn_effects.spawn_scale(piece.id)
		var offset := (turn_effects.placement_center * (1.0 - scale) + turn_effects.slide_offset(piece.id)) * cell_size
		_draw_piece(piece.cells, piece.kind, origin + offset, cell_size * scale)
	turn_effects.draw_over_pieces(self, cell_size)

func _draw_preview() -> void:
	if pieces.is_empty():
		return
	var shape: Array = pieces[0]
	var extent := Vector2.ONE
	for cell in shape:
		extent = extent.max(Vector2(cell) + Vector2.ONE)
	var cell_size := minf(size.x / extent.x, size.y / extent.y)
	_draw_piece(shape, kind, (size - extent * cell_size) * 0.5, cell_size)

func _draw_piece(cells: Array, color_index: int, origin: Vector2, cell_size: float) -> void:
	var color := Color(Rules.COLORS[color_index])
	var gap := maxf(1.0, cell_size * 0.072)
	for cell in cells:
		var tile := Rect2(origin + Vector2(cell) * cell_size, Vector2.ONE * cell_size).grow(-gap)
		var face := StyleBoxFlat.new()
		face.bg_color = color
		face.set_corner_radius_all(3)
		draw_style_box(face, tile)
		if cell + Vector2i.RIGHT in cells:
			draw_rect(Rect2(tile.end.x - 2, tile.position.y + 2, gap * 2 + 4, tile.size.y - 4), color)
		if cell + Vector2i.DOWN in cells:
			draw_rect(Rect2(tile.position.x + 2, tile.end.y - 2, tile.size.x - 4, gap * 2 + 4), color)
	for cell in cells:
		var center := origin + (Vector2(cell) + Vector2(0.5, 0.5)) * cell_size
		draw_circle(center, maxf(1, cell_size * 0.045), color.darkened(0.29), true, -1, true)
