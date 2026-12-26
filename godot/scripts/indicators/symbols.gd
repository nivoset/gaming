extends RefCounted

const Reaction := preload("res://scripts/indicators/reaction.gd")
const Kind := Reaction.Kind
const INK := Color("#142021")
const PAPER := Color("#fff3d3")
const MINT := Color("#92e0c2")
const GOLD := Color("#ffd079")
const CORAL := Color("#ff8369")


static func _line(canvas: Control, points: Array, width: float) -> void:
	canvas.draw_polyline(PackedVector2Array(points), INK, width, true)
	for point in points:
		canvas.draw_circle(point, width / 2.0, INK, true, -1, true)


static func _eye(canvas: Control) -> void:
	var outline := PackedVector2Array()
	for i in 40:
		var a := TAU * i / 40
		outline.append(Vector2(cos(a) * 15, sin(a) * 10 * (1.0 - 0.38 * absf(cos(a)))))
	canvas.draw_colored_polygon(outline, INK)
	canvas.draw_circle(Vector2.ZERO, 7, PAPER, true, -1, true)
	canvas.draw_circle(Vector2.ZERO, 4.4, INK, true, -1, true)


static func _police_badge(canvas: Control, diameter: float) -> void:
	# Keep a continuous dark outline around the metal, even at 75% scale.
	var shield := PackedVector2Array([
		Vector2(0, -14), Vector2(4, -11), Vector2(8, -10), Vector2(12, -10),
		Vector2(11, 0), Vector2(10, 4), Vector2(8, 8), Vector2(5, 11),
		Vector2(0, 14), Vector2(-5, 11), Vector2(-8, 8), Vector2(-10, 4),
		Vector2(-11, 0), Vector2(-12, -10), Vector2(-8, -10), Vector2(-4, -11)
	])
	canvas.draw_colored_polygon(shield, INK)
	shield.append(shield[0])
	canvas.draw_polyline(shield, INK, 1.0, true)

	# A fixed upper-left light gives the bevel a warm edge without flashing.
	var rim := Transform2D.IDENTITY.scaled(Vector2.ONE * 0.78) * shield
	var brass := Color("#bd9557")
	var shade := Color("#755835")
	var rim_colors := PackedColorArray([
		PAPER, GOLD, brass, GOLD, shade, shade, brass, GOLD, brass,
		shade, brass, GOLD, PAPER, PAPER, GOLD, PAPER, PAPER
	])
	canvas.draw_polyline_colors(rim, rim_colors, 1.65, true)
	var sheen := smoothstep(26.0, 36.0, diameter)
	if sheen <= 0.0:
		return
	# A soft diagonal reflection across the face of the shield.
	canvas.draw_polygon(PackedVector2Array([
		Vector2(-7.4, -5.8), Vector2(0, -9.2), Vector2(6.9, -5.8),
		Vector2(-5.8, 3.8), Vector2(-7.0, 0)
	]), PackedColorArray([
		INK, INK.lerp(Color("#486366"), sheen), INK.lerp(Color("#263c3d"), sheen),
		INK.lerp(Color("#506c70"), sheen), INK.lerp(Color("#789294"), sheen)
	]))


# Local coordinates span 48 design pixels. The same drawings appear in the
# settings key and in the field, with no symbol-font or emoji dependency.
static func draw(canvas: Control, at: Vector2, kind: int, diameter: float) -> void:
	canvas.draw_set_transform(at, 0, Vector2.ONE * diameter / 48)
	var fill := MINT if kind <= Kind.RELIEVED else (CORAL if kind >= Kind.ALARMED else GOLD)
	canvas.draw_circle(Vector2(0, 1), 24, INK, true, -1, true)
	canvas.draw_circle(Vector2.ZERO, 22, PAPER, true, -1, true)
	canvas.draw_circle(Vector2.ZERO, 20, INK, true, -1, true)
	canvas.draw_circle(Vector2.ZERO, 18.5, fill, true, -1, true)
	match kind:
		Kind.CONFIRMED:
			_police_badge(canvas, diameter)
		Kind.HAPPY:
			for x in [-6, 6]:
				canvas.draw_circle(Vector2(x, -5), 2.4, INK, true, -1, true)
			canvas.draw_arc(Vector2.ZERO, 10, 0.32, PI-0.32, 20, INK, 3.3, true)
		Kind.FRIENDLY:
			canvas.draw_circle(Vector2(-5,-2), 8, INK, true, -1, true)
			canvas.draw_circle(Vector2(5,-2), 8, INK, true, -1, true)
			canvas.draw_rect(Rect2(-5,-10,10,16), INK)
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(-7,3), Vector2(-8,12), Vector2(4,3)]), INK)
			for x in [-6, 0, 6]:
				canvas.draw_circle(Vector2(x,-2), 1.65, PAPER, true, -1, true)
		Kind.RELIEVED:
			_line(canvas, [Vector2(-10,0), Vector2(-3,7), Vector2(10,-7)], 4.5)
		Kind.CURIOUS:
			canvas.draw_arc(Vector2(0,-5), 6, -PI, 1.07, 24, INK, 4.5, true)
			_line(canvas, [Vector2(3,0), Vector2(0,2), Vector2(0,4)], 4.5)
			canvas.draw_circle(Vector2(0,11), 2.7, INK, true, -1, true)
		Kind.SEARCHING:
			canvas.draw_circle(Vector2(-3,-3), 8, INK, false, 4, true)
			_line(canvas, [Vector2(3,3), Vector2(11,11)], 5)
		Kind.SUSPICIOUS:
			_eye(canvas)
		Kind.ALARMED:
			_line(canvas, [Vector2(0,-11), Vector2(0,3)], 5.5)
			canvas.draw_circle(Vector2(0,11), 3, INK, true, -1, true)
	canvas.draw_set_transform(Vector2.ZERO)
