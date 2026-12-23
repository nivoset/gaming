extends RefCounted

# Compact practical fixtures and locally ranged pools keep Bennett's rooms
# readable without spending the Compatibility renderer's per-mesh light budget.
static func build(map) -> void:
	var bronze := Color("#725335")
	var brass := Color("#b18a4d")
	var glass := Color("#f4d99b")
	var warm := Color("#ffd39a")
	var energy := 1.0 if map.after_dark else 0.48
	var reach := 4.6 if map.after_dark else 3.4

	# Original-inspired bronze downlight over the front door, tucked beneath lintel.
	map.box("Bennett bronze porch downlight canopy", Vector3(-2.0, 3.02, -7.02), Vector3(0.42, 0.1, 0.28), bronze, false)
	map.box("Bennett bronze porch downlight rim", Vector3(-2.0, 2.95, -7.02), Vector3(0.3, 0.045, 0.2), brass, false)
	map.box("Bennett porch downlight lens", Vector3(-2.0, 2.915, -7.02), Vector3(0.19, 0.025, 0.12), glass, false)
	map.practical("Bennett porch downlight", Vector3(-2.0, 2.82, -7.05), warm, energy, reach + 0.8)

	# Shallow ceiling fixtures sit just below the room ceilings/slab undersides.
	map.box("Bennett hall ceiling lamp", Vector3(-2.2, 2.83, -10.1), Vector3(0.34, 0.08, 0.34), brass, false)
	map.practical("Bennett hall practical", Vector3(-2.2, 2.68, -10.1), warm, energy, reach)

	# Stair light is above the lower run and remains clear of the landing rail.
	map.box("Bennett stair ceiling lamp", Vector3(-5.2, 2.82, -17.0), Vector3(0.3, 0.07, 0.3), brass, false)
	map.practical("Bennett stair practical", Vector3(-5.2, 2.65, -17.0), warm, energy * 0.9, reach)

	# Garage task light lands on the existing east-wall workbench at x=9.55.
	map.box("Bennett garage task lamp", Vector3(9.15, 2.8, -16.0), Vector3(0.38, 0.1, 0.32), brass, false)
	map.practical("Bennett workbench practical", Vector3(9.15, 2.62, -16.0), warm, energy * 1.05, 3.8 if map.after_dark else 3.0)

	# Rear threshold pool supports the back door approach without reaching the kitchen.
	map.box("Bennett rear threshold ceiling lamp", Vector3(-2.0, 2.82, -22.7), Vector3(0.32, 0.07, 0.3), brass, false)
	map.practical("Bennett rear threshold practical", Vector3(-2.0, 2.66, -22.7), warm, energy, reach)
