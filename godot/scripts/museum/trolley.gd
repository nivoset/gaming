extends AnimatableBody3D

const Cup := preload("res://scripts/museum/founders_cup.gd")
const Guard := preload("res://scripts/guard.gd")
const POINTS := [Vector3(34.5,0,11),Vector3(34.5,0,22.5),Vector3(19,0,22.5),Vector3(34.5,0,22.5)]
const TITLES := ["Loan landing","Sculpture court","Loan gallery","Sculpture court"]
const OAK := Color("#734831")
const BRASS := Color("#be9855")

var patrol_name := "Trolley porter"
var reaction := Guard.Reaction.new()
var original := randi_range(0,1)
var _stop := 0
var _pause := 21.0
var _cups: Array[Node3D] = []
var _porter := Node3D.new()
var _face: Guard.Face
var _motion: Guard.MaplewoodLocomotion


func build(m) -> void:
	sync_to_physics = false
	position = POINTS[0]
	collision_layer = 1
	collision_mask = 0
	var block := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.63,0.94,0.82)
	block.shape = shape
	block.position.y = 0.47
	add_child(block)
	for y in [0.19,0.9]:
		m._mesh_box("Serving shelf",Vector3(0,y,0),Vector3(1.62,0.075,0.82),OAK,self,&"case_oak")
		m._mesh_box("Velvet",Vector3(0,y+0.045,0),Vector3(1.54,0.015,0.79),Color("#5a2332"),self,&"velvet")
	for x in [-0.76,0.76]:
		for z in [-0.36,0.36]:
			m._mesh_box("Rail",Vector3(x,0.56,z),Vector3(0.042,0.96,0.042),BRASS,self)
			_round(self,Vector3(x,0.1,z),0.1,0.1,0.064,Color("#282627")).rotation.z = PI/2
	for index in 2:
		var cup := Node3D.new()
		add_child(cup)
		cup.position = Vector3(-0.4+index*0.8,0.956,0)
		_cups.append(cup)
		m._mesh_box("Identity card",Vector3(cup.position.x,0.89,0.424),Vector3(0.22,0.145,0.018),Color("#f4e4b8"),self)
		var card := Label3D.new()
		card.text = "A" if index==0 else "B"
		card.pixel_size = 0.003
		card.font_size = 36
		card.modulate = Color("#1f2528")
		card.outline_size = 0
		card.position = Vector3(cup.position.x,0.89,0.435)
		add_child(card)
		Cup.build(cup, index == original)
	add_child(_porter)
	var model := (Guard.MODELS[Guard.Model.HAROLD] as PackedScene).instantiate() as Node3D
	_porter.add_child(model)
	model.position.z = 0.92
	var body := model.get_node("Body") as MeshInstance3D
	_face = Guard.Face.new(body, Guard.Model.HAROLD, "Trolley porter")
	Guard.apply_outfit(body, Color("#507674"))
	_motion = Guard.MaplewoodLocomotion.new(body, Guard.STRIDES[Guard.Model.HAROLD])
	_face.rig.bind_motion(_motion)
	_porter.rotation.y = PI


func _round(parent: Node3D, at: Vector3, bottom: float, top: float, h: float, color: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bottom
	mesh.top_radius = top
	mesh.height = h
	return _metal(parent,mesh,at,color)


func _metal(parent: Node3D, mesh: Mesh, at: Vector3, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 0.42
	mat.roughness = 0.29
	item.material_override = mat
	item.mesh = mesh
	item.position = at
	parent.add_child(item)
	return item


func stopped() -> bool:
	return _pause>0


func place() -> String:
	return ("" if stopped() else "To ") + TITLES[_stop]


func hold(seconds: float) -> void:
	_pause = maxf(_pause,seconds)
	_face.react(Guard.Face.Mood.CURIOUS, 1.5, global_position + Vector3.UP)


func depart() -> void:
	_pause = 0
	_stop = (_stop+1)%POINTS.size()


func take_original() -> void:
	_cups[original].hide()


func eye_position() -> Vector3:
	return _porter.to_global(Vector3(0, _motion.eye_height(), 0.92))


func _animate(delta: float, distance: float) -> void:
	_motion.step(delta, distance)
	_face.update(delta, Guard.Face.Mood.CALM, eye_position(), _porter.global_basis)
	reaction.set_kind(Guard.Cue.CURIOUS if _face.mood == Guard.Face.Mood.CURIOUS else Guard.Cue.NONE, delta)


func advance(delta: float) -> void:
	if stopped():
		_pause -= delta
		_animate(delta, 0.0)
		if _pause<=0:
			depart()
		return
	var target: Vector3 = POINTS[_stop]
	var offset := target-position
	_porter.rotation.y = rotate_toward(_porter.rotation.y,atan2(-offset.x,-offset.z),delta*3.5)
	var previous := position
	position = position.move_toward(target,1.4*delta)
	_animate(delta, position.distance_to(previous))
	if position==target:
		_pause = 22
