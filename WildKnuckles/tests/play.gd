extends SceneTree
var game
var count=0
var failed=0
func _initialize():
	run.call_deferred()

func check(value,msg):
	count+=1
	if not value:
		printerr("FAIL ",msg)
		failed+=1

func touch(i,down,cancel=false,at=null):
	var e=InputEventScreenTouch.new()
	e.index=i
	e.pressed=down
	e.canceled=cancel
	e.position=at if at!=null else Vector2(200 if i==0 else game.width-200,540)
	e.position*=game.scale.x
	root.push_input(e,true)

func drag(i,x,y):
	var e=InputEventScreenDrag.new()
	e.index=i
	e.position=Vector2(200+x if i==0 else game.width-200-x,540+y)
	e.position*=game.scale.x
	root.push_input(e,true)

func tick(n,x=0.0):
	for j in n:
		game.step(0.01,x)

func ready_pair():
	touch(0,true)
	touch(1,true)
	tick(37)
	check(game.active,"two zones")

func stroke(i,k):
	match k:
		0: drag(i,2,-132)
		1:
			drag(i,45,-48)
			drag(i,108,-140)
		2:
			drag(i,15,55)
			drag(i,80,34)
			drag(i,94,-134)
		3:
			drag(i,133,2)
			tick(21)

func run():
	if DisplayServer.get_name()=="headless":
		root.size=Vector2i(1280,720)
	game=load("res://Ring.tscn").instantiate()
	root.add_child(game)
	await process_frame
	print(game.get_viewport_rect(),game.scale,game.is_processing_input())
	game.set_process(false)
	game.layout()
	touch(0,true)
	touch(3,true,false,Vector2(240,505))
	tick(60)
	check(not game.active and game.elapsed==0,"same side")
	touch(1,true)
	tick(24)
	drag(1,70,0)
	tick(14)
	check(not game.active,"hold still")
	touch(1,false)
	ready_pair()
	touch(5,true)
	touch(5,false)
	check(game.active,"unrelated finger")
	drag(0,12,-50)
	touch(1,false,true)
	var frozen=game.wind
	tick(100)
	check(game.wind==frozen and not game.active,"cancel freezes")
	touch(1,true)
	tick(36)
	check(game.active and game.timer==0,"no stale strike")
	game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(not game.active and game.ids==[-1,-1],"focus loss")
	ready_pair()
	drag(0,game.width*0.5,0)
	drag(1,game.width*.5,0)
	check(game.active and game.guard and game.ids==[0,1],"crossing both thumbs holds guard")
	drag(0,0,0)
	drag(1,0,0)
	check(game.active and not game.guard,"uncross to release guard")
	for i in 2:
		game.reset_bout()
		ready_pair()
		drag(i,100,-100)
		drag(i,game.width*.5,-490)
		tick(50)
		check(game.active and game.hand==i and game.rival==92,"cross lands beyond center")
		drag(i,0,0)
		check(not game.spent[i],"return to original dot rearms")
		drag(i,game.width*.5,0)
		touch(i,false)
		check(not game.active and game.ids[1-i]==1-i,"lift beyond center pauses correct hand")
	game.reset_bout()
	touch(0,true,false,Vector2(game.width*.4,540))
	touch(1,true,false,Vector2(game.width*.6,540))
	tick(37)
	check(game.active and is_equal_approx(game.home[0].x,game.width*.4),"start outside guides")
	drag(0,game.width*.4-200,-500)
	tick(35)
	check(game.active and game.rival==95,"jab past upper guide")
	for i in 2:
		for k in 4:
			game.reset_bout()
			ready_pair()
			game.wind=-0.35
			game.open_guard(1.6)
			stroke(i,k)
			check(game.timer>0 and game.punch==k and game.hand==i,"hand %s move %s"%[i,k])
			tick(65)
			check(game.rival==96-game.POWER[k],"damage %s"%k)
			drag(i,0,0)
			tick(25)
			check(game.timer==0 and game.combo==1,"no double fire")
		game.reset_bout()
		ready_pair()
		drag(i,74,-4)
		drag(i,84,-145)
		check(game.punch==2 and game.timer>0,"curved J")
		game.reset_bout()
		ready_pair()
		drag(i,-95,-132)
		tick(20)
		check(game.timer==0,"invalid diagonal")
		drag(i,0,0)
		drag(i,2,-93)
		tick(12)
		check(game.timer>0 and game.punch==0,"short jab")
		touch(i,false)
		tick(40)
		check(game.rival==100 and game.timer==0,"lift before impact")
	game.reset_bout()
	ready_pair()
	drag(1,140,0)
	tick(10)
	drag(0,141,0)
	tick(180)
	check(game.guard and game.hp==100 and game.rival==100,"hold block")
	drag(1,0,0)
	drag(0,0,0)
	check(not game.guard and game.spent==[false,false],"both hands rearm after guard")
	check(game.opening>0 and game.stamina<100,"block opens briefly and costs stamina")
	for i in 2:
		game.reset_bout()
		ready_pair()
		game.swing=i
		game.wind=0.3
		tick(32,3 if i==0 else -3)
		check(game.hp==100 and game.opening>1.2,"correct directional slip")
		drag(i,0,-150)
		tick(15)
		check(game.stars==1 and game.rival==89,"early counter earns bolt")
		drag(i,0,0)
		tick(15)
		stroke(1-i,2)
		tick(25)
		check(game.rival==49 and game.stars==0 and game.combo==2,"alternating bolt uppercut")
		game.reset_bout()
		ready_pair()
		game.swing=i
		game.wind=0.3
		tick(32,-3 if i==0 else 3)
		check(game.hp<100 and game.opening==0,"wrong direction punished")
	game.reset_bout()
	ready_pair()
	tick(190,3)
	check(game.hp==91,"parked tilt fails")
	game.reset_bout()
	ready_pair()
	drag(0,0,-150)
	tick(20)
	check(game.rival==95 and game.stamina==95,"first jab lands at normal stamina cost")
	drag(0,0,0)
	tick(10)
	drag(0,130,0)
	tick(40)
	check(game.rival==90,"body hook lands after jab")
	game.reset_bout()
	ready_pair()
	stroke(0,3)
	tick(20)
	check(game.rival==95,"body hook under high guard")
	game.reset_bout()
	ready_pair()
	game.wind=0.5
	game.swing=3
	stroke(0,0)
	tick(58)
	check(game.rival==89 and game.hp==100 and game.stars==1,"gold intercept cancels smash")
	game.reset_bout()
	ready_pair()
	game.swing=2
	game.wind=0.21
	drag(0,115,0)
	drag(1,115,0)
	tick(23)
	check(game.hp==86,"hook bypasses guard")
	game.stage=1
	game.reset_bout()
	ready_pair()
	game.wind=0.3
	tick(32,-3)
	check(game.hp==100 and game.rush and game.opening==0,"rush first evasion gives no opening")
	tick(14)
	check(game.swing==1 and game.side()==-1,"rush changes sides")
	game.swing=4
	game.wind=0.21
	tick(24)
	check(game.hp==100 and game.opening==0,"feint harmless")
	game.stage=0
	game.reset_bout()
	ready_pair()
	game.stamina=5
	stroke(0,0)
	tick(35)
	drag(0,0,0)
	stroke(0,1)
	check(game.tired and game.timer==0,"out of stamina")
	tick(140)
	check(not game.tired,"recover breath")
	game.hp=1
	game.wind=0.1
	tick(95)
	check(game.down==0,"knocked down")
	var frozen_count=game.count_time
	touch(0,false)
	tick(100)
	check(game.count_time==frozen_count,"pause during count")
	ready_pair()
	for i in 4:
		drag(0,0,-130)
		drag(0,0,0)
	check(game.rises==1,"same hand cannot get up alone")
	for i in [1,0,1]:
		drag(i,0,-130)
		drag(i,0,0)
		tick(15)
	check(game.down==-1 and game.hp>0 and game.downs[0]==1,"alternating recovery")
	game.clock=0.1
	tick(50)
	check(game.rest>0,"round break")
	tick(300)
	check(game.round_no==2 and game.round_downs==[0,0],"new round")
	game.round_no=3
	game.points=[72,63]
	game.clock=0.1
	tick(20)
	check(game.finish=="DECISION" and game.result=="VICTORY","points win")
	game.result=""
	game.reset_bout()
	ready_pair()
	game.round_downs[0]=2
	game.knockdown(0)
	tick(102)
	check(game.result=="KNOCKOUT" and game.finish.ends_with("TKO"),"three downs ends round")
	game.reset_bout()
	ready_pair()
	tick(4000)
	check(game.result=="KNOCKOUT" and game.finish.begins_with("TEN"),"idle loss")
	var button=Vector2(game.width/2,535)
	touch(4,true,false,button)
	check(game.result=="" and game.hp==100 and not game.active,"retry")
	for stage in 4:
		ready_pair()
		var next_hand=0
		var returns=0
		for n in 12000:
			if game.result!="":
				break
			if returns>0:
				returns-=1
				if returns==0:
					drag(0,0,0)
					drag(1,0,0)
			var accel=-3*game.side() if game.wind>0 and game.wind<0.26 else 0
			if game.opening>0.33 and game.timer<=0 and game.down<0:
				stroke(next_hand,2 if game.stars>0 else 0)
				next_hand=1-next_hand
				returns=10
			tick(1,accel)
		print("Bout ",stage+1," ",game.result," HP ",game.hp," downs ",game.downs," finish ",game.finish)
		check(game.stage==stage and game.result==("CHAMPION" if stage==3 else "VICTORY"),"ladder %s"%stage)
		touch(4,true,false,button)
	check(game.stage==0 and not game.active and game.rival==100,"replay")
	game.reset_bout()
	ready_pair()
	# A blind rapid jab loop used to beat the entire ladder.
	for n in 105:
		if game.down>=0:
			break
		var i=n%2
		drag(i,0,-155)
		tick(15)
		drag(i,0,0)
		tick(16)
	check(game.down==0 and game.downs[1]==0,"blind jab spam loses the first exchange")
	game.reset_bout()
	ready_pair()
	game.wind=0.28
	game.stars=3
	tick(30,3)
	stroke(0,0)
	tick(14)
	check(game.stars==3,"counter charge capped at three")
	game.reset_bout()
	ready_pair()
	game.wind=0.31
	tick(35,3)
	var frozen_opening=game.opening
	var frozen_clock=game.clock
	touch(1,false)
	tick(200)
	check(game.clock==frozen_clock and game.opening==frozen_opening,"pause freezes open guard and round clock")
	game.reset_bout()
	ready_pair()
	game.round_no=3
	game.clock=0.08
	tick(10)
	check(game.result=="DRAW","tie offers rematch")
	touch(4,true,false,button)
	check(game.stage==0 and game.round_no==1 and game.result=="","draw resets same opponent")
	# Use the first real occurrence of every move in its fighter's sequence.
	# The timing oracle deliberately does not read the game's damage table.
	for fps in [30,60,120]:
		for scenario in [[0,0,9],[0,2,14],[0,3,21],[3,0,0],[1,0,12],[3,2,25]]:
			for defense in ["none","guard","slip","early"]:
				game.result=""
				game.stage=scenario[0]
				game.reset_bout()
				ready_pair()
				game.swing=scenario[1]
				game.start_move(0.08)
				var cue_seen=false
				var tapped=false
				var step_seconds=1.0/fps
				var limit=fps*3
				while game.wind>0 and limit>0:
					limit-=1
					if game.wind<=0.43 and defense=="guard" and not tapped:
						drag(0,116,0)
						drag(1,116,0)
						tapped=true
					if game.jab_signal():
						cue_seen=true
					var accel=-3*game.side() if (defense=="slip" and game.wind<=0.39) or (defense=="early" and game.wind<=game.warning_time()) else 0
					game.step(step_seconds,accel)
				var expected=scenario[2]
				if defense in ["slip","early"] or (defense=="guard" and scenario[2] in [9,12]):
					expected=0
				var case_label="%d fps move %d %s"%[fps,game.kind(),defense]
				check(limit>0 and game.hp==100-expected,case_label+" contact")
				check(cue_seen==(game.kind()==game.SMASH),case_label+" intercept signal")
				var after=game.hp
				game.step(step_seconds,0.0)
				check(game.hp==after,case_label+" no duplicate damage")
	game.result=""
	game.stage=0
	game.reset_bout()
	print(count," checks, ",failed," failures")
	for sound in game.effects:
		sound.stop()
	await create_timer(0.35).timeout
	quit(int(failed>0))
