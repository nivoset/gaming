extends "res://tests/play.gd"
func run():
	if DisplayServer.get_name()=="headless":
		root.size=Vector2i(1280,720)
	game=load("res://Ring.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.layout()
	for i in 2:
		for k in 4:
			game.reset_bout()
			ready_pair()
			stroke(i,k)
			drag(i,0,0)
			tick(30)
			print("opening ",i," ",game.MOVES[k]," damage ",100-game.rival," ",game.caption)
			check(game.rival<100,"ordinary attack from bell")
	game.reset_bout()
	ready_pair()
	drag(0,4,-92)
	tick(3)
	drag(0,2,-10)
	tick(21)
	print("quick jab damage ",100-game.rival)
	check(game.rival<100,"short swipe without dwell")
	game.reset_bout()
	ready_pair()
	stroke(0,0)
	drag(0,0,0)
	tick(21)
	stroke(1,1)
	drag(1,0,0)
	tick(42)
	print("quick one two ",100-game.rival," last hand ",game.hand)
	check(game.hand==1 and game.rival<90,"one two")
	game.reset_bout()
	ready_pair()
	for i in 2:
		stroke(0,0)
		drag(0,0,0)
		tick(33)
	check(game.rival==95 and game.caption.begins_with("BLOCKED"),"repeat hand covered")
	game.reset_bout()
	ready_pair()
	stroke(0,0)
	tick(22)
	stroke(1,1)
	check(game.pending.size()==2,"follow up buffered")
	touch(0,false)
	touch(1,false)
	check(game.pending.is_empty(),"pause clears queue")
	var original=game
	var hp_before=game.rival
	var clock_before=game.clock
	var btn=Vector2(game.width/2,383)
	touch(5,true,false,btn)
	await process_frame
	game=original.gym
	if game==null:
		printerr("Practice failed to open")
		quit(1)
		return
	game.set_process(false)
	game.layout()
	touch(5,false,false,btn)
	check(game.practice and not original.visible,"bag loaded")
	ready_pair()
	var total=0
	for i in 2:
		for k in 4:
			stroke(i,k)
			drag(i,0,0)
			tick(24)
			total+=game.POWER[k]
			check(game.hand==i and game.punch==k and game.bag_force==total,"bag hit %d %d"%[i,k])
			if i==0 and k==0:
				await capture("bag")
			tick(45)
	check(game.bag_hits==8 and game.hp==100 and game.stamina==100 and game.clock==60,"no damage or fatigue")
	drag(0,110,0)
	drag(1,110,0)
	tick(50)
	check(game.guard and game.bag_hits==8,"block does not punch")
	drag(0,0,0)
	drag(1,0,0)
	drag(0,108,4)
	tick(4)
	drag(0,43,1)
	tick(45)
	check(game.punch==3 and game.bag_hits==9,"quick hook")
	for fps in [30,60,120]:
		var before=game.bag_hits
		for i in 2:
			for k in 4:
				for j in range(1,9):
					var v=Vector2(3,-103)
					if k==1: v=Vector2(91,-116)
					if k==2: v=Vector2(12,57) if j<4 else Vector2(84,-(j-4)*30)
					if k==3: v=Vector2(119,6)
					if k!=2: v*=j/8.0
					drag(i,v.x,v.y)
					game.step(1.0/fps,0)
				drag(i,0,0)
				for j in int(fps*.70):
					game.step(1.0/fps,0)
				before+=1
				check(game.bag_hits==before and game.punch==k,"sampled %d fps hand %d move %d"%[fps,i,k])
	check(game.clock==60 and game.stamina==100,"endless practice")
	touch(0,false)
	touch(1,false)
	touch(4,true,false,btn)
	await process_frame
	game=original
	game.set_process(false)
	touch(4,false,false,btn)
	check(game.visible and not game.active and game.gym==null and game.clock==clock_before and game.rival==hp_before,"return to preserved fight")
	ready_pair()
	tick(35)
	stroke(1,1)
	drag(1,0,0)
	tick(23)
	check(game.rival<hp_before,"real fight after practice")
	await capture("fight")
	print(count," checks, ",failed," failures")
	for sound in game.effects:
		sound.stop()
	await create_timer(.38).timeout
	quit(int(failed>0))

func capture(title):
	if DisplayServer.get_name()=="headless":
		return
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../WildKnuckles-v8-"+title+".png"))
