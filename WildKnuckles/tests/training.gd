extends "res://tests/play.gd"
# A continuous recording of viewport events from the bag into round one.
var frame=0
var original
func run():
	game=load("res://Ring.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.layout()
	original=game

func _process(_dt):
	if not original:
		return false
	var btn=Vector2(game.width*.5,380)
	match frame:
		15:
			touch(4,true,false,btn)
			game=original.gym
			game.set_process(false)
			touch(4,false,false,btn)
		30,210:
			touch(0,true)
			touch(1,true)
		51,224: drag(0,2,-104)
		55,78,110,144,176,229,240,275,296:
			drag(0,0,0)
			drag(1,0,0)
		73,234: drag(1,101,-138)
		99,284: drag(0,10,56)
		101,286: drag(0,86,34)
		103,288: drag(0,91,-125)
		133: drag(1,124,0)
		159,261:
			drag(0,114,0)
			drag(1,114,0)
		183:
			touch(0,false)
			touch(1,false)
		197:
			touch(4,true,false,btn)
			game=original
			game.set_process(false)
			touch(4,false,false,btn)
	game.step(1.0/30,0)
	game.queue_redraw()
	if frame in [179,250,280,306]:
		print(frame," hits ",game.bag_hits," rival ",game.rival," health ",game.hp," caption ",game.caption)
	frame+=1
	return frame>=320
