extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var g=load("res://Ring.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.layout()
	g.bare=true
	var failed=0
	var samples=0
	var longest=0.0
	for row in 10:
		g.reset_bout()
		g.active=true
		g.ids=[0,1]
		g.pos=[Vector2(185,542),Vector2(g.width-185,542)]
		g.home=g.pos.duplicate()
		g.wind=1.6
		g.hand=row%2
		g.opening=1
		g.window=1
		g.punch=mini(row/2,3)
		g.guard_pose=1.0 if row==9 else 0.0
		for frame in (23 if row<8 else 1):
			g.pose_time+=.01667
			g.timer=g.LENGTH[g.punch]*(1-frame/22.0) if row<8 else 0.0
			g.queue_redraw()
			await RenderingServer.frame_post_draw
			if frame==10 or row>=8:
				root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../wrist%d.png"%row))
			for i in 4:
				var axes=g.rig.axes[i]
				var node=g.rig.hands[i]
				var seam=node.transform*Vector3(0,-1.08,0)
				if not node.transform.is_finite() or axes[0].dot(axes[1])<.9999 or seam.distance_to(axes[2])>.01:
					failed+=1
				if i<2 and seam.distance_to(g.rig.arms[i].position)>.01:
					failed+=1
				if i<2:
					var forearm=g.rig.arms[i]
					var span=forearm.basis.y
					var unit=node.basis.y.length()
					var ratio=Vector2(span.x,span.y).length()/unit
					longest=maxf(longest,ratio)
					if absf(span.length()/unit-1.86)>.001 or (seam-span).distance_to(g.rig.biceps[i].position)>.01:
						failed+=1
					if row<4 and i==g.hand and frame==10 and ratio>1.30:
						failed+=1
				if (node.basis.determinant()>0)!=(i in [0,3]):
					failed+=1
				samples+=1
	print("Longest projected forearm in glove units ",longest)
	print(samples," wrist poses, ",failed," failures")
	quit(int(failed>0))
