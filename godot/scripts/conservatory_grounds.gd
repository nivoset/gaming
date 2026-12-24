extends RefCounted

var _world: Node3D
var _limestone: StandardMaterial3D
var _terrace: StandardMaterial3D
var _grass: StandardMaterial3D
var _concrete: StandardMaterial3D
var _bronze: StandardMaterial3D
var _pine: StandardMaterial3D
var _leaf: StandardMaterial3D
var _glass: StandardMaterial3D
var _light: StandardMaterial3D
var _clay: StandardMaterial3D

const IVORY := Color("#f3e4c8")
const TERRACE_AMBIENCE := preload("res://assets/audio/terrace_ambience.res")
const ARRIVAL_START := Vector3(0, 0.04, 63.0)
const SERVICE_START := Vector3(-23.7, 0.04, 63.0)


func _init(world: Node3D) -> void:
	_world = world
	_limestone = world._material(Color("#c9b899"))
	_terrace = world._material(Color("#9c927f"))
	_grass = world._material(Color("#465647"))
	_concrete = world._material(Color("#777e72"))
	_bronze = world._material(Color("#8a633d"))
	_pine = world._material(Color("#263c35"))
	_leaf = world._material(Color("#627347"))
	_glass = world._material(Color("#4b7772"))
	_glass.roughness = 0.56
	_clay = world._material(Color("#91614e"))
	_light = world._material(Color("#edc58b"))
	_light.emission_enabled = true
	_light.emission = Color("#ffcf88")
	_light.emission_energy_multiplier = 0.44
	_grain(_terrace, 0.16, 0.56)
	_grain(_limestone, 0.1, 0.78)
	_grain(_concrete, 0.2, 0.64)


func build() -> void:
	_world._solid("Estate grounds", Vector3(0, -0.35, 19), Vector3(76, 0.7, 100), _grass)
	_boundary()
	_south_entrances()
	_plaza()
	_delivery_court()
	_pavilion()


func _boundary() -> void:
	_world._solid("North estate wall", Vector3(0, 2.1, -21), Vector3(69, 4.2, 0.7), _pine)
	for side in [-1, 1]:
		_world._solid("Estate boundary", Vector3(side * 34, 1.55, 18.7), Vector3(0.8, 3.1, 79), _pine)
		for z in [-14.0, -4.0, 8.0, 21.0, 34.0, 48.0]:
			_tree(Vector3(side * 31, 0, z), 1.23)
		_world._oval(Vector3(side * 55, -1.5, -45), Vector3(59, 26, 41), _grass, _world)
		_world._oval(Vector3(side * 38, -2.0, -61), Vector3(50, 25, 28), _pine, _world)
	_world._solid("North garden boundary", Vector3(0, 1.5, -19.8), Vector3(34, 3, 0.65), _pine)


func _south_entrances() -> void:
	# Visitor gates at x=-4.8..4.8 and a separate service turn-in at x=-27.5..-19.9.
	for segment: Vector2 in [Vector2(-34, -27.5), Vector2(-19.9, -4.8), Vector2(4.8, 34)]:
		var center := (segment.x + segment.y) * 0.5
		var width := segment.y - segment.x
		_world._solid("South estate wall", Vector3(center, 0.92, 58), Vector3(width, 1.84, 0.78), _pine)
		_world._box("Estate wall coping", Vector3(center, 1.88, 58), Vector3(width, 0.12, 0.92), _limestone)
	_world._box("South approach road", Vector3(0, 0.012, 64.6), Vector3(68, 0.023, 6.3), _concrete)
	_world._box("Visitor gate drive", Vector3(0, 0.018, 58.8), Vector3(9.4, 0.024, 11.8), _concrete)
	_world._box("Visitor footway", Vector3(-3.9, 0.036, 58.6), Vector3(1.28, 0.022, 11.4), _limestone)
	_world._box("Service turn-in", Vector3(-23.7, 0.024, 55.6), Vector3(7.6, 0.032, 17.0), _concrete)
	for x in [-27.5, -19.9, -4.8, 4.8]:
		_world._solid("Gate pier", Vector3(x, 1.34, 58), Vector3(0.66, 2.68, 0.78), _limestone)
		_world._box("Gate pier cap", Vector3(x, 2.70, 58), Vector3(0.86, 0.15, 0.96), _bronze)
		var gate_length := 2.2 if x < -10.0 else 3.5
		var leaf: StaticBody3D = _world._solid("Open gate leaf", Vector3(x, 0.88, 58 - gate_length * 0.5), Vector3(0.10, 1.76, gate_length), _pine)
		(leaf.get_child(1) as MeshInstance3D).hide()
		for y in [0.26, 1.60]:
			_world._box("Iron gate rail", Vector3(x, y, 58 - gate_length * 0.5), Vector3(0.10, 0.10, gate_length), _bronze)
		for slat in range(ceili(gate_length / 0.28)):
			_world._box("Iron gate bar", Vector3(x, 0.96, 57.88 - slat * 0.28), Vector3(0.055, 1.50, 0.055), _pine)
	for entry in [Vector2(-23.7, 6.9), Vector2(0, 9.0)]:
		_world._box("Estate gate nameboard", Vector3(entry.x, 3.45, 58.02), Vector3(entry.y, 0.48, 0.28), _pine)
	_world._box("Visitor gate bearer", Vector3(0, 3.45, 58.0), Vector3(9.7, 0.12, 0.24), _bronze)
	_world._box("Service gate bearer", Vector3(-23.7, 3.45, 58.0), Vector3(7.7, 0.12, 0.24), _bronze)
	for x in [-27.5, -19.9, -4.8, 4.8]:
		_world._box("Nameboard standard", Vector3(x, 3.10, 58), Vector3(0.12, 0.78, 0.12), _bronze)
	_plaque("ASTER CONSERVATORY", Vector3(0, 3.47, 58.18), 0.008, IVORY)
	_plaque("GARDEN SERVICE", Vector3(-23.7, 3.47, 58.18), 0.007, IVORY)
	_plaque("SOUTH GATE", Vector3(0, 3.47, 57.86), 0.008, IVORY, PI)
	_world._box("Taxi bay curb marking", Vector3(13.55, 0.036, 52.82), Vector3(9.25, 0.016, 0.13), _bronze)
	_world._box("Taxi rank stopping line", Vector3(18.18, 0.036, 53.74), Vector3(0.13, 0.016, 1.94), _bronze)


func _plaza() -> void:
	_world._box("Arrival drive", Vector3(0, 0.013, 52.8), Vector3(66, 0.025, 8.3), _concrete)
	_world._box("Public forecourt", Vector3(0, 0.017, 32.6), Vector3(27, 0.03, 31.8), _terrace)
	_world._box("Arrival walk", Vector3(0, 0.024, 49), Vector3(7.5, 0.025, 7.3), _limestone)
	for side in [-1, 1]:
		_world._box("Terrace border", Vector3(side * 13.6, 0.026, 32.7), Vector3(0.28, 0.04, 31.9), _limestone)
		for z in [23.0, 31.5, 43.5]:
			_lamp(Vector3(side * 12.6, 0, z))
		for z in [29.0, 37.0, 45.0]:
			_hedge(Vector3(side * 15.4, 0, z), Vector3(2.0, 1.05, 5.0))
		for z in [35.0, 44.0]:
			_tree(Vector3(side * 18.3, 0, z), 1.0)
			_flower_bed(Vector3(side * 8.0, 0, z), side)
	for x in range(-12, 13, 3):
		_world._box("Terrace paving seam", Vector3(x, 0.034, 32.6), Vector3(0.033, 0.006, 31.6), _concrete)
	for z in range(18, 49, 3):
		_world._box("Terrace paving seam", Vector3(0, 0.034, z), Vector3(26.3, 0.006, 0.035), _concrete)

	_world._solid("Fountain basin", Vector3(0, 0.29, 33.8), Vector3(6.4, 0.58, 5.1), _limestone)
	_world._box("Reflecting water", Vector3(0, 0.594, 33.8), Vector3(5.95, 0.025, 4.65), _fountain_water())
	if DisplayServer.get_name() != "headless":
		var ambience := AudioStreamPlayer3D.new()
		ambience.stream = TERRACE_AMBIENCE
		ambience.position = Vector3(1.7, 1.6, 31.0)
		ambience.unit_size = 9.0
		ambience.max_distance = 38.0
		_world.add_child(ambience)
		ambience.tree_exiting.connect(ambience.stop)
		ambience.play()
	_world._solid("Fountain sculpture", Vector3(0, 1.33, 33.8), Vector3(0.65, 1.56, 0.65), _bronze)
	for i in range(3):
		var disk: MeshInstance3D = _world._box("Cast bronze fountain crown", Vector3(0, 2.1 + 0.26 * i, 33.8), Vector3(1.5 - 0.28 * i, 0.12, 1.5 - 0.28 * i), _bronze)
		disk.rotation.y = 0.32 + i * 0.29

	for z in [29.2, 38.2, 45.4]:
		var strip: MeshInstance3D = _world._box("Terrazzo inlay", Vector3(0, 0.037, z), Vector3(26.2, 0.012, 0.12), _limestone)
		strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bench(Vector3(-8.5, 0, 39.1))
	_bench(Vector3(8.5, 0, 39.1))
	_bench(Vector3(7.6, 0, 27.5))
	_table(Vector3(8.8, 0, 22.2))
	_table(Vector3(11.0, 0, 24.8))
	_table(Vector3(9.0, 0, 29.5))
	_terrace_canopy()

	_world._box("Reception desk nameplate", Vector3(-6.1, 0.80, 24.35), Vector3(2.08, 0.34, 0.05), _pine)
	_plaque("RECEPTION", Vector3(-6.1, 0.80, 24.38), 0.0042, IVORY)
	_world._box("Terrace awning valance", Vector3(10.2, 2.51, 26.27), Vector3(4.74, 0.27, 0.12), _pine)
	_plaque("MEMBERS’ TERRACE", Vector3(10.2, 2.51, 26.34), 0.0048, IVORY)
	_world._solid("Directory pedestal", Vector3(-6.85, 0.73, 44.35), Vector3(1.25, 1.46, 0.42), _limestone)
	_world._solid("Directory board", Vector3(-6.85, 1.65, 44.35), Vector3(3.15, 0.65, 0.2), _pine)
	_plaque("←  DELIVERIES     RECEPTION  ↑", Vector3(-6.85, 1.64, 44.47), 0.0036, IVORY)
	_plaque("SOUTH GATE   /   TAXIS", Vector3(10, 2.2, 51.5), 0.011, IVORY, PI)

	_car(Vector3(-15.7, 0, 53.8), Color("#806149"))
	_car(Vector3(16.1, 0, 54.2), Color("#587171"))
	_car(Vector3(24.2, 0, 54.2), Color("#874f4a"))


func _delivery_court() -> void:
	_world._box("Delivery drive", Vector3(-24.0, 0.018, 28.0), Vector3(7.7, 0.03, 44.0), _concrete)
	for section in [Vector2(-29.5, 6.0), Vector2(-19.25, 4.5)]:
		_world._solid("Delivery court wall", Vector3(section.x, 1.02, 16.2), Vector3(section.y, 2.04, 0.6), _limestone)
	_world._box("Delivery canopy", Vector3(-23.7, 3.15, 16.2), Vector3(5.2, 0.24, 2.25), _pine)
	_plaque("DELIVERIES", Vector3(-23.7, 3.04, 17.4), 0.012, IVORY)
	_plaque("STAFF ONLY", Vector3(-22.2, 1.9, 14.9), 0.007, IVORY)
	_plaque("POTTING ROOM", Vector3(-17.7, 2.7, 4.7), 0.009, IVORY, -PI / 2.0)
	_world._solid("Garden store", Vector3(-28, 1.5, 10.3), Vector3(4.2, 3, 4.8), _pine)
	_world._box("Garden store fascia", Vector3(-28, 2.98, 10.3), Vector3(4.5, 0.25, 5.1), _bronze)
	_world._solid("Plant nursery cover", Vector3(-26.2, 0.9, 3.1), Vector3(3.4, 1.8, 3.2), _pine)
	_potting_work()
	_hedge(Vector3(-21.0, 0, 21.8), Vector3(2.0, 1.4, 4.9))
	_hedge(Vector3(-28.5, 0, 24.4), Vector3(2.2, 1.1, 6.2))
	_lamp(Vector3(-20.4, 0, 13.3))
	_lamp(Vector3(-28.3, 0, -1.1))
	_area_light(Vector3(-20.4, 3.08, 13.3), Color("#ffd6a3"), 0.72, 5.3)
	_area_light(Vector3(-28.3, 3.08, -1.1), Color("#ffd6a3"), 0.58, 4.7)


func _potting_work() -> void:
	var crate: StaticBody3D = _world._solid("Delivery crates", Vector3(-20.65, 0.77, 9.3), Vector3(2.35, 1.54, 2.9), _clay)
	(crate.get_child(1) as MeshInstance3D).hide()
	var timber: StandardMaterial3D = _world._material(Color("#a9845b"))
	var soil: StandardMaterial3D = _world._material(Color("#4a4033"))
	var zinc: StandardMaterial3D = _world._material(Color("#8d9a93"))
	for row in range(2):
		var z := 8.57 + row * 1.46
		var height := 1.52 if row == 0 else 1.38
		_world._box("Crate core", Vector3(-20.65, height * 0.5, z), Vector3(2.21, height, 1.36), _clay)
		for slat in range(5):
			var shelf_y := 0.13 + slat * 0.26
			for side in [-1, 1]:
				_world._box("Produce crate slat", Vector3(-20.65, shelf_y, z + side * 0.70), Vector3(2.30, 0.20, 0.045), timber)
				_world._box("Produce crate slat end", Vector3(-20.65 + side * 1.14, shelf_y, z), Vector3(0.045, 0.20, 1.36), timber)
		for x in [-21.73, -19.57]:
			for edge in [-1, 1]:
				_world._box("Crate corner cleat", Vector3(x, height * 0.5, z + edge * 0.70), Vector3(0.13, height, 0.07), _bronze)
	_plaque("ASTER NURSERY", Vector3(-20.65, 0.91, 10.76), 0.0044, IVORY)
	_world._box("Seedling flat", Vector3(-20.65, 1.57, 8.57), Vector3(1.5, 0.10, 0.76), timber)
	for column in range(4):
		for row in range(2):
			var seedling := Vector3(-21.22 + column * 0.37, 1.73, 8.39 + row * 0.34)
			_world._oval(seedling, Vector3(0.27, 0.42, 0.25), _leaf if column % 2 == 0 else _pine, _world)

	_world._solid("Potting bench", Vector3(-19.7, 0.55, -1.5), Vector3(2.35, 1.1, 2.1), _limestone)
	_world._box("Timber worktop", Vector3(-19.7, 1.13, -1.5), Vector3(2.35, 0.08, 2.10), timber)
	for i in range(3):
		var at := Vector3(-20.38 + i * 0.37, 1.35, -1.72 + 0.10 * i)
		var pot := CylinderMesh.new()
		pot.top_radius = 0.15
		pot.bottom_radius = 0.105
		pot.height = 0.36
		pot.radial_segments = 12
		var pottery := MeshInstance3D.new()
		pottery.mesh = pot
		pottery.material_override = _clay
		pottery.position = at
		_world.add_child(pottery)
		_world._oval(at + Vector3.UP * 0.18, Vector3(0.28, 0.05, 0.28), soil, _world)
	_world._oval(Vector3(-19.02, 1.43, -1.77), Vector3(0.47, 1.05, 0.40), zinc, _world)
	_world._box("Watering can handle", Vector3(-19.04, 1.72, -1.77), Vector3(0.28, 0.10, 0.055), zinc)
	var spout: MeshInstance3D = _world._box("Watering can spout", Vector3(-19.05, 1.50, -1.45), Vector3(0.10, 0.10, 0.42), zinc)
	spout.rotation.x = -0.42
	_world._oval(Vector3(-19.05, 1.58, -1.25), Vector3(0.18, 0.27, 0.11), zinc, _world)


func _pavilion() -> void:
	_world._box("Polished exhibit floor", Vector3(0, 0.014, 0), Vector3(34, 0.026, 34), _terrace)
	_world._solid("North pavilion wall", Vector3(0, 2.5, -17), Vector3(34, 5, 0.65), _pine)
	_world._solid("East pavilion wall", Vector3(17, 2.5, 0), Vector3(0.65, 5, 34), _pine)
	_world._solid("West pavilion wall", Vector3(-17, 2.5, -8.4), Vector3(0.65, 5, 17.2), _pine)
	_world._solid("West pavilion wall", Vector3(-17, 2.5, 11.2), Vector3(0.65, 5, 11.6), _pine)
	_world._box("Potting entrance lintel", Vector3(-17, 4.1, 2.8), Vector3(0.77, 1.8, 5.2), _bronze)
	_world._solid("West lobby wing", Vector3(-9.8, 1.75, 9.0), Vector3(14.4, 3.5, 0.55), _pine)
	_world._solid("East lobby wing", Vector3(5.5, 1.75, 9.0), Vector3(5.8, 3.5, 0.55), _pine)
	_world._solid("East lobby return", Vector3(14.75, 1.75, 9.0), Vector3(4.5, 3.5, 0.55), _pine)
	for side in [-1, 1]:
		_world._solid("Public facade", Vector3(side * 9.75, 2.55, 17), Vector3(14.55, 5.1, 0.7), _pine)
		for i in range(5):
			var x: float = side * (4.0 + i * 2.72)
			_world._box("Opal facade panel", Vector3(x, 2.85, 17.39), Vector3(2.3, 3.35, 0.08), _glass)
			_world._box("Facade transom", Vector3(x, 4.45, 17.43), Vector3(2.26, 0.08, 0.11), _bronze)
			_world._box("Terrazzo facade base", Vector3(x, 0.56, 17.43), Vector3(2.65, 1.08, 0.15), _limestone)
		for z in [-12.5, -4.8, 2.8, 10.4]:
			_world._box("Aisle roof column", Vector3(side * 15.8, 2.53, z), Vector3(0.42, 5.06, 0.42), _limestone)

	_world._box("Front roof beam", Vector3(0, 5.15, 17.15), Vector3(35, 0.55, 0.95), _limestone)
	_world._solid("Entrance opal transom", Vector3(0, 4.0, 17.03), Vector3(5.02, 1.8, 0.27), _glass)
	_world._box("Transom lower rail", Vector3(0, 3.13, 17.20), Vector3(5.08, 0.10, 0.11), _bronze)
	_world._box("Entrance canopy", Vector3(0, 3.73, 18.7), Vector3(9.4, 0.35, 3.9), _bronze)
	_world._box("Canopy lights", Vector3(0, 3.54, 18.5), Vector3(7.5, 0.08, 0.26), _light)
	_area_light(Vector3(0, 3.32, 18.5), Color("#ffd39a"), 0.86, 6.5)
	_plaque("ASTER CONSERVATORY", Vector3(0, 5.38, 17.72), 0.020, IVORY)
	_plaque("AUTUMN PREVIEW", Vector3(0, 3.74, 20.7), 0.012, IVORY)
	_plaque("COLLECTION  /  STAFF ONLY", Vector3(0, 3.38, 9.35), 0.009, IVORY)
	_plaque("EAST AISLE  /  STAFF ONLY", Vector3(10.45, 3.38, 9.35), 0.008, IVORY)
	_plaque("SOUTH FOYER", Vector3(0, 3.38, 8.7), 0.009, IVORY, PI)
	_plaque("POTTING & RECEIVING", Vector3(-16.62, 3.15, 2.8), 0.008, IVORY, PI / 2.0)

	for side in [-1, 1]:
		for bay in range(7):
			var z := -15.0 + 5.0 * bay
			var pane: MeshInstance3D = _world._box("Greenhouse roof pane", Vector3(side * 8.55, 6.82, z), Vector3(18.3, 0.11, 4.96), _glass)
			pane.rotation.z = -side * 0.29
			var rib: MeshInstance3D = _world._box("Greenhouse roof rib", Vector3(side * 8.55, 6.9, z + 2.5), Vector3(18.5, 0.19, 0.17), _limestone)
			rib.rotation.z = -side * 0.29
	_world._box("Roof ridge", Vector3(0, 9.46, 0), Vector3(0.27, 0.26, 35.1), _bronze)
	for z in [-17.15, 17.15]:
		_glazed_gable(z)

	for side in [-1, 1]:
		var rim: MeshInstance3D = _world._box("Foyer wall cap", Vector3(side * 9.8, 3.55, 9.0), Vector3(14.48, 0.14, 0.7), _bronze)
		rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_bench(Vector3(side * 6, 0, 14))
		_world._solid("Foyer specimen planter", Vector3(side * 10.4, 0.44, 12.6), Vector3(2.75, 0.88, 1.6), _limestone)
		_world._oval(Vector3(side * 10.4, 1.1, 12.6), Vector3(2.1, 0.72, 1.4), _leaf, _world)
	for x in [-7.0, 0.0, 7.0]:
		var hang := 3.45 if is_zero_approx(x) else 1.65
		_world._box("Collection pendant stem", Vector3(x, 5.82 + hang * 0.5, 0.6), Vector3(0.055, hang, 0.055), _bronze)
		_world._box("Collection pendant shade", Vector3(x, 5.78, 0.6), Vector3(0.62, 0.15, 0.62), _bronze)
		_world._box("Collection pendant diffuser", Vector3(x, 5.66, 0.6), Vector3(0.38, 0.10, 0.38), _light)
		_area_light(Vector3(x, 5.45, 0.6), Color("#ffe0bd"), 1.45, 12.2)


func _glazed_gable(z: float) -> void:
	var raked_glass := PrismMesh.new()
	raked_glass.size = Vector3(34.3, 4.46, 0.12)
	var panel := MeshInstance3D.new()
	panel.name = "Opal greenhouse gable"
	panel.mesh = raked_glass
	panel.material_override = _glass
	panel.position = Vector3(0, 7.1, z)
	_world.add_child(panel)
	for x in [-13.6, -10.2, -6.8, -3.4, 0.0, 3.4, 6.8, 10.2, 13.6]:
		var height := 4.45 - absf(x) * 0.26
		_world._box("Gable mullion", Vector3(x, 4.87 + height * 0.5, z), Vector3(0.085, height, 0.24), _limestone)


func _plaque(title: String, at: Vector3, pixel_size: float, color: Color, yaw := 0.0) -> void:
	var label := Label3D.new()
	label.position = at
	label.rotation.y = yaw
	label.text = title
	label.double_sided = false
	label.font_size = 58
	label.font = ThemeDB.fallback_font
	label.modulate = color
	label.pixel_size = pixel_size
	label.outline_size = 5
	label.outline_modulate = Color("#182822")
	_world.add_child(label)


func _hedge(at: Vector3, size: Vector3) -> void:
	_world._solid("Clipped hedge", at + Vector3.UP * size.y * 0.5, size, _leaf)
	_world._box("Hedge masonry curb", at + Vector3.UP * 0.09, Vector3(size.x + 0.2, 0.18, size.z + 0.2), _limestone)


func _tree(at: Vector3, scale_factor: float) -> void:
	var height := 4.1 * scale_factor
	_world._solid("Tree trunk", at + Vector3.UP * height * 0.5, Vector3(0.34, height, 0.34), _bronze)
	for offset in [Vector3(0, 0.55, 0), Vector3(0.68, 0, -0.4), Vector3(-0.54, 0.12, 0.28)]:
		_world._oval(at + Vector3.UP * height + offset * scale_factor, Vector3(2.8, 4.9, 2.65) * scale_factor, _leaf if offset.x > 0 else _pine, _world)


func _lamp(at: Vector3) -> void:
	_world._solid("Courtyard lamp post", at + Vector3.UP * 1.65, Vector3(0.16, 3.3, 0.16), _bronze)
	_world._box("Courtyard lamp", at + Vector3.UP * 3.28, Vector3(0.52, 0.28, 0.52), _light)


func _bench(at: Vector3) -> void:
	_world._solid("Terrace bench", at + Vector3.UP * 0.27, Vector3(2.35, 0.54, 0.68), _limestone)
	_world._box("Oiled timber seat", at + Vector3.UP * 0.565, Vector3(2.4, 0.07, 0.68), _bronze)


func _flower_bed(at: Vector3, side: int) -> void:
	_world._solid("Terrace flower bed", at + Vector3.UP * 0.29, Vector3(3.05, 0.58, 1.4), _limestone)
	var petals: StandardMaterial3D = _world._material(Color("#b67c69") if side > 0 else Color("#d5b373"))
	for i in range(6):
		var offset := Vector3(-1.15 + i * 0.46, 0.69, sin(i * 2.8) * 0.31)
		_world._oval(at + offset, Vector3(0.63, 0.44, 0.6), _leaf, _world)
		_world._oval(at + offset + Vector3(0, 0.22, 0.05), Vector3(0.24, 0.13, 0.22), petals, _world)


func _terrace_canopy() -> void:
	for x in [7.85, 12.25]:
		for z in [21.25, 26.05]:
			_world._solid("Terrace canopy post", Vector3(x, 1.27, z), Vector3(0.14, 2.54, 0.14), _bronze)
	for slat in range(10):
		var material: StandardMaterial3D = _pine if slat % 2 == 0 else _limestone
		_world._box("Striped terrace awning", Vector3(7.8 + 0.5 * slat, 2.67, 23.65), Vector3(0.5, 0.12, 5.3), material)


func _table(at: Vector3) -> void:
	_world._solid("Reception drinks table", at + Vector3.UP * 0.5, Vector3(0.52, 1.0, 0.52), _pine)
	_world._solid("Drinks tabletop", at + Vector3.UP * 1.04, Vector3(1.02, 0.12, 1.02), _limestone)
	for n in range(3):
		_world._box("Glasses", at + Vector3(-0.25 + n * 0.24, 1.16, 0.09 - n * 0.13), Vector3(0.08, 0.16, 0.08), _glass)


func _car(at: Vector3, finish: Color) -> void:
	var lacquer: StandardMaterial3D = _world._material(finish)
	lacquer.roughness = 0.25
	_world._solid("Parked saloon", at + Vector3.UP * 0.62, Vector3(5.3, 0.82, 1.95), lacquer)
	_world._solid("Saloon cabin", at + Vector3(-0.24, 1.24, 0), Vector3(2.55, 0.64, 1.67), _glass)
	_world._box("Saloon roof", at + Vector3(-0.24, 1.58, 0), Vector3(2.62, 0.1, 1.7), lacquer)
	for x in [-1.62, 1.62]:
		for z in [-0.91, 0.91]:
			_world._oval(at + Vector3(x, 0.34, z), Vector3(0.71, 1.23, 0.3), _pine, _world)
	for side in [-1, 1]:
		_world._box("Chrome bumper", at + Vector3(side * 2.65, 0.53, 0), Vector3(0.11, 0.13, 1.84), _limestone)


func _area_light(at: Vector3, color: Color, energy: float, light_range: float) -> void:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.light_energy = energy
	light.omni_range = light_range
	light.omni_attenuation = 1.3
	_world.add_child(light)


func _grain(material: StandardMaterial3D, contrast: float, scale_factor: float) -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.1
	var ramp := Gradient.new()
	ramp.set_color(0, Color.WHITE.darkened(contrast))
	ramp.set_color(1, Color.WHITE)
	var texture := NoiseTexture2D.new()
	texture.width = 128
	texture.height = 128
	texture.seamless = true
	texture.noise = noise
	texture.color_ramp = ramp
	material.albedo_texture = texture
	material.uv1_triplanar = true
	material.uv1_scale = Vector3.ONE * scale_factor


func _fountain_water() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;

void fragment() {
	float concentric = sin(length(UV - vec2(0.5)) * 88.0 - TIME * 4.3);
	float surface_wave = sin(UV.x * 35.0 + UV.y * 21.0 + TIME * 2.1);
	ALBEDO = mix(vec3(0.09, 0.25, 0.23), vec3(0.21, 0.46, 0.38), 0.35 + concentric * 0.13 + surface_wave * 0.12);
	ROUGHNESS = 0.32;
	SPECULAR = 0.27;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material
