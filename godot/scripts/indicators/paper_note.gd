extends MarginContainer

const WIDTH := 284.0
const STOCK := Color("#f4e5be")
const RULE := Color("#426c733e")
const SECONDS := 3.0
const FADE := 0.35

var heading := Label.new()
var body := Label.new()


func configure(typewriter: Font) -> void:
	hide()
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT)
	offset_left = 24
	offset_right = 24 + WIDTH
	offset_top = -24
	offset_bottom = -24
	grow_vertical = GROW_DIRECTION_BEGIN
	add_theme_constant_override("margin_left", 31)
	add_theme_constant_override("margin_right", 16)
	add_theme_constant_override("margin_top", 9)
	add_theme_constant_override("margin_bottom", 13)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	add_child(column)
	column.add_child(heading)
	heading.add_theme_font_override("font", typewriter)
	heading.add_theme_font_size_override("font_size", 14)
	heading.add_theme_color_override("font_color", Color("#873622"))
	column.add_child(body)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 17)
	body.add_theme_color_override("font_color", Color("#192f2c"))


func show_change(title: String, text: String, remaining: float) -> void:
	visible = remaining > 0.0
	if not visible:
		return
	if body.text != text or heading.text != title:
		heading.text = title
		body.text = text
		# Shrink back to a single line after a longer objective.
		offset_top = offset_bottom
	modulate.a = smoothstep(0.0, FADE, remaining)


func _draw() -> void:
	# A ruled pocket pad with punched binding holes and a folded lower corner.
	var corner := Vector2(size.x, size.y - 13)
	var foot := Vector2(size.x - 13, size.y)
	var paper := PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), corner, foot, Vector2(0, size.y)])
	draw_colored_polygon(Transform2D(0, Vector2(2, 3)) * paper, Color("#0d151568"))
	draw_colored_polygon(paper, STOCK)
	draw_rect(Rect2(20, 0, 1, size.y), Color("#ad513eaa"))
	for i in range(13, int(size.y)-5, 18):
		draw_circle(Vector2(9, i), 2.6, Color("#7a674d"), true, -1, true)
		draw_circle(Vector2(9, i+1), 2, Color("#473e2e"), true, -1, true)
	for y in range(30, int(size.y)-4, body.get_line_height() + body.get_theme_constant("line_spacing")):
		draw_line(Vector2(15,y), Vector2(size.x-9,y), RULE, 1)
	draw_colored_polygon(PackedVector2Array([corner, foot, size - Vector2(13,13)]), Color("#cfb684"))
