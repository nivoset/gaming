extends Control

const Destinations := preload("res://scripts/indicators/destinations.gd")
const Indicators := preload("res://scripts/indicators/overlay.gd")
const Paper := preload("res://scripts/den_paper.gd")
const Symbols := preload("res://scripts/indicators/symbols.gd")
const FONT_SIZE := 16
const PLATE := Color("#102925f5")

var destinations := Destinations.new()
var indicators: Indicators
var markers: Array[Dictionary] = []
var _camera: Camera3D


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func refresh(mission: Destinations.Mission, held: bool) -> void:
	visible = held and mission.player.camera.current
	markers.clear()
	if visible:
		_camera = mission.player.camera
		destinations.update(mission)
		queue_redraw()
	else:
		destinations.points.clear()


func _project(at: Vector3, bounds: Rect2) -> Dictionary:
	var local := _camera.to_local(at)
	var center := size * 0.5
	var pos: Vector2
	var direction := Vector2.ZERO
	if local.z >= -_camera.near:
		# Never mirror the projection of a point behind the camera.
		direction = Vector2(local.x, maxf(local.z, 0.01) - local.y).normalized()
		if direction.is_zero_approx():
			direction = Vector2.DOWN
	else:
		pos = _camera.unproject_position(at)
		if not bounds.has_point(pos):
			direction = (pos - center).normalized()
	if direction != Vector2.ZERO:
		var edge := bounds.end if direction.y >= 0.0 else bounds.position
		var dy := absf(edge.y - center.y) / maxf(absf(direction.y), 0.001)
		var dx := bounds.size.x * 0.5 / maxf(absf(direction.x), 0.001)
		pos = center + direction * minf(dx, dy)
	return {"pos": pos, "direction": direction}


func _layout() -> void:
	markers.clear()
	var bounds := Rect2(Vector2(24, 84), size - Vector2(48, 176))
	var occupied: Array[Rect2] = []
	for panel in indicators.panels:
		if is_instance_valid(panel) and panel.visible:
			occupied.append(panel.get_rect().grow(8))
	for badge in indicators.markers:
		occupied.append(badge.box.grow(4))
	for point in destinations.points:
		var mark := _project(point.at, bounds)
		var pos: Vector2 = mark.pos
		# An objective under the open notes needs the same guidance as one
		# beyond the screen. Put the arrow on its label so it stays visible.
		if mark.direction == Vector2.ZERO and occupied.any(func(rect): return rect.has_point(pos)):
			mark.direction = (pos - size * 0.5).normalized()
		var delta: Vector3 = point.at - _camera.global_position
		var floor_hint := "  UP" if delta.y > 2.05 else ("  DOWN" if delta.y < -2.05 else "")
		var metres := "%.1f m" % delta.length() if delta.length() < 10.0 else "%d m" % roundi(delta.length())
		var text: String = point.title.to_upper() + floor_hint + "  " + metres
		var offscreen: bool = mark.direction != Vector2.ZERO
		var width := Paper.TYPE.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x + (50 if offscreen else 24)
		var extent := Vector2(width, 30)
		# Stack coincident bearings, e.g. the three houses from the market.
		var origin := pos - Vector2(width * 0.5, 15 if offscreen else 49)
		var box := Rect2()
		for i in range(30):
			var shift := 0.0 if i == 0 else (1.0 if i % 2 else -1.0) * ceilf(i * 0.5) * 38.0
			var slot := (origin + Vector2(0, shift)).clamp(bounds.position, bounds.end - extent)
			var candidate := Rect2(slot.round(), extent)
			if not offscreen and candidate.grow(12).has_point(pos):
				continue
			if not occupied.any(func(other): return candidate.grow(3).intersects(other)):
				box = candidate
				break
		if not box.has_area():
			continue
		occupied.append(box)
		mark.merge({"box": box, "text": text, "ink": point.ink})
		markers.append(mark)


func _draw() -> void:
	if not is_instance_valid(_camera):
		return
	_layout()
	for mark in markers:
		var box: Rect2 = mark.box
		var pos: Vector2 = mark.pos
		var tip := pos.clamp(box.position + Vector2.ONE * 5, box.end - Vector2.ONE * 5)
		if mark.direction == Vector2.ZERO:
			draw_line(tip, pos, Symbols.INK, 4, true)
			draw_line(tip, pos, mark.ink, 1.5, true)
			var diamond := PackedVector2Array([pos + Vector2.UP * 9, pos + Vector2.RIGHT * 9,
				pos + Vector2.DOWN * 9, pos + Vector2.LEFT * 9, pos + Vector2.UP * 9])
			draw_polyline(diamond, Symbols.INK, 6, true)
			draw_polyline(diamond, mark.ink, 3, true)
	for mark in markers:
		var box: Rect2 = mark.box
		draw_rect(box, PLATE)
		draw_rect(Rect2(box.position, Vector2(4, box.size.y)), mark.ink)
		var dir: Vector2 = mark.direction
		var inset := 13
		if dir != Vector2.ZERO:
			var right := dir.x > 0.0
			var pos := box.position + Vector2(box.size.x - 17 if right else 21, 15)
			var arrow := PackedVector2Array([pos + dir.rotated(2.3) * 9, pos + dir * 6, pos + dir.rotated(-2.3) * 9])
			draw_polyline(arrow, mark.ink, 3, true)
			if not right:
				inset += 26
		draw_string(Paper.TYPE, box.position + Vector2(inset, 20), mark.text, HORIZONTAL_ALIGNMENT_LEFT,
			-1, FONT_SIZE, mark.ink)
