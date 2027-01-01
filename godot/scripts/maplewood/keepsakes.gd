extends Node3D

const Player := preload("res://scripts/player.gd")
const PICKUP := 1 << 7
const HINTS := ["02   Comic · tea table", "03   Pie · breakfast table", "05   Ledger · upstairs desk"]
var items: Array[StaticBody3D] = []


func _ready() -> void:
	var comic := _item("comic", Vector3(2.63, 0.44, -9.88), Vector3(0.28, 0.05, 0.36))
	comic.rotation.y = -0.18
	_block(comic, Vector3(0, 0.012, 0), Vector3(0.28, 0.024, 0.36), "#fff0c5")
	_block(comic, Vector3(0, 0.026, 0), Vector3(0.28, 0.005, 0.36), "#b52d21")
	_disc(comic, Vector3(0.02, 0.030, 0.032), 0.086, 0.002, "#ffbf43")
	_print(comic, "MOONBOUND", -0.116, 0.034, 0.00094)
	_print(comic, "7", 0.03, 0.034, 0.003)
	_print(comic, "10¢", 0.14, 0.034, 0.00085)

	var y := 0.94 if get_parent().after_dark else 0.973
	var pie := _item("cherry pie", Vector3(19.04, y, -14.12), Vector3(0.39, 0.115, 0.39))
	_disc(pie, Vector3(0, 0.016, 0), 0.201, 0.032, "#83b3bc")
	_disc(pie, Vector3(0, 0.052, 0), 0.177, 0.053, "#be6426")
	_disc(pie, Vector3(0, 0.080, 0), 0.154, 0.012, "#981728")
	for i in 26:
		var angle := i * TAU / 26
		_disc(pie, Vector3(cos(angle) * 0.166, 0.084, sin(angle) * 0.166), 0.021, 0.026, "#dc8a39")
	for i in range(-2, 3):
		var offset := i * 0.057
		var length := 2.0 * sqrt(0.16 * 0.16 - offset * offset)
		_block(pie, Vector3(offset, 0.090, 0), Vector3(0.024, 0.009, length), "#f1ad56")
		_block(pie, Vector3(0, 0.095, offset), Vector3(length, 0.009, 0.024), "#e09a49")

	var book := _item("green ledger", Vector3(-5.65, 3.95, 13.0), Vector3(0.31, 0.065, 0.4))
	_block(book, Vector3(0, 0.033, 0), Vector3(0.298, 0.054, 0.387), "#e7ca91")
	_block(book, Vector3(0, 0.063, 0), Vector3(0.31, 0.009, 0.4), "#146147")
	_block(book, Vector3(-0.14, 0.034, 0), Vector3(0.035, 0.068, 0.4), "#13382e")
	for z in [-0.12, -0.02]:
		_block(book, Vector3(0.01, 0.068, z), Vector3(0.228, 0.002, 0.006), "#e3bc59")
	_print(book, "LEDGER", -0.07, 0.070, 0.00126)
	_print(book, "UNION MERCANTILE", 0.14, 0.070, 0.00055)


func _item(title: String, at: Vector3, extent: Vector3) -> StaticBody3D:
	# The hit area is selectable but never blocks footsteps or a guard's view.
	var body := StaticBody3D.new()
	body.name = title
	body.position = at
	body.collision_layer = PICKUP
	body.collision_mask = 0
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = extent
	collider.shape = shape
	collider.position.y = extent.y * 0.5
	body.add_child(collider)
	add_child(body)
	items.append(body)
	return body


func _block(item: Node3D, at: Vector3, extent: Vector3, tint: String) -> void:
	get_parent()._mesh_box("Detail", at, extent, Color(tint), item)


func _disc(item: Node3D, at: Vector3, radius: float, height: float, tint: String) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 24 if radius > 0.05 else 8
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = get_parent().finish_material(&"", Color(tint))
	part.position = at
	item.add_child(part)


func _print(item: Node3D, text: String, z: float, y: float, scale_px: float) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 34
	label.pixel_size = scale_px
	label.modulate = Color("#ffeaa6")
	label.outline_size = 2
	label.rotation.x = -PI / 2
	label.position = Vector3(0.01, y, z)
	item.add_child(label)


func target(player: Player) -> StaticBody3D:
	var eye := player.camera.global_position
	var query := PhysicsRayQueryParameters3D.create(eye, eye - player.camera.global_basis.z * 2.65,
		PICKUP | get_parent().GEOMETRY | get_parent().GLASS)
	query.hit_from_inside = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query).get("collider") as StaticBody3D
	return hit if hit in items and hit.visible else null


func take(item: StaticBody3D) -> String:
	if item not in items or not item.visible:
		return ""
	item.collision_layer = 0
	item.hide()
	return item.name


func complete() -> bool:
	return items.size() == HINTS.size() and items.all(func(item): return not item.visible)


func checklist() -> String:
	var text := "Return to Arthur’s Market" if complete() else "One from each house"
	for i in items.size():
		text += "\n%s %s" % ["○" if items[i].visible else "✓", HINTS[i]]
	return text
