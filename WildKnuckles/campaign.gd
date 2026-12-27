extends "res://ring.gd"

# The last victory is the checkpoint. Replaying an earlier chapter never
# removes signatures, and quitting a fight restarts just that bout.
const TITLES=["The eviction notice","A name in salt","The empty locker","Two kids from Midnight"]
const LEVELS=["ROOKIE","CONTENDER","ELITE","NIGHTMARE"]
const STORY=[
	"Midnight Gym closes on Friday. The title pays a year’s rent, but you need three fighters to sign your entry. Coach Mako hands you the pen.",
	"Rip’s signature is still wet. He sends you down to the aquarium, where Reef runs the night shift and takes challengers on his break.",
	"Reef signed. One name left. On the roof, Kong is wrapping his hands with tape from your old gym. He still has El Toro’s locker key.",
	"Three names on the form. His key in your pocket. Toro quit when Coach picked you. He’s still wearing the gloves you patched for him."
]
const VOICES=[
	"“Beat me and I’ll sign.”",
	"“First wave’s easy. Watch the second.”",
	"“You want his story? Earn the key.”",
	"“You kept my locker. I kept the belt.”"
]
const CORNER=[
	"Block the straight. Answer with a jab and a cross.",
	"Wait for the second punch before you counter.",
	"Ignore the fake. Jab when the glove flashes gold.",
	"Slip each blow. His last stand runs four punches."
]
const SIGNATURES=[
	"Rip signs. “Find Reef under the east pier.”",
	"Reef signs. “Kong trains up on the roof.”",
	"Kong signs. “Give Toro his key back.”",
	"Toro takes the key. “Same time tomorrow?”"
]
const ACCENTS=[Color("ffcb4d"),Color("3bf3e4"),Color("d6a0ff"),Color("ff6046")]
var save_path="user://midnight.cfg"
var cleared=0
var card=true
var ending=false
var page_time=0.0
var saved=true
var locked_note=0.0

func _ready():
	super._ready()
	var file=ConfigFile.new()
	if file.load(save_path)==OK:
		cleared=clampi(int(file.get_value("circuit","wins",0)),0,4)
	stage=mini(cleared,3)
	layout()
	show_card(cleared==4)

func show_card(finale=false):
	pause_bout(true)
	card=true
	ending=finale
	page_time=0
	locked_note=0
	result=""
	down=-1
	lean=0
	position=Vector2.ZERO
	rig.render_target_update_mode=SubViewport.UPDATE_DISABLED
	queue_redraw()

func start_chapter():
	result=""
	card=false
	ending=false
	rig.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	reset_bout()
	effects[3].play()
	queue_redraw()

func end_bout(won,why):
	super.end_bout(won,why)
	if won and (stage+1>cleared or not saved):
		cleared=maxi(cleared,stage+1)
		var file=ConfigFile.new()
		file.set_value("circuit","wins",cleared)
		saved=file.save(save_path)==OK

func _process(delta):
	if card:
		layout()
		page_time+=delta
		locked_note=maxf(0,locked_note-delta)
		queue_redraw()
	else:
		super._process(delta)

func slot(i):
	var span=minf(1190,width-74)/4
	return Rect2(width/2+(i-2)*span+4,602,span-8,85)

func action_box():
	return Rect2(width*.46,485,minf(470,width*.49),82)

func map_box():
	return Rect2(width/2-103,141,206,63)

func _input(event):
	if not (event is InputEventScreenTouch or event is InputEventScreenDrag):
		return
	layout()
	var p=event.position/scale.x
	var press=event is InputEventScreenTouch and event.pressed and not event.canceled
	if card:
		if not press:
			return
		if action_box().has_point(p):
			if ending:
				ending=false
				page_time=0
			else:
				start_chapter()
			return
		for i in 4:
			if slot(i).has_point(p):
				if i>cleared:
					locked_note=1.6
				else:
					stage=i
					page_time=0
					ending=false
					locked_note=0
					effects[2].play()
		return
	if result!="":
		if press and absf(p.x-width/2)<190 and absf(p.y-535)<50:
			if result=="CHAMPION":
				show_card(true)
			elif result=="VICTORY":
				stage+=1
				show_card()
			else:
				start_chapter()
		elif press and map_box().has_point(p):
			show_card()
		return
	if not active and press and map_box().has_point(p) and ids==[-1,-1] and not began:
		show_card()
		return
	super._input(event)

func left(txt,x,y,sz,col=Color.WHITE):
	draw_string(FONT,Vector2(x,y),txt,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func prose(txt,x,y,w,sz,col):
	var face=ThemeDB.fallback_font
	draw_multiline_string(face,Vector2(x,y),txt,HORIZONTAL_ALIGNMENT_LEFT,w,sz,4,col,TextServer.AUTOWRAP_WORD_SMART)

func chapter():
	var c=ACCENTS[stage] if not ending else SUN
	var x=width*.46
	var space=width-x-33
	var f=minf(1.0,width/1210)
	elapsed=page_time
	arena()
	draw_rect(Rect2(0,0,width,720),Color("0a071846"))
	# Portrait on the bright side, copy on the dark diagonal.
	var px=width*.217+15*(1-smooth_pose(page_time/.38))
	var breath=sin(page_time*2.3)
	var zoom=lerpf(.83,1.0,f)
	var center=Vector2(px,544+breath*4)
	sprite("torso"+str(stage),center,910*zoom)
	sprite("head"+str(stage),center-Vector2(0,355*zoom-47+breath*3),[323,314,330,405][stage]*zoom)
	poly([Vector2(x-18,-10),Vector2(width+1,-10),Vector2(width+1,720),Vector2(x-104,720)],Color("0c091cf6"))
	draw_line(Vector2(x-18,0),Vector2(x-104,720),c,6,true)
	draw_rect(Rect2(0,582,width,138),Color("100c22"))
	draw_rect(Rect2(0,582,width,4),c)
	label("WILD KNUCKLES",px,65,48,SUN,10)
	label(VENUES[stage] if not ending else "MIDNIGHT GYM",px,555,37,MILK,9)
	var meta="CH. 0%d   /   %s"%[stage+1,LEVELS[stage]]
	left("CHAMPION    /    4 OF 4" if ending else meta,x,64,31,c)
	var heading="HOME AGAIN" if ending else NAMES[stage]
	left(heading,x,164,roundi(minf(100,space*1.83/heading.length())),MILK)
	left("A year of open doors" if ending else TITLES[stage],x,216,39,c)
	var story="You write MIDNIGHT GYM on the rent cheque. At dawn, Toro turns his key. He’s brought the kids from the east pier for their first lesson." if ending else STORY[stage]
	prose(story,x,263,space,roundi(25*f),Color("f3ebff"))
	left("“All right, champ. You teach the jab.”" if ending else VOICES[stage],x,384,roundi(32*f),c)
	var tip=CORNER[stage] if not ending else "All four fights are yours to replay."
	if locked_note>0:
		tip="Beat "+NAMES[cleared]+" to advance."
	prose(tip,x,430,space,roundi(23*f),Color("d9d1ef"))
	var btn=action_box()
	draw_rect(btn,c)
	label("SELECT A REMATCH" if ending else ("REMATCH" if stage<cleared else "ENTER RING"),btn.get_center().x,btn.position.y+56,42,INK,0)
	for i in 4:
		var box=slot(i)
		var current=i==stage and not ending
		var tint=ACCENTS[i] if i<=cleared else Color("8a809e")
		draw_rect(box,Color("302744") if current else Color("211a35"))
		if current:
			draw_rect(box,tint,false,3)
		var title="SIGNED" if i<cleared else ("NEXT" if i==cleared else "LOCKED")
		if i==3 and cleared==4:
			title="CHAMPION"
		left("0%d  /  %s"%[i+1,title],box.position.x+15,633,22,tint)
		left(NAMES[i] if i<=cleared else "???",box.position.x+15,670,31,MILK if i<=cleared else tint)
	if not saved:
		label("SAVE FAILED  /  PROGRESS IN MEMORY ONLY",width/2,713,21,PINK)

func _draw():
	if card:
		chapter()
		return
	super._draw()
	if result!="" or (not began and ids==[-1,-1]):
		draw_rect(map_box(),INK)
		label("CIRCUIT",width/2,184,31,MILK,0)
	if result!="":
		var win=result in ["VICTORY","CHAMPION"]
		var msg=SIGNATURES[stage] if win else CORNER[stage]
		label(msg,width/2,642,32,SUN,6)
		if result=="CHAMPION":
			draw_rect(Rect2(width/2-173,489,346,90),INK)
			label("GO HOME",width/2,551,48,MINT)
