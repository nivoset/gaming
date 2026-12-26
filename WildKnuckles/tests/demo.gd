extends SceneTree
var g
var frame=0
var until_return=0
var hand=0
func _initialize():
	start.call_deferred()
func start():
	g=load("res://Ring.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.layout()
func move(i,x,y):
	var e=InputEventScreenDrag.new()
	e.index=i
	e.position=Vector2(190+x if i==0 else 1090-x,525+y)
	root.push_input(e,true)
func _process(_d):
	if not g: return false
	frame+=1
	if frame==34:
		for i in 2:
			var e=InputEventScreenTouch.new()
			e.index=i
			e.position=Vector2(190 if i==0 else 1090,525)
			e.pressed=true
			root.push_input(e,true)
	var tilt=0.0
	if g.down==-1 and g.active:
		if until_return>0:
			until_return-=1
			if until_return==0:
				move(0,0,0)
				move(1,0,0)
		if g.wind>0 and g.wind<0.34:
			tilt=-3.0*g.side()
		if g.opening>0.32 and g.timer<=0 and until_return==0:
			if g.stars>0:
				move(hand,12,54)
				move(hand,84,33)
				move(hand,98,-136)
			elif g.combo==0:
				move(hand,0,-134)
			else:
				move(hand,125,-140)
			until_return=6
			hand=1-hand
	g.step(1.0/30,tilt)
	g.queue_redraw()
	return frame>=425
