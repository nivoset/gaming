extends RefCounted

const SHAPES := ["bar", "square", "T", "L", "mirrored L", "S", "Z"]
const COLORS := ["Mint", "Gold", "Lavender", "Coral", "Light blue", "Pink", "Lime"]
const STEM_DIRECTIONS := ["down", "left", "up", "right"]
const HOOK_CORNERS := ["top right", "bottom right", "bottom left", "top left"]
const EXPLORE_HELP := "Glide over the board to hear pieces and gaps. Pause for row and column. Tap a button once to hear it. Tap it again to use it."
const MODE_ON := "Explore by touch is on."

static func position(cell: Vector2i) -> String:
	return "Row %d, column %d." % [cell.y + 1, cell.x + 1]

static func tile_label(piece: Dictionary) -> String:
	if piece.is_empty():
		return "Empty"
	var label := "%s %s, piece %d" % [COLORS[piece.kind], SHAPES[piece.kind], piece.id]
	if piece.cells.size() < 4:
		label += ", %d-tile fragment" % piece.cells.size()
	return label

static func direction_label(direction: String) -> String:
	return "Slide pieces " + direction.to_lower()

static func next_piece(kind: int, rotation: int) -> String:
	var shape: String = SHAPES[kind]
	match kind:
		0, 5, 6:
			var alignment := "horizontal" if rotation % 2 == 0 else "vertical"
			return "Next: %s %s." % [alignment, shape]
		2:
			return "Next: T, stem %s." % STEM_DIRECTIONS[rotation]
		3, 4:
			var corner: String = HOOK_CORNERS[(rotation + (3 if kind == 4 else 0)) % 4]
			return "Next: %s, hook %s." % [shape, corner]
	return "Next: square."

static func turn(direction: String, outcome: Dictionary, score: int, lost: bool, next: String) -> String:
	var parts: Array[String] = []
	if outcome.slides > 0:
		parts.append("Slid %s." % direction.to_lower())
	elif not lost:
		parts.append("Nothing shifted. Piece placed.")

	var rows := 0
	var columns := 0
	for frame in outcome.frames:
		if not frame.has("marks"):
			continue
		var row_indices := {}
		var column_indices := {}
		for cell: Vector2i in frame.marks:
			var axes: int = frame.marks[cell]
			if axes & 1:
				row_indices[cell.y] = true
			if axes & 2:
				column_indices[cell.x] = true
		rows += row_indices.size()
		columns += column_indices.size()
	if rows > 0 or columns > 0:
		var cleared: Array[String] = []
		if rows > 0:
			cleared.append("one row" if rows == 1 else "%d rows" % rows)
		if columns > 0:
			cleared.append("one column" if columns == 1 else "%d columns" % columns)
		parts.append("Cleared %s." % " and ".join(cleared))
		if not lost:
			parts.append("Score %d." % score)

	if lost:
		parts.append("Game over. No room for the next piece. Final score %d." % score)
	else:
		parts.append(next)
	return " ".join(parts)
