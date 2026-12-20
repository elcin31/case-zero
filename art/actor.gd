extends "res://art/geometry.gd"
var limbs = []
var phase = 0.0
var action = 0.0
var pace = 0.0
func dress(id):
	var hero = id<0
	var coat = "8d593b" if hero else ["6c3441","2e4255","493c35","bdc9c7","436463","605475","695448","3e4853","222635"][id%9]
	var skin = ["b97f5e","dfac88","90583b","edc09f"][abs(id)%4]
	var hair = ["522c20","615751","312421","271e1e","774733","36261d","b8b2a1"][abs(id)%7]
	var dark = "211e20"
	taper(0,1.22,0,.49,.59,.32,coat,1.24)
	taper(0,.82,0,.68 if hero else .53,.51 if hero else .32,.43,coat,.78)
	taper(0,1.,0,.56,.075,.39,"473022")
	taper(0,1.48,0,.73,.19,.44,coat,.56)
	taper(0,1.58,0,.2,.17,.19,skin)
	taper(0,1.75,0,.265,.33,.278,skin,1.32,7)
	taper(0,1.89,.025,.365,.155,.38,hair,.76)
	box(0,1.805,.13,.26,.18,.09,hair)
	taper(0,1.742,-.151,.06,.085,.075,skin,.56,5)
	for side in [-1,1]:
		box(side*.07,1.78,-.139,.059,.02,.018,dark)
		box(side*.153,1.735,0,.04,.078,.055,skin)
		if id==7: box(side*.074,1.77,-.155,.126,.055,.02,"1a2429")
		tri(Vector3(0,1.2,-.195),Vector3(side*.22,1.52,-.17),Vector3(0,1.53,-.216),Color("c7baa4"))
		if id==0 or id==5: box(side*.151,1.729,.052,.08,.32,.2,hair)
	box(0,1.39,-.217,.047,.27,.021,dark)
	if hero or id%11==10:
		taper(0,1.918,0,.64,.035,.61,"69432e",1.,12)
		taper(0,2.01,0,.435,.18,.426,"754b33",.83)
		taper(0,1.967,0,.446,.065,.431,dark)
	if hero:
		taper(0,1.403,.022,.838,.28,.523,"945c40",.84,9)
		taper(0,1.543,.026,.606,.112,.44,"593422",1.17)
		box(0,1.017,.201,.106,.066,.047,"c08b58")
		box(0,.762,.203,.018,.382,.018,"513126")
		for side in [-1,1]:
			box(side*.202,1.013,.126,.041,.117,.063,"563426")
			box(side*.165,1.777,.068,.035,.149,.143,hair)
			box(side*.22,1.52,.092,.17,.047,.21,"b57e54")
	elif id==1 or id==8:
		box(-.137,1.37,-.169,.088,.108,.043,"d3ac56")
		taper(0,1.914,0,.423,.127,.445,"1a2834",.9)
	elif id in [2,6]:
		taper(0,1.627,-.014,.254,.146,.271,"8f8475",1.12)
	elif id==3:
		box(-.157,1.313,-.159,.117,.094,.035,"5c9ca2")
		box(.146,1.275,-.175,.029,.354,.025,"394c52")
	elif id==7:
		box(.071,1.704,-.169,.048,.083,.045,skin)
		box(.232,1.203,.163,.087,.56,.05,"1a1514")
	elif id==4:
		taper(0,1.081,-.031,.54,.588,.363,"4a3027",.84)
	finish()
	for i in 4:
		var arm = i>=2
		var part = preload("res://art/geometry.gd").new()
		add_child(part)
		part.position = Vector3((1 if i%2 else -1)*(.327 if arm else .14),1.455 if arm else .865,0)
		part.taper(0,-.309 if arm else -.39,0,.163 if arm else .182,.65 if arm else .78,.184,coat if arm else "29272a",1.24)
		if arm: part.taper(0,-.69,-.02,.134,.167,.13,skin)
		else: part.box(0,-.803,-.047,.18,.12,.324,"201d1b")
		part.finish()
		limbs.append(part)
	scale *= 1.0 if hero else .89+id%6*.022
func animate(dt,speed,talking=false):
	pace = lerpf(pace,speed,minf(1,dt*10))
	phase += dt*(2+pace*1.83)
	action = maxf(0,action-dt)
	for i in 4:
		var swing = sin(phase)*minf(.86,pace*.17)*[1,-1,-1,1][i]
		if i==3 and (action>0 or talking): swing = 1.16+.2*sin(phase*3)
		limbs[i].rotation.x = lerpf(limbs[i].rotation.x,swing,minf(1,dt*16))
	position.y = abs(sin(phase))*(.008+.009*pace)
