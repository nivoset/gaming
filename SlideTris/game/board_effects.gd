extends RefCounted

const Rules = preload("res://game/rules.gd")

const GLOW = Color("#b0bbfa")
const CLEAR_CORE = Color("#f0efff")
const PLACEMENT_DURATION = 0.19
const SPAWN_PEAK_TIME = 0.065
const SPAWN_SETTLE_TIME = 0.105
const CLEAR_DURATION = 0.35
const STATIC_DURATION = 0.28
const MAX_SHARD_CELLS = 24
const SHARD_LIFETIME = 0.18

var moved_pieces := {}
var trail_cells := {}
var slide_direction := Vector2.ZERO
var slide_age := 0.0
var slide_duration := 0.027
var placement_cells: Array = []
var placement_age := 0.0
var placement_id := -1
var placement_color := Color.WHITE
var placement_center := Vector2.ZERO
var clears: Array[Dictionary] = []

func slide(previous: Array, current: Array, direction: Vector2i, duration: float) -> void:
	placement_cells = []
	_clear_slide()
	var old_first_cells := {}
	for piece in previous:
		old_first_cells[piece.id] = piece.cells[0]
	for piece in current:
		if old_first_cells.get(piece.id, piece.cells[0]) == piece.cells[0]:
			continue
		moved_pieces[piece.id] = true
		var color := Color(Rules.COLORS[piece.kind])
		for cell in piece.cells:
			if cell - direction not in piece.cells:
				trail_cells[cell] = color
	slide_direction = Vector2(direction)
	slide_age = 0.0
	slide_duration = duration

func slide_offset(piece_id: int) -> Vector2:
	if not moved_pieces.has(piece_id):
		return Vector2.ZERO
	return -slide_direction * (1.0 - clampf(slide_age / slide_duration, 0.0, 1.0))

func _clear_slide() -> void:
	moved_pieces.clear()
	trail_cells.clear()

func place(cells: Array, piece_id: int, color: Color) -> void:
	_clear_slide()
	placement_cells = cells
	placement_id = piece_id
	placement_color = color
	placement_age = 0.0
	var bounds := Rect2(Vector2(cells[0]), Vector2.ONE)
	for cell in cells:
		bounds = bounds.merge(Rect2(Vector2(cell), Vector2.ONE))
	placement_center = bounds.get_center()

func spawn_scale(piece_id: int) -> float:
	if placement_cells.is_empty() or placement_id != piece_id or placement_age >= SPAWN_SETTLE_TIME:
		return 1.0
	if placement_age < SPAWN_PEAK_TIME:
		return lerpf(0.70, 1.025, smoothstep(0.0, SPAWN_PEAK_TIME, placement_age))
	return lerpf(1.025, 1.0, smoothstep(SPAWN_PEAK_TIME, SPAWN_SETTLE_TIME, placement_age))

func clear(marks: Dictionary, previous: Array = [], stationary := false) -> void:
	placement_cells = []
	_clear_slide()
	var colors := {}
	var shards: Array = []
	if not stationary:
		for piece in previous:
			for cell in piece.cells:
				if marks.has(cell):
					colors[cell] = Color(Rules.COLORS[piece.kind])
		# Sample one burst per marked cell. A shared row/column intersection has one key.
		var cells := marks.keys()
		var sample_count := mini(cells.size(), MAX_SHARD_CELLS)
		for index in sample_count:
			shards.append(cells[floori(float(index * cells.size()) / sample_count)])
		# The new clear owns the moving debris. The previous line trace can finish fading.
		for effect in clears:
			effect.shards = []
	clears.append({"marks": marks, "colors": colors, "shards": shards, "age": 0.0, "stationary": stationary})

func reset() -> void:
	_clear_slide()
	placement_cells = []
	clears.clear()

func active() -> bool:
	return not moved_pieces.is_empty() or not placement_cells.is_empty() or not clears.is_empty()

func advance(delta: float) -> void:
	slide_age += delta
	if slide_age >= slide_duration:
		_clear_slide()
	placement_age += delta
	if placement_age >= PLACEMENT_DURATION:
		placement_cells = []
	for index in range(clears.size() - 1, -1, -1):
		var effect: Dictionary = clears[index]
		effect.age += delta
		if effect.age >= (STATIC_DURATION if effect.stationary else CLEAR_DURATION):
			clears.remove_at(index)

func draw_under_pieces(target: Control, pulse_side: int, cell_size: float) -> void:
	if not trail_cells.is_empty():
		var progress := clampf(slide_age / slide_duration, 0.0, 1.0)
		var offset := -slide_direction * (1.0 - progress)
		var board_rect := Rect2(Vector2.ONE, Vector2.ONE * (pulse_side * cell_size - 2.0))
		for cell in trail_cells:
			var back := (Vector2(cell) + Vector2.ONE * 0.5 + offset - slide_direction * 0.41) * cell_size
			var tail := back - slide_direction * (cell_size * (0.16 + 0.18 * progress))
			tail = tail.clamp(board_rect.position, board_rect.end)
			var color: Color = trail_cells[cell]
			target.draw_line(tail, back, Color(color, 0.37 - 0.21 * progress),
				maxf(1.0, cell_size * 0.10), true)

	for effect in clears:
		for cell in effect.marks:
			var color: Color = effect.colors.get(cell, GLOW)
			_draw_clear_cell(target, cell, effect.marks[cell], effect.age, pulse_side, cell_size, effect.stationary, color)
		for cell in effect.shards:
			_draw_shards(target, cell, effect.marks[cell], effect.age, cell_size, effect.colors.get(cell, GLOW))

func draw_over_pieces(target: Control, cell_size: float) -> void:
	if placement_cells.is_empty():
		return
	var progress := placement_age / PLACEMENT_DURATION
	var opacity := (1.0 - progress) * 0.74
	var scale := spawn_scale(placement_id)
	var origin := placement_center * cell_size * (1.0 - scale)
	var tile_size := cell_size * scale
	var inset := lerpf(tile_size * 0.22, tile_size * 0.11, progress)
	var rim := placement_color.lerp(Color.WHITE, 0.70)
	var edge := Color(placement_color.darkened(0.60), opacity * 0.58)
	for cell in placement_cells:
		var rect := Rect2(origin + Vector2(cell) * tile_size, Vector2.ONE * tile_size).grow(-inset)
		target.draw_rect(rect, edge,
			false, maxf(1.0, cell_size * 0.105), true)
		target.draw_rect(rect, Color(rim, opacity), false, maxf(1.0, cell_size * 0.047), true)

func _draw_clear_cell(target: Control, cell: Vector2i, axes: int, age: float,
		pulse_side: int, cell_size: float, stationary: bool, color: Color) -> void:
	var row := (axes & 1) != 0
	var column := (axes & 2) != 0
	var diagonal_order := mini(cell.x, cell.y) if row and column else (cell.x if row else cell.y)
	var start := float(diagonal_order) / maxf(pulse_side - 1, 1) * 0.106
	var energy := 0.30 if stationary else maxf(0.0, 1.0 - absf(age - start - 0.042) / 0.18)
	if energy <= 0.0:
		return
	var tile := Rect2(Vector2(cell) * cell_size, Vector2.ONE * cell_size)
	var center := tile.get_center()
	var well := tile.grow(-cell_size * 0.09)
	target.draw_rect(well, Color(color, energy * 0.17))
	target.draw_rect(well, Color(color, energy * 0.52), false, maxf(1.0, cell_size * 0.05))
	var half_length := cell_size * (0.29 if stationary else 0.24 + 0.09 * energy)
	var half_width := cell_size * 0.048
	var mark := Color(CLEAR_CORE, energy * 0.84)
	if row:
		target.draw_rect(Rect2(center - Vector2(half_length, half_width), Vector2(half_length, half_width) * 2), mark)
	if column:
		var span := half_length - half_width if row else half_length
		target.draw_rect(Rect2(center - Vector2(half_width, half_length), Vector2(half_width * 2, span)), mark)
		var lower := half_width if row else 0.0
		target.draw_rect(Rect2(center + Vector2(-half_width, lower), Vector2(half_width * 2, span)), mark)

func _draw_shards(target: Control, cell: Vector2i, axes: int, age: float, cell_size: float, color: Color) -> void:
	var beat := mini(cell.x, cell.y) if axes == 3 else (cell.x if axes == 1 else cell.y)
	var progress := (age - 0.004 * beat) / SHARD_LIFETIME
	if progress < 0.0 or progress >= 1.0:
		return
	var center := (Vector2(cell) + Vector2.ONE * 0.5) * cell_size
	var axis := Vector2(0.6, 0.8) if axes == 3 else (Vector2.DOWN if axes == 1 else Vector2.RIGHT)
	var across := axis.orthogonal()
	var distance := lerpf(0.095, 0.32, ease(progress, 0.42)) * cell_size
	var radius := lerpf(0.16, 0.04, progress) * cell_size
	var tint := Color(color.lerp(Color.WHITE, 0.14), 0.86 * (1.0 - progress))
	for side_sign in [-1.0, 1.0]:
		var shard: Vector2 = center + (axis * distance + across * cell_size * 0.08) * side_sign
		target.draw_colored_polygon(PackedVector2Array([
			shard - axis * radius, shard + across * radius * 0.68,
			shard + axis * radius * 0.78, shard - across * radius * 0.44,
		]), tint)
