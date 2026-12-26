extends SceneTree
# Four separate excerpts. Inputs go through the viewport; only bout selection
# and initial sequence offset are staged. Clock and damage run normally.
var g
var frame=0
var return_at=0
var hand=0
var blocking=false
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
	e.position=Vector2(185+x if i==0 else 1095-x,538+y)*g.scale.x
	root.push_input(e,true)
func strike(k):
	match k:
		0: move(hand,0,-137)
		1: move(hand,120,-142)
		2:
			move(hand,5,62)
			move(hand,91,39)
			move(hand,95,-143)
	hand=1-hand
	return_at=frame+6
func _process(_dt):
	if not g: return false
	var f=frame%186
	if f==0:
		g.result=""
		g.stage=frame/186
		g.reset_bout()
		g.swing=[0,0,0,0][g.stage]
		g.start_move(0.54)
		blocking=false
		return_at=0
		hand=0
	if f==10:
		for i in 2:
			var e=InputEventScreenTouch.new()
			e.index=i
			e.position=Vector2(185 if i==0 else 1095,538)*g.scale.x
			e.pressed=true
			root.push_input(e,true)
	var tilt=0.0
	if g.active and g.down==-1:
		if frame==return_at or (blocking and g.wind<0):
			move(0,0,0)
			move(1,0,0)
			blocking=false
		if g.stage==2 and g.jab_signal() and g.swing==0:
			strike(0)
		elif g.wind>0 and g.wind<0.29 and g.kind()!=g.FEINT:
			if g.stage==0 and g.swing==0:
				move(0,110,0)
				move(1,110,0)
				blocking=true
			elif g.stage!=3 or g.swing!=1:
				tilt=-3.1*g.side()
		if g.opening>0.34 and g.timer<=0 and frame>=return_at and not blocking:
			strike(2 if g.stars>0 else (0 if g.combo==0 else 1))
	g.step(1.0/30,tilt)
	g.queue_redraw()
	frame+=1
	return frame>=744
