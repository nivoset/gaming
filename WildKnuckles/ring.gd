extends Node2D

const FONT = preload("res://Bangers.ttf")
const NAMES = ["RIP STRIPE","REEF REAPER","KID KONG","EL TORO"]
const INK = Color("170f32")
const SUN = Color("ffdc3c")
const MINT = Color("35f5dc")
const PINK = Color("ff4165")
const MILK = Color("fff6dc")
const MOVES = ["JAB","CROSS","UPPERCUT","HOOK"]
const POWER = [7,12,16,10]
const LENGTH = [0.27,0.42,0.51,0.36]
var parts = {}
var width = 1280.0
var ids = [-1,-1]
var pos = [Vector2.ZERO,Vector2.ZERO]
var home = pos.duplicate()
var ready_at = pos.duplicate()
var path = [[],[]]
var spent = [false,false]
var motion_sample = [Vector2.ZERO,Vector2.ZERO]
const END_STROKE = 0.085
var still = [0.0,0.0]
var hold = 0.0
var active = false
var guard = false
var stage = 0
var hp = 100
var rival = 100
var result = ""
var elapsed = 0.0
var wind = 1.8
var swing = 0
var hand = 0
var punch = 0
var timer = 0.0
var hit = false
var recoil = 0.0
var flash = 0.0
var caption = ""
var pop = 0.0
var slip = 0.0
var neutral = 0.0
var combo = 0

var practice=false
var fight=null
var gym=null
var bag_hits=0
var bag_force=0
var bag_x=0.0
var bag_speed=0.0
var pending=[]
var neutral_count=0
var sealed=false
var last_damage=0
var began = false
var effects = []

# Signed moves identify the attacking glove on screen. Rushes chain without
# a punish window. A feint changes sides before the actual attack.
enum { STRAIGHT=1, HOOK, SMASH, FEINT, RUSH, SWEEP }
const PATTERNS = [
	[-1,1,-2,3,1,-3],
	[5,-1,-5,2,-4,3,-2],
	[-3,4,-2,3,-5,1,-3,-4,5,-2],
	[-4,5,-6,3,4,-2,5,-5,1,-3]]
# Signed hands and attack families stay fixed within each stance. The player
# can learn the sequence. Every flurry or sweep ends in a punishable move.
const FINALS = [
	PATTERNS[3],
	[-5,6,-2,4,-5,5,-3,6,-1,3],
	[4,5,-6,5,-2,-4,-5,6,-5,3,6,-2]
]
const STANCES = ["THE CHALLENGE","SECOND WIND","LAST STAND"]
const HINTS = ["Block straights. Slip wide hooks.","Wait for the second punch.","Jab on gold to stop the smash.","Slips first. Counter after the last hit."]
const TELL = [0.0,0.84,1.02,1.26,0.52,0.72,0.86]
const DAMAGE = [0,13,18,25,0,10,15]
const FEET = [3.7,5.6,2.65,4.55]
const ROUND_TIME = 60.0
var clock = ROUND_TIME
var round_no = 1
var rest = 0.0
var downs = [0,0]
var round_downs = [0,0]
var points = [0,0]
var down = -1
var count_time = 0.0
var rises = 0
var last_rise = -1
var finish = ""
var stars = 0
var stamina = 100.0
var tired = false
var stun = 0.0
var opening = 0.0
var window = 0.0
var slip_time = 0.0
var previous_slip = 0
var previous_hand = -1
var charged = false
var rush = false
var shake = 0.0
var blocked = 0.0
var hit_side = 1
var guard_pose = 0.0
var lean = 0.0
var landing = 0.0
var cue_played = false
var delay = 0.0
var pose_time = 0.0
var joints = {}
var target_body = false
var quick_return = false
var fallen_hand = -1
var floor_lean = 0.0

func stance():
	return mini(2,downs[1]) if stage==3 else 0

func warning_time():
	return [.69,.63,.56,.54][stage]-.03*stance()

func move_id():
	var sequence = FINALS[stance()] if stage==3 else PATTERNS[stage]
	return sequence[swing%sequence.size()]

func kind():
	return absi(move_id())

func side():
	return signi(move_id())

func tell_time():
	var speed = [1.06,.95,.85,.79][stage]-.045*stance()-.03*(round_no-1)
	var floor_time=0.38 if kind()==FEINT else warning_time()+.035
	return maxf(floor_time,TELL[kind()]*speed)

func jab_signal():
	return golden() and wind>0.27 and timer==0 and not tired and not guard and stun==0

func golden():
	return neutral_count<2 and kind()==SMASH and wind>0.12 and wind<0.56

func game_reset():
	fallen_hand = -1
	clock = ROUND_TIME
	pose_time = 0
	hit_pause = 0
	joints.clear()
	slip_time = 0
	previous_slip = 0
	blocked = 0
	delay = 0
	round_no = 1
	rest = 0
	downs = [0,0]
	round_downs = [0,0]
	points = [0,0]
	down = -1
	count_time = 0
	finish = ""
	stars = 0
	stamina = 100
	tired = false
	stun = 0
	shake = 0
	landing = 0
	guard_pose = 0
	lean = 0
	previous_hand = -1
	start_move(.91 if stage==0 else .96)

func start_move(wait):
	neutral_count=0
	sealed=false
	wind = tell_time()+wait
	rush = false
	quick_return = false
	opening = 0
	window = 0
	cue_played = false
	combo = 0

func next_move():
	swing += 1
	start_move(.04 if rush else [.91,.56,.38,.22][stage])

func end_bout(won,why):
	finish = why
	result = ("CHAMPION" if stage==3 else "VICTORY") if won else "KNOCKOUT"
	down = -1
	pause_bout(true)
	effects[3].play()

func clear_exchange():
	pending=[]
	hit_pause = 0
	timer = 0
	charged = false
	guard = false
	guard_pose = 0
	stun = 0
	flash = 0
	recoil = 0
	opening = 0
	window = 0
	shake = 0
	pop = 0
	lean = 0
	path = [[],[]]
	for i in 2:
		spent[i] = offset(i).length()>36

func knockdown(who):
	fallen_hand = hand if who==1 else -1
	floor_lean = lean
	clear_exchange()
	down = who
	downs[who] += 1
	round_downs[who] += 1
	points[1-who] += 40
	count_time = 0
	rises = 0
	last_rise = -1
	stars = 0
	effects[3].play()

func rise_needed():
	return mini(8,2+2*downs[0])

func stays_down():
	return round_downs[down]>=3 or (down==1 and downs[1]>=(2 if stage<2 else 3))

func count_step(dt):
	var down_before=down
	count_time += dt
	if count_time<1.0:
		return
	if round_downs[down]>=3:
		end_bout(down==1,"THREE KNOCKDOWNS  /  TKO")
		return
	if count_time>=10:
		end_bout(down==1,"TEN COUNT  /  KO")
		return
	if down==0:
		if rises<rise_needed():
			return
		hp = maxi(32,75-12*downs[0])
	elif stays_down() or count_time<3.0+downs[1]:
		return
	else:
		rival = [30,52,61,74][stage]
	down = -1
	clear_exchange()
	stamina = 100
	tired = false
	landing = 0.6
	swing = 0 if stage==3 and down_before==1 else swing+1
	start_move(1.25)
	feedback("FIGHT!")

func bell():
	clear_exchange()
	effects[3].play()
	if round_no>=3:
		end_bout(points[0]>points[1],"DECISION" if points[0]!=points[1] else "DRAW")
		if finish=="DRAW":
			result = "DRAW"
		return
	rest = 3.0

func new_round():
	round_no += 1
	round_downs = [0,0]
	clock = ROUND_TIME
	hp = mini(100,hp+20)
	rival = mini(100+12*stage,rival+15)
	stamina = 100
	tired = false
	clear_exchange()
	swing += 1
	start_move(1.1)
	feedback("ROUND "+str(round_no))

func open_guard(seconds):
	sealed=false
	blocked=0
	opening = seconds
	window = seconds
	combo = 0
	previous_hand = -1

func resolve_punch():
	hit = true
	var interrupt = golden() and punch==0
	var body = target_body and not practice
	var neutral_hit = not practice and opening<=0 and not interrupt
	if neutral_hit and sealed:
		blocked = 0.38
		stamina = maxf(0,stamina-17)
		combo = 0
		feedback("BLOCKED  /  SLIP OR GUARD")
		effects[2].play()
		if stamina<=0:
			tired = true
		return
	if interrupt:
		wind = -0.32
		quick_return = true
		open_guard(1.48)
	var counter = opening>0 and combo==0 and window-opening<0.52
	if counter:
		stars = mini(3,stars+1)
	var power = POWER[punch] + (4 if counter else 0)
	if practice:
		bag_hits+=1
		bag_force+=power
		bag_speed+= (1 if hand==0 else -1)*(200+power*11)
	elif neutral_hit:
		neutral_count+=1
		power = 5 if body else [5,8,10,7][punch]
		blocked = .63
		combo = 0
	else:
		combo = combo+1 if previous_hand!=hand else 1
		power += mini(6,(combo-1)*2)
	if charged:
		power += 22
	previous_hand = hand
	hit_side = 1 if hand==0 else -1
	recoil = 0.30
	impact_at = target_at if target_at!=Vector2.ZERO else Vector2(width/2,270)
	hit_pause = 0.053 if charged else 0.022
	shake = 0.22 if charged else 0.10
	last_damage=power
	feedback("BOLT UPPERCUT!" if charged else ("BODY!" if body else ("COUNTER!" if counter else MOVES[punch]+"!")))
	if not practice:
		points[0] += mini(rival,power)
		rival = maxi(0,rival-power)
	effects[1].play()
	if OS.has_feature("android"):
		Input.vibrate_handheld(48 if charged else 22)
	if rival==0:
		knockdown(1)

func incoming_damage():
	if kind()==FEINT:
		return 0
	return DAMAGE[kind()]+[-4,2,6,10][stage]+stance()*3

func resolve_attack():
	var attack = kind()
	rush = attack in [RUSH,SWEEP,FEINT]
	if attack==FEINT:
		feedback("FAKE!")
		return
	var dodge = slip*side() < -0.5 and slip_time<0.74 and timer==0
	var defended = guard and attack in [STRAIGHT,RUSH] and not tired
	if dodge:
		stamina = minf(100,stamina+28)
		tired = false
		if not rush:
			open_guard([1.70,1.32,1.04,.91][stage]-.06*stance()+(.26 if attack==SMASH else 0.0))
		feedback("KEEP MOVING!" if rush else "SLIP!")
		effects[0].play()
	elif defended:
		stamina = maxf(0,stamina-22)
		tired = stamina<=0
		if not rush:
			open_guard([1.12,.80,.67,.58][stage])
		feedback("BLOCK!")
		effects[2].play()
	else:
		var damage = incoming_damage()
		points[1] += mini(hp,damage)
		hp = maxi(0,hp-damage)
		flash = 0.32
		stun = 0.26
		timer = 0
		pending=[]
		shake = 0.21
		hit_side = -side()
		combo = 0
		stars = maxi(0,stars-1)
		feedback("HIT!")
		effects[1].play()
		if hp==0:
			knockdown(0)

func anchor_thumb(i):
	home[i] = pos[i]
	motion_sample[i] = pos[i]
	path[i].clear()
	spent[i] = false
	still[i] = 0.0

func settle_thumbs(dt):
	if guard:
		return
	for i in 2:
		still[i] += dt
		# Follow the end of the swipe, including travel after punch detection.
		# Use input time even during impact freeze. Ignore small sensor jitter.
		if still[i]<END_STROKE:
			continue
		var v = offset(i)
		if spent[i] or v.y>85 or (v.x < -50 and v.y > -50):
			anchor_thumb(i)

func advance_fight(dt,accel):
	settle_thumbs(dt)
	if hit_pause>0:
		hit_pause = maxf(0,hit_pause-dt)
		return
	pose_time += dt
	if down>=0:
		count_step(dt)
		return
	if rest>0:
		rest = maxf(0,rest-dt)
		if rest==0:
			new_round()
		return
	if delay>0:
		slip = lerpf(slip,tilt(accel),1-exp(-17*dt))
		delay = maxf(0,delay-dt)
		return
	if practice:
		bag_speed+=(-48*bag_x-5.8*bag_speed)*dt
		bag_x+=bag_speed*dt
	else:
		clock = maxf(0,clock-dt)
	if clock<=0:
		bell()
		return
	elapsed += dt
	slip = lerpf(slip,tilt(accel),1-exp(-17*dt))
	var direction = signf(slip) if abs(slip)>0.48 else 0
	slip_time = slip_time+dt if direction==previous_slip else 0.0
	previous_slip = direction
	lean = lerpf(lean,slip,1-exp(-16*dt))
	guard_pose = lerpf(guard_pose,1 if guard and not tired else 0,1-exp(-19*dt))
	recoil = maxf(0,recoil-dt)
	flash = maxf(0,flash-dt)
	pop = maxf(0,pop-dt)
	blocked = maxf(0,blocked-dt)
	shake = maxf(0,shake-dt)
	landing = maxf(0,landing-dt)
	stun = maxf(0,stun-dt)
	if timer<=0 and not guard:
		stamina = minf(100,stamina+dt*(32 if tired else 20))
		if stamina>=40:
			tired = false
	for i in 2:
		if not guard and not spent[i] and path[i].size() and still[i]>0.09:
			var move = classify(path[i])
			if move!=3 or still[i]>0.19:
				throw_punch(i,move)
	if timer>0:
		timer = maxf(0,timer-dt)
		if not hit and timer<=LENGTH[punch]*0.55:
			resolve_punch()
			if down>=0:
				return
	if timer<=0 and pending:
		var queued=pending
		pending=[]
		if not guard and not tired and stun<=0:
			begin_punch(queued[0],queued[1])
	if practice:
		return
	var before = wind
	wind -= dt
	opening = maxf(0,opening-dt)
	if wind<=warning_time() and wind>0 and kind()!=FEINT and not cue_played:
		cue_played = true
		effects[2].play()
	if before>release_time() and wind<=release_time() and kind()!=FEINT:
		effects[0].pitch_scale = 0.72 if kind()==SMASH else 1.27
		effects[0].play()
	if before>0 and wind<=0:
		resolve_attack()
	elif wind<(-0.13 if rush else -0.40) and opening<=0:
		next_move()


var rig=preload("res://gloves.gd").new()
var marker=[]
func _ready():
	add_child(rig)
	rig.setup()
	var baked = CanvasItemMaterial.new()
	baked.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = baked
	for family in ["ring","head","torso","upper","lower"]:
		for i in range(4):
			var key = family+str(i)
			var suffix = ".png" if family in ["upper","lower"] else ".webp"
			parts[key] = load("res://art/"+key+suffix)
	for i in 4:
		var sound = AudioStreamPlayer.new()
		add_child(sound)
		var clip = AudioStreamWAV.new()
		clip.format = AudioStreamWAV.FORMAT_16_BITS
		clip.mix_rate = 22050
		var bytes = PackedByteArray()
		bytes.resize(11024)
		var rng = RandomNumberGenerator.new()
		rng.seed = 330+i
		var noise = 0.0
		for j in 5512:
			var t = j/22050.0
			noise = lerp(noise,rng.randf_range(-1,1),0.23)
			var thud = sin(t*(830-1800*t))*exp(-24*t)
			var v = [noise*sin(t*12)*exp(-10*t),0.55*thud+noise*exp(-32*t),noise*exp(-19*t),0.4*(sin(t*5300)+0.6*sin(t*8813))*exp(-10*t)][i]
			bytes.encode_s16(2*j,int(v*19000))
		clip.data = bytes
		sound.stream = clip
		effects.append(sound)

func layout():
	var viewport_size = get_viewport_rect().size
	width = viewport_size.x*720/viewport_size.y
	scale = Vector2.ONE*viewport_size.y/720

func pause_bout(clear_ids=false):
	pending=[]
	if clear_ids:
		ids = [-1,-1]
	hold = 0
	active = false
	guard = false
	slip = 0
	timer = 0
	path = [[],[]]
	spent = [false,false]
	still = [0.0,0.0]

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:
		pause_bout(true)

func mode_button():
	return Rect2(width*.5-136,348,272,69)

func change_mode():
	pause_bout(true)
	if practice:
		set_process_input(false)
		fight.gym=null
		fight.show()
		fight.set_process(true)
		fight.set_process_input(true)
		fight.rig.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		fight.queue_redraw()
		queue_free()
	else:
		gym=load("res://Ring.tscn").instantiate()
		gym.practice=true
		gym.fight=self
		gym.stage=stage
		hide()
		set_process(false)
		set_process_input(false)
		rig.render_target_update_mode=SubViewport.UPDATE_DISABLED
		add_sibling(gym)
		gym.layout()
		gym.reset_bout()

func _input(event):
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		layout()
		var point = event.position/scale.x
		var side = ids.find(event.index)
		if event is InputEventScreenTouch:
			if event.canceled or not event.pressed:
				if side>=0:
					ids[side] = -1
					pause_bout()
				return
			if result!="":
				if abs(point.x-width/2)<160 and abs(point.y-535)<50:
					reset_bout()
				return
			if not active and side<0 and mode_button().has_point(point) and (practice or down<0 and rest<=0):
				get_viewport().set_input_as_handled()
				change_mode()
				return
			if side>=0:
				return
			side = int(point.x>width/2)
			if ids[side]!=-1:
				return
			ids[side] = event.index
			ready_at[side] = point
			pos[side] = point
		elif side>=0:
			# A downward reset can reverse straight into a fresh stroke at the screen edge.
			var previous = offset(side)
			if active and not guard and previous.y>85 and absf(previous.x)<45 and point.y<pos[side].y-3:
				anchor_thumb(side)
			# Only touch-down chooses a hand. Follow its ID across the whole screen.
			pos[side] = point
			if active:
				track(side)
			elif point.distance_to(ready_at[side])>32:
				hold = 0
				ready_at[side] = point

func reset_bout():
	if result=="VICTORY":
		stage += 1
	elif result=="CHAMPION":
		stage = 0
	rival = 100+stage*12
	hp = 100
	wind = 1.7
	swing = 0
	result = ""
	elapsed = 0
	pop = 0
	flash = 0
	recoil = 0
	game_reset()
	combo = 0
	began = false
	pause_bout(true)

func offset(i):
	return (pos[i]-home[i])*Vector2(1 if i==0 else -1,1)

func track(i):
	var v = offset(i)
	if pos[i].distance_squared_to(motion_sample[i])>=36:
		motion_sample[i] = pos[i]
		still[i] = 0
	if down>=0 or rest>0:
		if v.length()<36:
			spent[i] = false
		elif down==0 and v.y < -85 and not spent[i] and count_time>=0.6:
			spent[i] = true
			if last_rise!=i:
				rises += 1
				last_rise = i
				effects[0].play()
		return
	if v.length()<50 and not guard:
		# A quick hook can return before the horizontal hold timer.
		# Wait for the return so an inward two-thumb guard has priority.
		if not spent[i] and offset(1-i).x<55:
			for q in path[i]:
				if q.x>=96 and abs(q.y)<50:
					throw_punch(i,3)
					break
		spent[i] = false
		path[i] = []
		return
	if guard:
		if offset(0).x<55 or offset(1).x<55:
			guard = false
			spent = [offset(0).length()>=50,offset(1).length()>=50]
			return
		else:
			return
	if not spent.has(true) and offset(0).x>85 and offset(1).x>85 and abs(offset(0).y)<85 and abs(offset(1).y)<85:
		guard = true
		pending=[]
		timer = 0
		path = [[],[]]
		return
	if not spent[i]:
		if path[i].size()>=128:
			path[i].pop_front()
		path[i].append(v)
		if v.y<=-76:
			throw_punch(i,classify(path[i]))

func classify(points):
	var v = points.back()
	if v.y<=-76:
		for q in points:
			if (q.y>45 and abs(v.x-q.x)>35) or (abs(q.x)>53 and q.y>-30 and abs(v.x-q.x)<48):
				return 2
		if v.x>=43 and v.x>=-v.y*0.35:
			return 1
		if abs(v.x)<maxf(52,-v.y*.35):
			return 0
	elif v.x>=96 and abs(v.y)<50:
		return 3
	return -1

func throw_punch(i,move):
	if move<0 or guard:
		return
	spent[i] = true
	path[i].clear()
	if stun>0 or tired or down>=0 or rest>0 or delay>0:
		return
	if timer>0:
		if timer<=.23 and not pending:
			pending=[i,move]
		return
	begin_punch(i,move)

func begin_punch(i,move):
	target_at = Vector2.ZERO
	# Commit the target at recognition. A windup starting before contact
	# must not turn an accepted body shot into an invisible block.
	target_body = not practice and move==3 and wind>tell_time() and opening<=0
	sealed = not practice and opening<=0 and (neutral_count>=2 or (not target_body and blocked>0 and previous_hand==i) or wind<=release_time())
	if not practice and opening<=0 and not target_body and not sealed:
		var travel=LENGTH[move]*.45
		sealed=wind<=travel and not (move==0 and golden())
	charged = move==2 and stars>0
	if charged:
		stars -= 1
	if not practice:
		stamina = maxf(0,stamina-[5,8,12,7][move])
	if stamina<=0:
		tired = true
	punch = move
	hand = i
	timer = LENGTH[punch]
	hit = false
	effects[0].pitch_scale = [1.18,0.96,0.76,0.87][move]
	effects[0].play()

func feedback(msg):
	caption = msg
	pop = 0.46

func tilt(x):
	return clampf((x-neutral)/3.0,-1,1)

func _process(delta):
	layout()
	position = Vector2(sin(elapsed*126),cos(elapsed*143))*shake*42*scale.x if active else Vector2.ZERO
	queue_redraw()
	step(minf(delta,0.05),Input.get_accelerometer().x)

func step(dt,accel):
	if result!="" or ids.has(-1):
		return
	if not active:
		hold += dt
		if hold>=0.35:
			active = true
			began = true
			home = pos.duplicate()
			motion_sample = pos.duplicate()
			neutral = accel
			delay = 0.28 if elapsed>0 else 0.0
		return
	advance_fight(dt,accel)

func poly(points,color):
	draw_colored_polygon(PackedVector2Array(points),color)

func label(txt,x,y,size,color=MILK,outline=7):
	var at = Vector2(x-FONT.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2,y)
	if outline:
		draw_string_outline(FONT,at,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,size,outline,INK)
	draw_string(FONT,at,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func sprite(key,at,w,rot=0.0,flip=false,tint=Color.WHITE):
	var tex = parts[key]
	var dim = Vector2(w,w*tex.get_height()/tex.get_width())
	draw_set_transform(at,rot,Vector2(-1 if flip else 1,1))
	draw_texture_rect(tex,Rect2(-dim/2,dim),false,tint)
	draw_set_transform(Vector2.ZERO)

const VENUES = ["CLOUD TEMPLE","THE DEEP","STORM ROOF","CINDER COLISEUM"]
const TEAMS = [Color("ffb751"),Color("4deade"),Color("ffc452"),Color("809cff")]
const ATMOS = [Color("ff9352"),Color("71dcff"),Color("b6cbff"),Color("ffac39")]
var bare = false
var hit_pause = 0.0
var impact_at = Vector2.ZERO
var trace = {}
var target_at = Vector2.ZERO

func arena():
	var cx = width/2
	var bg = parts["ring"+str(stage)]
	var w = maxf(1360,width+95)
	var h = maxf(785,w*0.53)
	var dx = -lean*29+sin(elapsed*1.9)*3
	var dy = sin(elapsed*3.4)*2
	if down==0:
		dy -= smooth_pose(count_time/0.74)*25
	draw_texture_rect(bg,Rect2(cx-w/2+dx,360-h/2+dy,w,h),false,Color(0.77,0.78,0.86))
	draw_rect(Rect2(-30,-20,width+60,125),Color("0a0c1bb0"))
	# Depth cues stay behind the opponent. Idle air, sparks and rain freeze with the clock.
	for i in (90 if stage==2 else 43):
		var z = fmod(i*0.618,1.0)
		var speed = [44,-26,495,-52][stage]*(0.5+z)
		var y = fposmod(i*57.17+elapsed*speed,760)-20
		var x = fposmod(i*124.5+sin(i+elapsed*1.12)*12+dx*z+(-y*0.20 if stage==2 else 0.0),width)
		var pt = Vector2(x,y)
		var col = ATMOS[stage]
		col.a = (0.17+0.38*z)*(0.72+0.28*sin(elapsed*2+i))
		match stage:
			0: draw_line(pt,pt+Vector2.from_angle(i+elapsed*2)*7*z,col,3,true)
			1: draw_circle(pt,1+3*z,col,false,1,true)
			2: draw_line(pt,pt+Vector2(-4,20)*z,col,1,true)
			3: draw_circle(pt,1+z*2,col)
	if down==0:
		draw_rect(Rect2(-30,-30,width+60,790),Color(0.19,0,0.06,0.36))

func segment(key,a,b,diameter,flip=false,light=1.0):
	var span = b-a
	var length = span.length()
	if length<2:
		return
	var h = length+diameter*0.84
	draw_set_transform((a+b)*0.5,span.angle()-PI/2,Vector2(-1 if flip else 1,1))
	draw_texture_rect(parts[key],Rect2(-diameter*0.56,-h/2,diameter*1.12,h),false,Color(light,light,light))
	draw_set_transform(Vector2.ZERO)

# Solve elbow on the circle defined by the two fixed bone lengths.
# Local +Z points toward the player. The elbow pole controls shoulder rotation.
func elbow_at(a,b,pole):
	var axis = b-a
	var length = clampf(axis.length(),45.1,344.9)
	var u = axis.normalized()
	var offset = (150.0*150.0-195.0*195.0+length*length)/(2*length)
	var normal = (pole-u*pole.dot(u)).normalized()
	return a+u*offset+normal*sqrt(maxf(0,22500-offset*offset))

func project_joint(origin,pt):
	return origin+Vector2(pt.x,pt.y)*860.0/(860.0-pt.z)

func release_time():
	return [0.0,0.21,0.27,0.32,0.19,0.19,0.25][kind()]

func attack_pose():
	var release = release_time()
	var lead_time = tell_time()-release
	var preparation = smooth_pose((tell_time()-wind)/maxf(0.15,lead_time*0.74))
	var through = smooth_pose(1-wind/release)
	var returning = smooth_pose(-wind/(0.18 if rush else 0.38))
	var extension = through*(1-returning)
	var stored = preparation*(1-through)
	if kind()==FEINT:
		stored = sin(PI*clampf(1-wind/tell_time(),0,1))*0.83
		extension = 0.0
	if quick_return or down>=0 or rest>0:
		return Vector2.ZERO
	return Vector2(stored,extension)

func tell_mark(fist,dir,wide,heavy):
	var col = SUN if jab_signal() else (PINK if wide or heavy else MINT)
	var center = fist+Vector2(dir*101,-28)
	var size = 13.0+5.0*smooth_pose(1-wind/0.53)
	if jab_signal():
		label("!",center.x,center.y+15,58,SUN,10)
	else:
		for i in (2 if wide or heavy else 1):
			var p = center+Vector2(dir*i*17,0)
			var pts = PackedVector2Array([p+Vector2(dir*size,-size),p,p+Vector2(dir*size,size)])
			draw_polyline(pts,INK,12,true)
			draw_polyline(pts,col,6,true)

func rival_arm(dir,d,torso,head,roll,zoom,t,coil,strike,cover,exposed,fall):
	var lead = dir==d
	var wide = kind() in [HOOK,SWEEP]
	var heavy = kind()==SMASH
	var reach = strike if lead else 0.0
	var prep = coil if lead else 0.0
	var size = [1.0,0.96,1.085,1.055][stage]*zoom
	var shoulder = Vector3(dir*164*size,-100*zoom,0)
	shoulder.x -= dir*reach*56
	shoulder.y -= prep*(28 if heavy or wide else 11)+reach*32
	shoulder.z = reach*55-prep*28
	var idle = Vector3(dir*(155+sin(t-0.5)*8),-179+dir*13*sin(t-0.78),62)
	idle += Vector3(-dir*29,-31,18)*cover
	idle += Vector3(dir*45,97,-35)*exposed
	idle += Vector3(dir*24,126,-18)*fall if down==1 else Vector3.ZERO
	if blocked>0 and opening==0 and recoil<=0:
		idle = idle.lerp(Vector3(dir*68,-221,86),smooth_pose(blocked/0.12))
	if not lead:
		idle = idle.lerp(Vector3(dir*121,-228,45),clampf(coil+strike,0.0,1.0))
	var loaded = Vector3(dir*75,-156,32)
	if kind()==FEINT:
		loaded = Vector3(dir*195,-218,28)
	var pole = Vector3(dir*0.32,1,0.12)
	if not wide and not heavy:
		pole = pole.lerp(Vector3(dir*0.12,1,-0.72),prep)
	if wide:
		loaded = Vector3(dir*211,-256,60)
		pole = pole.lerp(Vector3(dir*1.35,-0.98,-1.14),clampf(prep+reach,0,1))
	elif heavy:
		loaded = Vector3(dir*171,-357,20)
		pole = pole.lerp(Vector3(dir*1.1,0.1,-0.6),clampf(prep+reach,0,1))
	var hand3 = idle.lerp(loaded,prep)
	# The straight travels down the center. Hooks wrap around the guard.
	# A smash starts above the brow, then drives forward and down.
	var target = Vector3(dir*10,-130,361)
	hand3 = hand3.lerp(target,reach)
	if wide:
		hand3.x += dir*113*sin(reach*PI)
	elif heavy:
		hand3.y -= 84*sin(reach*PI)
	var offset3 = hand3-shoulder
	hand3 = shoulder+offset3.normalized()*clampf(offset3.length(),47.0,344.0)
	var elbow = elbow_at(shoulder,hand3,pole)
	var a = project_joint(torso,shoulder)
	var b = project_joint(torso,elbow)
	var c = project_joint(torso,hand3)
	a = torso+(a-torso).rotated(roll*0.54)
	b = torso+(b-torso).rotated(roll*0.44)
	c = torso+(c-torso).rotated(roll*0.36)
	c = c.lerp(Vector2(width/2-lean*358,341),reach*reach)
	b = b.lerp(a.lerp(c,0.52)+Vector2(dir*(110 if wide else 34),32),reach*reach)
	a = follow(10+dir,a,41)
	b = follow(20+dir,b,39)
	c = follow(dir,c,43+reach*110)
	var rim = TEAMS[stage]
	var warning = lead and active and down<0 and rest==0 and wind>0 and wind<tell_time()
	if warning:
		rim = rim.lerp(SUN if golden() else MILK,prep*0.38)
	if warning and prep>0.3 and not bare and kind()!=FEINT:
		draw_arc(c,70,-2.62,-0.53,24,Color(1,0.89,0.62,0.70*prep),3,true)
	var glove_size = (120*size+reach*200)*(1.0-0.07*prep)
	var pitch = lerpf(0.16,1.48 if not wide else 1.27,smooth_pose(reach))
	var twist = lerpf(0.47,0.98 if wide else 0.02,reach)
	var cuff = rig.pose(2 if dir<0 else 3,c,b,glove_size*.71,pitch,twist,-350+reach*290,rim)
	segment("upper"+str(stage),a,b,111*size,dir>0,0.91)
	segment("lower"+str(stage),b,cuff,96*size+reach*29,dir>0)
	if reach>0.26 and wind>0:
		var trail = (b-c).normalized()
		for j in [-1,1]:
			var spot = c+trail.orthogonal()*glove_size*0.44*j
			poly([spot,spot+trail*reach*158,spot+trail.orthogonal()*j*5+trail*38],Color(1.0,0.88,0.71,reach*0.8))
	if lead:
		trace = {"fist":c,"shoulder":a,"elbow":b,"head":head,"reach":reach,"load":prep,"bones":[shoulder.distance_to(elbow),elbow.distance_to(hand3)]}
	if warning and not bare and reach<0.55 and kind()!=FEINT and wind<=warning_time():
		marker=[c,dir,wide,heavy]

func smooth_pose(value):
	var u = clampf(value,0,1)
	return u*u*(3.0-2.0*u)

# Legs and hips initiate the shift. The head and gloves follow different beats.
func follow(key,goal,rate):
	# Keep joint trajectories continuous through interrupted punches and guard changes.
	if not joints.has(key):
		joints[key] = [goal,pose_time]
	var joint_state = joints[key]
	var dt = pose_time-joint_state[1]
	joint_state[0] = joint_state[0].lerp(goal,1.0-exp(-rate*dt))
	joint_state[1] = pose_time
	return joint_state[0]

func fighters():
	rig.fit(width)
	marker=[]
	var cx = width/2
	var t = elapsed*FEET[stage]+(sin(count_time*2)*0.4 if down>=0 else 0.0)
	var bob = sin(t)
	var fall = smooth_pose(count_time/0.68) if down>=0 else 0.0
	if down==1 and not stays_down():
		var recovery = smooth_pose((count_time-1.80-downs[1])/1.20)
		fall *= 1.0-recovery
	if down==0:
		fall *= 1.0-0.65*rises/float(rise_needed())
	var hurt = sin(PI*pow(1.0-recoil/0.30,0.62)) if recoil>0 else 0.0
	var attack = kind()
	var d = side()
	var wide = attack in [HOOK,SWEEP]
	var phase = attack_pose()
	var coil = phase.x
	var strike = phase.y
	var load_up = smooth_pose(1-wind/tell_time())
	var exposed = smooth_pose(opening/0.27)*smooth_pose((window-opening)/0.18)
	var cover = 1.0 if blocked>0 and opening<=0 and down<0 else 0.0
	if down>=0 or rest>0:
		strike = 0
		coil = 0
		load_up = 0
	var dip = coil*([0,8,27,74,17,10,36][attack])
	var zoom = 1+strike*0.095-coil*0.033-hurt*0.053
	var roll = d*(coil*(0.24 if wide else 0.12)-strike*(0.31 if wide else 0.19))+hit_side*hurt*0.19+0.025*bob
	var sway = [24,52,15,35][stage]*sin(t*0.58)
	var foot = Vector2(cx-lean*153+sway,509+sin(t-0.3)*8)
	if down==1:
		foot += Vector2(hit_side*78,332)*fall
		foot.x -= floor_lean*153*(1-smooth_pose(count_time/0.44))
		foot.y -= 38*sin(PI*minf(1.0,count_time/0.32))
		foot.y += 10*sin(7*count_time)*fall
		roll += hit_side*fall*0.92
	elif down==0:
		foot.y -= 230*fall
	elif landing>0:
		foot.y += 80*smooth_pose(landing/0.60)
	var torso = foot+Vector2(d*(coil*(44 if wide else 28)-strike*40)+hit_side*hurt*42,dip-strike*22)
	torso = follow("chest",torso,30)
	var head = torso+Vector2(0,-239*zoom).rotated(roll*0.40)
	if attack in [STRAIGHT,RUSH]:
		head += Vector2(-d*46,19)*coil
	head += Vector2(11*sin(t-0.65)+hit_side*hurt*33,7*sin(t*2-0.4)-hurt*24+exposed*17)
	head = follow("head",head,34)
	var size = [1.0,0.96,1.085,1.055][stage]*zoom
	var chest_width = 624*size
	if practice:
		rig.hands[2].hide()
		rig.hands[3].hide()
		head=bag_target(cx)
	else:
		sprite("torso"+str(stage),torso+Vector2(0,16),chest_width,roll*0.54)
		var hw = [212,211,219,267][stage]*zoom
		sprite("head"+str(stage),head,hw,roll*0.65+sin(t-0.6)*0.034+hit_side*hurt*0.30)
		for dir in [-d,d]:
			rival_arm(dir,d,torso,head,roll,zoom,t,coil,strike,cover,exposed,fall)
	if flash>0:
		for sign_x in [-1,1]:
			var x = cx-sign_x*(cx+24)
			var end = x+sign_x*width*0.36
			var border = Color(1,0.03,0.08,flash*(2.5 if sign_x==hit_side else 1.25))
			var clear = Color(0.7,0.1,0.04,0)
			draw_polygon(PackedVector2Array([Vector2(x,-20),Vector2(end,-20),Vector2(end,750),Vector2(x,750)]),PackedColorArray([border,clear,clear,border]))
	for i in [1-hand,hand]:
		var dir = i*2-1
		var u = 1-timer/LENGTH[punch] if timer>0 and hand==i else 0.0
		if down==1 and i==fallen_hand and count_time<0.28:
			u = 0.46+0.54*count_time/0.28
		var reach = smooth_pose((u-0.065)/0.37)*(1-smooth_pose((u-0.52)/0.48))
		var pull = sin(PI*minf(1,u/0.22))
		var arc = sin(PI*reach)
		var glove = Vector2(cx+dir*minf(width*0.278,400),530+dir*16*sin(t-0.9)+dir*12)
		glove += Vector2(dir*29,27)*coil if dir==d and wide else Vector2.ZERO
		glove += Vector2(lean*54+12*sin(t*0.6),abs(lean)*24+stun*320+(84 if tired else 0))
		if down==0:
			glove += Vector2(dir*78,133)*fall
			glove += (pos[i]-home[i]).limit_length(134)*0.88
		if down==1:
			glove += Vector2(dir*30,78)*fall
		if active and not guard and not spent[i] and down<0:
			glove += (pos[i]-home[i]).limit_length(105)*0.32
		glove = glove.lerp(Vector2(cx+dir*99,384+4*bob),guard_pose)
		glove += Vector2(dir*23,26)*pull
		if reach>0:
			var target = head+Vector2(dir*[48,-36,0,22][punch],42)
			if practice:
				target=head+Vector2(dir*18,0)
			elif target_body:
				target = torso-Vector2(0,64)
			elif sealed and not golden() and down<0:
				target = joints[dir][0] if joints.has(dir) else target
			if not hit or target_at==Vector2.ZERO:
				target_at = target
			else:
				target = target_at
			glove = glove.lerp(target,reach)
			glove += Vector2(dir*[12,-32,32,134][punch],[8,-32,163,-73][punch])*arc
		elif timer>0 and i!=hand:
			glove += Vector2(-dir*42,-56)*sin(PI*(1-timer/LENGTH[punch]))
		glove = follow(i+5,glove,55+reach*100)
		# Aim from the glove back toward the elbow. A hook opens the
		# elbow laterally, while an uppercut keeps it under the hand.
		var flare = lerpf(.28,.13,guard_pose)
		flare = lerpf(flare,[.52,.71,.16,1.20][punch],reach)
		var elbow = glove+Vector2(dir*sin(flare),cos(flare))*300
		if reach>0.42:
			var normal = (elbow-glove).normalized()
			for j in [-1,1]:
				var point = glove+normal.orthogonal()*j*116
				poly([point,point+normal*reach*245,point+normal.orthogonal()*9*j+normal*77],SUN if charged else Color("fffaccbd"))
		var unit = 150-reach*16+pull*5
		var turn = smooth_pose((reach-.12)/.81)
		var twist = lerpf(-1.94,-2.37,guard_pose)
		twist = lerpf(twist,[-.14,-.06,-2.83,-1.41][punch],turn)
		var pitch = lerpf(-.24,-.095,guard_pose)
		pitch = lerpf(pitch,[-.83,-.87,-.53,-.46][punch],reach)
		rig.pose(i,glove,elbow,unit,pitch,twist,700-320*reach)
	draw_texture_rect(rig.get_texture(),Rect2(0,0,width,720),false)
	if marker:
		tell_mark.callv(marker)

func impact():
	if recoil<=0 or not active or bare:
		return
	var strength = recoil/0.30
	var center = impact_at
	for j in 11:
		var direction = Vector2.from_angle(j*TAU/11+0.24)
		var side = direction.orthogonal()
		var p = center + direction*(172-111*strength)+Vector2(0,36*pow(1-strength,2))
		poly([p-side*4*strength,p+direction*(52+j%3*18)*strength,p+side*4*strength],SUN if j%2 else MILK)
		var drop = p+direction*(21+(j*47)%83)*(1.0-strength)
		draw_circle(drop,3.0*strength,Color(0.9,0.96,1,strength),true,-1,true)

func ribbon(cx,y,title,subtitle,tint):
	var w = minf(width*0.30,312)
	poly([Vector2(cx-w,y-55),Vector2(cx+w,y-62),Vector2(cx+w-20,y+45),Vector2(cx-w+12,y+52)],Color("130c2ae6"))
	label(title,cx,y,45,tint)
	label(subtitle,cx,y+34,25)

func bag_target(cx):
	var pos_x=cx+bag_x-lean*146
	var angle=-(pos_x-cx)*.00074
	var y=332-recoil*41
	draw_set_transform(Vector2(pos_x,y),angle,Vector2.ONE)
	for d in [-1,1]:
		var end=Vector2(d*87,-162)
		var top=Vector2(d*23,-360)
		draw_line(top,end,INK,14,true)
		for j in 13:
			var link=top.lerp(end,j/12.0)
			draw_circle(link,8,Color("7c899d"),false,4,true)
			draw_arc(link,8,PI,PI*1.65,7,MILK,2,true)
		draw_line(end,end+Vector2(0,39),INK,29)
	draw_ellipse_bag(Vector2(0,154),Color("170f21"))
	draw_ellipse_bag(Vector2(0,-137),Color("442544"))
	for i in 64:
		var x=i/32.0-1
		var light=sqrt(maxf(0,1-x*x))
		var shine=pow(maxf(0,1-absf(x+.54)),9)
		var col=Color("430f2d").lerp(Color("e52b3d"),light*.84-x*.21).lerp(Color("ff9772"),shine*.47)
		var start=Vector2(x*120,-137+light*14)
		draw_rect(Rect2(start,Vector2(4,292+5*light)),col)
		for h in [-136,113]:
			var seam=Vector2(x*120,h+light*17)
			draw_rect(Rect2(seam,Vector2(4,40)),Color("120e24").lerp(Color("51405b"),shine*.65+light*.22))
			for k in [3,33]:
				draw_rect(Rect2(seam+Vector2(0,k),Vector2(4,4)),SUN.darkened(.42*(1-light)))
	for d in [-1,1]:
		draw_dashed_line(Vector2(d*93,-79),Vector2(d*93,113),Color("ffbc8580"),2,6)
	draw_circle(Vector2.ZERO,78,INK)
	draw_circle(Vector2.ZERO,72,SUN,false,5,true)
	draw_circle(Vector2.ZERO,57,Color("542033"))
	draw_circle(Vector2.ZERO,51,PINK,false,3,true)
	label("WK",0,21,66,MILK,4)
	draw_set_transform(Vector2.ZERO)
	return Vector2(pos_x,y)

func draw_ellipse_bag(at,col):
	var pts=PackedVector2Array()
	for i in 48:
		pts.append(at+Vector2.from_angle(TAU*i/48)*Vector2(120,20))
	draw_colored_polygon(pts,col)

func health_bar(x, fraction, color):
	var top=100.0
	var height=550.0
	var fill=height*clampf(fraction,0,1)
	var level=top+height-fill
	draw_rect(Rect2(x-17,top-6,34,height+12),INK)
	draw_rect(Rect2(x-11,top,22,height),Color("422749"))
	if fill>0:
		draw_rect(Rect2(x-11,level,22,fill),color)
		draw_rect(Rect2(x-11,level,4,fill),color.lightened(.42))
	for j in range(1,10):
		draw_rect(Rect2(x-11,top+j*height/10-2,22,4),INK)
	if fill>0:
		draw_rect(Rect2(x-12,level,24,minf(4,fill)),MILK)

func hud():
	if bare:
		return
	var cx = width/2
	if practice:
		label("HEAVY BAG",cx,51,43,SUN)
		label("1  HIT" if bag_hits==1 else "%d  HITS"%bag_hits,143,55,39,MINT)
		label("%d  POWER"%bag_force,width-150,55,39,MILK)
	else:
		for i in 2:
			var d = i*2-1
			var edge = 32 if i==0 else width-32
			var v = hp/100.0 if i==0 else rival/float(100+12*stage)
			var color = MINT if i==0 else PINK
			health_bar(edge,v,color)
			var title = "YOU" if i==0 else NAMES[stage]
			var half = FONT.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,36).x/2
			label(title,edge-d*(half-9),51,36,color)
			for j in 3:
				var at = Vector2(edge-d*(half*2+16+j*23),39)
				draw_circle(at,10,INK)
				draw_circle(at,7,PINK if round_downs[i]>j else Color("635578"))
			if i==0:
				draw_rect(Rect2(18,63,146,16),INK)
				draw_rect(Rect2(22,67,138*stamina/100,8),PINK if tired else SUN)
		label("RD %d   %d:%02d"%[round_no,ceili(clock)/60,ceili(clock)%60],cx,51,45,SUN)
		label(STANCES[stance()] if stage==3 else VENUES[stage],cx,82,23)
		for j in 3:
			var x = cx-95+j*28
			poly([Vector2(x,92),Vector2(x+16,92),Vector2(x+5,104),Vector2(x+16,104),Vector2(x-7,125),Vector2(x,109),Vector2(x-10,109)],SUN if stars>j else Color("62547e"))
		label("BOLT",cx+49,115,23,SUN if stars else MILK)
	if result!="":
		draw_rect(Rect2(0,0,width,720),Color("140931b8"))
		label(result+"!",cx,320,101,SUN,16)
		label(finish,cx,381,41)
		label("%d   /   %d  PTS"%points,cx,432,30)
		label({"KNOCKOUT":"TRY AGAIN","VICTORY":"NEXT BOUT","CHAMPION":"PLAY AGAIN","DRAW":"REMATCH"}[result],cx,551,48,MINT)
		return
	for i in 2:
		var x = 0.16*width if i==0 else width*0.84
		var radius = minf(width*.127,width*.16-69)
		var box = Rect2(x-radius,220,radius*2,440)
		if ids[i]<0:
			for sx in [-1,1]:
				for sy in [-1,1]:
					var pt = box.get_center()+box.size*Vector2(sx,sy)*0.5
					draw_polyline(PackedVector2Array([pt-Vector2(36*sx,0),pt,pt-Vector2(0,36*sy)]),Color("fff9dcad"),5,true)
			label("HOLD",x,629,39)
		else:
			draw_circle(pos[i],40,MINT,false,4)
			if active:
				draw_circle(home[i],21,Color("ffffff80"),false,3)
				draw_line(home[i],pos[i],Color("ffffff66"),4)
	if not active:
		if practice or (down<0 and rest<=0):
			var btn=mode_button()
			draw_rect(btn.grow(5),INK)
			draw_rect(btn,MINT)
			label("BACK TO FIGHT" if practice else "PRACTICE BAG",cx,395,36,INK,0)
		poly([Vector2(cx-272,441),Vector2(cx+285,431),Vector2(cx+264,694),Vector2(cx-264,685)],Color("160d32f2"))
		label("READY..." if not ids.has(-1) else ("BAG TRAINING" if practice else ("PAUSED" if began else "WILD KNUCKLES")),cx,493,53,SUN)
		label("NO TIMER  /  UNLIMITED STAMINA" if practice else HINTS[stage],cx,530,27,MINT)
		label("HOLD BOTH SIDES  /  TILT TO SLIP",cx,566,28)
		label("UP   JAB      DIAGONAL IN   CROSS",cx,601,26)
		label("J   UPPERCUT      INWARD   HOOK",cx,634,26)
		label("BOTH IN   BLOCK     /     CHAIN SWIPES",cx,668,25)
		return
	if practice:
		var readout = "GUARD" if guard else ("KEEP SWIPING" if bag_hits else "SWIPE UP TO JAB")
		if pop>0 and not guard:
			readout=("LEFT " if hand==0 else "RIGHT ")+MOVES[punch]+"   +%d"%last_damage
		label(readout,cx,583,41,SUN if pop>0 else MINT)
		label("JAB   UP     /     CROSS   DIAGONAL     /     UPPERCUT   J     /     HOOK   IN",cx,640,23)
		label("LIFT A THUMB TO PAUSE OR EXIT",cx,683,22,MINT)
		return
	if down>=0:
		label(str(mini(10,1+int(count_time))),cx,282 if down==1 else 364,136,SUN,14)
		if down==0:
			ribbon(cx,515,"GET UP!   %d / %d"%[rises,rise_needed()],"ALTERNATE UP SWIPES",MINT)
		else:
			if stage==3 and not stays_down():
				ribbon(cx,363,STANCES[stance()],"WATCH FOR FOUR" if stance()==2 else "NEW PATTERN",SUN)
			else:
				ribbon(cx,363,"DOWN!","KNOCKDOWN  %d"%downs[1],SUN)
		return
	if rest>0:
		ribbon(cx,392,"ROUND %d OVER"%round_no,"POINTS    %d    /    %d"%points,SUN)
		label("NEXT ROUND IN %d"%ceili(rest),cx,520,38)
		return
	if pop>0 and (recoil>0 or caption.begins_with("BLOCKED")):
		label(caption+("  -%d"%last_damage if recoil>0 else ""),cx,476,36,SUN)
	if delay>0:
		label("READY",cx,554,54,SUN)
	elif wind>0 and wind<tell_time():
		var short = kind() in [STRAIGHT,RUSH]
		var action = "SLIP RIGHT" if side()<0 else "SLIP LEFT"
		if kind()==FEINT or wind>warning_time():
			action = "WATCH THE HANDS"
		elif jab_signal():
			action += "  /  JAB NOW!"
		elif short and not tired:
			action += "  /  BLOCK"
		if stage==3 and kind() in [SWEEP,RUSH] and wind<=warning_time():
			action += "  /  MORE" if not short else ""
		var names = ["","STRAIGHT","WIDE HOOK","OVERHAND","WINDUP","FLURRY","SWEEP"]
		label(names[kind()],cx,551,27)
		label(action,cx,603,43,SUN if golden() else (MINT if short else PINK),10)
	elif opening>0:
		if recoil<=0:
			label("OPEN!",cx,500,44,SUN,9)
		draw_rect(Rect2(cx-115,516,230,13),INK)
		draw_rect(Rect2(cx-112,519,224*opening/window,7),MINT)
		label("x%d   ALTERNATE!"%combo if combo>1 else "COUNTER NOW",cx,566,32)
	elif pop>0 and recoil<=0 and not caption.begins_with("BLOCKED"):
		label(caption,cx,520,42,SUN)
	elif guard:
		label("GUARD",cx,548,37,MINT)
	elif wind>tell_time()+0.33 and blocked<=0:
		label("GUARD OR SLIP" if neutral_count>=2 else "ALTERNATE HANDS",cx,546,34,MILK)
	var hint = "EARLY COUNTER EARNS A BOLT"
	if tired:
		hint = "WINDED  /  RELEASE GUARD AND SLIP"
	elif stars>0:
		hint = "BOLT READY  /  J UPPERCUT WHEN OPEN"
	elif abs(slip)>0.48 and slip_time>0.74:
		hint = "CENTER PHONE TO SLIP AGAIN"
	label(hint,cx,683,25,SUN if stars or tired else MILK,6)

func _draw():
	arena()
	fighters()
	impact()
	hud()
