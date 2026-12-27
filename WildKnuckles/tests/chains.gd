extends "res://tests/play.gd"

func run():
	if DisplayServer.get_name()=="headless":
		root.size=Vector2i(1280,720)
	game=load("res://Ring.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.layout()
	for i in 2:
		for fps in [30,60,120]:
			game.practice=true
			game.reset_bout()
			ready_pair()
			var before=game.bag_hits
			# A continuous swipe over several punch thresholds is still one hit.
			for n in range(1,21):
				drag(i,0,-10*n)
				game.step(1.0/fps,0)
			for n in int(fps*.15):
				drag(i,n%3,-200+n%2)
				game.step(1.0/fps,0)
			check(game.home[i].distance_to(game.pos[i])<6,"anchor follows endpoint despite jitter")
			drag(i,0,-300)
			tick(40)
			check(game.bag_hits==before+2 and game.punch==0,"two jabs without reset")
			drag(i,110,-400)
			tick(50)
			check(game.bag_hits==before+3 and game.punch==1,"cross from second jab")
			drag(i,122,-345)
			drag(i,181,-357)
			drag(i,193,-498)
			tick(60)
			check(game.bag_hits==before+4 and game.punch==2,"uppercut from cross")
			drag(i,303,-498)
			tick(70)
			check(game.bag_hits==before+5 and game.punch==3,"hook from uppercut")
			drag(i,405,-498)
			drag(1-i,110,0)
			tick(40)
			check(game.guard and game.bag_hits==before+5,"block from uneven heights")
			drag(i,303,-498)
			drag(1-i,0,0)
			drag(i,220,-100)
			tick(15)
			drag(i,220,-210)
			tick(50)
			check(game.bag_hits==before+6 and game.punch==0,"reposition near top")
			drag(i,220,45)
			drag(i,220,-50)
			tick(40)
			check(game.bag_hits==before+7 and game.punch==0,"down and immediately up")
	game.practice=false
	game.reset_bout()
	ready_pair()
	game.wind=-.35
	game.open_guard(1.7)
	drag(0,0,-110)
	tick(16)
	drag(0,0,-220)
	check(game.pending==[0,0],"same hand buffers")
	tick(35)
	drag(1,90,-110)
	tick(40)
	drag(0,105,-324)
	tick(45)
	check(game.rival<60 and game.hand==0 and game.punch==1,"live four-punch chain")
	print(count," chain checks, ",failed," failures")
	for sound in game.effects:
		sound.stop()
	await create_timer(.25).timeout
	quit(int(failed>0))
