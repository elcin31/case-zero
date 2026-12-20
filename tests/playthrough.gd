extends SceneTree
# Move to known coordinates, then exercise actual proximity selection, HUD,
# interactions and dialogue. No automatic walking or pathfinding in this test.
var g
var checks=0
var failures=[]
func check(ok,details):
	checks+=1
	if not ok:
		failures.append([g.sim.s.active,details])
func stand(x,z):
	g.sim.s.x=x
	g.sim.s.z=z
	g.world.hero.position=Vector3(x,0,z)
	g.world.identify()
func enter(id):
	g.travel(id)
	check(g.world.nearby and g.world.nearby[1]==0,"door")
	g.interact()
	check(g.sim.s.room==id,"room")
func _initialize():
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	call_deferred("run")
func run():
	g.new_game()
	for i in 10:
		var f=g.sim.file()
		for n in [1,2]:
			enter(f[1+n])
			if n==1: stand(-1.6,-.65)
			else: stand(-4.3,-3.85)
			check(g.world.nearby and g.world.nearby[1]==n,"record")
			g.interact()
			g.journal()
			check(g.sim.current().clues.has("A" if n==1 else "B"),"discovery")
			await process_frame
		if i>0:
			stand(4.44,2.8)
			check(g.world.nearby and g.world.nearby[1]==5,"safe")
			g.interact()
			g.unlock(g.Sim.Story.VAULTS[i][1])
			check(g.sim.current().clues.has("V"),"vault")
			enter(g.City.WORK[f[4]])
			var person=g.world.actors[f[4]]
			stand(person.position.x,person.position.z+.15)
			check(g.world.nearby and g.world.nearby[1]==6 and g.world.nearby[2]==f[4],"witness")
			g.interact()
			g.present_record(f[4],"A" if g.sim.accepts(f[4],"A") else "B")
			check(g.sim.can_close(),"close")
			if i==5: g.cashflow()
		g.verdict()
		g.submit(0 if i==9 else f[12])
		check(g.sim.s.chapter==mini(i+1,9),"chapter")
		await process_frame
	check(g.sim.s.ending=="Truth","outcome")
	g.leave_game()
	g.start(g.Saves.load_slot(0),false)
	check(g.sim.s.ending=="Truth","resume")
	g.select_case("endless")
	check(g.sim.s.active.begins_with("e"),"postgame")
	g.set_process(false)
	g.audio.silence()
	await create_timer(1.0).timeout
	print(checks," integration checks; failures: ",failures)
	quit(1 if failures else 0)
