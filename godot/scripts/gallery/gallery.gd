extends RefCounted

const Finishes := preload("res://scripts/museum/finishes.gd")
const Moth := preload("res://scripts/gallery/glass_moth.gd")
const MOON := preload("res://assets/gallery/moon.svg")
const TIGER := preload("res://assets/gallery/tiger.svg")
const PLATES := [
	[MOON, "ACTIAS  LUNA     /     04"],
	[TIGER, "PAPILIO  GLAUCUS     /     12"],
	[preload("res://assets/gallery/eyes.svg"), "EYESPOTS     /     16"],
	[preload("res://assets/gallery/series.svg"), "FIELD  SERIES     /     23"]
]
const CENTER := Vector3(1,0,0)
const FIELD := 3.0
const GATE_Z := 16.81
const LEAF_DEPTH := 0.052
const OPENING := 3.36
const STOCK := Color("#ead9ad")
const INK := Color("#203436")

var m
var oak := Finishes.make(&"oak",Color("#865639"))
var walnut := Finishes.make(&"matte_wood",Color("#563627"))
var peacock := Finishes.make(&"peacock",Color.WHITE)
var brass := Finishes.make(&"bronze",Color("#ce9c52"))
var floor_finish := Finishes.make(&"chip_floor",Color.WHITE)
var ivory := Finishes.make(&"matte_plaster",Color("#e1d6ba"))
var dark := Finishes.make(&"painted_metal",Color("#192c2d"))
var velvet := Finishes.make(&"velvet",Color("#752e30"))
var enamel := Finishes.make(&"painted_metal",Color("#21504c"))
var lamp := StandardMaterial3D.new()
var warning := StandardMaterial3D.new()


func build(mission) -> void:
	m = mission
	floor_finish.albedo_color = Color("#a9a8a3")
	peacock.albedo_color = Color("#b9b3aa")
	lamp.emission_enabled = true
	lamp.emission = Color("#ffdb99")
	lamp.emission_energy_multiplier = 1.6
	warning.albedo_color = Color("#ae3020")
	warning.emission_enabled = true
	warning.emission = Color("#a5260e")
	warning.emission_energy_multiplier = 0.72
	_shell()
	_cases()
	_display()
	_exit()
	_lighting()


func group(parent: Node3D, label: String, at: Vector3, yaw := 0.0) -> Node3D:
	var node := Node3D.new()
	node.name = label
	node.position = at
	node.rotation.y = yaw
	parent.add_child(node)
	return node


func rod(parent: Node3D, a: Vector3, b: Vector3, radius: float, mat: Material) -> MeshInstance3D:
	var cylinder := CylinderMesh.new()
	cylinder.height = a.distance_to(b)
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.radial_segments = 12
	var mesh := MeshInstance3D.new()
	mesh.mesh = cylinder
	mesh.material_override = mat
	mesh.position = (a+b)*0.5
	mesh.quaternion = Quaternion(Vector3.UP, (b-a).normalized())
	parent.add_child(mesh)
	return mesh


func _type(parent: Node3D, words: String, at: Vector3, height: float, color := STOCK) -> void:
	var title := Label3D.new()
	title.name = "Lettering"
	title.text = words
	title.font_size = 64
	title.pixel_size = height / 64.0
	title.outline_size = 0
	title.position = at
	title.modulate = color
	title.shaded = true
	title.double_sided = false
	parent.add_child(title)


func _plaque(parent: Node3D, words: String, at: Vector3, width: float, height: float) -> void:
	m._box("Brass rim",at,Vector3(width,height,0.035),brass,parent)
	m._box("Enamel face",at+Vector3.BACK*0.022,Vector3(width-0.035,height-0.035,0.016),dark,parent)
	_type(parent,words,at+Vector3.BACK*0.033,minf(height*0.57,width/(words.length()*0.75)))


func _plate(parent: Node3D, at: Vector3, width: float, index: int) -> void:
	var panel := group(parent,"Entomology plate",at)
	var size := Vector3(width,width*1.03,0.086)
	m._box("Walnut shadow box",Vector3.ZERO,size,walnut,panel)
	m._box("Gilt filet",Vector3.BACK*0.045,size*Vector3(0.948,0.95,0.15),brass,panel)
	var paper := StandardMaterial3D.new()
	paper.albedo_texture = PLATES[index][0]
	paper.roughness = 1.0
	paper.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var print_mesh := QuadMesh.new()
	print_mesh.size = Vector2(width*0.91,width*0.768)
	var print_face := MeshInstance3D.new()
	print_face.mesh = print_mesh
	print_face.material_override = paper
	print_face.position = Vector3(0,width*0.076,0.054)
	panel.add_child(print_face)
	var caption: String = PLATES[index][1]
	_type(panel,caption,Vector3(0,-0.38*width,0.055),width*0.046,INK)


func _shell() -> void:
	m._solid("Stone floor", Vector3(0,-0.35,0),Vector3(34,0.7,34),floor_finish)
	m._box("Ceiling",Vector3(0,4.48,0),Vector3(34,0.18,34),ivory)
	m._solid("End wall",Vector3(0,2.2,-17),Vector3(34,4.4,0.6),peacock)
	# Cut the south opening out of the masonry AND the interior panelling.
	var wing := (34.0 - OPENING) / 2
	for side: float in [-1,1]:
		m._solid("South wall",Vector3(side*(17-wing/2),2.2,17),Vector3(wing,4.4,0.6),peacock)
		m._solid("Side wall",Vector3(side*17,2.2,0),Vector3(0.6,4.4,34),peacock)
	m._solid("South lintel",Vector3(0,3.54,17),Vector3(OPENING,1.72,0.6),peacock)
	for i in 4:
		var wall := group(m,"Gallery perimeter",Vector3.FORWARD.rotated(Vector3.UP,i*PI/2)*16.7,i*PI/2)
		var spans := [Vector2(-16.7,16.7)]
		if i == 2:
			spans = [Vector2(-16.7,-OPENING/2),Vector2(OPENING/2,16.7)]
		for span: Vector2 in spans:
			var width := span.y - span.x
			var mid := (span.x + span.y) / 2
			m._box("Wainscot",Vector3(mid,0.52,0.03),Vector3(width,1.04,0.06),walnut,wall)
			for y in [0.09,1.04]:
				m._box("Rail",Vector3(mid,y,0.06),Vector3(width,0.09,0.09),oak,wall)
			for x in range(ceili(span.x),floori(span.y)+1):
				m._box("Raised stile",Vector3(x,0.54,0.07),Vector3(0.045,0.91,0.04),oak,wall)
		for y in [3.99,4.25]:
			m._box("Rail",Vector3(0,y,0.06),Vector3(33.4,0.09,0.09),oak,wall)
		for bay in 4:
			var x: int = [-12,-6,6,12][bay]
			_plate(wall,Vector3(x,2.27,0.056),1.78,(bay+i)%4)
	for x in range(-15,16,5):
		m._box("Ceiling rail",Vector3(x,4.26,0),Vector3(0.17,0.26,33.4),walnut)
		m._box("Divider strip",Vector3(x,0.002,0),Vector3(0.026,0.004,33.4),brass)
	for z in range(-15,16,5):
		m._box("Coffer",Vector3(0,4.28,z),Vector3(33.4,0.18,0.15),oak)
		m._box("Divider strip",Vector3(0,0.002,z),Vector3(33.4,0.004,0.026),brass)
	# Retain the north landing and anchor as the skylight arrival landmark.
	m._solid("Skylight landing",Vector3(0,3.1,-11),Vector3(4,0.25,3),walnut)
	m._solid("Silk-line anchor",Vector3(0,3.4,-13),Vector3(0.5,0.5,0.5),brass)
	m._box("Frosted skylight",Vector3(0,4.11,-11),Vector3(4.1,0.045,3.4),lamp)
	for i in range(-2,3):
		m._box("Skylight mullion",Vector3(i,4.06,-11),Vector3(0.068,0.09,3.4),dark)
	for x in [-1.94,1.94]:
		for z in [-9.58,-12.42]:
			rod(m,Vector3(x,3.19,z),Vector3(x,4.35,z),0.042,dark)
	rod(m,Vector3(0,0.08,-13.1),Vector3(0,3.4,-13.1),0.012,ivory)


func _cases() -> void:
	var bench: StaticBody3D = m._solid("Reading bench", Vector3(-15.7, 0.25, 13), Vector3(0.68, 0.5, 2.6), walnut)
	bench.get_node("Surface").hide()
	m._box("Teak rail", Vector3(0, 0.11, 0), Vector3(0.68, 0.11, 2.6), oak, bench)
	m._box("Brass welt", Vector3(0, 0.17, 0), Vector3(0.676, 0.014, 2.58), brass, bench)
	for side in [-1, 1]:
		m._box("Reading seat", Vector3(0, 0.213, side * 0.648), Vector3(0.66, 0.074, 1.28), velvet, bench)
		for end in [-1, 1]:
			rod(bench, Vector3(end * 0.26, -0.25, side * 1.13), Vector3(end * 0.21, 0.075, side * 1.10), 0.035, brass)
	for side: float in [-1,1]:
		var divider: StaticBody3D = m._solid("Room divider",Vector3(side*10,1.5,-7),Vector3(14,3,0.4),peacock)
		m._box("Cornice",Vector3(0,1.52,0),Vector3(14,0.115,0.49),walnut,divider)
		for face: float in [-1,1]:
			var bay := group(divider,"Taxonomy",Vector3(0,0,face*0.2),0 if face>0 else PI)
			m._box("Base",Vector3(0,-1.07,0.02),Vector3(14,0.86,0.04),walnut,bay)
			m._box("Rail",Vector3(0,-0.62,0.04),Vector3(14,0.035,0.06),brass,bay)
			for i in 3:
				_plate(bay,Vector3(-4.6+4.6*i,0.38,0.05),1.64,(i+int(side)+int(face)+4)%4)
	# Double-sided header clears both walking paths through the divider.
	var header := group(m,"Exhibition lintel",Vector3(0,3.47,-7))
	m._box("Framed valance",Vector3.ZERO,Vector3(6.38,1.05,0.39),walnut,header)
	for side: float in [-1,1]:
		var face := group(header,"Fascia",Vector3(0,0,side*0.20),0 if side>0 else PI)
		_plaque(face,"W I N G S    A T    D U S K",Vector3.ZERO,5.94,0.74)
	var plinth: StaticBody3D = m._solid("Low plinth",Vector3(-5,0.55,-1),Vector3(4,1.1,1.1),walnut)
	m._box("Specimen tray",Vector3(0,0.51,0),Vector3(4.04,0.085,1.13),oak,plinth)
	for x in [-1.25,0,1.25]:
		var drawer := group(plinth,"Study drawer",Vector3(x,0.555,0))
		drawer.rotation.x = -PI/2
		_plate(drawer,Vector3.ZERO,0.91,3 if x==0 else (1 if x<0 else 2))
	var tall: StaticBody3D = m._solid("Tall display wall",Vector3(5,1.65,-2.5),Vector3(0.5,3.3,7),peacock)
	for side: float in [-1,1]:
		var face := group(tall,"Life cycle",Vector3(0.25*side,0,0),side*PI/2)
		_plate(face,Vector3(-1.65,0.074,0.05),1.94,0 if side<0 else 3)
		_plate(face,Vector3(1.65,0.074,0.05),1.94,2 if side<0 else 1)
		_plaque(face,"L E P I D O P T E R A",Vector3(0,1.34,0.035),4.1,0.37)
	var crate: StaticBody3D = m._solid("Crate cover",Vector3(9,0.65,4),Vector3(2,1.3,2),oak)
	for i in 4:
		var face := group(crate,"Shipping straps",Vector3.BACK.rotated(Vector3.UP,i*PI/2),i*PI/2)
		for x in [-0.78,0.78]:
			m._box("Band",Vector3(x,0,0.01),Vector3(0.082,1.3,0.032),dark,face)
		for y in [-0.54,0.54]:
			m._box("Batten",Vector3(0,y,0.02),Vector3(2,0.13,0.06),walnut,face)
		_plaque(face,"FRAGILE   /   GLASS",Vector3(0,0.1,0.02),1.15,0.27)
	var stores: StaticBody3D = m._solid("Service corridor",Vector3(-11,1.4,-1),Vector3(1.8,2.8,11),walnut)
	for side: float in [-1,1]:
		var storage := group(stores,"Collection storage",Vector3(0.90*side,0,0),side*PI/2)
		for col in 7:
			for row in 6:
				var center := Vector3((col-3)*1.54,(row-2.5)*0.409,0.018)
				m._box("Specimen drawer",center,Vector3(1.49,0.38,0.04),oak,storage)
				m._box("Card holder",center+Vector3(0,0.046,0.03),Vector3(0.39,0.135,0.028),brass,storage)
				m._box("Card",center+Vector3(0,0.046,0.048),Vector3(0.32,0.088,0.01),ivory,storage)
				m._box("Pull",center+Vector3(0,-0.092,0.05),Vector3(0.21,0.035,0.053),dark,storage)
	_plaque(stores,"COLLECTIONS",Vector3(0,0.69,5.52),1.66,0.36)
	_plate(stores,Vector3(0,-0.28,5.55),1.39,3)
	var desk: StaticBody3D = m._add_interactable("Ledger page",Vector3(-8,0.5,3),Vector3(0.7,1,0.4),walnut,m.Interaction.OPTIONAL)
	m._box("Desk top",Vector3(0,0.507,0),Vector3(0.75,0.055,0.45),oak,desk)
	_plaque(desk,"ACCESSIONS",Vector3(0,0.32,0.21),0.62,0.15)
	var book := group(desk,"Ledger",Vector3(0,0.557,0),-0.13)
	m._box("Binding",Vector3.ZERO,Vector3(0.48,0.04,0.34),velvet,book)
	for side in [-1,1]:
		m._box("Paper",Vector3(0.113*side,0.03,0),Vector3(0.218,0.023,0.31),ivory,book)
		for row in 7:
			m._box("Entry",Vector3(0.113*side,0.043,row*0.035-0.11),Vector3(0.16,0.002,0.005),dark,book)


func _display() -> void:
	var sensor := Area3D.new()
	sensor.name = "PressureSensor"
	sensor.position = CENTER + Vector3.UP * 0.21
	sensor.collision_layer = 0
	sensor.collision_mask = 2
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(FIELD,0.42,FIELD)
	sensor.add_child(shape)
	sensor.body_entered.connect(m._pressure_crossed)
	m.add_child(sensor)
	m._box("Pressure mat",CENTER+Vector3.UP*0.01,Vector3(FIELD,0.014,FIELD),velvet)
	var base: StaticBody3D = m._add_interactable("Primary display",CENTER+Vector3.UP*0.65,Vector3(1.4,1.3,1.4),walnut,m.Interaction.PRIMARY)
	m.gallery_display = base
	for y in [0.1,1.26]:
		m._box("Brass band",CENTER+Vector3.UP*y,Vector3(1.43,0.045,1.43),brass)
	m._box("Felt",CENTER+Vector3.UP*1.31,Vector3(1.4,0.024,1.4),dark)
	for i in 4:
		var face := group(m,"Display face",CENTER,i*PI/2)
		_plaque(face,"GLASS  MOTH",Vector3(0,0.88,0.718),1.12,0.265)
		_type(face,"No.  38     /     1972",Vector3(0,0.59,0.707),0.078)
		rod(face,Vector3(0.67,1.3,0.67),Vector3(0.67,2.54,0.67),0.017,brass)
		m._box("Light strip",Vector3(0,2.49,0.625),Vector3(1.27,0.023,0.028),lamp,face)
		m._box("Sensor edge",Vector3(0,0.023,FIELD/2-0.034),Vector3(FIELD,0.01,0.068),warning,face)
		m._box("Mat binding",Vector3(0,0.023,FIELD/2-0.105),Vector3(FIELD-0.2,0.01,0.023),brass,face)
		var stencil := group(face,"Pressure warning",Vector3(0,0.022,1.13))
		stencil.rotation.x = -PI/2
		_type(stencil,"P R E S S U R E",Vector3.ZERO,0.195)
		m._box("Brass stop line",Vector3(0,0.007,2.38),Vector3(1.86,0.005,0.077),brass,face)
		for side in [-1,1]:
			m._box("End cap",Vector3(0.89*side,0.007,2.47),Vector3(0.08,0.005,0.23),brass,face)
	m._box("Canopy",CENTER+Vector3.UP*2.54,Vector3(1.45,0.085,1.45),dark)
	m._box("Canopy trim",CENTER+Vector3.UP*2.585,Vector3(1.47,0.016,1.47),brass)
	m._target_display = group(m,"Exhibit",CENTER+Vector3.UP*1.33)
	Moth.build(self,m._target_display)


func _exit() -> void:
	# Two leaves share one interaction and one thin collision plane.
	var gate: StaticBody3D = m._add_interactable("Extraction gate",Vector3(0,1.3,GATE_Z),
		Vector3(3.08,2.6,LEAF_DEPTH),enamel,m.Interaction.EXIT)
	m.gallery_gate = gate
	gate.get_node("Surface").hide()
	var front := group(gate,"Doors",Vector3.ZERO,PI)
	m._box("Threshold",Vector3(0,-1.294,0.075),Vector3(3.1,0.012,0.35),brass,front)
	m._box("Meeting strip",Vector3.ZERO,Vector3(0.018,2.6,0.045),dark,front)
	for side in [-1,1]:
		m._solid("South jamb",Vector3(side*1.61,1.3,17),Vector3(0.14,2.6,0.6),walnut)
		m._box("Architrave",Vector3(1.655*side,0,0.165),Vector3(0.23,2.6,0.11),oak,front)
		m._box("Jamb bead",Vector3(1.56*side,0,0.224),Vector3(0.022,2.6,0.012),brass,front)
		m._box("Plinth block",Vector3(1.655*side,-1.18,0.174),Vector3(0.25,0.24,0.13),walnut,front)
		var door := group(front,"Door leaf",Vector3(0.77*side,0,0))
		m._box("Enamel panel",Vector3.ZERO,Vector3(1.532,2.6,LEAF_DEPTH),enamel,door)
		m._box("Window frame",Vector3(0,0.48,0.039),Vector3(0.91,0.94,0.028),brass,door)
		m._box("Wired glass",Vector3(0,0.48,0.055),Vector3(0.83,0.87,0.008),dark,door)
		m._box("Kick plate",Vector3(0,-1.09,0.029),Vector3(1.44,0.36,0.008),brass,door)
		for x in [-0.55,0.55]:
			m._box("Push bar socket",Vector3(x,-0.27,0.064),Vector3(0.078,0.135,0.078),brass,door)
		rod(door,Vector3(-0.56,-0.27,0.104),Vector3(0.56,-0.27,0.104),0.024,brass)
		for y in [-0.98,0.0,0.99]:
			rod(door,Vector3(0.763*side,y-0.07,0.032),Vector3(0.763*side,y+0.07,0.032),0.016,brass)
	m._solid("Gate head",Vector3(0,2.64,17),Vector3(OPENING,0.08,0.6),walnut)
	m._box("Transom",Vector3(0,1.64,0.17),Vector3(3.54,0.68,0.12),walnut,front)
	m._box("Cap moulding",Vector3(0,1.98,0.19),Vector3(3.64,0.075,0.17),oak,front)
	_plaque(front,"SOUTH  GATE",Vector3(0,1.64,0.24),2.75,0.51)
	m._box("Exit lamp",Vector3(0,2.19,0.18),Vector3(0.94,0.37,0.15),lamp,front)
	_type(front,"E X I T",Vector3(0,2.19,0.26),0.23,INK)


func _pool(at: Vector3, power: float, reach: float, shadows := false) -> void:
	var bulb := OmniLight3D.new()
	bulb.position = at
	bulb.light_color = Color("#ffdfac")
	bulb.light_energy = power
	bulb.light_specular = 0.28
	bulb.omni_range = reach
	bulb.shadow_enabled = shadows
	bulb.shadow_blur = 2.2
	m.add_child(bulb)


func _lighting() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#14212a")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#a7b6bd")
	env.ambient_light_energy = 0.22
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	m.add_child(world)
	for x in [-12,-4,4,12]:
		for z in [-12,-4,4,12]:
			var at := Vector3(x,3.69,z)
			rod(m,at,at+Vector3.UP*0.7,0.024,brass)
			rod(m,at,at+Vector3.UP*0.13,0.37,dark).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rod(m,at,at+Vector3.UP*0.026,0.38,brass).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var diffuser: MeshInstance3D = m._oval(at-Vector3.UP*0.065,Vector3(0.32,0.19,0.32),lamp,m)
			diffuser.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_pool(at-Vector3.UP*0.28,0.73,9.6,abs(x)==4 and abs(z)==4)
	for side in [-1,1]:
		var at := CENTER+Vector3(0,3.81,side*3.2)
		rod(m,at,at+Vector3.UP*0.58,0.024,dark)
		var beam := SpotLight3D.new()
		m.add_child(beam)
		beam.position = at
		beam.look_at(CENTER+Vector3.UP*1.73)
		beam.light_color = Color("#fff1d1")
		beam.light_energy = 1.65
		beam.spot_range = 6.5
		beam.spot_angle = 26
		beam.spot_angle_attenuation = 0.63
		rod(beam,Vector3.ZERO,Vector3.BACK*0.29,0.135,dark)
		rod(beam,Vector3.ZERO,Vector3.FORWARD*0.015,0.113,lamp)
	_pool(CENTER+Vector3.UP*2.36,0.16,1.58)
	_pool(Vector3(0,3.4,15),1.15,4.2)
