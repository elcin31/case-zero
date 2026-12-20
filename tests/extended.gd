extends SceneTree
const Sim=preload("res://core/sim.gd")
var checks=0
var failures=[]
func expect(value,name):
	checks+=1
	if not value: failures.append(name)
func _initialize():
	var m=Sim.new()
	for i in 10:
		var f=m.file()
		for n in [1,2]:
			m.command("travel",f[1+n])
			m.command("door",f[1+n])
			m.command("inspect",n)
		if i>0:
			expect(not m.command("vault",-1),"bad code")
			expect(m.command("vault",Sim.Story.VAULTS[i][1]),"safe")
			expect(not m.command("vault",Sim.Story.VAULTS[i][1]),"duplicate")
			expect(m.accepts(f[4],"A")!=m.accepts(f[4],"B"),"discrimination")
			var target=m.s.npcs[str(f[4])]
			m.command("travel",target.work)
			m.command("door",target.work)
			expect(m.command("present",target.id),"deposition")
			var trust=target.trust
			m.command("present",target.id)
			expect(target.trust==trust,"memory")
		expect(m.command("answer",0 if i==9 else f[12]),"answer")
	expect(m.s.ending=="Truth","safe ending")
	expect(m.command("select","endless"),"after ending")
	expect(not m.command("select","c0"),"reopen closed case")
	expect(not m.command("select","s9999"),"invalid case")
	var sums=m.totals()
	expect(sums[0]-sums[1]==sums[2] and sums[1]==sums[3]+sums[4]+sums[5],"ledger balance")
	for i in 7:
		expect(m.command("skill",i),"skill")
		expect(not m.command("skill",i),"duplicate skill")
	for id in 120:
		var p=m.s.npcs[str(id)]
		expect(Sim.City.destination(p,60*5,false)==p.home,"home")
		expect(Sim.City.destination(p,60*12,false)==p.work,"office")
		expect(Sim.City.destination(p,60*18,true)%14<10,"rain")
	print(checks," extended checks; failures: ",failures)
	quit(1 if failures else 0)
