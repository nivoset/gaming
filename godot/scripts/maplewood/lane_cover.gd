extends RefCounted

const Street := preload("res://scripts/maplewood/street.gd")
const Garden := preload("res://scripts/college/vegetation.gd")

## Alternate the house and fence edges. Keep the wheel tracks at z = ±26
## open for running, with cover beside the gates rather than across them.
static func build(map) -> void:
	_low_privet(map, Vector3(-36.8, 0.0, -27.10), "Market lane privet")
	_brick_planter(map, Vector3(-24.2, 0.0, -24.70), "West garden planter")
	_bin_screen(map, Vector3(-14.0, 0.0, -27.10), "North lane tool store", Color("#656953"))
	_brick_planter(map, Vector3(-5.65, 0.0, -27.10), "Bennett lane planter")
	_low_privet(map, Vector3(3.7, 0.0, -24.70), "North lane privet")
	_bin_screen(map, Vector3(9.3, 0.0, -24.70), "North lane bin screen", Color("#786047"))
	_brick_planter(map, Vector3(19.8, 0.0, -27.10), "North lane brick planter")
	_low_privet(map, Vector3(29.9, 0.0, -27.10), "North lane east privet")
	_bin_screen(map, Vector3(37.0, 0.0, -24.70), "East lane bin store", Color("#64706a"))

	_brick_planter(map, Vector3(-34.0, 0.0, 24.70), "Southwest garden planter")
	_bin_screen(map, Vector3(-26.0, 0.0, 27.10), "Southwest bin store", Color("#786047"))
	_low_privet(map, Vector3(-15.0, 0.0, 24.70), "Southwest lane privet")
	_brick_planter(map, Vector3(-6.0, 0.0, 27.10), "South lane brick planter")
	_bin_screen(map, Vector3(4.0, 0.0, 27.10), "South lane timber screen", Color("#64704d"))
	_low_privet(map, Vector3(10.0, 0.0, 27.10), "South lane privet")
	_brick_planter(map, Vector3(17.0, 0.0, 24.70), "South garden planter")
	_bin_screen(map, Vector3(24.0, 0.0, 24.70), "South lane refuse screen", Color("#71684d"))
	_low_privet(map, Vector3(36.0, 0.0, 27.10), "Southeast privet")


static func _low_privet(map, at: Vector3, label: String) -> void:
	var green := Color("#536d3c")
	var size := Vector3(2.05, 1.20, 1.0)
	var body: StaticBody3D = map.box(label, at + Vector3.UP * size.y * 0.5, size, green.darkened(0.18))
	# One mesh per hedge. Break up the outline on the ends where Kit peeks.
	var rng := RandomNumberGenerator.new()
	rng.seed = roundi(at.x * 173.0 + at.z * 19.0)
	var leaves := Garden._surface()
	for face in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK, Vector3.UP]:
		for i in (36 if face.x == 0 else 18):
			var point := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))
			point = (point.slide(face) + face) * size * 0.48
			Garden._spray(leaves, point, face, 0.15, 12, 0.18, green, rng)
	Garden._install(body, "Clipped privet leaves", leaves.commit(), true)


static func _brick_planter(map, at: Vector3, label: String) -> void:
	var size := Vector3(1.78, 1.18, 1.0)
	var brick := Color("#a86952")
	map.box(label, at + Vector3.UP * 0.59, size, Color("#806752"), true, &"matte_plaster")
	# Lay a running bond around all four sides. End courses use half bricks.
	var courses: Array[Transform3D] = []
	for face in 4:
		var basis := Basis(Vector3.UP, face * PI / 2.0)
		var columns := 4 if face % 2 == 0 else 2
		var span := size.x if face % 2 == 0 else size.z
		var depth := size.z if face % 2 == 0 else size.x
		for row in 5:
			var count := columns + row % 2
			for j in count:
				var half := count > columns and (j == 0 or j == columns)
				var width := span / columns * (0.5 if half else 1.0)
				var x := (j - (count - 1) * 0.5) * span / columns
				if half:
					x -= signf(x) * width * 0.5
				var local := Vector3(x, (row + 0.5) * 0.22, depth / 2)
				courses.append(Transform3D(basis.scaled_local(Vector3(width - 0.014, 0.206, 0.027)), basis * local))
	var bricks := Street.box_batch(map, label + " brickwork", at, courses.size(), Vector3.ONE, Color.WHITE, true, &"matte_plaster")
	for i in courses.size():
		bricks.set_instance_transform(i, courses[i])
		bricks.set_instance_color(i, brick.lightened(0.035 * ((i * 7) % 5 - 2)))
	map.box(label + " coping stone", at + Vector3.UP * 1.14, Vector3(1.86, 0.08, 1.06),
		Color("#b09b7c"), false, &"matte_plaster")
	map.box(label + " garden soil", at + Vector3.UP * 1.18, Vector3(1.64, 0.02, 0.82), Color("#4c372d"), false)
	Garden.planting(map, label + " geraniums", at + Vector3.UP * 1.18, Vector2(1.55, 0.65),
		roundi(at.x * 271.0 + at.z * 29.0), true)


static func _bin_screen(map, at: Vector3, label: String, paint: Color) -> void:
	var frame := paint.darkened(0.35)
	var size := Vector3(2.18, 1.76, 1.0)
	map.box(label, at + Vector3.UP * size.y * 0.5, size, frame, true, &"matte_wood")
	# A pair of long faces with nine boards each and two four-board returns.
	var boards := Street.box_batch(map, label + " boards", at, 26, Vector3.ONE, Color.WHITE, true)
	var nails := Street.box_batch(map, label + " nails", at, 52, Vector3(0.025, 0.025, 0.015), Color("#b7a17a"))
	var index := 0
	for face in 4:
		var basis := Basis(Vector3.UP, face * PI / 2.0)
		var count := 9 if face % 2 == 0 else 4
		var width := (size.x if face % 2 == 0 else size.z) / count
		var depth := size.z if face % 2 == 0 else size.x
		for i in count:
			var local := Vector3((i - (count - 1) * 0.5) * width, 0.86, depth / 2 + 0.012)
			boards.set_instance_transform(index, Transform3D(basis.scaled_local(Vector3(width - 0.012, 1.62, 0.035)), basis * local))
			boards.set_instance_color(index, paint.lightened(0.045 * (i % 3 - 1)))
			for row in 2:
				var head := local + Vector3(0, -0.57 + row * 1.14, 0.022)
				nails.set_instance_transform(2 * index + row, Transform3D(basis, basis * head))
			index += 1
	for y: float in [0.12, 1.60]:
		map.box(label + " rail", at + Vector3.UP * y, Vector3(2.28, 0.105, 1.10), frame, false, &"matte_wood")
	map.box(label + " cap", at + Vector3.UP * 1.73, Vector3(2.30, 0.08, 1.12), paint.lightened(0.13), false, &"matte_wood")
