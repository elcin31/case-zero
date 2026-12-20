extends SceneTree
# Grid search against gameplay collision and proximity rules.
const Sim=preload("res://core/sim.gd")
const World=preload("res://art/world.gd")
var w=World.new()
var sim=Sim.new()
var failures=[]
var checked=0
func _initialize():
	root.add_child(w)
	w.setup(sim)
	w.menu=false
	w.paused=false
	call_deferred("run")
func run():
	for district in 6:
		sim.command("travel",district*14)
		w.rebuild()
		for i in 10:
			var id=district*14+i
			sim.command("travel",id)
			w.hero.position=Vector3(sim.s.x,0,sim.s.z)
			w.identify()
			checked+=1
			if w.nearby.is_empty() or w.nearby[1]!=0 or not w.free_at(w.hero.position,.32):
				failures.append(["entrance",id])
		for i in 10:
			var id=district*14+i
			sim.s.room=-1
			sim.command("door",id)
			w.rebuild()
			var queue=[Vector2i(0,7)]
			var seen={}
			var found=[]
			while not queue.is_empty():
				var p=queue.pop_front()
				if seen.has(p): continue
				seen[p]=true
				w.hero.position=Vector3(p.x*.5,0,p.y*.5)
				if not w.free_at(w.hero.position,.32): continue
				w.identify()
				if w.nearby and w.nearby[1] not in found: found.append(w.nearby[1])
				for dir in [Vector2i.UP,Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN]:
					queue.append(p+dir)
			for k in 6:
				checked+=1
				if k not in found: failures.append([id,k])
			await process_frame
	print(checked," reachability checks; failures: ", failures)
	quit(1 if failures else 0)
