extends Node3D

const Player := preload("res://scripts/player.gd")
const Venue := preload("res://scripts/venue_geometry.gd")
const SWITCH_LAYER := 16
const REACH := 2.25
const PLATE := Color("#d2c3a3")
const LEVER := Color("#3e352b")


class Circuit:
	extends RefCounted

	var label: String
	var enabled: bool
	var lights: Array[Light3D] = []
	var lenses: Array[StandardMaterial3D] = []
	var outputs: Array[float] = []
	var levers: Array[MeshInstance3D] = []

	func _init(circuit_label: String, initially_on: bool) -> void:
		label = circuit_label
		enabled = initially_on

	func add_fixture(light: Light3D, lens: StandardMaterial3D, output: float) -> void:
		lights.append(light)
		lenses.append(lens)
		outputs.append(output)
		light.visible = enabled
		lens.emission_energy_multiplier = output if enabled else 0.0

	func toggle() -> void:
		enabled = not enabled
		for light in lights:
			light.visible = enabled
		for i in range(lenses.size()):
			lenses[i].emission_energy_multiplier = outputs[i] if enabled else 0.0
		for lever in levers:
			update_lever(lever)

	func update_lever(lever: MeshInstance3D) -> void:
		lever.rotation.x = -0.34 if enabled else 0.34


var _switches: Dictionary[StaticBody3D, Circuit] = {}


func add_switch(id: String, circuit: Circuit, surface: Vector3, outward: Vector3, desk := false) -> void:
	var body := StaticBody3D.new()
	body.name = id
	body.collision_layer = SWITCH_LAYER
	body.collision_mask = 0
	body.position = surface + outward * 0.025
	body.rotation.y = atan2(outward.x, outward.z)
	add_child(body)

	# The larger ray target is separate from the plate mesh and blocks no actors.
	var target := CollisionShape3D.new()
	var hit_box := BoxShape3D.new()
	hit_box.size = Vector3(0.18, 0.23, 0.064) if desk else Vector3(0.20, 0.28, 0.064)
	target.shape = hit_box
	body.add_child(target)
	_piece(body, "Bakelite plate", Vector3(0.072, 0.054, 0.016) if desk else Vector3(0.13, 0.20, 0.021), PLATE)
	var lever := _piece(body, "Toggle", Vector3(0.022, 0.031, 0.025) if desk else Vector3(0.035, 0.068, 0.029), LEVER)
	lever.position.z = 0.020
	circuit.levers.append(lever)
	circuit.update_lever(lever)
	if not desk:
		for y: float in [-0.069, 0.069]:
			_piece(body, "Plate screw", Vector3(0.014, 0.014, 0.004), LEVER).position = Vector3(0, y, 0.012)
	_switches[body] = circuit


func target(player: Player) -> StaticBody3D:
	var eye := player.camera.global_position
	var query := PhysicsRayQueryParameters3D.create(eye, eye - player.camera.global_basis.z * REACH,
		Venue.GEOMETRY | Venue.GLASS | SWITCH_LAYER)
	var hit := get_world_3d().direct_space_state.intersect_ray(query).get("collider") as StaticBody3D
	return hit if _switches.has(hit) else null


func prompt(body: StaticBody3D) -> String:
	var circuit := _switches[body]
	return "E   Switch %s %s" % [circuit.label, "off" if circuit.enabled else "on"]


func operate(body: StaticBody3D) -> String:
	var circuit := _switches[body]
	circuit.toggle()
	return "%s switched %s." % [circuit.label.capitalize(), "on" if circuit.enabled else "off"]


func _piece(parent: Node3D, label: String, size: Vector3, tint: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.46
	part.material_override = material
	parent.add_child(part)
	return part
