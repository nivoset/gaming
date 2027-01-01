extends Control

const Mission := preload("res://scripts/mission.gd")
const Symbols := preload("res://scripts/indicators/symbols.gd")

enum Sight { QUIET, BLENDING, SCREENED, WATCHED, IDENTIFIED }
const TITLES := ["Unseen", "In group", "Screened", "Watched", "Spotted"]
const Style := preload("res://scripts/indicators/preferences.gd").Style
const ENAMEL := Color("#122927")
const STOCK := Color("#f4dfaf")
const BRASS := Color("#cfac68")

var style := Style.ENAMEL

var sight := Sight.QUIET
var evidence := false
var _scale := 1.0
var _labels := false


func configure(factor: float, labels: bool, selected: Style) -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	style = selected
	_scale = factor
	_labels = labels
	size = (Vector2(208, 80) if labels else Vector2(112, 52)) * factor
	set_anchors_and_offsets_preset(PRESET_TOP_RIGHT, PRESET_MODE_KEEP_SIZE)
	position += Vector2(-22, 20)


func update(mission: Mission) -> void:
	var next := Sight.QUIET
	if not mission.groups.screen.is_empty():
		next = Sight.BLENDING
	# A second sightline takes priority over the person the group blocks.
	for guard in mission._guards:
		if guard.reaction.kind == Mission.Guard.Cue.CONFIRMED:
			next = Sight.IDENTIFIED
			break
		if guard.observing:
			next = Sight.WATCHED
		elif guard.screened and next != Sight.WATCHED:
			next = Sight.SCREENED
	if (mission.trespass_witness or (mission.clean and mission.clean.watched())) and next < Sight.WATCHED:
		next = Sight.WATCHED
	if next != Sight.IDENTIFIED and mission._visitors.any(func(v): return v.reaction.kind == Mission.Guard.Cue.CONFIRMED):
		next = Sight.IDENTIFIED
	var recorded := mission.evidence_recorded()
	if sight != next or evidence != recorded:
		sight = next
		evidence = recorded
		queue_redraw()


func _draw() -> void:
	var ink := Symbols.PAPER
	match sight:
		Sight.BLENDING, Sight.SCREENED: ink = Symbols.MINT
		Sight.WATCHED: ink = Symbols.GOLD
		Sight.IDENTIFIED: ink = Symbols.CORAL
	var record := Symbols.CORAL if evidence else Symbols.PAPER
	if style == Style.CASE_FILE:
		ink = Color("#932813") if sight >= Sight.WATCHED else Symbols.INK
		record = Color("#932813") if evidence else Symbols.INK
	var scale_by := Vector2.ONE * _scale
	var stride := 104 if _labels else 52
	var center := Vector2(52 if _labels else 30, 26)
	draw_set_transform(center * _scale, 0, scale_by)
	_mount(stride)
	_sight(ink)
	center.x += stride
	draw_set_transform(center * _scale, 0, scale_by)
	_record(record)
	draw_set_transform(Vector2.ZERO)
	if _labels:
		var font := get_theme_default_font()
		for i in 2:
			var title: String = TITLES[sight] if i == 0 else ("Evidence" if evidence else "Clean")
			var pos := Vector2(104*i, 71) * _scale
			var px := roundi(16 * _scale)
			draw_string_outline(font, pos, title, HORIZONTAL_ALIGNMENT_CENTER, 104*_scale, px, 5, Symbols.INK)
			draw_string(font, pos, title, HORIZONTAL_ALIGNMENT_CENTER, 104*_scale, px, Symbols.PAPER)


func _mount(stride: int) -> void:
	var plate := Rect2(-29, -25, stride+58, 50)
	var box := StyleBoxFlat.new()
	box.shadow_color = Color("#00000080")
	box.shadow_offset = Vector2(0, 2)
	box.shadow_size = 2
	box.set_border_width_all(1)
	match style:
		Style.ENAMEL:
			box.bg_color = ENAMEL
			box.border_color = BRASS
			box.set_corner_radius_all(10)
			draw_style_box(box, plate)
			for x in [0, stride]:
				draw_circle(Vector2(x,0), 20, Color("#0a1919"), true, -1, true)
				draw_arc(Vector2(x,0), 20, 0, TAU, 48, Color("#9d8152"), 1.5, true)
				draw_arc(Vector2(x,0), 20, PI+0.3, TAU-0.8, 24, STOCK, 1.6, true)
			for y in [-16, 16]:
				var screw := Vector2(stride/2.0, y)
				draw_circle(screw, 2.1, BRASS, true, -1, true)
				draw_line(screw-Vector2.ONE, screw+Vector2.ONE, ENAMEL, 1, true)
		Style.CASE_FILE:
			box.bg_color = STOCK
			box.border_color = Color("#362916")
			draw_style_box(box, plate)
			draw_rect(Rect2(-27,-23,stride+54,4), Color("#993824"))
			draw_rect(Rect2(-27,20,stride+54,1), Color("#ac7950"))
			for y in range(-16, 18, 5):
				draw_rect(Rect2(stride/2.0,y,1.5,3), Color("#795a39"))
		Style.VIEWFINDER:
			box.bg_color = Color("#101316eb")
			box.border_color = Color("#0b0e10")
			box.set_corner_radius_all(3)
			draw_style_box(box, plate)
			for x in [-1, 1]:
				for y in [-1, 1]:
					var tip := Vector2(-24 if x == -1 else stride+24, y*20)
					draw_line(tip, tip-Vector2(x*10,0), STOCK, 2)
					draw_line(tip, tip-Vector2(0,y*9), STOCK, 2)
			for i in range(-2, 3):
				var w := 5 if i == 0 else 2
				draw_rect(Rect2(stride/2.0-w,i*6,2*w,1.5), BRASS)


func _sight(ink: Color) -> void:
	match sight:
		Sight.QUIET:
			draw_arc(Vector2(0,-10), 14, 0.53, PI-0.53, 24, ink, 2.5, true)
			for i in [-1, 0, 1]:
				draw_line(Vector2(7*i, 3-2*abs(i)), Vector2(9*i, 8-2*abs(i)), ink, 2.1, true)
		Sight.BLENDING:
			for i in [-1, 1]:
				draw_circle(Vector2(6*i,-4), 4, ink, true, -1, true)
				draw_arc(Vector2(6*i,8), 6, PI, TAU, 16, ink, 2.2, true)
		_:
			var outline := PackedVector2Array()
			for i in 41:
				var a := TAU * i / 40
				outline.append(Vector2(13*cos(a), 8*sin(a)*(1-0.4*absf(cos(a)))))
			draw_polyline(outline, ink, 2, true)
			draw_circle(Vector2.ZERO, 4, ink, true, -1, true)
			if sight == Sight.SCREENED:
				draw_line(Vector2(-10,10), Vector2(10,-10), STOCK if style == Style.CASE_FILE else Symbols.INK, 5, true)
				draw_line(Vector2(-10,10), Vector2(10,-10), ink, 2.5, true)
			elif sight == Sight.IDENTIFIED:
				for x in [-1,0,1]:
					draw_line(Vector2(6*x,-10), Vector2(8*x,-14), ink, 2, true)


func _record(ink: Color) -> void:
	# A folded report with a large mark remains readable without the color change.
	draw_polyline(PackedVector2Array([Vector2(-10,-13), Vector2(3,-13),
		Vector2(10,-6), Vector2(10,13), Vector2(-10,13), Vector2(-10,-13)]), ink, 2, true)
	draw_polyline(PackedVector2Array([Vector2(3,-12), Vector2(3,-6), Vector2(9,-6)]), ink, 2, true)
	if evidence:
		draw_line(Vector2(0,-4), Vector2(0,4), ink, 3.4, true)
		draw_circle(Vector2(0,8), 1.9, ink, true, -1, true)
	else:
		draw_polyline(PackedVector2Array([Vector2(-6,2), Vector2(-2,6), Vector2(6,-2)]), ink, 2.8, true)
