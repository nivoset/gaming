extends RefCounted

const GARAGE_FRONT := -8.45
const GARAGE_BACK := -23.5
const PORCH_POST := -6.91


static func build(map) -> void:
	var siding := Color("#86a99f")
	var inner := Color("#d7cbb5")
	var floor := Color("#786a59")
	var roof := Color("#41595d")
	var concrete := Color("#77736b")
	var rail := Color("#564b40")
	map.box("Bennett ground floor", Vector3(-1.5, -0.16, -15.55), Vector3(13.6, 0.34, 16.7), floor)
	map.wall("Bennett south wall", Vector3(-1.5, 1.55, -7.2), Vector3(13.6, 3.1, 0.30), siding,
		[Rect2(-5.85, 1.01, 1.5, 1.28), Rect2(-2.7, 0.0, 1.4, 2.1), Rect2(1.75, 1.01, 1.5, 1.28)], 1)
	map.door("bennett_front", Vector3(-2.0, 1.05, -7.2), Vector3(1.4, 2.1, 0.22), true, false)
	map.window("Bennett front left window", Vector3(-5.1, 1.65, -7.2), Vector3(1.5, 1.28, 0.16))
	map.window("Bennett front right window", Vector3(2.5, 1.65, -7.2), Vector3(1.5, 1.28, 0.16))
	map.wall("Bennett west wall", Vector3(-8.3, 1.55, -15.55), Vector3(0.30, 3.1, 16.7), siding,
		[Rect2(-14.15, 0.98, 1.7, 1.24)], -1)
	map.window("Bennett west sitting window", Vector3(-8.3, 1.6, -13.3), Vector3(0.16, 1.24, 1.7))
	map.wall("Bennett east wall", Vector3(5.3, 1.55, -15.55), Vector3(0.30, 3.1, 16.7), siding,
		[Rect2(-20.7, 0, 1.2, 2.1)])
	map.door("bennett_garage_inner", Vector3(5.3, 1.05, -20.1), Vector3(0.2, 2.1, 1.2), true, true)
	map.wall("Bennett north wall", Vector3(-1.5, 1.55, -23.9), Vector3(13.6, 3.1, 0.30), siding,
		[Rect2(-2.75, 0.0, 1.5, 2.1), Rect2(1.7, 1.0, 1.6, 1.2)])
	map.door("bennett_rear", Vector3(-2.0, 1.05, -23.9), Vector3(1.5, 2.1, 0.22), true, true)
	map.window("Bennett kitchen window", Vector3(2.5, 1.6, -23.9), Vector3(1.6, 1.2, 0.16))
	map.box("Bennett hall divider", Vector3(-0.2, 1.5, -10.7), Vector3(0.22, 3.0, 6.4), inner)
	map.box("Bennett stair west wall", Vector3(-6.3, 1.5, -16.4), Vector3(0.22, 3.0, 6.8), inner)
	map.box("Bennett kitchen divider west", Vector3(-1.4, 1.5, -17.35), Vector3(0.22, 3.0, 3.8), inner)
	map.box("Bennett kitchen divider east", Vector3(2.6, 1.5, -17.35), Vector3(0.22, 3.0, 3.8), inner)
	map.box("Bennett mudroom divider", Vector3(3.55, 1.5, -21.55), Vector3(3.5, 3.0, 0.22), inner)

	# Keep the garage behind the house line and the full two-metre pavement clear.
	var garage_z := (GARAGE_FRONT + GARAGE_BACK) * 0.5
	var depth := GARAGE_FRONT - GARAGE_BACK
	map.box("Bennett garage slab", Vector3(7.9, -0.16, garage_z), Vector3(5.2, 0.34, depth), concrete)
	map.wall("Bennett garage east wall", Vector3(10.5, 1.55, garage_z), Vector3(0.30, 3.1, depth), siding,
		[Rect2(-22.45, 0.0, 1.20, 2.12)], 1)
	map.door("bennett_garage_side", Vector3(10.5, 1.06, -21.85), Vector3(0.18, 2.12, 1.20), false, false)
	map.box("Bennett garage rear wall", Vector3(7.9, 1.55, GARAGE_BACK), Vector3(5.2, 3.1, 0.30), siding)
	map.wall("Bennett garage frontage", Vector3(7.9, 1.55, GARAGE_FRONT), Vector3(5.2, 3.1, 0.30), siding,
		[Rect2(5.85, 0.0, 3.90, 2.32)], 1)
	map.door("bennett_garage_bay", Vector3(7.8, 1.16, GARAGE_FRONT), Vector3(3.90, 2.32, 0.22), true, false, false, true)
	map.box("Bennett garage roof", Vector3(7.9, 3.26, garage_z), Vector3(5.7, 0.32, depth + 0.45), roof)
	map.box("Bennett garage approach", Vector3(7.8, 0.01, (GARAGE_FRONT - 7.0) * 0.5),
		Vector3(4.45, 0.03, -7.0 - GARAGE_FRONT), concrete, false, &"concrete")

	# The four upper slabs bound a real stair void, from run start to landing.
	map.box("Bennett upper front slab", Vector3(-1.5, 3.08, -10.1), Vector3(13.6, 0.24, 5.8), floor)
	map.box("Bennett upper west slab", Vector3(-7.1, 3.08, -16.5), Vector3(2.4, 0.24, 7.0), floor)
	map.box("Bennett upper east slab", Vector3(0.6, 3.08, -16.5), Vector3(9.4, 0.24, 7.0), floor)
	map.box("Bennett upper rear slab", Vector3(-1.5, 3.08, -21.95), Vector3(13.6, 0.24, 3.9), floor)
	map.house_stair("Bennett west stair", Vector3(-5.0, 0.01, -13.0), Vector3(-5.0, 3.2, -20.0), 1.5, rail)
	for x in [-5.86, -4.14]:
		map.box("Bennett stair rail", Vector3(x, 3.68, -16.5), Vector3(0.12, 0.96, 7.0), rail)
	map.box("Bennett stair foot rail", Vector3(-5.0, 3.68, -12.97), Vector3(1.7, 0.96, 0.10), rail)
	map.box("Bennett upper bedroom divider", Vector3(-1.0, 4.7, -14.4), Vector3(0.22, 3.0, 5.3), inner)
	map.wall("Bennett front bedroom partition", Vector3(-4.65, 4.75, -12.82), Vector3(7.3, 3.1, 0.16), inner,
		[Rect2(-3.21, 3.2, 1.22, 2.10)])
	map.door("bennett_front_bedroom", Vector3(-2.6, 4.25, -12.82), Vector3(1.22, 2.1, 0.13), true, true)
	map.box("Bennett bath west partition", Vector3(2.10, 4.75, -22.15), Vector3(0.16, 3.1, 3.5), inner)
	map.wall("Bennett bath hall partition", Vector3(3.72, 4.75, -20.4), Vector3(3.24, 3.1, 0.16), inner,
		[Rect2(2.83, 3.2, 1.02, 2.1)])
	map.door("bennett_bath", Vector3(3.34, 4.25, -20.4), Vector3(1.02, 2.1, 0.13), false, false)
	map.wall("Bennett upper west wall", Vector3(-8.3, 4.75, -15.55), Vector3(0.30, 3.1, 16.7), siding, [], -1)
	map.box("Bennett upper east wall", Vector3(5.3, 4.75, -15.55), Vector3(0.30, 3.1, 16.7), siding)
	map.wall("Bennett upper north wall", Vector3(-1.5, 4.75, -23.9), Vector3(13.6, 3.1, 0.30), siding,
		[Rect2(-0.5, 4.1, 1.4, 1.2)])
	map.window("Bennett upper rear window", Vector3(0.2, 4.7, -23.9), Vector3(1.4, 1.2, 0.16))
	map.wall("Bennett upper south wall", Vector3(-1.5, 4.75, -7.2), Vector3(13.6, 3.1, 0.30), siding,
		[Rect2(-5.6, 4.1, 1.4, 1.2), Rect2(1.4, 4.1, 1.4, 1.2)], 1)
	map.window("Bennett southwest bedroom window", Vector3(-4.9, 4.7, -7.2), Vector3(1.4, 1.2, 0.16))
	map.window("Bennett southeast bedroom window", Vector3(2.1, 4.7, -7.2), Vector3(1.4, 1.2, 0.16))
	map.box("Bennett house cap", Vector3(-1.5, 6.35, -15.55), Vector3(14.0, 0.24, 17.0), roof)
	map.gable("Bennett shingle roof", Vector3(-1.5, 6.45, -15.55), 14.0, 17.0, 1.75, roof)
	map.box("Bennett porch awning", Vector3(-2.0, 2.69, -6.58), Vector3(5.05, 0.16, 1.24), roof)
	for x in [-4.15, 0.15]:
		map.box("Bennett porch post", Vector3(x, 1.3, PORCH_POST), Vector3(0.16, 2.60, 0.16), inner)
