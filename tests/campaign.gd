extends SceneTree
const Sim = preload("res://core/sim.gd")
const Saves = preload("res://core/saves.gd")
var checks = 0
var failed = 0
func verify(ok,label):
	checks += 1
	if not ok:
		failed += 1
		printerr("FAILED ",label)
func visit(sim,id):
	verify(sim.command("travel",id),"bus")
	verify(sim.command("door",id),"enter")
func solve(sim,choice=-1,lab=true):
	var f = sim.file()
	verify(not sim.command("answer",0),"guard")
	for n in [1,2]:
		visit(sim,f[n+1])
		verify(sim.command("inspect",n),"evidence")
		verify(sim.command("door",-1),"exit")
	if f[4]>=0:
		visit(sim,sim.s.npcs[str(f[4])].work)
		verify(sim.command("talk",f[4]),"meet")
		verify(sim.command("present",f[4]),"testimony")
	if lab:
		visit(sim,33)
		verify(sim.command("analyse"),"lab")
	verify(sim.command("answer",f[12] if choice<0 else choice),"answer")
func _initialize():
	for test in [["Truth",0,true],["Justice",1,false],["Silence",2,false],["False Verdict",0,false],["Redemption",3,true]]:
		var sim = Sim.new()
		for i in 10:
			solve(sim,test[1] if i==9 else (1 if test[0]=="False Verdict" and i==8 else -1),test[2])
		verify(sim.s.ending==test[0],test[0])
	var m = Sim.new()
	solve(m)
	for i in Sim.Jobs.JOBS.size():
		verify(m.command("select","s"+str(i)),"job")
		solve(m)
	for i in 20:
		verify(m.command("select","endless"),"endless")
		solve(m)
	for key in range(1,10001): verify(Sim.Gen.validate(key),key)
	verify(m.command("buy",8),"kit")
	verify(not m.command("buy",8),"duplicate")
	m.command("note",["test","abc"])
	m.command("note",["test","def"])
	m.command("link",[0,1])
	verify(Saves.save("qa",m.s),"save")
	verify(Saves.save("qa",m.s),"backup")
	FileAccess.open(Saves.path("qa"),FileAccess.WRITE).store_string("bad")
	var copy = Sim.new()
	copy.s = Saves.load_slot("qa")
	verify(copy.current().links==[[0,1]] and 8 in copy.s.items,"restore")
	solve(copy)
	print("Checks: ",checks," Failed: ",failed)
	quit(1 if failed else 0)
