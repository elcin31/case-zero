extends "res://art/geometry.gd"
const City = preload("res://core/city.gd")
const metal = "283339"
const oak = "75482d"
const brass = "c0985f"
var lit = preload("res://art/geometry.gd").new()
var spots = []
var lanterns = []
var signs = []
var road_mat
var halo_texture
var halos=[]
var rng = RandomNumberGenerator.new()
func label_at(title,x,y,z,angle,size,col):
	var sign_node = Label3D.new()
	sign_node.text = title
	sign_node.font_size = 60
	sign_node.pixel_size = size
	sign_node.modulate = Color(col)
	sign_node.position = Vector3(x,y,z)
	sign_node.rotation.y = angle
	sign_node.outline_size = 6
	add_child(sign_node)
	signs.append(sign_node)
func lamp(x,y,z,tint,radius,power):
	var bulb = OmniLight3D.new()
	bulb.position = Vector3(x,y,z)
	bulb.light_color = Color(tint)
	bulb.light_energy = power
	bulb.omni_range = radius
	bulb.omni_attenuation = 1.65
	add_child(bulb)
	lanterns.append(bulb)
func build(district,room):
	add_child(lit)
	rng.seed = 1900+room+district*133
	if room>=0: inside(room)
	else: street(district)
	finish()
	lit.finish(true)
func street(district):
	landmark(district)
	road()
	box(0,-.17,0,15,.3,103,"192830")
	for dir in [-1,1]:
		box(dir*5.61,-.064,0,3.55,.128,102,"465159")
		for i in range(-25,26):
			box(dir*3.93,.017,i*2,.24,.065,1.96,"73787a")
			box(dir*5.77,.002,i*2,3.4,.004,.021,"202830")
		for k in range(10):
			var h = rng.randf_range(14,39)
			var x = (k-5)*7.
			box(x,h*.5,dir*59,6.92,h,8,"283640")
			box(x,h,dir*59,4,3,6,metal)
			for j in range(8):
				lit.box(x,h-2-j*1.6,dir*54.9,1,.65,.1,"867051")
	for i in range(-16,17):
		box(0,-.008,i*3,.13,.01,1.25,"cab383")
	for i in 14:
		var id = district*14+i
		var p = City.door(id)
		var side = signf(p.x)
		var z = p.z
		var floors = [3,2,6,3,2,2][district]+rng.randi_range(0,2)
		var brick = Color(["74483e","3e535b","49505a","784c39","5b4841","777366"][district]).darkened(rng.randf()*.32)
		box(side*12,1.65*floors,z,10,3.3*floors,13.66,brick)
		box(side*11.87,3.3*floors,z,10.5,.4,13.92,metal)
		for j in floors:
			box(side*7,3.27*j+.34,z,.4,.3,13.7,"544c47")
			for k in [-5,-2.55,0,2.55,5]:
				if j==0 and k==0: continue
				var y = 1.94+j*3.27
				box(side*6.92,y,z+k,.25,2,1.68,metal)
				var tint = ["13212a","1c3039","fbb873","806649","15202c"][rng.randi()%5]
				lit.box(side*6.772,y,z+k,.04,1.75,1.48,tint)
				box(side*6.73,y,z+k,.08,.08,1.6,metal)
				box(side*6.73,y,z+k,.08,1.8,.07,metal)
				box(side*6.72,y-.99,z+k,.42,.13,1.92,"77655b")
		box(side*6.84,1.36,z,.42,2.73,2,metal)
		box(side*6.58,1.28,z,.14,2.56,1.68,oak)
		box(side*6.49,1.72,z,.045,1.18,1.34,"263134")
		lit.box(side*6.46,1.1,z+.61,.1,.25,.07,brass)
		box(side*6.71,3.05,z,.7,.75,5.75,"171d23")
		label_at(City.sign_at(id),side*6.305,3.06,z,-side*PI/2,.010,"ffda91" if i%3!=1 else "ff5368")
		box(side*6.15,3.57,z,1.94,.18,5.89,metal)
		lit.box(side*5.16,3.57,z,.06,.073,5.73,"ff3653" if i%3==1 else "ffbf61")
		box(side*6.6,4.9,z-6.2,.22,9.8,.22,metal)
		if i<10: spots.append([p,0,id])
		var lx = side*4.29
		taper(lx,2.14,z+4,.22,4.28,.22,metal,.62)
		box(lx-side*.48,4.23,z+4,1.2,.12,.13,metal)
		taper(lx-side,4.07,z+4,.84,.3,.84,metal,.42)
		lit.taper(lx-side,3.83,z+4,.41,.26,.41,"ffde99",1.3)
		lamp(lx-side,3.65,z+4,"ffb65c" if i%3!=1 else "fb3859",7.,5.)
		aura(Vector3(lx-side,3.8,z+4),"ffb154" if i%3!=1 else "ff394f",3.42)
		aura(Vector3(side*5.11,3.53,z),"ff3344" if i%3==1 else "ffc579",2.5)
		if i%2==1:
			for floor_id in range(1,mini(floors,4)):
				var level=floor_id*3.28
				box(side*6.37,level,z+2,1.45,.12,4,metal)
				box(side*5.69,level+1,z+2,.06,.062,4,metal)
				for k in 10: box(side*5.69,level+.5,z+.41*k,.05,1,.05,metal)
				for k in 11: box(side*5.76,level+.306*k,z+.32*k,.9,.064,.34,metal)
		if i%4==2:
			for k in 3: box(side*5.6,.59,z+1.6+k*.15,1.59,.08,.14,oak)
			for k in [-1,1]: box(side*5.6+.58*k,.29,z+1.8,.11,.58,.54,metal)
		if i%3==1: sedan(side*2.52,z-3)
		if district in [1,4]:
			taper(10*side,10,z+3,1.9,21,1.9,"493936",.55)
			for j in 3: lit.box(side*6.49,4.3+j*1.4,z+4,.1,.12,3,brass)
		elif district==5 or i%3==2:
			taper(lx,1.55,z-4,.32,3.1,.32,oak,.5)
			taper(lx,3.42,z-4,2.45,3.2,2.45,"334b39",.37)
		else:
			box(side*5.96,.52,z-4,1.1,1.04,1.8,"354641",true)
			box(side*5.96,1.07,z-4,1.19,.13,1.94,metal)
func sedan(x,z):
	for side in [-1,1]: aura(Vector3(x+side*.61,.71,z+2.42),"ff172c",1.58)
	box(x,.61,z,1.91,.73,4.62,"283847",true)
	taper(x,1.197,z,.0+2.55,.61,3.9,"263039",.76,4)
	box(x,1.51,z,1.44,.093,2.16,"495462")
	for side in [-1,1]:
		for dir in [-1,1]:
			box(x+side*.92,.368,z+dir*1.464,.23,.736,.74,"17171b")
			lit.box(x+side*.61,.71,z+dir*2.315,.51,.217,.05,"fc203c" if dir>0 else "ffedb9")
func desk(x,z):
	box(x,.85,z,2.8,.12,1.22,oak,true)
	for k in [-1,1]:
		box(x+k,.42,z,.65,.84,1,"52372a")
		for j in 3:
			box(x+k,.16+j*.252,z+.5,.585,.223,.037,oak)
			box(x+k,.16+j*.252,z+.534,.153,.045,.04,brass)
	for i in 6: box(x-.4+i*.032,.927+i*.017,z+.1,.44,.015,.61,"dfcba0")
	taper(x-1,1.16,z,.05,.52,.05,brass)
	lit.taper(x-1,1.49,z,.64,.27,.39,"52945b",.73)
	box(x+.73,1,z,.42,.17,.354,metal)
	box(x+.73,1.127,z,.57,.11,.14,"17181b")
func inside(id):
	var kind = City.TYPES[int(id/14)][id%14]
	var warehouse = kind=="W"
	var wall = ["425250","434944","354652","694636","4a4540","595140"][int(id/14)]
	for i in 24:
		box(-5.75+i*.5,-.05,0,.49,.1,12,Color("754a34" if not warehouse else "5d5a50").darkened(rng.randf()*.21))
	for side in [-1,1]:
		box(side*6.08,2,0,.16,4,12,wall)
		box(0,2,side*6.08,12,4,.16,wall)
		box(0,.62,side*5.95,12,1.24,.11,oak)
		box(side*5.95,.62,0,.11,1.24,12,oak)
		for i in 10: box(side*5.83,1.99+i*.127,0,.22,.069,3,metal)
		lit.box(side*5.972,2.56,0,.04,1.62,3,"507082")
	box(0,1.41,5.82,1.85,2.82,.33,oak)
	box(-.71,1.31,5.61,.12,.18,.12,brass)
	box(1.43,1.44,5.78,.175,.275,.1,"f1dbb4")
	box(0,.015,0,6,.022,6,"532d2a" if not warehouse else metal)
	for side in [-1,1]: box(side*2.84,.032,0,.074,.011,5.8,brass)
	desk(-1,-1.7)
	aura(Vector3(-2,1.38,-1.5),"ffb14d",1.86)
	box(-4.3,1.43,-4.32,.67,.085,.12,brass)
	spots = [[Vector3(0,0,5.4),0,-1],[Vector3(-1.61,0,-1.18),1,id],[Vector3(-4.3,0,-4),2,id],[Vector3(-.2,0,-1.12),3,id],[Vector3(1.5,0,5.49),4,id],[Vector3(4.44,0,3.89),5,id]]
	box(4.7,.74,4,1.33,1.48,1.28,metal,true)
	box(4.7,.74,3.32,1.12,1.29,.1,"576364")
	box(4.68,.74,3.21,.26,.26,.1,brass)
	for i in [-2,-1,0,1,2]:
		var x = i*2.15
		if i==0 and not warehouse:
			box(0,2.24,-5.84,2.22,1.58,.22,oak)
			for j in 12: box(rng.randf_range(-.9,.9),rng.randf_range(1.67,2.78),-5.7,.29,.315,.035,"d1b281")
			continue
		box(x,1.51,-5.27,1.94,3.02,1.19,metal if warehouse else oak,true)
		for j in 5:
			if "LAPOS".contains(kind):
				for k in 9:
					box(x-.817+k*.205,.38+j*.56,-4.65,.18,rng.randf_range(.29,.51),.31,["92614a","b88a65","3d4c46","cdb790","273340"][rng.randi()%5])
			else:
				box(x,.38+j*.56,-4.65,1.81,.51,.095,"866344" if warehouse else "474849")
				box(x,.38+j*.56,-4.58,.29,.09,.062,brass)
	if kind in ["H","M"]:
		box(4,.36,-2,2.35,.72,3.63,"b69c81",true)
		box(4,.81,-3,1.62,.21,.76,"f0d7b4")
	elif warehouse:
		for j in 3: box(4,.71+j*1.42,-2,1.68,1.4,1.65,oak,true)
	elif kind=="B":
		box(4,1,-1,1.41,2.,5,oak,true)
		for j in 8: taper(4,2.19,-3+j*.52,.184,.38,.18,"31554a",.4)
	else:
		desk(3.9,-2.57)
		box(3.9,1.39,-2.6,.91,.85,.82,"af9e87")
		lit.box(3.9,1.39,-2.18,.74,.62,.06,"347166")
	for j in 3:
		box(-4.9,.33,j+1,1.45,.66,.97,"603c31",true)
		box(-5.49,.95,j+1,.37,.75,.98,"523333")
	label_at(City.sign_at(id),0,3.43,-5.76,0,.009,"f5c27d")
	lamp(-2,2,-1.27,"ffb451",5,3.5)
	lamp(3,3.47,1,"f8c785",9,4)

func road():
	var plane=MeshInstance3D.new()
	plane.mesh=PlaneMesh.new()
	plane.mesh.size=Vector2(7.7,102)
	plane.position.y=-.011
	road_mat=ShaderMaterial.new()
	road_mat.shader=preload("res://art/pavement.gdshader")
	plane.material_override=road_mat
	add_child(plane)
func aura(pos,shade,radius):
	if not halo_texture:
		var texture=GradientTexture2D.new()
		texture.gradient=Gradient.new()
		texture.gradient.offsets=PackedFloat32Array([0.,.11,.29,.62,1.])
		texture.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.48),Color(1,1,1,.19),Color(1,1,1,.045),Color(1,1,1,0)])
		texture.fill=GradientTexture2D.FILL_RADIAL
		texture.fill_from=Vector2(.5,.5)
		texture.fill_to=Vector2(1.,.5)
		halo_texture=texture
	var sprite=Sprite3D.new()
	sprite.texture=halo_texture
	sprite.position=pos
	sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	sprite.modulate=Color(shade,.61)
	sprite.pixel_size=radius/64.
	add_child(sprite)
	halos.append(sprite)

func landmark(district):
	match district:
		0:
			# Rooftop water tank and iron support frame
			for dx in [-1,1]:
				for dz in [-1,1]: box(10+dx*1.6,15,-14+dz*1.6,.24,10,.24,metal)
			taper(10,21,-14,5.6,4.7,5.6,oak,1.,14)
			taper(10,24,-14,6,1.8,6,metal,.1,14)
			for k in 3: taper(10,19.5+k*1.3,-14,5.75,.16,5.75,metal,1.,14)
		1:
			for z in [-22,20]:
				box(-8,10,z,1.2,20,1.2,metal)
				box(-2,20,z,19,.68,1.1,metal)
				for k in 5: box(-7+k*2,20.87,z,.18,1.4,.15,metal)
				box(-2,21.5,z,19,.16,.16,metal)
				box(2,15,z,.051,10,.051,metal)
				box(2,10,z,.39,.39,.39,brass)
				lit.box(7.5,20.4,z,.3,.3,.3,"ff2626")
		2:
			for i in 4:
				box(0,20+i*6,-52,12-i*2,10,8,"343d43")
				for j in 3: lit.box(-2+j*2,21+i*6,-47.87,.56,4.5,.1,"ffe298")
			taper(0,44,-52,.5,12,.5,metal,.1)
			lit.box(0,50,-52,.32,.52,.32,"fc2543")
		3:
			box(-9,8,-14,4,16,5,"564640")
			taper(-9,20,-14,6,9,6,metal,.02,6)
			box(-9,24.5,-14,.18,3,.18,brass)
			box(-9,25,-14,.18,.18,1.62,brass)
		4:
			for z in [-22,8,36]:
				for k in 3: box(0,6.42+k*.59,z,16,.47,.47,"654339")
				for x in [-5.9,5.9]: box(x,3.8,z,.27,7.6,.27,metal)
		5:
			for side in [-1,1]:
				for idx in range(-3,4):
					for k in [-1,1]:
						taper(5.96*side,1.67,idx*14+2.67*k,.47,3.34,.47,"c7b59a",.8)
						box(side*5.96,3.27,idx*14+2.67*k,.76,.19,.76,"b6977a")
