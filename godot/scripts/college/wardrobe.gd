extends RefCounted

const Furniture := preload("res://scripts/college/furniture_models.gd")
const CREW := "work_coat"
const GOWN := "academic_gown"
const NAMES := {CREW: "Crew coat", GOWN: "Academic gown"}
const WINGS := Rect2(20.5, -10, 10, 4.5)
const STAGE := Rect2(21.4, -5.5, 10.2, 5.7)
const BRASS := Color("#d4a050")
const TRIM := Color("#f0d5a2")

var worn := ""
var hangers: Dictionary[String, Node3D] = {}
var on_rack := {CREW: CREW, GOWN: GOWN}
var garments: Dictionary[String, Node3D] = {}
var conspicuous_until := 0.0


func prompt(id: String) -> String:
	if on_rack[id] == "":
		return "E   Hang up the %s" % NAMES[worn].to_lower()
	return "E   Wear the crew coat · Backstage" if on_rack[id] == CREW else "E   Wear the academic gown · Stage"


func change(id: String, player) -> String:
	if player.carrying_bulky:
		return "Set the owl on the prop table before changing."
	if player.crouched:
		return "Stand up to change clothes."
	# Exchange in place. The old outfit stays where the player left it.
	var next: String = on_rack[id]
	if not worn.is_empty():
		if garments[worn].get_parent() != hangers[id]:
			garments[worn].reparent(hangers[id], false)
		garments[worn].show()
	on_rack[id] = worn
	worn = next
	if worn.is_empty():
		return "Back in street clothes."
	garments[worn].hide()
	if worn == CREW:
		return "Crew coat on. Walk the loading passage, even with the owl. Keep your distance."
	return "Academic gown on. Walk onstage without the owl. Keep your distance."


func fits_role(player, elapsed: float) -> bool:
	if worn.is_empty() or player.crouched or elapsed < conspicuous_until:
		return false
	var at: Vector3 = player.position
	if at.y > 1.0 or Vector2(player.velocity.x, player.velocity.z).length() > player.WALK_SPEED + 0.05:
		return false
	var floor_point := Vector2(at.x, at.z)
	if worn == CREW:
		return WINGS.has_point(floor_point)
	return STAGE.has_point(floor_point) and not player.carrying_bulky


func dress_rack(map, rack: Node3D, bounds: StaticBody3D, first: bool) -> void:
	var id := CREW if first else GOWN
	map.stations[id] = bounds
	map._station_ids[bounds] = id
	var hanger := Node3D.new()
	hanger.name = NAMES[id] + " hanger"
	rack.add_child(hanger)
	hangers[id] = hanger
	hanger.rotation.y = -PI / 2 if first else PI / 2
	var wood: StandardMaterial3D = map.finish_material(&"oak", Color("#8e522e"))
	var metal: StandardMaterial3D = map.finish_material(&"painted_metal", BRASS)
	Furniture._rod(hanger, "Hook", Vector3(0,1.68,0), Vector3(0,1.57,0.19), 0.012, 0.012, metal)
	for side in [-1,1]:
		Furniture._rod(hanger, "Beech hanger", Vector3(0,1.58,0.19), Vector3(0.245*side,1.45,0.19), 0.023,0.013,wood)
	var coat := Node3D.new()
	coat.name = NAMES[id]
	hanger.add_child(coat)
	coat.position.z = 0.19
	garments[id] = coat
	var cloth := Color("#365e65") if first else Color("#7a303d")
	var hem := 0.68 if first else 0.30
	var fabric: StandardMaterial3D = map.finish_material(&"fabric",cloth)
	var cord: StandardMaterial3D = map.finish_material(&"fabric",TRIM if first else BRASS)
	# Horizontal elliptical sections give the cloth a flared, softly folded hem.
	_drape(coat, "Body", [Vector3(hem,0.27 if first else 0.34,0.074),
		Vector3(1.01,0.225,0.062), Vector3(1.39,0.25,0.070),
		Vector3(1.48,0.216,0.056), Vector3(1.555,0.085,0.046)], fabric)
	for side in [-1,1]:
		var arm := Node3D.new()
		coat.add_child(arm)
		arm.position = Vector3(0.238*side,1.445,0)
		arm.rotation.z = 0.16*side
		_drape(arm, "Sleeve", [Vector3(-0.61,0.057 if first else 0.109,0.063),
			Vector3(-0.31,0.071,0.066), Vector3(-0.035,0.072,0.070),Vector3(0.023,0.035,0.046)],fabric)
		Furniture._rod(arm, "Cuff binding", Vector3(0,-0.59,0), Vector3(0,-0.561,0),
			0.076 if first else 0.119,0.076 if first else 0.119,cord)
		var lapel := Vector3(0.096*side,1.534,0.049)
		Furniture._rod(coat, "Collar", lapel, Vector3(0,1.296,0.072),0.032,0.012,cord)
		if first:
			map._mesh_box("Patch pocket",Vector3(side*0.14,0.91,0.056),Vector3(0.131,0.142,0.015),cloth.lightened(0.12),coat,&"fabric")
		else:
			Furniture._rod(coat, "Velvet facing", Vector3(side*0.042,1.39,0.075), Vector3(side*0.048,hem,0.081),0.020,0.024,cord)
	if first:
		map._mesh_box("Crew patch",Vector3(0.144,1.289,0.069),Vector3(0.119,0.057,0.009),TRIM,coat,&"fabric")
		var tag := Label3D.new()
		tag.text = "CREW"
		tag.pixel_size = 0.0009
		tag.font_size = 36
		tag.modulate = Color("#1e2926")
		tag.outline_size = 0
		tag.position = Vector3(0.144,1.289,0.076)
		coat.add_child(tag)
		for i in 5:
			var p := Vector3(0,1.25-i*0.113,0.066)
			Furniture._rod(coat,"Brass stud",p,p+Vector3(0,0,0.02),0.013,0.013,metal)


static func _drape(parent: Node3D, label: String, rows: Array, material: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	const COUNT := 36
	for row in rows.size():
		var r: Vector3 = rows[row]
		for i in COUNT:
			var a := TAU*i/COUNT
			var fold := 1.0 + 0.08*cos(9*a)
			tool.set_uv(Vector2(float(i)/COUNT, r.x))
			tool.add_vertex(Vector3(r.y*cos(a), r.x, r.z*sin(a)*fold))
			if row > 0:
				var j := (row-1)*COUNT+i
				var k := (row-1)*COUNT+(i+1)%COUNT
				for index in [j,k,j+COUNT,k,k+COUNT,j+COUNT]:
					tool.add_index(index)
	tool.generate_normals()
	Furniture._mesh(parent,label,tool.commit(),Vector3.ZERO,material)
