extends RefCounted

const STREET_MODELS := preload("res://assets/maplewood/review80_street.glb")
const VehicleFinish := preload("res://scripts/maplewood/vehicle_finish.gd")

static func build(map: Node3D) -> void:
	var street := STREET_MODELS.instantiate()
	var finishes: Dictionary[Material, StandardMaterial3D] = {}
	# The mesh noses point along local +X. Face the parked cars with traffic.
	for placement: Array in [
		["Coupe", "Teal coupe", Vector3(-17.3, 0.023, 37.35), 0.0],
		["Patrol", "Police cruiser", Vector3(-1.4, 0.023, 37.35), 0.0],
		["GoldCar", "Gold coupe", Vector3(13.65, 0.023, 37.35), 0.0],
		["GoldCar", "Gold coupe", Vector3(-50.2, 0.023, 12.0), -PI / 2.0],
		["Coupe", "Teal coupe", Vector3(51.65, 0.023, -14.0), PI / 2.0],
		["GoldCar", "Gold coupe", Vector3(-8.4, 0.025, -50.7), PI],
	]:
		var original := street.get_node(placement[0]) as MeshInstance3D
		var parked := MeshInstance3D.new()
		parked.name = "Parked town " + String(placement[1])
		parked.mesh = original.mesh
		parked.position = placement[2]
		parked.rotation.y = placement[3]
		VehicleFinish.apply_to(parked, finishes)
		map.add_child(parked, true)
	street.free()
