extends RefCounted

const Finishes := preload("res://scripts/museum/finishes.gd")
const Plan := preload("res://scripts/museum/plan.gd")
const STONE := Color("#d8c6a3")
const JADE := Color("#285663")
const WOOD := Color("#69442f")
const GOLD := Color("#bc914b")
const STAIRS := ["w", "n", "e", "t", "grand"]


# Split shared edges at changes in adjoining room. One physical wall per span,
# with the same aperture from either side of a connection.
static func build(m) -> void:
	for floor_id: String in Plan.LEVELS:
		var y: float = Plan.LEVELS[floor_id]
		var rooms: Dictionary = {}
		var cells: Dictionary = {}
		for room: Array in Plan.ROOMS[floor_id]:
			rooms[room[0]] = room
			if room[6] == "g":
				continue
			var x: int = room[1]
			var z: int = room[2]
			var w: int = room[3]
			var d: int = room[4]
			for i in range(x, x + w):
				for j in range(z, z + d):
					cells[Vector2i(i,j)] = room[0]
			var center := Vector3(x + w * 0.5, y - 0.1, z + d * 0.5)
			if room[0] in STAIRS:
				_stairwell(m, room[0], x, z, w, d, y)
			elif room[6] != "v":
				var east := x >= 44 or y < 0
				var top := _floor_finish(m, room[0], y)
				_slab(m, room[5] + " floor", center, Vector3(w, 0.2, d), top)
				if room[0] not in ["court","theatre"]:
					var height := 3.88 if y < 0 else (5.05 if y == 0 else 4.3)
					m.fixture(center + Vector3.UP * height, east, minf(10.0, maxf(w,d)*0.63 + 3.0))
			if y > 0 and room[0] != "void":
				_slab(m, "Roof", Vector3(center.x,10.2,center.z), Vector3(w,0.4,d), m.finish_material(&"concrete", STONE))
		for along_x in [false,true]:
			var outer := 44 if along_x else 88
			var inner := 88 if along_x else 44
			for edge in range(outer + 1):
				var previous := ["",""]
				var start := 0
				for k in range(inner + 1):
					var cell := Vector2i(k,edge) if along_x else Vector2i(edge,k)
					var before := cell - (Vector2i.DOWN if along_x else Vector2i.RIGHT)
					var pair := [cells.get(before,""), cells.get(cell,"")] if k < inner else ["",""]
					if pair != previous:
						if previous[0] != previous[1]:
							_partition(m,floor_id,rooms,previous,along_x,edge,start,k)
						previous = pair
						start = k
	_skylight(m)


static func _floor_finish(m, id: String, y: float) -> Material:
	if id in ["court","period","loan","lib","upper","over","mezz"]:
		return m.finish_material(&"parquet", Color.WHITE)
	if id in ["wc","ewc","break","dark"]:
		return m.finish_material(&"tile", Color("#c0c8bb"))
	if id in ["theatre","proj"]:
		return m.finish_material(&"theater_carpet", Color("#683841"))
	if id in ["lab","photo","prep","study","reg","cur","studio","print","av"]:
		return m.finish_material(&"backstage_linoleum", Color("#929f8c"))
	if y < 0 or id in ["f","files"]:
		return m.finish_material(&"concrete", Color("#949188"))
	return m.finish_material(&"chip_floor", Color.WHITE)


static func _slab(m, label: String, center: Vector3, size: Vector3, top: Material) -> void:
	var body: StaticBody3D = m.box(label, center, size, STONE, true, &"concrete")
	Finishes.faces(body, Vector3.UP, top, m.finish_material(&"matte_plaster", Color("#e5deca")))


static func _partition(m, level: String, rooms: Dictionary, pair: Array, horizontal: bool, line: float, lo: float, hi: float) -> void:
	var y: float = Plan.LEVELS[level]
	var h := 4.2 if y < 0 else (5.4 if y == 0 else 4.6)
	var a: String = pair[0]
	var b: String = pair[1]
	var outer := "" in pair
	var width := hi-lo
	var mid := (lo+hi)*0.5
	var axis := Vector3.RIGHT if horizontal else Vector3.BACK
	var normal := Vector3.BACK if horizontal else Vector3.RIGHT
	var base := normal*line + Vector3.UP*y
	var east := (mid if horizontal else line) >= 44.1
	var west_gallery := not east and y >= 0
	var inside: StringName = &"peacock" if west_gallery else &"matte_plaster"
	var wall_color := JADE if west_gallery else Color("#c4c5b5")
	var openings := []
	var entry := ""
	var hole := 0.0
	var high := 2.7
	if "void" in pair and ("over" in pair or "b" in pair):
		m.box("Gallery parapet",base+axis*mid+Vector3.UP*0.38,axis*width+Vector3.UP*0.76+normal*0.24,STONE)
		m.box("Overlook brass",base+axis*mid+Vector3.UP*1.09,axis*width+Vector3.UP*0.085+normal*0.28,GOLD)
		for i in range(ceili(width/0.4)):
			m.box("Spindle",base+axis*(lo+0.12+i*0.4)+Vector3.UP*0.9,Vector3(0.09,0.32,0.09),STONE,false)
		return
	if not outer:
		var links: PackedStringArray = Plan.CONNECTIONS[level].split(" ")
		if a+"-"+b in links or b+"-"+a in links:
			if a in ["a","b","c"] and b in ["b","c","d"] and not horizontal:
				if a+"-"+b in ["a-b","b-c","c-d"]:
					return
			hole = minf(2.1,width-0.65)
			if "court" in pair or "foyer" in pair:
				hole = minf(3.5,width-0.7)
				high = 3.55
			# The north workrooms straddle two passage segments. Centre their doors on the benches.
			if "b" in pair and ("reg" in pair or "lab" in pair or "cur" in pair):
				mid = 30
			if "theatre" in pair and "d" in pair:
				mid = 86.5
			if "grand" in pair and not horizontal:
				mid = 33.32
				hole = 1.92
			entry = a if rooms[a][6] != "h" else b
			if "grand" in pair:
				entry = "grand"
			elif "rot" in pair and entry=="rot":
				entry=b
	else:
		var id := b if a.is_empty() else a
		if level=="G" and horizontal and line == 44 and id in ["rot","school"]:
			hole = 4.4
			high = 3.6
			entry = id
		if level=="G" and not horizontal and ((id=="court" and line==44) or (id=="foyer" and line==60)):
			hole = 3.3
			high = 3.6
			entry = id
		if y>=0 and width>=8 and id not in ["w","n","t","e","wc","ewc","coat","l","grand","f","theatre","high","av","proj","aisle"]:
			var count := floori(width/3.4)
			for i in range(count):
				var p := lo+(i+0.5)*width/count
				if hole>0 and absf(p-mid)<hole*0.5+1.45:
					continue
				var wh := h - 1.65
				openings.append(Rect2(p-1.14,y+0.86,2.28,wh))
				m.window("Glazed bay",base+axis*p+Vector3.UP*(0.86+wh/2),axis*2.28+normal*0.16+Vector3.UP*wh)
				m.box("Window ledge",base+axis*p+Vector3.UP*0.85,axis*2.55+normal*0.45+Vector3.UP*0.12,STONE,false)
	if "high" in pair and "proj" in pair:
		openings.append(Rect2(mid-2,y+0.95,4,1.5))
		m.window("Projection glass",base+axis*mid+Vector3.UP*1.7,axis*4+normal*0.18+Vector3.UP*1.5)
	if hole>0.0:
		openings.append(Rect2(mid-hole/2,y,hole,high))
		var portal := base+axis*mid
		var trim := WOOD if not east else Color("#586061")
		for side in [-1,1]:
			m.box("Door casing",portal+axis*(hole/2+0.075)*side+Vector3.UP*high/2,axis*0.15+normal*0.35+Vector3.UP*high,trim,false)
		m.box("Lintel",portal+Vector3.UP*(high+0.09),axis*(hole+0.4)+normal*0.37+Vector3.UP*0.18,trim,false)
		var title: String = rooms[entry][5].split(" · ")[0]
		for side in [-1,1]:
			var destination: String = a if side==1 else b
			var text := "Garden" if not horizontal else "Exit   /   Fountain"
			if destination!="":
				text = rooms[destination][5].replace(" · "," ").split("  /  ")[0]
				if destination in ["w","e","t","n"]:
					text += "   /   B1   G   2"
				elif destination=="grand":
					text = "Grand stair   /   G   2"
				elif destination=="court":
					text = "Sculpture court"
				elif destination=="loan":
					text = "Loan gallery"
				elif destination=="theatre":
					text = "Lecture theatre"
				elif outer and destination=="rot":
					text="L I N D E N    •    C I T Y    M U S E U M"
				elif outer and destination=="school":
					text="EDUCATION   •   LECTURES"
			m.sign_text(text,portal+Vector3.UP*(high+0.47)+normal*side*0.15,atan2(normal.x*side,normal.z*side),0.008 if outer else 0.0055,true,&"cream")
		if entry in ["reg","cur","proj","lab","photo","print","files","power","water","fan","dark","hold","racks","prep","studio","study","dock","av","wc","ewc","break"] and hole<=2.1:
			m.door(level+" "+title+" "+a+"-"+b,portal+Vector3.UP*high/2,axis*(hole-0.03)+normal*0.095+Vector3.UP*high,entry in ["lab","photo","reg","print","cur"],entry in ["reg","cur","print","proj"])
	var parts = m.wall("Outer masonry" if outer else "Partition",base+axis*((lo+hi)*0.5)+Vector3.UP*h/2,axis*width+normal*0.23+Vector3.UP*h,STONE if outer else wall_color,openings,0,&"concrete" if outer else inside)
	for part in parts:
		if outer:
			var outward := normal if b.is_empty() else -normal
			var outside: StringName = &"ashlar" if west_gallery else &"cast_panel"
			Finishes.faces(part, outward, m.finish_material(outside, Color.WHITE), m.finish_material(inside, wall_color))
		var size: Vector3 = part.get_child(0).shape.size
		if absf(part.position.y-size.y*0.5-y)>0.01:
			continue
		var span := size.dot(axis)
		m.box("Skirting",Vector3(part.position.x,y+0.11,part.position.z),axis*span+Vector3.UP*0.22+normal*0.27,WOOD if not outer else STONE.darkened(0.3),false)
		if not east and y>=0 and not outer and size.y>1.5:
			m.box("Dado",Vector3(part.position.x,y+0.85,part.position.z),axis*span+Vector3.UP*0.065+normal*0.28,GOLD,false)


static func _stairwell(m, id: String, x: float, z: float, w: float, d: float, y: float) -> void:
	var grand := id=="grand"
	var front := z if grand else z+d
	var direction := 1.0 if grand else -1.0
	var lip := 2.65 if grand else 2.0
	var near_z := front+direction*lip
	var far_z := front+direction*(d-1.85)
	var center := x+w/2
	var lane := w/2-0.12
	_slab(m, "Stair landing",Vector3(center,y-0.1,front+direction*lip/2),Vector3(w,0.2,lip),m.finish_material(&"chip_floor", Color.WHITE))
	m.fixture(Vector3(center,y+3.18,front+direction*lip*0.5),false,6.4)
	if y>0:
		m.box("Top guard",Vector3(center-lane/2,y+0.56,near_z),Vector3(lane,1.12,0.16),WOOD)
		return
	var rise := 4.2 if y<0 else 5.4
	var base := Vector3(center-lane/2,y,near_z)
	var turn := Vector3(base.x,y+rise/2,far_z)
	var offset := Vector3.RIGHT*lane
	m.stair("First flight",base,turn,lane,STONE,&"terrazzo")
	m.stair("Second flight",turn+offset,base+offset+Vector3.UP*rise,lane,STONE,&"terrazzo")
	_slab(m, "Half landing",Vector3(center,turn.y-0.10,far_z+direction*0.925),Vector3(w,0.2,1.85),m.finish_material(&"chip_floor", Color.WHITE))
	m.box("Central string wall",Vector3(center,y+rise*0.5,(near_z+far_z)/2),Vector3(0.15,rise+2,absf(far_z-near_z)),WOOD)
	if grand or y<0:
		m.box("Closed stair base",Vector3(center+lane/2,y+rise/4,near_z),Vector3(lane, rise/2,0.16),WOOD)
	for side in [-1.0,1.0]:
		m.box("Brass stair rail",Vector3(center+side*(lane-0.12),y+1+rise*(0.5+side*0.25),(near_z+far_z)/2),Vector3(0.085,0.085,turn.distance_to(base)),GOLD,false)
		# Decorative parts are attached directly to the venue.
		m.get_child(-1).rotation.x = side*direction*atan2(rise*0.5,absf(far_z-near_z))


static func _skylight(m) -> void:
	m.box("Court roof lantern",Vector3(37,10.12,22.5),Vector3(14,0.08,19),Color(0.85,0.93,1.0,0.15)).collision_layer = 8
	for x in range(30,45,2):
		m.box("Lantern glazing bar",Vector3(x,10,22.5),Vector3(0.13,0.18,19.1),WOOD,false)
	for z in range(13,33,2):
		m.box("Lantern truss",Vector3(37,9.98,z),Vector3(14,0.22,0.13),WOOD,false)
