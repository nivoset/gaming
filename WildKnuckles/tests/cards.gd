extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var g=load("res://Circuit.tscn").instantiate()
	g.save_path="user://mock_story.cfg"
	root.add_child(g)
	g.set_process(false)
	g.layout()
	for i in 5:
		g.stage=mini(3,i)
		g.cleared=i
		g.show_card(i==4)
		g.page_time=1
		g.queue_redraw()
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../card%d.png"%i))
	quit()
