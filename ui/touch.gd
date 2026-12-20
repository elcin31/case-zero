extends Control
var world
var left = -1
var right = -1
var base = Vector2.ZERO
var touch_map = {}
func _gui_input(event):
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x<size.x*.37 and left==-1:
				left = event.index
				base = event.position
			else:
				touch_map[event.index]=event.position
		else:
			touch_map.erase(event.index)
			if event.index==left:
				left=-1
				world.motion=Vector2.ZERO
				world.running=false
		queue_redraw()
	elif event is InputEventScreenDrag:
		if event.index==left:
			var move = event.position-base
			world.motion = (move/68).limit_length()
			world.running = move.length()>91
			queue_redraw()
		elif touch_map.has(event.index):
			if touch_map.size()==1:
				world.sim.s.yaw -= event.relative.x*.006
				world.tilt = clampf(world.tilt+event.relative.y*.004,-.08,.91)
			else:
				for id in touch_map:
					if id!=event.index:
						var p = touch_map[id]
						world.zoom = clampf(world.zoom+(p.distance_to(touch_map[event.index])-p.distance_to(event.position))*.012,1.8,6.6)
						break
			touch_map[event.index]=event.position
func _draw():
	var center = base if left>=0 else Vector2(146,size.y-144)
	draw_circle(center,86,Color("111a20",.43))
	draw_arc(center,86,0,TAU,60,Color("ae945d"),2,true)
	draw_circle(center+world.motion*63,32,Color("c6aa81",.75))
