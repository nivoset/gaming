extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var g = load("res://Ring.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.layout()
	for i in 4:
		g.stage=i
		g.reset_bout()
		g.active=i!=0
		if i==1:
			g.hp=73
			g.rival=48
		if g.active:
			g.ids=[0,1]
			g.pos=[Vector2(185,542),Vector2(g.width-185,542)]
			g.home=g.pos.duplicate()
		g.elapsed=1.3*i
		g.wind=[1.8,0.38,0.47,-0.58][i]
		if i==3:
			g.open_guard(1.4)
			g.opening=0.92
			g.stars=1
			g.combo=2
			g.recoil=0.21
			g.impact_at=Vector2(605,277)
			g.timer=0.20
			g.punch=1
			g.hand=1
			g.feedback("CROSS!")
		g.queue_redraw()
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../bout%d.png")%i)
	quit()
