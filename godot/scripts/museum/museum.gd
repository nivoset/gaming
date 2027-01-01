extends "res://scripts/venue_geometry.gd"

const Guard := preload("res://scripts/guard.gd")
const Layout := preload("res://scripts/museum/layout.gd")
const Plan := preload("res://scripts/museum/plan.gd")
const Decor := preload("res://scripts/museum/exhibition.gd")
const Finishes := preload("res://scripts/museum/finishes.gd")
const Cast := preload("res://scripts/museum/cast.gd")
const Cart := preload("res://scripts/museum/trolley.gd")
const START := Vector3(23,0.04,82)
const CASE_IN_HAND := Vector3(0, -0.38, -0.56)
const CUP := 0
const OPENING := 1
const FOOT := "Crescent repair"
const MARK := "Three punches"
const BOTTOM := -4.2
const TOP := 5.4

# A desk location is the centre of its work surface. Signs face the open (+Z) side.
const DESKS := {
	"register": [Vector3(30,0,5),"Loan register","Read repair drawing and rubbing"],
	"demo": [Vector3(30,BOTTOM,5),"Conservation","Angle the inspection lamp"],
	"photo": [Vector3(31,BOTTOM,19),"Contact prints","Read numbered photographs"],
	"label": [Vector3(15,0,16),"Venn Studio · 1938","Check the exhibition caption"],
	"print": [Vector3(74,0,5),"Label press","Check the reprint order"],
	"projection": [Vector3(74,TOP,36),"Slide carousel","Match the uncropped slide"],
	"lecture": [Vector3(74,0,17),"Lecture desk","Cue the restored slide"],
	"library": [Vector3(18,TOP,19),"Catalog proof","Examine the disputed catalog"],
	"curator": [Vector3(30,TOP,5),"Curator","Submit the signed proof"],
	"mic": [Vector3(26,0,36),"Rotunda • PA","Request the public correction"],
	"school": [Vector3(72,0,38),"Program desk","Read the school program"],
	"ticket": [Vector3(19,0,38),"Information","Read the exhibition program"],
	"lift": [Vector3(12,0,35),"Gallery lift","Take lift to the mezzanine"],
	"down": [Vector3(12,TOP,35),"Gallery lift","Take lift to the rotunda"],
	"garden_exit": [Vector3(50,0,47),"Garden gate","Leave via the garden"],
	"school_exit": [Vector3(67,0,49),"Education pickup","Leave with the school party"],
	"main_exit": [Vector3(25,0,50),"Main steps","Leave by the rotunda"]
}
const NAMES := {"B":"B1","G":"G","U":"2"}
var scenario := CUP
var solved := false
var method := ""
var route_flags := {}
var stations := {}
var trolley
var watches: Array = []
var readers: Array = []
var _finishes := {}
var _held: Node3D
var _case_stashed := false
var _credit_at := Vector3.ZERO
var _reader_name := ""
var _examined := [false,false]
var _inspection := -1
var _inspection_time := 0.0
var _light_mat := StandardMaterial3D.new()
var _lamps: Array[OmniLight3D] = []
var _lights_in := 0.0
var _current_room := ""


func build(mission) -> void:
	after_dark = scenario == OPENING
	_light_mat.emission_enabled = true
	_light_mat.emission = Color("#ffe4b0")
	_light_mat.emission_energy_multiplier = 1.65
	Decor.sky(self)
	Layout.build(self)
	Decor.build(self)
	for id: String in DESKS:
		if id == "main_exit" and scenario == CUP:
			continue
		Decor.desk(self,id,DESKS[id][0],DESKS[id][1])
	if scenario == CUP:
		trolley = Cart.new()
		add_child(trolley)
		trolley.build(self)
	Cast.build(mission,self)


func finish_material(finish: StringName, color: Color) -> StandardMaterial3D:
	if finish == &"fabric" and color in [Decor.PLUM, Decor.PLUM.lightened(0.07)]:
		finish = &"plum_cloth"
	if finish == &"bulb":
		return _light_mat
	if finish == &"" or color.a < 1.0:
		return super.finish_material(finish,color)
	if not _finishes.has(finish):
		_finishes[finish] = {}
	var palette: Dictionary = _finishes[finish]
	if not palette.has(color):
		palette[color] = Finishes.make(finish,color)
	return palette[color]


func fixture(at: Vector3, tube: bool, reach: float) -> void:
	var extent := Vector3(1.45,0.1,0.32) if tube else Vector3(0.52,0.18,0.52)
	box("Fixture cap",at+Vector3.UP*extent.y,extent+Vector3(0.08,0,0.08),Layout.WOOD,false)
	box("Diffuser",at,extent,Color.WHITE,false,&"bulb")
	var light := OmniLight3D.new()
	light.position = at-Vector3.UP*0.17
	light.light_color = Color("#fff6da") if tube else Color("#ffdcaa")
	light.light_energy = 2.2 if reach>7 else 1.6
	light.omni_attenuation = 0.8
	light.omni_range = reach
	light.light_specular = 0.22
	add_child(light)
	_lamps.append(light)


func _near_lights(p: Vector3) -> void:
	# Compatibility renderers have a finite omni light budget.
	for light in _lamps:
		light.visible = p.distance_squared_to(light.position)<640 and absf(light.position.y-p.y-2.3)<4.45


func room_at(p: Vector3) -> String:
	var level := "U" if p.y>3.4 else ("B" if p.y < -1.9 else "G")
	for room: Array in Plan.ROOMS[level]:
		if Rect2(room[1],room[2],room[3],room[4]).has_point(Vector2(p.x,p.z)):
			return NAMES[level]+"   "+str(room[5]).split(" · ")[0]
	return "South gardens"


func restricted(p: Vector3) -> bool:
	if p.y < -2.0:
		return p.z<9 and (p.x<23 or (p.x>37 and p.x<60) or p.x>67) or p.z>13 and (p.x<25 or p.x>37)
	return (p.z<9 and p.x>16 and p.x<23) or (p.y>4 and p.x>60 and p.z>13 and not route_flags.has("slide"))


func objective_text() -> String:
	if solved:
		if scenario == CUP:
			return "Retrieve the fitted case at the information desk, then carry it to an exit." if _case_stashed else "Carry the original to the garden gate or education pickup outside."
		return "Vale credited • depart by the main steps, garden gate or school."
	if not method.is_empty():
		return "Wait for a visitor to notice the new credit."
	if scenario == CUP:
		if not route_flags.has("evidence"):
			return "Find the original’s marks. Choose G loan register, B1 conservation or B1 photography."
		return "Find the silver trolley on G. Inspect both cups, then case the original unseen."
	if route_flags.has("printed"):
		return "Mount the corrected strip at the loan gallery caption on G."
	if route_flags.has("loaded"):
		return "Cue the slide at the G theatre lectern."
	if route_flags.has("approved"):
		return "Have the correction announced at the rotunda PA."
	if route_flags.has("proof") and route_flags.has("release"):
		return "Show both documents to the curator on 2."
	if route_flags.has("proof"):
		return "Find the signed release in the G loan register."
	if route_flags.has("slide"):
		return "Match frame 12 at the projection booth on 2. Use E stair."
	if route_flags.has("number"):
		return "Set the corrected caption at the east print workshop on G."
	return "Restore Ada Vale’s credit. Try the loan label, B1 photographs or upper library."


func inventory_text() -> String:
	if scenario == CUP:
		if solved:
			return "Fitted case • at information desk" if _case_stashed else "Fitted case • both hands"
		if route_flags.has("evidence"):
			return FOOT+" / "+MARK
		return "Bank program"
	if solved:
		return "Ada Vale credited"
	if not method.is_empty():
		return "Waiting for a visitor to notice the credit."
	var found := PackedStringArray()
	if route_flags.has("printed"):
		found.append("LC 38 • Caption strip")
	elif route_flags.has("number"):
		found.append("LC 38")
	if route_flags.has("loaded"):
		found.append("Slide loaded")
	elif route_flags.has("slide"):
		found.append("Frame 12")
	if route_flags.has("approved"):
		found.append("Approval")
	else:
		if route_flags.has("proof"):
			found.append("Proof")
		if route_flags.has("release"):
			found.append("Release")
	return "Opening program" if found.is_empty() else " · ".join(found)


func at_station(player: Player) -> String:
	var eye := player.camera.global_position
	var aim := -player.camera.global_basis.z
	var space := get_world_3d().direct_space_state
	var closest := 3.45
	var id := ""
	for key: String in stations:
		var point: Vector3 = stations[key]
		var offset := point-eye
		var distance := offset.length()
		if distance>=closest or aim.dot(offset.normalized())<0.74:
			continue
		var query := PhysicsRayQueryParameters3D.create(eye,point,GEOMETRY|GLASS)
		if space.intersect_ray(query).is_empty():
			closest = distance
			id = key
	if trolley != null and not solved and trolley.stopped():
		var point: Vector3 = trolley.position+Vector3.UP*1.25
		var offset := point-eye
		if offset.length()<3.2 and aim.dot(offset.normalized())>0.76:
			var ray := PhysicsRayQueryParameters3D.create(eye,point,GEOMETRY|GLASS,[trolley.get_rid()])
			if space.intersect_ray(ray).is_empty():
				var a := aim.dot((offset-Vector3.RIGHT*0.4).normalized())
				var b := aim.dot((offset+Vector3.RIGHT*0.4).normalized())
				return "cup_a" if a>b else "cup_b"
	return id


func prompt_for(id: String, player: Player) -> String:
	if id.begins_with("cup"):
		var index := 0 if id=="cup_a" else 1
		var label := "A" if index==0 else "B"
		if _inspection==index and _inspection_time>0:
			var clue := "crescent seam, three punches" if trolley.original==index else "smooth rib, two punches"
			if not _examined[1-index]:
				return label+" • "+clue+"   /   Inspect the other cup"
			return "%s • %s  /  E   Try case%s" % [label,clue,"  •  WATCHED" if watched(player) else ""]
		return "E   Inspect cup "+label+"   •   Aim at either piece"
	if id.is_empty():
		return ""
	if id in ["lift", "down"]:
		return "E   "+DESKS[id][2]
	if id.ends_with("_exit"):
		if not solved:
			return "Finish the job before leaving."
		if scenario == CUP and (_case_stashed or not player.carrying_bulky):
			return "Retrieve the fitted case from the information desk before leaving."
		return "E   Leave the museum with the fitted case" if scenario == CUP else "E   Leave the museum"
	if solved and scenario == CUP and id == "ticket":
		return "E   Retrieve the fitted case" if _case_stashed else "E   Stash the fitted case at the information desk"
	if solved or not method.is_empty():
		return objective_text()
	if scenario==CUP and id not in ["register","demo","photo","lift","down"] and not id.ends_with("_exit"):
		return "E   Check the installation program"
	if scenario==CUP and route_flags.has("evidence") and id in ["register","demo","photo"]:
		return "Evidence recorded • inspect both cups on the trolley."
	if scenario==OPENING:
		match id:
			"print":
				if route_flags.has("printed"): return "Reprint complete • take the caption strip to Venn Studio."
				if route_flags.has("number"): return "E   Print the corrected caption strip"
			"label":
				if route_flags.has("printed"): return "E   Mount the corrected strip"
				return "E   Check the exhibition caption"
			"photo", "demo":
				if route_flags.has("loaded"): return "Slide matched • cue the lecturer below."
				if route_flags.has("slide"): return "Frame 12 found • take it to the projection booth."
			"projection":
				if route_flags.has("loaded"): return "Slide matched • cue the lecturer below."
				if route_flags.has("slide"): return "E   Match frame 12"
			"lecture":
				if route_flags.has("loaded"): return "E   Cue the restored slide"
			"library", "register":
				if route_flags.has("approved"): return "Approval granted • request the public correction."
				if route_flags.has("proof") and route_flags.has("release"):
					return "Release collected • show both documents to the curator."
				if id == "register":
					return "Release collected • compare it with the library proof." if route_flags.has("release") else "E   Collect the artist’s signed release"
				if route_flags.has("proof"): return "Proof examined • find the signed release at the register."
			"curator":
				if route_flags.has("approved"): return "Approval granted • request the public correction."
			"mic":
				if route_flags.has("approved"): return "E   Request the public correction"
	return "E   "+DESKS[id][2]


func watched(player: Player) -> bool:
	return _witness(player) != null


func _witness(player: Player) -> Guard:
	for g in watches:
		var diff: Vector3 = player.position-g.position
		if diff.length()<8.5 and (diff.length()<2.5 or -g.global_basis.z.dot(diff.normalized())>0.3) and g._has_sight(player):
			return g
	return null


func use(id: String, player: Player, mission) -> String:
	if id.ends_with("_exit"):
		if not solved or (scenario==CUP and (_case_stashed or not player.carrying_bulky)):
			return prompt_for(id, player)
		return "Left the museum." if mission.try_extract() else mission.EXIT_BLOCKED
	if id in ["lift","down"]:
		player.position = Vector3(12, (TOP if id=="lift" else 0.0)+0.04,38)
		player.velocity = Vector3.ZERO
		player.rotation.y = -PI/2
		return "Lift doors open • "+room_at(player.position)
	if scenario==CUP and id=="ticket" and solved:
		if _case_stashed:
			if player.crouched:
				return "Stand to lift the fitted case."
			_case_stashed = false
			_held.reparent(player.camera,false)
			_held.position = CASE_IN_HAND
			player.carrying_bulky = true
			return "You retrieve the fitted case from the information desk."
		if not player.carrying_bulky:
			return "The fitted case is already with the information desk staff."
		var witness := _witness(player)
		if witness:
			witness.confirm_witness(player.camera.global_position)
			mission._confirm_notice("Museum staff","noticed the case handoff",witness)
			return "Staff notice the case handoff. Keep carrying it or try again when unobserved."
		_held.reparent(self, false)
		# The desk is 0.91 m high with a document on the counter.
		_held.position = DESKS.ticket[0] + Vector3(0, 1.03, 0.10)
		_case_stashed = true
		player.carrying_bulky = false
		return "Case stashed at the information desk. Retrieve it before leaving."
	if not method.is_empty():
		return objective_text()
	if scenario == CUP:
		if id in ["register","demo","photo"]:
			route_flags.evidence = id
			if id=="demo":
				return "The lamp reveals a crescent repair. The old mount shows a triangular three-punch stamp."
			if id=="photo":
				return "Frame 12 • repaired crescent and three dots. Ignore the reversed program."
			return "The original has a crescent at its foot and three maker’s punches."
		if id.begins_with("cup"):
			if not route_flags.has("evidence"):
				return "Compare these with the G register, B1 lamp or numbered photographs first."
			var index := 0 if id=="cup_a" else 1
			if _inspection!=index or _inspection_time<=0:
				_examined[index] = true
				_inspection = index
				_inspection_time = 12
				trolley.hold(12)
				return ""
			if not _examined[1-index]:
				return "Check the second foot and mark before choosing."
			_inspection = -1
			if index != trolley.original:
				trolley.hold(2)
				return "The foot won’t seat. This is the teaching copy. Compare the other cup."
			if player.crouched:
				return "Stand to lift the fitted case."
			var witness := _witness(player)
			if witness:
				witness.confirm_witness(player.camera.global_position)
				mission._confirm_notice("Museum staff","interrupted at the tray",witness)
				trolley.depart()
				return "A witness stops you. Follow the trolley and try the next handoff."
			solved = true
			method = "Founders’ Cup • "+trolley.place()
			trolley.take_original()
			player.carrying_bulky = true
			_held = Node3D.new()
			player.camera.add_child(_held)
			_held.position = CASE_IN_HAND
			_mesh_box("Case",Vector3.ZERO,Vector3(0.53,0.18,0.34),Color("#453a2d"),_held,&"case_oak")
			_mesh_box("Brass clasp",Vector3(0,0.04,0.172),Vector3(0.075,0.06,0.01),Layout.GOLD,_held)
			return "Original secured. Leave by the garden gate or school pickup."
		return "Inspection program • registrar north of the court. B1 sessions via N or E stair."
	match id:
		"label":
			if route_flags.has("printed"):
				return _finish("Gallery caption",Vector3(15,1.56,16))
			route_flags.number = "LC 38"
			return "LC 38 • Venn Studio. The printer has a disputed proof on the east side."
		"print":
			if not route_flags.has("number"):
				return "The type reads Ada Vale. Confirm the number on the loan gallery caption or register."
			route_flags.printed = "Caption strip"
			return "LC 38 printed. Return to the loan gallery with the new strip."
		"photo","demo":
			route_flags.slide = "Frame 12"
			return "Frame 12 shows the missing signature. Match it at the upper east projection booth."
		"projection":
			if not route_flags.has("slide"):
				return "Missing sleeve number. Ask at B1 photography or conservation."
			route_flags.loaded = "Slide loaded"
			return "Signature in focus. Cue the lecturer at the theatre desk below."
		"lecture":
			if route_flags.has("loaded"):
				return _finish("Projected signature",Vector3(78,2.55,13.61))
			return "The lecturer’s print is cropped. Check the B1 contact sheet."
		"library":
			route_flags.proof = "Proof"
			return "The donor questioned this catalog entry. Match it to the signed loan release."
		"register":
			route_flags.release = "Release"
			route_flags.number = "LC 38"
			return "Ada Vale signed LC 38. Compare the upstairs library proof or visit the printer."
		"curator":
			if not route_flags.has("proof") or not route_flags.has("release"):
				return "Bring the upstairs library proof and the signed release from the G registrar."
			route_flags.approved = "Approval"
			return "The curator approves the correction. Request the announcement at the rotunda PA."
		"mic":
			if route_flags.has("approved"):
				return _finish("Public announcement",Vector3(26,1.56,36))
			return "The curator upstairs needs proof before announcing a correction."
	return "Three opportunities • loan caption, B1 contact sheet, upstairs library."


func _finish(via: String, at: Vector3) -> String:
	method = via
	_credit_at = at
	sign_text("ADA VALE    /    1938",at,0,0.012 if via=="Projected signature" else 0.004,true,&"cream")
	return via+" • waiting for a visitor."


func _audience(mission) -> void:
	for reader in readers:
		var eye: Vector3 = reader.eye_position()
		var offset := _credit_at-eye
		if offset.length()>9.5 or -reader.global_basis.z.dot(offset.normalized())<0.45:
			continue
		var ray := PhysicsRayQueryParameters3D.create(eye,_credit_at,GEOMETRY)
		if not get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			continue
		solved = true
		mission.primary_secured = true
		reader.face.react(Guard.Face.Mood.FRIENDLY, 3.0, _credit_at)
		_reader_name = reader.patrol_name
		mission._log(method+" • "+_reader_name+" read the credit")
		mission._say(_reader_name+" repeats the name. “Ada Vale! I knew that hand.”",4.5)
		return


func tick(delta: float, mission) -> void:
	var player: Player = mission.player
	_inspection_time -= delta
	_lights_in -= delta
	if _lights_in<=0:
		_near_lights(player.position)
		_lights_in = 0.24
		_current_room = room_at(player.position)
		if restricted(player.position):
			_current_room += " • Staff only"
	if trolley != null and not solved:
		trolley.advance(delta)
	if scenario==OPENING and not solved and not method.is_empty():
		_audience(mission)
	var id := at_station(player)
	var inspecting := _inspection>=0 and _inspection_time>0 and id.begins_with("cup")
	player.camera.fov = move_toward(player.camera.fov,38.0 if inspecting else 76.0,delta*140.0)
	var door_item := door_target(player) if id.is_empty() else null
	if mission._interact_requested:
		mission._interact_requested = false
		if not id.is_empty():
			var message := use(id,player,mission)
			if solved and not mission.primary_secured:
				mission.primary_secured = true
				mission._log(method)
			mission._say(message, 3.8 if not message.is_empty() else 0)
		elif door_item != null:
			mission._say(operate(door_item),0.65)
	if id.ends_with("_exit") and solved and mission.exit_blocked():
		mission.prompt = mission.EXIT_BLOCKED
	elif mission.elapsed<mission._message_until:
		mission.prompt = mission._message
	elif door_item != null:
		mission.prompt = door_prompt(door_item)
	else:
		mission.prompt = prompt_for(id,player)


func readout() -> String:
	var result := _current_room
	if trolley!=null and not solved:
		result += "\nTray • "+trolley.place()
	return result
