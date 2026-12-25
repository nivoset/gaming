extends RefCounted

const WARM := Color("#ffdcad")
const METAL := Color("#474840")
const STONE := Color("#a89c83")
const GLASS := Color("#d6c8a9")


static func build(map, circuit) -> void:
	var shelter_circuit = null if map.after_dark else circuit
	_fixture(map, shelter_circuit, "Shelter ceiling lantern", Vector3(-3.1, 2.19, 29.0), 0.0)
	_fixture(map, circuit, "Bus stop post", Vector3(-5.18, 2.83, 28.2), 2.54, Vector2(1.25, 0))
	_fixture(map, circuit, "South pavement post", Vector3(2.58, 3.07, 26.28), 2.74, Vector2(-1.28, -0.23))

	# Street-side pools anchor the edge of College Road after dark.
	for x: float in [-20.5, -1.4, 15.1]:
		_fixture(map, circuit, "College Road curb lantern", Vector3(x, 3.35, 38.96), 3.01, Vector2(0.0, -1.5))

	# Gate piers mark the entrance, while the central opening stays unobstructed.
	for x: float in [-4.4, 4.4]:
		var arm := Vector3(x - signf(x) * 0.21, 2.54, 21.0)
		map.box("Gate lantern bracket", arm, Vector3(0.55, 0.074, 0.14), METAL, false, &"painted_metal")
		_fixture(map, circuit, "Gate pier lantern", Vector3(x - signf(x) * 0.49, 3.06, 21.0), 0.24, Vector2(-signf(x) * 1.45, 0))

	# Aim the cut-off optics at the pavement, with the soft edge running along the walk.
	for placement: Vector4 in [
		Vector4(-2.57, 16.8, 1.22, -0.31), Vector4(2.58, 12.6, -1.22, -0.31),
		Vector4(-6.7, 7.0, -0.85, 0.78), Vector4(6.7, 7.0, 0.85, 0.78),
		Vector4(-7.78, -2.4, -0.94, 0.70), Vector4(7.78, -2.4, 0.94, 0.70),
		Vector4(-7.84, -8.9, -0.88, -0.45), Vector4(7.84, -8.9, 0.88, -0.45),
	]:
		_fixture(map, circuit, "Quad walk lantern", Vector3(placement.x, 3.07, placement.y), 2.74,
			Vector2(placement.z, placement.w))


static func _fixture(map, circuit, label: String, at: Vector3, post_height: float, aim_offset := Vector2.ZERO) -> void:
	var body := Node3D.new()
	body.name = label
	body.position = at
	map.add_child(body, true)
	var finish: StandardMaterial3D = map.finish_material(&"painted_metal", METAL)
	var post := post_height > 0.0
	if post:
		var shaft_center := Vector3(0, -0.29 - post_height * 0.5, 0)
		var shaft := _mesh(body, "Painted iron standard", _cylinder(0.047, 0.065, post_height),
			shaft_center, finish)
		shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if post_height > 1.0:
			var collision := StaticBody3D.new()
			collision.name = "Iron standard body"
			collision.position = shaft_center
			var shape := CylinderShape3D.new()
			shape.radius = 0.058
			shape.height = post_height
			var collider := CollisionShape3D.new()
			collider.shape = shape
			collision.add_child(collider)
			body.add_child(collision)
		_mesh(body, "Foot collar", _cylinder(0.105, 0.095, 0.12), Vector3(0, -0.22 - post_height, 0), finish)
		_mesh(body, "Lantern base", _cylinder(0.125, 0.073, 0.071), Vector3(0, -0.30, 0), finish)
	else:
		_mesh(body, "Porcelain canopy", _cylinder(0.22, 0.18, 0.09), Vector3.ZERO,
			map.finish_material(&"painted_metal", STONE))

	var globe_at := Vector3(0, -0.20, 0) if post else Vector3(0, -0.10, 0)
	var lens := StandardMaterial3D.new()
	lens.albedo_color = GLASS
	lens.roughness = 0.52
	lens.emission_enabled = circuit != null
	lens.emission = WARM
	var globe := _mesh(body, "Opal glass lantern", _sphere(0.125 if post else 0.16), globe_at, lens)
	globe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if post:
		var hood := _mesh(body, "Opaque lamp shield", _cylinder(0.095, 0.184, 0.12), globe_at + Vector3.UP * 0.113, finish)
		hood.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else:
		_mesh(body, "Canopy rim", _cylinder(0.22, 0.22, 0.035), globe_at + Vector3.UP * 0.095, finish)
	if circuit == null:
		return

	if post:
		_post_light(body, circuit, label, globe_at, lens, aim_offset)
		return

	var light := OmniLight3D.new()
	light.name = label + " pool"
	light.position = globe_at
	light.light_color = WARM
	light.light_energy = 2.35
	light.omni_range = 3.65
	light.omni_attenuation = 1.20
	body.add_child(light, true)
	circuit.add_fixture(light, lens, 1.45)


static func _post_light(body: Node3D, circuit, label: String, globe_at: Vector3, lens: StandardMaterial3D,
		aim_offset: Vector2) -> void:
	var light := SpotLight3D.new()
	light.name = label + " walkway beam"
	light.position = globe_at + Vector3.DOWN * 0.17
	light.light_color = WARM
	light.light_energy = 2.25
	light.spot_range = 6.30
	light.spot_angle = 61.0
	light.spot_attenuation = 1.20
	light.spot_angle_attenuation = 0.75
	light.shadow_enabled = true
	light.shadow_normal_bias = 0.3
	body.add_child(light, true)
	var aim := body.global_position + Vector3(aim_offset.x, -body.position.y, aim_offset.y)
	light.look_at(aim)
	circuit.add_fixture(light, lens, 1.42)


static func _mesh(parent: Node3D, label: String, mesh: PrimitiveMesh, at: Vector3,
		material: StandardMaterial3D) -> MeshInstance3D:
	var surface := MeshInstance3D.new()
	surface.name = label
	surface.mesh = mesh
	surface.position = at
	surface.material_override = material
	parent.add_child(surface, true)
	return surface


static func _cylinder(top: float, bottom: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 12
	return mesh


static func _sphere(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 8
	return mesh
