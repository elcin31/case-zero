extends Node3D
const City = preload("res://core/city.gd")
const Actor = preload("res://art/actor.gd")
const Sector = preload("res://art/sector.gd")
var sim
var sector
var hero = Actor.new()
var camera = Camera3D.new()
var sun = DirectionalLight3D.new()
var sky = Environment.new()
var torch = SpotLight3D.new()
var precipitation = CPUParticles3D.new()
var actors = {}
var zoom = 4.1
var tilt = .25
var motion = Vector2.ZERO
var running = false
var clock = 0.
var paused = true
var menu = true
var nearby = []
var hero_speed = 0.
var quality = 1
var mood = -1
func setup(model):
	sim = model
	add_child(camera)
	add_child(hero)
	hero.dress(-1)
	add_child(sun)
	sun.rotation = Vector3(-.84,-.63,0)
	sky.background_mode = Environment.BG_COLOR
	sky.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color = Color("99b8d5")
	sky.fog_enabled = true
	sky.fog_light_color = Color("223c51")
	camera.environment = sky
	camera.near = .06
	add_child(torch)
	torch.spot_range = 13
	torch.spot_angle = 24
	torch.light_energy = 5
	torch.visible = false
	add_child(precipitation)
	precipitation.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	precipitation.emission_box_extents = Vector3(9,5,9)
	precipitation.direction = Vector3(.1,-1,0)
	precipitation.spread = 4
	precipitation.lifetime = .95
	precipitation.mesh = BoxMesh.new()
	precipitation.mesh.material = StandardMaterial3D.new()
	precipitation.mesh.material.albedo_color = Color("829eb6")
	precipitation.preprocess = .6
func rebuild():
	if sector:
		remove_child(sector)
		sector.queue_free()
	actors.clear()
	sector = Sector.new()
	add_child(sector)
	var s = sim.s
	sector.build(0 if menu else int(s.district),-1 if menu else int(s.room))
	hero.visible = not menu
	hero.position = Vector3(s.x,0,s.z)
	hero.rotation.y = s.yaw
	mood = -1
	motion = Vector2.ZERO
	hero_speed = 0.
	refresh()
	view()
func refresh():
	var s = sim.s
	var outside = menu or s.room<0
	var weather = 1 if menu else sim.weather()
	var day = not menu and int(s.time/60)%24 in range(7,18)
	var filter = weather+10*quality+int(day)*100+int(s.flags.has("dark"))*1000
	if mood!=filter:
		mood = filter
		precipitation.visible = outside and weather in [1,3,4] and quality>0
		precipitation.amount = [8,510,970,1650][quality]
		precipitation.initial_velocity_min = 2 if weather==4 else 13
		precipitation.initial_velocity_max = 3 if weather==4 else 17
		precipitation.mesh.size = Vector3(.029,.029,.029) if weather==4 else Vector3(.012,.28,.012)
		sky.fog_enabled = outside
		sky.fog_density = .044 if weather==2 else .019
		sky.fog_light_color = Color("8398a4" if day else "183041")
		sky.background_color = sky.fog_light_color
		sky.ambient_light_energy = 1. if day else .55
		sun.light_energy = (1.04 if day else .28) if outside else .16
		sun.shadow_enabled = quality>=2 and outside
		camera.far = [35.,58.,80.,115.][quality]
	var pos = Vector3(1,0,6) if menu else hero.position
	if sector.road_mat:
		sector.road_mat.set_shader_parameter("daylight",float(day))
		sector.road_mat.set_shader_parameter("wetness",float(quality>0)*(.36 if weather==0 else 1.))
	for halo in sector.halos:
		halo.visible = quality>0 and halo.position.distance_to(pos)<26 and (not day if outside else not s.flags.has("dark"))
	for bulb in sector.lanterns:
		bulb.visible = (not day and bulb.position.distance_to(pos)<[7,12,17,22][quality]) if outside else not s.flags.has("dark")
	for sign_node in sector.signs: sign_node.visible = sign_node.position.distance_to(pos)<30
	if menu: return
	var wanted = sim.present()
	for id in actors.keys():
		if not id in wanted:
			actors[id].queue_free()
			actors.erase(id)
	for id in wanted:
		if actors.has(id): continue
		var person = Actor.new()
		person.dress(id)
		sector.add_child(person)
		actors[id] = person
		person.position = route(id,0)
	identify()
func route(id,offset):
	var k = clock+offset+id*13.7
	if sim.s.room>=0:
		if id==sim.witness(): return Vector3(2.1+.63*sin(k*.6),0,-.12)
		return Vector3(2.7*sin(k*.38),0,1.5+(id%3)*.65)
	return Vector3((-1 if id%2 else 1)*(4.86+.44*(id%2)),0,asin(sin(k*.045))*27)
func identify():
	var best = 2.13
	nearby = []
	for p in sector.spots:
		var dist = hero.position.distance_to(p[0])
		if dist<best:
			best = dist
			nearby = p
	if sim.s.room<0 and nearby: return
	for id in actors:
		var dist = hero.position.distance_to(actors[id].position)+.36
		if dist<best:
			best = dist
			nearby = [actors[id].position,6,id]
func free_at(p,r):
	if sim.s.room>=0:
		if abs(p.x)>5.85-r or abs(p.z)>5.85-r: return false
	elif abs(p.x)>6.49-r or abs(p.z)>49: return false
	for rect in sector.solids:
		if rect.grow(r).has_point(Vector2(p.x,p.z)): return false
	return true
func move_hero(dt):
	var s = sim.s
	var stick = (motion+Input.get_vector("ui_left","ui_right","ui_up","ui_down")).limit_length()
	var velocity = Vector3(stick.x,0,stick.y).rotated(Vector3.UP,s.yaw)*(5.7 if running else 2.81)
	hero_speed = velocity.length()
	if hero_speed>.02:
		hero.rotation.y = lerp_angle(hero.rotation.y,atan2(-velocity.x,-velocity.z),minf(dt*12,1))
		for axis in [0,2]:
			var p = hero.position
			p[axis] += velocity[axis]*dt
			if free_at(p,.32): hero.position = p
		s.x = hero.position.x
		s.z = hero.position.z
	hero.animate(dt,hero_speed)
func view():
	if menu:
		camera.position = Vector3(.4+.37*sin(clock*.2),1.68,6.1)
		camera.look_at(Vector3(4.37,2.2,-4))
	else:
		var interior = sim.s.room>=0
		var a = tilt+(.25 if interior else 0.)
		var target = Vector3(sim.s.x,1.45,sim.s.z)
		var behind = Vector3(0,sin(a),cos(a)).rotated(Vector3.UP,sim.s.yaw)
		var dist = .0
		while dist<zoom and free_at(target+behind*(dist+.13),.125) and (not interior or target.y+behind.y*dist<3.86):
			dist += .13
		hero.visible = dist>1.17
		camera.position = target+behind*maxf(dist,.1)
		camera.look_at(target+Vector3(0,.18,0)-behind*.87)
		torch.transform = camera.transform
		torch.position = target-behind*.42
	precipitation.position = camera.position+Vector3.UP*5
func step(dt):
	if paused and not menu: return
	clock += dt
	if not menu:
		move_hero(dt)
		for id in actors:
			var person = actors[id]
			var far = person.position.distance_to(hero.position)
			if far>30 and Engine.get_process_frames()%12!=0: continue
			person.visible = far<34
			var p = route(id,0)
			var delta = route(id,.2)-p
			person.position = p
			person.rotation.y = lerp_angle(person.rotation.y,atan2(-delta.x,-delta.z),minf(1,dt*6))
			if far<20: person.animate(dt,delta.length()*5)
		identify()
	view()
