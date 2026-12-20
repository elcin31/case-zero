extends SceneTree
# Run with isolated XDG_DATA_HOME. Tests create and replace user://case_0.json.
var game
var checks=0
var bad=[]
func _initialize():
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	call_deferred("run")
func check(result,name):
	checks+=1
	if not result: bad.append(name)
func settle():
	for i in 3: await process_frame
func touch(p,pressed,index=0):
	var evt=InputEventScreenTouch.new()
	evt.position=p
	evt.index=index
	evt.pressed=pressed
	root.push_input(evt,true)
func drag(p,delta,index=0):
	var evt=InputEventScreenDrag.new()
	evt.position=p
	evt.index=index
	evt.relative=delta
	root.push_input(evt,true)
func click(node):
	var point=node.get_global_rect().get_center()
	touch(point,true)
	await process_frame
	touch(point,false)
	await settle()
func run():
	await settle()
	game.new_game()
	await settle()
	await click(game.page.get_parent().get_parent().get_child(1))
	check(not game.world.paused,"back tap")
	if game.world.paused: game.hud()
	await settle()
	var a=Vector2(133,530)
	var b=Vector2(725,360)
	touch(a,true)
	drag(a+Vector2(0,-65),Vector2(0,-65))
	touch(b,true,1)
	drag(b+Vector2(50,0),Vector2(50,0),1)
	await settle()
	check(game.world.motion.y<-.5,"stick")
	check(game.sim.s.yaw<-.1,"orbit")
	check(game.sim.s.z<3,"walk")
	touch(a,false)
	touch(b,false,1)
	await settle()
	check(game.world.motion==Vector2.ZERO,"release")
	for data in [[-1.6,-.59,"A"],[-4.3,-3.83,"B"]]:
		game.sim.s.x=data[0]
		game.sim.s.z=data[1]
		game.world.rebuild()
		game.hud()
		await settle()
		await click(game.action)
		check(game.sim.current().clues.has(data[2]),"tap "+data[2])
	game.evidence_board()
	await settle()
	var original=game.sim.current().cards[0].x if game.sim.current().cards else -1
	touch(Vector2(121,175),true)
	drag(Vector2(171,175),Vector2(50,0))
	touch(Vector2(171,175),false)
	await settle()
	check(game.sim.current().cards and game.sim.current().cards[0].x>original,"card drag")
	game.submit(1)
	await settle()
	check(game.sim.s.chapter==1,"chapter")
	game.travel(14)
	await settle()
	await click(game.action)
	check(game.sim.s.room==14,"enter")
	for lang in 2:
		game.lang=lang
		for show in [game.journal,game.city_map,game.settings,game.slots.bind(false),game.agency,game.inventory,game.skills,game.make_card,game.dossier]:
			show.call()
			await settle()
			check(game.page.size.x<=game.page.get_parent().size.x+1,str(show)+" width "+str(lang))
	print("Viewport ",root.get_visible_rect()," checks ",checks," failures ",bad)
	game.set_process(false)
	game.audio.silence()
	await create_timer(1.0).timeout
	quit(1 if bad else 0)
