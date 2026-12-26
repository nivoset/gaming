extends Control

const Symbols := preload("res://scripts/indicators/symbols.gd")
var item: Dictionary
var background := StyleBoxFlat.new()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	background.bg_color = Symbols.INK


func present(marker: Dictionary) -> void:
	item = marker
	self_modulate.a = item.alpha
	show()
	queue_redraw()


func _draw() -> void:
	var box: Rect2 = item.box
	var d: float = item.diameter
	var at := box.position + Vector2(d/2, d/2)
	if not item.text.is_empty():
		background.set_corner_radius_all(roundi(d/3))
		var h := d * 0.83
		draw_style_box(background, Rect2(at.x, at.y-h/2, box.size.x-d/2, h))
		var font := get_theme_default_font()
		var baseline := at.y + (font.get_ascent(item.font_size)-font.get_descent(item.font_size))*0.5
		draw_string(font, Vector2(at.x+d/2+5, baseline), item.text, HORIZONTAL_ALIGNMENT_LEFT, -1, item.font_size, Symbols.PAPER)
	Symbols.draw(self, at, item.kind, d)
