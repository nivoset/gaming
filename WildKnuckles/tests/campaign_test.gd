extends "res://tests/play.gd"

var path="user://circuit-test-%d.cfg"%Time.get_ticks_usec()
func boot():
	if game:
		game.free()
	game=load("res://Circuit.tscn").instantiate()
	game.save_path=path
	root.add_child(game)
	game.set_process(false)
	game.layout()

func tap(p):
	touch(7,true,false,p)
	touch(7,false,false,p)

# React only once the directional prompt or the counter bar is visible.
func box(reaction,fps,spam=false):
	ready_pair()
	var dt=1.0/fps
	var cue=0.0
	var attack=0.0
	var tilt=0.0
	var hand=0
	var cooldown=0.0
	var phase=0
	for frame in range(fps*300):
		if game.result!="":
			break
		var live=game.down<0 and game.rest<=0
		if live:
			phase=maxi(phase,game.stance())
		var warning=live and game.wind>0 and game.wind<=game.warning_time() and game.kind()!=game.FEINT
		cue=cue+dt if warning else 0.0
		tilt=move_toward(tilt,-3.0*game.side() if not spam and cue>=reaction else 0.0,dt*40)
		attack=attack+dt if live and game.opening>0 else 0.0
		cooldown-=dt
		if cooldown<=.17:
			drag(hand,0,0)
		var rise=game.down==0 and game.count_time>.65
		if cooldown<=0 and (rise or (live and game.timer<=0 and (spam or attack>=reaction))):
			hand=1-hand
			stroke(hand,2 if not spam and game.stars>0 and not rise else 0)
			cooldown=.29
		game.step(dt,tilt)
	print(game.NAMES[game.stage]," ",reaction,"s @",fps," spam=",spam," ",game.result," ",game.finish," hp=",game.hp," downs=",game.downs," phase=",phase+1," R",game.round_no)
	check(game.result!="","finished")
	if game.stage==3 and game.result=="CHAMPION":
		check(phase==2,"reached final form")
	return game.result in ["VICTORY","CHAMPION"]

func run():
	if DisplayServer.get_name()=="headless":
		root.size=Vector2i(1280,720)
	boot()
	check(game.stage==0 and game.card,"fresh")
	tap(game.slot(3).get_center())
	check(game.stage==0 and game.locked_note>0,"locked")
	tap(game.action_box().get_center())
	tap(game.mode_button().get_center())
	check(game.gym!=null,"bag")
	tap(game.mode_button().get_center())
	check(game.gym==null and game.visible,"back")
	game.set_process(false)
	tap(game.map_box().get_center())
	check(game.card,"map")
	for i in 4:
		check(game.stage==i and game.card,"chapter")
		tap(game.action_box().get_center())
		if not box(.26,60):
			quit(1)
			return
		check(game.cleared==i+1 and game.saved,"signature")
		tap(Vector2(game.width/2,535))
		if i==1:
			boot()
	check(game.ending,"ending")
	boot()
	check(game.ending and game.cleared==4,"saved finale")
	tap(game.action_box().get_center())
	check(not game.ending and game.card,"rematches")
	for speed in [.46,.38,.26]:
		for i in 4:
			tap(game.slot(i).get_center())
			tap(game.action_box().get_center())
			var win=box(speed,30 if speed!=.38 else 120)
			if speed==.26 or i==0:
				check(win,"counter strategy")
			if speed==.46 and i==3:
				check(not win,"late response")
			check(game.cleared==4,"retain checkpoint")
			tap(game.map_box().get_center())
	tap(game.action_box().get_center())
	check(not box(.26,60,true),"blind jabs lose")
	tap(Vector2(game.width/2,535))
	check(game.result=="" and game.stage==3 and game.hp==100,"retry")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print(count," campaign checks, failures ",failed)
	quit(int(failed>0))
