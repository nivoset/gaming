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
	_world._solid("Estate grounds", Vector3(0, -0.35, 15), Vector3(76, 0.7, 92), _grass)
	_boundary()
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
	_world._solid("South estate wall", Vector3(0, 1.0, 58), Vector3(68, 2, 0.8), _pine)
	_world._solid("North garden boundary", Vector3(0, 1.5, -19.8), Vector3(34, 3, 0.65), _pine)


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

	_plaque("RECEPTION", Vector3(-6.1, 2.12, 24.3), 0.009, IVORY)
	_plaque("MEMBERS’ TERRACE", Vector3(10.5, 2.05, 25.2), 0.008, IVORY)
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
	_world._solid("Delivery crates", Vector3(-20.65, 0.77, 9.3), Vector3(2.35, 1.54, 2.9), _clay)
	_world._solid("Plant nursery cover", Vector3(-26.2, 0.9, 3.1), Vector3(3.4, 1.8, 3.2), _pine)
	_world._solid("Potting bench", Vector3(-19.7, 0.55, -1.5), Vector3(2.35, 1.1, 2.1), _limestone)
	_hedge(Vector3(-21.0, 0, 21.8), Vector3(2.0, 1.4, 4.9))
	_hedge(Vector3(-28.5, 0, 24.4), Vector3(2.2, 1.1, 6.2))
	_lamp(Vector3(-20.4, 0, 13.3))
	_lamp(Vector3(-28.3, 0, -1.1))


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
	_world._box("Entrance canopy", Vector3(0, 3.73, 18.7), Vector3(9.4, 0.35, 3.9), _bronze)
	_world._box("Canopy lights", Vector3(0, 3.54, 18.5), Vector3(7.5, 0.08, 0.26), _light)
	_plaque("ASTER CONSERVATORY", Vector3(0, 5.38, 17.72), 0.020, IVORY)
	_plaque("AUTUMN PREVIEW", Vector3(0, 3.74, 20.7), 0.012, IVORY)
	_plaque("COLLECTION  /  STAFF ONLY", Vector3(0, 3.38, 9.35), 0.009, IVORY)
	_plaque("EAST AISLE  /  STAFF ONLY", Vector3(10.45, 3.38, 9.35), 0.008, IVORY)
	_plaque("SOUTH FOYER", Vector3(0, 3.38, 8.7), 0.009, IVORY, PI)

	for side in [-1, 1]:
		for bay in range(7):
			var z := -15.0 + 5.0 * bay
			var pane: MeshInstance3D = _world._box("Greenhouse roof pane", Vector3(side * 8.55, 6.82, z), Vector3(18.3, 0.11, 4.96), _glass)
			pane.rotation.z = -side * 0.29
			var rib: MeshInstance3D = _world._box("Greenhouse roof rib", Vector3(side * 8.55, 6.9, z + 2.5), Vector3(18.5, 0.19, 0.17), _limestone)
			rib.rotation.z = -side * 0.29
	_world._box("Roof ridge", Vector3(0, 9.46, 0), Vector3(0.27, 0.26, 35.1), _bronze)

	for side in [-1, 1]:
		var rim: MeshInstance3D = _world._box("Foyer wall cap", Vector3(side * 9.8, 3.55, 9.0), Vector3(14.48, 0.14, 0.7), _bronze)
		rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_bench(Vector3(side * 6, 0, 14))
		_world._solid("Foyer specimen planter", Vector3(side * 10.4, 0.44, 12.6), Vector3(2.75, 0.88, 1.6), _limestone)
		_world._oval(Vector3(side * 10.4, 1.1, 12.6), Vector3(2.1, 0.72, 1.4), _leaf, _world)
	for x in [-8.0, 0.0, 8.0]:
		_area_light(Vector3(x, 5.0, 1.0), Color("#f6dec0"), 1.65, 14.0)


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
