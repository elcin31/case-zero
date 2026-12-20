extends RefCounted
signal changed(event)
var s = {"version":1,"chapter":0,"time":1200,"district":0,"room":0,"x":0.0,"z":3.0,"yaw":0.0,"cash":160,"rep":0,"ledger":[],"cases":{},"npcs":{},"flags":{},"items":[],"skills":[0,0,0,0,0,0,0],"points":1,"active":"c0","seed":1,"ending":""}

const City = preload("res://core/city.gd")
func _init():
	for i in 120: s.npcs[str(i)] = City.resident(i)
func weather():
	return [1,2,0,3,1,0,4][int((s.time-1200)/180)%7]
func present():
	var ids = []
	var focus = witness()
	for p in s.npcs.values():
		var id = int(p.id)
		var dest = City.destination(p,s.time,weather() in [1,3,4])
		var walking = int(s.time+p.id*7)%60<17
		if id==focus:
			dest = int(p.work)
			walking = false
		if (walking and s.room<0 and int(dest/14)==s.district) or (not walking and dest==s.room):
			ids.append(id)
	return ids
func witness():
	return 4
