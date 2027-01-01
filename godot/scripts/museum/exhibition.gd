extends RefCounted

const Trees := preload("res://scripts/college/vegetation.gd")
const Cases := preload("res://scripts/college/casework.gd")
const F := preload("res://scripts/college/furniture_models.gd")
const Art := preload("res://scripts/college/wall_art.gd")
const REPAIR_DRAWING := preload("res://assets/museum/repair_drawing.svg")
const STONE := Color("#e1d2b5")
const PLUM := Color("#78333e")
const BRONZE := Color("#a07238")
const JADE := Color("#225158")
const OAK := Color("#653c28")
const INK := Color("#30363a")
const STOCK: Array[Color] = [PLUM,STONE,JADE,OAK,BRONZE]


static func sky(m) -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	var dome := ProceduralSkyMaterial.new()
	dome.sky_top_color = Color("#18223f") if m.after_dark else Color("#5288af")
	dome.sky_horizon_color = Color("#bea18a") if m.after_dark else Color("#f8e6cf")
	dome.ground_horizon_color = dome.sky_horizon_color
	dome.ground_bottom_color = Color("#68644b")
	env.sky = Sky.new()
	env.sky.sky_material = dome
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#ced9ec")
	env.ambient_light_energy = 0.32 if m.after_dark else 0.48
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0 if m.after_dark else 0.91
	world.environment = env
	m.add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-15,-32,0) if m.after_dark else Vector3(-44,-32,0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 120
	sun.light_angular_distance = 1.2
	sun.light_color = Color("#ffba91") if m.after_dark else Color("#ffebcb")
	sun.light_energy = 0.26 if m.after_dark else 0.63
	m.add_child(sun)


static func build(m) -> void:
	_grounds(m)
	_front(m)
	_west(m)
	_theatre(m)
	_workrooms(m)
	_wayfinding(m)


static func _cylinder(m, at: Vector3, h: float, radius: float, color: Color, finish: StringName, solid := false, taper := 1.0) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius*taper
	mesh.bottom_radius = radius
	mesh.height = h
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = m.finish_material(finish, color)
	item.position = at
	m.add_child(item)
	if solid:
		var body := StaticBody3D.new()
		var shape := CylinderShape3D.new()
		shape.height = h
		shape.radius = radius
		var collider := CollisionShape3D.new()
		collider.shape = shape
		body.position = at
		body.add_child(collider)
		m.add_child(body)


static func _grounds(m) -> void:
	m.box("Fountain square",Vector3(44,-0.1,68),Vector3(88,0.2,48),Color("#baa98f"),true,&"concrete")
	m.box("Garden",Vector3(52,-0.1,28.5),Vector3(16,0.2,31),Color("#bdad97"),true,&"concrete")
	for x in [0,88]:
		m.box("Boundary",Vector3(x,0.72,68),Vector3(0.4,1.44,48),STONE,true,&"concrete")
	m.box("Boundary",Vector3(44,0.72,92),Vector3(88,1.44,0.4),STONE,true,&"concrete")
	for x in [10,36,60,79]:
		var width := 13 if x<50 else 9
		m.box("Lawn",Vector3(x,0.015,70),Vector3(width,0.03,29),Color("#63734a"),false,&"grass")
		for z in [58,68,81]:
			var p := Vector3(x-2,0,z)
			Trees.tree(m,"Linden",p,Trees.Species.MAPLE,9.0+(x%3),4.5,x*19+z)
		F.outdoor_bench(m,"Garden seat",Vector3(x+2,0,56),PI,true)
	for x in [17.5,28.5,48,65,74]:
		for z in [54,71]:
			_cylinder(m,Vector3(x,1.94,z),3.88,0.082,INK,&"painted_metal",true)
			_cylinder(m,Vector3(x,0.27,z),0.54,0.22,INK,&"painted_metal",false,0.55)
			m.fixture(Vector3(x,3.85,z),false,9)
	for z in [17,32,41]:
		Trees.tree(m,"Courtyard maple",Vector3(47,0,z),Trees.Species.MAPLE,7.8,3,100+z)
		F.outdoor_bench(m,"Garden seat",Vector3(58,0,z),-PI/2,true)
	for x in range(-6,104,12):
		m.box("Civic skyline",Vector3(x,2.5,-19),Vector3(11,10+x%7,9),Color("#847462"),false,&"brick")
		m.box("South terrace",Vector3(x,3,110),Vector3(11,12+x%8,9),Color("#987863"),false,&"brick")
	_cylinder(m,Vector3(31,0.28,77),0.56,3.4,STONE,&"concrete",true)
	_cylinder(m,Vector3(31,0.575,77),0.035,3.17,Color("#568890"),&"pool")
	_cylinder(m,Vector3(31,1.2,77),1.45,0.42,STONE,&"concrete",true,0.57)
	_cylinder(m,Vector3(31,1.86,77),0.35,0.38,STONE,&"concrete",false,3.8)
	_cylinder(m,Vector3(31,2.3,77),0.55,0.18,BRONZE,&"bronze",false,0.43)
	_ribbon(m,Vector3(52,0,31),0.78)


static func _front(m) -> void:
	for x in [14,17.6,20.1,25.9,28.4,32]:
		m.box("Pedestal",Vector3(x,0.34,46.1),Vector3(1.45,0.68,1.45),STONE,true,&"concrete")
		_cylinder(m,Vector3(x,5.1,46.1),8.9,0.55,STONE,&"concrete",true,0.79)
		for y in [0.74,0.92,9.05,9.3]:
			_cylinder(m,Vector3(x,y,46.1),0.16,0.66,STONE.darkened(0.09),&"concrete")
		m.box("Capital",Vector3(x,9.52,46.1),Vector3(1.48,0.34,1.48),STONE,false,&"concrete")
	for y in [9.78,10.15,11.32,11.58]:
		m.box("Cornice",Vector3(23,y,45.4),Vector3(20.6,0.22,4.45),STONE,false,&"concrete")
	m.box("Frieze",Vector3(23,10.53,45.4),Vector3(19.8,1.4,4),STONE,false,&"concrete")
	m.sign_text("L I N D E N     C I T Y     M U S E U M",Vector3(23,10.71,47.42),0,0.017,false,&"dark")
	for x in [15.8,30.2]:
		m.box("Exhibition silk",Vector3(x,6.02,46.71),Vector3(2.22,6.12,0.05),PLUM if x<23 else JADE,false,&"fabric")
		for y in [3.17,8.91]:
			m.box("Gilt hem",Vector3(x,y,46.75),Vector3(2.24,0.07,0.03),BRONZE,false)
		for i in 4:
			m.sign_text(["HANDS","THAT","MADE","LINDEN"][i],Vector3(x,7.52-i*0.84,46.76),0,0.011,false,&"cream")
		m.sign_text("1 9 7 2",Vector3(x,3.84,46.76),0,0.007,false,&"cream")
	for y in [5.4,9.86,10.43]:
		m.box("String course",Vector3(22,y,44.2),Vector3(44,0.2,0.46),STONE,false,&"concrete")
	for x in [2,6,10,36,40,43]:
		m.box("Pilaster",Vector3(x,5,44.25),Vector3(0.66,10,0.5),STONE,true,&"concrete")
	m.box("School canopy",Vector3(69,4.68,46),Vector3(16,0.34,4.6),JADE,true)
	for x in [62,76]:
		_cylinder(m,Vector3(x,2.3,47.5),4.6,0.145,INK,&"painted_metal",true)
	for x in [19,23,27,65,69,73]:
		m.fixture(Vector3(x,4.35 if x>40 else 9.44,45.5),true,10.5)


static func _ribbon(m, at: Vector3, scale: float) -> void:
	m.box("Granite base",at+Vector3.UP*0.6,Vector3(3.35,1.2,3.35)*Vector3(scale,1,scale),INK,true,&"concrete")
	m.sign_text("M O B I U S     /     1 9 6 6",at+Vector3(0,0.78,1.675*scale+0.04),0,0.0036,true,&"cream")
	var strip := SurfaceTool.new()
	strip.begin(Mesh.PRIMITIVE_TRIANGLES)
	var edge: Array[Vector3] = []
	for i in 161:
		var a := TAU*i/160
		var mid := Vector3(sin(2*a)*1.63,2.74-2.39*cos(a),sin(a)*1.24)
		var tangent := Vector3(cos(2*a)*3.26,2.39*sin(a),cos(a)*1.24).normalized()
		var width := tangent.cross(Vector3.FORWARD).normalized().rotated(tangent,2*a+0.6)*0.65
		var depth := tangent.cross(width).normalized()*0.084
		var next: Array[Vector3] = [mid+width+depth,mid-width+depth,mid-width-depth,mid+width-depth]
		if i>0:
			for j in 4:
				var k := (j+1)%4
				for v in [edge[j],next[j],next[k],edge[j],next[k],edge[k]]:
					strip.add_vertex(v*scale)
		edge = next
	strip.generate_normals()
	var sculpture := MeshInstance3D.new()
	sculpture.mesh = strip.commit()
	sculpture.position = at+Vector3.UP*1.12
	var bronze := StandardMaterial3D.new()
	bronze.albedo_color = Color("#b37a3f")
	bronze.roughness = 0.4
	bronze.metallic = 0.48
	bronze.cull_mode = BaseMaterial3D.CULL_DISABLED
	sculpture.material_override = bronze
	m.add_child(sculpture)
	sculpture.create_trimesh_collision()


static func _west(m) -> void:
	_ribbon(m,Vector3(32,0,26.8),0.9)
	for z in [15,20,25,30]:
		_cylinder(m,Vector3(29.4,2.65,z),5.3,0.33,STONE,&"concrete",true)
		_cylinder(m,Vector3(29.4,5.01,z),0.36,0.6,STONE,&"concrete",false,0.88)
		_cylinder(m,Vector3(29.4,0.19,z),0.38,0.52,STONE,&"concrete")
	for x in [32,38,42]:
		for z in [16,28]:
			m.box("Pendant rod",Vector3(x,7.87,z),Vector3(0.036,4.2,0.036),BRONZE,false)
			m.fixture(Vector3(x,5.75,z),false,11)
			_cylinder(m,Vector3(x,6.03,z),0.34,0.48,BRONZE,&"bronze",false,0.53)
	for z in [17,27]:
		F.waiting_bench(m,"Gallery bench",Vector3(39.8,0.45,z),Vector3(2.9,0.9,0.75),OAK,PLUM)
		F.waiting_bench(m,"Settee",Vector3(6.4,0.45,z),Vector3(2.9,0.9,0.75),OAK,JADE)
	for y in [0.0,5.4]:
		for i in 4:
			Art._hang(m,"Print",[Art.STARS,Art.MAPLE,Art.ABSTRACT,Art.RIVER][i],Vector3(10.87,y+2.3,15.6+i*4.6),-PI/2,2.65,BRONZE,STONE,0.1,true)
		Art._hang(m,"Landscape",Art.RIVER,Vector3(23,y+2.34,32.13),0,3.8,BRONZE,STONE,0.16,true)
		for x in [16.3,29.7]:
			F.waiting_bench(m,"Lobby",Vector3(x+(-1.1 if x>23 else 1.1),y+0.45,42.7),Vector3(3,0.9,0.7),OAK,PLUM)
		for x in [5,12,20,40,53,69,81]:
			m.fixture(Vector3(x,y+3.28,11),true,6.5)
	for i in 3:
		Art._hang(m,"Linden print",[Art.MAPLE,Art.STARS,Art.RIVER][i],Vector3(11.13,2.26,[15.8,19.3,28][i]),PI/2,2.3,BRONZE,STONE,0.11,true)
	Art._hang(m,"LC 38",Art.ABSTRACT,Vector3(14.6,2.5,13.13),0,3.5,BRONZE,STONE,0.16,true)
	Art._hang(m,"Vale study",Art.MAPLE,Vector3(24.87,2.35,17),-PI/2,2.95,BRONZE,STONE,0.1,true)
	Art._hang(m,"Loan landscape",Art.STARS,Vector3(24.87,2.3,28),-PI/2,3.6,BRONZE,STONE,0.1,true)
	for x in [13,19,23]:
		F.waiting_bench(m,"Reading bench",Vector3(x,0.45,27),Vector3(2.65,0.9,0.7),OAK,PLUM)
	for y in [0.0,5.4]:
		for x in [11.3,12.7]:
			m.box("Lift doors",Vector3(x,y+1.4,32.25),Vector3(1.37,2.8,0.21),BRONZE,true,&"painted_metal")
		for x in [2,4,6]:
			Cases.washstand(m,Vector3(x,y,43.5),PI)
		for x in [39.6,42]:
			Cases.shelf(m,"Cloakroom and shop",Vector3(x,y,43.4),Vector3(2,2.1,0.56),OAK,STOCK,PI)


static func _theatre(m) -> void:
	m.box("Blackout",Vector3(78,4.8,13.28),Vector3(12,8,0.25),INK,true,&"fabric")
	m.practical("Projector beam",Vector3(78,4.2,15.9),Color("#fff6db"),2.2,6.8)
	m.box("Projection field",Vector3(78,4.7,13.43),Vector3(10,5.4,0.09),STONE,false,&"matte_plaster")
	Art._hang(m,"Lantern slide",Art.ABSTRACT,Vector3(78,5,13.49),0,5.7,INK,STONE,0.08,true)
	for side in [-1,1]:
		for i in (11 if side==-1 else 9):
			var curtain_height := 8.7 if side<0 else 5.18
			_cylinder(m,Vector3(78+side*(5.25+i*0.26),curtain_height*0.5,13.71),curtain_height,0.195,PLUM,&"plum_cloth",true)
	for x in [71,85]:
		for z in [18,27]:
			m.box("Suspension",Vector3(x,7.43 if x==71 else 5.08,z),Vector3(0.04,5.16 if x==71 else 0.5,0.04),INK,false)
			m.fixture(Vector3(x,4.76,z),true,10.5)
	for row in 7:
		for col in 10:
			var x := 72.45+col*1.05+(1.62 if col>=5 else 0.0)
			F.theater_seat(m,"Lecture chair",Vector3(x,0.5,20.85+row*1.45),Vector3(0.88,1,0.82),OAK,PLUM,BRONZE)
	for x in [69,74,79,84]:
		Cases.washstand(m,Vector3(80+(x-69)*0.4,0,43.5),PI)
	for z in [16,28]:
		Art._hang(m,"Lectures",Art.LECTURES,Vector3(67.87,2.22,z),-PI/2,2.2,INK,STONE,0.07,true)


static func _workrooms(m) -> void:
	for y in [-4.2,0,5.4]:
		for x in [25,35]:
			Cases.filing(m,"Cabinet",Vector3(x,y,1.25),Vector3(2.5,1.65,0.62),JADE,3)
		for x in [9,13,19.5,70,79]:
			Cases.shelf(m,"Storage",Vector3(x,y,0.8),Vector3(3,2.25,0.7),OAK,STOCK)
	for x in [13.3,16.5,20,23]:
		Cases.shelf(m,"Library",Vector3(x,5.4,27),Vector3(2.66,2,0.58),OAK,STOCK)
	for x in [4,9,15,20,41]:
		Cases.shelf(m,"Shelving",Vector3(x,-4.2,24),Vector3(3,2.34,0.7),JADE,STOCK,PI,true)
		Cases.road_case(m,Vector3(x,-4.2,18))
	for x in [47,54]:
		Cases.table(m,"Preparation bench",Vector3(x,-4.2,4),Vector3(3.5,0.91,1.4),STONE,INK,true)
		Cases.table(m,"Assembly table",Vector3(x,0,4),Vector3(3.5,0.91,1.4),STONE,INK,true)
	for x in [72,76]:
		_cylinder(m,Vector3(x,-2.64,21),3.1,1.18,JADE,&"painted_metal",true)
		_cylinder(m,Vector3(x,-0.72,21),0.85,0.17,BRONZE,&"bronze")
		m.box("Blower",Vector3(x,-3,4),Vector3(3,2.4,3),JADE,true,&"painted_metal")
	for x in [82,84,86]:
		Cases.filing(m,"Cabinet",Vector3(x,-4.2,25),Vector3(1.75,2.2,0.88),INK,2)
		Cases.road_case(m,Vector3(x,5.4,35))


static func _register_drawing(m, at: Vector3) -> void:
	var board := Node3D.new()
	board.name = "Loan condition drawing"
	board.position = at + Vector3(0, 1.135, 0.08)
	board.rotation.x = -0.57
	m.add_child(board)
	m._mesh_box("Drawing board", Vector3.ZERO, Vector3(0.79,0.53,0.032),OAK,board,&"case_oak")
	m._mesh_box("Paper stop", Vector3(0,-0.252,0.031), Vector3(0.79,0.022,0.036),BRONZE,board,&"bronze")
	m.box("Easel strut", at+Vector3(0,1.055,-0.19),Vector3(0.04,0.36,0.04),OAK,false,&"oak")
	m.get_child(-1).rotation.x = 0.56
	var sheet := MeshInstance3D.new()
	var paper := QuadMesh.new()
	paper.size = Vector2(0.73,0.479)
	sheet.mesh = paper
	sheet.position.z = 0.017
	var ink := StandardMaterial3D.new()
	ink.albedo_texture = REPAIR_DRAWING
	ink.roughness = 1.0
	ink.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	sheet.material_override = ink
	board.add_child(sheet)
	for line in [
		["FOUNDERS’ CUP", -0.075,0.188,48],
		["LC  17", 0.274,0.188,36],
		["PUNCHES", 0.19,0.017,29],
		["SOLDER", 0.19,-0.127,29],
		["LOAN REGISTER     /     CONDITION AT RECEIPT", 0,-0.19,31]
	]:
		var label := Label3D.new()
		label.text = line[0]
		label.font_size = line[3]
		label.pixel_size = 0.00071
		label.position = Vector3(line[1],line[2],0.018)
		label.outline_size = 0
		label.modulate = Color("#24383c")
		board.add_child(label)


static func desk(m, id: String, at: Vector3, title: String) -> void:
	m.stations[id] = at+Vector3(0,1.2,0.18)
	if id.ends_with("_exit"):
		m.stations[id] = at+Vector3.UP*1.83
		_cylinder(m,at+Vector3.UP*0.85,1.7,0.1,INK,&"painted_metal",true)
		_cylinder(m,at+Vector3.UP*0.1,0.2,0.35,INK,&"painted_metal")
		for side in [-1,1]:
			m.sign_text(title,at+Vector3(0,1.54,side*0.12),0 if side==1 else PI,0.0055,true,&"cream")
		m.fixture(at+Vector3.UP*1.88,false,4)
		return
	Cases.table(m,title,at,Vector3(1.95,0.91,0.96),OAK,INK,id in ["photo","demo","print"])
	m.box("Front",at+Vector3(0,0.49,0.36),Vector3(1.81,0.78,0.15),JADE,false,&"matte_wood")
	m.box("Brass edge",at+Vector3(0,0.84,0.44),Vector3(1.9,0.05,0.04),BRONZE,false)
	m.sign_text(title,at+Vector3(0,0.59,0.49),0,0.0036,true,&"cream")
	if id == "register" and m.scenario == m.CUP:
		_register_drawing(m, at)
	else:
		m.box("Proof",at+Vector3(0,0.92,0.1),Vector3(0.57,0.02,0.46),STONE,false)
		for i in 6:
			m.box("Ink",at+Vector3(-0.05,0.934,i*0.048),Vector3(0.36,0.005,0.012),INK,false)
	if id in ["label","mic"]:
		for x in [-0.3,0.3]:
			_cylinder(m,at+Vector3(x,1.23,-0.05),0.67,0.019,BRONZE,&"bronze")
	if id in ["mic","lecture"]:
		_cylinder(m,at+Vector3(-0.53,1.16,0),0.53,0.029,INK,&"painted_metal")
		_cylinder(m,at+Vector3(-0.53,1.5,0),0.18,0.064,BRONZE,&"bronze")
	elif id in ["projection","print","photo"]:
		m.box("Housing",at+Vector3(-0.48,1.07,-0.1),Vector3(0.6,0.3,0.5),INK,false)
		_cylinder(m,at+Vector3(-0.48,1.3,-0.1),0.15,0.26,BRONZE,&"bronze")
	elif id in ["ticket","school","register","curator"]:
		Cases.telephone(m,at+Vector3(-0.58,0.925,0),0)
	else:
		Cases.books(m,at+Vector3(-0.58,0.925,0),PLUM,0)
	_cylinder(m,at+Vector3(0.68,1.18,-0.13),0.54,0.025,BRONZE,&"bronze")
	_cylinder(m,at+Vector3(0.68,1.47,-0.13),0.21,0.24,JADE,&"painted_metal",false,0.53)
	m.box("Reading lamp",at+Vector3(0.68,1.36,-0.13),Vector3(0.29,0.026,0.28),STONE,false,&"bulb")
	m.practical("Reading light",at+Vector3(0.65,1.27,-0.12),Color("#ffe8bb"),0.46,1.8)


static func _directory(m, at: Vector3, lines: Array) -> void:
	m.box("Directory frame",at,Vector3(3.22,1.78,0.085),BRONZE,false,&"painted_metal")
	m.box("Felt board",at+Vector3.BACK*0.048,Vector3(3.14,1.7,0.02),INK,false,&"fabric")
	for i in lines.size():
		m.sign_text(lines[i],at+Vector3(0,0.6-i*0.3,0.065),0,0.005 if i==0 else 0.0038,false,&"cream")
	m.box("Picture light",at+Vector3(0,0.97,0.16),Vector3(1.74,0.1,0.31),BRONZE,false)
	m.box("Lamp",at+Vector3(0,0.91,0.16),Vector3(1.69,0.035,0.24),STONE,false,&"bulb")


static func _wayfinding(m) -> void:
	_directory(m,Vector3(17.02,2.2,32.16),[
		"HANDS THAT MADE LINDEN","2     LIBRARY   ·   CURATOR","G     LOAN GALLERY   ↑",
		"G     COURT   ·   GARDEN   →","B1    WORKROOMS VIA NORTH STAIR"])
	_directory(m,Vector3(40,2.17,13.16),[
		"EXHIBITION   /   WEST","←    REGISTRAR   ·   LOANS","↑    N STAIR   ·   B1 & 2",
		"→    PRINT   ·   LECTURES","B1    CONSERVATION   ·   PHOTO"])
	_directory(m,Vector3(76,2.2,32.16),[
		"EDUCATION WING","←    FOYER   ·   GARDEN","↑    PUBLIC LECTURES",
		"G     PRINT VIA NORTH WALK","2     PROJECTION VIA E STAIR"])
	_directory(m,Vector3(35,2.12,9.16),[
		"NORTH WALK","←    LOANS   ·   WEST GALLERIES","→    SCHOOL   ·   PRINT",
		"B1    PHOTOGRAPHY   ·   LAB","2     LIBRARY   ·   CURATOR"])
	for x in [4,8,38]:
		var c := Vector3(x,3.0,44.19)
		m.box("Exhibition showcase",c,Vector3(2.86,3.72,0.14),INK,false)
		m.box("Poster field",c+Vector3.BACK*0.08,Vector3(2.74,3.6,0.03),STONE,false)
		Art._hang(m,"Autumn exhibition",Art.RIVER if x==4 else (Art.ABSTRACT if x==8 else Art.STARS),c+Vector3(0,0.24,0.104),0,2.4,OAK,STONE,0.07,true)
		var caption := "LINDEN   /   1908" if x==4 else ("THE VENN STUDIO" if x==8 else "EVENING LECTURES")
		m.sign_text(caption,c+Vector3(0,-1.34,0.12),0,0.005,false,&"dark")
