extends RefCounted

## Warm, shielded entrance and service lanterns. Positions sit just outside the
## modeled wall faces; each spot is aimed away from the opening and down onto
## the threshold so the beam does not wash through the doorway.
const TUNGSTEN := Color("#ffd59b")
const GLASS := Color("#bcb6a5")
const METAL := Color("#51483c")


static func build(map, circuit) -> void:
	# During the night job the yard post stays on the circuit and facade sconces stay dark.
	var facade_circuit = null if map.after_dark else circuit
	# Residence vestibule and two public building approaches.
	_pair(map, facade_circuit, "Residence entry lantern", Vector3(-11.846, 2.42, 9.0), Vector3.RIGHT, 1.06)
	_pair(map, facade_circuit, "Academic Hall entry lantern", Vector3(0.0, 2.46, -13.846), Vector3.BACK, 1.20)
	_pair(map, facade_circuit, "Grand Theater entry lantern", Vector3(11.836, 2.48, 9.0), Vector3.LEFT, 1.31)
	_single(map, facade_circuit, "Residence north exit lantern", Vector3(-19.83, 2.40, -9.154), Vector3.FORWARD, 1.54, 4.5)

	# Quiet, narrower service fittings mark the rear work doors and loading bay.
	_single(map, facade_circuit, "Academic service lantern", Vector3(9.24, 2.45, -32.154), Vector3.FORWARD, 1.78, 4.5)
	_pair(map, facade_circuit, "Theater loading lantern", Vector3(27.0, 2.65, -10.164), Vector3.FORWARD, 1.12, 2.00, 5.1)

	# The balcony fire stair door has a modest landing light, with spill following
	# the exterior stair run rather than shining into the building.
	_single(map, facade_circuit, "Balcony fire stair lantern", Vector3(34.164, 5.40, 9.71), Vector3.RIGHT, 1.80, 4.6)
	_single(map, facade_circuit, "Theater side exit lantern", Vector3(34.164, 2.66, 7.71), Vector3.RIGHT, 1.59, 4.4)
	_service_lane(map, circuit)


static func _pair(map, circuit, label: String, center: Vector3, outward: Vector3,
		offset: float, energy := 2.08, reach := 5.2) -> void:
	var across := Vector3(-outward.z, 0.0, outward.x)
	_single(map, circuit, label, center - across * offset, outward, energy, reach)
	_single(map, circuit, label, center + across * offset, outward, energy, reach)


static func _single(map, circuit, label: String, at: Vector3, outward: Vector3,
		energy: float, reach: float) -> void:
	var normalized := outward
	var finish: StandardMaterial3D = map.finish_material(&"painted_metal", METAL)
	var lens := _lens(circuit != null)
	# Backplate and short bent arm are purely visual and leave the door collider
	# and switch ray targets untouched.
	var plate := MeshInstance3D.new()
	plate.name = label + " backplate"
	var plate_mesh := BoxMesh.new()
	plate_mesh.size = Vector3(0.048, 0.31, 0.20) if absf(normalized.x) > 0.5 else Vector3(0.20, 0.31, 0.048)
	plate.mesh = plate_mesh
	plate.position = at + normalized * 0.023
	plate.material_override = finish
	plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	map.add_child(plate, true)

	var arm := MeshInstance3D.new()
	arm.name = label + " arm"
	var arm_mesh := CylinderMesh.new()
	arm_mesh.top_radius = 0.025
	arm_mesh.bottom_radius = 0.025
	arm_mesh.height = 0.19
	arm_mesh.radial_segments = 12
	arm.mesh = arm_mesh
	arm.position = at + normalized * 0.095 - Vector3.UP * 0.035
	arm.quaternion = Quaternion(Vector3.UP, normalized)
	arm.material_override = finish
	arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	map.add_child(arm, true)

	var hood := MeshInstance3D.new()
	hood.name = label + " shade"
	var hood_mesh := CylinderMesh.new()
	hood_mesh.top_radius = 0.075
	hood_mesh.bottom_radius = 0.11
	hood_mesh.height = 0.16
	hood_mesh.radial_segments = 16
	hood.mesh = hood_mesh
	hood.position = at + normalized * 0.19 - Vector3.UP * 0.11
	hood.material_override = finish
	hood.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	map.add_child(hood, true)

	var globe := MeshInstance3D.new()
	globe.name = label + " opal glass"
	var globe_mesh := SphereMesh.new()
	globe_mesh.radius = 0.082
	globe_mesh.height = 0.164
	globe.mesh = globe_mesh
	globe.position = at + normalized * 0.20 - Vector3.UP * 0.24
	globe.material_override = lens
	globe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	map.add_child(globe, true)
	if circuit == null:
		return

	var light := SpotLight3D.new()
	light.name = label + " threshold beam"
	light.light_color = TUNGSTEN
	light.light_energy = energy
	light.spot_range = reach
	light.spot_angle = 49.0
	light.spot_attenuation = 1.5
	light.spot_angle_attenuation = 1.1
	light.shadow_enabled = true
	light.shadow_bias = 0.06
	light.shadow_normal_bias = 0.30
	light.shadow_blur = 1.2
	light.position = at + normalized * 0.23 - Vector3.UP * 0.27
	map.add_child(light, true)
	light.look_at(light.global_position + normalized * 1.15 - Vector3.UP * 2.0)
	circuit.add_fixture(light, lens, 2.0)


static func _service_lane(map, circuit) -> void:
	# One hooded yard light marks the service exit from the lane.
	var post := Vector3(39.61, 0, -34.56)
	var label := "Service lane yard light"
	map.box(label + " post", post + Vector3.UP * 1.76, Vector3(0.115, 3.52, 0.115), METAL, true, &"painted_metal")
	map.box(label + " head mount", post + Vector3(-0.055, 3.41, 0), Vector3(0.12, 0.32, 0.18), METAL, false, &"painted_metal")
	map.box("Service exit enamel sign", post + Vector3(0, 1.84, 0.077), Vector3(1.27, 0.25, 0.056),
		Color("#4c5d56"), false, &"painted_metal")
	map.sign_text("SERVICE EXIT", post + Vector3(0, 1.84, 0.108), 0.0, 0.0029, false, &"cream")
	_single(map, circuit, label, post + Vector3(-0.124, 3.41, 0), Vector3.LEFT, 2.55, 7.0)


static func _lens(powered: bool) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = GLASS
	material.roughness = 0.46
	material.emission_enabled = powered
	material.emission = TUNGSTEN
	return material
