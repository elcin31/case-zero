extends Control
const City = preload("res://core/city.gd")
var sim
func _draw():
	var c = size/2
	draw_circle(c,74,Color("121c22",.94))
	draw_arc(c,74,0,TAU,60,Color("d8b57d"),3,true)
	if sim.s.room<0:
		draw_line(c-Vector2(0,70),c+Vector2(0,70),Color("35444d"),27)
		for i in 10:
			var p = City.door(i)
			var pos = c+Vector2(p.x*3.6,(p.z-sim.s.z)*2.1)
			if pos.distance_to(c)<64:
				draw_rect(Rect2(pos-Vector2(5,5),Vector2(10,10)),Color("e2be79" if i+14*sim.s.district in [sim.file()[2],sim.file()[3]] else "697878"))
	else:
		draw_rect(Rect2(c-Vector2(49,49),Vector2(98,98)),Color("8c8774"),false,2)
	var origin = c+Vector2(sim.s.x*3.6,0) if sim.s.room<0 else c+Vector2(sim.s.x,sim.s.z)*8
	var arr = PackedVector2Array()
	for p in [Vector2(0,-12),Vector2(-8,9),Vector2(0,6),Vector2(8,9)]: arr.append(origin+p.rotated(-sim.s.yaw))
	draw_colored_polygon(arr,Color("ffc455"))
