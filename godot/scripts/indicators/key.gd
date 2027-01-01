extends Control

const Symbols := preload("res://scripts/indicators/symbols.gd")
const Reaction := preload("res://scripts/indicators/reaction.gd")
const Prefs := preload("res://scripts/indicators/preferences.gd")
var preferences: Prefs


func _draw() -> void:
	var font := get_theme_default_font()
	for i in range(1, Reaction.TITLES.size()):
		var center := Vector2(22, 22 + (i-1) * 47)
		Symbols.draw(self, center, i, 39)
		var pos := center + Vector2(33, 6)
		draw_string(font, pos, Reaction.TITLES[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Symbols.PAPER)
		var distance: float = Reaction.METRES[i] * preferences.factor("distance")
		var text := "%s m" % distance
		draw_string(font, Vector2(size.x-76,pos.y), text, HORIZONTAL_ALIGNMENT_RIGHT, 76, 16, Symbols.GOLD)
