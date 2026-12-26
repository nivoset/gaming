extends SceneTree
# Slow motion glove inspection. Stage each attack at half speed.
var g
var frame=0
func _initialize():
	start.call_deferred()
func start():
	g=load("res://Ring.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.layout()
	g.reset_bout()
	g.active=true
	g.ids=[0,1]
	g.pos=[Vector2(185,542),Vector2(g.width-185,542)]
	g.home=g.pos.duplicate()
	g.bare=true
	g.wind=1.6
func _process(_dt):
	if not g: return false
	var f=frame%36
	var row=floori(frame/36.0)
	g.pose_time+=1.0/60
	g.elapsed+=1.0/60
	g.guard_pose=smoothstep(4,14,f)*(1-smoothstep(22,34,f)) if row==0 else 0.0
	g.hand=row%2
	g.punch=[0,0,1,2,3,0,3,1,2][row]
	g.timer=g.LENGTH[g.punch]*(1-clampf((f-3)/29.0,0,1)) if row>0 else 0.0
	g.opening=1
	g.window=1
	g.queue_redraw()
	frame+=1
	return frame>323
