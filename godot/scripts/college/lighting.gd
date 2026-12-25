extends RefCounted

const Auditorium := preload("res://scripts/college/auditorium_layout.gd")
const CAMPUS_SKY := preload("res://assets/college/sky/bellwether_sky.gdshader")
const CAMPUS_CLOUDS := preload("res://assets/college/sky/bellwether_clouds.png")

const Controls := preload("res://scripts/college/light_controls.gd")
const ExteriorPaths := preload("res://scripts/college/exterior_path_lights.gd")
const ExteriorEntries := preload("res://scripts/college/exterior_entry_lights.gd")
const InteriorDetails := preload("res://scripts/college/interior_details.gd")
const FLUORESCENT := Color("#e8efdf")
const TUNGSTEN := Color("#ffd59b")
const OPAL_WARM := Color("#ffe1ba")
const PORCELAIN := Color("#a59d8d")
const STEEL := Color("#534b43")
const DEAD_GLASS := Color("#bcb6a5")
const DIRECTIONAL_SHADOW_SETTINGS := "rendering/lights_and_shadows/directional_shadow/"


static func build(map) -> void:
	_sky(map)
	_grounds(map)
	_residence(map)
	_academic(map)
	_auditorium(map)
	_backstage_annex(map)
	if map.after_dark:
		for sign: Label3D in map.find_children("*", "Label3D", true, false):
			if not sign.has_meta("self_lit_exit"):
				sign.shaded = true


static func _sky(map) -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = environment
	map.add_child(world)

	var sky := Sky.new()
	var backdrop := ShaderMaterial.new()
	backdrop.shader = CAMPUS_SKY
	backdrop.set_shader_parameter("after_dark", map.after_dark)
	backdrop.set_shader_parameter("cloud_field", CAMPUS_CLOUDS)
	sky.sky_material = backdrop
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	environment.sky = sky
	environment.background_mode = Environment.BG_SKY

	if map.after_dark:
		environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		environment.ambient_light_color = Color("#aeb8cb")
		environment.ambient_light_energy = 0.035
		environment.fog_enabled = false
		return

	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#d8d8c9")
	environment.ambient_light_energy = 0.27
	environment.fog_enabled = true
	environment.fog_light_color = Color("#d5c7ac")
	environment.fog_density = 0.0009
	environment.fog_sky_affect = 0.0

	var sky_light := DirectionalLight3D.new()
	sky_light.name = "Late afternoon sun"
	sky_light.rotation_degrees = Vector3(-34, -42, 0)
	backdrop.set_shader_parameter("sunlight_direction", sky_light.transform.basis.z)
	sky_light.light_color = Color("#ffe1b4")
	sky_light.light_energy = 1.09
	sky_light.shadow_enabled = true
	sky_light.shadow_opacity = 0.89
	sky_light.shadow_blur = 1.65
	sky_light.directional_shadow_max_distance = 84.0
	sky_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sky_light.directional_shadow_blend_splits = true
	map.add_child(sky_light)

	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		# Compatibility filters in shadow-map texels. Pair the wider filter with a campus
		# atlas sized for soft outdoor edges while retaining the near cascade.
		RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
		RenderingServer.directional_shadow_atlas_set_size(2048, true)
		world.tree_exiting.connect(_restore_shadow_settings)
	else:
		sky_light.light_angular_distance = 1.4


static func _restore_shadow_settings() -> void:
	RenderingServer.directional_shadow_atlas_set_size(
		ProjectSettings.get_setting_with_override(DIRECTIONAL_SHADOW_SETTINGS + "size"),
		ProjectSettings.get_setting_with_override(DIRECTIONAL_SHADOW_SETTINGS + "16_bits"))
	RenderingServer.directional_soft_shadow_filter_set_quality(
		ProjectSettings.get_setting_with_override(DIRECTIONAL_SHADOW_SETTINGS + "soft_shadow_filter_quality"))


static func _grounds(map) -> void:
	var exterior := Controls.Circuit.new("campus exterior lights", map.after_dark)
	ExteriorPaths.build(map, exterior)
	ExteriorEntries.build(map, exterior)
	map.light_controls.add_switch("CampusServiceSwitch", exterior, Vector3(9.95, 1.30, -31.85), Vector3.BACK)


static func _residence(map) -> void:
	var hall := Controls.Circuit.new("residence hall lights", true)
	_ceiling(map, hall, "Ground hall strip", Vector3(-16.0, 2.90, 2.6), FLUORESCENT, 1.6, 5.2)
	_ceiling(map, hall, "North hall strip", Vector3(-21.0, 2.90, -5.5), FLUORESCENT, 1.4, 5.2)
	_ceiling(map, hall, "Vestibule lantern", Vector3(-13.4, 2.90, 9.0), TUNGSTEN, 1.7, 4.7, false)
	map.light_controls.add_switch("ResidenceEntrySwitch", hall, Vector3(-13.68, 1.30, 10.24), Vector3.FORWARD)
	map.light_controls.add_switch("ResidenceNorthSwitch", hall, Vector3(-19.68, 1.30, -8.85), Vector3.BACK)

	var lounge := Controls.Circuit.new("common room ceiling lights", true)
	_opal_globe(map, lounge, "Common room globe", Vector3(-20.8, 2.92, 10.0), 0.21, 0.17, 1.72, 5.4)
	_opal_globe(map, lounge, "Common room reading globe", Vector3(-22.2, 2.92, 13.1), 0.21, 0.15, 1.30, 4.7)
	map.light_controls.add_switch("LoungeEastSwitch", lounge, Vector3(-17.11, 1.30, 10.30), Vector3.LEFT)
	map.light_controls.add_switch("LoungeNorthSwitch", lounge, Vector3(-22.05, 1.30, 5.91), Vector3.BACK)
	_desk_lamp(map, "LoungeDeskSwitch", "common room desk lamp", Vector3(-22.91, 0.744, 10.28), Vector3.BACK, map.after_dark)

	var service := Controls.Circuit.new("laundry lights", map.after_dark)
	_ceiling(map, service, "Laundry strip", Vector3(-26.3, 2.90, -5.2), FLUORESCENT, 1.75, 4.6)
	map.light_controls.add_switch("LaundrySwitch", service, Vector3(-24.61, 1.30, -4.96), Vector3.LEFT)
	var washroom := Controls.Circuit.new("washroom light", false)
	_ceiling(map, washroom, "Washroom strip", Vector3(-29.30, 2.90, -1.0), FLUORESCENT, 1.15, 3.8)
	map.light_controls.add_switch("WashroomSwitch", washroom, Vector3(-28.76, 1.30, -0.91), Vector3.LEFT)
	var linen := Controls.Circuit.new("linen cupboard light", false)
	_opal_globe(map, linen, "Linen cupboard opal lamp", Vector3(-27.0, 2.51, 4.19), 0.15, 0.105, 0.86, 3.1)
	map.light_controls.add_switch("LinenCupboardSwitch", linen, Vector3(-26.49, 1.28, 4.54), Vector3.LEFT)

	var upper := Controls.Circuit.new("upper residence lights", true)
	for z: float in [-5.8, 0.3, 5.9, 11.7]:
		_ceiling(map, upper, "Upper corridor strip", Vector3(-23.3, 6.17, z), FLUORESCENT, 1.4, 5.0)
	_ceiling(map, upper, "Lower residence stair globe", Vector3(-27.0, 2.88, -3.7), TUNGSTEN, 1.65, 4.8, false)
	_ceiling(map, upper, "Upper residence stair globe", Vector3(-27.0, 6.15, 6.15), TUNGSTEN, 2.15, 6.0, false)
	_opal_globe(map, upper, "Residence stair pendant", Vector3(-27.0, 6.24, 1.18), 1.62, 0.16, 1.85, 5.25)
	_flight_lights(map, upper, "Residence tread light", Vector3(-27.0, 0.0, -2.0), Vector3(-27.0, 3.2, 5.0), 1.2)
	map.light_controls.add_switch("ResidenceUpperSwitch", upper, Vector3(-24.69, 4.50, 7.54), Vector3.RIGHT)
	map.light_controls.add_switch("ResidenceStairSwitch", upper, Vector3(-28.54, 1.30, -3.3), Vector3.RIGHT)

	for room in [
		["Bedroom201Switch", "room 201 ceiling light", Vector3(-28.1, 6.16, -5.0), Vector3(-24.91, 4.50, -5.30), Vector3.LEFT, map.after_dark],
		["Bedroom202Switch", "room 202 ceiling light", Vector3(-16.8, 6.16, -4.3), Vector3(-21.69, 4.50, -5.07), Vector3.RIGHT, false],
		["Bedroom203Switch", "room 203 ceiling light", Vector3(-16.8, 6.16, 3.15), Vector3(-21.69, 4.50, 3.32), Vector3.RIGHT, true],
		["Bedroom204Switch", "room 204 ceiling light", Vector3(-27.20, 6.16, 11.6), Vector3(-24.91, 4.50, 9.79), Vector3.LEFT, map.after_dark],
		["Bedroom205Switch", "room 205 ceiling light", Vector3(-16.65, 6.16, 11.4), Vector3(-21.69, 4.50, 10.71), Vector3.RIGHT, false],
	]:
		var circuit := Controls.Circuit.new(room[1], room[5])
		_opal_globe(map, circuit, "Bedroom opal globe", room[2], 0.15, 0.14, 1.56, 5.2)
		map.light_controls.add_switch(room[0], circuit, room[3], room[4])
	_desk_lamp(map, "WestDeskSwitch", "room 201 desk lamp", Vector3(-29.08, 3.944, -3.02), Vector3.BACK, false)
	_desk_lamp(map, "ElmDeskSwitch", "room 205 desk lamp", Vector3(-15.57, 3.944, 14.34), Vector3.FORWARD, true)


static func _academic(map) -> void:
	var lobby := Controls.Circuit.new("Academic Hall lobby lights", true)
	_counter_strip(map, lobby, "Registrar counter strip", Vector3(-7.82, 2.91, -16.44), 1.78, 5.05)
	_counter_strip(map, lobby, "Registrar queue strip", Vector3(-9.66, 2.91, -19.6), 1.48, 4.65)
	_ceiling(map, lobby, "Lobby ceiling strip", Vector3(0.1, 2.89, -17.95), FLUORESCENT, 2.05, 5.6)
	_ceiling(map, lobby, "East lobby ceiling strip", Vector3(7.0, 2.89, -19.9), FLUORESCENT, 1.55, 5.1)
	_ceiling(map, lobby, "Ground staff hall strip", Vector3(-5.8, 2.89, -27.7), FLUORESCENT, 1.5, 5.0)
	map.light_controls.add_switch("AcademicLobbySwitch", lobby, Vector3(-1.55, 1.30, -14.15), Vector3.FORWARD)

	var upper := Controls.Circuit.new("Academic Hall stair and landing lights", true)
	for at: Vector3 in [Vector3(-5.0, 2.89, -16.2), Vector3(-5.0, 6.15, -26.5),
			Vector3(2.5, 2.89, -30.65), Vector3(2.5, 6.15, -21.0), Vector3(-0.8, 6.15, -23.8)]:
		_ceiling(map, upper, "Academic landing strip", at, FLUORESCENT, 1.7, 5.5)
	_opal_globe(map, upper, "Academic public stair pendant", Vector3(-5.0, 6.20, -20.65), 1.68, 0.16, 1.85, 5.1)
	_opal_globe(map, upper, "Academic service stair pendant", Vector3(2.5, 6.20, -26.15), 1.68, 0.16, 1.65, 5.1)
	_flight_lights(map, upper, "Academic public tread light", Vector3(-5.0, 0.01, -17.0), Vector3(-5.0, 3.2, -25.0), 1.6)
	_flight_lights(map, upper, "Academic service tread light", Vector3(2.5, 0.01, -30.0), Vector3(2.5, 3.2, -22.0), 1.6)
	map.light_controls.add_switch("AcademicStairSwitch", upper, Vector3(-5.43, 1.30, -14.15), Vector3.FORWARD)
	map.light_controls.add_switch("AcademicUpperSwitch", upper, Vector3(3.98, 4.5, -20.64), Vector3.LEFT)

	for office in [
		["LowerAdvisingSwitch", "advising office lights", Vector3(-10.0, 2.89, -26.10), Vector3(-8.11, 1.30, -27.12), Vector3.LEFT, not map.after_dark],
		["LowerFacultySwitch", "ground faculty office lights", Vector3(-10.0, 2.89, -30.29), Vector3(-8.11, 1.30, -29.12), Vector3.LEFT, false],
		["UpperAdvisingSwitch", "upper advising lights", Vector3(-10.0, 6.15, -22.1), Vector3(-8.12, 4.5, -22.96), Vector3.LEFT, false],
		["UpperNorthFacultySwitch", "north faculty office lights", Vector3(-10.05, 6.15, -30.3), Vector3(-8.12, 4.5, -28.94), Vector3.LEFT, false],
		["FacultySwitch", "faculty office ceiling light", Vector3(8.75, 6.15, -16.8), Vector3(5.52, 4.5, -16.38), Vector3.RIGHT, not map.after_dark],
	]:
		var circuit := Controls.Circuit.new(office[1], office[5])
		_ceiling(map, circuit, "Office ceiling strip", office[2], FLUORESCENT, 1.80, 5.35)
		map.light_controls.add_switch(office[0], circuit, office[3], office[4])
	_desk_lamp(map, "FacultyDeskSwitch", "faculty desk lamp", Vector3(10.32, 3.964, -17.95), Vector3.BACK, true)

	var printroom := Controls.Circuit.new("print room lights", true)
	_ceiling(map, printroom, "Print table strip", Vector3(8.45, 2.89, -27.72), FLUORESCENT, 2.25, 5.1)
	_ceiling(map, printroom, "Duplicator strip", Vector3(9.72, 2.89, -30.58), FLUORESCENT, 1.9, 4.6)
	map.light_controls.add_switch("PrintRoomSwitch", printroom, Vector3(9.38, 1.30, -31.85), Vector3.BACK)
	var records := Controls.Circuit.new("records office lights", not map.after_dark)
	_ceiling(map, records, "Records counter strip", Vector3(6.2, 6.15, -24.8), FLUORESCENT, 1.95, 5.4)
	_ceiling(map, records, "Records files strip", Vector3(6.4, 6.15, -28.7), FLUORESCENT, 1.85, 5.0)
	map.light_controls.add_switch("RecordsSwitch", records, Vector3(4.22, 4.5, -22.78), Vector3.RIGHT)
	_desk_lamp(map, "RecordsDeskSwitch", "records sorting lamp", Vector3(7.91, 3.974, -30.18), Vector3.BACK, map.after_dark)


static func _auditorium(map) -> void:
	var foyer := Controls.Circuit.new("auditorium foyer lights", true)
	for at: Vector3 in [Vector3(14.92, 2.92, 6.04), Vector3(19.12, 2.92, 6.34),
			Vector3(14.90, 2.92, 10.42), Vector3(19.36, 2.92, 10.82)]:
		_opal_globe(map, foyer, "Foyer opal globe", at, 0.22, 0.17, 1.68, 5.1)
	map.light_controls.add_switch("FoyerSwitch", foyer, Vector3(12.16, 1.30, 10.22), Vector3.RIGHT)

	var house := Controls.Circuit.new("auditorium house lights", true)
	for at: Vector3 in [Vector3(23.85, 6.27, 3.46), Vector3(29.23, 6.27, 3.46),
			Vector3(23.85, 6.27, 7.47), Vector3(29.23, 6.27, 7.47)]:
		_opal_globe(map, house, "House opal pendant", at, 1.54, 0.23, 2.15, 7.7)
	for z: float in [3.46, 5.54, 12.28]:
		_house_sconce(map, house, Vector3(33.83, 2.16, z), Vector3.LEFT)
	_house_sconce(map, house, Vector3(21.88, 2.16, 10.28), Vector3.RIGHT)
	for row in range(Auditorium.STALL_ROWS):
		var z := Auditorium.row_z(row)
		var y := Auditorium.stalls_height(z)
		var west := row % 2 == 0
		var x := 25.88 if west else 27.30
		_guide_fixture(map, house, "Seat end aisle light", Vector3(x, y + 0.35, z),
			Vector3.RIGHT if west else Vector3.LEFT, Vector3(26.64, y + 0.05, z + 0.38), 0.53, 2.60)
	_ceiling(map, house, "Rear crossover opal ceiling light", Vector3(26.62, 2.93, 12.49), TUNGSTEN, 1.36, 4.1, false)
	_guide_fixture(map, house, "West wall aisle light", Vector3(21.874, 0.69, 5.55), Vector3.RIGHT,
		Vector3(22.55, 0.32, 6.18), 0.72, 2.55)
	_guide_fixture(map, house, "East wall aisle light", Vector3(33.836, 0.76, 6.94), Vector3.LEFT,
		Vector3(32.60, 0.24, 7.23), 0.82, 2.85)
	map.light_controls.add_switch("HouseSwitch", house, Vector3(21.87, 1.30, 10.28), Vector3.RIGHT)

	var stairs := Controls.Circuit.new("balcony and stair lights", true)
	_ceiling(map, stairs, "Stair approach globe", Vector3(16.5, 2.88, 0.10), TUNGSTEN, 1.85, 4.8, false)
	_ceiling(map, stairs, "Upper stair globe", Vector3(16.5, 6.19, -8.22), TUNGSTEN, 2.15, 5.6, false)
	_opal_globe(map, stairs, "Balcony landing opal globe", Vector3(16.50, 6.27, -9.23), 0.21, 0.14, 1.62, 4.2)
	_ceiling(map, stairs, "Balcony exit globe", Vector3(32.51, 6.19, 11.15), TUNGSTEN, 2.15, 5.6, false)
	for x: float in [24.24, 28.60]:
		_opal_globe(map, stairs, "Balcony playbill gallery globe", Vector3(x, 6.27, 13.68), 0.24, 0.15, 1.10, 5.4)
	_opal_globe(map, stairs, "Balcony stair pendant", Vector3(16.50, 6.27, -4.79), 1.86, 0.17, 2.12, 5.25)
	_flight_lights(map, stairs, "Balcony tread light", Vector3(16.5, 0.0, -2.0), Vector3(16.5, 3.2, -8.5), 2.4)
	map.light_controls.add_switch("BalconySwitch", stairs, Vector3(33.84, 4.5, 9.52), Vector3.LEFT)
	map.light_controls.add_switch("StallsStairSwitch", stairs, Vector3(18.67, 1.30, 4.12), Vector3.BACK)

	var crew := Controls.Circuit.new("backstage work lights", true)
	_ceiling(map, crew, "Loading door strip", Vector3(26.17, 5.95, -8.65), FLUORESCENT, 3.15, 8.0)
	_ceiling(map, crew, "Crew bench strip", Vector3(32.30, 2.90, -7.20), FLUORESCENT, 1.8, 5.1)
	map.light_controls.add_switch("LoadingSwitch", crew, Vector3(28.24, 1.30, -9.84), Vector3.BACK)

	var stage := Controls.Circuit.new("stage lights", map.after_dark)
	_stage_can(map, stage, "Stage left Fresnel", Vector3(23.89, 5.75, -0.19), Vector3(25.5, 0.97, -3.68),
		Color("#ffc589"), 4.2)
	_stage_can(map, stage, "Stage right Fresnel", Vector3(28.49, 5.75, -0.19), Vector3(27.4, 0.97, -3.86),
		Color("#ffe3bc"), 3.0)
	map.light_controls.add_switch("StageSwitch", stage, Vector3(23.65, 1.30, -6.12), Vector3.FORWARD)


static func _backstage_annex(map) -> void:
	var hall := Controls.Circuit.new("backstage call hall lights", true)
	for at: Vector3 in [Vector3(22.0, 2.91, -8.14), Vector3(22.86, 2.91, -11.54),
			Vector3(22.51, 2.91, -13.45), Vector3(18.24, 2.91, -13.45)]:
		_ceiling(map, hall, "Backstage fluorescent strip", at, FLUORESCENT, 2.2, 5.3)
	map.light_controls.add_switch("CallHallSwitch", hall, Vector3(22.87, 1.30, -8.00), Vector3.LEFT)

	var green := Controls.Circuit.new("green room lights", true)
	for x: float in [17.68, 19.65]:
		_opal_globe(map, green, "Green room opal ceiling globe", Vector3(x, 2.94, -11.32), 0.21, 0.14, 1.32, 4.9)
	map.light_controls.add_switch("GreenRoomSwitch", green, Vector3(21.00, 1.30, -12.00), Vector3.LEFT)

	for i in range(Auditorium.Backstage.DRESSING_X.size()):
		var x: float = Auditorium.Backstage.DRESSING_X[i]
		var circuit := Controls.Circuit.new("dressing room %d lights" % (i + 1), true)
		_opal_globe(map, circuit, "Dressing room ceiling globe", Vector3(x, 2.94, -15.76),
			0.24, 0.15, 1.57, 4.7)
		_vanity_lights(map, circuit, Vector3(x, 1.41, -17.51))
		map.light_controls.add_switch("DressingRoom%dSwitch" % (i + 1), circuit,
			Vector3(x - 0.76, 1.30, -14.415), Vector3.FORWARD)


static func _vanity_lights(map, circuit: Controls.Circuit, at: Vector3) -> void:
	var lens := _lens(OPAL_WARM)
	var trim: StandardMaterial3D = map.finish_material(&"painted_metal", PORCELAIN)
	var bulb := SphereMesh.new()
	bulb.height = 0.102
	bulb.radius = 0.051
	bulb.radial_segments = 12
	bulb.rings = 6
	for side: float in [-1.0, 1.0]:
		var bar := at + Vector3.RIGHT * side * 0.90
		_mesh(map, "Vanity light enamel bar", _box(Vector3(0.15, 0.78, 0.07)), bar, trim)
		for y: float in [-0.26, 0.0, 0.26]:
			var center := bar + Vector3(0.0, y, 0.073)
			_mesh(map, "Opal makeup mirror bulb", bulb, center, lens).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var light := _spot(map, "Vanity fill from bulb bar", bar + Vector3.BACK * 0.15, OPAL_WARM, 0.70, 2.45, 70.0)
		light.look_at(bar + Vector3(0.0, -0.24, 1.0))
		circuit.add_fixture(light, lens, 1.65)


static func _house_sconce(map, circuit: Controls.Circuit, at: Vector3, facing: Vector3) -> void:
	var label := "Bronze and opal house sconce"
	var lens := _lens(OPAL_WARM)
	var bronze: StandardMaterial3D = map.finish_material(&"painted_metal", Color("#806348"))
	_mesh(map, label + " backplate", _box(Vector3(0.04, 0.31, 0.15)), at, bronze)
	var shade := at + facing * 0.089
	for y: float in [-0.126, 0.126]:
		_mesh(map, label + " end cap", _round(0.081, 0.081, 0.026), shade + Vector3.UP * y,
			bronze).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mesh(map, label + " opal glass", _round(0.068, 0.068, 0.24), shade,
		lens).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light := _diffuse_light(map, label, shade + facing * 0.083, OPAL_WARM, 0.78, 4.2)
	circuit.add_fixture(light, lens, 1.50)


static func _opal_globe(map, circuit: Controls.Circuit, label: String, mount_at: Vector3, drop: float,
		radius: float, energy: float, reach: float) -> void:
	var trim: StandardMaterial3D = map.finish_material(&"painted_metal", STEEL)
	var metal := _mesh(map, label + " canopy", _round(0.11, 0.13, 0.065), mount_at, trim)
	metal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var stem_length := maxf(0.035, drop - radius)
	var stem := _mesh(map, label + " stem", _round(0.024, 0.028, stem_length),
		mount_at - Vector3.UP * stem_length * 0.5, trim)
	stem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var center := mount_at - Vector3.UP * drop
	var globe := SphereMesh.new()
	globe.radius = radius
	globe.height = radius * 1.74
	globe.radial_segments = 20
	globe.rings = 12
	var lens := _lens(OPAL_WARM)
	_mesh(map, label + " opal glass", globe, center, lens).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light := _diffuse_light(map, label, center, OPAL_WARM, energy, reach)
	circuit.add_fixture(light, lens, 1.8)


static func _counter_strip(map, circuit: Controls.Circuit, label: String, at: Vector3, energy: float, reach: float) -> void:
	var trim: StandardMaterial3D = map.finish_material(&"painted_metal", PORCELAIN)
	_mesh(map, label + " housing", _box(Vector3(1.66, 0.11, 0.25)), at, trim).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lens := _lens(FLUORESCENT)
	var diffuser_at := at - Vector3.UP * 0.095
	_mesh(map, label + " ribbed diffuser", _box(Vector3(1.57, 0.08, 0.21)), diffuser_at, lens).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for end: float in [-0.43, 0.43]:
		var source := diffuser_at + Vector3(end, -0.055, 0)
		circuit.add_fixture(_diffuse_light(map, label, source, FLUORESCENT, energy * 0.5, reach), lens, 1.65)


static func _diffuse_light(map, label: String, at: Vector3, tint: Color, energy: float, reach: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.name = label + " lamp"
	light.position = at
	light.light_cull_mask = 1
	light.light_color = tint
	light.light_energy = energy
	light.omni_range = reach
	light.omni_attenuation = 1.20
	light.shadow_enabled = true
	light.shadow_normal_bias = 0.35
	map.add_child(light, true)
	return light


static func _flight_lights(map, circuit: Controls.Circuit, label: String, lower: Vector3, upper: Vector3, width: float) -> void:
	var run := upper - lower
	var facing := Vector3.UP.cross(run).normalized()
	# These clamp to the existing sloped handrail posts, with the optics facing the treads.
	for fraction: float in InteriorDetails.HANDRAIL_POSTS:
		var post := lower + run * fraction
		var at := post - facing * (width * 0.5 + 0.018) + Vector3.UP * 0.44
		var target := lower + run * maxf(0.0, fraction - 0.065) + Vector3.UP * 0.08
		_guide_fixture(map, circuit, label, at, facing, target, 0.84, 3.05)


static func _guide_fixture(map, circuit: Controls.Circuit, label: String, at: Vector3, facing: Vector3,
		target: Vector3, energy: float, reach: float) -> void:
	var mount := Node3D.new()
	mount.name = label
	mount.position = at
	mount.rotation.y = atan2(facing.x, facing.z)
	map.add_child(mount, true)
	var trim: StandardMaterial3D = map.finish_material(&"painted_metal", Color("#4e4033"))
	_mesh(mount, "Louvered fixture body", _box(Vector3(0.17, 0.13, 0.09)),
		Vector3(0, 0, 0.031), trim).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lens := _lens(TUNGSTEN)
	_mesh(mount, "Recessed opal window", _box(Vector3(0.125, 0.066, 0.011)),
		Vector3(0, -0.007, 0.080), lens).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for y: float in [-0.026, 0.004, 0.033]:
		var louver := _mesh(mount, "Bronze louver", _box(Vector3(0.155, 0.009, 0.034)),
			Vector3(0, y, 0.099), trim)
		louver.rotation.x = 0.27
		louver.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light := _spot(mount, label, Vector3(0, -0.028, 0.111), TUNGSTEN, energy, reach, 57.0)
	light.look_at(target)
	circuit.add_fixture(light, lens, 0.95)


static func _ceiling(map, circuit: Controls.Circuit, label: String, at: Vector3, tint: Color, energy: float,
		reach: float, linear := true) -> void:
	var mount: PrimitiveMesh
	var glass: PrimitiveMesh
	if linear:
		mount = _box(Vector3(0.87, 0.075, 0.24))
		glass = _box(Vector3(0.80, 0.044, 0.19))
	else:
		mount = _round(0.17, 0.13, 0.062)
		glass = _round(0.132, 0.095, 0.086)
	var hardware: StandardMaterial3D = map.finish_material(&"painted_metal", PORCELAIN)
	_mesh(map, label + " mount", mount, at, hardware)
	_mesh(map, label + " backplate", _box(Vector3(0.145, 0.114, 0.12)), at + Vector3.UP * 0.065, hardware)
	var lens := _lens(tint)
	var depth := 0.065 if linear else 0.071
	_mesh(map, label + " diffuser", glass, at - Vector3.UP * depth, lens).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light := _spot(map, label, at - Vector3.UP * 0.13, tint, energy, reach, 53.0 if linear else 58.0)
	light.rotation.x = -PI / 2.0
	circuit.add_fixture(light, lens, 1.65 if linear else 2.3)


static func _desk_lamp(map, id: String, label: String, base: Vector3, front: Vector3, on: bool) -> void:
	var circuit := Controls.Circuit.new(label, on)
	var finish: StandardMaterial3D = map.finish_material(&"painted_metal", Color("#535d48"))
	_mesh(map, "Lamp base", _round(0.108, 0.115, 0.043), base, finish)
	_mesh(map, "Lamp stem", _round(0.018, 0.021, 0.30), base + Vector3.UP * 0.157, finish)
	var shade_at := base + Vector3.UP * 0.353
	_mesh(map, "Spun enamel shade", _round(0.055, 0.145, 0.115), shade_at, finish)
	var lens := _lens(TUNGSTEN)
	_mesh(map, "Desk lamp bulb", _round(0.034, 0.040, 0.042), shade_at - Vector3.UP * 0.064, lens).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light := _spot(map, label, shade_at - Vector3.UP * 0.092, TUNGSTEN, 0.85, 3.05, 53.0)
	light.rotation.x = -PI / 2.0
	circuit.add_fixture(light, lens, 2.7)
	var socket := base + front * 0.092 + Vector3.UP * 0.009
	var size := Vector3(0.075, 0.065, 0.100) if absf(front.x) > 0.5 else Vector3(0.100, 0.065, 0.075)
	_mesh(map, "Lamp switch housing", _box(size), socket, finish)
	map.light_controls.add_switch(id, circuit, socket + front * 0.038, front, true)


static func _stage_can(map, circuit: Controls.Circuit, label: String, at: Vector3, focus: Vector3,
		tint: Color, energy: float) -> void:
	var fixture := Node3D.new()
	fixture.name = label
	map.add_child(fixture, true)
	fixture.look_at_from_position(at, focus)
	var cylinder := _round(0.125, 0.085, 0.31)
	var housing := _mesh(fixture, "Fresnel housing", cylinder, Vector3.ZERO, map.finish_material(&"painted_metal", STEEL))
	housing.rotation.x = -PI / 2.0
	var lens := _lens(tint)
	var glass := _mesh(fixture, "Fresnel lens", _round(0.101, 0.101, 0.018), Vector3(0, 0, -0.162), lens)
	glass.rotation.x = -PI / 2.0
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	map.box(label + " suspension", at + Vector3.UP * 0.26, Vector3(0.043, 0.54, 0.043), STEEL, false, &"painted_metal")
	var light := _spot(fixture, label, Vector3(0, 0, -0.179), tint, energy, 12.5, 27.0)
	circuit.add_fixture(light, lens, 3.75)


static func _spot(parent: Node3D, label: String, at: Vector3, tint: Color, energy: float, reach: float,
		angle: float) -> SpotLight3D:
	var light := SpotLight3D.new()
	light.light_cull_mask = 1
	light.name = label + " beam"
	light.position = at
	light.light_color = tint
	light.light_energy = energy
	light.spot_range = reach
	light.spot_angle = angle
	light.spot_attenuation = 1.5
	light.spot_angle_attenuation = 1.1
	light.shadow_enabled = true
	light.shadow_bias = 0.06
	light.shadow_normal_bias = 0.30
	light.shadow_blur = 1.3
	parent.add_child(light, true)
	return light


static func _lens(tint: Color) -> StandardMaterial3D:
	var glass := StandardMaterial3D.new()
	glass.albedo_color = DEAD_GLASS
	glass.roughness = 0.45
	glass.emission_enabled = true
	glass.emission = tint
	return glass


static func _box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh


static func _round(top: float, bottom: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 16
	mesh.rings = 0
	return mesh


static func _mesh(parent: Node3D, label: String, mesh: PrimitiveMesh, at: Vector3,
		material: StandardMaterial3D) -> MeshInstance3D:
	var surface := MeshInstance3D.new()
	surface.name = label
	surface.mesh = mesh
	surface.position = at
	surface.material_override = material
	parent.add_child(surface, true)
	return surface
