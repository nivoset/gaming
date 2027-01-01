extends PanelContainer

# Draw at the container's actual size so the rails and mat never stretch with
# a longer headline. Only the backing gets grain, leaving the live type crisp.
enum Kind { INDEX, FRAME, SLIP }
const FRAME_INSET := 57
const STOCK := Color("#f5e4bb")
const INK := Color("#302116")
const RED := Color("#8b301a")
const TYPE := preload("res://assets/den/courierprime.ttf")
const ROMAN := preload("res://assets/den/sourceserif4.ttf")
const BLACKLETTER := preload("res://assets/den/unifrakturmaguntia.ttf")
const TITLE := preload("res://assets/den/fraunces.ttf")
var kind: Kind


static func face(font: Font, weight: int) -> FontVariation:
	var variant := FontVariation.new()
	variant.base_font = font
	variant.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("weight"): weight}
	return variant


func _init(surface: Kind, width: int) -> void:
	kind = surface
	custom_minimum_size.x = width
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var base := StyleBoxFlat.new()
	base.bg_color = Color("#251209")
	base.shadow_color = Color("#100804b0")
	base.shadow_size = 16 if kind == Kind.FRAME else 9
	base.shadow_offset = Vector2(9, 12) if kind == Kind.FRAME else Vector2(5, 7)
	base.set_content_margin_all([30, FRAME_INSET, 14][kind])
	if kind == Kind.INDEX:
		base.content_margin_top = 36
		base.content_margin_bottom = 23
	add_theme_stylebox_override("panel", base)
	var grain := ShaderMaterial.new()
	grain.shader = preload("res://scripts/stock.gdshader")
	material = grain


func _draw() -> void:
	var paper := Rect2(Vector2.ZERO, size)
	if kind == Kind.FRAME:
		_frame(paper)
		return
	if kind == Kind.INDEX:
		draw_set_transform(Vector2(5, 4), 0.016)
		draw_rect(paper, Color("#b27a3d"))
		draw_set_transform(Vector2.ZERO)
	draw_rect(paper, STOCK)
	draw_rect(paper, Color("#c6a371"), false, 2)
	if kind == Kind.INDEX:
		for i in 3:
			draw_rect(Rect2(0, 7 + 4*i, size.x, 4), [RED, Color("#c26525"), Color("#db9f40")][i])
		# The rim of the drawing pin catches the lamplight.
		var pin := Vector2(size.x * 0.5, 15)
		draw_circle(pin + Vector2(2, 4), 10, Color("#44260b78"))
		draw_circle(pin, 10, Color("#5b3013"))
		draw_circle(pin, 9, Color("#e6b960"))
		draw_circle(pin, 7, Color("#9e6025"))
		draw_circle(pin + Vector2(-2, -3), 4, Color("#ffdd85"))
	else:
		draw_rect(Rect2(3, 0, 4, size.y), RED)
		# Short tabs of ageing tape attach the private note below the picture.
		for fraction in [0.18, 0.82]:
			draw_set_transform(Vector2(size.x * fraction, 0), (fraction - 0.5) * 0.18)
			draw_rect(Rect2(-36, -8, 72, 16), Color("#e5c988aa"))
			draw_rect(Rect2(-36, -8, 72, 16), Color("#ab81476c"), false, 1)
		draw_set_transform(Vector2.ZERO)


func _frame(bounds: Rect2) -> void:
	# Graduated mitred walnut moulding with a recessed brass bead.
	var rail := bounds
	var widths := [2, 2, 3, 1, 12, 2, 2, 1, 3, 2, 3]
	var tones := ["24150c", "a2693b", "61311b", "c18a4d", "713c22", "4d2512",
		"2b180d", "ebc16d", "a5682b", "f6cd7d", "432716"]
	for i in widths.size():
		var c := Color(tones[i])
		var inside := rail.grow(-widths[i])
		draw_rect(rail, c.darkened(0.3))
		draw_colored_polygon([rail.position, Vector2(rail.end.x, rail.position.y),
			Vector2(inside.end.x, inside.position.y), inside.position,
			Vector2(inside.position.x, inside.end.y), Vector2(rail.position.x, rail.end.y)], c)
		if i == 4:
			for j in range(1, 12):
				draw_rect(rail.grow(-j), Color(0.14, 0.04, 0.01, 0.12 + 0.09*sin(j*4.5)), false, 1)
		rail = inside
	draw_rect(rail, Color("#57432f"))
	draw_rect(rail.grow(-2), Color("#c9b68b"))
	draw_rect(rail.grow(-7), Color("#826240"), false, 1)
	draw_rect(rail.grow(-10), Color("#f9dda3"), false, 1)
	var sheet := rail.grow(-14)
	draw_rect(sheet.grow(2), Color("#756344"))
	draw_rect(sheet, Color("#f3e5c4"))
	# Black album corners hold the newsprint without covering the type.
	for corner in [sheet.position, sheet.end, Vector2(sheet.end.x, sheet.position.y), Vector2(sheet.position.x, sheet.end.y)]:
		var at: Vector2 = corner
		var dir := (bounds.get_center() - at).sign()
		draw_colored_polygon([at, at + Vector2(dir.x * 14, 0), at + Vector2(0, dir.y * 14)], Color("#392719"))
