extends RefCounted

const Guard := preload("res://scripts/guard.gd")
const StaffPin := preload("res://scripts/museum/staff_pin.gd")
const M := Guard.Model.MARGARET
const H := Guard.Model.HAROLD
const V := Guard.Model.CONNIE


# Local to Linden. Separate the repeated silhouettes without changing street
# identities, the shared GLBs, or the colour of faces and glasses.
const HAIR := {
	"Loan attendant": Color("#49352e"),
	"Education officer": Color("#865138"),
	"Stores officer": Color("#392e2b"),
	"Reporter": Color("#4c342e"),
	"Curator": Color("#a29a8d"),
	"Sketch artist": Color("#c59254"),
	"Chaperone": Color("#70412d"),
}
const HAIR_SURFACES := [
	"Connie_A44220", "Harold_6F5B4B", "Margaret_B9B3B0", "Margaret_C4BFB8", "Margaret_C0BBB7",
]


static func _style(person: Guard) -> void:
	if not HAIR.has(person.patrol_name):
		return
	var body := person.get_node("NPCModel/Body") as MeshInstance3D
	for surface in body.mesh.get_surface_count():
		var source := body.mesh.surface_get_material(surface) as StandardMaterial3D
		if source.resource_name in HAIR_SURFACES:
			var hair := source.duplicate() as StandardMaterial3D
			hair.albedo_color = HAIR[person.patrol_name]
			body.set_surface_override_material(surface, hair)


static func build(mission, m) -> void:
	# Each attendant breaks eye contact while checking a second exhibit.
	for beat in [
		["Loan attendant",V,"#356462",Vector3(15,0,22),Vector3(15,0,29),Vector3(19,0,22.5),Vector3(12,0,30)],
		["Registrar",M,"#77433c",Vector3(31,0,10.6),Vector3(24,0,10.6),Vector3(34.5,0,11),Vector3(19,0,9)],
		["Court docent",H,"#655042",Vector3(38,0,23),Vector3(38,0,16),Vector3(34,0,23),Vector3(41,0,13)],
		["Education officer",M,"#475564",Vector3(66,0,17),Vector3(66,0,30),Vector3(61,0,23),Vector3(66,0,32)],
		["Stores officer",H,"#45605c",Vector3(14,-4.2,11),Vector3(43,-4.2,11),Vector3(12,-4,9),Vector3(46,-4,11)],
		["AV technician",H,"#595040",Vector3(62,5.4,16),Vector3(62,5.4,31),Vector3(67,5.4,16),Vector3(62,5.4,36)]
	]:
		var staff = mission._add_guard(beat[0],PackedVector3Array([beat[3],beat[4]]),Color(beat[2]),beat[1])
		staff.security = beat[0] in ["Loan attendant", "Stores officer"]
		_style(staff)
		var pin := StaffPin.new()
		pin.name = "StaffPin"
		staff.get_node("NPCModel/Body").add_child(pin)
		staff.linger_at(0,beat[5],5.5)
		staff.linger_at(1,beat[6],6.5)
		m.watches.append(staff)

	# The three readers pass within earshot of the PA, lectern and loan label.
	for beat in [
		["Alice",V,"#b47745",Vector3(21,0,19),Vector3(13,0,19),Vector3(15,1,16)],
		["Gordon",H,"#514c44",Vector3(28,0,40),Vector3(21,0,40),Vector3(26,1,36)],
		["Eunice",M,"#863f39",Vector3(76,0,19),Vector3(81,0,19),Vector3(78,3,13.7)],
		["Gallery member",H,"#967152",Vector3(3,0,16),Vector3(3,0,29),Vector3(0,1,28)],
		["Sketch artist",V,"#32665c",Vector3(27,0,17),Vector3(27,0,26),Vector3(31,1,26)],
		["Lecturer",H,"#683d2d",Vector3(72,0,15),Vector3(76,0,15),Vector3(75,1,20)],
		["Printer",V,"#77513b",Vector3(71,0,3.6),Vector3(77,0,3.6),Vector3(74,1,5)],
		["Class leader",M,"#477361",Vector3(63,0,40),Vector3(75,0,40),Vector3(72,1,38)],
		["Chaperone",V,"#a85c35",Vector3(70,0,52),Vector3(38,0,52),Vector3(38,1,44)],
		["Trustee",M,"#544775",Vector3(20,0,71),Vector3(20,0,49),Vector3(23,1,44)],
		["Reporter",M,"#87394a",Vector3(26,0,55),Vector3(26,0,75),Vector3(31,1,78)],
		["Garden visitor",H,"#364b58",Vector3(55,0,39),Vector3(55,0,18),Vector3(53,1,17)],
		["Researcher",M,"#92574e",Vector3(13,5.4,23),Vector3(21,5.4,23),Vector3(18,6,19)],
		["Curator",H,"#664735",Vector3(28,5.4,3),Vector3(33,5.4,3),Vector3(30,6,5)],
		["Conservator",V,"#69887b",Vector3(27,-4.2,3),Vector3(32,-4.2,3),Vector3(30,-3,5)],
		["Photographer",H,"#695449",Vector3(28,-4.2,17),Vector3(34,-4.2,17),Vector3(31,-3,19)]
	]:
		var guest = mission._add_visitor(beat[0],PackedVector3Array([beat[3],beat[4]]),Color(beat[2]),"",beat[1])
		_style(guest)
		guest.linger_at(1,beat[5],4.2)
		guest.linger_at(0,beat[5],2.1)
		if beat[0] in ["Alice","Gordon","Eunice"]:
			m.readers.append(guest)
