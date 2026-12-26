extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var g = load("res://Ring.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.layout()
	g.bare=true
	var errors=0
	var n=0
	for row in 6:
		g.stage=[0,1,2,3,3,1][row]
		g.reset_bout()
		g.active=true
		g.ids=[0,1]
		g.pos=[Vector2(185,542),Vector2(g.width-185,542)]
		g.home=g.pos.duplicate()
		g.swing=[0,3,0,0,2,0][row]
		g.start_move(0.2)
		var duration=g.wind
		var seq=[duration,g.tell_time()*0.57,g.release_time(),g.release_time()*0.5,0.0,-0.11]
		var j=0
		for k in 68:
			g.queue_redraw()
			await RenderingServer.frame_post_draw
			if g.wind<=seq[j]+0.001:
				var img=root.get_texture().get_image()
				img.save_png(ProjectSettings.globalize_path("res://../pose%d_%d.png"%[row,j]))
				var q=g.trace
				print(row," ",g.kind()," ",j," ",snapped(g.wind,0.01)," ",q.fist," ",q.elbow," ",q.bones)
				if j==4 and g.kind()!=g.FEINT and q.fist.distance_to(Vector2(g.width/2,341))>44:
					errors+=1
				if j==4 and g.kind()==g.FEINT and q.reach>0:
					errors+=1
				j+=1
				if j==seq.size(): break
			for bone in 2:
				if abs(g.trace.bones[bone]-[150,195][bone])>0.2: errors+=1
			n+=1
			g.step(1.0/30,0.0)
		if j!=6: errors+=1
	print("Pose frames ",n," errors ",errors)
	quit(1 if errors else 0)
